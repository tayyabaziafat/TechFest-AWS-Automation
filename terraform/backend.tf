terraform {
  backend "s3" {
    bucket = "techfest-terraform-state-youruniqueid"
    key    = "techfest/terraform.tfstate"
    region = "ap-south-1"
  }
}
