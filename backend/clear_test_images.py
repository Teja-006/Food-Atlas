"""Remove old test photos from restaurants.

Only photos hosted on Food Atlas's own Cloudinary account are kept. Everything else
(links to other websites) is removed, and those restaurants show the placeholder instead.

Run from the backend folder:
    python clear_test_images.py           # dry run: shows what would change
    python clear_test_images.py --apply   # makes the change
"""
import sys

from app.config import get_settings
from app.db import restaurants


def main() -> int:
    apply = "--apply" in sys.argv
    prefix = get_settings().cloudinary_url_prefix
    if not prefix:
        print("Set CLOUDINARY_CLOUD_NAME in backend\\.env first. Only Cloudinary photos are kept.")
        return 1

    changed = unchanged = 0
    for doc in restaurants.find({}, {"name": 1, "images": 1, "menu_image": 1}):
        images = doc.get("images") or []
        keep = [u for u in images if isinstance(u, str) and u.startswith(prefix)]
        menu = doc.get("menu_image")
        keep_menu = menu if isinstance(menu, str) and menu.startswith(prefix) else None
        if keep == images and keep_menu == menu:
            unchanged += 1
            continue
        changed += 1
        print(f"{doc.get('name', '?')}: {len(images) - len(keep)} photo(s) removed")
        if apply:
            restaurants.update_one(
                {"_id": doc["_id"]},
                {"$set": {"images": keep, "menu_image": keep_menu}},
            )

    verb = "updated" if apply else "would be updated (dry run, nothing saved)"
    print(f"\n{changed} restaurant(s) {verb}. {unchanged} unchanged.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
