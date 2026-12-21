provider "aws" {
  # Configuration options
  region = "us-east-1"
}

resource "aws_s3_bucket" "uptime-tf-state" {
  bucket = "my-ecs-uptime-bucket"

}


resource "aws_s3_bucket_versioning" "uptime-tf-state" {
  bucket = aws_s3_bucket.uptime-tf-state.id
  versioning_configuration {
    status = "Enabled"
  }
}



resource "aws_s3_bucket_server_side_encryption_configuration" "uptime-tf-state" {
  bucket = aws_s3_bucket.uptime-tf-state.id

  rule {
    apply_server_side_encryption_by_default {

      sse_algorithm = "AES256"
    }
  }
}


