variable "bucket_name" {
  description = "Unique name for the S3 bucket"
  type        = string
}

variable "index_document" {
  description = "Index document for the website"
  type        = string
  default     = "index.html"
}

variable "error_document" {
  description = "Error document for the website"
  type        = string
  default     = "error.html"
}

/*
Controls CloudFront coverage and cost:
    PriceClass_100 → US, Canada, Europe (cheapest).
    PriceClass_200 → adds Asia.
    All → all edge locations (most expensive).
*/
variable "price_class" {
  description = "CloudFront price class (100, 200, All)"
  type        = string
  default     = "PriceClass_100"
}

variable "comment" {
  description = "Comment for CloudFront distribution"
  type        = string
  default     = "Static site CloudFront distribution"
}

variable "create_bucket" {
  description = "Whether to create the S3 bucket or not"
  type        = bool
  default     = true
}
