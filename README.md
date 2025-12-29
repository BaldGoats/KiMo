# KiMo - Killian Moments

专注记录生活瞬间的轻量化笔记工具，以时间为线索组织内容，强调低压力记录。

## 项目结构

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
│   │   └── date_utils.dart            # 日期工具
│   └── errors/                        # 错误处理
│       └── exceptions.dart            # 异常定义
│
├── data/                              # 数据层
│   ├── models/                        # 数据模型
│   │   ├── note/                      # 笔记相关模型
│   │   │   ├── note.dart              # 笔记基础模型
│   │   │   └── moment.dart            # 一刻模型
│   │   ├── space.dart                 # 空间模型
│   │   ├── user.dart                  # 用户模型
│   │   └── settings.dart              # 设置模型
│   ├── datasources/                   # 数据源
│   │   ├── local/                     # 本地数据源
│   │   └── remote/                    # 远程数据源
│   └── repositories/                  # 数据仓库
│
├── domain/                            # 业务逻辑层
│   ├── providers/                     # 状态管理
│   │   ├── note_provider.dart         # 笔记状态管理
│   │   ├── space_provider.dart        # 空间状态管理
│   │   ├── user_provider.dart         # 用户状态管理
│   │   └── settings_provider.dart     # 设置状态管理
│   └── services/                      # 业务服务
│
└── presentation/                      # 表现层
    ├── routes/                        # 路由配置
    │   └── app_router.dart            # 路由定义
    ├── screens/                       # 页面
    │   ├── home/                      # 主页
    │   ├── note/                      # 笔记相关页面
    │   ├── space/                     # 空间管理页面
    │   ├── user/                      # 用户相关页面
    │   ├── settings/                  # 设置页面
    │   └── search/                    # 搜索页面
    └── widgets/                       # 可复用组件
        ├── common/                    # 通用组件
        ├── note/                      # 笔记相关组件
        ├── home/                      # 主页组件
        └── editor/                    # 编辑器组件
```

## 架构说明

本项目采用**分层架构**设计，主要分为四层：

1. **表现层 (Presentation Layer)**
   - 负责UI展示和用户交互
   - 包含页面、组件和路由配置

2. **业务逻辑层 (Domain Layer)**
   - 处理业务逻辑和状态管理
   - 使用Provider进行状态管理
   - 包含各种业务服务

3. **数据层 (Data Layer)**
   - 负责数据存储和网络请求
   - 包含数据模型、数据源和仓库

4. **核心层 (Core Layer)**
   - 提供通用工具和配置
   - 包含常量、主题、工具类等

## 技术栈

- **Flutter**: 跨平台UI框架
- **Provider**: 状态管理
- **sqflite**: 本地数据库
- **dio**: 网络请求
- **go_router**: 路由管理
- **shared_preferences**: 键值存储

## 开发指南

### 安装依赖

```bash
flutter pub get
```

### 运行项目

```bash
flutter run
```

### 代码规范

- 遵循Dart官方代码规范
- 使用 `flutter_lints` 进行代码检查
- 文件命名使用 `snake_case`
- 类名使用 `PascalCase`

## 功能特性

### 已实现
- ✅ 应用架构设计
- ✅ 核心数据模型
- ✅ 状态管理框架
- ✅ 主题系统
- ✅ 路由配置
- ✅ 笔记CRUD功能
- ✅ 本地数据库实现
- ✅ 空间管理功能
### 待实现

- [ ] 用户认证功能
- [ ] UI界面实现
- [ ] AI功能集成
- [ ] 数据同步