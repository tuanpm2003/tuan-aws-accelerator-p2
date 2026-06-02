variable "bucket_name" {
  description = "The name of the S3 bucket to store the Terraform state file."
  type        = string
  default     = "tf-series-state-20260602082347880300000001"
}