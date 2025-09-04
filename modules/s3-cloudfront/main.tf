resource "aws_s3_bucket" "website_bucket" {
  count  = var.create_bucket ? 1 : 0
  bucket = var.bucket_name
  force_destroy = true
}

resource "aws_s3_bucket_website_configuration" "website" {
  count  = var.create_bucket ? 1 : 0
  bucket = aws_s3_bucket.website_bucket[0].id

  index_document {
    suffix = var.index_document
  }

  error_document {
    key = var.error_document
  }
}

resource "aws_s3_bucket_public_access_block" "public_access" {
  count  = var.create_bucket ? 1 : 0
  bucket = aws_s3_bucket.website_bucket[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for ${var.bucket_name}"
}
#--------------------------------------------
#Bucket Policy (for allowing CloudFront only)
  # Grants read access only to CloudFront.
  # Prevents direct public access to files.
#-----------------------------------------------

resource "aws_s3_bucket_policy" "bucket_policy" {
  count  = var.create_bucket ? 1 : 0
  bucket = aws_s3_bucket.website_bucket[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.oai.iam_arn
        }
        Action   = ["s3:GetObject"]
        Resource = "${aws_s3_bucket.website_bucket[0].arn}/*"
      }
    ]
  })
}

/*
Cache & Security Settings
  Allows only safe methods (GET, HEAD).
  Redirects HTTP → HTTPS.
  Ignores cookies and query strings to improve caching.
*/
resource "aws_cloudfront_distribution" "cdn" {
  origin {
    domain_name = aws_s3_bucket.website_bucket[0].bucket_regional_domain_name
    origin_id   = "s3-origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
    }
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = var.comment
  default_root_object = var.index_document

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "s3-origin"

    viewer_protocol_policy = "redirect-to-https"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  price_class = var.price_class

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
