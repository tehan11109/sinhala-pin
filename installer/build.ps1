# Rebuilds out\SinhalaPin-Setup.exe from the current SinhalaPin.ps1 and fm.ps1.
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
New-Item -ItemType Directory -Force "$here\build", "$here\..\out" | Out-Null
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$sma = [psobject].Assembly.Location
& $csc /nologo /target:winexe /optimize+ /codepage:65001 "/out:$here\build\SinhalaPin.exe" "/win32icon:$here\SinhalaPin.ico" "/resource:$here\SinhalaPin.ico,icon" "/reference:$sma" /reference:System.Windows.Forms.dll /reference:System.Drawing.dll "$here\launcher.cs"
if ($LASTEXITCODE) { throw 'The launcher did not compile.' }
$nsis = Get-ChildItem "$env:LOCALAPPDATA\electron-builder\Cache\nsis\nsis-3*\Bin\makensis.exe", "${env:ProgramFiles(x86)}\NSIS\makensis.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $nsis) { throw 'NSIS was not found. Install it from https://nsis.sourceforge.io and run this again.' }
Push-Location $here
try { & $nsis.FullName /V2 /INPUTCHARSET UTF8 setup.nsi } finally { Pop-Location }
if ($LASTEXITCODE) { throw 'The installer did not build.' }
Get-Item "$here\..\out\SinhalaPin-Setup.exe" | Select-Object Name, Length
