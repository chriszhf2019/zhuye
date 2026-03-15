#!/bin/bash

CVM_IP="118.25.141.173"
CVM_USER="ubuntu"
CVM_PASSWORD="Chris@1989"

expect << EOF
set timeout 60
spawn ssh ${CVM_USER}@${CVM_IP}
expect {
    "password:" {
        send "${CVM_PASSWORD}\r"
    }
    "yes/no?" {
        send "yes\r"
        exp_continue
    }
}
expect {
    "*~*" {
        send "echo '=== 系统信息 ==='\r"
        expect "*~*"
        send "cat /etc/os-release | grep PRETTY_NAME\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== Nginx状态 ==='\r"
        expect "*~*"
        send "sudo systemctl status nginx --no-pager | head -15\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== PM2状态 ==='\r"
        expect "*~*"
        send "pm2 status\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== 防火墙状态 ==='\r"
        expect "*~*"
        send "sudo ufw status || echo 'UFW未安装'\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== 端口监听 ==='\r"
        expect "*~*"
        send "sudo netstat -tlnp | grep -E ':(80|3000|443)'\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== 应用日志（最后20行） ==='\r"
        expect "*~*"
        send "tail -20 /var/log/velolabs/out.log\r"
        expect "*~*"
        send "exit\r"
    }
    eof
}
EOF
