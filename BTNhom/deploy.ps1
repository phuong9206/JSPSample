$ErrorActionPreference = 'Stop'
$projectDir = $PSScriptRoot
$jdkDir = 'C:\Program Files\Apache NetBeans\jdk'
$tomcatDir = 'C:\Users\MY ACER\xampp\Tomcat'
$appName = Split-Path -Leaf $projectDir
$targetDir = Join-Path $tomcatDir "webapps\$appName"
$classesDir = Join-Path $targetDir 'WEB-INF\classes'
$libDir = Join-Path $targetDir 'WEB-INF\lib'
$javac = Join-Path $jdkDir 'bin\javac.exe'

if (-not (Test-Path $javac)) { throw "Khong tim thay javac: $javac" }
if (-not (Test-Path (Join-Path $tomcatDir 'lib\servlet-api.jar'))) { throw "Khong tim thay Tomcat: $tomcatDir" }
if ([string]::IsNullOrWhiteSpace($env:HOTEL_DB_USER)) { $env:HOTEL_DB_USER = 'hotel_app' }
if ([string]::IsNullOrWhiteSpace($env:HOTEL_DB_PASSWORD)) {
    $securePassword = Read-Host "MySQL password for $($env:HOTEL_DB_USER)" -AsSecureString
    $env:HOTEL_DB_PASSWORD = (New-Object System.Net.NetworkCredential('', $securePassword)).Password
}

New-Item -ItemType Directory -Force -Path $classesDir, $libDir | Out-Null
Copy-Item (Join-Path $projectDir 'WebContent\*') $targetDir -Recurse -Force

$projectLib = Join-Path $projectDir 'Java Resources\lib'
$mysqlDriver = Join-Path $projectLib 'mysql-connector-java.jar'
if (-not (Test-Path $mysqlDriver)) {
    $siblingDriver = Join-Path $projectDir '..\BTHSo6\Java Resources\lib\mysql-connector-java.jar'
    if (Test-Path $siblingDriver) {
        New-Item -ItemType Directory -Force -Path $projectLib | Out-Null
        Copy-Item $siblingDriver $mysqlDriver
    }
}
if (Test-Path $projectLib) { Copy-Item (Join-Path $projectLib '*.jar') $libDir -Force }
if (-not (Test-Path (Join-Path $libDir 'mysql-connector-java.jar'))) {
    throw 'Thieu MySQL Connector/J. Dat file driver trong Java Resources\lib.'
}

$sourceDir = Join-Path $projectDir 'Java Resources\src'
$javaFiles = Get-ChildItem -LiteralPath $sourceDir -Filter '*.java' -Recurse | ForEach-Object { $_.FullName }
$classpath = "$(Join-Path $tomcatDir 'lib\*');$libDir\*"
& $javac --release 8 -encoding UTF-8 -cp $classpath -d $classesDir $javaFiles
if ($LASTEXITCODE -ne 0) { throw 'Bien dich that bai.' }

$catalina = Join-Path $tomcatDir 'bin\catalina.bat'
if (-not (Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue)) {
    $env:JAVA_HOME = $jdkDir
    $env:CATALINA_HOME = $tomcatDir
    Start-Process -FilePath $catalina -ArgumentList 'run' -WorkingDirectory $tomcatDir -WindowStyle Minimized
}
Write-Host "Deploy thanh cong: http://localhost:8080/$appName/" -ForegroundColor Green