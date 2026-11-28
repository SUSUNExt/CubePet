# CubePet

## 下载 CubePet / Downloads

Windows 和 macOS 版在同一个仓库发布，各自使用独立版本号。

| 系统 | 电脑类型 | 下载 |
| --- | --- | --- |
| macOS | Apple 芯片（M 系列） | [macOS 1.0.0 · Apple Silicon DMG](https://github.com/SUSUNExt/CubePet/releases/download/v1.0.0/CubePet-1.0.0-arm64.dmg) |
| macOS | Intel 芯片 | [macOS 1.0.0 · Intel DMG](https://github.com/SUSUNExt/CubePet/releases/download/v1.0.0/CubePet-1.0.0-x86_64.dmg) |
| Windows | Intel 或 AMD，64 位 Windows | [Windows 0.2.1 预览版 · x64 ZIP](https://github.com/SUSUNExt/CubePet/releases/download/windows-v0.2.1/CubePet-Windows-0.2.1-x64.zip) |
| Windows | 高通骁龙等 ARM64 Windows 设备 | [Windows 0.2.1 预览版 · ARM64 ZIP](https://github.com/SUSUNExt/CubePet/releases/download/windows-v0.2.1/CubePet-Windows-0.2.1-arm64.zip) |

Mac 用户打开 DMG，将 CubePet 拖到「应用程序」。Windows 用户完整解压 ZIP，双击 `CubePet.exe`。

[macOS 版本更新](https://github.com/SUSUNExt/CubePet/releases/latest) · [Windows 0.2.1 发布说明](https://github.com/SUSUNExt/CubePet/releases/tag/windows-v0.2.1)

## macOS 项目说明

A tiny native macOS desktop pet prototype.

- Transparent floating window
- Black rounded square body
- Glowing white expression eyes
- Click to cycle expressions
- Drag to move
- Right-click for Reset Mood and Quit
- Earn 1G for every five minutes the pet stays running
- Buy food to level up the current pet
- Use all built-in pets without purchasing them
- Unlock additional cat skins with in-game coins
- Customize official pets or create a pet from imported PNG artwork

Run it with:

```bash
./script/build_and_run.sh
```

## Build a DMG

Create a release build and a drag-to-Applications installer for the current
machine's architecture:

```bash
./script/package_dmg.sh
```

To create both distributable versions from an Apple Silicon development Mac:

```bash
./script/package_dmg.sh --arch arm64
./script/package_dmg.sh --arch x86_64
```

The outputs stay separate, so one architecture never overwrites the other:

```text
dist/
├── arm64/CubePet-<version>-arm64.dmg
└── x86_64/CubePet-<version>-x86_64.dmg
```

The corresponding app bundles are stored alongside each DMG in the same
architecture directory. Without an Apple Developer ID certificate, the script applies an ad-hoc
signature. That is suitable for local testing, but other Macs may show a
Gatekeeper warning. For public distribution, set `CODESIGN_IDENTITY` to a
Developer ID Application certificate and notarize the resulting DMG.

## GitHub upload

For each release, bump `APP_VERSION` in `script/build_and_run.sh` before
packaging. Check that About CubePet, both DMG filenames, and the GitHub tag
show the same version number.

Commit the project source to the repository:

- `Package.swift`
- `Sources/`
- `Assets/`
- `script/`
- `.gitignore`
- `README.md`

Do not commit `.build/`, `dist/`, `.codex/`, `.DS_Store`, or generated DMG
files. Attach the DMG separately to a GitHub Release so users can install the
app without downloading the source repository.
