output "bucket_name" {
  description = "GCS bucket name"
  value       = google_storage_bucket.ml_datasets.name
}

output "bucket_url" {
  description = "Full GCS URL"
  value       = "gs://${google_storage_bucket.ml_datasets.name}"
}