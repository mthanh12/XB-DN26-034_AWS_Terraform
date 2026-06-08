# Implementation Plan: Deploy a Web App on AWS

## 1. Muc tieu

Xay dung mot project Terraform de trien khai mot web app co kien truc:

- `VPC`
- `Public Subnets` va `Private Subnets`
- `EC2` trong public subnet de chay web server
- `RDS MySQL` trong private subnet
- `S3` de luu static assets
- `Terraform backend` dung `S3` va `DynamoDB` locking

Tai lieu nay la ke hoach toi se lam de hoan thanh project tu dau den cuoi.

## 2. Ket qua cuoi cung can co

Sau khi hoan thanh, repo nen co cac thanh phan sau:

- Cau truc Terraform ro rang theo module
- `modules/vpc` de tao VPC, public subnets, private subnets, IGW, route tables
- `modules/ec2` de tao EC2 web server
- `modules/rds` de tao MySQL trong private subnet
- `modules/s3` de tao bucket static assets
- `security groups` duoc tach ro cho web va database
- `backend.tf` cau hinh remote state voi S3 + DynamoDB
- `variables.tf`, `outputs.tf`, `terraform.tfvars.example`
- Script hoac huong dan `terraform init/plan/apply`
- README mo ta cach deploy va thu nghiem

## 3. Ke hoach trien khai

### Phase 1: Khoi tao project va remote state

Muc tieu:

- Tao bo khung Terraform root module
- Cau hinh remote state

Viec se lam:

- Tao cac file goc:
  - `providers.tf`
  - `backend.tf`
  - `main.tf`
  - `variables.tf`
  - `outputs.tf`
- Khai bao `aws` provider va `required_version`
- Cau hinh backend:
  - `S3 bucket` chua state
  - `DynamoDB table` de locking
- Neu backend infrastructure chua ton tai, tach bootstrap thanh 1 trong 2 cach:
  - Cach 1: tao tay bucket va dynamodb truoc
  - Cach 2: dung 1 thu muc `bootstrap/` de apply rieng

Ket qua mong doi:

- Terraform state khong luu local
- Co the chay `terraform init` voi remote backend

### Phase 2: Tao VPC module

Muc tieu:

- Tao nen tang network cho toan bo he thong

Viec se lam trong `modules/vpc`:

- Tao `aws_vpc`
- Tao it nhat 2 `public subnets`
- Tao it nhat 2 `private subnets`
- Tao `internet gateway`
- Tao `public route table` co route ra internet
- Gan public subnets vao public route table
- Tao `private route table`
- Gan private subnets vao private route table
- Bat `map_public_ip_on_launch` cho public subnets
- Gan tags day du cho tung resource

Luu y:

- Neu muon private subnets truy cap internet de cai package, co the them `NAT Gateway`
- Tuy nhien, de giam chi phi cho project hoc tap, co the bo qua NAT neu khong can outbound internet tu private subnet

Ket qua mong doi:

- Network du de dat EC2 vao public subnet
- RDS nam trong private subnet, khong public

### Phase 3: Tao Security Groups

Muc tieu:

- Chi mo dung cac cong can thiet

Security groups du kien:

- `web_sg`
  - Inbound `80` tu internet
  - Inbound `443` tu internet neu can HTTPS
  - Inbound `22` chi tu IP admin cua ban
- `db_sg`
  - Inbound `3306` chi tu `web_sg`
- Co the them outbound rule ro rang neu muon siet chat hon

Nguyen tac:

- Khong mo `3306` ra internet
- Khong mo `22` cho `0.0.0.0/0` neu co the tranh

### Phase 4: Tao EC2 module cho web server

Muc tieu:

- Trien khai mot EC2 trong public subnet de host ung dung web

Viec se lam trong `modules/ec2`:

- Tao `aws_instance`
- Chon AMI phu hop, thong thuong la Amazon Linux hoac Ubuntu
- Chon instance type nho cho project hoc tap, vi du `t2.micro` hoac `t3.micro`
- Gan `web_sg`
- Dat vao mot public subnet
- Gan `key pair` neu can SSH
- Dung `user_data` de:
  - update package
  - cai web server (`nginx` hoac `apache`)
  - tao trang web test
  - co the cai runtime ung dung neu muon demo app that

Output can co:

- `public_ip`
- `public_dns`
- `instance_id`

Ket qua mong doi:

- Co the truy cap web server bang IP public hoac DNS cua EC2

### Phase 5: Tao RDS MySQL module

Muc tieu:

- Tao database MySQL trong private subnet

Viec se lam trong `modules/rds`:

- Tao `db subnet group` tu private subnets
- Tao `aws_db_instance` voi MySQL
- Dat `publicly_accessible = false`
- Gan `db_sg`
- Cau hinh:
  - `allocated_storage`
  - `engine = mysql`
  - `engine_version`
  - `instance_class`
  - `db_name`
  - `username`
  - `password` qua variable nhay cam
  - `skip_final_snapshot` co the bat cho moi truong hoc tap

Luu y quan trong:

- Password khong hard-code trong code
- Nen dung `sensitive = true` cho input password
- Co the dung `terraform.tfvars` local hoac environment variables

Ket qua mong doi:

- EC2 co the ket noi toi RDS qua cong `3306`
- RDS khong truy cap truc tiep tu internet

### Phase 6: Tao S3 module cho static assets

Muc tieu:

- Tao bucket luu file tinh

Viec se lam trong `modules/s3`:

- Tao `aws_s3_bucket`
- Bat versioning neu can
- Cau hinh block public access
- Them tags
- Neu muon EC2 truy cap bucket an toan:
  - tao IAM role cho EC2
  - attach policy toi bucket

Ket qua mong doi:

- Co bucket rieng cho static assets
- Han che public access theo dung nhu cau

### Phase 7: Ghep cac module o root module

Muc tieu:

- Noi toan bo module thanh mot he thong hoan chinh

Viec se lam:

- Goi `module "vpc"`
- Goi `module "ec2"`
- Goi `module "rds"`
- Goi `module "s3"`
- Truyen outputs cua `vpc` vao `ec2` va `rds`
- Truyen security groups dung cach
- Khai bao bien dau vao cho moi truong:
  - `aws_region`
  - `project_name`
  - `vpc_cidr`
  - `public_subnet_cidrs`
  - `private_subnet_cidrs`
  - `instance_type`
  - `db_name`
  - `db_username`
  - `db_password`
  - `allowed_ssh_cidr`

### Phase 8: Outputs, tai lieu, va kiem tra

Muc tieu:

- De deploy, review, va demo de dang

Viec se lam:

- Them outputs:
  - EC2 public IP
  - EC2 public DNS
  - RDS endpoint
  - S3 bucket name
- Tao `terraform.tfvars.example`
- Viet README voi quy trinh:
  - bootstrap backend
  - `terraform init`
  - `terraform plan`
  - `terraform apply`
  - truy cap web app
- Chay validation:
  - `terraform fmt`
  - `terraform validate`
  - `terraform plan`

## 4. Cau truc repo toi du kien tao

```text
.
|-- backend.tf
|-- main.tf
|-- providers.tf
|-- variables.tf
|-- outputs.tf
|-- terraform.tfvars.example
|-- README.md
|-- modules/
|   |-- vpc/
|   |   |-- main.tf
|   |   |-- variables.tf
|   |   `-- outputs.tf
|   |-- ec2/
|   |   |-- main.tf
|   |   |-- variables.tf
|   |   `-- outputs.tf
|   |-- rds/
|   |   |-- main.tf
|   |   |-- variables.tf
|   |   `-- outputs.tf
|   `-- s3/
|       |-- main.tf
|       |-- variables.tf
|       `-- outputs.tf
`-- bootstrap/
    |-- main.tf
    |-- variables.tf
    `-- outputs.tf
```

## 5. Thu tu thuc hien toi se lam

Thu tu toi uu de tranh loi dependency:

1. Tao `bootstrap/` cho S3 backend + DynamoDB locking
2. Tao root Terraform files
3. Tao `modules/vpc`
4. Tao `security groups`
5. Tao `modules/ec2`
6. Tao `modules/rds`
7. Tao `modules/s3`
8. Noi cac module lai trong root `main.tf`
9. Them outputs, tfvars example, README
10. Chay `fmt`, `validate`, `plan`

## 6. Cac gia dinh de project chay on

- AWS account da san sang
- Da co AWS credentials tren may
- Region duoc chon ro rang, vi du `ap-southeast-1`
- Ban co 1 IP public co dinh hoac tam on dinh de mo SSH
- RDS chi dung cho muc dich hoc tap, khong phai production

## 7. Rui ro va cach xu ly

- Backend bucket/DynamoDB khong the vua tao vua dung ngay trong cung mot backend config
  - Cach xu ly: tach `bootstrap/`
- RDS ton chi phi va tao cham
  - Cach xu ly: dung cau hinh nho, environment hoc tap
- SSH mo qua rong gay mat an toan
  - Cach xu ly: gioi han `allowed_ssh_cidr`
- Private subnet khong co internet neu khong dung NAT
  - Cach xu ly: chi them NAT neu thuc su can

## 8. Dinh huong thuc thi

Neu toi tiep tuc implement project nay, toi se lam theo thu tu sau:

1. Scaffold toan bo cau truc Terraform
2. Implement `bootstrap/`
3. Implement `vpc` module
4. Implement `ec2`, `rds`, `s3`
5. Wire root module
6. Viet README va file mau bien
7. Validate cau hinh

## 9. Ket luan

Ke hoach tren du de hoan thanh dung bai tap trong anh:

- Step 1: VPC module voi public/private subnets
- Step 2: EC2 trong public subnet
- Step 3: RDS MySQL trong private subnet
- Step 4: S3 bucket cho static assets
- Step 5: Security groups chi mo luong traffic can thiet
- Them backend: S3 state + DynamoDB locking

Neu ban muon, buoc tiep theo toi co the bat dau tao luon toan bo code Terraform theo dung ke hoach nay.
