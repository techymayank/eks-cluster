#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

cd "$(dirname "$0")"
aws_region="us-east-2"  # AWS region (same for all environments)
project_name="friday-xstrela" 

# If no arguments provided, default to "dev" environment
if [ $# -eq 0 ]; then
    environments=("dev")
else
    environments=("$@")
fi

# Function to check or create S3 bucket
check_or_create_bucket() {
    bucket_name="$project_name-$1-$aws_region"
    echo "Checking if bucket $bucket_name exists..."

    if aws s3api head-bucket --bucket "$bucket_name" 2>/dev/null; then
        echo "Bucket $bucket_name already exists."
    else
        echo "Creating bucket $bucket_name..."
        aws s3api create-bucket \
            --bucket "$bucket_name" \
            --region "$aws_region" \
            --create-bucket-configuration LocationConstraint="$aws_region"

        echo "Enabling versioning for bucket $bucket_name..."
        aws s3api put-bucket-versioning --bucket "$bucket_name" --versioning-configuration Status=Enabled
    fi
}

# Function to check or create DynamoDB table
check_or_create_dynamodb_table() {
    table_name="$project_name-$1-$aws_region-dynamodb"
    echo "Checking if DynamoDB table $table_name exists..."

    if aws dynamodb describe-table --table-name "$table_name" 2>/dev/null; then
        echo "DynamoDB table $table_name already exists."
    else
        echo "Creating DynamoDB table $table_name..."
        aws dynamodb create-table \
            --table-name "$table_name" \
            --attribute-definitions AttributeName=LockID,AttributeType=S \
            --key-schema AttributeName=LockID,KeyType=HASH \
            --billing-mode PAY_PER_REQUEST \
            --region "$aws_region"

        echo "Waiting for DynamoDB table $table_name to be active..."
        aws dynamodb wait table-exists --table-name "$table_name"
    fi
}

# Function to deploy a single environment
deploy_environment() {
    env=$1
    echo "Starting deployment for $env..."

    # Check or create S3 bucket and DynamoDB table
    check_or_create_bucket "$env"
    check_or_create_dynamodb_table "$env"

    # Assign dynamic variables
    bucket_name="$project_name-$env-$aws_region"
    table_name="$project_name-$env-$aws_region-dynamodb"

    # Change to the environment folder
    cd root || { echo "Error: Environment folder $env not found!"; exit 1; }

    # Initialize Terraform backend
    echo "Initializing Terraform for $env..."
    terraform init \
        -backend-config="key=eks/$env/terraform.tfstate" \
        -backend-config="dynamodb_table=$table_name" \
        -backend-config="region=$aws_region" \
        -backend-config="bucket=$bucket_name" \
        -reconfigure

    # Apply Terraform configuration
    echo "Applying Terraform for $env..."
    terraform apply \
        -var="environment=$env" \
        -var="region=$aws_region" \
        -var="project_name=$project_name" \
        -auto-approve | tee "../logs/${env}_$(date +"%Y%m%d%H%M%S").log"

    if [ $? -ne 0 ]; then
        echo "Terraform apply failed for $env. Exiting..."
        exit 1
    fi

    # Return to base directory for the next environment
    cd ..
    echo "Deployment for $env completed!"
}

# Create logs directory if not exists
mkdir -p logs

# Deploy environments sequentially with error handling
for env in "${environments[@]}"; do
    if ! deploy_environment "$env"; then
        echo "Error encountered during deployment for $env. Aborting further deployments."
        exit 1
    fi
done

echo "All deployments completed successfully!"
