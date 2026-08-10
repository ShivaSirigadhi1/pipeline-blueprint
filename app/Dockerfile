# =============================================================================
# Stage 1: Builder — install dependencies and run checks
# =============================================================================
FROM python:3.14-slim AS builder

WORKDIR /build

# Install build system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir pip --upgrade

# Copy dependency files
COPY requirements.txt pyproject.toml ./

# Install dependencies into a local directory
RUN pip install --no-cache-dir --user -r requirements.txt

# Copy source code
COPY src/ ./src/

# Run linting and type checking
RUN pip install --no-cache-dir --user ruff mypy \
    && python -m ruff check src/ \
    && python -m mypy src/ --ignore-missing-imports

# =============================================================================
# Stage 2: Runtime — minimal image with only what's needed
# =============================================================================
FROM python:3.14-slim

# Create non-root user
RUN groupadd --gid 1000 appuser \
    && useradd --uid 1000 --gid 1000 --shell /bin/bash --create-home appuser \
    && mkdir -p /app \
    && chown -R appuser:appuser /app

# Install runtime dependencies only
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy installed dependencies from builder
COPY --from=builder /root/.local /root/.local
COPY --from=builder /build/src/ ./src/

# Make sure scripts in .local are usable
ENV PATH=/root/.local/bin:$PATH \
    PYTHONPATH=/app \
    PYTHONUNBUFFERED=1

# Application configuration
ENV SERVER_PORT=8080 \
    METRICS_PORT=9090 \
    LOG_LEVEL=info \
    LOG_FORMAT=json

# Drop root and switch to non-root user
USER appuser

EXPOSE 8080 9090

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -sf http://localhost:${SERVER_PORT}/healthz || exit 1

# Labels
LABEL org.opencontainers.image.source="https://github.com/your-org/blueprint-app" \
      org.opencontainers.image.revision="${COMMIT_SHA}" \
      org.opencontainers.image.created="${BUILD_TIME}" \
      org.opencontainers.image.title="Pipeline Blueprint App" \
      org.opencontainers.image.description="Sample FastAPI application with OTel instrumentation" \
      org.opencontainers.image.version="${APP_VERSION}"

CMD ["sh", "-c", "uvicorn src.main:app --host 0.0.0.0 --port ${SERVER_PORT} --workers 4 --log-level ${LOG_LEVEL}"]