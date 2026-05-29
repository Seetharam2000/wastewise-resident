#!/bin/bash

set -e

mkdir -p bias-autopsy/backend/routers
mkdir -p bias-autopsy/backend/services
mkdir -p bias-autopsy/backend/models
mkdir -p bias-autopsy/backend/db
mkdir -p bias-autopsy/frontend
mkdir -p bias-autopsy/.github/workflows

# .gitignore
cat > bias-autopsy/.gitignore <<'EOF'
.env
.env.local
.env.production
__pycache__/
*.py[cod]
venv/
.venv/
node_modules/
dist/
backend/uploads/
*.csv
.idea/
.vscode/
.DS_Store
*.log
logs/
EOF

# README.md
cat > bias-autopsy/README.md <<'EOF'
# Bias Autopsy

Upload a dataset, detect hidden biases, get plain-English audit reports.

## Setup

_\<Details to be added\>_

## Running locally

_\<Instructions coming soon\>_

## Branching strategy

_\<Professional branching strategy details will be documented here\>_
EOF

# Backend files with docstrings

cat > bias-autopsy/backend/main.py <<EOF
\"\"\"Main entry point for Bias Autopsy backend.\"\"\"
EOF

cat > bias-autopsy/backend/requirements.txt <<EOF
# Requirements for Bias Autopsy backend.
EOF

cat > bias-autopsy/backend/.env.example <<EOF
# Example environment file for Bias Autopsy backend.
EOF

cat > bias-autopsy/backend/routers/__init__.py <<EOF
\"\"\"Router package for Bias Autopsy backend.\"\"\"
EOF

cat > bias-autopsy/backend/routers/upload.py <<EOF
\"\"\"Router for upload endpoints.\"\"\"
EOF

cat > bias-autopsy/backend/routers/audit.py <<EOF
\"\"\"Router for audit endpoints.\"\"\"
EOF

cat > bias-autopsy/backend/routers/report.py <<EOF
\"\"\"Router for report endpoints.\"\"\"
EOF

cat > bias-autopsy/backend/services/__init__.py <<EOF
\"\"\"Services package for Bias Autopsy backend.\"\"\"
EOF

cat > bias-autopsy/backend/services/bias_engine.py <<EOF
\"\"\"Bias engine service.\"\"\"
EOF

cat > bias-autopsy/backend/services/llm_router.py <<EOF
\"\"\"LLM router service.\"\"\"
EOF

cat > bias-autopsy/backend/services/narrative.py <<EOF
\"\"\"Narrative service.\"\"\"
EOF

cat > bias-autopsy/backend/models/__init__.py <<EOF
\"\"\"Models package for Bias Autopsy backend.\"\"\"
EOF

cat > bias-autopsy/backend/models/audit_model.py <<EOF
\"\"\"Audit model definition.\"\"\"
EOF

cat > bias-autopsy/backend/db/__init__.py <<EOF
\"\"\"DB package for Bias Autopsy backend.\"\"\"
EOF

cat > bias-autopsy/backend/db/mongo.py <<EOF
\"\"\"MongoDB integration module.\"\"\"
EOF

# GitHub workflow placeholder
cat > bias-autopsy/.github/workflows/ci.yml <<EOF
# Placeholder for CI workflow
name: CI

on:
  push:
    branches: [ main, develop, feature/** ]
  pull_request:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      # Add build/test steps here
EOF

# Initialize git
cd bias-autopsy
git init
git add .gitignore README.md
git commit -m "chore: initial repo setup"
git branch -M main
git checkout -b develop
git checkout -b feature/project-scaffold develop
git add .
git commit -m "chore: scaffold full project folder structure"