# Pixel Notebook

![C++](https://img.shields.io/badge/C%2B%2B-17-blue?style=flat-square&logo=c%2B%2B)
![Qt](https://img.shields.io/badge/Qt-6.5+-green?style=flat-square&logo=qt)
![QML](https://img.shields.io/badge/QML-UI-orange?style=flat-square)
![License](https://img.shields.io/badge/License-LGPL_v2.1-red?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-Windows-lightgrey?style=flat-square&logo=windows)

一个使用 **C++ / Qt 6 / QML** 编写的极简像素风便签应用。

深色无边框设计，支持多任务台前调度交互、自动保存、完全自定义字体，以及流畅的动效体验。

默认配置使用了 [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font)，[Cascadia Mono](https://github.com/microsoft/cascadia-code)，[MiSans](https://hyperos.mi.com/font/download) 字体。

在此感谢这些字体的提供者和 [Qt 的开发者](https://github.com/qt)！

我太懒了不想截图。

## 功能特性

- **轻量便签**：支持新建、管理、删除，数据以纯文本（UTF-8）格式保存在 `data` 目录下。
- **台前调度**：按 `Ctrl + Tab` 呼出后台，卡片式堆叠预览多开的便签，支持鼠标跟随倾斜（3D 倾斜效果）。
- **智能自动保存**：支持四种保存策略（失去焦点时、关闭时、输入超过指定字数时、从不），确保灵感不丢失。
- **像素级自定义**：
  - 全黑无边框沉浸式 UI。
  - 支持分别自定义 UI 字体、编辑器中文字体、编辑器英文字体。
- **全键盘操作**：方向键导航、回车确认、快捷键保存、快捷呼出后台，无需鼠标即可完成所有操作。
> 骗你的其实是懒得做鼠标交互了，鼠标交互目前只能使用滚轮！

## 快捷键指南

| 快捷键 | 功能描述 |
| :--- | :--- |
| `Ctrl + Tab` | 呼出 / 退出 台前调度（后台多任务界面） |
| `Ctrl + S` | 保存当前便签 |
| `Esc` | 退出编辑器 / 返回上级菜单 / 取消弹窗 |
| `↑ / ↓` | 在菜单中上下移动焦点 |
| `Enter` | 确认当前选中项 / 确认弹窗 |
| `Delete` | 在管理界面中删除选中的便签 |

## 构建与运行

### 依赖环境
- **Qt 6.5+** （包括 Qt Quick、Qt Quick Controls 2）
- **CMake** 3.16+
- **C++ 编译器**（推荐 MSVC 2022 或 MinGW 11+）

### 编译步骤

```bash
# 1. 克隆仓库
git clone https://github.com/你的用户名/PixelNotebook.git
cd PixelNotebook

# 2. 创建构建目录
mkdir build
cd build

# 3. 配置 CMake（请替换为你的实际 Qt 安装路径）
cmake .. -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="你的Qt安装路径/6.x.x/msvc2022_64"

# 4. 编译
ninja

# 5. 运行
./PixelNotebook.exe
```

## 数据存储
你的便签内容会默认保存在程序运行目录下的 `data/` 文件夹中，以 `.txt` 格式存储。同时，`config.ini` 也会保存在该目录，用于记忆字体偏好和自动保存设置。

## 开源协议

本项目采用 **GNU Lesser General Public License v3.0 (LGPL v3)** 协议开源。

> **为什么使用 LGPL v3？** 
> 本项目使用了开源的 Qt 框架，并通过动态链接的方式调用 Qt 库。根据 Qt 的开源协议要求，使用动态链接的闭源或开源项目需遵循 LGPL v3 协议。在本协议下，你可以自由地使用、修改和分发本项目，但若你修改了本项目源码并分发，必须同样以 LGPL v3 开源，且必须允许用户替换程序所使用的 Qt 动态链接库。

## AI使用声明

保证所有的 UI 设计均为本人构思，没有 AI 参与。

保证人类有对其进行代码审查，但不保证不存在任何 Bug，欢迎反馈！

麻烦大家不要对 AI 太有偏见谢谢！为了这个项目我付出了好多好多时间啊啊啊！
