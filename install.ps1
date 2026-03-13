#!/usr/bin/env pwsh
# multi-perspective-agents installer for Windows

$agentsDir = "$env:USERPROFILE\.claude\agents"
$skillsDir = "$env:USERPROFILE\.claude\skills\team-investigation"
$sourceAgents = "$PSScriptRoot\agents"
$sourceSkills = "$PSScriptRoot\skills\team-investigation"

Write-Host ""
Write-Host "=== multi-perspective-agents installer ===" -ForegroundColor Cyan
Write-Host ""

# Check Claude Code
try {
    $version = claude --version 2>$null
    Write-Host "[OK] Claude Code: $version" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Claude Code が見つかりません。" -ForegroundColor Red
    exit 1
}

# --- Agents ---
Write-Host ""
Write-Host "--- Agents ---" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $agentsDir | Out-Null

$agents = Get-ChildItem "$sourceAgents\*.md"
$count = 0
foreach ($agent in $agents) {
    $dest = Join-Path $agentsDir $agent.Name
    if (Test-Path $dest) {
        Write-Host "[SKIP] $($agent.Name) は既に存在。上書き? (y/N): " -NoNewline -ForegroundColor Yellow
        $answer = Read-Host
        if ($answer -ne "y") { continue }
    }
    Copy-Item $agent.FullName $dest
    Write-Host "[OK] $($agent.Name)" -ForegroundColor Green
    $count++
}

# --- Skills ---
Write-Host ""
Write-Host "--- Skills ---" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $skillsDir | Out-Null

$skillFile = "$sourceSkills\SKILL.md"
$destSkill = "$skillsDir\SKILL.md"
if (Test-Path $destSkill) {
    Write-Host "[SKIP] team-investigation SKILL.md は既に存在。上書き? (y/N): " -NoNewline -ForegroundColor Yellow
    $answer = Read-Host
    if ($answer -eq "y") {
        Copy-Item $skillFile $destSkill
        Write-Host "[OK] team-investigation/SKILL.md" -ForegroundColor Green
        $count++
    }
} else {
    Copy-Item $skillFile $destSkill
    Write-Host "[OK] team-investigation/SKILL.md" -ForegroundColor Green
    $count++
}

Write-Host ""
Write-Host "=== 完了 ($count ファイル) ===" -ForegroundColor Cyan
Write-Host "確認: claude agents" -ForegroundColor Gray
Write-Host ""
