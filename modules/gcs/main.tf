
resource "google_storage_bucket" "ml_datasets" {
  name          = var.bucket_name != "" ? var.bucket_name : "${var.project_id}-ml-datasets"
  location      = var.region
  storage_class = "STANDARD"
  project       = var.project_id
  force_destroy = var.force_destroy

  # Versioning — track changes to datasets
  versioning {
    enabled = true
  }

  # Lifecycle — move old data to cheaper storage
  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  uniform_bucket_level_access = true

  labels = {
    environment = var.environment
    managed_by  = "terraform"
    purpose     = "ml-datasets"
  }
}

# Pre-create folder structure
resource "google_storage_bucket_object" "folders" {
  for_each = toset([
    "hackernews/train/.keep",
    "hackernews/val/.keep",
    "hackernews/test/.keep",
    "checkpoints/.keep",
    "models/.keep",
  ])

  name    = each.value
  bucket  = google_storage_bucket.ml_datasets.name
  content = "placeholder"
}