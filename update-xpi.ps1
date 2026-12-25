# --- 路径自动解析：不硬编码用户名 / Zotero profile / 项目绝对路径 ---
$RepoRoot = $PSScriptRoot
$ZoteroProfilesRoot = Join-Path $env:APPDATA 'Zotero\Zotero\Profiles'
$ZoteroProfile = Get-ChildItem $ZoteroProfilesRoot -Directory -Filter '*.default' -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ZoteroProfile) { Write-Error "未找到 Zotero profile：$ZoteroProfilesRoot"; exit 1 }
$ProfileDir = $ZoteroProfile.FullName

# Package the build directory into an XPI and install it
$buildAddon = "$RepoRoot\.scaffold\build\addon"
$xpiPath = "$ProfileDir\extensions\zsearch@zotero-plugin.dev.xpi"

if (-not (Test-Path $buildAddon)) {
  Write-Error "Build addon directory not found: $buildAddon"
  exit 1
}

# Remove old XPI
if (Test-Path $xpiPath) {
  Remove-Item $xpiPath -Force
}

# Create XPI (ZIP) from build directory
# Use .NET ZipFile for proper ZIP format
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($buildAddon, $xpiPath)

Write-Output "XPI created: $xpiPath"
Write-Output "Size: $((Get-Item $xpiPath).Length) bytes"
