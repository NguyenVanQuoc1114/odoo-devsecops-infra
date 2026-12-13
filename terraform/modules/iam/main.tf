data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "rke2_node" {
  name               = "${var.project_name}-rke2-node-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "${var.project_name}-rke2-node-role"
    Role = "rke2-node"
  }
}

# Cho phép RKE2 nodes pull Docker image từ AWS ECR
resource "aws_iam_role_policy_attachment" "rke2_ecr_readonly" {
  role       = aws_iam_role.rke2_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Cho phép quản lý qua AWS Systems Manager (Session Manager)
resource "aws_iam_role_policy_attachment" "rke2_ssm" {
  role       = aws_iam_role.rke2_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Cho phép Velero đọc/ghi S3 Bucket & tạo EBS snapshot (nếu cần)
data "aws_iam_policy_document" "velero_backup" {
  statement {
    sid    = "VeleroS3Objects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:DeleteObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts",
    ]
    resources = ["${var.velero_bucket_arn}/*"]
  }

  statement {
    sid       = "VeleroS3Bucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [var.velero_bucket_arn]
  }

  statement {
    sid    = "VeleroEC2Snapshots"
    effect = "Allow"
    actions = [
      "ec2:DescribeVolumes",
      "ec2:DescribeSnapshots",
      "ec2:CreateTags",
      "ec2:CreateVolume",
      "ec2:CreateSnapshot",
      "ec2:DeleteSnapshot",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "velero_backup" {
  name   = "${var.project_name}-velero-backup-policy"
  role   = aws_iam_role.rke2_node.id
  policy = data.aws_iam_policy_document.velero_backup.json
}

resource "aws_iam_instance_profile" "rke2_node" {
  name = "${var.project_name}-rke2-node-profile"
  role = aws_iam_role.rke2_node.name
}
