# syntax=docker/dockerfile:1

# ---- Stage 1: builder ----
# We install dependencies into a clean, isolated stage. For pure-Python
# deps this mainly buys us a smaller, cleaner final image -- no build
# caches, no pip metadata, nothing we don't need at runtime.
FROM python:3.11-slim AS builder

WORKDIR /app

# Copy ONLY the requirements file first. Docker caches layers, so as
# long as requirements.txt doesn't change, this layer (and the slow
# pip install below) is reused from cache on every rebuild -- even if
# application code changes constantly.
COPY requirements.txt .

# --user installs to a local user site-packages dir, which we can
# cleanly copy into the next stage without dragging along pip itself.
RUN pip install --no-cache-dir --user -r requirements.txt


# ---- Stage 2: runtime ----
# Fresh, minimal base. None of the build-time layers above exist here.
FROM python:3.11-slim

WORKDIR /app

# Run as a non-root user. Security best practice (and an easy point
# to bring up if a "secure-by-design" question comes up in interview):
# if the container is ever compromised, the attacker doesn't get root.
RUN useradd --create-home appuser
USER appuser

# Bring in the installed packages from the builder stage only --
# not the compilers/build tools pip might have used.
COPY --from=builder /root/.local /home/appuser/.local
ENV PATH=/home/appuser/.local/bin:$PATH

# NOW copy the actual application code. This goes last on purpose:
# code changes constantly, dependencies don't. Putting this last
# means code-only changes never invalidate the pip install cache layer.
COPY app/ ./app/

EXPOSE 8080

# Cloud Run injects a PORT env var at runtime; default to 8080 locally.
ENV PORT=8080

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT}"]
