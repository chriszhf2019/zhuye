# VeloLabs.top 部署指南

**版本**: 1.0  
**更新日期**: 2026-03-15  
**项目状态**: 生产就绪

---

## 📋 目录

- [环境准备](#环境准备)
- [部署步骤](#部署步骤)
- [配置说明](#配置说明)
- [部署后验证](#部署后验证)
- [故障排除](#故障排除)
- [维护指南](#维护指南)

---

## 🔧 环境准备

### 系统要求

**最低要求**:
- Node.js: 18.0.0 或更高版本
- npm: 9.0.0 或更高版本
- 内存: 2GB RAM
- 磁盘空间: 10GB 可用空间

**推荐配置**:
- Node.js: 20.x LTS
- npm: 10.x
- 内存: 4GB RAM
- 磁盘空间: 20GB 可用空间

### 必需服务

1. **Clerk** (认证系统)
   - 注册地址: https://dashboard.clerk.com/
   - 创建新应用
   - 获取 API 密钥

2. **Supabase** (数据库)
   - 注册地址: https://supabase.com/
   - 创建新项目
   - 获取数据库 URL 和密钥

3. **Vercel** (部署平台) - 推荐
   - 注册地址: https://vercel.com/
   - 连接 GitHub 仓库

### 环境变量配置

创建 `.env.production` 文件并配置以下变量：

```bash
# Clerk 认证系统
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY=pk_live_xxxxxxxxx
CLERK_SECRET_KEY=sk_live_xxxxxxxxx
NEXT_PUBLIC_CLERK_SIGN_IN_URL=/sign-in
NEXT_PUBLIC_CLERK_SIGN_UP_URL=/sign-up
NEXT_PUBLIC_CLERK_AFTER_SIGN_IN_URL=/admin
NEXT_PUBLIC_CLERK_AFTER_SIGN_UP_URL=/admin

# Supabase 数据库
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

---

## 🚀 部署步骤

### 方式一：Vercel 部署（推荐）

#### 1. 准备代码仓库

```bash
# 初始化 Git 仓库
git init
git add .
git commit -m "Initial commit"

# 推送到 GitHub
git remote add origin https://github.com/your-username/velolabs-top.git
git push -u origin main
```

#### 2. 连接 Vercel

1. 登录 Vercel Dashboard
2. 点击 "Add New Project"
3. 导入 GitHub 仓库
4. 选择 `velolabs-top` 仓库
5. 配置项目设置

#### 3. 配置环境变量

在 Vercel 项目设置中添加以下环境变量：

```
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY
CLERK_SECRET_KEY
NEXT_PUBLIC_SUPABASE_URL
NEXT_PUBLIC_SUPABASE_ANON_KEY
```

#### 4. 部署

Vercel 会自动部署，通常需要 2-5 分钟。

### 方式二：手动部署

#### 1. 构建项目

```bash
# 安装依赖
npm install

# 构建生产版本
npm run build

# 启动生产服务器
npm start
```

#### 2. 使用 PM2 管理进程

```bash
# 安装 PM2
npm install -g pm2

# 启动应用
pm2 start npm --name "velolabs" -- start

# 查看日志
pm2 logs velolabs

# 设置开机自启
pm2 startup
pm2 save
```

---

## ⚙️ 配置说明

### Clerk 配置

1. 登录 Clerk Dashboard
2. 创建新应用或使用现有应用
3. 配置以下设置：
   - 允许的域名: `velolabs.top`
   - 重定向 URL: `/admin`
   - 会话设置: 7 天
   - 社交登录: 可选

### Supabase 配置

1. 登录 Supabase Dashboard
2. 创建新项目
3. 执行数据库 Schema：
   ```bash
   # 在 Supabase SQL Editor 中执行
   # 复制 supabase/schema.sql 的内容
   ```

4. 配置 RLS (Row Level Security)：
   ```sql
   -- 启用 RLS
   ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
   
   -- 创建策略
   CREATE POLICY "Public read access" ON projects
   FOR SELECT USING (true);
   ```

### 域名配置

1. DNS 设置：
   - A 记录: `@` → Vercel IP
   - CNAME: `www` → `your-domain.vercel.app`

2. SSL 证书：
   - Vercel 自动提供免费 SSL
   - Let's Encrypt 证书
   - 自动续期

---

## ✅ 部署后验证

### 功能检查清单

- [ ] 主页正常加载 (http://velolabs.top)
- [ ] 登录页面可访问 (http://velolabs.top/login)
- [ ] 管理后台可访问 (http://velolabs.top/admin)
- [ ] Clerk 认证正常工作
- [ ] 数据库连接正常
- [ ] 所有静态资源加载正常
- [ ] API 响应正常
- [ ] SEO 标签正确
- [ ] 移动端响应正常

### 性能检查

使用以下工具检查性能：

1. **Lighthouse**
   ```bash
   npm install -g lighthouse
   lighthouse https://velolabs.top --view
   ```

2. **PageSpeed Insights**
   - 访问: https://pagespeed.web.dev/
   - 输入 URL 进行测试

3. **WebPageTest**
   - 访问: https://www.webpagetest.org/
   - 从多个位置测试

### 安全检查

1. **SSL 证书**
   - 访问: https://www.ssllabs.com/ssltest/
   - 确保证书有效

2. **安全头**
   - 检查响应头
   - 验证安全配置

3. **CORS 配置**
   - 测试跨域请求
   - 验证 CORS 策略

---

## 🐛 故障排除

### 常见问题

#### 1. 构建失败

**问题**: `npm run build` 失败

**解决方案**:
```bash
# 清除缓存
rm -rf .next node_modules
npm install

# 重新构建
npm run build
```

#### 2. 环境变量未生效

**问题**: 应用无法读取环境变量

**解决方案**:
- 确认变量名正确（区分大小写）
- 重新部署应用
- 检查 Vercel 环境变量设置

#### 3. Clerk 认证失败

**问题**: 用户无法登录

**解决方案**:
- 检查 Clerk 密钥配置
- 验证域名设置
- 检查重定向 URL
- 查看 Clerk Dashboard 日志

#### 4. 数据库连接失败

**问题**: Supabase 连接错误

**解决方案**:
- 验证数据库 URL
- 检查 RLS 策略
- 确认 anon key 有效
- 查看 Supabase 日志

#### 5. 静态资源 404

**问题**: 图片或 CSS 文件无法加载

**解决方案**:
```bash
# 检查 public 目录
ls -la public/

# 重新构建
npm run build
```

### 调试技巧

1. **启用详细日志**
   ```javascript
   // 在代码中添加
   console.log('Debug info:', data);
   ```

2. **使用 Vercel 日志**
   - 访问 Vercel Dashboard
   - 查看 Function Logs
   - 检查 Build Logs

3. **浏览器开发者工具**
   - Console: 查看 JavaScript 错误
   - Network: 检查请求失败
   - Application: 检查存储和缓存

---

## 📊 维护指南

### 日常维护

#### 1. 监控

设置以下监控：

- **Uptime 监控**
  - UptimeRobot
  - Pingdom
  - StatusCake

- **错误追踪**
  - Sentry
  - LogRocket
  - Bugsnag

- **性能监控**
  - Vercel Analytics
  - Google Analytics
  - Plausible

#### 2. 备份

定期备份重要数据：

```bash
# 备份数据库
# 使用 Supabase 自动备份
# 或手动导出数据

# 备份配置文件
cp .env.production .env.production.backup
```

#### 3. 更新

保持依赖更新：

```bash
# 检查过时依赖
npm outdated

# 更新依赖
npm update

# 安全审计
npm audit
npm audit fix
```

### 性能优化

#### 1. 图片优化

```bash
# 使用 Next.js Image 组件
import Image from 'next/image';

# 配置图片域名
// next.config.ts
images: {
  domains: ['velolabs.top', 'supabase.co'],
}
```

#### 2. 代码分割

```javascript
// 使用动态导入
const HeavyComponent = dynamic(() => import('./HeavyComponent'));

// 路由级别代码分割
// Next.js 自动处理
```

#### 3. 缓存策略

```javascript
// 使用 Next.js 缓存
export const revalidate = 3600; // 1 小时

// 使用 SWR
const { data } = useSWR('/api/data', fetcher);
```

### 安全维护

#### 1. 定期安全审计

```bash
# 运行安全检查
npm audit

# 检查依赖漏洞
snyk test
```

#### 2. 更新安全策略

- 定期更新 Clerk 密钥
- 轮换 Supabase 密钥
- 更新 CORS 策略
- 审查访问日志

#### 3. 访问控制

- 定期审查管理员权限
- 移除不活跃用户
- 更新密码策略
- 启用双因素认证

---

## 📞 支持资源

### 官方文档

- [Next.js 文档](https://nextjs.org/docs)
- [Clerk 文档](https://clerk.com/docs)
- [Supabase 文档](https://supabase.com/docs)
- [Vercel 文档](https://vercel.com/docs)

### 社区支持

- [Next.js GitHub](https://github.com/vercel/next.js)
- [Clerk Discord](https://discord.gg/clerk)
- [Supabase Discord](https://discord.gg/supabase)

### 紧急联系

如遇紧急问题：
1. 检查服务状态页面
2. 查看相关服务的 Twitter
3. 联系技术支持团队

---

## 📝 部署检查清单

### 部署前

- [ ] 代码已推送到 GitHub
- [ ] 环境变量已配置
- [ ] 数据库 schema 已执行
- [ ] Clerk 应用已配置
- [ ] 域名 DNS 已设置
- [ ] SSL 证书已配置

### 部署中

- [ ] 构建成功完成
- [ ] 部署过程无错误
- [ ] 所有服务正常启动
- [ ] 环境变量已加载

### 部署后

- [ ] 主页可访问
- [ ] 登录功能正常
- [ ] 管理后台可访问
- [ ] 数据库连接正常
- [ ] API 响应正常
- [ ] 性能测试通过
- [ ] 安全检查通过
- [ ] 监控已设置

---

## 🎯 下一步

部署完成后，建议：

1. **设置 CI/CD**
   - GitHub Actions
   - 自动化测试
   - 自动部署

2. **添加分析**
   - 用户行为分析
   - 转化率追踪
   - A/B 测试

3. **优化 SEO**
   - 提交 sitemap
   - 配置 robots.txt
   - 添加结构化数据

4. **扩展功能**
   - 添加更多语言支持
   - 实现 PWA 功能
   - 添加离线支持

---

**文档版本**: 1.0  
**最后更新**: 2026-03-15  
**维护者**: VeloLabs Team