# TODO 3: output the address of your API, so you (and the smoke test) can call it.
#   output "app_url" {
#     value = "http://localhost:${var.host_port}"
#   }

output "network" {
  value = docker_network.lab.name
}

output "app_url" {
  value = "http://localhost:${var.host_port}"
}
