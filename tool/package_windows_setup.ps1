[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('x64', 'arm64')]
    [string] $Architecture,
    [Parameter(Mandatory)]
    [string] $Version,
    [Parameter(Mandatory)]
    [string] $PortableZip
)

$ErrorActionPreference = 'Stop'
$portable = Get-Item -LiteralPath $PortableZip
$project = Join-Path $PSScriptRoot 'windows_setup/AdbDashboardSetup.csproj'
$build = Join-Path $PSScriptRoot "../build/windows/$Architecture"
$runtime = @(Get-Content -LiteralPath (Join-Path $build 'setup-runtime.txt') | Where-Object { $_ })
if ('msvcp140.dll' -notin ($runtime | ForEach-Object { Split-Path -Leaf $_ }) -or
    'vcruntime140.dll' -notin ($runtime | ForEach-Object { Split-Path -Leaf $_ })) {
    throw "The Visual C++ redistributable for $Architecture was not found."
}

$staging = New-Item -ItemType Directory (Join-Path $build "setup-$([guid]::NewGuid())")
try {
    $bundle = Join-Path $staging.FullName 'bundle.zip'
    Copy-Item -LiteralPath $portable.FullName -Destination $bundle
    $zip = [System.IO.Compression.ZipFile]::Open($bundle, 'Update')
    try {
        foreach ($file in $runtime) {
            $name = Split-Path -Leaf $file
            if (!$zip.GetEntry($name)) {
                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file, $name) | Out-Null
            }
        }
        foreach ($name in @('LICENSE', 'NOTICE')) {
            $file = Join-Path $PSScriptRoot "windows_setup/$name"
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file, "setup-$name.txt") | Out-Null
        }
    }
    finally {
        $zip.Dispose()
    }

    $publish = Join-Path $staging.FullName 'publish'
    & dotnet publish $project -c Release -r "win-$Architecture" --artifacts-path (Join-Path $build 'setup-artifacts') `
        "-p:BundleZip=$bundle" "-p:Version=$Version" -o $publish
    if ($LASTEXITCODE -ne 0) { throw "Setup compilation failed with exit code $LASTEXITCODE." }

    $setup = Join-Path $portable.DirectoryName "adb-dashboard-$Version-windows-$Architecture-setup.exe"
    Move-Item -LiteralPath (Join-Path $publish 'AdbDashboardSetup.exe') -Destination $setup -Force
    Write-Output $setup
}
finally {
    Remove-Item -LiteralPath $staging.FullName -Recurse -Force
}
