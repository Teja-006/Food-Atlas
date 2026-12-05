"""Reviews: anyone can read; signed-in users with a verified email can write one review
per restaurant (writing again edits it) and delete their own.

A restaurant's `rating` / `review_count` are kept up to date. Places imported with an
existing rating keep it: new reviews are blended in with the original numbers
(`base_rating` / `base_review_count`) instead of replacing them."""
from datetime import datetime, timezone

from bson import ObjectId
from bson.errors import InvalidId
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, ConfigDict, Field, field_validator

from ..db import restaurants, reviews, users
from ..deps import current_user, require_login, require_user
from ..schemas import _CONTROL_CHARS

router = APIRouter(prefix="/api/restaurants/{restaurant_id}/reviews", tags=["reviews"])
mine_router = APIRouter(prefix="/api/reviews", tags=["reviews"])


class ReviewIn(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)

    rating: float = Field(ge=1, le=5)
    comment: str = Field("", max_length=1000)

    @field_validator("comment")
    @classmethod
    def _no_control_chars(cls, v: str) -> str:
        if _CONTROL_CHARS.search(v):
            raise ValueError("contains invalid characters")
        return v


def _oid(value: str) -> ObjectId:
    try:
        return ObjectId(value)
    except (InvalidId, TypeError):
        raise HTTPException(status_code=404, detail="Restaurant not found")


def _iso(value) -> str | None:
    return value.isoformat() if isinstance(value, datetime) else None


def _view(doc: dict, uid: str | None) -> dict:
    return {
        "id": str(doc["_id"]),
        "user_name": doc.get("user_name") or "Food Atlas member",
        "rating": doc["rating"],
        "comment": doc.get("comment", ""),
        "created_at": _iso(doc.get("created_at")),
        "updated_at": _iso(doc.get("updated_at")),
        "mine": bool(uid) and doc.get("uid") == uid,
    }


def _display_name(user: dict) -> str:
    profile = ((users.find_one({"firebase_uid": user["uid"]}) or {}).get("profile")) or {}
    name = (profile.get("name") or user.get("name") or "").strip()
    if name:
        return name[:60]
    email = user.get("email") or ""
    return (email.split("@")[0] or "Food Atlas member")[:60]


def _refresh_stats(restaurant_oid: ObjectId) -> None:
    doc = restaurants.find_one(
        {"_id": restaurant_oid},
        {"rating": 1, "review_count": 1, "base_rating": 1, "base_review_count": 1},
    )
    if not doc:
        return
    if "base_review_count" in doc:
        base_n = int(doc["base_review_count"])
        base_r = float(doc.get("base_rating") or 0)
    else:  # first time: remember the original numbers
        base_n = int(doc.get("review_count") or 0)
        base_r = float(doc.get("rating") or 0)
    agg = list(
        reviews.aggregate(
            [
                {"$match": {"restaurant_id": restaurant_oid}},
                {"$group": {"_id": None, "n": {"$sum": 1}, "total": {"$sum": "$rating"}}},
            ]
        )
    )
    n = agg[0]["n"] if agg else 0
    total = agg[0]["total"] if agg else 0
    count = base_n + n
    rating = round((base_r * base_n + total) / count, 1) if count else 0
    restaurants.update_one(
        {"_id": restaurant_oid},
        {"$set": {"base_rating": base_r, "base_review_count": base_n,
                  "rating": rating, "review_count": count}},
    )


@router.get("")
def list_reviews(
    restaurant_id: str,
    skip: int = Query(0, ge=0),
    limit: int = Query(30, ge=1, le=100),
    user: dict | None = Depends(current_user),
):
    oid = _oid(restaurant_id)
    uid = user["uid"] if user else None
    query = {"restaurant_id": oid}
    cursor = reviews.find(query).sort("created_at", -1).skip(skip).limit(limit)
    return {
        "items": [_view(d, uid) for d in cursor],
        "total": reviews.count_documents(query),
    }


@router.post("", status_code=201)
def write_review(restaurant_id: str, body: ReviewIn, user: dict = Depends(require_user)):
    oid = _oid(restaurant_id)
    if not restaurants.find_one({"_id": oid}, {"_id": 1}):
        raise HTTPException(status_code=404, detail="Restaurant not found")
    now = datetime.now(timezone.utc)
    reviews.update_one(
        {"restaurant_id": oid, "uid": user["uid"]},
        {
            "$set": {"rating": body.rating, "comment": body.comment,
                     "user_name": _display_name(user), "updated_at": now},
            "$setOnInsert": {"created_at": now},
        },
        upsert=True,
    )
    _refresh_stats(oid)
    doc = reviews.find_one({"restaurant_id": oid, "uid": user["uid"]})
    return _view(doc, user["uid"])


@router.delete("/mine")
def delete_my_review(restaurant_id: str, user: dict = Depends(require_login)):
    oid = _oid(restaurant_id)
    result = reviews.delete_one({"restaurant_id": oid, "uid": user["uid"]})
    if not result.deleted_count:
        raise HTTPException(status_code=404, detail="You have not reviewed this place")
    _refresh_stats(oid)
    return {"deleted": True}


@mine_router.get("/mine")
def my_reviews(user: dict = Depends(require_login)):
    docs = list(reviews.find({"uid": user["uid"]}).sort("created_at", -1).limit(200))
    names = {
        d["_id"]: d.get("name", "")
        for d in restaurants.find({"_id": {"$in": [r["restaurant_id"] for r in docs]}}, {"name": 1})
    }
    return {
        "items": [
            {**_view(d, user["uid"]), "restaurant_id": str(d["restaurant_id"]),
             "restaurant_name": names.get(d["restaurant_id"], "")}
            for d in docs
        ],
        "total": len(docs),
    }
