variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "server_count" {
  description = "Number of EC2 servers"
  type        = number
  default     = 2

  validation {
    condition     = var.server_count >= 2 && var.server_count <= 2
    error_message = "This lab requires exactly two EC2 servers."
  }
}

variable "my_ip" {
  description = "Your public IP address in CIDR format"
  type        = string
}
