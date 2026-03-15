# VeloLabs.top 管理后台指南

## 🚀 快速开始

### 1. 安装依赖

```bash
npm install @supabase/supabase-js
```

### 2. 默认管理员账号

- **邮箱**: admin@velolabs.top
- **密码**: admin123
- **用户名**: admin

### 3. 访问管理后台

1. 启动开发服务器：`npm run dev`
2. 打开 http://localhost:3000
3. 点击导航栏右上角的设置图标（⚙️）
4. 输入管理员账号密码登录

---

## 🔐 安全建议

### 生产环境部署前

1. **立即修改默认密码**
   - 登录管理后台
   - 点击右上角设置图标
   - 选择"修改密码"
   - 输入当前密码和新密码

2. **使用更强的密码哈希**
   - 当前使用 SHA-256 + 盐值（仅用于演示）
   - 生产环境建议使用 `bcrypt` 库

3. **启用 IP 限制**
   - 在 Supabase 中配置 RLS（行级安全策略）
   - 限制管理后台访问的 IP 地址

4. **使用环境变量**
   - 确保 `.env.local` 文件不会提交到 Git
   - 在生产环境使用环境变量管理密钥

---

## 📊 功能说明

### 数据概览

显示所有项目的统计数据：

- **总浏览量**: 所有项目的浏览次数总和
- **总有用数**: 所有项目的点赞次数总和
- **总加油数**: 所有项目的加油次数总和

**项目列表**:
- 项目名称和唯一标识
- 各项目的详细统计数据
- 支持悬停高亮

### 操作日志

记录所有管理员操作：

- **LOGIN**: 管理员登录
- **PASSWORD_CHANGE**: 修改密码
- **其他操作**: 可扩展记录更多操作

日志信息包括：
- 操作类型
- 操作人（用户名）
- 操作详情
- IP 地址（待实现）
- 操作时间

---

## 🔧 技术实现

### 数据库表结构

#### admin_users
```sql
id UUID PRIMARY KEY
email VARCHAR(255) UNIQUE
password_hash VARCHAR(255)
username VARCHAR(100) UNIQUE
created_at TIMESTAMP
updated_at TIMESTAMP
last_login TIMESTAMP
```

#### admin_logs
```sql
id UUID PRIMARY KEY
admin_id UUID REFERENCES admin_users(id)
action VARCHAR(100)
details TEXT
ip_address VARCHAR(45)
created_at TIMESTAMP
```

#### project_stats
```sql
id UUID PRIMARY KEY
project_key VARCHAR(100) UNIQUE
project_name VARCHAR(200)
view_count INTEGER
useful_count INTEGER
cheers_count INTEGER
created_at TIMESTAMP
updated_at TIMESTAMP
```

### 认证流程

1. **登录**
   - 用户输入邮箱和密码
   - 密码使用 SHA-256 哈希
   - 与数据库中的哈希值比对
   - 成功后存储会话到 localStorage

2. **会话管理**
   - 使用 localStorage 存储管理员信息
   - 每次访问检查会话有效性
   - 退出登录时清除会话

3. **密码修改**
   - 验证当前密码
   - 哈希新密码
   - 更新数据库
   - 记录操作日志

---

## 🛠️ 扩展功能建议

### 短期

1. **添加验证码**
   - 防止暴力破解
   - 使用 reCAPTCHA 或自定义实现

2. **双因素认证（2FA）**
   - 使用 TOTP（基于时间的一次性密码）
   - 提高账户安全性

3. **邮件通知**
   - 登录成功/失败通知
   - 密码修改通知

### 中期

1. **多管理员支持**
   - 不同权限级别
   - 操作审批流程

2. **数据导出**
   - 导出统计数据为 CSV/Excel
   - 定期报告

3. **IP 白名单**
   - 限制管理后台访问 IP
   - 地理位置限制

### 长期

1. **审计系统**
   - 详细的操作审计
   - 异常行为检测

2. **集成其他服务**
   - Slack/钉钉通知
   - 监控告警

3. **自动化任务**
   - 定期数据备份
   - 统计报告生成

---

## 📝 API 参考

### 管理员相关

```typescript
// 登录
adminLogin(email: string, password: string): Promise<AdminUser | null>

// 修改密码
changeAdminPassword(adminId: string, currentPassword: string, newPassword: string): Promise<boolean>

// 创建管理员
createAdminUser(email: string, username: string, password: string): Promise<boolean>

// 获取操作日志
getAdminLogs(limit?: number): Promise<AdminLog[]>
```

### 会话管理

```typescript
// 设置会话
setAdminSession(admin: AdminUser): void

// 获取会话
getAdminSession(): AdminUser | null

// 清除会话
clearAdminSession(): void

// 检查登录状态
isAdminLoggedIn(): boolean
```

---

## 🐛 故障排查

### 无法登录

1. 检查邮箱和密码是否正确
2. 检查浏览器控制台是否有错误
3. 检查网络连接
4. 确认 Supabase 连接正常

### 数据不显示

1. 检查 Supabase 表是否有数据
2. 检查 RPC 函数是否正确创建
3. 查看浏览器网络请求
4. 检查控制台错误信息

### 修改密码失败

1. 确认当前密码正确
2. 检查新密码是否符合要求（至少 6 字符）
3. 检查两次输入的新密码是否一致
4. 查看控制台错误信息

---

## 📞 技术支持

如有问题，请参考：
- [Supabase 文档](https://supabase.com/docs)
- [Next.js 文档](https://nextjs.org/docs)
- 项目 Issues 页面
