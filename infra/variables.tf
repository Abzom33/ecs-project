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
  type    = string
  default = "www.abdinasiromar.org"
}



variable "ecr-repo" {
  type    = string
  default = "upime-ecs"
}

variable "ecs-cluster" {
  type    = string
  default = "uptime-cluster-ecs"
}

variable "ecs-service" {
  type    = string
  default = "uptime"
}

variable "ecs-task_definition" {
  type    = string
  default = "app"
}

variable "image_tag" {
  description = "Tag of the image in the ECR repo to deploy"
  type        = string
  default     = "latest"
}

variable "lb_name" {
  type    = string
  default = "lb-uptime"
}
