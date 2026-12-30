# Buckets of the platform: the lake, the feature store, Flink checkpoints, MLflow files, and the logs of Airflow tasks.
resource "aws_s3_bucket" "this" {
  for_each = toset([
    "fraud-lake",
    "fraud-feast",
    "fraud-flink",
    "fraud-mlflow",
    "fraud-airflow",
  ])

  bucket = each.key
}

resource "aws_s3_bucket_public_access_block" "this" {
  for_each = aws_s3_bucket.this

  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = aws_s3_bucket.this

  bucket = each.value.id
  versioning_configuration {
    status = "Enabled" # a cheap undo if an object is overwritten or deleted
  }
}
