#!/bin/bash

CVM_IP="118.25.141.173"
CVM_USER="root"
CVM_PASSWORD="Chris@1989"

echo "============================================================"
echo "验证部署状态"
echo "============================================================"

echo ""
echo "检查应用状态..."

expect << EOF
set timeout 30
spawn ssh ${CVM_USER}@${CVM_IP}
expect {
    "password:" {
        send "${CVM_PASSWORD}\r"
    }
}
expect "*~#" {
    send "pm2 status\r"
    expect "~#"
    send "curl -s http://localhost:3000 | head -20\r"
    expect "~#"
    send "systemctl status nginx | head -10\r"
    expect "~#"
    send "exit\r"
    expect eof
}
EOF

echo ""
echo "============================================================"
echo "测试外网访问..."
echo "============================================================"
echo "访问地址: http://${CVM_IP}"
echo ""

# 测试外网访问
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://${CVM_IP} --max-time 10)

if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "304" ]; then
    echo "✓ 网站访问成功 (HTTP $HTTP_CODE)"
    echo "✓ 部署成功！"
else
    echo "⚠️  网站访问失败 (HTTP $HTTP_CODE)"
    echo "   可能需要等待几秒让应用完全启动..."
fi

echo ""
echo "============================================================"
echo "常用管理命令:"
echo "============================================================"
echo "连接服务器: ssh ${CVM_USER}@${CVM_IP}"
echo "查看应用状态: pm2 status"
echo "查看日志: pm2 logs velolabs-website"
echo "重启应用: pm2 restart velolabs-website"
echo "查看Nginx日志: tail -f /var/log/nginx/velolabs-error.log"
echo "============================================================"
