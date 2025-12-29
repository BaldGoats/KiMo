# UI 专注模式说明

## 概述

为了专注于UI设计和开发，已移除所有数据业务相关代码，改用硬编码测试数据。

## 已移除的功能

### 1. 数据库相关
- ❌ `lib/data/datasources/local/local_database.dart` - 数据库初始化（已不再使用）
- ❌ `lib/data/datasources/local/*` - 所有本地数据源（已不再使用）
- ❌ `lib/data/repositories/*` - 所有Repository（已不再使用）
- ❌ `main.dart` 中的数据库初始化代码

### 2. 数据持久化
- ❌ SQLite 数据库操作
- ❌ SharedPreferences 持久化
- ❌ 所有数据保存/加载逻辑

## 保留的功能

### 1. 数据模型
- ✅ `lib/data/models/*` - 所有数据模型保留（UI需要）
- ✅ 数据模型的结构和接口定义

### 2. UI组件
- ✅ 所有 `lib/presentation/*` 组件保留
- ✅ 路由配置
- ✅ 主题和样式

### 3. Provider（已改为硬编码）
- ✅ `NoteProvider` - 使用硬编码笔记数据
- ✅ `SpaceProvider` - 使用硬编码空间数据
- ✅ `UserProvider` - 使用硬编码用户数据
- ✅ `SettingsProvider` - 使用默认设置

## 硬编码测试数据

### 笔记数据
- 5条测试笔记（Moment和Record类型）
- 包含不同颜色标记、置顶状态等

### 空间数据
- 4个测试空间：
  - "每天"（默认空间）
  - "工作"
  - "生活"
  - "学习"

### 用户数据
- 默认未登录状态
- 登录功能：任何手机号和密码都可以登录（仅用于测试）

## TODO 标记

所有需要后续实现数据业务逻辑的地方都标记了 `// TODO:` 注释：

1. **数据保存**：`addNote`, `updateNote`, `deleteNote` 等方法中
2. **数据加载**：`loadNotes`, `loadSpaces` 等方法中
3. **用户认证**：`login`, `register` 等方法中
4. **设置持久化**：`updateSettings` 等方法中

## 使用方式

1. **运行应用**：直接运行，无需数据库初始化
2. **测试UI**：所有UI功能都可以正常使用，数据来自硬编码
3. **开发UI**：专注于UI设计和交互，无需担心数据层问题

## 恢复数据业务

当需要恢复数据业务功能时：

1. 恢复 `lib/data/repositories/*` 中的Repository实现
2. 恢复 `lib/data/datasources/local/*` 中的数据源实现
3. 在 `main.dart` 中添加数据库初始化
4. 修改Provider，将硬编码数据改为调用Repository
5. 移除所有 `// TODO:` 标记，实现实际的数据操作

## 注意事项

- 所有数据修改都是临时的，应用重启后会恢复硬编码数据
- 搜索功能使用内存过滤，不涉及数据库查询
- 用户登录状态不会持久化








