terraform {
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
}

variable "state_passphrase" {
  type      = string
  sensitive = true
}

variable "regions" {
  type = list(string)
}

variable "ssh_public_key" {
  type = string
}

module "vultr" {
  source         = "../kit/contrib/deploy/vultr"
  regions        = var.regions
  ssh_public_key = var.ssh_public_key
}

output "hosts" {
  value = module.vultr.hosts
}
