# ABI-DOS 简体中文汉化 · 一键安装
#
#   1) 自动定位游戏目录（也可手动指定：-GamePath "D:\...\ABI-DOS"）
#   2) 备份 language.ini 与 NanumGothic-ExtraBold.ttf
#   3) 覆盖为汉化版
#
# 用法：
#   powershell -ExecutionPolicy Bypass -File install.ps1
#   powershell -ExecutionPolicy Bypass -File install.ps1 -GamePath "D:\SteamLibrary\steamapps\common\ABI-DOS"
param([string]$GamePath = "")

$ErrorActionPreference = "Stop"
$DIRNAME = "ABI-DOS"

function Find-GameDir {
    $cands = New-Object System.Collections.Generic.List[string]

    $steam = $null
    foreach ($k in @("HKCU:\Software\Valve\Steam", "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam")) {
        if (Test-Path $k) {
            $p = (Get-ItemProperty $k -ErrorAction SilentlyContinue).SteamPath
            if (-not $p) { $p = (Get-ItemProperty $k -ErrorAction SilentlyContinue).InstallPath }
            if ($p) { $steam = $p; break }
        }
    }
    if ($steam) {
        $steam = $steam -replace '/', '\'
        $vdf = Join-Path $steam "steamapps\libraryfolders.vdf"
        if (Test-Path $vdf) {
            foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $lib = $m.Groups[1].Value -replace '\\\\', '\'
                $cands.Add((Join-Path $lib "steamapps\common\$DIRNAME"))
            }
        }
        $cands.Add((Join-Path $steam "steamapps\common\$DIRNAME"))
    }

    foreach ($d in @("C:", "D:", "E:", "F:")) {
        $cands.Add("$d\SteamLibrary\steamapps\common\$DIRNAME")
        $cands.Add("$d\Steam\steamapps\common\$DIRNAME")
        $cands.Add("$d\Program Files (x86)\Steam\steamapps\common\$DIRNAME")
    }

    foreach ($c in $cands) {
        if (Test-Path (Join-Path $c "ABI-DOS.exe")) { return $c }
    }
    return $null
}

if ($GamePath -and (Test-Path (Join-Path $GamePath "ABI-DOS.exe"))) {
    $game = $GamePath
} else {
    $game = Find-GameDir
}
if (-not $game) {
    Write-Host "没找到 ABI-DOS 安装目录。" -ForegroundColor Red
    Write-Host "请手动指定，例如：" -ForegroundColor Yellow
    Write-Host '  powershell -ExecutionPolicy Bypass -File install.ps1 -GamePath "D:\SteamLibrary\steamapps\common\ABI-DOS"' -ForegroundColor Yellow
    exit 1
}
Write-Host "游戏目录：$game" -ForegroundColor Cyan

$srcIni  = Join-Path $PSScriptRoot "language.ini"
$srcFont = Join-Path $PSScriptRoot "zh-subset.ttf"
if (-not (Test-Path $srcIni))  { Write-Host "缺少 language.ini" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $srcFont)) { Write-Host "缺少 zh-subset.ttf" -ForegroundColor Red; exit 1 }

# ---------- 1. language.ini ----------
$dstIni = Join-Path $game "language.ini"
$bakIni = Join-Path $game "language.ini.original"
if (-not (Test-Path $bakIni)) {
    Copy-Item $dstIni $bakIni
    Write-Host "[1/2] 已备份原 language.ini -> language.ini.original" -ForegroundColor DarkGray
}
Copy-Item $srcIni $dstIni -Force
if ((Get-FileHash $srcIni).Hash -eq (Get-FileHash $dstIni).Hash) {
    Write-Host "[1/2] language.ini 安装完成（哈希校验通过）" -ForegroundColor Green
} else { Write-Host "[1/2] language.ini 校验失败" -ForegroundColor Red; exit 1 }

# ---------- 2. 字体 ----------
# 注意：必须叫 NanumGothic-ExtraBold.ttf，游戏按这个名字加载
$dstFont = Join-Path $game "NanumGothic-ExtraBold.ttf"
$bakFont = Join-Path $game "NanumGothic-ExtraBold.ttf.original"
if (-not (Test-Path $bakFont)) {
    Copy-Item $dstFont $bakFont
    Write-Host "[2/2] 已备份原韩文字体" -ForegroundColor DarkGray
}
Copy-Item $srcFont $dstFont -Force
if ((Get-FileHash $srcFont).Hash -eq (Get-FileHash $dstFont).Hash) {
    Write-Host "[2/2] 字体安装完成（$([math]::Round((Get-Item $dstFont).Length/1KB)) KB 中文字体）" -ForegroundColor Green
} else { Write-Host "[2/2] 字体校验失败" -ForegroundColor Red }

Write-Host ""
Write-Host "安装完成！启动游戏 -> SETUP -> 点语言按钮「中文」" -ForegroundColor Cyan
Write-Host "想切回英文：同一个界面点 English，随时可切。" -ForegroundColor Cyan
Write-Host "完全还原原版：运行 uninstall.ps1" -ForegroundColor Cyan
