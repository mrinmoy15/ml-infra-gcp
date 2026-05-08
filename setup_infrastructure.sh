#!/bin/bash
# setup_infra_structure.sh
# Creates the full ml-infra-gcp terraform directory structure
# Run from: ~/my_linux_projects/projects/ml-infra-gcp

set -e  # exit on any error

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ml-infra-gcp — Terraform Structure Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Root level files ──
echo ""
echo "Creating root files..."
touch .gitignore
echo "  ✅ .gitignore"

# ── Environments ──
echo ""
echo "Creating environments..."

# dev
mkdir -p environments/dev
touch environments/dev/versions.tf
touch environments/dev/main.tf
touch environments/dev/variables.tf
touch environments/dev/outputs.tf
touch environments/dev/terraform.tfvars.example  # example only — real one is gitignored
echo "  ✅ environments/dev/versions.tf"
echo "  ✅ environments/dev/main.tf"
echo "  ✅ environments/dev/variables.tf"
echo "  ✅ environments/dev/outputs.tf"
echo "  ✅ environments/dev/terraform.tfvars.example"

# staging
mkdir -p environments/staging
touch environments/staging/versions.tf
touch environments/staging/main.tf
touch environments/staging/variables.tf
touch environments/staging/outputs.tf
touch environments/staging/terraform.tfvars.example
echo "  ✅ environments/staging/versions.tf"
echo "  ✅ environments/staging/main.tf"
echo "  ✅ environments/staging/variables.tf"
echo "  ✅ environments/staging/outputs.tf"
echo "  ✅ environments/staging/terraform.tfvars.example"

# prod
mkdir -p environments/prod
touch environments/prod/versions.tf
touch environments/prod/main.tf
touch environments/prod/variables.tf
touch environments/prod/outputs.tf
touch environments/prod/terraform.tfvars.example
echo "  ✅ environments/prod/versions.tf"
echo "  ✅ environments/prod/main.tf"
echo "  ✅ environments/prod/variables.tf"
echo "  ✅ environments/prod/outputs.tf"
echo "  ✅ environments/prod/terraform.tfvars.example"

# ── Modules ──
echo ""
echo "Creating modules..."

# apis module
mkdir -p modules/apis
touch modules/apis/main.tf
touch modules/apis/variables.tf
touch modules/apis/outputs.tf
echo "  ✅ modules/apis/"

# gcs module
mkdir -p modules/gcs
touch modules/gcs/main.tf
touch modules/gcs/variables.tf
touch modules/gcs/outputs.tf
echo "  ✅ modules/gcs/"

# iam module
mkdir -p modules/iam
touch modules/iam/main.tf
touch modules/iam/variables.tf
touch modules/iam/outputs.tf
echo "  ✅ modules/iam/"

# bigquery module
mkdir -p modules/bigquery
touch modules/bigquery/main.tf
touch modules/bigquery/variables.tf
touch modules/bigquery/outputs.tf
echo "  ✅ modules/bigquery/"

# future modules — blank placeholders
mkdir -p modules/vertex_workbench
touch modules/vertex_workbench/main.tf
touch modules/vertex_workbench/variables.tf
touch modules/vertex_workbench/outputs.tf
echo "  ✅ modules/vertex_workbench/ (placeholder)"

mkdir -p modules/vertex_training
touch modules/vertex_training/main.tf
touch modules/vertex_training/variables.tf
touch modules/vertex_training/outputs.tf
echo "  ✅ modules/vertex_training/ (placeholder)"

mkdir -p modules/ray_cluster
touch modules/ray_cluster/main.tf
touch modules/ray_cluster/variables.tf
touch modules/ray_cluster/outputs.tf
echo "  ✅ modules/ray_cluster/ (placeholder)"

mkdir -p modules/networking
touch modules/networking/main.tf
touch modules/networking/variables.tf
touch modules/networking/outputs.tf
echo "  ✅ modules/networking/ (placeholder)"

mkdir -p modules/monitoring
touch modules/monitoring/main.tf
touch modules/monitoring/variables.tf
touch modules/monitoring/outputs.tf
echo "  ✅ modules/monitoring/ (placeholder)"

# ── Credentials directory ──
echo ""
echo "Creating credentials directory..."
mkdir -p credentials
touch credentials/.gitkeep   # keep folder in git but not contents
echo "  ✅ credentials/ (gitignored)"

# ── GitHub Actions ──
echo ""
echo "Creating GitHub Actions..."
mkdir -p .github/workflows
touch .github/workflows/terraform.yml
echo "  ✅ .github/workflows/terraform.yml"

# ── .gitignore ──
echo ""
echo "Updating .gitignore..."

# Smart append — only add entries that don't already exist
# Never overwrites existing content or duplicates lines

add_if_missing() {
    local LINE="$1"
    local FILE=".gitignore"
    if ! grep -qxF "${LINE}" "${FILE}" 2>/dev/null; then
        echo "${LINE}" >> "${FILE}"
    fi
}

# Create if doesn't exist
touch .gitignore

add_if_missing "# Terraform state — never commit"
add_if_missing "*.tfstate"
add_if_missing "*.tfstate.backup"
add_if_missing ".terraform/"
add_if_missing ".terraform.lock.hcl"
add_if_missing ""
add_if_missing "# Credentials — never commit"
add_if_missing "credentials/*.json"
add_if_missing "credentials/*.pem"
add_if_missing "credentials/*.key"
add_if_missing ""
add_if_missing "# Real tfvars — never commit"
add_if_missing "# (only .example files are committed)"
add_if_missing "terraform.tfvars"
add_if_missing "*.tfvars.local"
add_if_missing ""
add_if_missing "# OS"
add_if_missing ".DS_Store"
add_if_missing "Thumbs.db"
add_if_missing ""
add_if_missing "# Keep credentials folder in git (empty)"
add_if_missing "!credentials/.gitkeep"

echo "  ✅ .gitignore updated (no duplicates)"

# ── Final structure summary ──
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Structure created successfully!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "ml-infra-gcp/"
echo "├── .gitignore"
echo "├── README.md"
echo "├── credentials/                  ← gitignored, SA keys go here"
echo "├── .github/"
echo "│   └── workflows/"
echo "│       └── terraform.yml"
echo "├── environments/"
echo "│   ├── dev/                      ← start here"
echo "│   │   ├── versions.tf           ← provider + terraform version"
echo "│   │   ├── main.tf               ← calls modules"
echo "│   │   ├── variables.tf          ← input variables"
echo "│   │   ├── outputs.tf            ← output values"
echo "│   │   └── terraform.tfvars.example"
echo "│   ├── staging/                  ← identical structure to dev"
echo "│   │   ├── versions.tf"
echo "│   │   ├── main.tf"
echo "│   │   ├── variables.tf"
echo "│   │   ├── outputs.tf"
echo "│   │   └── terraform.tfvars.example"
echo "│   └── prod/                     ← identical structure to dev"
echo "│       ├── versions.tf"
echo "│       ├── main.tf"
echo "│       ├── variables.tf"
echo "│       ├── outputs.tf"
echo "│       └── terraform.tfvars.example"
echo "└── modules/                      ← reusable, shared across all envs"
echo "    ├── apis/                     ← enable GCP APIs"
echo "    ├── gcs/                      ← GCS bucket"
echo "    ├── iam/                      ← service accounts + IAM"
echo "    ├── bigquery/                 ← BigQuery permissions"
echo "    ├── vertex_workbench/         ← future: Jupyter on GCP"
echo "    ├── vertex_training/          ← future: managed training jobs"
echo "    ├── ray_cluster/              ← future: Ray on GKE"
echo "    ├── networking/               ← future: VPC, subnets"
echo "    └── monitoring/               ← future: alerts, dashboards"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Key concept:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  All 3 environments call the SAME modules."
echo "  Only terraform.tfvars values differ:"
echo ""
echo "  dev:     environment=dev     force_destroy=true"
echo "  staging: environment=staging force_destroy=true"
echo "  prod:    environment=prod    force_destroy=false"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Deployment flow:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  dev → test changes here first"
echo "   ↓"
echo "  staging → validate at full scale"
echo "   ↓"
echo "  prod → production, protected"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Next steps:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  1. Fill in each .tf file step by step"
echo "  2. cp environments/dev/terraform.tfvars.example \\"
echo "        environments/dev/terraform.tfvars"
echo "     → add your project details"
echo "  3. cd environments/dev"
echo "  4. terraform init"
echo "  5. terraform plan"
echo "  6. terraform apply"
echo ""