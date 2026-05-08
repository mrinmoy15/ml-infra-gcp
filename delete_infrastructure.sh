#!/bin/bash
# delete_infra_structure.sh
# Deletes the terraform directory structure for ml-infra-gcp
# Run from: ~/my_linux_projects/projects/ml-infra-gcp
#
# WARNING: This only deletes the LOCAL file structure
#          It does NOT destroy GCP resources
#          Run: make destroy FIRST if you have live GCP resources

set -e  # exit on any error

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ml-infra-gcp — Delete Local Structure"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  ⚠️  WARNING: This deletes local files only."
echo "  ⚠️  Run 'make destroy' FIRST if you have"
echo "  ⚠️  live GCP resources to avoid orphaned"
echo "  ⚠️  cloud resources and unexpected billing."
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Safety confirmation ──
read -p "  Are you sure? Type 'yes' to continue: " CONFIRM
echo ""

if [ "${CONFIRM}" != "yes" ]; then
    echo "  ❌ Aborted — no files deleted"
    exit 0
fi

# ── Check for live terraform state ──
# Warn if terraform state exists — means GCP resources may be live
echo "Checking for live terraform state..."

FOUND_STATE=false
for ENV in dev staging prod; do
    if [ -f "environments/${ENV}/terraform.tfstate" ]; then
        echo "  ⚠️  Live state found: environments/${ENV}/terraform.tfstate"
        FOUND_STATE=true
    fi
done

if [ "${FOUND_STATE}" = "true" ]; then
    echo ""
    echo "  ⚠️  WARNING: Terraform state files found."
    echo "  ⚠️  This means GCP resources may still be running."
    echo "  ⚠️  Run 'make destroy ENV=<env>' for each environment"
    echo "  ⚠️  before deleting local structure."
    echo ""
    read -p "  Continue anyway? Type 'yes' to force delete: " FORCE
    echo ""
    if [ "${FORCE}" != "yes" ]; then
        echo "  ❌ Aborted — run 'make destroy' first"
        exit 0
    fi
fi

# ── Delete environments ──
echo "Deleting environments..."

for ENV in dev staging prod; do
    if [ -d "environments/${ENV}" ]; then
        rm -rf environments/${ENV}
        echo "  ✅ environments/${ENV}/ deleted"
    else
        echo "  ⏭️  environments/${ENV}/ not found, skipping"
    fi
done

# Remove parent if empty
if [ -d "environments" ] && [ -z "$(ls -A environments)" ]; then
    rm -rf environments
    echo "  ✅ environments/ deleted"
fi

# ── Delete modules ──
echo ""
echo "Deleting modules..."

for MODULE in apis gcs iam bigquery vertex_workbench vertex_training ray_cluster networking monitoring; do
    if [ -d "modules/${MODULE}" ]; then
        rm -rf modules/${MODULE}
        echo "  ✅ modules/${MODULE}/ deleted"
    else
        echo "  ⏭️  modules/${MODULE}/ not found, skipping"
    fi
done

# Remove parent if empty
if [ -d "modules" ] && [ -z "$(ls -A modules)" ]; then
    rm -rf modules
    echo "  ✅ modules/ deleted"
fi

# ── Delete GitHub Actions ──
echo ""
echo "Deleting GitHub Actions..."
if [ -f ".github/workflows/terraform.yml" ]; then
    rm -f .github/workflows/terraform.yml
    echo "  ✅ .github/workflows/terraform.yml deleted"
fi

if [ -d ".github/workflows" ] && [ -z "$(ls -A .github/workflows)" ]; then
    rm -rf .github/workflows
    echo "  ✅ .github/workflows/ deleted"
fi

if [ -d ".github" ] && [ -z "$(ls -A .github)" ]; then
    rm -rf .github
    echo "  ✅ .github/ deleted"
fi

# ── Keep root files ──
echo ""
echo "  ℹ️  .gitignore kept intentionally"
echo "  ℹ️  credentials/ folder kept intentionally"
echo "  ℹ️  Delete manually if needed"

# ── Summary ──
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Local structure deleted successfully!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  Kept:"
echo "  ├── .gitignore      ← preserved always"
echo "  ├── credentials/    ← SA keys (delete manually)"
echo "  ├── Makefile        ← preserved"
echo "  ├── README.md       ← preserved"
echo "  └── *.sh scripts    ← preserved"
echo ""
echo "  To recreate structure:"
echo "  bash setup_infra_structure.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Typical workflow after restructuring:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  1. bash setup_infra_structure.sh  ← recreate"
echo "  2. Fill in .tf files"
echo "  3. make init"
echo "  4. make plan"
echo "  5. make apply"
echo ""