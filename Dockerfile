# syntax=docker/dockerfile:1
# py2gis-mcp — источник 2GIS (:8003). Контекст — корень workspace.
# PY2GIS_API_KEY и прочие секреты приходят через env_file в docker-compose,
# в образ не запечатываются.
FROM python:3.11-slim

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

WORKDIR /app
COPY py2gis-agents/ /app/py2gis-agents/
RUN uv sync --directory /app/py2gis-agents --locked --no-dev --no-editable --extra mcp

EXPOSE 8003
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD ["/app/py2gis-agents/.venv/bin/python", "-c", "import httpx,sys; sys.exit(0 if httpx.get('http://127.0.0.1:8003/mcp', timeout=4).status_code in (400,405,406) else 1)"]

CMD ["/app/py2gis-agents/.venv/bin/py2gis-mcp", "--transport", "streamable-http", "--host", "0.0.0.0", "--port", "8003"]
