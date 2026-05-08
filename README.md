# ml-infra-gcp

> Infrastructure as Code for ML platform on Google Cloud Platform.
> Manages all cloud resources required for large-scale ML training pipelines using Terraform.
> Part of the [HackerNews NLP Pipeline](https://github.com/mrinmoy15/hackernews-nlp-pipeline) project.

---

## Status

| Environment | Status |
|---|---|
| dev | ✅ Active |
| staging | 🔜 Planned |
| prod | 🔜 Planned |

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│  GCP Project: norse-rampart-273715                                  │
│                                                                     │
│  ┌──────────────────┐      ┌────────────────────────────────────┐  │
│  │   IAM & Access   │      │           GCS Bucket               │  │
│  │                  │      │                                    │  │
│  │  Your Account    │      │  norse-rampart-273715-ml-datasets  │  │
│  │  (admin)         │      │  ├── hackernews/                   │  │
│  │                  │      │  │   ├── train/   *.parquet        │  │
│  │  Pipeline SA     │─────►│  │   ├── val/     *.parquet        │  │
│  │  (read/write)    │      │  │   └── test/    *.parquet        │  │
│  └──────────────────┘      │  ├── checkpoints/                  │  │
│                            │  └── models/                       │  │
│  ┌──────────────────┐      └────────────────────────────────────┘  │
│  │    BigQuery      │                                               │
│  │                  │      ┌────────────────────────────────────┐  │
│  │  Public data     │      │        (future modules)            │  │
│  │  read access     │      │  Vertex AI Workbench               │  │
│  │                  │      │  Ray on GKE                        │  │
│  │  hackernews_     │      │  Vertex AI Training                │  │
│  │  processed       │      │  Networking + Monitoring           │  │
│  └──────────────────┘      └────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Repository Structure

```
ml-infra-gcp/
├── .gitignore
├── README.md
├── Makefile                           ← all commands live here
├── setup_infra_structure.sh           ← creates directory structure
├── delete_infra_structure.sh          ← deletes directory structure
├── .env.dev.example                   ← template for dev secrets
├── .env.staging.example               ← template for staging secrets
├── .env.prod.example                  ← template for prod secrets
├── credentials/                       ← gitignored, SA keys go here
│   └── .gitkeep
├── .github/
│   └── workflows/
│       └── terraform.yml              ← CI/CD (future)
├── environments/
│   ├── dev/                           ← development environment
│   │   ├── versions.tf                ← provider + terraform version
│   │   ├── main.tf                    ← calls all modules
│   │   ├── variables.tf               ← input variable declarations
│   │   ├── outputs.tf                 ← outputs after apply
│   │   └── terraform.tfvars           ← non-sensitive config (committed)
│   ├── staging/                       ← identical structure to dev
│   └── prod/                          ← identical structure to dev
└── modules/                           ← reusable modules
    ├── apis/                          ← enable GCP APIs
    ├── gcs/                           ← GCS bucket + folder structure
    ├── iam/                           ← service accounts + IAM roles
    ├── bigquery/                      ← BigQuery dataset + permissions
    ├── vertex_workbench/              ← future: Jupyter on GCP
    ├── vertex_training/               ← future: managed training jobs
    ├── ray_cluster/                   ← future: Ray on GKE
    ├── networking/                    ← future: VPC, subnets
    └── monitoring/                    ← future: alerts, dashboards
```

---

## Modules

### `modules/apis`
Enables required GCP APIs for the project.

| API | Purpose |
|---|---|
| `storage.googleapis.com` | GCS bucket operations |
| `bigquery.googleapis.com` | BigQuery queries and exports |
| `iam.googleapis.com` | IAM management |
| `cloudresourcemanager.googleapis.com` | Project resource management |
| `iamcredentials.googleapis.com` | Service account credentials |

> APIs cost $0.00 to enable. `disable_on_destroy = false` ensures other services
> in the project are not broken on destroy.

---

### `modules/gcs`
Creates GCS bucket for ML datasets with production-grade configuration.

**Creates:**
- GCS bucket (`project-id-ml-datasets`)
- Versioning enabled
- Lifecycle rule — moves data to NEARLINE after 90 days
- Uniform bucket-level access
- Pre-created folder structure

**Folder structure:**
```
gs://project-id-ml-datasets/
├── hackernews/
│   ├── train/    ← training parquet shards
│   ├── val/      ← validation parquet shards
│   └── test/     ← test parquet shards
├── checkpoints/  ← model training checkpoints
└── models/       ← trained model artifacts
```

**Variables:**

| Variable | Type | Description |
|---|---|---|
| `project_id` | string | GCP project ID |
| `region` | string | Bucket region |
| `environment` | string | dev / staging / prod |
| `force_destroy` | bool | Allow non-empty bucket deletion |
| `bucket_name` | string | Custom name (default: project-id-ml-datasets) |

**Outputs:**

| Output | Description |
|---|---|
| `bucket_name` | GCS bucket name |
| `bucket_url` | Full GCS URL (gs://...) |

---

### `modules/iam`
Creates service accounts and IAM bindings with least-privilege access.

**Creates:**
- Pipeline service account (`ml-pipeline-sa`)
- Service account key (saved to `credentials/`)
- IAM role bindings

**IAM roles:**

```
Pipeline Service Account:
    roles/bigquery.dataViewer    ← read BigQuery public data
    roles/bigquery.jobUser       ← run BigQuery jobs
    roles/storage.objectAdmin    ← read/write GCS bucket

Your Personal Account:
    roles/bigquery.admin         ← full BigQuery control
    roles/storage.admin          ← full GCS control
```

**Variables:**

| Variable | Type | Description |
|---|---|---|
| `project_id` | string | GCP project ID |
| `your_email` | string | Your GCP account email |
| `bucket_name` | string | GCS bucket to grant access to |
| `environment` | string | dev / staging / prod |

**Outputs:**

| Output | Description |
|---|---|
| `service_account_email` | Pipeline SA email |
| `key_path` | Local path to SA key file |

---

### `modules/bigquery`
Creates BigQuery dataset for processed ML data.

**Creates:**
- `hackernews_processed` dataset for storing processed training data

---

## Environment Configuration

### Variable split — what goes where

```
terraform.tfvars (committed to git):    .env.dev (gitignored):
────────────────────────────────────    ──────────────────────────────
Non-sensitive config                    Sensitive values only
region        = "us-central1"           TF_VAR_project_id
environment   = "dev"                   TF_VAR_your_email
force_destroy = true                    PROJECT_ID
                                        GCS_BUCKET
                                        GOOGLE_APPLICATION_CREDENTIALS
```

### Per-environment `terraform.tfvars`

```hcl
# dev — safe to destroy
region        = "us-central1"
environment   = "dev"
force_destroy = true

# staging — safe to destroy
region        = "us-central1"
environment   = "staging"
force_destroy = true

# prod — NEVER destroy carelessly
region        = "us-central1"
environment   = "prod"
force_destroy = false   # validation block enforces this
```

### Variable validation — prod protection

```hcl
variable "force_destroy" {
  validation {
    condition     = !(var.environment == "prod" && var.force_destroy == true)
    error_message = "force_destroy cannot be true in prod environment."
  }
}
```

---

## Prerequisites

### 1. Install Terraform

```bash
wget -O terraform.zip \
  https://releases.hashicorp.com/terraform/1.15.2/terraform_1.15.2_linux_amd64.zip
unzip terraform.zip
sudo mv terraform /usr/local/bin/
rm terraform.zip
terraform --version
```

### 2. Install Google Cloud SDK

```bash
curl https://sdk.cloud.google.com | bash
exec -l $SHELL
gcloud --version
```

### 3. Install Make

```bash
sudo apt-get install make -y
make --version
```

### 4. Install VS Code Terraform Extension

```bash
code --install-extension hashicorp.terraform
```

---

## Setup

### Step 1 — Clone repo

```bash
git clone https://github.com/mrinmoy15/ml-infra-gcp.git
cd ml-infra-gcp
```

### Step 2 — Create directory structure

```bash
bash setup_infra_structure.sh
```

### Step 3 — Authenticate with GCP

```bash
make auth
```

This runs two steps:
- `gcloud auth login` — browser login
- `gcloud auth application-default login` — sets ADC for Terraform + Python

### Step 4 — Create environment config

```bash
cp .env.dev.example .env.dev
nano .env.dev
```

`.env.dev` contents:
```bash
# Sensitive values — never commit
TF_VAR_project_id="your-actual-project-id"
TF_VAR_your_email="your@gmail.com"

# Python pipeline
PROJECT_ID="your-actual-project-id"

# Uncomment after terraform apply
# GCS_BUCKET="your-project-id-ml-datasets"
# GOOGLE_APPLICATION_CREDENTIALS="./credentials/pipeline-sa-key.json"
```

### Step 5 — Initialize Terraform

```bash
make init ENV=dev
```

### Step 6 — Preview changes

```bash
make plan ENV=dev
```

Review the plan — verify 20 resources will be created.

### Step 7 — Apply

```bash
make apply ENV=dev
```

Type `yes` when prompted.

### Step 8 — Post apply

```bash
# 1. Uncomment in .env.dev:
#    GCS_BUCKET="your-project-id-ml-datasets"
#    GOOGLE_APPLICATION_CREDENTIALS="./credentials/pipeline-sa-key.json"

# 2. Reload env
set -a && . .env.dev && set +a

# 3. Verify bucket
gsutil ls gs://your-project-id-ml-datasets

# 4. Verify SA key saved locally
ls -la credentials/pipeline-sa-key.json
```

---

## Makefile Commands

```bash
make help                  # show all commands

make setup                 # create terraform directory structure
make teardown              # delete local directory structure

make auth                  # authenticate with GCP (login + ADC)
make auth-login            # gcloud login only
make auth-adc              # application default credentials only

make init                  # terraform init (default: dev)
make init ENV=staging      # init staging environment
make init ENV=prod         # init prod environment

make plan                  # terraform plan (default: dev)
make plan ENV=staging      # plan staging
make plan ENV=prod         # plan prod

make apply                 # terraform apply (default: dev)
make apply ENV=staging     # apply staging
make apply ENV=prod        # apply prod

make destroy               # terraform destroy (default: dev)
make destroy ENV=staging   # destroy staging
make destroy ENV=prod      # destroy prod
```

---

## Deployment Flow

```
dev → staging → prod

1. Test all changes in dev first
2. Validate at full scale in staging
3. Deploy to prod only after staging passes

make apply ENV=dev      ← test here first
     ↓
make apply ENV=staging  ← validate
     ↓
make apply ENV=prod     ← production
```

---

## Destroy Infrastructure

When done with the project — destroy all resources to stop billing:

```bash
make destroy ENV=dev
```

> ⚠️ This deletes the GCS bucket and ALL data inside it.
> Download any important data before destroying.

To also delete local file structure:
```bash
make teardown
```

To recreate from scratch:
```bash
make setup
make init ENV=dev
make plan ENV=dev
make apply ENV=dev
```

---

## Cost Estimate

| Resource | Monthly Cost |
|---|---|
| GCP APIs (all) | $0.00 |
| GCS bucket (< 5GB free tier) | $0.00 |
| BigQuery public data queries | $0.00 |
| BigQuery export to GCS | $0.00 |
| IAM / Service accounts | $0.00 |
| **Total (learning project)** | **~$0.00** |

> Set a budget alert: GCP Console → Billing → Budgets & Alerts → $10/month

---

## Security

### Never committed to git
```
.env.dev / .env.staging / .env.prod   ← sensitive values
credentials/*.json                     ← SA key files
*.tfstate / *.tfstate.backup           ← terraform state
.terraform/                            ← provider binaries
```

### Committed to git (safe)
```
terraform.tfvars          ← non-sensitive config only
.env.*.example            ← templates with no real values
.terraform.lock.hcl       ← provider version locks
```

### Principle of least privilege
Pipeline SA has minimum permissions:
- Read BigQuery public data
- Run BigQuery jobs
- Read/write specific GCS bucket only

Does NOT have: project editor/owner, other bucket access, IAM management rights.

---

## Future Modules Roadmap

```
modules/
├── apis/              ✅ complete
├── gcs/               ✅ complete
├── iam/               ✅ complete
├── bigquery/          ✅ complete
├── vertex_workbench/  ← Jupyter notebooks on GCP
├── vertex_training/   ← managed Vertex AI training jobs
├── ray_cluster/       ← Ray on GKE for distributed training
├── networking/        ← VPC, subnets, firewall rules
└── monitoring/        ← Cloud Monitoring, budget alerts
```

---

## Related Repositories

| Repo | Description |
|---|---|
| [ml-infra-gcp](https://github.com/mrinmoy15/ml-infra-gcp) | This repo — infrastructure |
| [hackernews-nlp-pipeline](https://github.com/mrinmoy15/hackernews-nlp-pipeline) | Application — BigQuery → GCS → Ray → BERT |

---

## Tech Stack

| Tool | Version | Purpose |
|---|---|---|
| Terraform | >= 1.15.2 | Infrastructure as Code |
| Google Terraform Provider | ~> 5.0 | GCP resource management |
| GCP | - | Cloud platform |
| GCS | - | Dataset + model storage |
| BigQuery | - | Data warehouse + SQL transforms |
| IAM | - | Access control |
| Make | 4.3 | Command automation |

---

## Quick Reference

```bash
# Full setup from scratch
make auth
make init ENV=dev
make plan ENV=dev
make apply ENV=dev

# Tear everything down
make destroy ENV=dev
make teardown

# Recreate
make setup
make init ENV=dev
make apply ENV=dev

# Show terraform state
cd environments/dev && terraform show

# List all resources
cd environments/dev && terraform state list

# Refresh state
cd environments/dev && terraform refresh -var-file="terraform.tfvars"
```

---

## Author

Mrinmoy Bhuyan
[github.com/mrinmoy15](https://github.com/mrinmoy15)

*Building ML infrastructure for large-scale distributed training on GCP.*

---

*Last updated: May 2026 — Infrastructure live on dev environment*