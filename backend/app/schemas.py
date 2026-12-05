import re
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, HttpUrl, field_validator, model_validator

from .config import get_settings

_CONTROL_CHARS = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")  # keeps \t \n \r
_PHONE = re.compile(r"[0-9+()\-\s.]*")


class SubmissionIn(BaseModel):
    """Only these fields can be set by a user (no mass assignment). Anything else in the
    request (rating, status, owner, ...) is ignored. In particular there is no `rating`:
    a new place starts unrated so submitters cannot boost their own listing."""

    model_config = ConfigDict(str_strip_whitespace=True)

    name: str = Field(min_length=2, max_length=120)
    description: str = Field("", max_length=1000)
    cuisine: str = Field(min_length=1, max_length=120)
    category: str = Field("Other", max_length=60)
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)
    address: str = Field("", max_length=250)
    phone: str = Field("", max_length=30)
    hours: str = Field("", max_length=60)
    price_range: Literal["₹", "₹₹", "₹₹₹", "₹₹₹₹"] | None = None
    # Photos are uploaded through POST /api/uploads/images, which returns these URLs.
    images: list[str] = Field(default_factory=list, max_length=5)
    image: HttpUrl | None = None  # legacy single photo; merged into `images`
    # Restaurant ordering and menu details
    business_email: str = Field("", max_length=254)
    zomato_url: HttpUrl | None = None
    swiggy_url: HttpUrl | None = None
    menu_image: HttpUrl | None = None

    @model_validator(mode="after")
    def _photos_from_our_storage(self):
        urls = list(self.images)

        if self.image and str(self.image) not in urls:
            urls.append(str(self.image))

        if len(urls) > 5:
            raise ValueError("at most 5 photos")

        prefix = get_settings().cloudinary_url_prefix

    # Validate restaurant photos
        for url in urls:
            if prefix and not url.startswith(prefix):
                raise ValueError("photos must be uploaded through Food Atlas")

    # Validate menu image separately (not counted among restaurant photos)
        if self.menu_image:
            menu_url = str(self.menu_image)
            if prefix and not menu_url.startswith(prefix):
                raise ValueError("menu photo must be uploaded through Food Atlas")

        self.images = urls
        return self

    @field_validator("name", "description", "cuisine", "category", "address", "phone", "hours")
    @classmethod
    def _no_control_chars(cls, v: str) -> str:
        if _CONTROL_CHARS.search(v):
            raise ValueError("contains invalid characters")
        return v

    @field_validator("phone")
    @classmethod
    def _phone_shape(cls, v: str) -> str:
        if not _PHONE.fullmatch(v):
            raise ValueError("phone may only contain digits, spaces and + - ( ) .")
        return v


class RejectIn(BaseModel):
    """The reason is shown to the person who submitted the place, so keep it polite."""

    model_config = ConfigDict(str_strip_whitespace=True)
    reason: str = Field(min_length=3, max_length=500)

    @field_validator("reason")
    @classmethod
    def _no_control_chars(cls, v: str) -> str:
        if _CONTROL_CHARS.search(v):
            raise ValueError("contains invalid characters")
        return v
