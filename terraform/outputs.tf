# output "app_url" {
#   value = "http://${aws_instance.dishvision.public_ip}"
# }
output "app_url" {
  value = "http://${aws_eip.dishvision.public_ip}"
}
