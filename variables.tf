variable "project_name" {
  description = "Name of the infrastructure project"
  type        = string
  default     = "Production-Network-Terraform"


}

variable "vpc_cidr" {
  description = "Cidr block for the VPC"
  type        = string
  default     = "10.20.0.0/16"


}

variable "availability_zones" {
  description = "Availability zones for the architecture"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]

}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]

}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]

}



