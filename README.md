Capstone Project: AWS S3–Lambda–Translate Workflow Automation
Project Overview
This project demonstrates how to build a serverless translation workflow using AWS services with Terraform for Infrastructure as Code (IaC).

The system allows you to upload a JSON file into an input S3 bucket (request bucket). A Lambda function is automatically triggered to read the file, translate its contents into another language using Amazon Translate, and then save the translated file into an output S3 bucket (response bucket).

This project shows how automation, cloud services, and IaC can solve real-world problems such as:
- Automatically translating documents without manual intervention.
- Reducing cost and effort by using a serverless workflow (no servers to manage).
- Applying Terraform to make infrastructure reusable, versioned, and portable.
Objectives / Problem We Are Solving
- Manual translation of files is time-consuming and error-prone.
- Companies need a way to automate translation of incoming documents at scale.
- We solve this problem by combining:
  - S3 (storage for input/output files).
  - Lambda (serverless function to process translation).
  - Amazon Translate (language translation service).
  - Terraform (infrastructure setup and automation).
Tools & Technologies
- AWS S3 – Stores input and output files.
- AWS Lambda – Executes translation logic automatically when files arrive.
- Amazon Translate – Provides machine translation.
- IAM – Manages access and permissions.
- Terraform – Automates infrastructure setup.
- PowerShell + AWS CLI – Used to run commands and test.
Project Phases
Phase 1: Initial Setup & AWS Resource Configuration
- Installed and configured Terraform and AWS CLI.
- Defined Terraform providers (hashicorp/aws, hashicorp/random).
- Created random suffix generator to make unique bucket names.
- Configured S3 request bucket (input) and response bucket (output).
- Verified buckets were successfully created.
Result: Two unique S3 buckets created (request + response).

Phase 2: Versioning & Lifecycle Rules
- Enabled versioning on both buckets to keep historical copies of files.
- Added lifecycle policies:
  - Move files to Glacier after 30 days.
  - Expire after 365 days.
- Applied Terraform to enforce these rules.
Result: Buckets now store multiple versions + cost-optimized storage lifecycle.

Phase 3: IAM Roles & Permissions
- Created an IAM Role for Lambda with an assume-role policy (trusts lambda.amazonaws.com).
- Created IAM Policy with permissions:
  - s3:GetObject, s3:PutObject, s3:ListBucket.
  - translate:TranslateText.
  - CloudWatch Logs permissions.
- Attached policy to the Lambda role.
Result: Lambda now has the right access to S3 + Translate + logging.

Phase 4: Lambda Function & Workflow Testing
- Wrote Python Lambda function (lambda_function.py).
- Created Lambda deployment package (lambda_function.zip).
- Added S3 Event Notification → triggers Lambda on ObjectCreated.
- Granted S3 permission to invoke Lambda.

Testing Workflow:
1. Created input.json locally (English text).
2. Uploaded to request bucket.
3. Lambda triggered automatically.
4. Translated file saved in response bucket.
Result: End-to-end workflow works correctly!
Project Output
Input (input.json):
{
  "id": 1,
  "text": "Hello, how are you?"
}

Output (translated-input.json):
{
  "id": 1,
  "text": "Bonjour, comment ça va ?"
}
Documentation & Deliverables
Infrastructure Setup:
- Run terraform init, terraform apply to provision infrastructure.
- Use AWS CLI (aws s3 cp) for testing file uploads.

IAM Roles:
- translate_role: For translation access.
- lambda_exec: For Lambda execution + logging.

Script Usage:
- Place JSON file in request bucket.
- Lambda automatically translates and writes to response bucket.

Troubleshooting:
- No output in response bucket: check CloudWatch Logs.
- Access Denied: verify IAM policy attachments.
- File not triggering: ensure S3 event notification is attached.
Repository Structure
Capstone-Terraform/
│── main.tf              # S3, IAM role, lifecycle configs
│── lambda.tf            # Lambda + trigger + permissions
│── outputs.tf           # Terraform outputs
│── variables.tf         # Variables (project, environment)
│── lambda_function.py   # Lambda handler (Python)
│── translate_to_s3.py   # JSON Translator (Python & Boto3)
│── lambda_function.zip  # Deployment package
│── input.json           # Sample input
│── README.md            # Documentation
Conclusion
This project successfully demonstrated:
- How to build a serverless translation workflow on AWS.
- How to use Terraform for reproducible infrastructure.
- How to integrate S3, Lambda, and Translate seamlessly.

The automation ensures that any uploaded JSON file is translated instantly without manual steps. This is a scalable, cost-effective, and modern cloud-native solution.
