# Builds, packages and tests the app for one CPU type inside the Windows VM,
# with the tools that windows_tools.ps1 put in $Root.
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $Root,
    [Parameter(Mandatory)]
    [ValidateSet('x64', 'arm64')]
    [string] $Architecture,
    [Parameter(Mandatory)]
    [string] $Version
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Set-Location (Join-Path $PSScriptRoot '../..')

$env:FLUTTER_HOST_ARCH = $Architecture
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'
$env:DOTNET_NOLOGO = '1'
# Color codes only clutter the log.
$env:NO_COLOR = '1'
# Caches stay in the folder as well.
$env:PUB_CACHE = Join-Path $Root 'pub-cache'
$env:NUGET_PACKAGES = Join-Path $Root 'nuget'
$env:DOTNET_CLI_HOME = Join-Path $Root 'dotnet-home'
$env:DOTNET_ROOT = Join-Path $Root 'dotnet'
$path = @("flutter-$Architecture/bin", 'git/cmd', 'dotnet', 'pwsh') | ForEach-Object { Join-Path $Root $_ }
$env:PATH = ($path -join ';') + ";$env:PATH"

function Invoke-Flutter {
    & flutter.bat @args
    if ($LASTEXITCODE -ne 0) { throw "flutter $args failed." }
}

Invoke-Flutter pub get --enforce-lockfile
Invoke-Flutter build windows --release

# Fails if the build is for the wrong CPU, as the folder is named by it.
New-Item -ItemType Directory -Force dist | Out-Null
$name = "adb-dashboard-$Version-windows-$Architecture"
Compress-Archive -Path "build/windows/$Architecture/runner/Release/*" -DestinationPath "dist/$name.zip"
./tool/package_windows_setup.ps1 -Architecture $Architecture -Version $Version -PortableZip "dist/$name.zip"
# The VM runs this as its system account, which leaves a copy the user installed
# alone but has no Start menu for the shortcut until it is created.
[Environment]::GetFolderPath('Programs', 'Create') | Out-Null
./tool/test_windows_setup.ps1 -Setup "dist/$name-setup.exe"

# build.sh compares these after copying the files to the Mac.
Get-ChildItem dist -File -Filter "$name*" | ForEach-Object {
    "$((Get-FileHash -LiteralPath $_.FullName).Hash.ToLower())  $($_.Name)"
} | Set-Content "build/$Architecture.sha256"
