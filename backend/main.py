"""
AutoShorts SaaS Backend — Main FastAPI Application.

Startup:
  uvicorn backend.main:app --reload --port 8000
"""

from __future__ import annotations

import logging
from contextlib import asynccontextmanager

from pathlib import Path

from fastapi import FastAPI
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.cors import CORSMiddleware

from backend.config import FRONTEND_URL, IS_PRODUCTION
from backend.database import init_db

log = logging.getLogger("autoshorts.main")


# ── App lifecycle ─────────────────────────────────────────────

@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup and shutdown events."""
    # ── STARTUP ──
    log.info("AutoShorts backend starting…")

    # Create all tables in Supabase PostgreSQL
    init_db()
    log.info("Database tables ready")

    # Run column migrations (safe: only adds missing columns, never drops)
    try:
        from backend.database import engine
        with engine.connect() as conn:
            migrations = [
                "ALTER TABLE video_jobs ADD COLUMN IF NOT EXISTS yt_views    INTEGER DEFAULT 0",
                "ALTER TABLE video_jobs ADD COLUMN IF NOT EXISTS yt_likes    INTEGER DEFAULT 0",
                "ALTER TABLE video_jobs ADD COLUMN IF NOT EXISTS yt_comments INTEGER DEFAULT 0",
                "ALTER TABLE video_jobs ADD COLUMN IF NOT EXISTS yt_stats_updated TIMESTAMP WITH TIME ZONE",
                "ALTER TABLE video_jobs ADD COLUMN IF NOT EXISTS video_type  VARCHAR(20) DEFAULT 'short'",
                "ALTER TABLE user_schedules ADD COLUMN IF NOT EXISTS start_time VARCHAR(5) DEFAULT '09:00'",
                "ALTER TABLE user_schedules ADD COLUMN IF NOT EXISTS end_time   VARCHAR(5) DEFAULT '23:00'",
                "ALTER TABLE user_schedules ADD COLUMN IF NOT EXISTS long_video_enabled BOOLEAN DEFAULT TRUE",
                "ALTER TABLE user_schedules ADD COLUMN IF NOT EXISTS long_video_time VARCHAR(5) DEFAULT '13:00'",
                "ALTER TABLE users ADD COLUMN IF NOT EXISTS auto_delete_zero_views BOOLEAN NOT NULL DEFAULT FALSE",
                "ALTER TABLE users ADD COLUMN IF NOT EXISTS auto_delete_after_hours INTEGER NOT NULL DEFAULT 72",
                "ALTER TABLE users ADD COLUMN IF NOT EXISTS auto_delete_enabled_at TIMESTAMP WITH TIME ZONE",
                "ALTER TABLE video_jobs ADD COLUMN IF NOT EXISTS youtube_deleted_at TIMESTAMP WITH TIME ZONE",
                "ALTER TABLE video_jobs ADD COLUMN IF NOT EXISTS deletion_reason TEXT",
            ]
            for sql in migrations:
                conn.execute(__import__("sqlalchemy").text(sql))
            conn.commit()
        log.info("Column migrations applied successfully")
    except Exception as exc:
        log.warning("Column migration warning (safe to ignore if columns already exist): %s", exc)

    # Workers clean their own temporary files. Startup must not erase another
    # worker's inputs or rendered videos waiting for an upload retry.

    # Start the background scheduler (runs jobs every minute)
    from backend.scheduler import start_scheduler
    start_scheduler()

    yield  # ← server runs here

    # ── SHUTDOWN ──
    from backend.scheduler import stop_scheduler
    stop_scheduler()
    log.info("AutoShorts backend stopped")


# ── FastAPI App ───────────────────────────────────────────────

app = FastAPI(
    title       = "AutoShorts Engine API",
    description = "Multi-user YouTube Shorts automation platform",
    version     = "2.0.0",
    lifespan    = lifespan,
    docs_url    = None if IS_PRODUCTION else "/docs",
    redoc_url   = None if IS_PRODUCTION else "/redoc",
)

# ── CORS ──────────────────────────────────────────────────────

app.add_middleware(
    CORSMiddleware,
    allow_origins     = [FRONTEND_URL, "http://localhost:5173", "http://localhost:3000"],
    allow_credentials = True,
    allow_methods     = ["*"],
    allow_headers     = ["*"],
)

# ── Routers ───────────────────────────────────────────────────

from backend.routers.auth     import router as auth_router
from backend.routers.jobs     import router as jobs_router
from backend.routers.channels import router as channels_router
from backend.routers.dashboard import dashboard_router, schedule_router

app.include_router(auth_router)
app.include_router(jobs_router)
app.include_router(channels_router)
app.include_router(dashboard_router)
app.include_router(schedule_router)


# ── Health check ──────────────────────────────────────────────

@app.get("/health")
def health():
    return {"status": "ok", "service": "autoshorts-backend"}


WEB_DIR = Path(__file__).resolve().parent / "web"

if (WEB_DIR / "assets").is_dir():
    app.mount("/assets", StaticFiles(directory=WEB_DIR / "assets"), name="web-assets")

@app.get("/icon.svg")
def web_icon():
    return FileResponse(WEB_DIR / "icon.svg")

@app.get("/")
@app.get("/login")
@app.get("/register")
@app.get("/forgot-password")
@app.get("/reset-password")
@app.get("/dashboard")
@app.get("/history")
@app.get("/schedule")
@app.get("/settings")
def root():
    if (WEB_DIR / "index.html").is_file():
        return FileResponse(WEB_DIR / "index.html")
    return {
        "message": "AutoShorts Engine API",
        "docs":    "/docs",
        "health":  "/health",
    }


# ── Logging config ────────────────────────────────────────────

logging.basicConfig(
    level  = logging.INFO,
    format = "%(asctime)s | %(levelname)-8s | %(name)s | %(message)s",
)
