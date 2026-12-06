# Study Planner infrastructure assignment

**Option 6 · Automated release verification for the Study Planner API**

This assignment starts with the final project's `app.py`, `Dockerfile`, `.dockerignore`, `main.tf`, and `scripts/verify.py`. The API converts a time budget into 25-minute study sessions. Both projects build the same image and pass its image ID to Terraform. [Study Planner final project](https://github.com/NewHash48/ci-cd-study-planner)

The assignment adds `validation.tf` and `test.sh`. Terraform creates one bridge network, `study-planner-net`, and two containers from the built image. `study-planner` serves the API. The second container, `study-planner-checks`, runs the final project's verifier from a read-only bind mount. It calls `http://study-planner:8080` through Docker DNS. A release engineer can use this test to detect a stale build or an incorrect API response before releasing it.

## Deploy

Start Docker Desktop or Docker Engine. Install Git and Terraform 1.5 or newer in the 1.x series. Run the following from this repository in one terminal. Use a Docker engine where the repository is available for bind mounting.

```sh
export DOCKER_HOST="$(docker context inspect --format '{{.Endpoints.docker.Host}}')"
terraform version
docker version
docker ps
revision=$(git rev-parse HEAD 2>/dev/null || echo local)
docker build --build-arg "APP_REVISION=$revision" -t study-planner:local .
export TF_VAR_image_id="$(docker image inspect --format '{{.Id}}' study-planner:local)"

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Test and collect evidence

```sh
docker ps
docker network inspect study-planner-net
docker inspect --format '{{range .Mounts}}{{.Type}} {{.Destination}} read_write={{.RW}}{{end}}' study-planner-checks
./test.sh "$revision"
echo "Test exit code: $?"
terraform plan
```

The mount should show `/checks/verify.py` and `read_write=false`. The test checks the deployed revision, confirms that 70 minutes gives two full sessions and 20 minutes left, and checks that zero minutes returns HTTP 400. A successful test exits 0. The second plan should report `No changes`.

## Clean up

Save the test and plan output. In the same terminal run `terraform destroy`, confirm with `yes`, and save the destroy summary. Submit your assignment repository URL and the verification output in Canvas.
