$ErrorActionPreference = 'Stop'
$projectDir = $PSScriptRoot
$jdkDir = 'C:\Program Files\Apache NetBeans\jdk'
$tomcatInstances = @(
    @{ Dir = 'C:\Users\MY ACER\xampp\tomcat-1'; Port = 8081 },
    @{ Dir = 'C:\Users\MY ACER\xampp\tomcat-2'; Port = 8082 }
)
$appName = Split-Path -Leaf $projectDir
$javac = Join-Path $jdkDir 'bin\javac.exe'

if (-not (Test-Path $javac)) { throw "Khong tim thay javac: $javac" }
if ([string]::IsNullOrWhiteSpace($env:HOTEL_DB_USER)) { $env:HOTEL_DB_USER = 'root' }
if ([string]::IsNullOrWhiteSpace($env:HOTEL_DB_PASSWORD) -and $env:HOTEL_DB_USER -ne 'root') {
    $securePassword = Read-Host "MySQL password for $($env:HOTEL_DB_USER)" -AsSecureString
    $env:HOTEL_DB_PASSWORD = (New-Object System.Net.NetworkCredential('', $securePassword)).Password
}

$projectLib = Join-Path $projectDir 'Java Resources\lib'
$mysqlDriver = Join-Path $projectLib 'mysql-connector-java.jar'
if (-not (Test-Path $mysqlDriver)) {
    $siblingDriver = Join-Path $projectDir '..\BTHSo6\Java Resources\lib\mysql-connector-java.jar'
    if (Test-Path $siblingDriver) {
        New-Item -ItemType Directory -Force -Path $projectLib | Out-Null
        Copy-Item $siblingDriver $mysqlDriver
    }
}

$sourceDir = Join-Path $projectDir 'Java Resources\src'
$javaFiles = Get-ChildItem -LiteralPath $sourceDir -Filter '*.java' -Recurse | ForEach-Object { $_.FullName }

foreach ($instance in $tomcatInstances) {
    $tomcatDir = $instance.Dir
    $port = $instance.Port
    if (-not (Test-Path (Join-Path $tomcatDir 'lib\servlet-api.jar'))) { throw "Khong tim thay Tomcat: $tomcatDir" }

    $targetDir = Join-Path $tomcatDir "webapps\$appName"
    $classesDir = Join-Path $targetDir 'WEB-INF\classes'
    $libDir = Join-Path $targetDir 'WEB-INF\lib'

    New-Item -ItemType Directory -Force -Path $classesDir, $libDir | Out-Null
    Copy-Item (Join-Path $projectDir 'WebContent\*') $targetDir -Recurse -Force
    if (Test-Path $projectLib) { Copy-Item (Join-Path $projectLib '*.jar') $libDir -Force }
    if (-not (Test-Path (Join-Path $libDir 'mysql-connector-java.jar'))) {
        throw 'Thieu MySQL Connector/J. Dat file driver trong Java Resources\lib.'
    }

    $classpath = "$(Join-Path $tomcatDir 'lib\*');$libDir\*"
    & $javac --release 8 -encoding UTF-8 -cp $classpath -d $classesDir $javaFiles
    if ($LASTEXITCODE -ne 0) { throw "Bien dich that bai tren $tomcatDir." }

    $catalina = Join-Path $tomcatDir 'bin\catalina.bat'
    if (-not (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)) {
        $env:JAVA_HOME = $jdkDir
        $env:CATALINA_HOME = $tomcatDir
        $env:CATALINA_BASE = $tomcatDir
        Start-Process -FilePath $catalina -ArgumentList 'run' -WorkingDirectory $tomcatDir -WindowStyle Minimized
    }
}

Write-Host "Deploy thanh cong (Load Balancing): http://localhost/$appName/" -ForegroundColor Green
Write-Host "  - Node 1: http://localhost:8081/$appName/" -ForegroundColor Cyan
Write-Host "  - Node 2: http://localhost:8082/$appName/" -ForegroundColor Cyan