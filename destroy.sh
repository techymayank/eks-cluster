#!/bin/bash
set -e

cd "$(dirname "$0")"

if [ -f "config.sh" ]; then
   source config.sh
else
   echo "Error: config.sh not found!"
   exit 1
fi

check_bucket_exists() {
   bucket_name="$project_name-$1-$aws_region"
   echo "Checking if bucket $bucket_name exists..."
   if ! aws s3api head-bucket --bucket "$bucket_name" 2>/dev/null; then
       echo "Error: Bucket $bucket_name does not exist. Destroy process cannot proceed."
       exit 1
   fi
   echo "Bucket $bucket_name exists."
}

check_dynamodb_table_exists() {
   table_name="$project_name-$1-$aws_region-dynamodb"
   echo "Checking if DynamoDB table $table_name exists....in region $aws_region..."
   if ! aws dynamodb describe-table --table-name "$table_name" --region "$aws_region" 2>/dev/null; then
       echo "Error: DynamoDB table $table_name does not exist. Destroy process cannot proceed."
       exit 1
   fi
   echo "DynamoDB table $table_name exists."
}

destroy_environment() {
   env=$1
   echo "Starting destroy for $env..."
   cd "$project_name-$aws_region/$env" || exit 1
   check_bucket_exists "$env"
   check_dynamodb_table_exists "$env"
   
   bucket_name="$project_name-$env-$aws_region"
   table_name="$project_name-$env-$aws_region-dynamodb"
   
#    cd root || { echo "Error: Environment folder 'root' not found!"; exit 1; }
   
   echo "Initializing Terraform for $env..."
   terraform init \
       -backend-config="key=eks/$env/terraform.tfstate" \
       -backend-config="dynamodb_table=$table_name" \
       -backend-config="region=$aws_region" \
       -backend-config="bucket=$bucket_name" \
       -reconfigure
       
   if [ $? -ne 0 ]; then
       echo "Terraform init failed for $env. Exiting..."
       cd ..
       exit 1
   fi
   
   echo "Destroying Terraform resources for $env..."
   if terraform destroy \
       -var="environment=$env" \
       -var="region=$aws_region" \
       -var="project_name=$project_name" \
       -auto-approve | tee "../logs/${env}_$(date +"%Y%m%d%H%M%S").log"; then
       
    #    echo "Deleting S3 bucket..."
    #    aws s3 rb "s3://$bucket_name" --force
       
    #    echo "Deleting DynamoDB table..."
    #    aws dynamodb delete-table \
    #        --table-name "$table_name" \
    #        --region "$aws_region"
       
       cd ..
       echo "Destroy for $env completed!"
       return 0
   else
       echo "Terraform destroy failed for $env. Exiting..."
       cd ..
       return 1
   fi
}

mkdir -p logs

for env in "${environments[@]}"; do
   if ! destroy_environment "$env"; then
       echo "Error encountered during destroy for $env. Aborting further operations."
       exit 1
   fi
done

echo "All destroy operations completed successfully!"