variable "project_id" {
  description = "The GCP Project ID to deploy resources in"
  type        = string
  default     = "secure-vpc-project"
}

variable "region" {
  description = "The GCP region for the subnets and regional resources"
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "The GCP zone for compute resources"
  type        = string
  default     = "asia-south1-a"
}

variable "project_name" {
  description = "The name of the project"
  type        = string
  default     = "secure-vpc"
}

variable "environment" {
  description = "The environment name (e.g. dev, stage, prod)"
  type        = string
  default     = "prod"
}

variable "owner" {
  description = "Owner label value"
  type        = string
  default     = "akhil"
}

variable "public_subnet_cidr" {
  description = "IP range for the public subnet tier"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "IP range for the private application subnet tier"
  type        = string
  default     = "10.0.11.0/24"
}

variable "database_subnet_cidr" {
  description = "IP range for the isolated database subnet tier"
  type        = string
  default     = "10.0.21.0/24"
}
