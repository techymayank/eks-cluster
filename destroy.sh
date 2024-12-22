#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Navigate to the directory where the script is located
cd "$(dirname "$0")"

# Static variables
aws_region="us-east-2"  # AWS region (same for all environments)
project_name="friday-xstrela"

# Default to "dev" environment if no arguments are provided
if [ $# -eq 0 ]; then
    environments=("dev")
else
    environments=("$@")
fi

# Function to check if S3 bucket exists
check_bucket_exists() {
    bucket_name="$project_name-$1-$aws_region"
    echo "Checking if bucket $bucket_name exists..."
    if ! aws s3api head-bucket --bucket "$bucket_name" 2>/dev/null; then
        echo "Error: Bucket $bucket_name does not exist. Destroy process cannot proceed."
        exit 1
    fi
    echo "Bucket $bucket_name exists."
}

# Function to check if DynamoDB table exists
check_dynamodb_table_exists() {
    table_name="$project_name-$1-$aws_region-dynamodb"
    echo "Checking if DynamoDB table $table_name exists....in region $aws_region..."
    if ! aws dynamodb describe-table --table-name "$table_name" --region "$aws_region" 2>/dev/null; then
        echo "Error: DynamoDB table $table_name does not exist. Destroy process cannot proceed."
        exit 1
    fi
    echo "DynamoDB table $table_name exists."
}

# Function to destroy a single environment
destroy_environment() {
    env=$1
    echo "Starting destroy for $env..."

    # Check if bucket and DynamoDB table exist
    check_bucket_exists "$env"
    check_dynamodb_table_exists "$env"

    # Assign dynamic variables
    bucket_name="$project_name-$env-$aws_region"
    table_name="$project_name-$env-$aws_region-dynamodb"

    # Change to the environment folder
    cd root || { echo "Error: Environment folder 'root' not found!"; exit 1; }

    # Initialize Terraform backend
    echo "Initializing Terraform for $env..."
    terraform init \
        -backend-config="path=/Users/mayankmittal/downloads/terraform.tfstate-6.json" \
        # -backend-config="dynamodb_table=$table_name" \
        # -backend-config="region=$aws_region" \
        # -backend-config="bucket=$bucket_name" \
        # -reconfigure

    if [ $? -ne 0 ]; then
        echo "Terraform init failed for $env. Exiting..."
        exit 1
    fi

    # Destroy Terraform configuration
    echo "Destroying Terraform resources for $env..."
    if ! terraform destroy \
        -var="environment=$env" \
        -var="region=$aws_region" \
        -var="project_name=$project_name" \
        -auto-approve | tee "../logs/${env}_$(date +"%Y%m%d%H%M%S").log"; then
        echo "Terraform destroy failed for $env. Exiting..."
        exit 1
    fi

    # Return to the base directory for the next environment
    cd ..
    echo "Destroy for $env completed!"
}

# Create logs directory if not exists
mkdir -p logs

# Destroy environments sequentially with error handling
for env in "${environments[@]}"; do
    if ! destroy_environment "$env"; then
        echo "Error encountered during destroy for $env. Aborting further operations."
        exit 1
    fi
done

echo "All destroy operations completed successfully!"
