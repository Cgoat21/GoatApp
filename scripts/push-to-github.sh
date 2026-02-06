#!/bin/bash
# Push GoatApp to GitHub. Run this in Terminal.app (not Cursor) so you can enter credentials.
cd "$(dirname "$0")/.."
echo "Pushing to https://github.com/Cgoat21/GoatApp.git ..."
echo "If prompted: Username = Cgoat21, Password = your Personal Access Token"
echo ""
git push -u origin main
echo ""
echo "Push complete. Verify at: https://github.com/Cgoat21/GoatApp"
