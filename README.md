🔍 1. Run This AWS CLI Command
  >> aws sts get-caller-identity
2. Check the Actual Access Key Used
  Run this to see which Access Key ID is used:
>  > aws configure list

>  > export AWS_PROFILE=max-profile

>  > cat ~/.aws/credentials

🚀 Uploading to S3

Once you have these two files in a folder (website/), upload them:
>> aws s3 cp ./website s3://my-unique-website-bucket-12345/ --recursive

>> Before destroying the resources
 -  aws s3 rm s3://my-unique-website-bucket-demo --recursive
 -  terraform destroy  

