
variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "your_email" {
  description = "Your GCP account email"
  type        = string
}

variable "bucket_name" {
  description = "GCS bucket name to grant access to"
  type        = string
}

variable "environment" {
  description = "Environment: dev, staging, prod"
  type        = string
}