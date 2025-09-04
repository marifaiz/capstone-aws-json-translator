variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project code prefix"
  type        = string
  default     = "capstone"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
