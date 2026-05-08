# modules/bigquery/outputs.tf

output "dataset_id" {
  description = "BigQuery dataset ID"
  value       = google_bigquery_dataset.ml_dataset.dataset_id
}

output "dataset_url" {
  description = "BigQuery dataset URL"
  value       = "bq://${var.project_id}/${google_bigquery_dataset.ml_dataset.dataset_id}"
}