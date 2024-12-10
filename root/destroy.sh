#!/bin/bash

environments=("env1" "env2")

for env in "${environments[@]}"; do
        echo "Destroy $env environment..."
        terraform init -backend-config="backend.tfvars" \
            -backend-config="key=eks/$env/terraform.tfstate" \
            -reconfigure
        terraform destroy -var="environment=$env" -var-file="$env.auto.tfvars" -auto-approve
        echo "$env environment destroyed."
done
echo "All environments destroy successfully!"