# aidev-standards 一键部署脚本
# 功能：将规范仓库的分层资产部署到本机，实现换设备后一条命令恢复
# 对应 README.md 的“部署”章节；脚本幂等，可重复执行。
# 部署时读取 local.env 中的真实值，替换 AGENTS.md 与 skills 里的 {{...}} 占位符，
# 保证仓库内不存放任何个人/设备真实信息（规范六第 7 条：配置与代码分离）。

[CmdletBinding()]
param()

# 定位仓库根目录（本脚本所在目录）
$RepoRoot = $PSScriptRoot

# ---- 读取并校验 local.env（必填，真实值不入库）----
$localEnvPath = Join-Path $RepoRoot "local.env"
if (-not (Test-Path $localEnvPath)) {
    Write-Host "缺少 local.env。请先复制 local.env.example 为 local.env 并填写真实值，再重新运行本脚本。" -ForegroundColor Red
    exit 1
}

# 解析 local.env 中的键值对（忽略空行与 # 注释行）
$cfg = @{}
Get-Content $localEnvPath | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith('#')) {
        if ($line -match '^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.+?)\s*$') {
            $cfg[$Matches[1]] = $Matches[2]
        }
    }
}

# 必填 5 项：对应 AGENTS.md“零、统一信息管理”第 1–5 条
$requiredKeys = @('USER_NAME', 'OS_NAME', 'PYTHON_EXE', 'GIT_USERNAME', 'GIT_EMAIL')
foreach ($key in $requiredKeys) {
    $val = $cfg[$key]
    # 值缺失，或仍保留 <...> / {{...}} 占位符，均视为未填写
    if ([string]::IsNullOrWhiteSpace($val) -or $val -match '[<>{]') {
        Write-Host "local.env 中的 $key 未填写有效值，请填写真实值后重新运行本脚本。" -ForegroundColor Red
        exit 1
    }
}

# 统一 UTF-8（无 BOM）编码，供写文件复用
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

Write-Host "== 1/4 校验 Python 解释器路径 =="
if (Test-Path $cfg['PYTHON_EXE']) {
    Write-Host "  通过：$($cfg['PYTHON_EXE'])"
}
else {
    Write-Host "  失败：$($cfg['PYTHON_EXE']) 不存在，请先修正 local.env 中的 PYTHON_EXE" -ForegroundColor Red
    exit 1
}

# 确定 DSH 主目录（AGENTS.md 与 skills 的目标位置）
$DshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE ".dsh" }

# ---- 占位符替换函数：把 {{KEY}} 替换为 local.env 中的真实值 ----
function Replace-Placeholders {
    param([string]$Text)
    $result = $Text
    foreach ($key in $requiredKeys) {
        $result = $result.Replace("{{$key}}", $cfg[$key])
    }
    return $result
}

Write-Host "== 2/4 部署全局规则 AGENTS.md =="
$targetAgents = Join-Path $DshHome "AGENTS.md"
$sourceAgents = Join-Path $RepoRoot "AGENTS.md"
New-Item -ItemType Directory -Path $DshHome -Force | Out-Null
$agentsText = [System.IO.File]::ReadAllText($sourceAgents, [System.Text.Encoding]::UTF8)
$agentsText = Replace-Placeholders -Text $agentsText
# 若替换后仍残留占位符，说明模板有未覆盖的 key，中止并提示
if ($agentsText -match '\{\{') {
    Write-Host "  AGENTS.md 替换后仍残留 {{...}} 占位符，请检查模板。" -ForegroundColor Red
    exit 1
}
[System.IO.File]::WriteAllText($targetAgents, $agentsText, $utf8NoBom)
Write-Host "  已写入（含真实值）-> $targetAgents"

Write-Host "== 3/4 部署 skills 到用户技能目录 =="
$skillsSource = Join-Path $RepoRoot "skills"
$skillsTarget = Join-Path $DshHome "skills"
New-Item -ItemType Directory -Path $skillsTarget -Force | Out-Null
Get-ChildItem -Path $skillsSource -Directory | ForEach-Object {
    $destDir = Join-Path $skillsTarget $_.Name
    # 先删除已存在的目标目录，避免 Copy-Item -Recurse 在目标已存在时把源目录嵌套复制进去（保证幂等覆盖）
    if (Test-Path $destDir) { Remove-Item -Path $destDir -Recurse -Force }
    New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    # 逐文件复制；对 SKILL.md 做占位符替换，其余文件原样复制
    Get-ChildItem -Path $_.FullName -File | ForEach-Object {
        $destFile = Join-Path $destDir $_.Name
        if ($_.Name -eq 'SKILL.md') {
            $skillText = [System.IO.File]::ReadAllText($_.FullName, [System.Text.Encoding]::UTF8)
            $skillText = Replace-Placeholders -Text $skillText
            [System.IO.File]::WriteAllText($destFile, $skillText, $utf8NoBom)
        }
        else {
            Copy-Item -Path $_.FullName -Destination $destFile -Force
        }
    }
    Write-Host "  已部署技能: $($_.Name) -> $destDir"
}

Write-Host "== 4/4 配置 git hook 模板 =="
$gitTemplateDir = Join-Path $RepoRoot "git"
git config --global init.templateDir $gitTemplateDir
Write-Host "  已设置 init.templateDir -> $gitTemplateDir"

Write-Host ""
Write-Host "部署完成。" -ForegroundColor Green
Write-Host "  - 全局规则已生效于新会话（AGENTS.md，已注入 local.env 真实值）"
Write-Host "  - 技能已安装：project-init、commit-code、doc-new（已注入 local.env 真实值）"
Write-Host "  - git 模板已配置：新仓库自动带 commit-msg 校验 hook"
Write-Host ""
Write-Host "可选：安装“规范审查员”agent 预设。请在 Harness 中执行或在 Plugins 界面 Add plugin 指向："
Write-Host "  $RepoRoot\preset"
