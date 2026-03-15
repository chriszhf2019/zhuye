#!/usr/bin/env python3
"""检查服务器环境和已安装的软件"""
import paramiko

CVM_IP = "118.25.141.173"
SSH_USER = "root"
SSH_PASSWORD = "Chris@1989"

def main():
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(CVM_IP, username=SSH_USER, password=SSH_PASSWORD)

    print("=" * 50)
    print("服务器环境检查")
    print("=" * 50)

    # 检查操作系统
    print("\n1. 操作系统信息:")
    stdin, stdout, stderr = client.exec_command("cat /etc/os-release")
    print(stdout.read().decode())

    # 检查已安装的软件
    print("\n2. 检查软件:")
    for software in ["node", "npm", "nginx", "pm2"]:
        stdin, stdout, stderr = client.exec_command(f"which {software}")
        result = stdout.read().decode().strip()
        if result:
            print(f"   ✓ {software}: {result}")
        else:
            print(f"   ✗ {software}: 未安装")

    # 检查Node版本
    print("\n3. Node版本:")
    stdin, stdout, stderr = client.exec_command("node --version 2>/dev/null || echo '未安装'")
    print(f"   {stdout.read().decode().strip()}")

    # 检查NPM版本
    print("\n4. NPM版本:")
    stdin, stdout, stderr = client.exec_command("npm --version 2>/dev/null || echo '未安装'")
    print(f"   {stdout.read().decode().strip()}")

    # 检查Nginx版本
    print("\n5. Nginx版本:")
    stdin, stdout, stderr = client.exec_command("nginx -v 2>&1 || echo '未安装'")
    print(f"   {stdout.read().decode().strip()}")

    client.close()

if __name__ == "__main__":
    main()
