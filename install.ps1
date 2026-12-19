param([ValidateSet('codex','claude','cursor','claude-desktop','setup')][string]$Client='setup')
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
if (-not [Environment]::Is64BitOperatingSystem) { throw '64-bit Windows required' }
$release = 'v0.7.1'
$root = Join-Path $HOME '.video-montage'
$dir = Join-Path $root "$release-x64"
$sha = '750273de38c43d0bbb255a4186c2a873213735945974f43ccb1bfadf4fa5d1a7'
function Get-VerifiedFile([string]$Uri, [string]$File, [string]$Expected) {
  $tmp = "$File.part"
  & curl.exe --proto '=https' --proto-redir '=https' --retry 3 -fsSL $Uri -o $tmp
  if ($LASTEXITCODE -ne 0) { throw "Download failed: $Uri" }
  if ((Get-FileHash -Algorithm SHA256 -LiteralPath $tmp).Hash -ne $Expected) { throw "Checksum mismatch: $Uri" }
  Move-Item -LiteralPath $tmp -Destination $File -Force
}
if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
  $stage = Join-Path $root ('.install.' + [guid]::NewGuid())
  New-Item -ItemType Directory -Path $stage -Force | Out-Null
  $zip = Join-Path $stage 'package.zip'
  Get-VerifiedFile "https://github.com/ElazAzel/video-montage/releases/download/$release/video-montage-windows-x64.zip" $zip $sha
  $app = Join-Path $stage 'app'
  Expand-Archive -LiteralPath $zip -DestinationPath $app
  Move-Item -LiteralPath $app -Destination $dir
  Remove-Item -LiteralPath $zip
  Remove-Item -LiteralPath $stage
}
$node = Join-Path $dir 'node.exe'
$entry = Join-Path $dir 'run.cjs'
# Capture native stderr on Windows PowerShell 5 as well as PowerShell 7.
$ErrorActionPreference = 'Continue'
$result = & $node $entry setup 2>&1
$rc = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
if ($rc -ne 0) {
  if (($result | Out-String) -notmatch 'Install FFmpeg with libass') { throw ($result | Out-String) }
  Write-Host 'Downloading portable FFmpeg and FFprobe...'
  $base = 'https://github.com/eugeneware/ffmpeg-static/releases/download/b6.1.1'
  $media = Join-Path $dir 'media-tools'
  New-Item -ItemType Directory -Path $media -Force | Out-Null
  Get-VerifiedFile "$base/ffmpeg-win32-x64" (Join-Path $media 'ffmpeg.exe') '04e1307997530f9cf2fe35cba2ca7e8875ca91da02f89d6c7243df819c94ad00'
  Get-VerifiedFile "$base/ffprobe-win32-x64" (Join-Path $media 'ffprobe.exe') '3a7e2dc003dc2cd1472827e4c7c4f056ae1ae0ae7c5bbc580c99b49827351ba4'
  & $node $entry setup
  if ($LASTEXITCODE -ne 0) { throw 'FFmpeg setup failed' }
} else { $result }
Write-Host "Installed: $dir"
if ($Client -ne 'setup') {
  & $node $entry connect $Client
  if ($LASTEXITCODE -ne 0) { throw 'Client registration failed. See the connection commands above.' }
}
