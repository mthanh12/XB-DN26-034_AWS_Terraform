# AWS Web App Deployment with Terraform

This repository provisions the architecture shown in the project brief:

- A custom `VPC`
- `2 public subnets`
- `2 private subnets`
- An `EC2` instance in a public subnet as the web server
- An `RDS MySQL` instance in private subnets
- An `S3` bucket for static assets
- Terraform remote state in `S3` with `DynamoDB` state locking

## Project Structure

```text
.
|-- backend.tf
|-- main.tf
|-- outputs.tf
|-- providers.tf
|-- variables.tf
|-- terraform.tfvars.example
|-- bootstrap/
|   |-- main.tf
|   |-- outputs.tf
|   |-- providers.tf
|   |-- terraform.tfvars.example
|   `-- variables.tf
`-- modules/
    |-- ec2/
    |-- rds/
    |-- s3/
    `-- vpc/
```

## What Each Part Does

- `bootstrap/` creates the S3 bucket for Terraform state and the DynamoDB table for state locking.
- `modules/vpc` creates the VPC, public/private subnets, an internet gateway, and route tables.
- `modules/ec2` creates an Amazon Linux 2023 EC2 instance, installs Nginx with `user_data`, and serves a sample page.
- `modules/rds` creates an RDS MySQL instance inside private subnets using a DB subnet group.
- `modules/s3` creates a private S3 bucket for static assets with versioning and encryption.
- Root module wires all modules together and defines security groups for the web server and database.

## Architecture Notes

- The EC2 instance is placed in the first public subnet and receives a public IP.
- The RDS instance is private and not publicly accessible.
- `3306` is only allowed from the EC2 security group to the database security group.
- `80` and `443` are open to the internet for the web server.
- EC2 administration is done through AWS Systems Manager Session Manager, not SSH.
- The private subnets do not include a NAT Gateway in this version to keep cost and complexity low.
- The default EC2 size in this repository is `t3.small`.

## Before You Run

You need:

- An AWS account
- AWS credentials configured locally
- Terraform `>= 1.5.0`
- A globally unique bucket name for Terraform state
- A globally unique bucket name for static assets
- Permissions in AWS to use Systems Manager Session Manager

## How To Run

### 1. Bootstrap the remote backend

From the `bootstrap` directory:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

After apply finishes, note the values of:

- `state_bucket_name`
- `lock_table_name`

### 2. Update the root backend configuration

Open `backend.tf` in the repository root and replace:

- `REPLACE_WITH_TF_STATE_BUCKET`
- `REPLACE_WITH_TF_LOCKS_TABLE`
- `region` if you are not using `ap-southeast-1`

### 3. Fill in root variables

In the repository root:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Then update at least:

- `project_name`
- `environment`
- `db_password`
- `static_assets_bucket_name`

### 4. Initialize and review the main stack

```bash
terraform init
terraform plan
```

### 5. Apply the main stack

```bash
terraform apply
```

### 6. Verify the deployment

After apply, Terraform outputs:

- `ec2_public_ip`
- `ec2_public_dns`
- `ec2_ssm_role_name`
- `rds_endpoint`
- `static_assets_bucket_name`

Open:

```text
http://<ec2_public_ip>
```

You should see the Nginx sample page provisioned by `user_data`.

To access the instance shell, use AWS Systems Manager Session Manager after the instance becomes a managed node.

## Recommended Review Checklist

- Confirm `backend.tf` points to the bootstrap-created bucket and table.
- Confirm the EC2 instance role includes `AmazonSSMManagedInstanceCore`.
- Confirm the S3 bucket names are globally unique.
- Confirm the CIDR ranges do not overlap.
- If you set `db_engine_version`, confirm that version is available in your target AWS region.

## Security Notes

- Do not commit a real `terraform.tfvars` file with database credentials.
- `db_password` is marked sensitive, but Terraform state will still contain the value metadata needed by the resource lifecycle.
- In production, consider AWS Secrets Manager for credentials.
- In production, consider NAT Gateway or private endpoints as needed.
- In production, consider ALB instead of direct EC2 exposure.
- In production, consider Multi-AZ RDS.
- In production, consider TLS termination and a real domain.
