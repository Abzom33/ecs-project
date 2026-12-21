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


variable "domain_name" {
  type = string
}



variable "ecr-repo" {
  type = string

}

variable "ecs-cluster" {
  type = string

}

variable "ecs-service" {
  type = string

}

variable "ecs-task_definition" {
  type = string

}

variable "image" {
  type      = string
  sensitive = true
}

variable "lb_name" {
  type = string

}