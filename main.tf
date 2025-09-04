resource "random_pet" "suffix" {}

# S3 Buckets
resource "aws_s3_bucket" "request_bucket" {
  bucket = "${var.project}-request-bucket-${var.environment}-${random_pet.suffix.id}"

  tags = {
    Project     = var.project
    Environment = var.environment
  }
}

resource "aws_s3_bucket" "response_bucket" {
  bucket = "${var.project}-response-bucket-${var.environment}-${random_pet.suffix.id}"

  tags = {
    Project     = var.project
    Environment = var.environment
  }
}

resource "aws_s3_bucket_versioning" "request" {
  bucket = aws_s3_bucket.request_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "response" {
  bucket = aws_s3_bucket.response_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Bucket lifecycle policies (30 days → move to Glacier, 365 days → expire)
resource "aws_s3_bucket_lifecycle_configuration" "request" {
  bucket = aws_s3_bucket.request_bucket.id

  rule {
    id     = "request-lifecycle"
    status = "Enabled"

    filter {
      prefix = "" 
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 365
    }
  }
}


resource "aws_s3_bucket_lifecycle_configuration" "response" {
  bucket = aws_s3_bucket.response_bucket.id

  rule {
    id     = "response-lifecycle"
    status = "Enabled"

    filter {
      prefix = "" 
    }

    transition {
      days          = 30
      storage_class = "GLACIER"
    }

    expiration {
      days = 365
    }
  }
}

resource "aws_iam_role" "translate_role" {
  name = "${var.project}-translate-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "translate_s3_policy" {
  name = "${var.project}-translate-s3-policy-${var.environment}"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid    = "S3Access",
        Effect = "Allow",
        Action = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"],
        Resource = [
          aws_s3_bucket.request_bucket.arn,
          "${aws_s3_bucket.request_bucket.arn}/*",
          aws_s3_bucket.response_bucket.arn,
          "${aws_s3_bucket.response_bucket.arn}/*"
        ]
      },
      {
        Sid      = "TranslateAccess",
        Effect   = "Allow",
        Action   = ["translate:TranslateText"],
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.translate_role.name
  policy_arn = aws_iam_policy.translate_s3_policy.arn
}
