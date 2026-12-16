FROM runpod/pytorch:2.8.0-py3.11-cuda12.8.1-cudnn-devel-ubuntu22.04
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    H3_PROFILE=5090 \
    COMFY_DIR=/workspace/ComfyUI
RUN apt-get update && apt-get install -y --no-install-recommends \
      ffmpeg git ca-certificates curl && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /workspace/ComfyUI && cd /workspace/ComfyUI \
 && git init -q . \
 && git remote add origin https://github.com/comfyanonymous/ComfyUI \
 && git fetch -q --depth 1 origin 30764800f2e3f7459de852f2e9230c7beae1b386 \
 && git checkout -q FETCH_HEAD \
 && pip install --break-system-packages --no-cache-dir \
      --index-url https://mirrors.cloud.tencent.com/pypi/simple \
      -r requirements.txt
RUN pip install --break-system-packages --no-cache-dir --upgrade \
      torch==2.11.0+cu130 torchvision==0.26.0+cu130 torchaudio==2.11.0+cu130 \
      --index-url https://download.pytorch.org/whl/cu130 \
      --extra-index-url https://mirrors.cloud.tencent.com/pypi/simple
RUN pip install --break-system-packages --no-cache-dir --no-deps \
      --index-url https://mirrors.cloud.tencent.com/pypi/simple voxcpm==2.0.3 \
 || pip install --break-system-packages --no-cache-dir --no-deps \
      --index-url https://pypi.org/simple voxcpm==2.0.3
RUN pip install --break-system-packages --no-cache-dir \
      --index-url https://mirrors.cloud.tencent.com/pypi/simple \
      --upgrade-strategy only-if-needed \
      einops 'pydantic>=2' safetensors soundfile librosa tqdm pyyaml \
      huggingface_hub transformers inflect regex wetext \
 || pip install --break-system-packages --no-cache-dir \
      --index-url https://pypi.org/simple --upgrade-strategy only-if-needed \
      einops 'pydantic>=2' safetensors soundfile librosa tqdm pyyaml \
      huggingface_hub transformers inflect regex wetext
RUN python3 -c "import torch, torchvision, torchaudio; assert torch.__version__.startswith('2.11.0') and torch.version.cuda.startswith('13'), (torch.__version__, torch.version.cuda); import voxcpm, soundfile, librosa, einops, transformers, huggingface_hub; print('DEPS_OK', torch.__version__, torch.version.cuda)"
RUN python3 -c "from huggingface_hub import snapshot_download; snapshot_download('openbmb/VoxCPM2')"
RUN mkdir -p /workspace/ComfyUI/models/diffusion_models \
      /workspace/ComfyUI/models/text_encoders \
      /workspace/ComfyUI/models/vae \
      /workspace/ComfyUI/models/loras \
      /workspace/ComfyUI/models/checkpoints
WORKDIR /workspace
CMD ["sleep", "infinity"]
