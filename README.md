# Study Planner with Terraform and Docker

**Option 6 — Automated release verification.** The Study Planner API turns a time budget into 25-minute study sessions. Terraform creates two containers on the `study-planner-net` bridge network. The API runs in `study-planner`. A second container, `study-planner-checks`, calls the API at `http://study-planner:8080` and checks that the deployed Git revision and responses are correct. This test can catch a stale build or a broken calculation before release.

## Deploy

Start Docker Desktop or Docker Engine. With Git and Terraform 1.5 or later in the 1.x series installed, run these commands from the repository root in one terminal.

```sh
terraform version
docker version
docker ps

export DOCKER_HOST="$(docker context inspect --format '{{.Endpoints.docker.Host}}')"
revision=$(git rev-parse HEAD)
docker build --build-arg "APP_REVISION=$revision" -t study-planner:local .
export TF_VAR_image_id="$(docker image inspect --format '{{.Id}}' study-planner:local)"

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Verify

```sh
docker ps
docker network inspect study-planner-net
docker inspect --format '{{range .Mounts}}{{.Type}} {{.Destination}} read_write={{.RW}}{{end}}' study-planner-checks
./test.sh "$revision"
terraform plan
```

The checker runs `scripts/verify.py` from a read-only bind mount at `/checks/verify.py`. A passing test matches the revision reported by `/health`, confirms that 70 minutes yields two sessions with 20 minutes left, and checks that zero minutes returns HTTP 400. The second plan should report `No changes`.

## Clean up

After saving the verification output, run the following command and enter `yes`. Terraform should destroy both containers and the network.

```sh
terraform destroy
```
