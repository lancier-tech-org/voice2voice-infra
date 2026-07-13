###############################################################################
# Voice2Voice Dockerfile — CUDA 12.1 + Python 3.11 + RVC
# Target: Standard_NC4as_T4_v3 (NVIDIA T4 GPU)
###############################################################################

FROM nvidia/cuda:12.1.1-cudnn8-runtime-ubuntu22.04

# Prevent interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# ─── System Dependencies ────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.11 \
    python3.11-venv \
    python3.11-dev \
    python3-pip \
    ffmpeg \
    libsndfile1 \
    libsndfile1-dev \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Use python3.11 as default
RUN update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.11 1 && \
    update-alternatives --install /usr/bin/python python /usr/bin/python3.11 1

# ─── Working Directory ──────────────────────────────────────────────────────
WORKDIR /app

# ─── Python Dependencies ────────────────────────────────────────────────────
COPY DVC/voice-conversion/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir torch torchaudio --index-url https://download.pytorch.org/whl/cu121 && \
    pip install --no-cache-dir -r requirements.txt

# ─── Copy Application Code ──────────────────────────────────────────────────
# Copy RVC WebUI engine (inference library)
COPY DRW/rvc-webui /app/rvc

# Copy Voice Conversion app
COPY DVC/voice-conversion /app/voice-conversion

# Set Python path so imports resolve
ENV PYTHONPATH="/app/rvc:/app/voice-conversion:/app:${PYTHONPATH}"

# ─── Create Required Directories ────────────────────────────────────────────
RUN mkdir -p /app/voice-conversion/voices \
             /app/voice-conversion/uploads \
             /app/voice-conversion/pretrained

# ─── Pre-download Models (optional — run once during build) ─────────────────
# Uncomment after first successful build to bake models into the image:
# RUN python -c "from transformers import AutoModel; AutoModel.from_pretrained('facebook/hubert-base-ls960')"

# ─── Expose Port ─────────────────────────────────────────────────────────────
EXPOSE 8000

# ─── Health Check ────────────────────────────────────────────────────────────
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# ─── Start Application ──────────────────────────────────────────────────────
WORKDIR /app/voice-conversion
CMD ["python", "-m", "uvicorn", "api.main:app", "--host", "0.0.0.0", "--port", "8000", "--ws-max-size", "16777216"]
