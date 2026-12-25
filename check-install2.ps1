# --- 路径自动解析：不硬编码用户名 / Zotero profile / 项目绝对路径 ---
$RepoRoot = $PSScriptRoot
$ZoteroProfilesRoot = Join-Path $env:APPDATA 'Zotero\Zotero\Profiles'
$ZoteroProfile = Get-ChildItem $ZoteroProfilesRoot -Directory -Filter '*.default' -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ZoteroProfile) { Write-Error "未找到 Zotero profile：$ZoteroProfilesRoot"; exit 1 }
$ProfileDir = $ZoteroProfile.FullName

$lz4 = "$ProfileDir\addonStartup.json.lz4"
$tmpOut = "$env:TEMP\zsearch-addonStartup.json"
python -c "import lz4.block,sys; data=open(r'$lz4','rb').read(); out=lz4.block.decompress(data[8:]); open(r'$tmpOut','wb').write(out)"
$c = Get-Content $tmpOut -Raw
# Find zsearch section
$idx = $c.IndexOf('"zsearch@zotero-plugin.dev"')
if ($idx -ge 0) {
  Write-Output "=== zsearch section ==="
  # Find the closing brace of this object - search forward for next major section
  $end = [Math]::Min($idx + 1500, $c.Length)
  Write-Output $c.Substring($idx, $end - $idx)
}
Write-Output ""
Write-Output "=== zotseek section (comparison) ==="
$idx2 = $c.IndexOf('"zotseek@zotero.org"')
if ($idx2 -ge 0) {
  $end2 = [Math]::Min($idx2 + 1500, $c.Length)
  Write-Output $c.Substring($idx2, $end2 - $idx2)
}
