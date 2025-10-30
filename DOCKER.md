# Docker

## Build

```bash
docker build --pull --rm -f Dockerfile -t sim_rs_karitas:latest .
```

## Run

```bash
docker run -p 3000:3000 sim_rs_karitas
# or run specific service like: web
docker-compose run web /bin/bash
```

