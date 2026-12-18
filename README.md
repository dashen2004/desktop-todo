# 桌面待办

[![下载 v1.0 · Download v1.0](https://img.shields.io/badge/Windows-下载%20%2F%20Download%20v1.0-2457BB)](https://github.com/dashen2004/desktop-todo/releases/download/v1.0/desktop-todo-v1.0.zip)

**中文** · [English](README.en.md) · [发布记录](https://github.com/dashen2004/desktop-todo/releases)

桌面待办是一款轻量的 Windows 便签。登录后，它会自动出现在主屏幕右上角并保持置顶，方便你接着做上次没完成的事。

### 安装

1. [下载 Windows ZIP](https://github.com/dashen2004/desktop-todo/releases/download/v1.0/desktop-todo-v1.0.zip) 并解压。
2. 双击解压出来的 `Install.cmd`。安装后可通过桌面上的 **Desktop Todo** 快捷方式打开。

### 使用

| 操作 | 怎么做 |
| --- | --- |
| 添加 | 点击顶部的 **＋ 添加**。 |
| 编辑 | 直接点击条目文字，修改后会自动保存。 |
| 排序 | 按住左侧编号拖到目标行，列表会自动重新编号。 |
| 删除 | 点击对应条目右侧的 **删除**。 |

每条待办保存为一行纯文本。文件位于 `%LOCALAPPDATA%\DesktopTodo\待办.txt`。

如需关闭登录自启动，按 **Win + R**，输入 `shell:startup`，删除文件夹里的 **Desktop Todo** 快捷方式。
