# Installs, upgrades and uninstalls with a setup program, and checks the result.
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $Setup
)

$ErrorActionPreference = 'Stop'
$program = (Resolve-Path -LiteralPath $Setup).Path
$target = Join-Path ([System.IO.Path]::GetTempPath()) 'ADB Dashboard setup test'

function Invoke-Step([string] $Name, [string] $File, [string] $Arguments) {
    $result = Start-Process $File -ArgumentList $Arguments -Wait -PassThru
    if ($result.ExitCode -ne 0) { throw "$Name exited with $($result.ExitCode)." }
}

Invoke-Step 'Setup' $program "/silent /currentuser /dir=`"$target`""
Invoke-Step 'Upgrade' $program '/silent /currentuser'
foreach ($path in @('app/adb_dashboard.exe', 'app/flutter_windows.dll', 'app/data/app.so',
                    'app/msvcp140.dll', 'Uninstall.exe')) {
    if (!(Test-Path -LiteralPath (Join-Path $target $path))) { throw "Setup omitted $path." }
}
Invoke-Step 'Uninstall' (Join-Path $target 'Uninstall.exe') '/silent /uninstall /currentuser'
if (Test-Path -LiteralPath $target) { throw 'Uninstall left the installation folder.' }
