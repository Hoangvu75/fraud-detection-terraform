terraform {
  required_version = "~> 1.17"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
    kafka = {
      source  = "Mongey/kafka"
      version = "~> 0.13"
    }
  }

  # The address and the keys come from the environment, so this file names no emulator.
  backend "s3" {
    bucket       = "fraud-tfstate"
    key          = "platform.tfstate"
    region       = "us-east-1"
    use_lockfile = true

    use_path_style = true # the emulator has no bucket DNS names

    # The emulator does not offer the AWS checks that these flags turn off
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}

provider "aws" {
  region            = "us-east-1"
  s3_use_path_style = true # the emulator has no bucket DNS names

  allowed_account_ids = ["000000000000"] # a real account is refused

  # This computer has no instance metadata service, and the provider would wait for it
  skip_metadata_api_check = true
}

variable "kafka_address" {
  type    = string
  default = "localhost:9300" # the broker on this computer; pods use the name in the secret fraud/kafka
}

provider "kafka" {
  bootstrap_servers = [var.kafka_address]
  tls_enabled       = false # the emulator has no TLS
}
