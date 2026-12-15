param([Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true') { throw 'Run on a fresh Windows CI runner only.' }
$target = "$env:LOCALAPPDATA\Programs\Introduce"
if (Test-Path $target) { throw 'An installation already exists.' }
$compiler = "${env:ProgramFiles(x86)}\NSIS\makensis.exe"
if (!(Test-Path $compiler)) {
    choco install nsis -y --no-progress
    if ($LASTEXITCODE -ne 0) { throw 'NSIS installation failed.' }
}
New-Item -ItemType Directory -Path dist/Introduce | Out-Null
Copy-Item -Recurse build/windows/x64/runner/Release/* dist/Introduce/
foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll') {
    Copy-Item "$env:WINDIR/System32/$dll" dist/Introduce/
}
& $compiler "/DVERSION=$Version" tool/windows.nsi
if ($LASTEXITCODE -ne 0) { throw 'NSIS compilation failed.' }
$installer = ".\Introduce-Windows-Setup-$Version.exe"
$process = Start-Process $installer -ArgumentList '/S' -PassThru -Wait
if ($process.ExitCode -ne 0 -or !(Test-Path "$target\app\Introduce.exe") -or
    !(Test-Path "$target\app\data\flutter_assets\.env")) { throw 'Installation failed.' }
$process = Start-Process "$target\Uninstall.exe" -ArgumentList '/S' -PassThru -Wait
if ($process.ExitCode -ne 0 -or (Test-Path "$target\app")) { throw 'Uninstall failed.' }
