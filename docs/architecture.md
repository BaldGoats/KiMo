# KiMo 应用架构设计文档

## 一、架构概述

KiMo采用**分层架构（Layered Architecture）**设计，遵循**关注点分离**原则，确保代码的可维护性、可测试性和可扩展性。

### 架构层次

```
┌─────────────────────────────────────┐
│      Presentation Layer             │  (表现层)
│  (Screens, Widgets, Routes)         │
├─────────────────────────────────────┤
│      Business Logic Layer           │  (业务逻辑层)
│  (Providers, Services, Notifiers)   │
├─────────────────────────────────────┤
│      Data Layer                     │  (数据层)
│  (Repositories, DataSources, Models)│
├─────────────────────────────────────┤
│      Core Layer                     │  (核心层)
│  (Constants, Utils, Theme)          │
└─────────────────────────────────────┘
```

## 二、目录结构

```
lib/
├── main.dart                          # 应用入口
├── core/                              # 核心层
│   ├── constants/                     # 常量定义
│   │   ├── app_constants.dart         # 应用常量
│   │   ├── note_types.dart            # 笔记类型常量
│   │   └── route_names.dart           # 路由名称
│   ├── theme/                         # 主题配置
│   │   ├── app_theme.dart             # 主题定义
│   │   ├── colors.dart                # 颜色定义
│   │   └── text_styles.dart           # 文字样式
│   ├── utils/                         # 工具类
│   │   ├── date_utils.dart            # 日期工具
│   │   ├── file_utils.dart            # 文件工具
│   │   ├── validation_utils.dart      # 验证工具
│   │   └── extension_utils.dart       # 扩展方法
│   └── errors/                        # 错误处理
│       └── exceptions.dart            # 异常定义
│
├── data/                              # 数据层
│   ├── models/                        # 数据模型
│   │   ├── note/                      # 笔记相关模型
│   │   │   ├── note.dart              # 笔记基础模型
│   │   │   ├── moment.dart            # 一刻模型
│   │   │   ├── record.dart            # 记录模型
│   │   │   ├── expression.dart        # 表达模型
│   │   │   │   ├── article.dart       # 文章模型
│   │   │   │   └── music_score.dart   # 简谱模型
│   │   │   └── anniversary.dart       # 纪念日模型
│   │   ├── space.dart                 # 空间模型
│   │   ├── user.dart                  # 用户模型
│   │   ├── settings.dart              # 设置模型
│   │   └── search_result.dart         # 搜索结果模型
│   │
│   ├── datasources/                   # 数据源
│   │   ├── local/                     # 本地数据源
│   │   │   ├── local_database.dart    # 本地数据库接口
│   │   │   ├── note_local_ds.dart     # 笔记本地数据源
│   │   │   ├── space_local_ds.dart    # 空间本地数据源
│   │   │   └── user_local_ds.dart     # 用户本地数据源
│   │   └── remote/                    # 远程数据源
│   │       ├── api_client.dart        # API客户端
│   │       ├── note_remote_ds.dart    # 笔记远程数据源
│   │       └── auth_remote_ds.dart    # 认证远程数据源
│   │
│   └── repositories/                  # 数据仓库
│       ├── note_repository.dart       # 笔记仓库
│       ├── space_repository.dart      # 空间仓库
│       ├── user_repository.dart       # 用户仓库
│       └── search_repository.dart     # 搜索仓库
│
├── domain/                            # 业务逻辑层
│   ├── providers/                     # 状态管理（使用Provider）
│   │   ├── note_provider.dart         # 笔记状态管理
│   │   ├── space_provider.dart        # 空间状态管理
│   │   ├── user_provider.dart         # 用户状态管理
│   │   ├── search_provider.dart       # 搜索状态管理
│   │   ├── settings_provider.dart     # 设置状态管理
│   │   └── theme_provider.dart        # 主题状态管理
│   │
│   └── services/                      # 业务服务
│       ├── ai_service.dart            # AI服务
│       ├── audio_service.dart         # 音频服务（录音、播放）
│       ├── backup_service.dart        # 备份服务
│       ├── export_service.dart        # 导出服务
│       └── notification_service.dart  # 通知服务
│
└── presentation/                      # 表现层
    ├── routes/                        # 路由配置
    │   ├── app_router.dart            # 路由定义
    │   └── route_generator.dart       # 路由生成器
    │
    ├── screens/                       # 页面
    │   ├── home/                      # 主页
    │   │   └── home_screen.dart
    │   ├── note/                      # 笔记相关页面
    │   │   ├── note_detail_screen.dart
    │   │   ├── moment_edit_screen.dart
    │   │   ├── record_edit_screen.dart
    │   │   ├── article_edit_screen.dart
    │   │   ├── music_score_edit_screen.dart
    │   │   └── anniversary_edit_screen.dart
    │   ├── space/                     # 空间管理页面
    │   │   └── space_manage_screen.dart
    │   ├── user/                      # 用户相关页面
    │   │   ├── login_screen.dart
    │   │   ├── register_screen.dart
    │   │   ├── profile_screen.dart
    │   │   └── user_menu_screen.dart
    │   ├── settings/                  # 设置页面
    │   │   ├── settings_screen.dart
    │   │   ├── appearance_settings.dart
    │   │   ├── ai_settings.dart
    │   │   └── data_settings.dart
    │   └── search/                    # 搜索页面
    │       └── search_screen.dart
    │
    └── widgets/                       # 可复用组件
        ├── common/                    # 通用组件
        │   ├── loading_indicator.dart # 加载指示器
        │   ├── empty_state.dart       # 空状态
        │   └── error_widget.dart      # 错误组件
        ├── note/                      # 笔记相关组件
        │   ├── note_list_item.dart    # 笔记列表项
        │   ├── note_date_header.dart  # 日期分组头
        │   ├── note_type_selector.dart# 笔记类型选择器
        │   └── note_preview.dart      # 笔记预览
        ├── home/                      # 主页组件
        │   ├── home_header.dart       # 顶部栏
        │   ├── space_bar.dart         # 空间栏
        │   ├── note_list.dart         # 笔记列表
        │   └── bottom_input.dart      # 底部输入区
        └── editor/                    # 编辑器组件
            ├── rich_text_editor.dart  # 富文本编辑器
            ├── toolbar.dart           # 编辑工具栏
            └── music_score_editor.dart# 简谱编辑器
```

## 三、架构设计原则

### 3.1 数据流向

```
UI Widget → Provider → Repository → DataSource → Database/API
     ↑                                                    ↓
     └──────────────────────────────────────────────────┘
```

### 3.2 状态管理

采用 **Provider** 进行状态管理，遵循以下原则：
- 每个功能模块有独立的Provider
- Provider负责业务逻辑和状态更新
- UI层只负责展示和用户交互

### 3.3 数据持久化

- **本地存储**：使用 `sqflite` 进行SQLite数据库存储
- **键值存储**：使用 `shared_preferences` 存储用户设置
- **文件存储**：使用 `path_provider` 管理文件路径

### 3.4 网络请求

- 使用 `dio` 进行HTTP请求
- 统一的错误处理和拦截器
- 支持请求重试和缓存

## 四、核心模块设计

### 4.1 笔记模块

**数据模型层次**：
- `Note` (基类) → `Moment`, `Record`, `Expression`, `Anniversary`
- `Expression` → `Article`, `MusicScore`

**状态管理**：
- `NoteProvider`：管理笔记列表、当前笔记、搜索状态
- 支持按日期分组、按空间过滤

### 4.2 空间模块

- `Space` 模型：包含名称、颜色、创建时间
- `SpaceProvider`：管理空间列表、当前选中空间
- 支持空间的增删改查

### 4.3 用户模块

- `User` 模型：用户信息、认证状态
- `UserProvider`：管理用户登录状态、用户信息
- 支持手机号登录、第三方登录

### 4.4 设置模块

- `Settings` 模型：应用所有设置项
- `SettingsProvider`：管理设置状态
- 支持主题、字体、AI功能等设置

## 五、技术选型

### 5.1 状态管理
- **Provider**：轻量级、易用的状态管理方案

### 5.2 本地数据库
- **sqflite**：SQLite的Flutter封装

### 5.3 网络请求
- **dio**：强大的HTTP客户端

### 5.4 路由管理
- **go_router**：声明式路由管理

### 5.5 其他依赖
- **shared_preferences**：键值存储
- **path_provider**：路径管理
- **image_picker**：图片选择
- **audio_recorder**：音频录制
- **flutter_markdown**：Markdown渲染
- **intl**：国际化

## 六、开发规范

### 6.1 命名规范
- 文件：小写+下划线（snake_case）
- 类名：大驼峰（PascalCase）
- 变量/方法：小驼峰（camelCase）
- 常量：大写下划线（UPPER_SNAKE_CASE）

### 6.2 代码组织
- 每个文件只包含一个主要类
- 相关功能放在同一目录下
- 公共组件放在 `widgets/common`

### 6.3 注释规范
- 公共API必须有文档注释
- 复杂逻辑必须有行内注释
- 使用 `///` 进行文档注释

## 七、扩展性考虑

### 7.1 AI功能
- 通过 `AIService` 接口抽象，便于切换不同AI服务商
- 支持功能开关，可完全禁用AI功能

### 7.2 导出格式
- 通过 `ExportService` 支持多种导出格式
- 易于添加新的导出格式

### 7.3 主题系统
- 通过 `ThemeProvider` 管理主题
- 支持浅色/深色/自动切换

## 八、性能优化

### 8.1 列表优化
- 使用 `ListView.builder` 进行虚拟滚动
- 图片懒加载和缓存

### 8.2 数据加载
- 分页加载笔记列表
- 异步加载，避免阻塞UI

### 8.3 自动保存
- 使用防抖（debounce）机制，避免频繁保存
- 后台自动保存草稿

## 九、测试策略

### 9.1 单元测试
- 测试业务逻辑层（Services、Providers）
- 测试数据层（Repositories、DataSources）

### 9.2 集成测试
- 测试关键用户流程
- 测试数据持久化

### 9.3 Widget测试
- 测试可复用组件
- 测试页面交互








