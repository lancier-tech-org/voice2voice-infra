###############################################################################
# Voice2Voice Dockerfile — CUDA 12.1 + Python 3.10 + RVC
# Target: Standard_NC4as_T4_v3 (NVIDIA T4 GPU)
# NOTE: Python 3.10 required — fairseq 0.12.2 incompatible with Python 3.11
###############################################################################

FROM nvidia/cuda:12.1.1-cudnn8-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive

# ─── System Dependencies ────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    software-properties-common && \
    add-apt-repository -y ppa:deadsnakes/ppa && \
    apt-get update && apt-get install -y --no-install-recommends \
    python3.10 \
    python3.10-venv \
    python3.10-dev \
    python3.10-distutils \
    ffmpeg \
    libsndfile1 \
    libsndfile1-dev \
    build-essential \
    g++ \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Use Python 3.10 as default
RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.10 1 && \
    update-alternatives --install /usr/bin/python python /usr/bin/python3.10 1 && \
    curl -sS https://bootstrap.pypa.io/get-pip.py | python3.10

# ─── Working Directory ──────────────────────────────────────────────────────
WORKDIR /app

# ─── Python Dependencies ────────────────────────────────────────────────────
COPY DVC/voice-conversion/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir pip==23.3.2 && \
    pip install --no-cache-dir torch torchaudio --index-url https://download.pytorch.org/whl/cu121 && \
    pip install --no-cache-dir -r requirements.txt

# ─── Copy Application Code ──────────────────────────────────────────────────
COPY DRW/rvc-webui /app/rvc
COPY DVC/voice-conversion /app/voice-conversion

# ─── Fix RVC paths and symlinks ─────────────────────────────────────────────
# rvc_converter.py imports from rvc.modules.vc.modules but actual path is rvc/infer/modules
RUN ln -sf /app/rvc/infer/modules /app/rvc/modules && \
    ln -sf /app/rvc/infer/lib /app/rvc/lib && \
    ln -sf /app/rvc /app/rvc-webui

# ─── Copy RVC configs to voice-conversion working directory ─────────────────
# Config class expects configs/v1/*.json in working directory
RUN mkdir -p /app/voice-conversion/configs/inuse && \
    cp -r /app/rvc/configs/v1 /app/voice-conversion/configs/ 2>/dev/null || true && \
    cp -r /app/rvc/configs/v2 /app/voice-conversion/configs/ 2>/dev/null || true && \
    cp /app/rvc/configs/config.json /app/voice-conversion/configs/ 2>/dev/null || true

# ─── Set Python path ────────────────────────────────────────────────────────
ENV PYTHONPATH="/app/rvc:/app/voice-conversion:/app:${PYTHONPATH}"

# ─── Create Required Directories ────────────────────────────────────────────
RUN mkdir -p /app/voice-conversion/voices \
             /app/voice-conversion/uploads \
             /app/voice-conversion/pretrained

# ─── Download Pretrained Models (~370MB) ────────────────────────────────────
RUN curl -L -o /app/rvc/assets/hubert/hubert_base.pt \
    https://huggingface.co/lj1995/VoiceConversionWebUI/resolve/main/hubert_base.pt && \
    curl -L -o /app/rvc/assets/rmvpe/rmvpe.pt \
    https://huggingface.co/lj1995/VoiceConversionWebUI/resolve/main/rmvpe.pt && \
    cp /app/rvc/assets/hubert/hubert_base.pt /app/voice-conversion/pretrained/hubert_base.pt

# ─── Expose Port ─────────────────────────────────────────────────────────────
EXPOSE 8000

# ─── Health Check ────────────────────────────────────────────────────────────
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# ─── Start Application ──────────────────────────────────────────────────────
WORKDIR /app/voice-conversion
CMD ["python", "-m", "uvicorn", "api.main:app", "--host", "0.0.0.0", "--port", "8000", "--ws-max-size", "16777216"]
