# aidev-standards 一键部署脚本
# 功能：将规范仓库的分层资产部署到本机，实现换设备后一条命令恢复
# 对应 README.md 的“部署”章节；脚本幂等，可重复执行。

[CmdletBinding()]
param()

# 定位仓库根目录（本脚本所在目录）
$RepoRoot = $PSScriptRoot

# 读取 local.env（若存在）中的设备相关值，与代码/脚本分离（规范六第 7 条）
$localEnvPath = Join-Path $RepoRoot "local.env"
$PythonExe = "D:\Dev\Python\Python3.12.10\python.exe"
if (Test-Path $localEnvPath) {
    Get-Content $localEnvPath | ForEach-Object {
        if ($_ -match '^\s*PYTHON_EXE\s*=\s*(.+?)\s*$') { $PythonExe = $Matches[1] }
    }
}

# 确定 DSH 主目录（AGENTS.md 与 skills 的目标位置）
$DshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE ".dsh" }

Write-Host "== 1/4 校验 Python 解释器路径 =="
if (Test-Path $PythonExe) {
    Write-Host "  通过：$PythonExe"
}
else {
    Write-Host "  失败：$PythonExe 不存在，请先修正 local.env 或 AGENTS.md" -ForegroundColor Red
    exit 1
}

Write-Host "== 2/4 部署全局规则 AGENTS.md =="
$targetAgents = Join-Path $DshHome "AGENTS.md"
$sourceAgents = Join-Path $RepoRoot "AGENTS.md"
New-Item -ItemType Directory -Path $DshHome -Force | Out-Null
Copy-Item -Path $sourceAgents -Destination $targetAgents -Force
Write-Host "  已复制 -> $targetAgents"

Write-Host "== 3/4 部署 skills 到用户技能目录 =="
$skillsSource = Join-Path $RepoRoot "skills"
$skillsTarget = Join-Path $DshHome "skills"
New-Item -ItemType Directory -Path $skillsTarget -Force | Out-Null
Get-ChildItem -Path $skillsSource -Directory | ForEach-Object {
    $dest = Join-Path $skillsTarget $_.Name
    # 先删除已存在的目标目录，避免 Copy-Item -Recurse 在目标已存在时把源目录嵌套复制进去（保证幂等覆盖）
    if (Test-Path $dest) { Remove-Item -Path $dest -Recurse -Force }
    Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
    Write-Host "  已部署技能: $($_.Name) -> $dest"
}

Write-Host "== 4/4 配置 git hook 模板 =="
$gitTemplateDir = Join-Path $RepoRoot "git"
git config --global init.templateDir $gitTemplateDir
Write-Host "  已设置 init.templateDir -> $gitTemplateDir"

Write-Host ""
Write-Host "部署完成。" -ForegroundColor Green
Write-Host "  - 全局规则已生效于新会话（AGENTS.md）"
Write-Host "  - 技能已安装：project-init、commit-code、doc-new"
Write-Host "  - git 模板已配置：新仓库自动带 commit-msg 校验 hook"
Write-Host ""
Write-Host "可选：安装“规范审查员”agent 预设。请在 Harness 中执行或在 Plugins 界面 Add plugin 指向："
Write-Host "  $RepoRoot\preset"
