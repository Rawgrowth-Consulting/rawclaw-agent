"""
Shared platform registry for Rawclaw Agent.

Single source of truth for platform metadata consumed by both
skills_config (label display) and tools_config (default toolset
resolution).  Import ``PLATFORMS`` from here instead of maintaining
duplicate dicts in each module.
"""

from collections import OrderedDict
from typing import NamedTuple


class PlatformInfo(NamedTuple):
    """Metadata for a single platform entry."""
    label: str
    default_toolset: str


# Ordered so that TUI menus are deterministic.
PLATFORMS: OrderedDict[str, PlatformInfo] = OrderedDict([
    ("cli",            PlatformInfo(label="🖥️  CLI",            default_toolset="rawclaw-cli")),
    ("telegram",       PlatformInfo(label="📱 Telegram",        default_toolset="rawclaw-telegram")),
    ("discord",        PlatformInfo(label="💬 Discord",         default_toolset="rawclaw-discord")),
    ("slack",          PlatformInfo(label="💼 Slack",           default_toolset="rawclaw-slack")),
    ("whatsapp",       PlatformInfo(label="📱 WhatsApp",        default_toolset="rawclaw-whatsapp")),
    ("signal",         PlatformInfo(label="📡 Signal",          default_toolset="rawclaw-signal")),
    ("bluebubbles",    PlatformInfo(label="💙 BlueBubbles",     default_toolset="rawclaw-bluebubbles")),
    ("email",          PlatformInfo(label="📧 Email",           default_toolset="rawclaw-email")),
    ("homeassistant",  PlatformInfo(label="🏠 Home Assistant",  default_toolset="rawclaw-homeassistant")),
    ("mattermost",     PlatformInfo(label="💬 Mattermost",      default_toolset="rawclaw-mattermost")),
    ("matrix",         PlatformInfo(label="💬 Matrix",          default_toolset="rawclaw-matrix")),
    ("dingtalk",       PlatformInfo(label="💬 DingTalk",        default_toolset="rawclaw-dingtalk")),
    ("feishu",         PlatformInfo(label="🪽 Feishu",          default_toolset="rawclaw-feishu")),
    ("wecom",          PlatformInfo(label="💬 WeCom",           default_toolset="rawclaw-wecom")),
    ("wecom_callback", PlatformInfo(label="💬 WeCom Callback",  default_toolset="rawclaw-wecom-callback")),
    ("weixin",         PlatformInfo(label="💬 Weixin",          default_toolset="rawclaw-weixin")),
    ("qqbot",          PlatformInfo(label="💬 QQBot",           default_toolset="rawclaw-qqbot")),
    ("webhook",        PlatformInfo(label="🔗 Webhook",         default_toolset="rawclaw-webhook")),
    ("api_server",     PlatformInfo(label="🌐 API Server",      default_toolset="rawclaw-api-server")),
])


def platform_label(key: str, default: str = "") -> str:
    """Return the display label for a platform key, or *default*."""
    info = PLATFORMS.get(key)
    return info.label if info is not None else default
