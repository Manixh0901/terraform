provider "aws" {
  profile = "max-profile"
  region = "us-east-1"
}

module "website" {
  source = "./modules/s3-cloudfront"

  bucket_name     = "my-unique-website-bucket-demo"
  index_document  = "index.html"
  error_document  = "error.html"
  price_class     = "PriceClass_100"
  comment         = "My reusable website setup"
}

output "website_bucket" {
  value = module.website.s3_bucket_name
}

output "website_url" {
  value = module.website.cloudfront_domain_name
}
