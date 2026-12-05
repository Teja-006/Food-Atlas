
"""Photo uploads for restaurant submissions and user profile pictures."""
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile
from pymongo import ReturnDocument

from .. import cloud_storage
from ..config import get_settings
from ..db import upload_counts
from ..deps import require_user

router = APIRouter(prefix="/api/uploads", tags=["uploads"])

MAX_FILES_PER_REQUEST = 5


def _reserve_quota(uid: str, count: int) -> None:
    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    doc = upload_counts.find_one_and_update(
        {"uid": uid, "day": today},
        {"$inc": {"count": count}},
        upsert=True,
        return_document=ReturnDocument.AFTER,
    )
    if doc["count"] > get_settings().max_uploads_per_day:
        raise HTTPException(
            status_code=429,
            detail="Daily photo limit reached. Try again tomorrow.",
        )


@router.post("/images")
def upload_images(
    files: list[UploadFile] = File(...),
    user: dict = Depends(require_user),
):
    if not files or len(files) > MAX_FILES_PER_REQUEST:
        raise HTTPException(
            status_code=400,
            detail=f"Send between 1 and {MAX_FILES_PER_REQUEST} photos",
        )

    checked = []
    for f in files:
        data = f.file.read(cloud_storage.MAX_BYTES + 1)
        mime = cloud_storage.check_photo(data)
        checked.append((data, mime))

    _reserve_quota(user["uid"], len(checked))
    urls = [
        cloud_storage.upload_photo(data, mime)
        for data, mime in checked
    ]
    return {"urls": urls}


@router.post("/profile-image")
def upload_profile_image(
    file: UploadFile = File(...),
    user: dict = Depends(require_user),
):
    data = file.file.read(cloud_storage.MAX_BYTES + 1)
    mime = cloud_storage.check_photo(data)

    _reserve_quota(user["uid"], 1)

    result = cloud_storage.upload_profile_photo(
        data,
        mime,
        user["uid"],
    )
    return result
