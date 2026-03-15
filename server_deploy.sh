cd /var/www/velolabs-website
sudo rm -rf *
sudo tar -xzf /tmp/velolabs-deploy.tar.gz
sudo rm /tmp/velolabs-deploy.tar.gz
sudo chown -R ubuntu:ubuntu /var/www/velolabs-website
npm install --production
cat > ecosystem.config.js << 'EOF'
module.exports = {
  apps: [{
    name: "velolabs-website",
    script: "node_modules/.bin/next",
    args: "start -p 3000",
    cwd: "/var/www/velolabs-website",
    instances: 1,
    exec_mode: "fork",
    env: { NODE_ENV: "production", PORT: 3000 },
    error_file: "/var/log/velolabs/err.log",
    out_file: "/var/log/velolabs/out.log",
    log_date_format: "YYYY-MM-DD HH:mm:ss Z",
    merge_logs: true,
    autorestart: true,
    max_memory_restart: "1G"
  }]
}
EOF
pm2 delete velolabs-website 2>/dev/null || true
pm2 start ecosystem.config.js
pm2 save
pm2 startup
sleep 8
pm2 status
curl -s http://localhost:3000 | head -15
