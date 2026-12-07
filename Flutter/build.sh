
#!/usr/bin/env bash
set -e

echo "Installing Flutter SDK..."
git clone https://github.com/flutter/flutter.git --depth 1 -b stable /tmp/flutter
export PATH="/tmp/flutter/bin:$PATH"

flutter config --enable-web
flutter pub get

# Verify Google Maps API key
if [ -z "$GOOGLE_MAPS_API_KEY" ]; then
  echo "ERROR: GOOGLE_MAPS_API_KEY is missing in Vercel Environment Variables"
  exit 1
fi

# Generate Google Maps configuration during deployment
cat > web/maps_config.js <<EOF
document.write('<script src="https://maps.googleapis.com/maps/api/js?key=${GOOGLE_MAPS_API_KEY}"><\/script>');
EOF

echo "Building Food Atlas Flutter Web..."

flutter build web --release \
  --no-wasm-dry-run \
  --dart-define=API_BASE_URL=https://food-atlas.onrender.com

echo "Flutter web build completed!"
