#!/usr/bin/env python3
"""
自动部署脚本 - 使用expect自动输入密码
"""
import subprocess
import os
import sys

CVM_IP = "118.25.141.173"
CVM_USER = "root"
CVM_PASSWORD = "Chris@1989"
PROJECT_DIR = os.path.dirname(os.path.abspath(__file__))
REMOTE_DIR = "/var/www/velolabs-website"

def run_ssh_command(command):
    """使用expect自动输入密码执行SSH命令"""
    cmd = f"""expect << 'EXPECT_EOF'
set timeout 300
spawn {command}

expect {{
    "password:" {{
        send "{CVM_PASSWORD}\\r"
        exp_continue
    }}
    "yes/no?" {{
        send "yes\\r"
        exp_continue
    }}
    timeout {{
        wait
    }}
    eof
}}

EXPECT_EOF
"""
    result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return result.returncode, result.stdout, result.stderr

def main():
    print("="*60)
    print("Velolabs Website - 自动部署到腾讯云CVM (Ubuntu)")
    print("="*60)
    
    # 步骤1: 创建部署包
    print("\n步骤1: 创建部署包...")
    os.chdir(PROJECT_DIR)
    
    files_to_include = [
        ".next",
        "public",
        "package.json",
        "package-lock.json",
        "next.config.ts",
        "next.config.mjs"
    ]
    
    tar_cmd = f"tar -czf velolabs-deploy.tar.gz " + " ".join(
        [f for f in files_to_include if os.path.exists(os.path.join(PROJECT_DIR, f))]
    )
    
    result = subprocess.run(tar_cmd, shell=True, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"❌ 部署包创建失败: {result.stderr}")
        sys.exit(1)
    
    print("✓ 部署包创建完成")
    
    # 步骤2: 上传部署包
    print("\n步骤2: 上传部署包到服务器...")
    scp_cmd = f"scp velolabs-deploy.tar.gz {CVM_USER}@{CVM_IP}:/tmp/"
    
    returncode, stdout, stderr = run_ssh_command(scp_cmd)
    if returncode != 0:
        print(f"❌ 上传失败: {stderr}")
        sys.exit(1)
    
    print("✓ 文件上传完成")
    
    # 步骤3: 执行部署命令
    print("\n步骤3: 在服务器上执行部署...")
    
    deploy_script = f"""set -e
echo "更新系统..."
apt-get update -y

echo "安装必要工具..."
DEBIAN_FRONTEND=noninteractive apt-get install -y curl git nginx

echo "安装Node.js 20.x..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs

echo "Node.js版本: \$(node -v)"
echo "npm版本: \$(npm -v)"

echo "安装PM2..."
npm install -g pm2 --silent

echo "创建目录..."
mkdir -p {REMOTE_DIR}
mkdir -p /var/log/velolabs

echo "解压部署包..."
cd {REMOTE_DIR}
rm -rf * 2>/dev/null || true
tar -xzf /tmp/velolabs-deploy.tar.gz
rm /tmp/velolabs-deploy.tar.gz

echo "安装依赖..."
npm install --production

echo "创建Nginx配置..."
cat > /etc/nginx/sites-available/velolabs << 'EOF_NGINX'
server {{
    listen 80;
    server_name _;
    access_log /var/log/nginx/velolabs-access.log;
    error_log /var/log/nginx/velolabs-error.log;
    client_max_body_size 10M;
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript application/json application/javascript application/xml+rss;
    location / {{
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
        proxy_read_timeout 300s;
        proxy_connect_timeout 75s;
    }}
    location /_next/static {{
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, immutable, max-age=31536000";
    }}
    location /_next/image {{
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }}
}}
EOF_NGINX

echo "启用Nginx配置..."
ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

echo "创建PM2配置..."
cat > ecosystem.config.js << 'EOF_PM2'
module.exports = {{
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
}}
EOF_PM2

echo "启动应用..."
pm2 delete velolabs-website 2>/dev/null || true
pm2 start ecosystem.config.js
pm2 save
pm2 startup

echo "验证部署..."
sleep 3
pm2 status

echo "部署完成！"
"""
    
    # 使用heredoc传递脚本
    ssh_cmd = f"""ssh {CVM_USER}@{CVM_IP} "bash -s" << 'END_SCRIPT'
{deploy_script}
END_SCRIPT"""
    
    returncode, stdout, stderr = run_ssh_command(ssh_cmd)
    print(stdout)
    
    if returncode != 0:
        print(f"❌ 部署失败: {stderr}")
        sys.exit(1)
    
    # 清理本地文件
    os.remove("velolabs-deploy.tar.gz")
    print("✓ 清理临时文件完成")
    
    print("\n" + "="*60)
    print("✓ 部署完成！")
    print("="*60)
    print(f"🌐 访问地址: http://{CVM_IP}")
    print(f"📊 PM2监控: ssh {CVM_USER}@{CVM_IP} 'pm2 monit'")
    print(f"📝 应用日志: ssh {CVM_USER}@{CVM_IP} 'pm2 logs velolabs-website'")
    print(f"🔧 Nginx日志: ssh {CVM_USER}@{CVM_IP} 'tail -f /var/log/nginx/velolabs-error.log'")
    print("="*60)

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
