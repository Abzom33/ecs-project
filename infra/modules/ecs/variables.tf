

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

variable "image" {
  type      = string
  sensitive = true
}

variable "target_group_arn" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "ecs_security_group_id" {
  type = string
}
