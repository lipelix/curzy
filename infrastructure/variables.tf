variable "state_bucket" {
  description = "Bucket holding the state (backend, init.tf)"
  type        = string
}

variable "cloudflare_account_id" {
  description = "Cloudflare account of the state bucket, for the endpoint (backend, init.tf)"
  type        = string
}

variable "state_passphrase" {
  description = "Passphrase the state and plans are encrypted with, at least 16 characters"
  type        = string
  sensitive   = true
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "gcp_project_id" {
  type    = string
  default = "curzy-453212"
}

variable "mongo_db_uri" {
  type      = string
  sensitive = true
}

variable "allowed_origins" {
  type      = string
  sensitive = true
}