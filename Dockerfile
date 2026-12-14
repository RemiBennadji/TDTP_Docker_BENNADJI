FROM python:3.12 AS build
WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    MODEL_VERSION=v1 \
    MODELS_DIR=models \
    DATABASE_URL=sqlite:////data/predictions.db
WORKDIR /app
COPY --from=build /install /usr/local
RUN useradd --uid 10001 --no-create-home app \
    && mkdir /data && chown 10001 /data
COPY app ./app
COPY models ./models
USER 10001
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health/live')"]
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
