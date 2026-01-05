# Auto AMI Cleanup

An automated AWS infrastructure solution for discovering, managing, and cleaning up unused EBS volumes with approval workflow.

## Architecture

The solution consists of:
- **Volume Discovery Lambda**: Scans AWS account for available EBS volumes
- **Delete Volume Lambda**: Removes approved volumes from AWS
- **Streamlit Web App**: Provides approval interface for volume deletion
- **DynamoDB**: Stores volume metadata and approval status
- **EventBridge**: Schedules automated volume discovery

## Components

### Lambda Functions
- `VolumeDiscoveryFunction/`: Discovers available EBS volumes and stores in DynamoDB
- `DeleteVolumeFunction/`: Deletes volumes marked as "Approved" in DynamoDB

### Web Application
- `StreamlitApplication/`: Web interface for reviewing and approving volume deletions
- Containerized using Docker and deployed on ECS

### Infrastructure
- `Terraform/`: Complete infrastructure as code
- Provisions Lambda functions, DynamoDB, ECS cluster, ALB, and EventBridge rules

## Quick Start

### Prerequisites
- AWS CLI configured
- Terraform installed
- Docker installed
- GitLab Runner (for CI/CD)

### Deployment

1. **Clone repository**
```bash
git clone <repository-url>
cd auto-ami-cleanup
```

2. **Configure Terraform variables**
```bash
cd Terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

3. **Deploy infrastructure**
```bash
# ECR repository first
terraform plan -target=aws_ecr_repository.aws-ecr
terraform apply -target=aws_ecr_repository.aws-ecr -auto-approve

# Build and push Docker image
docker build -t streamlit-approval-app:latest .
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <ecr-url>
docker tag streamlit-approval-app:latest <ecr-url>/<repo>:<tag>
docker push <ecr-url>/<repo>:<tag>

# Deploy remaining resources
terraform plan
terraform apply -auto-approve
```

## Usage

1. **Volume Discovery**: EventBridge automatically triggers volume discovery Lambda
2. **Review Volumes**: Access Streamlit web app via ALB endpoint
3. **Approve Deletions**: Change status from "Pending" to "Approved" in web interface
4. **Save Changes**: Click "Save Changes" to update DynamoDB
5. **Automated Cleanup**: Delete Lambda processes approved volumes

## CI/CD Pipeline

GitLab CI pipeline includes:
- **Image Build Stage**: Creates ECR repository and builds/pushes Docker image
- **Resource Build Stage**: Deploys complete infrastructure

## Configuration

Key Terraform variables:
- `ecr_repo`: ECR repository name
- `lambda_function_1`: Volume discovery function name
- `lambda_function_2`: Volume deletion function name
- `dynamodb_table`: DynamoDB table name
- `s3_bucket_name`: S3 bucket for Lambda artifacts

## Security

- IAM roles with least privilege access
- KMS encryption for ECS logs
- VPC security groups for network isolation
- CloudWatch logging for audit trail

## Monitoring

- CloudWatch logs for Lambda functions
- ECS task monitoring
- DynamoDB metrics
- ALB access logs

## License

[Add your license information here]