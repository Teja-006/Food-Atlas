
"""Photo storage on Cloudinary.

Uploads and deletions are signed on the server. The API secret never reaches
the phone or browser. Images are validated by their real file bytes.
"""
import hashlib
import time

import httpx
from fastapi import HTTPException

from .config import get_settings

MAX_BYTES = 8 * 1024 * 1024
_EXT = {"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp"}


def is_configured() -> bool:
    s = get_settings()
    return bool(
        s.cloudinary_cloud_name
        and s.cloudinary_api_key
        and s.cloudinary_api_secret
    )


def sniff_image(data: bytes) -> str:
    if data.startswith(b"\xff\xd8\xff"):
        return "image/jpeg"
    if data.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if len(data) > 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "image/webp"
    raise HTTPException(
        status_code=415,
        detail="Only JPEG, PNG or WebP photos are allowed",
    )


def check_photo(data: bytes) -> str:
    if not data:
        raise HTTPException(status_code=400, detail="An empty file was sent")
    if len(data) > MAX_BYTES:
        raise HTTPException(
            status_code=413,
            detail="Each photo must be 8 MB or smaller",
        )
    return sniff_image(data)


def _signed_upload(data: bytes, mime: str, folder: str) -> dict:
    if not is_configured():
        raise HTTPException(
            status_code=503,
            detail="Photo storage is not configured",
        )

    s = get_settings()
    timestamp = int(time.time())

    to_sign = f"folder={folder}&timestamp={timestamp}{s.cloudinary_api_secret}"
    signature = hashlib.sha1(to_sign.encode("utf-8")).hexdigest()

    try:
        with httpx.Client(timeout=60) as client:
            response = client.post(
                f"https://api.cloudinary.com/v1_1/{s.cloudinary_cloud_name}/image/upload",
                data={
                    "api_key": s.cloudinary_api_key,
                    "timestamp": str(timestamp),
                    "folder": folder,
                    "signature": signature,
                },
                files={
                    "file": (f"photo.{_EXT[mime]}", data, mime)
                },
            )
    except httpx.HTTPError:
        raise HTTPException(
            status_code=502,
            detail="Photo storage is unreachable. Try again.",
        )

    if response.status_code >= 400:
        raise HTTPException(
            status_code=502,
            detail="Photo storage rejected the upload",
        )

    result = response.json()
    url = result.get("secure_url")
    public_id = result.get("public_id")

    if not url or not public_id:
        raise HTTPException(
            status_code=502,
            detail="Photo storage returned incomplete image details",
        )

    return {"url": url, "public_id": public_id}


def upload_photo(data: bytes, mime: str) -> str:
    """Upload a normal photo and return its public HTTPS URL."""
    s = get_settings()
    result = _signed_upload(data, mime, s.cloudinary_folder)
    return result["url"]


def upload_profile_photo(data: bytes, mime: str, uid: str) -> dict:
    """Upload a profile photo into a folder dedicated to this user."""
    s = get_settings()
    folder = f"{s.cloudinary_folder}/profiles/{uid}"
    return _signed_upload(data, mime, folder)


def delete_photo(public_id: str) -> None:
    """Delete one Cloudinary image using a server-generated signature."""
    if not is_configured():
        raise HTTPException(
            status_code=503,
            detail="Photo storage is not configured",
        )

    s = get_settings()
    timestamp = int(time.time())

    to_sign = (
        f"public_id={public_id}&timestamp={timestamp}"
        f"{s.cloudinary_api_secret}"
    )
    signature = hashlib.sha1(to_sign.encode("utf-8")).hexdigest()

    try:
        with httpx.Client(timeout=30) as client:
            response = client.post(
                f"https://api.cloudinary.com/v1_1/{s.cloudinary_cloud_name}/image/destroy",
                data={
                    "public_id": public_id,
                    "timestamp": str(timestamp),
                    "api_key": s.cloudinary_api_key,
                    "signature": signature,
                },
            )
    except httpx.HTTPError:
        raise HTTPException(
            status_code=502,
            detail="Could not reach photo storage to delete the old image",
        )

    if response.status_code >= 400:
        raise HTTPException(
            status_code=502,
            detail="Photo storage could not delete the old image",
        )

    result = response.json().get("result")
    if result not in {"ok", "not found"}:
        raise HTTPException(
            status_code=502,
            detail="Photo storage did not confirm image deletion",
        )
