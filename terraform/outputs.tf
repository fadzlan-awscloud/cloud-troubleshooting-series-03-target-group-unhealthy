####################################
# Outputs
####################################

output "alb_dns_name" {
  value = aws_lb.web_alb.dns_name
}

output "instance_public_ip" {
  value = aws_instance.web.public_ip
}

output "instance_id" {
  value = aws_instance.web.id
}