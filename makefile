# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# ml-infra-gcp Makefile
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

# Declare ALL non-file targets as PHONY
.PHONY: help setup teardown auth-login auth-adc auth init plan apply destroy  

.DEFAULT_GOAL := help  # gives default run for just "make"



# ── Variables ──
ENV ?= dev
ROOT_DIR := $(shell pwd)

help:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  ml-infra-gcp — Available commands"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo ""
	@echo "  make help          → show this message"
	@echo "  make setup         → create terraform structure"
	@echo "  make teardown      → delete local structure"
	@echo ""
	@echo "  make auth-login    → gcloud login"
	@echo "  make auth-adc      → application default credentials"
	@echo "  make auth          → run all auth steps"
	@echo ""
	@echo "  make init             → terraform init (default: dev)"
	@echo "  make init ENV=staging → init staging environment"
	@echo "  make init ENV=prod    → init prod environment"
	@echo ""
	@echo "  make plan              → terraform plan (default: dev)"
	@echo "  make plan ENV=staging  → plan staging environment"
	@echo "  make plan ENV=prod     → plan production environment"
	@echo "  make apply             → terraform apply (default: dev)"
	@echo "  make apply ENV=staging → apply staging environment"
	@echo "  make apply ENV=prod    → apply production environment"
	@echo ""
	@echo "  make destroy                → terraform destroy (default: dev)"
	@echo "  make destroy ENV=prod       → destroy production environment"
	@echo "  make destroy ENV=staging    → destroy staging environment"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

setup:
	@echo "Creating terraform structure..."
	@bash setup_infrastructure.sh
	@echo "✅ Done!" 

teardown:
	@echo "Deleting terraform structure..."
	@bash delete_infrastructure.sh
	@echo "✅ Done!" 


# ── Auth targets ──
# Only authentication here — nothing else
# Everything else is handled by Terraform
auth-login:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  Step 1: Login to GCP"
	@echo "  Opens browser for Google account login"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	gcloud auth login
	@echo "✅ Login complete"

auth-adc:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  Step 2: Application Default Credentials"
	@echo "  Used by Terraform + Python automatically"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	gcloud auth application-default login
	@echo "✅ ADC complete"

# Run both auth steps in order
auth: auth-login auth-adc
	@echo ""
	@echo "✅ Authentication complete!"

# ── Terraform targets ──
init:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  Initializing Terraform — environment: $(ENV)"
	@echo "  Downloads providers + sets up modules"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@set -a && . $(ROOT_DIR)/.env.$(ENV) && set +a && \
	unset GOOGLE_APPLICATION_CREDENTIALS && \
	cd $(ROOT_DIR)/environments/$(ENV) && terraform init
	@echo "✅ Init complete for environment: $(ENV)"

plan:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  Planning — environment: $(ENV)"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@set -a && . $(ROOT_DIR)/.env.$(ENV) && set +a && \
	unset GOOGLE_APPLICATION_CREDENTIALS && \
	cd $(ROOT_DIR)/environments/$(ENV) && \
	terraform plan -var-file="terraform.tfvars"
	@echo "✅ Plan complete — run: make apply ENV=$(ENV)"

apply:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  Applying — environment: $(ENV)"
	@echo "  This will create real GCP resources"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@set -a && . $(ROOT_DIR)/.env.$(ENV) && set +a && \
	unset GOOGLE_APPLICATION_CREDENTIALS && \
	cd $(ROOT_DIR)/environments/$(ENV) && \
	terraform apply -var-file="terraform.tfvars"
	@echo "✅ Apply complete — run: make destroy ENV=$(ENV) to teardown"

destroy:
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@echo "  ⚠️  DESTROYING — environment: $(ENV)"
	@echo "  ⚠️  This deletes ALL GCP resources"
	@echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	@set -a && . $(ROOT_DIR)/.env.$(ENV) && set +a && \
	unset GOOGLE_APPLICATION_CREDENTIALS && \
	cd $(ROOT_DIR)/environments/$(ENV) && \
	terraform destroy -var-file="terraform.tfvars"
	@echo "✅ Destroy complete"