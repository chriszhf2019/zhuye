# 🚀 VeloLabs.top 部署指南

## ✅ 项目检查完成

项目已通过所有检查：
- ✅ 无 Lint 错误
- ✅ 构建成功
- ✅ 类型检查通过
- ✅ Supabase 数据库已配置
- ✅ 管理后台已实现

---

## 📋 部署前检查清单

### 1. 环境变量配置

**必需的环境变量**（已在 `.env.local` 中配置）：
```env
NEXT_PUBLIC_SUPABASE_URL=https://qsryjfngfgluzfsccggo.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFzcnlqZm5nZmdsdXpmc2NjZ2dvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMxODAyNTYsImV4cCI6MjA4ODc1NjI1Nn0.BXXG_ddmdqNQj1mvSSfNnGeT32iX9O_YDELZFQpKGMg
```

### 2. 数据库状态

- ✅ `project_stats` 表已创建
- ✅ `admin_users` 表已创建
- ✅ `admin_logs` 表已创建
- ✅ RPC 函数已创建
- ✅ 默认管理员账号已创建

### 3. 安全建议

**生产环境部署前必须执行**：
1. 修改默认管理员密码
2. 使用更强的密码哈希算法
3. 配置 Supabase RLS 策略
4. 启用 IP 限制（可选）

---

## 🚀 部署方案

### 方案 1: Vercel（推荐）

Vercel 是 Next.js 的官方部署平台，提供最佳的性能和体验。

#### 步骤：

1. **安装 Vercel CLI**
   ```bash
   npm install -g vercel
   ```

2. **登录 Vercel**
   ```bash
   vercel login
   ```

3. **部署项目**
   ```bash
   vercel --prod
   ```

4. **配置环境变量**
   在 Vercel Dashboard 中添加：
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`

5. **绑定域名**
   在 Vercel 项目设置中添加 `velolabs.top`

#### 优势：
- ✅ 零配置部署
- ✅ 自动 HTTPS
- ✅ 全球 CDN
- ✅ 自动缩放
- ✅ 预览部署

---

### 方案 2: Netlify

#### 步骤：

1. **安装 Netlify CLI**
   ```bash
   npm install -g netlify-cli
   ```

2. **登录 Netlify**
   ```bash
   netlify login
   ```

3. **初始化项目**
   ```bash
   netlify init
   ```

4. **部署**
   ```bash
   netlify deploy --prod
   ```

5. **配置环境变量**
   在 Netlify Dashboard 中添加环境变量

#### 优势：
- ✅ 免费额度大
- ✅ 构建速度快
- ✅ 表单处理功能
- ✅ Serverless Functions

---

### 方案 3: CloudBase（腾讯云）

适用于国内用户，提供更好的访问速度。

#### 步骤：

1. **登录 CloudBase**
   - 访问 [CloudBase 控制台](https://console.cloud.tencent.com/tcb)
   - 创建新项目或选择现有项目

2. **安装 CloudBase CLI**
   ```bash
   npm install -g @cloudbase/cli
   ```

3. **登录**
   ```bash
   tcb login
   ```

4. **初始化**
   ```bash
   tcb init
   ```

5. **部署**
   ```bash
   tcb hosting deploy
   ```

6. **配置环境变量**
   在 CloudBase 设置中添加环境变量

#### 优势：
- ✅ 国内访问速度快
- ✅ 免费额度大
- ✅ 云函数支持
- ✅ 数据库支持

---

### 方案 4: 自建服务器

#### 步骤：

1. **构建项目**
   ```bash
   npm run build
   ```

2. **安装 Node.js 和 PM2**
   ```bash
   sudo apt install nodejs npm
   npm install -g pm2
   ```

3. **上传构建文件**
   ```bash
   scp -r .next package.json package-lock.json user@server:/path/to/app
   ```

4. **安装依赖**
   ```bash
   npm install --production
   ```

5. **使用 PM2 启动**
   ```bash
   pm2 start npm --name "velolabs" -- start
   ```

6. **配置 Nginx 反向代理**
   ```nginx
   server {
       listen 80;
       server_name velolabs.top;

       location / {
           proxy_pass http://localhost:3000;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection 'upgrade';
           proxy_set_header Host $host;
           proxy_cache_bypass $http_upgrade;
       }
   }
   ```

#### 优势：
- ✅ 完全控制
- ✅ 成本可控
- ✅ 可定制性强

---

## 🎯 推荐部署流程

对于 `velolabs.top` 网站，我推荐以下流程：

### 第一阶段：开发测试
1. 使用 **Vercel** 部署到预览环境
2. 测试所有功能
3. 验证 Supabase 连接

### 第二阶段：生产部署
1. 使用 **Vercel** 部署到生产环境
2. 绑定自定义域名 `velolabs.top`
3. 配置 DNS 解析
4. 启用 HTTPS

### 第三阶段：优化
1. 配置 CDN 加速
2. 启用图片优化
3. 配置缓存策略
4. 监控和日志

---

## 📊 部署后验证

### 功能测试清单

- [ ] 主页加载正常
- [ ] 三栏布局显示正确
- [ ] 统计数据展示正常
- [ ] 交互功能正常（点赞、加油）
- [ ] 管理后台可以访问
- [ ] 管理员登录功能正常
- [ ] 修改密码功能正常
- [ ] 数据概览显示正确
- [ ] 操作日志记录正常
- [ ] 移动端响应式正常

### 性能测试

- [ ] Lighthouse 分数 > 90
- [ ] 首次加载 < 2s
- [ ] 交互响应 < 100ms
- [ ] 无控制台错误

### 安全测试

- [ ] HTTPS 证书有效
- [ ] 环境变量不泄露
- [ ] 管理后台需要认证
- [ ] 防止 SQL 注入
- [ ] 防止 XSS 攻击

---

## 🔄 持续集成

### GitHub Actions 自动部署

创建 `.github/workflows/deploy.yml`：

```yaml
name: Deploy to Vercel

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Deploy to Vercel
        uses: amondnet/vercel-action@v20
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: ${{ secrets.VERCEL_PROJECT_ID }}
```

---

## 📞 技术支持

部署过程中遇到问题：

1. **查看日志**：检查部署日志和控制台错误
2. **检查环境变量**：确认所有必需的环境变量已配置
3. **验证数据库**：确认 Supabase 连接正常
4. **查看文档**：参考各平台的官方文档

---

## ✨ 下一步

选择一个部署方案后，请告诉我，我会帮您完成具体的部署步骤！

推荐：**Vercel**（最简单、最适合 Next.js）
