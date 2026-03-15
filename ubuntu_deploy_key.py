#!/usr/bin/env python3
"""
自动部署脚本 - Ubuntu版本 - 使用SSH密钥
"""
import paramiko
import tarfile
import os
import sys

# 配置
CVM_IP = "118.25.141.173"
CVM_USER = "root"
PROJECT_DIR = os.path.dirname(os.path.abspath(__file__))
REMOTE_DIR = "/var/www/velolabs-website"

def find_ssh_key():
    """查找SSH私钥"""
    possible_keys = [
        os.path.expanduser("~/.ssh/id_rsa"),
        os.path.expanduser("~/.ssh/id_ed25519"),
        os.path.expanduser("~/.ssh/id_dsa"),
    ]
    
    for key_path in possible_keys:
        if os.path.exists(key_path):
            print(f"找到SSH密钥: {key_path}")
            return key_path
    
    return None

def create_ssh_client():
    """创建SSH客户端"""
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    
    try:
        key_path = find_ssh_key()
        if key_path:
            key = paramiko.RSAKey.from_private_key_file(key_path)
            client.connect(CVM_IP, username=CVM_USER, pkey=key, timeout=30)
        else:
            print("❌ 未找到SSH密钥，请先配置SSH密钥认证")
            print("\n方法1: 生成SSH密钥并上传到CVM")
            print("  ssh-keygen -t rsa")
            print("  ssh-copy-id root@118.25.141.173")
            print("\n方法2: 在腾讯云CVM控制台重置密码")
            return None
        return client
    except paramiko.AuthenticationException:
        print(f"❌ 认证失败！")
        print("   请检查SSH密钥是否已添加到CVM")
        print("   或者尝试使用密码认证（需要在控制台重置密码）")
        return None
    except Exception as e:
        print(f"❌ 连接失败: {e}")
        return None

def execute_command(client, command):
    """执行远程命令"""
    stdin, stdout, stderr = client.exec_command(command, timeout=300)
    exit_status = stdout.channel.recv_exit_status()
    output = stdout.read().decode('utf-8')
    error = stderr.read().decode('utf-8')
    
    if exit_status != 0 and error:
        print(f"⚠️  命令执行失败: {command}")
        print(f"   错误信息: {error}")
        return None
    return output

def main():
    print("="*60)
    print("Velolabs Website - 自动部署到腾讯云CVM (Ubuntu)")
    print("="*60)
    
    # 步骤1: 连接服务器
    print("\n步骤1: 连接到服务器...")
    client = create_ssh_client()
    if not client:
        print("\n请先配置SSH认证后再运行部署脚本")
        return
    
    # 检查系统版本
    print("检查服务器系统...")
    os_info = execute_command(client, "cat /etc/os-release | grep PRETTY_NAME")
    print(f"✓ {os_info.strip()}")
    
    # 步骤2: 初始化服务器环境
    print("\n步骤2: 初始化服务器环境...")
    execute_command(client, "apt-get update -y")
    execute_command(client, "DEBIAN_FRONTEND=noninteractive apt-get install -y curl git nginx")
    
    # 安装Node.js 20.x
    print("安装Node.js...")
    execute_command(client, "curl -fsSL https://deb.nodesource.com/setup_20.x | bash -")
    execute_command(client, "DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs")
    
    # 检查版本
    node_version = execute_command(client, "node -v")
    npm_version = execute_command(client, "npm -v")
    print(f"✓ Node.js: {node_version.strip()}")
    print(f"✓ npm: {npm_version.strip()}")
    
    # 安装PM2
    print("安装PM2...")
    execute_command(client, "npm install -g pm2 --silent")
    
    # 创建目录
    execute_command(client, f"mkdir -p {REMOTE_DIR}")
    execute_command(client, "mkdir -p /var/log/velolabs")
    print("✓ 服务器环境初始化完成")
    
    # 步骤3: 创建部署包
    print("\n步骤3: 创建部署包...")
    deploy_file = os.path.join(PROJECT_DIR, "velolabs-deploy.tar.gz")
    
    with tarfile.open(deploy_file, "w:gz") as tar:
        # 添加.next目录
        if os.path.exists(os.path.join(PROJECT_DIR, ".next")):
            for item in os.listdir(os.path.join(PROJECT_DIR, ".next")):
                tar.add(os.path.join(PROJECT_DIR, ".next", item), arcname=".next/" + item)
        
        # 添加public目录
        if os.path.exists(os.path.join(PROJECT_DIR, "public")):
            tar.add(os.path.join(PROJECT_DIR, "public"), arcname="public")
        
        # 添加package文件
        if os.path.exists(os.path.join(PROJECT_DIR, "package.json")):
            tar.add(os.path.join(PROJECT_DIR, "package.json"), arcname="package.json")
        if os.path.exists(os.path.join(PROJECT_DIR, "package-lock.json")):
            tar.add(os.path.join(PROJECT_DIR, "package-lock.json"), arcname="package-lock.json")
        
        # 添加next配置
        if os.path.exists(os.path.join(PROJECT_DIR, "next.config.ts")):
            tar.add(os.path.join(PROJECT_DIR, "next.config.ts"), arcname="next.config.ts")
        if os.path.exists(os.path.join(PROJECT_DIR, "next.config.mjs")):
            tar.add(os.path.join(PROJECT_DIR, "next.config.mjs"), arcname="next.config.mjs")
    
    print(f"✓ 部署包创建完成: {deploy_file}")
    
    # 步骤4: 上传部署包
    print("\n步骤4: 上传部署包到服务器...")
    sftp = client.open_sftp()
    remote_file = "/tmp/velolabs-deploy.tar.gz"
    sftp.put(deploy_file, remote_file)
    sftp.close()
    print(f"✓ 文件上传完成")
    
    # 步骤5: 解压部署包
    print("\n步骤5: 解压部署包...")
    execute_command(client, f"rm -rf {REMOTE_DIR}/*")
    execute_command(client, f"tar -xzf {remote_file} -C {REMOTE_DIR}")
    execute_command(client, f"rm {remote_file}")
    print("✓ 解压完成")
    
    # 步骤6: 安装依赖
    print("\n步骤6: 安装生产依赖...")
    execute_command(client, f"cd {REMOTE_DIR} && npm install --production --silent")
    print("✓ 依赖安装完成")
    
    # 步骤7: 创建Nginx配置
    print("\n步骤7: 创建Nginx配置...")
    nginx_config = '''server {
    listen 80;
    server_name _;
    
    access_log /var/log/nginx/velolabs-access.log;
    error_log /var/log/nginx/velolabs-error.log;
    
    client_max_body_size 10M;
    
    # Gzip压缩
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript application/json application/javascript application/xml+rss;
    
    # Next.js应用
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
        proxy_read_timeout 300s;
        proxy_connect_timeout 75s;
    }
    
    # 静态资源缓存
    location /_next/static {
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, immutable, max-age=31536000";
    }
    
    location /_next/image {
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
}'''
    
    execute_command(client, "cat > /etc/nginx/sites-available/velolabs << 'EOF'\\n" + nginx_config + "\\nEOF")
    execute_command(client, "ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/")
    execute_command(client, "rm -f /etc/nginx/sites-enabled/default")
    execute_command(client, "nginx -t && systemctl restart nginx")
    print("✓ Nginx配置完成")
    
    # 步骤8: 创建启动脚本
    print("\n步骤8: 创建PM2启动配置...")
    pm2_config = f'''module.exports = {{
  apps: [{{
    name: "velolabs-website",
    script: "node_modules/.bin/next",
    args: "start -p 3000",
    cwd: "{REMOTE_DIR}",
    instances: 1,
    exec_mode: "fork",
    env: {{
      NODE_ENV: "production",
      PORT: 3000
    }},
    error_file: "/var/log/velolabs/err.log",
    out_file: "/var/log/velolabs/out.log",
    log_date_format: "YYYY-MM-DD HH:mm:ss Z",
    merge_logs: true,
    autorestart: true,
    max_memory_restart: "1G"
  }}]
}}'''
    
    execute_command(client, f"cat > {REMOTE_DIR}/ecosystem.config.js << 'EOF'\\n" + pm2_config + "\\nEOF")
    print("✓ PM2配置创建完成")
    
    # 步骤9: 启动应用
    print("\n步骤9: 启动应用...")
    execute_command(client, "pm2 delete velolabs-website 2>/dev/null || true")
    execute_command(client, f"cd {REMOTE_DIR} && pm2 start ecosystem.config.js")
    execute_command(client, "pm2 save")
    execute_command(client, "pm2 startup")
    print("✓ 应用启动完成")
    
    # 步骤10: 验证部署
    print("\n步骤10: 验证部署...")
    execute_command(client, "sleep 5")
    status = execute_command(client, "pm2 status velolabs-website")
    print(status)
    
    print("\n" + "="*60)
    print("✓ 部署完成！")
    print("="*60)
    print(f"🌐 访问地址: http://{CVM_IP}")
    print(f"📊 PM2监控: ssh {CVM_USER}@{CVM_IP} 'pm2 monit'")
    print(f"📝 应用日志: ssh {CVM_USER}@{CVM_IP} 'pm2 logs velolabs-website'")
    print(f"🔧 Nginx日志: ssh {CVM_USER}@{CVM_IP} 'tail -f /var/log/nginx/velolabs-error.log'")
    print("="*60)
    
    # 清理本地部署包
    os.remove(deploy_file)
    print("✓ 清理临时文件完成")
    
    client.close()

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n⚠️  部署被中断")
        sys.exit(1)
    except Exception as e:
        print(f"\n\n❌ 部署失败: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
