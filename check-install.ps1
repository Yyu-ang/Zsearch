# --- 路径自动解析：不硬编码用户名 / Zotero profile / 项目绝对路径 ---
$RepoRoot = $PSScriptRoot
$ZoteroProfilesRoot = Join-Path $env:APPDATA 'Zotero\Zotero\Profiles'
$ZoteroProfile = Get-ChildItem $ZoteroProfilesRoot -Directory -Filter '*.default' -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ZoteroProfile) { Write-Error "未找到 Zotero profile：$ZoteroProfilesRoot"; exit 1 }
$ProfileDir = $ZoteroProfile.FullName

$lz4 = "$ProfileDir\addonStartup.json.lz4"
$tmpOut = "$env:TEMP\zsearch-addonStartup.json"
if (Test-Path $lz4) {
  python -c "import lz4.block,sys; data=open(r'$lz4','rb').read(); out=lz4.block.decompress(data[8:]); open(r'$tmpOut','wb').write(out)" 2>&1
  if (Test-Path $tmpOut) {
    $c = Get-Content $tmpOut -Raw
    if ($c -match "zsearch") {
      Write-Output "FOUND zsearch in addonStartup"
      $idx = $c.IndexOf("zsearch")
      Write-Output $c.Substring([Math]::Max(0,$idx-100), 500)
    } else {
      Write-Output "NOT in addonStartup"
    }
  }
} else {
  Write-Output "addonStartup file missing"
}
Write-Output "---extensions.json---"
$ext = "$ProfileDir\extensions.json"
$c2 = Get-Content $ext -Raw -ErrorAction SilentlyContinue
if ($c2 -match "zsearch") {
  Write-Output "FOUND in extensions.json"
} else {
  Write-Output "NOT in extensions.json"
}
