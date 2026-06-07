# Dock 定制工具 (TaskbarCustomize)

macOS Dock 栏自定义工具。

## 功能

- 读取当前 Dock 设置：`defaults read com.apple.dock`
- 修改图标大小 (tilesize)
- 启用/配置放大效果 (magnification, largesize)
- 设置 Dock 位置 (orientation): 左/底/右
- 自动隐藏 (autohide)
- 最小化效果 (mineffect): 精灵/缩放/吸入
- 显示最近使用的应用
- 显示运行指示器
- 应用设置并重启 Dock: `killall Dock`
- 恢复默认设置
- 中文界面

## 技术栈

- Flutter macOS 桌面应用
- 主题色: `0xFF3F51B5` (靛蓝色)
- 通过 `Process.run` 执行 `defaults` 命令

## 构建

```bash
flutter pub get
flutter build macos --release
```
