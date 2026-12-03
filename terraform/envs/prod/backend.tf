# Remote state stored in S3 with native state locking
terraform {
  backend "s3" {
    bucket       = "devops-capstone-tfstate-686831565701"
    key          = "envs/prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    kms_key_id   = "arn:aws:kms:us-east-1:686831565701:key/0c59a56b-cc82-4ab4-b411-c46b1169f949"
    use_lockfile = true
  }
}