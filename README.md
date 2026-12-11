# aidev-standards

将《项目开发规范》统一化为“配置即代码”，以本仓库作为唯一事实来源，通过一条命令部署到任意设备，实现开发规范的跨设备一键复用。

## 目录结构

```
aidev-standards/
├── AGENTS.md              # 全局规则（约束型条款，部署到 ~/.dsh/AGENTS.md）
├── skills/                # 用户技能（流程型条款，部署到 ~/.dsh/skills/）
│   ├── project-init/      #   项目初始化（规范二 1–8 条）
│   ├── commit-code/       #   代码提交（规范二 9–10 条）
│   └── doc-new/           #   带时间戳的新文档（规范八 3 条）
├── preset/                # agent 预设 bundle（“规范审查员”角色）
├── git/hooks/             # git 模板 hook（commit-msg 格式校验）
├── scripts/               # 校验脚本（Python 路径、提交信息格式）
├── install.ps1            # 一键部署入口（幂等）
├── local.env.example      # 设备相关值模板（复制为 local.env 后填写）
├── docs/                  # 文档
└── tests/                 # 脚本自测
```

## 分层资产与落点

| 分层 | 承载文件 | 部署方式 |
|---|---|---|
| 约束型（称呼、中文、Python 路径） | `AGENTS.md` | 复制到 `~/.dsh/AGENTS.md` |
| 流程型（初始化、提交、文档） | `skills/*/SKILL.md` | 复制到 `~/.dsh/skills/` |
| 角色把关（代码审查员） | `preset/` | 安装为 DSH bundle |
| 自动化兜底（格式校验） | `git/hooks/` + `scripts/` | `git init.templateDir` + 直接调用 |

## 部署（换设备后三步恢复）

```powershell
# 1. 装好 DeepSeek Harness（一次）
# 2. 拉取规范仓库
git clone https://github.com/HateYourLies/aidev-standards.git
# 3. 一键部署
cd aidev-standards
.\install.ps1
```

`install.ps1` 幂等，可重复执行；升级规范只需 `git pull` 后重跑一次。

### 设备差异值

个人/设备真实值不进入仓库，而是集中在 `local.env`（不入库，仅提交 `local.env.example` 模板）。换设备后复制 `local.env.example` 为 `local.env`，填写 `USER_NAME`、`OS_NAME`、`PYTHON_EXE`、`GIT_USERNAME`、`GIT_EMAIL` 五项真实值，再运行 `install.ps1`：脚本会自动把这些值替换进 `AGENTS.md` 与 skills 的 `{{...}}` 占位符。无需改动其他任何文件。

### 安装“规范审查员”预设（可选）

在 Harness 中通过 `plugin_manager` 安装，或在 **Plugins** 界面选择 **Add plugin** 指向 `preset/` 目录。

## 提交规范

- 一次提交只含一个功能或一项修复；
- 提交信息格式：`类型: 简述`，类型限定为 `新增`、`修复`、`文档`、`重构`、`测试`、`配置`。

## 说明

本仓库自身的开发同样遵循仓库内的 `AGENTS.md` 规范。
