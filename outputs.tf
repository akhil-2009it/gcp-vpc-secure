output "vpc_network_name" {
  description = "The name of the VPC network"
  value       = google_compute_network.this.name
}

output "vpc_network_id" {
  description = "The ID of the VPC network"
  value       = google_compute_network.this.id
}

output "public_subnet_id" {
  description = "The ID of the public subnet"
  value       = google_compute_subnetwork.public.id
}

output "private_subnet_id" {
  description = "The ID of the private subnet"
  value       = google_compute_subnetwork.private.id
}

output "database_subnet_id" {
  description = "The ID of the isolated database subnet"
  value       = google_compute_subnetwork.database.id
}

output "kms_keyring_id" {
  description = "The ID of the Cloud KMS KeyRing"
  value       = google_kms_key_ring.this.id
}

output "kms_key_id" {
  description = "The ID of the Cloud KMS CryptoKey for Storage"
  value       = google_kms_crypto_key.storage_key.id
}

output "flow_logs_bucket_name" {
  description = "The name of the secure storage bucket archiving flow logs"
  value       = google_storage_bucket.flow_logs_archive.name
}
