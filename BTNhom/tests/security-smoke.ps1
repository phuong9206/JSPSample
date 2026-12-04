param(
    [string]$BaseUrl = 'http://localhost:8080/BTNhom'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http
$baseUri = [Uri]$BaseUrl
if ($baseUri.Scheme -ne 'http' -or $baseUri.Port -ne 8080 -or
    $baseUri.Host -notin @('localhost', '127.0.0.1', '::1') -or
    $baseUri.AbsolutePath.TrimEnd('/') -ne '/BTNhom') {
    throw 'Security checks are restricted to http://localhost:8080/BTNhom.'
}

$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.AllowAutoRedirect = $false
$handler.UseCookies = $false
$client = [System.Net.Http.HttpClient]::new($handler)
$client.Timeout = [TimeSpan]::FromSeconds(10)
$root = $BaseUrl.TrimEnd('/')
$passed = 0

function Send-TestRequest {
    param([string]$Method, [string]$Path)

    $httpMethod = if ($Method -eq 'POST') { [System.Net.Http.HttpMethod]::Post } else { [System.Net.Http.HttpMethod]::Get }
    $request = [System.Net.Http.HttpRequestMessage]::new($httpMethod, "$root$Path")
    $response = $client.SendAsync($request).GetAwaiter().GetResult()
    $body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
    $result = [pscustomobject]@{
        Status   = [int]$response.StatusCode
        Body     = $body
        Headers  = $response.Headers.ToString()
        Location = if ($response.Headers.Location) { $response.Headers.Location.ToString() } else { '' }
    }
    $response.Dispose()
    $request.Dispose()
    return $result
}

function Assert-Case {
    param([string]$Name, [bool]$Condition)
    if (-not $Condition) { throw "FAIL: $Name" }
    $script:passed++
    Write-Host "PASS: $Name" -ForegroundColor Green
}

try {
    $index = Send-TestRequest 'GET' '/'
    Assert-Case 'guest index shows search, register and login' ($index.Status -eq 200 -and $index.Body.Contains('href="rooms"') -and $index.Body.Contains('href="register"') -and $index.Body.Contains('href="login"'))

    $homeResponse = Send-TestRequest 'GET' '/rooms'
    Assert-Case 'public room list responds 200 with a table' ($homeResponse.Status -eq 200 -and $homeResponse.Body.Contains('<table'))
    Assert-Case 'session cookie is HttpOnly' ($homeResponse.Headers -match '(?i)Set-Cookie:.*HttpOnly')
    Assert-Case 'security response headers are present' (
        $homeResponse.Headers -match '(?im)^X-Content-Type-Options:\s*nosniff' -and
        $homeResponse.Headers -match '(?im)^X-Frame-Options:\s*DENY' -and
        $homeResponse.Headers -match '(?im)^Referrer-Policy:\s*strict-origin-when-cross-origin' -and
        $homeResponse.Headers -match '(?im)^Content-Security-Policy:.*default-src ''self''' -and
        $homeResponse.Headers -match '(?im)^Cache-Control:.*no-store')
    Assert-Case 'Content Security Policy does not allow unsafe inline code' ($homeResponse.Headers -notmatch '(?i)unsafe-inline')
    $styleNonce = [regex]::Match($index.Body, '<style nonce="([^"]+)">').Groups[1].Value
    $noncePolicy = "style-src 'self' 'nonce-$styleNonce'"
    Assert-Case 'inline JSP styles use a CSP-authorized nonce' ($styleNonce.Length -gt 0 -and $index.Headers.Contains($noncePolicy))

    $sqli = [Uri]::EscapeDataString("' OR '1'='1' --")
    $sqlSearch = Send-TestRequest 'GET' "/rooms?q=$sqli"
    Assert-Case 'SQL injection input remains a literal search term' ($sqlSearch.Status -eq 200 -and -not $sqlSearch.Body.Contains('SQLException') -and -not $sqlSearch.Body.Contains('Thông Reo'))

    $xss = [Uri]::EscapeDataString('<script>alert(1)</script>')
    $xssSearch = Send-TestRequest 'GET' "/rooms?q=$xss"
    Assert-Case 'reflected script markup is HTML-escaped' ($xssSearch.Status -eq 200 -and -not $xssSearch.Body.Contains('<script>alert(1)</script>') -and $xssSearch.Body.Contains('&lt;script&gt;'))

    $logoutCsrf = Send-TestRequest 'POST' '/logout'
    Assert-Case 'logout POST without CSRF token is denied' ($logoutCsrf.Status -eq 403)

    $registerCsrf = Send-TestRequest 'POST' '/register'
    Assert-Case 'registration POST without CSRF token is denied' ($registerCsrf.Status -eq 403)

    foreach ($path in @('/profile', '/admin', '/users', '/BookingServlet', '/MyBookingsServlet')) {
        $csrfResponse = Send-TestRequest 'POST' $path
        Assert-Case "POST $path without CSRF token is denied" ($csrfResponse.Status -eq 403)
    }

    $adminServlet = Send-TestRequest 'GET' '/admin'
    $adminJsp = Send-TestRequest 'GET' '/admin.jsp'
    $usersServlet = Send-TestRequest 'GET' '/users'
    Assert-Case 'guest cannot access admin or user-management endpoints' ($adminServlet.Status -eq 403 -and $adminJsp.Status -eq 403 -and $usersServlet.Status -eq 403)

    foreach ($path in @('/users.jsp', '/room-form.jsp', '/user-form.jsp', '/admin-bookings.jsp')) {
        $directView = Send-TestRequest 'GET' $path
        Assert-Case "guest cannot open protected view $path directly" ($directView.Status -eq 403)
    }

    $profilePage = Send-TestRequest 'GET' '/profile'
    $myBookingsPage = Send-TestRequest 'GET' '/MyBookingsServlet'
    Assert-Case 'guest profile and bookings pages redirect to login' (
        $profilePage.Status -eq 302 -and $profilePage.Location -match 'login' -and
        $myBookingsPage.Status -eq 302 -and $myBookingsPage.Location -match 'login')

    $booking = Send-TestRequest 'GET' '/BookingServlet?roomId=1'
    Assert-Case 'guest booking redirects to authentication' ($booking.Status -eq 302 -and $booking.Location -match 'login')

    $logoutGet = Send-TestRequest 'GET' '/logout'
    Assert-Case 'logout rejects GET requests' ($logoutGet.Status -eq 405)

    Write-Host "Security smoke tests passed: $passed" -ForegroundColor Cyan
}
finally {
    $client.Dispose()
    $handler.Dispose()
}