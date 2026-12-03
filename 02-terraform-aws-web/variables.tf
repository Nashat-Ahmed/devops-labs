variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-central-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH to the instance. Set this to your own IP, for example 203.0.113.10/32"
  type        = string
  default     = "127.0.0.1/32"
}
