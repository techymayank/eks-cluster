
#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Navigate to the directory where the script is located
cd "$(dirname "$0")"

# Source the config file
if [ -f "config.sh" ]; then
    source config.sh
else
    echo "Error: config.sh not found!"
    exit 1
fi

setup_environments() {
#    git config --global user.email "pipeline@bitbucket.org"
#    git config --global user.name "Bitbucket Pipeline"

   project_dir="$project_name-$aws_region"
   mkdir -p "$project_dir"

   for env in "${environments[@]}"; do
       env_dir="$project_dir/$env"
       mkdir -p "$env_dir"
       cp -r root/* "$env_dir/"
       mkdir -p "logs/$project_dir/$env"
   done

#    git add "$project_dir/"
#    git commit -m "Setup environments for $project_name in $aws_region"
#    git push origin HEAD:$BITBUCKET_BRANCH
}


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
    echo "Checking if DynamoDB table $table_name exists in region $aws_region..."

    if aws dynamodb describe-table --table-name "$table_name" --region "$aws_region" 2>/dev/null; then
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
    fi
}

# Function to deploy a single environment
deploy_environment() {
    env=$1
    echo "Starting deployment for $env..."

    cd "$project_name-$aws_region/$env" || exit 1

    # Check or create S3 bucket and DynamoDB table
    check_or_create_bucket "$env"
    check_or_create_dynamodb_table "$env"

    # Assign dynamic variables
    bucket_name="$project_name-$env-$aws_region"
    table_name="$project_name-$env-$aws_region-dynamodb"

    echo "Initializing Terraform for $env..."
    terraform init \
        -backend-config="key=eks/$env/terraform.tfstate" \
        -backend-config="dynamodb_table=$table_name" \
        -backend-config="region=$aws_region" \
        -backend-config="bucket=$bucket_name" \
        -reconfigure

    if [ $? -ne 0 ]; then
        echo "Terraform init failed for $env. Exiting..."
        exit 1
    fi

    # Apply Terraform configuration
    echo "Applying Terraform for $env..."
    if ! terraform apply \
        -var="environment=$env" \
        -var="region=$aws_region" \
        -var="project_name=$project_name" \
        -auto-approve | tee "../logs/${env}_$(date +"%Y%m%d%H%M%S").log"; then
        echo "Terraform apply failed for $env. Exiting..."
        exit 1
    fi

    # Capture private key from Terraform output
    private_key=$(terraform output -raw private_file_pem)
    if [ $? -ne 0 ]; then
        echo "Failed to retrieve private key for $env. Exiting..."
        exit 1
    fi

    # Save private key to artifacts directory
    output_file="../artifacts/${env}-private-key.pem"
    echo "Saving private key for $env to $output_file..."
    mkdir -p ../artifacts
    echo "$private_key" > "$output_file"
    chmod 600 "$output_file"

    # Return to the base directory for the next environment
    cd ..
    echo "Deployment for $env completed!"
}

# mkdir -p logs
setup_environments

# Deploy environments sequentially with error handling
echo "Starting deployment for environments: ${environments[*]}"
for env in "${environments[@]}"; do
    if ! deploy_environment "$env"; then
        echo "Error encountered during deployment for $env. Aborting further deployments."
        exit 1
    fi
done

echo "All deployments completed successfully!"