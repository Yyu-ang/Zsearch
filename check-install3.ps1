# --- 路径自动解析：不硬编码用户名 / Zotero profile / 项目绝对路径 ---
$RepoRoot = $PSScriptRoot
$ZoteroProfilesRoot = Join-Path $env:APPDATA 'Zotero\Zotero\Profiles'
$ZoteroProfile = Get-ChildItem $ZoteroProfilesRoot -Directory -Filter '*.default' -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ZoteroProfile) { Write-Error "未找到 Zotero profile：$ZoteroProfilesRoot"; exit 1 }
$ProfileDir = $ZoteroProfile.FullName

$ext = "$ProfileDir\extensions.json"
$c = Get-Content $ext -Raw
$idx = $c.IndexOf('"zsearch@zotero-plugin.dev"')
if ($idx -ge 0) {
  Write-Output "=== zsearch in extensions.json ==="
  $end = [Math]::Min($idx + 2000, $c.Length)
  Write-Output $c.Substring($idx, $end - $idx)
}
Write-Output ""
Write-Output "=== zotseek in extensions.json (for comparison) ==="
$idx2 = $c.IndexOf('"zotseek@zotero.org"')
if ($idx2 -ge 0) {
  $end2 = [Math]::Min($idx2 + 2000, $c.Length)
  Write-Output $c.Substring($idx2, $end2 - $idx2)
}
