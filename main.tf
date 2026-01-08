terraform {
    backend "s3" {
        bucket = "iftekhar-tf-state-2026"
        key = "global/s3/terraform.tfstate"
        region = "ca-central-1"
        encrypt = true
        dynamodb_table = "terraform-lock"
    }
}

provider "aws" {
    region = "ca-central-1"
}

resource "aws_s3_bucket" "terraform_state" {
    bucket = "iftekhar-tf-state-2026"

    lifecycle {
        prevent_destroy = true
    }
}

resource "aws_s3_bucket_versioning" "versioning" {
    bucket = aws_s3_bucket.terraform_state.id
    versioning_configuration {
        status = "Enabled"
    }
}

# Enable encryption for the bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "default" {
    bucket = aws_s3_bucket.terraform_state.id
    rule {
        apply_server_side_encryption_by_default {
            sse_algorithm = "AES256"
        }
    }
}

# DynamoDB table for locking the state file
resource "aws_dynamodb_table" "terraform_lock" {
    name = "terraform-lock"
    billing_mode = "PAY_PER_REQUEST"
    hash_key = "LockID"
    attribute {
        name = "LockID"
        type = "S"


    }
}

