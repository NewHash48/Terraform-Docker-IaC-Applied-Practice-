resource "docker_container" "checker" {
  name    = "study-planner-checks"
  image   = var.image_id
  command = ["sleep", "infinity"]
  env     = ["PLANNER_URL=http://${docker_container.app.name}:8080"]

  networks_advanced {
    name = docker_network.app.name
  }

  volumes {
    host_path      = abspath("${path.module}/scripts/verify.py")
    container_path = "/checks/verify.py"
    read_only      = true
  }
}
