
"""The signed-in user's profile."""
import logging
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, ConfigDict, Field, field_validator

from .. import cloud_storage
from ..config import get_settings
from ..db import users
from ..deps import current_user, require_user

router = APIRouter(prefix="/api/users", tags=["profile"])
logger = logging.getLogger(__name__)

_DEFAULTS = {
    "full_name": "",
    "username": "",
    "phone": "",
    "date_of_birth": "",
    "gender": "",
    "city": "",
    "neighbourhood": "",
    "photo_url": "",
    "photo_public_id": "",
    "notify_nearby": True,
    "notify_weekly": False,
}


class ProfileIn(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra="ignore")

    full_name: str = Field("", max_length=80)
    username: str = Field(
        "",
        max_length=30,
        pattern=r"^[A-Za-z0-9_]*$",
    )
    phone: str = Field(
        "",
        max_length=20,
        pattern=r"^[0-9+ ()\-]*$",
    )
    date_of_birth: str = Field(
        "",
        max_length=10,
        pattern=r"^(\d{4}-\d{2}-\d{2})?$",
    )
    gender: str = Field("", max_length=30)
    city: str = Field("", max_length=60)
    neighbourhood: str = Field("", max_length=60)
    photo_url: str = Field("", max_length=500)
    photo_public_id: str = Field("", max_length=500)
    notify_nearby: bool = True
    notify_weekly: bool = False

    @field_validator("photo_url")
    @classmethod
    def _https_only(cls, value: str) -> str:
        if value and not value.startswith("https://"):
            raise ValueError("photo_url must be an https link")
        return value


def _stored(uid: str) -> dict:
    doc = users.find_one(
        {"firebase_uid": uid},
        {"profile": 1},
    ) or {}
    saved = doc.get("profile") or {}
    return {
        **_DEFAULTS,
        **{key: saved[key] for key in _DEFAULTS if key in saved},
    }


def _profile_folder(uid: str) -> str:
    settings = get_settings()
    return f"{settings.cloudinary_folder}/profiles/{uid}/"


@router.get("/me")
def get_profile(user: dict | None = Depends(current_user)):
    if user is None:
        raise HTTPException(
            status_code=401,
            detail="Please log in first",
        )
    return _stored(user["uid"])


@router.put("/me")
def save_profile(
    body: ProfileIn,
    user: dict = Depends(require_user),
):
    uid = user["uid"]
    data = body.model_dump()

    # A profile image ID must belong to this user's dedicated folder.
    new_public_id = data["photo_public_id"]
    if new_public_id and not new_public_id.startswith(_profile_folder(uid)):
        raise HTTPException(
            status_code=400,
            detail="Invalid profile image reference",
        )

    old_profile = _stored(uid)
    old_public_id = old_profile.get("photo_public_id", "")

    # Save the new profile before attempting to delete the old asset.
    result = users.update_one(
        {"firebase_uid": uid},
        {
            "$set": {
                "profile": data,
                "profile_updated_at": datetime.now(timezone.utc),
            },
            "$setOnInsert": {
                "firebase_uid": uid,
                "created_at": datetime.now(timezone.utc),
            },
        },
        upsert=True,
    )

    if not result.acknowledged:
        raise HTTPException(
            status_code=500,
            detail="Could not save your profile",
        )

    # Delete only the previous profile image, never restaurant photos.
    if old_public_id and old_public_id != new_public_id:
        try:
            cloud_storage.delete_photo(old_public_id)
        except Exception:
            # The profile is already saved. Log the failure rather than
            # returning an error that makes the app think the save failed.
            logger.exception(
                "Could not delete previous profile image for uid %s",
                uid,
            )

    return data
