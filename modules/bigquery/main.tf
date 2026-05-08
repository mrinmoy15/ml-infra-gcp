# modules/bigquery/main.tf

# Grant pipeline SA access to BigQuery public datasets
# Public datasets are already accessible via project-level roles
# This module is a placeholder for future BQ dataset creation

# Future: create internal BQ datasets for processed data
resource "google_bigquery_dataset" "ml_dataset" {
  dataset_id    = "hackernews_processed"
  friendly_name = "HackerNews Processed"
  description   = "Processed HackerNews data for ML training"
  location      = var.bq_location
  project       = var.project_id

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}