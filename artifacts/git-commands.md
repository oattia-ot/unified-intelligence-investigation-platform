# Set version (update this value as needed)
export VERSION="v0r1m7"

# Write a clean version file
cat > release.txt << EOF
UIIP (unified intelligence & investigation platform) is one modular, AI-enabled platform for SIGINT, HUMINT, VISINT and investigation data. It draws on ECM, data management, search, knowledge graph, AI and integration technologies.
=============================
Version: ${VERSION:-unknown}
Pushed to GitHub: $(date '+%Y-%m-%d %H:%M:%S %Z')
EOF

# Initialize and connect to remote (only needed once)
git init
git remote add origin https://github.com/oattia-ot/unified-intelligence-investigation-platform.git
git branch -M main

# Stage, commit and push
git add .
git commit -m "${VERSION}"
git push -u origin main          # preferred: sets upstream tracking
# git push -f origin main        # only when you intentionally want to overwrite remote history