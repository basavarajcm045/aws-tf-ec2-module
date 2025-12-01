# modules/iam/main.tf - IAM roles and policies for EC2

#========== EC2 IAM ROLE ==========

resource "aws_iam_role" "ec2" {
  name_prefix = "${var.project_name}-ec2-role-"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-ec2-role-${var.environment}"
    }
  )
}

#========== EC2 INSTANCE PROFILE ==========

resource "aws_iam_instance_profile" "ec2" {
  name_prefix = "${var.project_name}-ec2-profile-"
  role        = aws_iam_role.ec2.name
}

#========== S3 ACCESS POLICY ==========

resource "aws_iam_role_policy" "s3_access" {
  count  = length(var.s3_bucket_arns) > 0 ? 1 : 0
  name   = "${var.project_name}-s3-access-policy"
  role   = aws_iam_role.ec2.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3BucketAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = concat(
          var.s3_bucket_arns,
          [for arn in var.s3_bucket_arns : "${arn}/*"]
        )
      },
      {
        Sid    = "S3ListAllBuckets"
        Effect = "Allow"
        Action = "s3:ListAllMyBuckets"
        Resource = "*"
      }
    ]
  })
}

#========== CLOUDWATCH LOGS POLICY ==========

resource "aws_iam_role_policy" "cloudwatch_logs" {
  count  = var.cloudwatch_logs_enabled ? 1 : 0
  name   = "${var.project_name}-cloudwatch-logs-policy"
  role   = aws_iam_role.ec2.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CreateLogGroup"
        Effect = "Allow"
        Action = "logs:CreateLogGroup"
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Sid    = "CreateLogStream"
        Effect = "Allow"
        Action = "logs:CreateLogStream"
        Resource = "arn:aws:logs:*:*:log-group:/aws/ec2/*"
      },
      {
        Sid    = "PutLogEvents"
        Effect = "Allow"
        Action = "logs:PutLogEvents"
        Resource = "arn:aws:logs:*:*:log-group:/aws/ec2/*:*"
      }
    ]
  })
}

#========== CLOUDWATCH METRICS POLICY ==========

resource "aws_iam_role_policy" "cloudwatch_metrics" {
  count  = var.cloudwatch_logs_enabled ? 1 : 0
  name   = "${var.project_name}-cloudwatch-metrics-policy"
  role   = aws_iam_role.ec2.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "PutMetricData"
        Effect = "Allow"
        Action = "cloudwatch:PutMetricData"
        Resource = "*"
      }
    ]
  })
}

#========== SSM SESSION MANAGER POLICY ==========

resource "aws_iam_role_policy_attachment" "ssm" {
  count      = var.ssm_enabled ? 1 : 0
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

#========== ADDITIONAL POLICIES ==========

resource "aws_iam_role_policy_attachment" "additional" {
  count      = length(var.additional_policies)
  role       = aws_iam_role.ec2.name
  policy_arn = var.additional_policies[count.index]
}

#========== IAM USER FOR PROGRAMMATIC ACCESS ==========

resource "aws_iam_user" "ec2_user" {
  count = var.create_iam_user ? 1 : 0
  name  = "${var.project_name}-ec2-user-${var.environment}"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-ec2-user-${var.environment}"
    }
  )
}

#========== IAM USER POLICY ==========

resource "aws_iam_user_policy" "ec2_user_policy" {
  count  = var.create_iam_user ? 1 : 0
  name   = "${var.project_name}-ec2-user-policy"
  user   = aws_iam_user.ec2_user[0].name
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3FullAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:ListAllMyBuckets"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:ListMetrics"
        ]
        Resource = "*"
      }
    ]
  })
}

#========== IAM USER ACCESS KEYS ==========

resource "aws_iam_access_key" "ec2_user" {
  count = var.create_iam_user ? 1 : 0
  user  = aws_iam_user.ec2_user[0].name
}

#========== STORE CREDENTIALS IN SECRETS MANAGER ==========

resource "aws_secretsmanager_secret" "ec2_user_credentials" {
  count                   = var.create_iam_user ? 1 : 0
  name_prefix             = "${var.project_name}-ec2-user-credentials-"
  recovery_window_in_days = 7

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-ec2-user-credentials-${var.environment}"
    }
  )
}

resource "aws_secretsmanager_secret_version" "ec2_user_credentials" {
  count           = var.create_iam_user ? 1 : 0
  secret_id       = aws_secretsmanager_secret.ec2_user_credentials[0].id
  secret_string   = jsonencode({
    username          = aws_iam_user.ec2_user[0].name
    access_key_id     = aws_iam_access_key.ec2_user[0].id
    secret_access_key = aws_iam_access_key.ec2_user[0].secret
  })
}