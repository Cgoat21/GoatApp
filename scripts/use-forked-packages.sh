#!/bin/bash
# Switch GoatApp to use Cgoat21 forks so Xcode Cloud only needs access to your repos.
# Run this AFTER creating the forks on GitHub (see XCODE_CLOUD_SETUP.md).

set -e
cd "$(dirname "$0")/.."
PBX="GoatApp.xcodeproj/project.pbxproj"

# Check forks exist (optional - we can't easily verify without API)
echo "Updating project to use Cgoat21 forks..."

# Replace supabase-swift URL
sed -i '' 's|https://github.com/supabase/supabase-swift.git|https://github.com/Cgoat21/supabase-swift.git|g' "$PBX"

# Replace purchases-ios-spm URL  
sed -i '' 's|https://github.com/RevenueCat/purchases-ios-spm.git|https://github.com/Cgoat21/purchases-ios-spm.git|g' "$PBX"

echo "Done. Your project now uses:"
echo "  - Cgoat21/supabase-swift"
echo "  - Cgoat21/purchases-ios-spm"
echo ""
echo "IMPORTANT: Your supabase-swift fork must have Package.swift modified to use"
echo "Cgoat21 forks of pointfreeco packages. See XCODE_CLOUD_SETUP.md for details."
echo ""
echo "Run: xcodebuild -resolvePackageDependencies -project GoatApp.xcodeproj -scheme GoatApp"
echo "to verify packages resolve."
