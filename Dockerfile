# syntax=docker/dockerfile:1
FROM nvidia/cuda:12.8.0-devel-ubuntu22.04

SHELL ["/bin/bash", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

ENV VENV_PATH="/opt/venv"
ENV PATH="/root/.local/bin:${VENV_PATH}/bin:${PATH}"

RUN apt-get update && \
    apt-get install -y curl && \
    rm -rf /var/lib/apt/lists/* && \
    curl -LsSf https://astral.sh/uv/install.sh | sh

RUN uv venv $VENV_PATH --python 3.12 --seed && \
    uv pip install --pre vllm==0.10.1+gptoss \
    --extra-index-url https://wheels.vllm.ai/gpt-oss/ \
    --extra-index-url https://download.pytorch.org/whl/nightly/cu128 \
    --index-strategy unsafe-best-match

ENV TORCH_CUDA_ARCH_LIST=10.0
ENV VLLM_USE_TRTLLM_ATTENTION=1
ENV VLLM_USE_TRTLLM_DECODE_ATTENTION=1
ENV VLLM_USE_TRTLLM_CONTEXT_ATTENTION=1
ENV VLLM_USE_FLASHINFER_MXFP4_BF16_MOE=1

EXPOSE 8000
WORKDIR /app
CMD ["vllm", "serve", "openai/gpt-oss-20b", "--async-scheduling"]
