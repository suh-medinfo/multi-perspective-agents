#!/usr/bin/env pwsh
# multi-perspective-agents installer for Windows (PowerShell)

$agentsDir = "$env:USERPROFILE\.claude\agents"
$sourceDir = "$PSScriptRoot\agents"

Write-Host ""
Write-Host "=== multi-perspective-agents installer ===" -ForegroundColor Cyan
Write-Host ""

# Check Claude Code
try {
    $version = claude --version 2>$null
    Write-Host "[OK] Claude Code: $version" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Claude Code が見つかりません。先にインストールしてください。" -ForegroundColor Red
    exit 1
}

# Create directory
if (-not (Test-Path $agentsDir)) {
    New-Item -ItemType Directory -Force -Path $agentsDir | Out-Null
    Write-Host "[OK] ディレクトリ作成: $agentsDir" -ForegroundColor Green
} else {
    Write-Host "[OK] ディレクトリ確認: $agentsDir" -ForegroundColor Green
}

# Copy agents
$agents = Get-ChildItem "$sourceDir\*.md"
$count = 0
foreach ($agent in $agents) {
    $dest = Join-Path $agentsDir $agent.Name
    if (Test-Path $dest) {
        Write-Host "[SKIP] $($agent.Name) は既に存在します。上書きしますか? (y/N): " -NoNewline -ForegroundColor Yellow
        $answer = Read-Host
        if ($answer -ne "y") {
            Write-Host "       スキップしました" -ForegroundColor Yellow
            continue
        }
    }
    Copy-Item $agent.FullName $dest
    Write-Host "[OK] $($agent.Name) をインストール" -ForegroundColor Green
    $count++
}

Write-Host ""
Write-Host "=== インストール完了 ($count ファイル) ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "確認コマンド: claude agents" -ForegroundColor Gray
Write-Host ""
