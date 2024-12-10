#!/bin/bash

environments=( "env1" "env2" )

# for env in "${environments[@]}"; do
#     (
#         echo "Deploying $env environment..."
#         terraform init -backend-config="backend.tfvars" \
#             -backend-config="key=eks/$env/terraform.tfstate" \
#             -reconfigure
#         terraform apply -var="environment=$env" -var-file="$env.auto.tfvars" -auto-approve
#         echo "$env environment deployed."
#     ) &
# done



# wait
# echo "All environments deployed successfully!"

for env in "${environments[@]}"; do
    echo "Deploying $env environment..."
    
    # Initialize Terraform backend for the current environment
    terraform init \
        -backend-config="backend.tfvars" \
        -backend-config="key=eks/$env/terraform.tfstate" \
        -reconfigure
    
    # Apply Terraform for the current environment
    terraform apply \
        -var="environment=$env" \
        -var-file="$env.auto.tfvars" \
        -auto-approve
    
    echo "$env environment deployed."
done

echo "All environments deployed successfully!"
