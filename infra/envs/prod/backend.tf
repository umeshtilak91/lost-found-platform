terraform {
  backend "s3" {
    bucket         = "lost-found-tfstate-ACCOUNT_ID"
    key            = "prod/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "lost-found-tflock"
    encrypt        = true
  }
}
