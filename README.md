# 我的培养方案

一个基于 Flutter 的高等教育课程管理应用。维护个人培养方案课程表，查看课程简介与配套慕课 / B 站资源，并为每门课程记录图文笔记。

支持 Android、Web、Windows 三端，同一套代码，按平台能力自动降级。内置简体中文、English、Tiếng Việt、Bahasa Indonesia、ไทย 五种界面语言，可在主页右上角随时切换并记住选择。

<p align="center">
  <img src="docs/images/apk-qr.png" width="160" alt="APK 下载二维码" />
  <br/>
  <sub>扫码下载 APK · 或前往 <a href="https://github.com/handsome-lyl/myapp2/releases/latest">Releases</a></sub>
  <br/>
  <img src="https://img.shields.io/github/v/release/handsome-lyl/myapp2?label=release" alt="release" />
</p>

---

## 面向用户

- **中国大学生**：维护个人培养方案，快速查看课程简介与配套慕课 / B 站资源，并按课程记录图文笔记。
- **留学生**：提供简体中文、English、Tiếng Việt、Bahasa Indonesia、ไทย 五种界面语言，支持用本国语言输入课程名，降低中文课程名带来的使用门槛。

---

## 界面预览

| 我的课程 | 添加课程（输入联想） | 课程详情 |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.jpg" width="230" /> | <img src="docs/screenshots/add_course.jpg" width="230" /> | <img src="docs/screenshots/course_detail.jpg" width="230" /> |
| **推荐教程（直达课程页）** | **笔记列表** | **单页笔记编辑** |
| <img src="docs/screenshots/course_tutorials.jpg" width="230" /> | <img src="docs/screenshots/notes_list.jpg" width="230" /> | <img src="docs/screenshots/note_editor.jpg" width="230" /> |
| **图片来源选择** | **未保存提醒** | **删除确认** |
| <img src="docs/screenshots/note_image_source.jpg" width="230" /> | <img src="docs/screenshots/save_prompt.jpg" width="230" /> | <img src="docs/screenshots/delete_confirm.jpg" width="230" /> |

---

## 安卓截图

以下截图取自 Android 模拟器（1080 × 2400），含简体中文与 English 两种界面。

| 我的课程 | 切换语言 | 英文界面 |
|:---:|:---:|:---:|
| <img src="docs/screenshots/android/home.jpg" width="230" /> | <img src="docs/screenshots/android/language_menu.jpg" width="230" /> | <img src="docs/screenshots/android/home_en.jpg" width="230" /> |
| **添加课程（英文输入联想）** | **课程详情** | **笔记列表** |
| <img src="docs/screenshots/android/add_course.jpg" width="230" /> | <img src="docs/screenshots/android/course_detail.jpg" width="230" /> | <img src="docs/screenshots/android/notes_list.jpg" width="230" /> |
| **笔记编辑** | **未保存提醒** | **删除确认** |
| <img src="docs/screenshots/android/note_editor.jpg" width="230" /> | <img src="docs/screenshots/android/save_prompt.jpg" width="230" /> | <img src="docs/screenshots/android/delete_confirm.jpg" width="230" /> |

---

## 功能

- **课程管理**：新增、删除课程；名称须与课程库完全一致，输入时自动联想并在无匹配时提示「未找到课程」；列表为空时提示「请添加您的课程」；数据本地持久化，重启不丢失。
- **课程简介**：优先读取内置课程库；Android / Windows 端内置库未命中时请求百度百科；均未命中时提供百科跳转。
- **推荐教程**：中国大学 MOOC 与 B 站的具体课程 / 视频页直达，非平台首页；慕课无对应课程时只展示 B 站。
- **课程笔记**：每门课程可维护多篇笔记，支持重命名、删除；正文图文混排，图片按光标位置插入，插入前自动换行。
- **图片处理**：选图后压缩（最长边 1280、JPEG 质量 80），每篇上限 20 张。
- **保存机制**：手动保存；有未保存修改时返回会提示「保存 / 不保存」，无修改直接返回。
- **级联删除**：删除课程时提示该课程下的笔记数量，确认后笔记与图片一并清理。
- **多语言**：简体中文、English、Tiếng Việt、Bahasa Indonesia、ไทย 五种界面语言，入口在主页右上角，选择结果持久化保存。
- **多语言输入**：添加课程支持中文、英文、越南文、印尼文、泰文课程名（共 430 门课程各四种外语别名），课程列表、详情与笔记标题按界面语言显示，数据仍以中文名为准。

---

## 技术实现

### 分层结构

```
pages → services → models / utils
```

页面只调用服务，服务层负责数据与平台差异；模型与工具不依赖界面。

### 跨平台适配

`dart:io` 相关能力通过条件导入隔离，Web 端不会引入原生依赖：

```dart
import 'note_image_service_io.dart'
    if (dart.library.js_interop) 'note_image_service_web.dart'
    as impl;
```

| 能力 | Android / Windows | Web |
|---|---|---|
| 课程与笔记存储 | SharedPreferences | localStorage |
| 课程简介 | 内置库 + 百度百科 | 内置库 |
| 笔记图片 | 应用文档目录下的 jpg 文件 | base64 内联 |
| 外部跳转 | 系统浏览器 | 新标签页 |

### 笔记的数据结构

正文以 `![imgN]` 占位符保存为字符串，`N` 对应图片列表下标。编辑时解析为「文字段 / 图片段」交替的块列表，每段一个输入框；保存时序列化回字符串。图片在光标处切割当前文字段后插入，删除图片时自动合并两侧文字段，保证内容可以无损往返。

### 内置数据

| 数据 | 数量 |
|---|---|
| 课程条目 | 452 条（去重 430 门），覆盖《本科专业目录》全部 92 个专业类与公共基础课 |
| 慕课直达链接 | 320 条（212 门课） |
| B 站直达视频 | 836 条（418 门课） |

课程库只收录专业核心课与专业选修课，不含素质选修；链接在收录前逐条校验，无法直达课程页的慕课 ID 一律剔除。

### 依赖

`dio`（百科接口）、`shared_preferences`（持久化）、`url_launcher`（外部跳转）、`file_picker`（选图）、`image`（压缩）、`flutter_localizations`（多语言基础组件）。

---

## 项目结构

```
lib/
├── main.dart
├── l10n/          app_localizations（五语言文案）/ locale_scope（语言切换向下传递）
├── models/        course_entry / course_recommend / note
├── pages/         home / course_detail / note_list / note_editor
├── services/      course_db / course_link_db / note_store / note_image_service*
└── utils/         note_blocks / image_compress
assets/course_db/  五个专业类课程库 + 公共基础课 + links.json
docs/              README 截图与二维码
```

---

## 运行与构建

```bash
flutter pub get

flutter run -d chrome        # Web
flutter run -d emulator-5554 # Android
flutter run -d windows       # Windows

flutter build apk --release
dart run flutter_launcher_icons  # 重新生成各平台图标

flutter analyze
flutter test                 # 课程添加校验、笔记流程等用例
```

环境：Flutter 3.x / Dart 3.x。Windows 用户目录含中文时，Gradle 的 CMake 配置可能失败，可将 `PUB_CACHE` 指向纯英文路径后再构建。

---

## 已知限制

- 慕课课程按开课轮次上下架，个别直达链接可能失效，可用兜底入口重新搜索。
- Web 端受同源策略限制，无法请求百度百科接口。
- 内置课程库为各专业类核心课程集合，不等同于国家平台的 3.1 万门在线课程（同一门课存在多个学校版本）。
- 笔记图片插入后立即写入，放弃保存时会残留未被引用的图片文件。
