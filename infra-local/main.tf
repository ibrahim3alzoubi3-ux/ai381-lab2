# Lab 4, local path: your Lab 3 service, described as code, running on your own Docker.
# The network is done for you as a worked example. Fill in every TODO,
# then run: terraform fmt, terraform validate, terraform plan.
# Provider docs: https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs

locals {
  # Every resource gets these labels (course rule: owner, course and lab on everything).
  labels = {
    owner  = var.owner
    course = "AI381"
    lab    = "lab4"
  }
}

# Worked example: one resource, named from a variable, labelled.
resource "docker_network" "lab" {
  name = "net-${var.prefix}"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# TODO 1: the image of your API (your Lab 3 image in GHCR, a public package).
#   resource "docker_image" "api" { ... }
#   Hints: name = "${var.image}:${var.image_tag}", keep_locally = true

# TODO 2: the container that runs it.
#   resource "docker_container" "api" { ... }
#   Must have:
#     - name = "api-${var.prefix}", image = docker_image.api.image_id
#     - restart = "unless-stopped", memory = var.memory_mb, memory_swap = var.memory_mb (no extra swap)
#     - ports { internal = var.container_port, external = var.host_port }
#     - networks_advanced { name = docker_network.lab.name }
#     - a healthcheck that calls the health path, for example
#         test = ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:${var.container_port}${var.health_path}')"]
#     - the three labels, with the same dynamic "labels" block as the network

# TODO 1: Pull the Lab 3 Docker image
resource "docker_image" "api" {
  name         = "${var.image}:${var.image_tag}"
  keep_locally = true
}

# TODO 2: Run the API container
resource "docker_container" "api" {
  name    = "api-${var.prefix}"
  image   = docker_image.api.image_id
  restart = "unless-stopped"

  memory      = var.memory_mb
  memory_swap = var.memory_mb

  ports {
    internal = var.container_port
    external = var.host_port
  }

  networks_advanced {
    name = docker_network.lab.name
  }

  healthcheck {
    start_period = "10s"
    test = [
      "CMD",
      "python",
      "-c",
      "import urllib.request; urllib.request.urlopen('http://localhost:${var.container_port}${var.health_path}')"
    ]
    interval = "30s"
    timeout  = "10s"
    retries  = 3
  }

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}
