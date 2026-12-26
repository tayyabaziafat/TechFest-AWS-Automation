output "server_public_ips" {
  description = "Public IP addresses of EC2 servers"
  value       = aws_instance.web_server[*].public_ip
}

output "server_private_ips" {
  description = "Private IP addresses of EC2 servers"
  value       = aws_instance.web_server[*].private_ip
}

output "server_ids" {
  description = "EC2 instance IDs"
  value       = aws_instance.web_server[*].id
}
output "load_balancer_dns" {
  description = "Public DNS of TechFest Load Balancer"
  value       = aws_lb.techfest_alb.dns_name
}

output "load_balancer_url" {
  description = "TechFest website URL"
  value       = "http://${aws_lb.techfest_alb.dns_name}"
}
