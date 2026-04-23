#!/bin/bash
# ============================================================
# Downgrade Builder ERP from Laravel 13 (PHP 8.3) to Laravel 12 (PHP 8.2)
# Run this ONLY if your server has PHP 8.2
# ============================================================

cd /home/faisal/sites/builder-app/builder-web

echo "Downgrading to Laravel 12 (PHP 8.2 compatible)..."

# Update composer.json
sed -i 's/"php": "^8.3"/"php": "^8.2"/' composer.json
sed -i 's/"laravel\/framework": "^13.0"/"laravel\/framework": "^12.0"/' composer.json
sed -i 's/"phpunit\/phpunit": "^12.5.12"/"phpunit\/phpunit": "^11.0"/' composer.json
sed -i 's/"laravel\/ui": "^4.6"/"laravel\/ui": "^4.5"/' composer.json

echo "Updated composer.json"

# Remove lock file and vendor
rm -f composer.lock

echo "Running composer update..."
composer update --no-interaction

echo ""
echo "✓ Done! Project now works with PHP 8.2"
echo ""
echo "Deploy steps:"
echo "1. Upload builder-web/ to your server"
echo "2. Run: composer install --no-dev --optimize-autoloader"
echo "3. Run: php artisan migrate --seed"
echo "4. Run: php artisan config:cache"
echo "5. Set APP_ENV=production and APP_DEBUG=false in .env"
