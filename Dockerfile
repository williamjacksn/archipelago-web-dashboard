FROM ghcr.io/astral-sh/uv:0.12.5-trixie-slim

ARG DEBIAN_FRONTEND=noninteractive
RUN /usr/bin/apt-get update \
 && /usr/bin/apt-get install --assume-yes nodejs npm \
 && rm -rf /var/lib/apt/lists/*

RUN /usr/sbin/useradd --create-home --shell /bin/bash --user-group app
USER app

WORKDIR /app
COPY --chown=app:app .python-version pyproject.toml uv.lock ./
RUN /usr/local/bin/uv sync --frozen

COPY --chown=app:app frontend ./frontend

WORKDIR /app/frontend
RUN /usr/bin/npm install
RUN /usr/bin/npm run build

WORKDIR /app
COPY --chown=app:app server ./server

ENTRYPOINT [ "/usr/local/bin/uv", "run", "--no-sync", "python", "-m", "server" ]
