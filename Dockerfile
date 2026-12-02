# syntax=docker/dockerfile:1.7

FROM python:3.12-slim AS deps
WORKDIR /build
COPY app/requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim
WORKDIR /app

RUN useradd --uid 10001 --create-home --shell /usr/sbin/nologin app

COPY --from=deps /install /usr/local
COPY --chown=app:app app/ ./

USER app

EXPOSE 5000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://localhost:5000/').status==200 else 1)"

CMD ["python", "app.py"]