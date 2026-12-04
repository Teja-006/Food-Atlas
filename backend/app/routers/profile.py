"""The signed-in user's profile (name, username, city, notification settings, ...).

GET  /api/users/me  -> the profile (any signed-in user; empty defaults if never saved)
PUT  /api/users/me  -> save the profile (verified email required, like other writes)

Stored on the user's document in MongoDB, keyed by the Firebase uid.
"""
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, ConfigDict, Field, field_validator

from ..db import users
from ..deps import current_user, require_user

router = APIRouter(prefix="/api/users", tags=["profile"])

_DEFAULTS = {
    "full_name": "",
    "username": "",
    "phone": "",
    "date_of_birth": "",
    "gender": "",
    "city": "",
    "neighbourhood": "",
    "photo_url": "",
    "notify_nearby": True,
    "notify_weekly": False,
}


class ProfileIn(BaseModel):
    """Only these fields can be saved. Anything else in the request is ignored."""

    model_config = ConfigDict(str_strip_whitespace=True, extra="ignore")

    full_name: str = Field("", max_length=80)
    username: str = Field("", max_length=30, pattern=r"^[A-Za-z0-9_]*$")
    phone: str = Field("", max_length=20, pattern=r"^[0-9+ ()\-]*$")
    date_of_birth: str = Field("", max_length=10, pattern=r"^(\d{4}-\d{2}-\d{2})?$")
    gender: str = Field("", max_length=30)
    city: str = Field("", max_length=60)
    neighbourhood: str = Field("", max_length=60)
    photo_url: str = Field("", max_length=500)
    notify_nearby: bool = True
    notify_weekly: bool = False

    @field_validator("photo_url")
    @classmethod
    def _https_only(cls, v: str) -> str:
        if v and not v.startswith("https://"):
            raise ValueError("photo_url must be an https link")
        return v


def _stored(uid: str) -> dict:
    doc = users.find_one({"firebase_uid": uid}, {"profile": 1}) or {}
    saved = doc.get("profile") or {}
    return {**_DEFAULTS, **{k: saved[k] for k in _DEFAULTS if k in saved}}


@router.get("/me")
def get_profile(user: dict | None = Depends(current_user)):
    if user is None:
        raise HTTPException(status_code=401, detail="Please log in first")
    return _stored(user["uid"])


@router.put("/me")
def save_profile(body: ProfileIn, user: dict = Depends(require_user)):
    data = body.model_dump()
    users.update_one(
        {"firebase_uid": user["uid"]},
        {
            "$set": {"profile": data, "profile_updated_at": datetime.now(timezone.utc)},
            "$setOnInsert": {"firebase_uid": user["uid"], "created_at": datetime.now(timezone.utc)},
        },
        upsert=True,
    )
    return data
