data "aws_ecr_repository" "app" {
  name = var.ecr-repo
  
}