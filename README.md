# GPT-OSS on vLLM (CUDA 12.8)

[](https://opensource.org/licenses/MIT)

This repository contains the `Dockerfile` and build context for creating a high-performance container to run the `openai/gpt-oss` models using the [vLLM](https://github.com/vllm-project/vllm) inference server.

The resulting image is optimized for high-throughput inference on modern NVIDIA GPUs, particularly the Blackwell architecture.

-----

## \#\# Key Features

  * **Base Image**: Built on the official `nvidia/cuda:12.8.0-devel-ubuntu22.04` image.
  * **Optimized for B200**: Pre-configured for the NVIDIA Blackwell architecture with `TORCH_CUDA_ARCH_LIST=10.0`.
  * **High-Performance Kernels**: Enabled with TensorRT-LLM and FlashInfer attention kernels for maximum throughput and efficiency.
  * **Modern Tooling**: Uses the `uv` package manager for a fast and lean Python environment.

-----

## \#\# Getting Started

These instructions will help you build the Docker image from the source and run it on your local machine.

### \#\#\# Prerequisites

  * A container engine like **Podman** or **Docker**.
  * An **NVIDIA GPU** with the appropriate drivers installed.
  * **Git** to clone the repository.

-----

## \#\# Building the Image

1.  **Clone the repository:**

    ```bash
    git clone https://github.com/ishgamzu/gpt-oss-vllm.git
    cd gpt-oss-vllm
    ```

2.  **Build the Docker image:**

    The packages used in this `Dockerfile` are optimized for the `amd64` architecture. Use the following command to build the image:

    ```bash
    podman build -t gpt-oss-vllm .
    ```

-----

## \#\# Usage

Once the image is built, you can run the inference server using the following commands.

### \#\#\# Basic Usage (gpt-oss-20b)

This command starts the server with the default `openai/gpt-oss-20b` model. It requires GPU access and maps port `8000` for the API.

```bash
podman run --rm -it --gpus all -p 8000:8000 gpt-oss-vllm
```

### \#\#\# Running the 120B Model

To run the larger `gpt-oss-120b` model, you override the default command arguments:

```bash
podman run --rm -it --gpus all -p 8000:8000 gpt-oss-vllm \
  vllm serve openai/gpt-oss-120b --async-scheduling
```

### \#\#\# Tensor Parallelism (Multi-GPU)

For very large models on multiple GPUs, use the `--tensor-parallel-size` flag. This example uses 4 GPUs:

```bash
podman run --rm -it --gpus all -p 8000:8000 gpt-oss-vllm \
  vllm serve openai/gpt-oss-120b --tensor-parallel-size 4 --async-scheduling
```

-----

## \#\# API Access

Once the server is running, you can interact with it via its OpenAI-compatible API endpoints. The server is available at `http://localhost:8000`.

For example, you can use `curl` to list the available models:

```bash
curl http://localhost:8000/v1/models
```

-----

## \#\# License

This project is licensed under the MIT License - see the `LICENSE` file for details.
