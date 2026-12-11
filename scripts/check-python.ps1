# 校验“Python 解释器路径”是否存在（对应《项目开发规范》三第 2 条）
# 路径默认与 AGENTS.md“零、统一信息管理”第 3 条一致，可被仓库根目录的 local.env 覆盖。

param(
    # 待校验的 Python 解释器路径；未指定时从仓库根目录的 local.env 读取 PYTHON_EXE
    [string]$PythonExe = ""
)

# 未通过参数指定时，从 local.env 读取 PYTHON_EXE（配置与代码分离，规范六第 7 条）
if (-not $PythonExe) {
    $localEnv = Join-Path $PSScriptRoot "..\local.env"
    if (Test-Path $localEnv) {
        Get-Content $localEnv | ForEach-Object {
            if ($_ -match '^\s*PYTHON_EXE\s*=\s*(.+?)\s*$') {
                $PythonExe = $Matches[1]
            }
        }
    }
}

# 仍未取得路径时，给出明确提示并退出
if (-not $PythonExe) {
    Write-Error "未指定 Python 解释器路径，且 local.env 中未定义 PYTHON_EXE。"
    exit 2
}

# 校验路径是否存在，给出明确结论
if (Test-Path $PythonExe) {
    Write-Output "通过：Python 解释器路径存在 -> $PythonExe"
    exit 0
}
else {
    Write-Error "失败：Python 解释器路径不存在 -> $PythonExe"
    Write-Output "请在 AGENTS.md 零、统一信息管理第 3 条登记正确路径，或在 local.env 中设置 PYTHON_EXE 后重试。"
    exit 1
}
