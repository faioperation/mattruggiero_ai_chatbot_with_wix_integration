# ==========================================
# Stage 1: Build dependency wheels
# ==========================================
FROM python:3.11-slim AS builder

WORKDIR /build

# Install compilation dependencies if needed
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements
COPY ai-codebase/requirements.txt .

# Build wheels
RUN pip install --no-cache-dir --user -r requirements.txt

# ==========================================
# Stage 2: Final production image
# ==========================================
FROM python:3.11-slim AS runner

WORKDIR /app

# Install curl for healthcheck probes
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

# Setup non-root user
RUN groupadd -g 10001 appgroup && \
    useradd -u 10001 -g appgroup -s /bin/bash -m appuser

# Copy installed packages from builder
COPY --from=builder /root/.local /home/appuser/.local
ENV PATH=/home/appuser/.local/bin:$PATH

# Copy codebase contents
COPY --chown=appuser:appgroup ai-codebase/ /app/
COPY --chown=appuser:appgroup docker-entrypoint.sh /app/

# Expose port
EXPOSE 8000

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8000 \
    ENV=production

# Make entrypoint executable
RUN chmod +x /app/docker-entrypoint.sh

# Run as non-root
USER appuser

ENTRYPOINT ["/app/docker-entrypoint.sh"]
