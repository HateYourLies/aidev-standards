# 部署与跨设备说明

## 一、设计目标

《项目开发规范》原是一份人工文档，靠“每次让 AI 读”来生效，存在注入成本高、长对话漂移、无强制力三个问题。本仓库把它改造成“配置即代码”：

- 一个 Git 仓库作为唯一事实来源（版本化、可追溯、可回滚）；
- 一条 `install.ps1` 作为唯一部署入口（幂等、可重复）；
- 设备相关值隔离到 `local.env`（不入库）。

## 二、分层机制与对应文件

| 规范性质 | 代表条款 | 承接机制 | 文件 |
|---|---|---|---|
| 约束型（每次遵守） | 称呼、中文、Python 路径、Git 身份 | 全局规则注入 | `AGENTS.md` |
| 流程型（按步骤执行） | 项目初始化、提交、带时间戳文档 | 技能按需加载 | `skills/*/SKILL.md` |
| 角色把关 | 审查注释/命名/质量/模块化 | agent 预设 | `preset/` |
| 可自动检查 | 提交信息格式、Python 路径 | 脚本 + git hook | `scripts/`、`git/hooks/` |

## 三、部署细节

### 1. 全局规则

`install.ps1` 把 `AGENTS.md` 复制到 DSH 主目录（`$env:DSH_HOME` 或 `~/.dsh`）。新会话自动注入，属于约束型条款的承载位置。

### 2. 用户技能

`install.ps1` 把 `skills/` 下每个目录复制到 `<dshHome>/skills/`。技能由 DSH 的文件系统扫描器发现，只扫描顶层目录，每个技能目录含一个 `SKILL.md`（YAML frontmatter 的 `name` + `description`）。

### 3. git hook 模板

`install.ps1` 执行 `git config --global init.templateDir <repo>/git`。之后新建的仓库会自动带上 `commit-msg` hook，在提交时强制校验“类型: 简述”格式。

> 注意：Git 用户信息不在全局配置（规范二第 7 条“只在项目目录内配置，不修改全局配置”），由 `project-init` 技能在每次新建项目时于项目内配置。

### 4. agent 预设（可选）

`preset/` 是一个 DSH bundle，声明了“规范审查员”预设（persona + 文件读取/搜索/命令工具）。安装方式：

- 在 Harness 会话中通过 `plugin_manager` 的 `install_bundle` 安装，`target` 指向 `preset/` 绝对目录；
- 或在 **Plugins** 界面选择 **Add plugin** 指向 `preset/` 目录。

bundle 安装需 Full access 或批准；安装后新会话即可选择该预设。

## 四、设备差异值处理

`local.env`（不入库，仅提交 `local.env.example`）集中存放个人/设备真实值：

```
USER_NAME=<你的称呼>
OS_NAME=<你的操作系统>
PYTHON_EXE=<Python 解释器完整路径>
GIT_USERNAME=<你的 Git 用户名>
GIT_EMAIL=<你的 Git 邮箱>
```

换设备后只需：

1. `Copy-Item local.env.example local.env`；
2. 将 5 项全部改为当前设备的真实值；
3. 运行 `install.ps1`，脚本会自动把真实值替换进 `AGENTS.md` 与 skills 的 `{{...}}` 占位符。

仓库内只保留占位符模板，不存放任何个人/设备真实值；其余文件零改动。

## 五、幂等性与升级

- `install.ps1` 全程使用 `-Force` 覆盖，重复运行结果一致，不产生重复项。
- 规范升级流程：`git pull` → 重跑 `install.ps1`。
- 历史版本可回滚：`git checkout <tag>` → 重跑 `install.ps1`。

## 六、未覆盖项

- 记忆（MemSearch）的跨设备同步不在本仓库范围内，如需同步需另行迁移记忆目录。
- Git 身份与 Python 路径等个人/设备信息不出现在仓库内：仓库只保留 `{{...}}` 占位符，真实值在部署时由 `local.env` 注入（规范六第 7 条）。
