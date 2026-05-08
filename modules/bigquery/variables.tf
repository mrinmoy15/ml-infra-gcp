# modules/bigquery/variables.tf

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "BigQuery dataset region"
  type        = string
}

variable "environment" {
  description = "Environment: dev, staging, prod"
  type        = string
}