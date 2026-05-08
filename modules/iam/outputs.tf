output "service_account_email" {
  description = "Pipeline service account email"
  value       = google_service_account.pipeline_sa.email
}

output "key_path" {
  description = "Local path to SA key file"
  value       = local_file.sa_key_file.filename
}