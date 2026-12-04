"""Photo storage on Cloudinary.

Uploads are SIGNED on the server with the API secret, so the secret never reaches the
phone or the browser. Every file is checked by its real bytes (not its file name) before
it is sent anywhere.
"""
import hashlib
import time

import httpx
from fastapi import HTTPException

from .config import get_settings

MAX_BYTES = 8 * 1024 * 1024  # 8 MB per photo
_EXT = {"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp"}


def is_configured() -> bool:
    s = get_settings()
    return bool(s.cloudinary_cloud_name and s.cloudinary_api_key and s.cloudinary_api_secret)


def sniff_image(data: bytes) -> str:
    """Return the MIME type from the file's magic bytes, or raise 415."""
    if data.startswith(b"\xff\xd8\xff"):
        mime = "image/jpeg"
    elif data.startswith(b"\x89PNG\r\n\x1a\n"):
        mime = "image/png"
    elif len(data) > 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        mime = "image/webp"
    else:
        raise HTTPException(status_code=415, detail="Only JPEG, PNG or WebP photos are allowed")
    return mime


def check_photo(data: bytes) -> str:
    if not data:
        raise HTTPException(status_code=400, detail="An empty file was sent")
    if len(data) > MAX_BYTES:
        raise HTTPException(status_code=413, detail="Each photo must be 8 MB or smaller")
    return sniff_image(data)


def upload_photo(data: bytes, mime: str) -> str:
    """Upload one checked photo and return its public https URL."""
    if not is_configured():
        raise HTTPException(status_code=503, detail="Photo storage is not configured")

    s = get_settings()
    timestamp = int(time.time())
    # Cloudinary signature: the params (sorted, joined with &) plus the API secret, SHA-1.
    to_sign = f"folder={s.cloudinary_folder}&timestamp={timestamp}{s.cloudinary_api_secret}"
    signature = hashlib.sha1(to_sign.encode("utf-8")).hexdigest()

    try:
        with httpx.Client(timeout=60) as client:
            response = client.post(
                f"https://api.cloudinary.com/v1_1/{s.cloudinary_cloud_name}/image/upload",
                data={
                    "api_key": s.cloudinary_api_key,
                    "timestamp": str(timestamp),
                    "folder": s.cloudinary_folder,
                    "signature": signature,
                },
                files={"file": (f"photo.{_EXT[mime]}", data, mime)},
            )
    except httpx.HTTPError:
        raise HTTPException(status_code=502, detail="Photo storage is unreachable. Try again.")

    if response.status_code >= 400:
        raise HTTPException(status_code=502, detail="Photo storage rejected the upload")
    url = response.json().get("secure_url")
    if not url:
        raise HTTPException(status_code=502, detail="Photo storage returned no link")
    return url
