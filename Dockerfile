FROM apache/superset:latest

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends zip && \
    rm -rf /var/lib/apt/lists/*

RUN . /app/.venv/bin/activate && uv pip install --no-cache-dir clickhouse-connect

USER superset