variable "vpc_id" {
  type        = string
  default     = "vpc-0c1f42664147bba12"
  description = "(Optional) The VPC ID. It is required if \"create_load_balancer\" is \"true\"."
}


variable "public_subnet_ids" {
  type        = list(string)
  default     = ["subnet-0fb2e52ada54337e4", "subnet-074dbe5d2c8d609f9"]
  description = "(Optional) A list of Public Subnet IDs. It is required if \"create_load_balancer\" is \"true\"."
}
