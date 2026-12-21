terraform {
  backend "s3" {
    bucket       = "odoo-devsecops-tfstate-22521215-ap-southeast-2"
    key          = "route53-dns/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
