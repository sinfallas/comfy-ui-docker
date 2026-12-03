variable "REPO" {
  default = "sinfallas/comfyui"
}

variable "VERSION" {
  default = "0.46.0"
}

variable "COMFYUI_REF" {
  default = ""
}

variable "BUILD_DATE" {
  default = ""
}

variable "BASE_IMAGE" {
  default = "sinfallas/base-python-uv:3.13"
}

group "default" {
  targets = ["comfyui"]
}

group "amd-all" {
  targets = ["amd", "amd-rdna3", "amd-rdna35", "amd-rdna4"]
}

group "non-amd" {
  targets = ["intel", "nvidia"]
}

target "comfyui" {
  name = variant
  matrix = {
    variant = [
      "amd",
      "amd-rdna3",
      "amd-rdna35",
      "amd-rdna4",
      "intel",
      "nvidia",
    ]
  }
  context    = "."
  dockerfile = "Dockerfile"
  target     = "final"
  args = {
    BASE_IMAGE  = BASE_IMAGE
    VARIANT     = variant
    COMFYUI_REF = COMFYUI_REF != "" ? COMFYUI_REF : "v${VERSION}"
    VERSION     = VERSION
    BUILD_DATE  = BUILD_DATE
  }
  tags = [
    "${REPO}:${VERSION}-${variant}",
  ]
}
