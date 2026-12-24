# --- 路径自动解析：不硬编码用户名 / Zotero profile / 项目绝对路径 ---
$RepoRoot = $PSScriptRoot
$ZoteroProfilesRoot = Join-Path $env:APPDATA 'Zotero\Zotero\Profiles'
$ZoteroProfile = Get-ChildItem $ZoteroProfilesRoot -Directory -Filter '*.default' -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ZoteroProfile) { Write-Error "未找到 Zotero profile：$ZoteroProfilesRoot"; exit 1 }
$ProfileDir = $ZoteroProfile.FullName

$userJs = "$ProfileDir\user.js"
$content = @"
// Auto-enable sideloaded plugins (set scope to 0 = nowhere auto-disabled)
user_pref("extensions.autoDisableScopes", 0);
user_pref("extensions.enabledScopes", 15);
// Allow unsigned plugins (Zotero 7+ default is false but be explicit)
user_pref("xpinstall.signatures.required", false);
// Don't show install confirmation dialog for sideloaded
user_pref("extensions.silentInstallScopes", 15);
"@
if (Test-Path $userJs) {
  Add-Content -Path $userJs -Value "`n$content"
} else {
  Set-Content -Path $userJs -Value $content -Encoding UTF8
}
Write-Output "user.js written:"
Get-Content $userJs | Out-String
