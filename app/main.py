"""
Day 1 placeholder app.

Goal for today is NOT the real extraction logic — it's proving the
Docker + FastAPI plumbing works end to end. Real LangChain/Gemini
extraction logic gets added on Day 6.
"""

from fastapi import FastAPI

app = FastAPI(
    title="Transcript Insights Pipeline",
    description="Extracts structured insights from customer service transcripts.",
    version="0.1.0",
)


@app.get("/")
def root():
    return {"status": "ok", "service": "transcript-insights-pipeline"}


@app.get("/health")
def health():
    """Used by Cloud Run / Kubernetes for health checks later."""
    return {"status": "healthy"}
