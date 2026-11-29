FROM python:3.12-slim
WORKDIR /app

# Build arguments:
#   INSTALL_LOCAL_MODEL=true  -> also install PyTorch + the local-model extra.
#   TORCH_INDEX_URL           -> CPU wheels (default) or CUDA wheels, e.g.
#                                https://download.pytorch.org/whl/cu124 for NVIDIA GPUs.
# Torch is pinned to 2.6.0 (the newest release on the official cu124 index; works on
# Python 3.11/3.12/3.13 for both builds). The CUDA build needs an NVIDIA driver >= 525
# (CUDA 12.x minor-version compatibility, bundled runtime) on the HOST.
ARG INSTALL_LOCAL_MODEL=false
ARG TORCH_INDEX_URL=https://download.pytorch.org/whl/cpu

RUN apt-get update && apt-get install -y --no-install-recommends gosu \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --uid 10001 --create-home appuser

COPY requirements.txt requirements-local-model.txt ./
RUN pip install --no-cache-dir -r requirements.txt \
    && pip check
# Optional model extra: torch (CPU or CUDA build per TORCH_INDEX_URL) + transformers.
# Dependencies are resolved by pip normally (NO --no-deps), so the full runtime set of
# transformers (tokenizers, regex, huggingface-hub, numpy, pyyaml, requests, tqdm,
# filelock, packaging, typing-extensions) is always present inside the image.
# Weights are NEVER copied into the image; they are mounted read-only at /app/models.
RUN if [ "$INSTALL_LOCAL_MODEL" = "true" ]; then \
      pip install --no-cache-dir "torch==2.6.0" --index-url "$TORCH_INDEX_URL" \
      && pip install --no-cache-dir -r requirements-local-model.txt \
      && pip check \
      && python -c "import torch, transformers, tokenizers, regex, safetensors, accelerate, sentencepiece, bitsandbytes, huggingface_hub; print('model extra imports OK: torch', torch.__version__)"; \
    fi

COPY backend ./backend
COPY inference ./inference
COPY frontend ./frontend
COPY scripts ./scripts
COPY docker/entrypoint.sh /usr/local/bin/oikentic-entrypoint
COPY README.md MODEL_NOTES.md LICENSE ./
RUN chmod 0755 /usr/local/bin/oikentic-entrypoint \
    && mkdir -p /app/workspace /app/workspace/projects /app/workspace/published /app/models \
    && chown -R appuser:appuser /app/workspace /app/models

ENTRYPOINT ["/usr/local/bin/oikentic-entrypoint"]
ENV FORWARDED_ALLOW_IPS=172.28.0.1
CMD ["sh", "-c", "exec uvicorn backend.app:app --host 0.0.0.0 --port 8080 --proxy-headers --forwarded-allow-ips \"${FORWARDED_ALLOW_IPS:-172.28.0.1}\""]
EXPOSE 8080
