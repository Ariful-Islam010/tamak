#!/usr/bin/env bash
set -e

# ==============================================================================
# 🌿 তামাকমুক্ত জীবন (Tobacco Awareness) - Complete Azure Setup & Deployment Script
# Usage:
#   chmod +x setup_azure_vm.sh
#   ./setup_azure_vm.sh [optional_domain]
# Example:
#   ./setup_azure_vm.sh
#   ./setup_azure_vm.sh tamak.jantrasoft.online
# ==============================================================================

echo "=========================================================="
echo "🚀 Starting Automated Deployment for Tobacco Awareness App"
echo "=========================================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 1. Detect Domain / Public IP
if [ -n "$1" ]; then
    DOMAIN="$1"
    echo "🌐 Using provided domain: $DOMAIN"
else
    echo "🔍 Detecting Public IP..."
    PUBLIC_IP=$(curl -s https://api.ipify.org || curl -s http://ifconfig.me || curl -s http://icanhazip.com || echo "")
    if [ -z "$PUBLIC_IP" ]; then
        echo "⚠️ Could not auto-detect public IP. Please provide domain/IP as argument:"
        echo "   ./setup_azure_vm.sh <your-azure-public-ip>.sslip.io"
        exit 1
    fi
    DOMAIN="${PUBLIC_IP}.sslip.io"
    echo "🌐 Auto-configured domain with SSL: https://$DOMAIN"
fi

# 2. Update System Packages
echo "🔄 Updating system packages..."
sudo apt-get update -y
sudo apt-get install -y curl wget git ufw build-essential debian-keyring debian-archive-keyring apt-transport-https

# 3. Setup 2GB Swap (Important for Azure B1s 1GB RAM)
if [ ! -f /swapfile ]; then
    echo "⚡ Creating 2GB swap space to ensure smooth execution..."
    sudo fallocate -l 2G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

# 4. Install Node.js 20.x LTS & PM2
if ! command -v node &> /dev/null; then
    echo "📦 Installing Node.js 20..."
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
    sudo apt-get install -y nodejs
fi
sudo npm install -g pm2

# 5. Install & Configure PostgreSQL 15/16
if ! command -v psql &> /dev/null; then
    echo "🐘 Installing PostgreSQL..."
    sudo apt-get install -y postgresql postgresql-contrib
    sudo systemctl enable postgresql
    sudo systemctl start postgresql
fi

DB_NAME="tamak"
DB_USER="tamak_user"
DB_PASS="tamak_secure_password_123"

echo "🔐 Setting up PostgreSQL database ($DB_NAME) and user ($DB_USER)..."
sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME'" | grep -q 1 || \
sudo -u postgres psql -c "CREATE DATABASE $DB_NAME;"

sudo -u postgres psql -tc "SELECT 1 FROM pg_roles WHERE rolname = '$DB_USER'" | grep -q 1 || \
sudo -u postgres psql -c "CREATE USER $DB_USER WITH ENCRYPTED PASSWORD '$DB_PASS';"

sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;"
sudo -u postgres psql -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO $DB_USER;"
sudo -u postgres psql -d $DB_NAME -c "ALTER SCHEMA public OWNER TO $DB_USER;"

# 6. Apply schema.sql
if [ -f "$SCRIPT_DIR/schema.sql" ]; then
    echo "📄 Applying schema.sql to database..."
    PGPASSWORD="$DB_PASS" psql -h localhost -U "$DB_USER" -d "$DB_NAME" -f "$SCRIPT_DIR/schema.sql" || true
fi

# 7. Generate .env file
echo "📝 Writing production .env file..."
cat <<EOF > "$SCRIPT_DIR/.env"
APP_ENV=production
PORT=3000
PUBLIC_URL=https://$DOMAIN
BACKEND_URL=https://$DOMAIN
JWT_SECRET=super_secure_jwt_secret_token_12345
ADMIN_PASSWORD=tamak_admin_2024
DATABASE_URL=postgres://$DB_USER:$DB_PASS@localhost:5432/$DB_NAME
GROQ_API_KEY=${GROQ_API_KEY:-your_groq_api_key_here}
MAX_UPLOAD_STORAGE_BYTES=1073741824
EOF

# Ensure uploads directory exists
mkdir -p "$SCRIPT_DIR/uploads"

# 8. Install NPM dependencies
echo "📦 Installing npm dependencies..."
npm install --omit=dev

# 9. Start Application with PM2
echo "🚀 Starting backend with PM2..."
pm2 delete tamak-backend 2>/dev/null || true
pm2 start server.js --name tamak-backend
pm2 save

# Setup PM2 startup script
STARTUP_CMD=$(pm2 startup systemd -u $USER --hp $HOME | grep -E "sudo" || true)
if [ -n "$STARTUP_CMD" ]; then
    eval "$STARTUP_CMD" || true
fi

# 10. Install & Configure Caddy (Automatic HTTPS SSL)
echo "🔒 Configuring Caddy Web Server for Automatic HTTPS SSL..."
if ! command -v caddy &> /dev/null; then
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg --yes
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
    sudo apt-get update -y
    sudo apt-get install -y caddy
fi

sudo tee /etc/caddy/Caddyfile > /dev/null <<EOF
$DOMAIN {
    reverse_proxy localhost:3000
}
EOF

sudo systemctl restart caddy
sudo systemctl enable caddy

echo "=========================================================="
echo "🎉 DEPLOYMENT SUCCESSFUL!"
echo "=========================================================="
echo "🔗 Backend is live at: https://$DOMAIN"
echo "🩺 Health Check Test:"
curl -s http://localhost:3000/
echo ""
echo "📱 Update Flutter .env (tobacco_awareness/.env) with:"
echo "   BACKEND_URL=https://$DOMAIN"
echo "=========================================================="

