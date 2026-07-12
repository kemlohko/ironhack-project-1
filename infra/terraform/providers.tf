# This file set aws and a backend for remotely storing the state file

terraform {

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.40.0"
    }
  }

  backend "s3" {
    bucket         = "project-1-terraform-state-bucket-alex" # The S3 bucket where the file will be stored. Need to be created manually or with terraform at a previous step.
    key            = "terraform.tfstate"                     # The file path to store the state
    region         = "us-east-1"                             # The AWS region the bucket reside in
    encrypt        = true                                    # Encrypt state file at rest
    dynamodb_table = "project-1-terraform-state-lock-alex"   # DynamoDB table for state locking
  }
}
