# 屏幕实时翻译 iPhone 版（IPA 工程）

用 iOS 录屏广播扩展抓屏幕画面 -> 系统 Vision OCR 识别文字 -> 翻译 -> 主 App 显示字幕。
中/英/韩/日互译，翻译走免费 MyMemory 接口。

## 打包 IPA（云端 Mac）
1. Secrets 添加：P12_BASE64、P12_PASSWORD、PROFILE_BASE64（证书别发聊天）。
2. Actions 手动运行 Build IPA，下载 artifact 的 .ipa 安装。
需要 App Group group.com.kang.screentranslate，描述文件要包含它和扩展 Bundle ID。
