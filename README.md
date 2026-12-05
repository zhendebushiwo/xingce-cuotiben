# 行测错题本（Cuotiben）

一个极简的原生 iOS 错题本：**从相册选题目截图 → 本机 OCR 转文字 → 手改 → 记「错在哪里」→ 导出 Markdown / txt**。
不联网、不上传、无账号，识别用 Apple Vision，数据存在 App 沙盒里。

## 功能

- 相册导入截图，自动识别中文题目文字（Vision，离线）
- 题目分五大模块：常识判断 / 言语理解 / 数量关系 / 判断推理 / 资料分析
- **筛选**：顶部两行标签，可按「模块」和「错因」叠加筛选，配合搜索和「只看未掌握」
- **随机复习模式**：右上角 ▶︎ 进入，只从「未掌握」的题里随机抽题，先自测再看答案与错因；答对 2 次自动标记已掌握
- 我的答案 vs 正确答案
- 「错在哪里」：一键标签（审题漏条件、知识点没记牢、计算失误、选项偷换概念、时间不够瞎猜、二选一选错）+ 自由补充
- 考点备注、复习次数、已掌握归档
- 搜索题干 / 错因 / 考点
- 导出整本错题集为 `.md` 或 `.txt`，走系统分享面板发到微信、飞书、电脑

## 目录

```
project.yml                  XcodeGen 工程描述（不用提交 .xcodeproj）
Support/Info.plist           应用信息与权限说明
Sources/CuotibenApp.swift    入口
Sources/Services/            数据存储 QuestionStore、OCRService
Sources/Views/               列表、添加、详情
.github/workflows/build-ipa.yml   GitHub Actions：自动产出未签名 IPA
```

## 一、不用 Mac，在 GitHub 上打出 IPA

1. 在 GitHub 新建一个仓库（可以是私有）。
2. 把本目录全部文件推上去（`.github` 隐藏目录也要一起推）：
   ```bash
   git init
   git add .
   git commit -m "init"
   git branch -M main
   git remote add origin https://github.com/<你的用户名>/cuotiben.git
   git push -u origin main
   ```
3. 打开仓库的 **Actions** 标签页，等 `Build unsigned IPA` 跑完（约 5–10 分钟）。
4. 在该次运行页面底部 **Artifacts** 下载 `Cuotiben-unsigned-ipa`，解压得到 `Cuotiben-unsigned.ipa`。

> 公开仓库用 macOS runner 不收费；私有仓库 macOS runner 按分钟计费。

## 二、自签安装（手机端或电脑端）

任选一种：

- **Sideloadly（Windows / Mac 都行，最省事）**：数据线连手机，把 ipa 拖进去，填 Apple ID，点 Start。首次需要在 iPhone「设置 → 隐私与安全性 → 开发者模式」打开开发者模式并重启。
- **AltStore / SideStore**：装一次 AltServer，之后每周自动续签，不用反复插线（SideStore 可纯手机端续签）。
- 有付费开发者账号（$99/年）的话，签名有效期 1 年；用免费 Apple ID 是 **7 天**，到期重签一次，App 内的错题数据不会丢（重签只换签名，不换数据，但**别卸载重装**）。

> 换 Bundle ID 可以避免和别人的 App 冲突；同一个免费账号最多同时签 3 个 App。

## 三、想改的地方

- 改 App 名字：`Support/Info.plist` 的 `CFBundleDisplayName`。
- 改包名：`project.yml` 里的 `PRODUCT_BUNDLE_IDENTIFIER`（自签时 Sideloadly 也能改）。
- 想加拍照（不只用相册）：在 `AddQuestionView` 里加 `UIImagePickerController` 或 VisionKit 的 `DataScannerViewController`，权限描述已经在 Info.plist 里备好了。
- 想导进 Anki：`QuestionStore.exportMarkdown()` 里按「问题<TAB>答案」输出 TSV，Anki 可直接导入。

## 四、合规提醒

自签仅限个人自用，不要分发、不要上架；签名证书和 Apple ID 不要交给第三方平台。
