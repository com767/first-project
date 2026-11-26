FROM node:22-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-venv python3-pip git ca-certificates \
    && python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir pytest==8.3.5 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 sandbox \
    && useradd --uid 10001 --gid 10001 --create-home --shell /usr/sbin/nologin sandbox
ENV PATH="/opt/venv/bin:$PATH"
COPY copy_project.py /opt/copy_project.py
COPY publish_copy.py /opt/publish_copy.py
WORKDIR /workspace
USER 10001:10001
