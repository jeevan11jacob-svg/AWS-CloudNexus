
provider "aws" {
  region  = "ap-southeast-2"
  profile = "terraform-lab"

  default_tags {
    tags = {
      Project     = "AWS-CloudNexus"
      Environment = "Development"
      ManagedBy   = "Terraform"
    }
  }
}
