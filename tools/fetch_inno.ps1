[CmdletBinding()]
param([string]$Destination = (Join-Path $PSScriptRoot '../.build/inno'))
$ErrorActionPreference = 'Stop'
$Destination = [IO.Path]::GetFullPath($Destination)
$Compiler = Join-Path $Destination 'ISCC.exe'
if (!(Test-Path -LiteralPath $Compiler -PathType Leaf)) {
    $DownloadDir = [IO.Path]::GetDirectoryName($Destination)
    [IO.Directory]::CreateDirectory($DownloadDir) | Out-Null
    $Download = Join-Path $DownloadDir 'innosetup-6.7.3.exe'
    Invoke-WebRequest -Uri 'https://github.com/jrsoftware/issrc/releases/download/is-6_7_3/innosetup-6.7.3.exe' -OutFile $Download
    if ((Get-FileHash -LiteralPath $Download -Algorithm SHA256).Hash -ine '9c73c3bae7ed48d44112a0f48e66742c00090bdb5bef71d9d3c056c66e97b732') { throw 'Inno Setup compiler checksum mismatch.' }
    $Process = Start-Process -FilePath $Download -ArgumentList @('/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART','/CURRENTUSER','/NOICONS',('/DIR="' + $Destination + '"')) -WindowStyle Hidden -Wait -PassThru
    if ($Process.ExitCode -ne 0) { throw "Compiler installation failed: $($Process.ExitCode)" }
    if (!(Test-Path -LiteralPath $Compiler -PathType Leaf)) { throw "Compiler not found after installation: $Compiler" }
}
Write-Output $Compiler
