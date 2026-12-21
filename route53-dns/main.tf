locals {
  lookup_controller = var.controller_public_ip == "" || var.enable_controller_eip

  controller_ip = (
    var.enable_controller_eip
    ? aws_eip.controller[0].public_ip
    : (var.controller_public_ip != "" ? var.controller_public_ip : data.aws_instance.controller[0].public_ip)
  )

  k8s_fqdn = "${var.k8s_subdomain}.${var.domain_name}"
}

data "aws_instance" "controller" {
  count = local.lookup_controller ? 1 : 0

  filter {
    name   = "tag:Name"
    values = [var.controller_tag_name]
  }

  filter {
    name   = "instance-state-name"
    values = var.enable_controller_eip ? ["running", "stopped"] : ["running"]
  }
}

resource "aws_eip" "controller" {
  count  = var.enable_controller_eip ? 1 : 0
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-controller-eip"
  }
}

resource "aws_eip_association" "controller" {
  count         = var.enable_controller_eip ? 1 : 0
  instance_id   = data.aws_instance.controller[0].id
  allocation_id = aws_eip.controller[0].id
}

resource "aws_route53_zone" "main" {
  name    = var.domain_name
  comment = "Public Hosted Zone for ${var.project_name} RKE2 cluster"
}

resource "aws_route53_record" "k8s_a" {
  zone_id = aws_route53_zone.main.zone_id
  name    = local.k8s_fqdn
  type    = "A"
  ttl     = var.record_ttl
  records = [local.controller_ip]

  lifecycle {
    precondition {
      condition     = local.controller_ip != ""
      error_message = "Không lấy được Public IP của EC2 Controller. Hãy đảm bảo Controller đang running, truyền var.controller_public_ip hoặc bật var.enable_controller_eip = true."
    }
  }
}

resource "aws_route53_record" "service_cnames" {
  for_each = toset(var.cname_subdomains)

  zone_id = aws_route53_zone.main.zone_id
  name    = "${each.key}.${var.domain_name}"
  type    = "CNAME"
  ttl     = var.record_ttl
  records = [aws_route53_record.k8s_a.fqdn]
}
