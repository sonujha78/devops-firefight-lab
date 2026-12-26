terraform {
  required_version = ">= 1.9"

  required_providers {
    lxd = {
      source  = "terraform-lxd/lxd"
      version = "3.1.1"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "lxd" {
  default_remote = "local"

  remote {
    name     = "local"
    address  = "unix://"
    protocol = "lxd"
  }

  remote {
    name     = "ubuntu"
    address  = "https://cloud-images.ubuntu.com/releases/"
    protocol = "simplestreams"
  }
}
