output "request_bucket" {
  value = aws_s3_bucket.request_bucket.bucket
}

output "response_bucket" {
  value = aws_s3_bucket.response_bucket.bucket
}

output "iam_role_arn" {
  value = aws_iam_role.translate_role.arn
}
