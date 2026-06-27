resource "google_storage_bucket" "flow_logs_archive" {
  name                        = "${var.project_name}-${var.environment}-flowlogs-${var.project_id}" # Globally unique
  location                    = var.region
  force_destroy               = true
  uniform_bucket_level_access = true

  # Enforce public access prevention
  public_access_prevention = "enforced"

  versioning {
    enabled = true
  }

  # Encrypt bucket contents using our Customer-Managed Encryption Key (CMEK)
  encryption {
    default_kms_key_name = google_kms_crypto_key.storage_key.id
  }

  # Retain logs for 90 days before deletion
  lifecycle_rule {
    condition {
      age = 90
    }
    action {
      type = "Delete"
    }
  }

  depends_on = [google_kms_crypto_key_iam_member.gcs_kms_binding]
}
