# 自测 check-python.ps1：真实存在的路径应通过，不存在的路径应失败
# 对应《项目开发规范》九第 1 条（代码生成后进行测试）

# 定位被测脚本
$script = Join-Path $PSScriptRoot "..\scripts\check-python.ps1"

# 用例 1：真实存在的 Python 解释器路径，期望返回 0
# 真实路径来源：环境变量 PYTHON_EXE > local.env 的 PYTHON_EXE > PATH 中的 python（不写死具体路径）
$realPython = $env:PYTHON_EXE
if (-not $realPython) {
    $localEnv = Join-Path $PSScriptRoot "..\local.env"
    if (Test-Path $localEnv) {
        Get-Content $localEnv | ForEach-Object {
            if ($_ -match '^\s*PYTHON_EXE\s*=\s*(.+?)\s*$') { $realPython = $Matches[1] }
        }
    }
}
if (-not $realPython) {
    $realPython = (Get-Command python -ErrorAction SilentlyContinue).Source
}
if ($realPython) {
    Write-Host "用例 1：真实 Python 路径应通过"
    & $script -PythonExe $realPython
    if ($LASTEXITCODE -eq 0) { Write-Host "  通过" -ForegroundColor Green }
    else { Write-Host "  失败" -ForegroundColor Red; exit 1 }
}
else {
    Write-Host "用例 1：未找到真实 Python 路径，跳过" -ForegroundColor Yellow
}

# 用例 2：不存在的路径，期望返回非 0
Write-Host "用例 2：不存在的路径应失败"
& $script -PythonExe "D:\不存在的路径\python.exe"
if ($LASTEXITCODE -ne 0) { Write-Host "  通过（正确失败）" -ForegroundColor Green }
else { Write-Host "  失败" -ForegroundColor Red; exit 1 }

Write-Host "全部用例通过" -ForegroundColor Green
