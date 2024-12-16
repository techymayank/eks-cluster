#!/bin/bash

cd "$(dirname "$0")"

# If no arguments provided, default to "dev" environment
if [ $# -eq 0 ]; then
    environments=("dev")
else
    environments=("$@")
fi

# Function to deploy a single environment
deploy_environment() {
    env=$1
    echo "Starting deployment for $env..."

    # Assign dynamic variables
    cidr_block=$(get_cidr_block "$env")

    # Change to the environment folder
    cd "$env" || { echo "Error: Environment folder $env not found!"; exit 1; }

    # Initialize Terraform backend
    terraform init \
        -backend-config="backend.tfvars" \
        -backend-config="key=eks/$env/terraform.tfstate" \
        -reconfigure

    # Apply Terraform configuration
    terraform apply \
        -var="environment=$env" \
        -var="cidr_block=$cidr_block" \
        -var-file="terraform.auto.tfvars" \
        -auto-approve > "../logs/${env}_$(date +"%Y%m%d%H%M%S").log" 2>&1 &

    # Return to base directory for the next environment
    cd ..
}

# Compute CIDR block dynamically
get_cidr_block() {
    case "$1" in
        dev) echo "10.11.0.0/16" ;;
        qa) echo "10.12.0.0/16" ;;
        uat) echo "10.13.0.0/16" ;;
        *) echo "10.255.0.0/16" ;; 
    esac
}

# Create logs directory if not exists
mkdir -p logs

# Deploy environments in parallel
for env in "${environments[@]}"; do
    deploy_environment "$env"
done

# Wait for all background jobs to finish
wait

echo "All deployments completed!"
