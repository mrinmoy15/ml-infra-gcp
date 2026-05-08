# ── Phase 1: Enable GCP APIs ──
module "apis" {
  source     = "../../modules/apis"
  project_id = var.project_id
}

# ── Phase 2: GCS Bucket ──
module "gcs" {
  source        = "../../modules/gcs"
  project_id    = var.project_id
  region        = var.region
  environment   = var.environment
  force_destroy = var.force_destroy
  depends_on    = [module.apis]
}

# ── Phase 3: IAM + Service Account ──
module "iam" {
  source      = "../../modules/iam"
  project_id  = var.project_id
  your_email  = var.your_email
  bucket_name = module.gcs.bucket_name
  environment = var.environment
  depends_on  = [module.apis, module.gcs]
}

# ── Phase 4: BigQuery ──
module "bigquery" {
  source      = "../../modules/bigquery"
  project_id  = var.project_id
  region      = var.region
  environment = var.environment
  bq_location = "US"
  depends_on  = [module.apis]
}