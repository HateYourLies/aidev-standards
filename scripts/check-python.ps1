# 校验“Python 解释器路径”是否存在（对应《项目开发规范》三第 2 条）
# 路径默认与 AGENTS.md“零、统一信息管理”第 3 条一致，可被仓库根目录的 local.env 覆盖。

param(
    # 待校验的 Python 解释器路径，默认取规范中登记的值
    [string]$PythonExe = "D:\Dev\Python\Python3.12.10\python.exe"
)

# 若存在 local.env 且其中定义了 PYTHON_EXE，则优先使用（配置与代码分离，规范六第 7 条）
$localEnv = Join-Path $PSScriptRoot "..\local.env"
if (Test-Path $localEnv) {
    Get-Content $localEnv | ForEach-Object {
        if ($_ -match '^\s*PYTHON_EXE\s*=\s*(.+?)\s*$') {
            $PythonExe = $Matches[1]
        }
    }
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
