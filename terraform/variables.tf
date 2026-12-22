variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "docker_image" {
  type    = string
  default = "bansal90/dishvision:v3"
}

variable "groq_api_key" {
  type      = string
  sensitive = true
}
