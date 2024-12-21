#!/bin/bash

cd "$(dirname "$0")"
aws_region="us-west-2"  # AWS region (same for all environments)
project_name="friday-xstrela" 
bucket="terraform-infra-bucket-west-2"

# If no arguments provided, default to "dev" environment
if [ $# -eq 0 ]; then
    environments=("dev")
else
    environments=("$@")
fi

# Compute CIDR block dynamically
get_cidr_block() {
    case "$1" in
        dev) echo "10.14.0.0/16" ;;
        stage) echo "10.15.0.0/16" ;;
        angelo) echo "10.16.0.0/16" ;;
        prod) echo "10.17.0.0/16" ;;
        *) echo "10.255.0.0/16" ;;
    esac
}

# Function to destroy a single environment
destroy_environment() {
    env=$1
    echo "Starting destroy for $env..."

    # Assign dynamic variables
    cidr_block=$(get_cidr_block "$env")

    # Change to the environment folder
    cd "$env" || { echo "Error: Environment folder $env not found!"; exit 1; }

    # Initialize Terraform backend
    echo "Initializing Terraform for $env..."
    terraform init \
        -backend-config="backend.tfvars" \
        -backend-config="key=eks/$env/terraform.tfstate" \
        -backend-config="dynamodb_table=terraform-lock-table" \
        -backend-config="region=$aws_region" \
        -backend-config="bucket=$bucket" \
        -reconfigure

    # Destroy Terraform configuration
    echo "Destroying Terraform resources for $env..."
    terraform destroy \
        -var="environment=$env" \
        -var="cidr_block=$cidr_block" \
        -var="region=$aws_region" \
        -var="project_name=$project_name" \
        -auto-approve | tee "../logs/${env}_$(date +"%Y%m%d%H%M%S").log"

    # Return to base directory for the next environment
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
