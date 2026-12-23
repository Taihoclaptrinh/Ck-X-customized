# Docker Speed Run - Core Concepts: Solutions

## Question 1: Create and tag a Docker image

**Task**: Create a Docker image named `docker-speedrun:v1` using the provided Dockerfile and tag it as `docker-speedrun:latest`.

**Solution**:
```bash
# Navigate to the directory containing the Dockerfile
cd /tmp/exam/q1

# Build the image with the tag docker-speedrun:v1
docker build -t docker-speedrun:v1 .

# Tag the image as docker-speedrun:latest
docker tag docker-speedrun:v1 docker-speedrun:latest

# Verify the images exist
docker images | grep docker-speedrun
```

## Question 2: Run a container with specific parameters

**Task**: Run a container using nginx:alpine with specific parameters.

**Solution**:
```bash
docker run -d --name web-server -p 8080:80 -e NGINX_HOST=localhost nginx:alpine

# Verify the container is running
docker ps | grep web-server

# Verify environment variable
docker exec web-server env | grep NGINX_HOST
```

## Question 3: Create and use a Docker volume

**Task**: Create a Docker volume and use it in a container to persist data.

**Solution**:
```bash
# Create the volume
docker volume create data-volume

# Run a container that mounts the volume and creates a file
docker run --name volume-test -v data-volume:/app/data alpine:latest sh -c "mkdir -p /app/data && echo 'Docker volumes test' > /app/data/test.txt"

# Verify the data was persisted
docker run --rm -v data-volume:/app/data alpine:latest cat /app/data/test.txt
```

## Question 4: Create a multi-stage Dockerfile

**Task**: Create a multi-stage Dockerfile to build a Go application with a minimal final image.

**Solution**:
```
FROM golang:1.17-alpine AS builder
WORKDIR /app
COPY main.go .
RUN CGO_ENABLED=0 go build -o app main.go

FROM alpine:latest
WORKDIR /root/
COPY --from=builder /app/app .
ENTRYPOINT ["./app"]
```

Build command:
```bash
cd /tmp/exam/q4
docker build -t multi-stage:latest .
```

## Question 5 — Validate a staged Docker configuration

```bash
echo '{"exec-opts":["native.cgroupdriver=systemd"]}' > /tmp/exam/q5/daemon.json
dockerd --validate --config-file=/tmp/exam/q5/daemon.json
```

## Question 6: Configure container logging

**Task**: Run a container with specific logging configuration.

**Solution**:
```bash
docker run -d --name logging-test \
  --log-driver json-file \
  --log-opt max-size=10m \
  --log-opt max-file=3 \
  nginx:alpine

# Verify logging configuration
docker inspect logging-test --format '{{.HostConfig.LogConfig}}'
```

## Question 7: Create a custom network and use container DNS

**Task**: Create a custom bridge network and test container DNS resolution.

**Solution**:
```bash
# Create the custom network
docker network create --subnet=172.18.0.0/16 app-network

# Run the first container in detached mode
docker run -d --name app1 --network app-network alpine sleep 3600

# Run the second container to ping the first one
docker run --name app2 --network app-network alpine ping -c 3 app1

# Verify the containers used the correct network
docker network inspect app-network
```

## Question 8: Implement Docker healthchecks

**Task**: Create a Dockerfile with healthcheck for a web application.

**Solution**:
```
FROM nginx:alpine

# Install curl for the healthcheck
RUN apk add --no-cache curl

# Configure the healthcheck
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:80/ || exit 1

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

Build and run command:
```bash
cd /tmp/exam/q8
docker build -t healthy-app:lab .
docker run -d --name healthy-app healthy-app:lab

# Check health status
docker inspect --format='{{.State.Health.Status}}' healthy-app
```

## Question 9: Work with OCI image manifests

**Task**: Pull and analyze an image manifest.

**Solution**:
```bash
# Pull the image
docker pull nginx:1.21.0

# Get the image manifest and save to file
mkdir -p /tmp/exam/q9
docker manifest inspect nginx:1.21.0 > /tmp/exam/q9/manifest.json

# Extract platforms information
jq -r '.manifests[].platform | "os=\(.os) architecture=\(.architecture)"' /tmp/exam/q9/manifest.json > /tmp/exam/q9/platforms.txt
```

## Question 10: Set container resource limits

**Task**: Run a container with CPU and memory limits.

**Solution**:
```bash
if docker image inspect progrium/stress:latest >/dev/null 2>&1; then
  set -- progrium/stress:latest
elif docker image inspect polinux/stress:latest >/dev/null 2>&1; then
  set -- polinux/stress:latest stress
else
  set -- stress:latest
fi
docker run -d --name limited-resources \
  --cpus=0.5 \
  --memory=256m \
  "$@" --cpu 1

# Verify the limits
docker inspect limited-resources --format '{{.HostConfig.NanoCpus}}'
docker inspect limited-resources --format '{{.HostConfig.Memory}}'
```

## Question 11: Create a Docker Compose configuration

**Task**: Create a Docker Compose file for a web and database application.

**Solution**:
```yaml
version: '3'

services:
  web:
    image: nginx:alpine
    ports:
      - "8081:80"
    networks:
      - app-network
    depends_on:
      - db

  db:
    image: postgres:13
    environment:
      - POSTGRES_USER=dbuser
      - POSTGRES_PASSWORD=dbpassword
      - POSTGRES_DB=myapp
    volumes:
      - db-data:/var/lib/postgresql/data
    networks:
      - app-network

networks:
  app-network:
    driver: bridge

volumes:
  db-data:
```

Start services:
```bash
cd /tmp/exam/q11
docker-compose up -d
```

## Question 12: Analyze a Docker image

**Task**: Analyze and report on an existing Docker image.

**Solution**:
```bash
mkdir -p /tmp/exam/q12

# Inspect the locally built lab image
docker history --no-trunc webapp:latest

# Analyze the image and create the report
cat > /tmp/exam/q12/image-report.txt << EOF
Base Image: node:14-alpine (lab Dockerfile, confirm against the available history)
Number of Layers: $(docker image inspect webapp:latest --format '{{len .RootFS.Layers}}')
Exposed Ports: $(docker inspect webapp:latest --format '{{.Config.ExposedPorts}}')
Environment Variables: $(docker inspect webapp:latest --format '{{.Config.Env}}')
Entrypoint: $(docker inspect webapp:latest --format '{{.Config.Entrypoint}}')
EOF
```

## Question 13: Troubleshoot a container

**Task**: Fix an issue with a broken container.

**Solution**:
```bash
mkdir -p /tmp/exam/q13

# Check container logs
docker logs broken-container > /tmp/exam/q13/container-logs.txt

docker ps -a --filter name=broken-container
echo '{"config":"fixed"}' > /tmp/exam/q13/config.json
docker cp /tmp/exam/q13/config.json broken-container:/app/config.json
docker start broken-container
docker exec broken-container cat /app/config.json

# Document the diagnosis
cat > /tmp/exam/q13/diagnosis.txt << EOF
Issue: The container was missing a required configuration file at /app/config.json
Symptoms: Container was failing to start properly due to missing configuration
Solution: Created the missing config.json file with basic configuration
EOF
```

## Question 14: Create a Docker container with non-root user

**Task**: Create a Dockerfile that runs as a non-root user for improved security.

**Solution**:
```
FROM python:3.9-slim

# Create a non-root user
RUN useradd -u 1001 -m appuser

# Set the working directory
WORKDIR /app

# Copy the application code
COPY app.py .

# Change ownership to the non-root user
RUN chown -R appuser:appuser /app

# Switch to the non-root user
USER appuser

# Set the entrypoint
ENTRYPOINT ["python", "app.py"]
```

Build and run:
```bash
cd /tmp/exam/q14
docker build -t secure-app:lab .
docker run -d --name secure-app secure-app:lab

# Verify the user
docker exec secure-app whoami
```

## Question 15: Optimize a Dockerfile

Tách bước cài package khỏi bước copy src để sửa code không làm mất cache của dependencies.

```bash
cd /tmp/exam/q15
cat >.dockerignore <<'EOF'
node_modules
tests
logs
.git
EOF
cat >Dockerfile <<'EOF'
FROM node:22-alpine
WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev
COPY src ./src
ENV NODE_ENV=production
EXPOSE 3000
CMD ["node","src/index.js"]
EOF
docker build -t optimized-app:latest .
```

## Question 16: Docker Content Trust

Bài mô phỏng chỉ lưu quy trình. Registry đơn lẻ không có dịch vụ Notary để xác minh chữ ký DCT.

```bash
cat >/tmp/exam/q16/dct-commands.sh <<'EOF'
#!/bin/bash
export DOCKER_CONTENT_TRUST=1
: "${DOCKER_CONTENT_TRUST_REPOSITORY_PASSPHRASE:?Missing environment variable}"
docker pull docker.io/library/alpine:latest
docker build -t localhost:5000/secure-app:latest /tmp/exam/q16/secure-app
docker push localhost:5000/secure-app:latest
EOF
bash -n /tmp/exam/q16/dct-commands.sh
```
