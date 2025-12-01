# modules/ec2/main.tf - EC2 instance module

#========== DATA SOURCE FOR AMI ==========

data "aws_ami" "main" {
  most_recent = true
  owners      = [var.ami_owner]

  filter {
    name   = "name"
    values = [var.ami_filter]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

#========== EC2 INSTANCES ==========

resource "aws_instance" "main" {
  count                    = var.instance_count
  ami                      = data.aws_ami.main.id
  instance_type            = var.instance_type
  key_name                 = var.key_pair_name != "" ? var.key_pair_name : null
  subnet_id                = var.subnet_ids[count.index % length(var.subnet_ids)]
  vpc_security_group_ids   = var.security_group_ids
  iam_instance_profile     = var.iam_instance_profile_name
  associate_public_ip_address = var.associate_public_ip
  monitoring               = var.enable_detailed_monitoring
  user_data                = var.user_data_script != "" ? base64encode(var.user_data_script) : null

  #========== ROOT VOLUME CONFIGURATION ==========
  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    iops                  = var.root_volume_type != "gp2" ? var.root_volume_iops : null
    throughput            = var.root_volume_type == "gp3" ? var.root_volume_throughput : null
    delete_on_termination = true
    encrypted             = true

    tags = {
      Name = "${var.project_name}-root-volume-${count.index + 1}-${var.environment}"
    }
  }

  #========== METADATA OPTIONS ==========
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = var.enable_imdsv2 ? "required" : "optional"
    http_put_response_hop_limit = 1
  }

  #========== CPU OPTIONS ==========
  cpu_options {
    core_count       = null
    threads_per_core = null
  }

  ebs_optimized = var.enable_ebs_optimization

  tags = merge(
    var.tags,
    {
      Name = "${var.instance_name_prefix}-${count.index + 1}"
    }
  )

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    var.iam_instance_profile_arn
  ]
}

#========== ELASTIC IPs (Optional - for public instances) ==========

resource "aws_eip" "main" {
  count    = var.associate_public_ip ? var.instance_count : 0
  domain   = "vpc"
  instance = aws_instance.main[count.index].id

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-eip-${count.index + 1}-${var.environment}"
    }
  )

  depends_on = [aws_instance.main]
}

#========== ADDITIONAL EBS VOLUMES (Optional) ==========

resource "aws_ebs_volume" "app_data" {
  count             = var.instance_count
  availability_zone = aws_instance.main[count.index].availability_zone
  size              = 50
  type              = "gp3"
  encrypted         = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-data-volume-${count.index + 1}-${var.environment}"
    }
  )
}

resource "aws_volume_attachment" "app_data" {
  count           = var.instance_count
  device_name     = "/dev/sdb"
  volume_id       = aws_ebs_volume.app_data[count.index].id
  instance_id     = aws_instance.main[count.index].id
  force_detach    = false
}

#========== NETWORK INTERFACES ==========

# Primary network interface is created automatically with the instance
# This is for reference/output purposes

resource "aws_network_interface_sg_attachment" "main" {
  count                    = var.instance_count
  security_group_id        = var.security_group_ids[0]
  network_interface_id     = aws_instance.main[count.index].primary_network_interface_id
}

#========== CLOUDWATCH ALARMS ==========

resource "aws_cloudwatch_metric_alarm" "cpu_utilization" {
  count               = var.instance_count
  alarm_name          = "${var.project_name}-cpu-alarm-${count.index + 1}-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "Alert when CPU exceeds 80%"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.main[count.index].id
  }
}

resource "aws_cloudwatch_metric_alarm" "status_check" {
  count               = var.instance_count
  alarm_name          = "${var.project_name}-status-check-${count.index + 1}-${var.environment}"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = "60"
  statistic           = "Maximum"
  threshold           = "1"
  alarm_description   = "Alert when instance status check fails"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.main[count.index].id
  }
}

#========== TAGS FOR COST ALLOCATION ==========

locals {
  default_tags = merge(
    var.tags,
    {
      Module      = "EC2"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  )
}