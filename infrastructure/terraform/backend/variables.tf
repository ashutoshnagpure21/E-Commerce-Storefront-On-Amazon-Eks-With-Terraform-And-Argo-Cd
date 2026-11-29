variable "region" {
  description = "AWS region for Terraform state resources"
  type        = string
}

variable "bucket_name" {
  description = "Globally unique name for the private Terraform state bucket"
  type        = string
}

variable "lock_table_name" {
  description = "Name for the Terraform state lock table"
  type        = string
}
