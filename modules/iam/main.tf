
# ── Service Account ──
resource "google_service_account" "pipeline_sa" {
  account_id   = "ml-pipeline-sa"
  display_name = "ML Pipeline Service Account"
  description  = "Used by Ray Data pipeline to access GCS and BigQuery"
  project      = var.project_id
}

# ── Service Account Key ──
resource "google_service_account_key" "pipeline_key" {
  service_account_id = google_service_account.pipeline_sa.name
}

# Save key locally
resource "local_file" "sa_key_file" {
  content         = base64decode(google_service_account_key.pipeline_key.private_key)
  filename        = "${path.root}/../../credentials/pipeline-sa-key.json"
  file_permission = "0600"
}

# ── Pipeline SA permissions ──

# BigQuery read
resource "google_project_iam_member" "bq_data_viewer" {
  project = var.project_id
  role    = "roles/bigquery.dataViewer"
  member  = "serviceAccount:${google_service_account.pipeline_sa.email}"
}

# Add BigQuery user role — needed for public dataset access
resource "google_project_iam_member" "bq_user" {
  project = var.project_id
  role    = "roles/bigquery.user"
  member  = "serviceAccount:${google_service_account.pipeline_sa.email}"
}

# Grant pipeline SA ability to create/write tables in our dataset
resource "google_bigquery_dataset_iam_member" "bq_data_editor" {
  project    = var.project_id
  dataset_id = "hackernews_processed"
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.pipeline_sa.email}"
}

# BigQuery job run
resource "google_project_iam_member" "bq_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.pipeline_sa.email}"
}

# GCS read/write
resource "google_storage_bucket_iam_member" "gcs_admin" {
  bucket = var.bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.pipeline_sa.email}"
}

# ── Your personal account permissions ──

# BigQuery admin
resource "google_project_iam_member" "your_bq_admin" {
  project = var.project_id
  role    = "roles/bigquery.admin"
  member  = "user:${var.your_email}"
}

# GCS admin
resource "google_project_iam_member" "your_gcs_admin" {
  project = var.project_id
  role    = "roles/storage.admin"
  member  = "user:${var.your_email}"
}