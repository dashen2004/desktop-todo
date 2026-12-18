# Desktop Todo

[![Download v1.0](https://img.shields.io/badge/Windows-Download%20v1.0-2457BB)](https://github.com/dashen2004/desktop-todo/releases/download/v1.0/desktop-todo-v1.0.zip)

[中文](README.md) · **English** · [Releases](https://github.com/dashen2004/desktop-todo/releases)

Desktop Todo is a lightweight Windows notepad for tasks. It opens in the upper-right corner of your primary display when you sign in and stays on top so you can pick up where you left off.

### Install

1. [Download the Windows ZIP](https://github.com/dashen2004/desktop-todo/releases/download/v1.0/desktop-todo-v1.0.zip) and extract it.
2. Double-click `Install.cmd` in the extracted folder. Use the **Desktop Todo** desktop shortcut to reopen the app.

### Use

The app interface is in Chinese.

| Action | How to do it |
| --- | --- |
| Add | Click **＋ 添加** (Add) at the top. |
| Edit | Click the task text and type. Changes save automatically. |
| Reorder | Drag the number on the left to the target row. Tasks renumber automatically. |
| Delete | Click **删除** (Delete) on the right of the task. |

Tasks are stored as plain text, one per line, in `%LOCALAPPDATA%\DesktopTodo\待办.txt`.

To disable launch at sign-in, press **Win + R**, enter `shell:startup`, and remove the **Desktop Todo** shortcut from that folder.
