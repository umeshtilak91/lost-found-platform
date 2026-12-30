provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "lost-found"
    Environment = "prod" }
  }
}
