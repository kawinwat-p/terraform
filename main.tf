terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "npipe:////./pipe/docker_engine" 
}

# Redis container
resource "docker_container" "redis" {
  name  = "redis"
  image = docker_image.redis.name
  networks_advanced {
    name = docker_network.app_network.name
  }
  ports {
    internal = 6379
    external = 6379
  }
}

resource "docker_image" "redis" {
  name = "redis:latest"
}

# Todo container
resource "docker_container" "todo" {
  name  = "todo-service"
  image = docker_image.todo.name
  ports {
    internal = 8000
    external = 8000
  }
  env = [
    "REDIS_HOST=redis",
    "REDIS_PORT=6379",
    "NOTIFICATION_HOST=todo-notification",
    "NOTIFICATION_PORT=9000",
  ]
  networks_advanced {
    name = docker_network.app_network.name
  }
  depends_on = [docker_container.redis]
}

resource "docker_image" "todo" {
  name         = "todo-service"
  keep_locally = true

  build {
    context = "L:/CEDT-Y3/software_defined_system/activity5/todo"
  }
}

resource "docker_image" "notification" {
  name         = "todo-notification:1.0"
  keep_locally = true
  build {
    context = "L:/CEDT-Y3/software_defined_system/activity5/todo-notification"
  }
}

resource "docker_container" "notification" {
  name  = "todo-notification"
  image = docker_image.notification.image_id

  networks_advanced {
    name = docker_network.app_network.name
  }

  ports {
    internal = 9000
    external = 9000
  }
}
# Network for communication
resource "docker_network" "app_network" {
  name = "app_network"
}
