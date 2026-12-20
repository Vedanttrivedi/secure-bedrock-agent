resource "aws_s3_bucket" "remote_backend" {
  bucket = var.remote_backend_s3
  
}

resource "aws_s3_bucket_versioning" "remote_backend" {
    bucket = aws_s3_bucket.remote_backend.bucket

    versioning_configuration{
        status = var.versioning ? "Enabled" : "Suspended"
    }
  
}


resource "aws_kms_key" "remote_backend" {
  
  count = var.kms_key_arn == null ? 1 : 0
  description = "Kms key for remote state bucket"
  deletion_window_in_days = 10
  enable_key_rotation = true

}

resource "aws_s3_bucket_public_access_block" "this"{
  
  bucket = aws_s3_bucket.remote_backend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

}

locals {
  effective_kms_key_arn = coalesce(var.kms_key_arn, try(aws_kms_key.remote_backend[0].arn, null))
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {

  bucket = aws_s3_bucket.remote_backend.id

  rule{
    
    apply_server_side_encryption_by_default {
       sse_algorithm     = "aws:kms"
       kms_master_key_id = local.effective_kms_key_arn
    }
    
    bucket_key_enabled = true
  }
  
}

data "aws_caller_identity" "current" {}
