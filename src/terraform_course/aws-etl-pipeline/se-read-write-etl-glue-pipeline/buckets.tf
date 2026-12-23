resource "aws_s3_bucket" "tutorial-source-data-bucket" {
    bucket          = "tutorial-source-data-bucket"
    force_destroy   = true
}

# Add file path 
resource "aws_s3_bucket_object" "data-object" {
    bucket      = aws_s3_bucket.tutorial-source-data-bucket.bucket
    key         = "organization.csv"
    source      = "/mnt/d/Learnings/github/terraform_course/src/terraform_course/aws-etl-pipeline"  
}

resource "aws_s3_bucket" "tutorial-target-data-bucket" {
    bucket          = "tutorial-target-data-bucket"
    force_destroy   = true
}

resource "aws_s3_bucket" "tutorial-code-bucket" {
    bucket          = "tutorial-code-bucket"
    force_destroy   = true
}

# addd file path
resource "aws_s3_bucket_object" "code-data-object" {
    bucket      = aws_s3_bucket.tutorial-code-bucket.bucket
    key         = "script.py"
    source      = "/mnt/d/Learnings/github/terraform_course/src/terraform_course/aws-etl-pipeline"
}