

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

variable "target_group_arn" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "ecs_security_group_id" {
  type = string
}
