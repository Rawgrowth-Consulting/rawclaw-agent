"""Shared helpers for direct xAI HTTP integrations."""

from __future__ import annotations


def rawclaw_xai_user_agent() -> str:
    """Return a stable Rawclaw-specific User-Agent for xAI HTTP calls."""
    try:
        from rawclaw_cli import __version__
    except Exception:
        __version__ = "unknown"
    return f"Rawclaw-Agent/{__version__}"
