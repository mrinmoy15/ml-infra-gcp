variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "your_email" {
  description = "Your GCP account email"
  type        = string
}

variable "environment" {
  description = "Environment: dev, staging, prod"
  type        = string
}

variable "bucket_name" {
  description = "GCS bucket name — defaults to project_id-ml-datasets"
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Allow bucket deletion even if not empty"
  type        = bool
  default     = false

  validation {
      condition = !(var.environment == "prod" && var.force_destroy == true)
      error_message = "force_destroy cannot be true in prod environment."
  }
}

