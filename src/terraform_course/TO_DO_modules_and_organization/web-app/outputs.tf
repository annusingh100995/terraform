output "web_app_1_url" {
  value = "http://${module.web_app_1.load_balancer_dns_name}"
}

output "web_app_2_url" {
  value = "http://${module.web_app_2.load_balancer_dns_name}"
}

