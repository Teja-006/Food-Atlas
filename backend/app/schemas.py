
import re

from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    HttpUrl,
    field_validator,
    model_validator,
)

from .config import get_settings

_CONTROL_CHARS = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]")
_PHONE = re.compile(r"[0-9+()\-\s.]*")


class SubmissionIn(BaseModel):
    """Restaurant submission. New places start unrated."""

    model_config = ConfigDict(str_strip_whitespace=True)

    name: str = Field(min_length=2, max_length=120)
    description: str = Field("", max_length=1000)

    # Multiple restaurant categories
    category: list[str] = Field(default_factory=list, max_length=10)

    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)

    address: str = Field("", max_length=250)
    phone: str = Field("", max_length=30)
    hours: str = Field("", max_length=60)

    # Restaurant photos
    images: list[str] = Field(default_factory=list, max_length=5)
    image: HttpUrl | None = None

    # Restaurant contact and ordering
    business_email: str = Field("", max_length=254)
    zomato_url: HttpUrl | None = None
    swiggy_url: HttpUrl | None = None
    menu_image: HttpUrl | None = None

    @field_validator(
        "image",
        "zomato_url",
        "swiggy_url",
        "menu_image",
        mode="before",
    )
    @classmethod
    def _empty_urls_to_none(cls, value):
        if value == "":
            return None
        return value

    @field_validator("category")
    @classmethod
    def _validate_categories(cls, values):
        cleaned = []

        for value in values:
            value = value.strip()

            if not value:
                continue

            if len(value) > 60:
                raise ValueError(
                    "category must be at most 60 characters"
                )

            if value not in cleaned:
                cleaned.append(value)

        if len(cleaned) > 10:
            raise ValueError("select at most 10 categories")

        return cleaned

    @model_validator(mode="after")
    def _photos_from_our_storage(self):
        urls = list(self.images)

        if self.image and str(self.image) not in urls:
            urls.append(str(self.image))

        if len(urls) > 5:
            raise ValueError("at most 5 photos")

        prefix = get_settings().cloudinary_url_prefix

        for url in urls:
            if prefix and not url.startswith(prefix):
                raise ValueError(
                    "photos must be uploaded through Food Atlas"
                )

        if self.menu_image:
            menu_url = str(self.menu_image)

            if prefix and not menu_url.startswith(prefix):
                raise ValueError(
                    "menu photo must be uploaded through Food Atlas"
                )

        self.images = urls
        return self

    @field_validator(
        "name",
        "description",
        "address",
        "phone",
        "hours",
        "business_email",
    )
    @classmethod
    def _no_control_chars(cls, value: str) -> str:
        if _CONTROL_CHARS.search(value):
            raise ValueError("contains invalid characters")
        return value

    @field_validator("phone")
    @classmethod
    def _phone_shape(cls, value: str) -> str:
        if not _PHONE.fullmatch(value):
            raise ValueError(
                "phone may only contain digits, spaces and + - ( ) ."
            )
        return value


class RejectIn(BaseModel):
    """Admin rejection request."""

    model_config = ConfigDict(str_strip_whitespace=True)

    reason: str = Field(min_length=3, max_length=500)

    @field_validator("reason")
    @classmethod
    def _no_control_chars(cls, value: str) -> str:
        if _CONTROL_CHARS.search(value):
            raise ValueError("contains invalid characters")
        return value
