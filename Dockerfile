FROM python:3.14-slim@sha256:6d1ef73b35eb9aa9e2e268517bc82e2e8ec7a74dbac397b46c70b020331084d0

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    DATA_DIR=/data \
    PORT=8080 \
    AUTH_MODE=proxy

WORKDIR /app

RUN groupadd --system app \
    && useradd --system --gid app --home-dir /app --shell /usr/sbin/nologin app

COPY requirements.txt ./
RUN pip install --no-cache-dir --upgrade setuptools==84.2.1 \
    && pip install --no-cache-dir -r requirements.txt \
    && rm -f /usr/local/lib/python3.14/ensurepip/_bundled/setuptools-*.whl \
             /usr/local/lib/python3.14/site-packages/pip/_vendor/bom.cdx.json

COPY app ./app

RUN mkdir -p /data && chown -R app:app /app /data

USER app

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/healthz', timeout=2)"]

CMD ["python", "-m", "app"]
