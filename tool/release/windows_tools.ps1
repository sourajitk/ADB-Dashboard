# Puts portable copies of the build tools in one folder of the Windows VM.
# Nothing is installed: deleting the folder removes all of it. Visual Studio
# Build Tools with the C++ tools for x64 and ARM64 must already be there.
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $Root,
    [Parameter(Mandatory)]
    [string] $FlutterVersion
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# To update one, take the checksum its publisher gives for the new version.
$tools = @(
    @{
        Name = 'git-2.56.1.2'
        Url = 'https://github.com/git-for-windows/git/releases/download/v2.56.1.windows.2/MinGit-2.56.1.2-arm64.zip'
        Algorithm = 'SHA256'
        Hash = '84ae1d8b39131a6ad363004a3681cc9fa7490ce8eb82bc4f956fa047a2701caf'
    },
    @{
        Name = 'pwsh-7.7.1'
        Url = 'https://github.com/PowerShell/PowerShell/releases/download/v7.7.1/PowerShell-7.7.1-win-arm64.zip'
        Algorithm = 'SHA256'
        Hash = 'b0717912547d5ec7c1cf02ab61543fe1034ac6d1e91a4bba96d317cab5b9fe42'
    },
    @{
        Name = 'dotnet-10.0.405'
        Url = 'https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.405/dotnet-sdk-10.0.405-win-arm64.zip'
        Algorithm = 'SHA512'
        Hash = 'a96be4113967276934d3824b673339ed64eb1ec5420b101540453b7d47a235597885541de1cd0aba92d6b7ddb287d98681dbc9fa017cf431a66ec7dd20e6b8be'
    }
)

function Install-Tool($Tool) {
    $kind = $Tool.Name.Split('-')[0]
    $folder = Join-Path $Root $kind
    $stamp = Join-Path $folder 'release-tool.txt'
    if ((Test-Path $stamp) -and (Get-Content $stamp) -eq $Tool.Name) { return }
    Write-Output "Downloading $($Tool.Name)"
    $zip = Join-Path $Root "$kind.zip"
    & curl.exe --fail --silent --show-error --location --proto '=https' --output $zip $Tool.Url
    if ($LASTEXITCODE -ne 0) { throw "Download of $($Tool.Name) failed." }
    if ((Get-FileHash $zip -Algorithm $Tool.Algorithm).Hash -ne $Tool.Hash) {
        Remove-Item $zip
        throw "The checksum of $($Tool.Name) does not match."
    }
    if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
    New-Item -ItemType Directory $folder | Out-Null
    & tar.exe -xf $zip -C $folder
    if ($LASTEXITCODE -ne 0) { throw "Unpacking $($Tool.Name) failed." }
    Remove-Item $zip
    Set-Content $stamp $Tool.Name
}

# One copy per CPU type, as Flutter builds for the type its Dart runs as.
function Install-Flutter([string] $Architecture) {
    $folder = Join-Path $Root "flutter-$Architecture"
    $stamp = Join-Path $folder 'release-tool.txt'
    if ((Test-Path $stamp) -and (Get-Content $stamp) -eq $FlutterVersion) { return }
    Write-Output "Downloading Flutter $FlutterVersion for $Architecture"
    if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
    & (Join-Path $Root 'git/cmd/git.exe') -c core.longpaths=true clone --quiet --depth 1 `
        --branch $FlutterVersion https://github.com/flutter/flutter.git $folder
    if ($LASTEXITCODE -ne 0) { throw 'Cloning Flutter failed.' }
    Set-Content $stamp $FlutterVersion
}

New-Item -ItemType Directory -Force $Root | Out-Null
$tools | ForEach-Object { Install-Tool $_ }
'arm64', 'x64' | ForEach-Object { Install-Flutter $_ }
