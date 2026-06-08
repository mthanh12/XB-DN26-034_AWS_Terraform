terraform {
  backend "s3" {
    bucket         = "REPLACE_WITH_TF_STATE_BUCKET"
    key            = "aws-web-app/terraform.tfstate"
    region         = "ap-southeast-1"
    dynamodb_table = "REPLACE_WITH_TF_LOCKS_TABLE"
    encrypt        = true
  }
}
