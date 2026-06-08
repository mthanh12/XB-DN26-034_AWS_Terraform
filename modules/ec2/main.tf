data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_iam_role" "ssm" {
  name = "${local.name_prefix}-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "static_assets_read" {
  name = "${local.name_prefix}-static-assets-read"
  role = aws_iam_role.ssm.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.static_assets_bucket_arn,
          "${var.static_assets_bucket_arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_instance_profile" "this" {
  name = "${local.name_prefix}-ec2-instance-profile"
  role = aws_iam_role.ssm.name
}

resource "aws_instance" "web" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = var.security_group_ids
  iam_instance_profile        = aws_iam_instance_profile.this.name
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y nginx
    systemctl enable nginx
    cat > /usr/share/nginx/html/index.html <<'HTML'
    <!doctype html>
    <html lang="en">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>AWS Web App</title>
      <style>
        body { font-family: Arial, sans-serif; margin: 0; background: #f6f8fb; color: #16202a; }
        main { max-width: 720px; margin: 12vh auto; padding: 32px; background: #fff; border: 1px solid #d7dde5; border-radius: 8px; }
        h1 { margin-top: 0; color: #0b5cab; }
        code { background: #edf2f7; padding: 2px 6px; border-radius: 4px; }
      </style>
    </head>
    <body>
      <main>
        <h1>AWS Web App is running</h1>
        <p>This Nginx page was provisioned by Terraform user_data.</p>
        <p>Architecture: <code>VPC + EC2 + RDS MySQL + S3</code></p>
      </main>
    </body>
    </html>
    HTML
    systemctl start nginx
  EOF

  tags = {
    Name = "${local.name_prefix}-web"
  }
}
