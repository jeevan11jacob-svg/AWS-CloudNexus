
terraform {
  backend "s3" {
    bucket       = "terraform-state-509017208522-ap-southeast-2"
    key          = "cloudnexus/terraform.tfstate"
    region       = "ap-southeast-2"
    profile      = "terraform-lab"
    encrypt      = true
    use_lockfile = true
  }
}
