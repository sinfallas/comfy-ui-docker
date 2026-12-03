# unofficial comfy-ui docker image

 [![Descargas de Docker](https://img.shields.io/docker/pulls/sinfallas/comfyui?style=flat&logo=docker&color=blue)](https://hub.docker.com/r/sinfallas/comfyui)

The TAG corresponds to the release version of comfy-ui and the GPU (nvidia,amd,intel)

To run use the **docker-compose.yml** file

Get this image on:
* https://hub.docker.com/r/sinfallas/comfyui

ComfyUI git:
* https://github.com/comfyanonymous/ComfyUI

## Build (parallel via Docker Buildx Bake)

```bash
# Build and push all 6 GPU variants in parallel
./build.sh

# Build a specific variant or group locally without pushing
PUSH=false ./build.sh nvidia --load
PUSH=false ./build.sh amd-all
```
