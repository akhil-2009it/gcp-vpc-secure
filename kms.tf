resource "google_kms_key_ring" "this" {
  name     = "${var.project_name}-${var.environment}-keyring"
  location = var.region
}

resource "google_kms_crypto_key" "storage_key" {
  name            = "storage-encryption-key"
  key_ring        = google_kms_key_ring.this.id
  rotation_period = "7776000s" # 90 days key rotation

  lifecycle {
    prevent_destroy = false
  }
}

# Grant Storage Service Agent permission to use the KMS CMEK key
data "google_storage_project_service_account" "gcs_sa" {}

resource "google_kms_crypto_key_iam_member" "gcs_kms_binding" {
  crypto_key_id = google_kms_crypto_key.storage_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_storage_project_service_account.gcs_sa.email_address}"
}
