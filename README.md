# agy-dotfiles

个人 Antigravity 自定义 **Plugins** 与 **Skills** 同步仓库，跨 macOS / Linux 机器复用。

## 目录结构

- `plugins/`：自建规则与工作流插件（`working-style-rules`、`writing-style-rules`）
- `skills/`：自建独立技能（`research-innovation`）
- `marketplace-plugins.txt`：官方 Marketplace 插件清单（由 `setup.sh` 自动通过 `agy plugin install` 安装）
- `setup.sh`：一键将本仓库的 plugins 与 skills 软链接到 `~/.gemini/config/` 并安装商店插件

> 不包含 `~/.gemini/config/config.json`、`hooks.json`、Orca 本机软链接以及任何密钥或运行态数据。

## 新机器接入

```bash
git clone git@github.com:muzenc/agy-dotfiles.git ~/agy-dotfiles
cd ~/agy-dotfiles
./setup.sh
```

*(若目标机器已有同名旧目录，`setup.sh` 会先自动备份到 `~/.gemini/config/.agy-dotfiles-backup/` 再建立软链接。)*

## 日常同步

- **拉取最新配置：**
  ```bash
  git -C ~/agy-dotfiles pull --rebase
  # 如果远端新增了新的 plugin 或 skill 目录，再补跑一次：
  ~/agy-dotfiles/setup.sh --skip-marketplace
  ```
- **推送本地修改：**
  ```bash
  cd ~/agy-dotfiles
  git add -A && git commit -m "update plugins/skills" && git push
  ```
