param(
    [string]$BaseUrl = 'http://localhost:8080/BTNhom',
    [int]$Requests = 120,
    [int]$Concurrency = 16
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http
$baseUri = [Uri]$BaseUrl
if ($baseUri.Scheme -ne 'http' -or $baseUri.Port -ne 8080 -or
    $baseUri.Host -notin @('localhost', '127.0.0.1', '::1') -or
    $baseUri.AbsolutePath.TrimEnd('/') -ne '/BTNhom') {
    throw 'Load smoke tests are restricted to http://localhost:8080/BTNhom.'
}
if ($Requests -lt 1 -or $Requests -gt 500 -or $Concurrency -lt 1 -or $Concurrency -gt 32) {
    throw 'Safety limits: Requests must be 1..500 and Concurrency must be 1..32.'
}

$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.AllowAutoRedirect = $false
$handler.UseCookies = $false
$client = [System.Net.Http.HttpClient]::new($handler)
$client.Timeout = [TimeSpan]::FromSeconds(15)
$root = $BaseUrl.TrimEnd('/')
$successes = 0
$failures = 0
$timer = [Diagnostics.Stopwatch]::StartNew()

try {
    for ($offset = 0; $offset -lt $Requests; $offset += $Concurrency) {
        $tasks = [System.Collections.Generic.List[System.Threading.Tasks.Task]]::new()
        $expected = [System.Collections.Generic.List[int]]::new()
        $batchEnd = [Math]::Min($offset + $Concurrency, $Requests)

        for ($index = $offset; $index -lt $batchEnd; $index++) {
            if ($index % 4 -eq 3) {
                $request = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Post, "$root/logout")
                $request.Content = [System.Net.Http.StringContent]::new('')
                $expected.Add(403)
            } else {
                $path = if ($index % 2 -eq 0) { '/rooms' } else { '/rooms?q=Suite' }
                $request = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Get, "$root$path")
                $expected.Add(200)
            }
            $task = $client.SendAsync($request)
            [void]$tasks.Add($task)
        }

        $null = [System.Threading.Tasks.Task]::WaitAll($tasks.ToArray(), [TimeSpan]::FromSeconds(30))
        for ($item = 0; $item -lt $tasks.Count; $item++) {
            $status = [int]$tasks[$item].Result.StatusCode
            if ($status -eq $expected[$item]) { $successes++ } else { $failures++ }
            $tasks[$item].Result.Dispose()
        }
    }
} finally {
    $timer.Stop()
    $client.Dispose()
    $handler.Dispose()
}

$rate = [Math]::Round($successes / [Math]::Max($timer.Elapsed.TotalSeconds, 0.001), 1)
Write-Host "Requests: $Requests | Max in flight: $Concurrency | Passed: $successes | Failed: $failures | Approx req/s: $rate"
if ($failures -gt 0) { throw 'Some requests returned an unexpected status.' }