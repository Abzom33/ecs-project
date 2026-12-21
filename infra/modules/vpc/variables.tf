variable "availability_zone" {

  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]

}

locals {
  domain = "vpc"
}

variable "cidr_ipv4" {
  type      = string
  sensitive = true
}


