# 校验提交信息格式：“类型: 简述”，类型限定为新增、修复、文档、重构、测试、配置
# 对应《项目开发规范》二第 10 条；可手动调用，或由 git hooks 模板调用。

param(
    # 待校验的提交信息，必填
    [Parameter(Mandatory = $true)]
    [string]$Message
)

# 允许的提交类型（与规范二第 10 条保持一致）
$validTypes = @("新增", "修复", "文档", "重构", "测试", "配置")

# 逐个匹配类型前缀，命中即视为格式正确
$matched = $false
foreach ($type in $validTypes) {
    if ($Message -match "^$type\s*:\s*.+") {
        $matched = $true
        break
    }
}

# 输出校验结果
if ($matched) {
    Write-Output "通过：提交信息格式正确 -> $Message"
    exit 0
}
else {
    Write-Error "失败：提交信息格式错误 -> $Message"
    Write-Output "应为“类型: 简述”，类型限定为：新增、修复、文档、重构、测试、配置"
    exit 1
}
