<#
.SYNOPSIS
  从本仓库还原已备份的 agent skills。

.DESCRIPTION
  默认把 skills/ 下的每个 skill 同时安装到 Claude (~/.claude/skills) 和
  Reasonix (%APPDATA%/reasonix/skills) 两个目录，同名目录会被覆盖。

.EXAMPLE
  .\install.ps1
  .\install.ps1 -Target reasonix
  .\install.ps1 -Skills si-remember,writing-plans
  .\install.ps1 -List
#>
[CmdletBinding()]
param(
  [ValidateSet('both', 'claude', 'reasonix')]
  [string]$Target = 'both',

  [string[]]$Skills,

  [switch]$List,

  # 额外/自定义的安装目录，指定后只装到这里（忽略 -Target）
  [string]$Destination
)

$ErrorActionPreference = 'Stop'
$repoSkills = Join-Path $PSScriptRoot 'skills'
if (-not (Test-Path $repoSkills)) { throw "找不到 skills 目录: $repoSkills" }

$available = Get-ChildItem -Path $repoSkills -Directory | Sort-Object Name

if ($List) {
  $available | ForEach-Object { Write-Host $_.Name }
  return
}

$selected = if ($Skills) {
  foreach ($s in $Skills) {
    $dir = $available | Where-Object { $_.Name -eq $s }
    if (-not $dir) { throw "仓库里没有 skill: $s" }
    $dir
  }
} else { $available }

$destinations = if ($Destination) {
  @($Destination)
} else {
  $list = @()
  if ($Target -in @('both', 'claude'))   { $list += Join-Path $HOME '.claude\skills' }
  if ($Target -in @('both', 'reasonix')) { $list += Join-Path $env:APPDATA 'reasonix\skills' }
  $list
}

foreach ($dest in $destinations) {
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  foreach ($skill in $selected) {
    $targetPath = Join-Path $dest $skill.Name
    if (Test-Path $targetPath) { Remove-Item -Recurse -Force $targetPath }
    Copy-Item -Recurse -Force $skill.FullName $targetPath
    Write-Host ("  installed {0,-32} -> {1}" -f $skill.Name, $dest)
  }
}

Write-Host ""
Write-Host ("完成：{0} 个 skill，{1} 个目录。" -f $selected.Count, $destinations.Count)
