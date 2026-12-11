terraform {
  # State in Cloudflare R2 through the S3 API; use_lockfile relies on R2's
  # conditional PutObject. Credentials: AWS_ACCESS_KEY_ID and
  # AWS_SECRET_ACCESS_KEY of an R2 API token scoped to the bucket. Bucket and
  # account come in as variables.
  backend "s3" {
    bucket = var.state_bucket
    key    = "curzy/terraform.tfstate"
    region = "auto"

    endpoints = {
      s3 = "https://${var.cloudflare_account_id}.r2.cloudflarestorage.com"
    }

    use_lockfile                = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }

  # State and plans are encrypted before they leave the machine.
  encryption {
    key_provider "pbkdf2" "state" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "state" {
      keys = key_provider.pbkdf2.state
    }

    state {
      method   = method.aes_gcm.state
      enforced = true
    }

    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }

  # OpenTofu: use_lockfile on S3, variables in backend and encryption.
  required_version = ">= 1.10"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.3.0"
    }
  }
}

# Credentials: a service account key file (GOOGLE_APPLICATION_CREDENTIALS).
provider "google" {
  project = var.gcp_project_id
  region  = "us-east1" // Free Tier is only available in us-east1, us-west1, and us-central1 regions
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

variable "mongodb_atlas_private_key" {
  type      = string
  sensitive = true
}

variable "curzy_user_password" {
  type      = string
  sensitive = true
}

module "curzy-atlas-mongo-db" {
  source                             = "./atlas-mongo-db"
  mongodb_atlas_org_name             = "67bb0c45f6c308544d4c2f48"
  mongodb_atlas_cluster_name         = "curzy-production-cluster"
  mongodb_atlas_cluster_project_name = "curzy"
  mongodb_atlas_public_key           = "pjqxgabo"
  mongodb_atlas_cluster_users = {
    "curzy-user" = {
      name     = "curzy-user",
      password = var.curzy_user_password,
      roles = [
        {
          role_name     = "readWriteAnyDatabase",
          database_name = "admin"
        }
      ]
    }
  }
  mongodb_atlas_private_key = var.mongodb_atlas_private_key // This is api key from atlas MongoDb project administration
  mongodb_atlas_cluster = {
    instance_size_name           = "M0"
    region_name                  = "CENTRAL_US"
    cloud_backup                 = false
    auto_scaling_disk_gb_enabled = false
  }
}

resource "google_app_engine_application" "default" {
  project     = var.gcp_project_id
  location_id = "us-central"
}

output "App_engine_default_hostname" {
  value = google_app_engine_application.default.default_hostname
}
