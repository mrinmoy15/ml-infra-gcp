# environments/dev/outputs.tf

output "gcs_bucket_name" {
  description = "GCS bucket name"
  value       = module.gcs.bucket_name
}

output "gcs_bucket_url" {
  description = "GCS bucket URL"
  value       = module.gcs.bucket_url
}

output "service_account_email" {
  description = "Pipeline SA email"
  value       = module.iam.service_account_email
}

output "bigquery_dataset" {
  description = "BigQuery dataset ID"
  value       = module.bigquery.dataset_id
}

output "next_steps" {
  description = "What to do after apply"
  value       = <<-EOT
    ── Next Steps ──
    1. Uncomment in .env.dev:
       GCS_BUCKET="${module.gcs.bucket_name}"
       GOOGLE_APPLICATION_CREDENTIALS="./credentials/pipeline-sa-key.json"

    2. source .env.dev

    3. Verify bucket:
       gsutil ls ${module.gcs.bucket_url}

    4. Run pipeline:
       cd hackernews-nlp-pipeline
       python pipeline/bigquery_to_gcs.py
  EOT
}