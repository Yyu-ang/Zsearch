# --- 路径自动解析：不硬编码用户名 / Zotero profile / 项目绝对路径 ---
$RepoRoot = $PSScriptRoot
$ZoteroProfilesRoot = Join-Path $env:APPDATA 'Zotero\Zotero\Profiles'
$ZoteroProfile = Get-ChildItem $ZoteroProfilesRoot -Directory -Filter '*.default' -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ZoteroProfile) { Write-Error "未找到 Zotero profile：$ZoteroProfilesRoot"; exit 1 }
$ProfileDir = $ZoteroProfile.FullName

$xpiPath = "$ProfileDir\extensions\zsearch@zotero-plugin.dev.xpi"
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($xpiPath)
Write-Output "XPI contents:"
foreach ($entry in $zip.Entries) {
  Write-Output "  $($entry.FullName) ($($entry.Length) bytes)"
}
$zip.Dispose()
