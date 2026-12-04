"""Upload the app's bundled photos to Cloudinary and write their links into the app.

Run from the Flutter project folder:
    python scripts/upload_app_images.py

It uses the unsigned upload preset 'food-atlas' (public, no secrets needed), uploads into
the folder food-atlas/app, and rewrites lib/core/config/app_images.dart with the links.
After it succeeds you can delete assets/images/charminar.png so it is no longer bundled.
"""
import json
import pathlib
import re
import sys
import urllib.request
import uuid

CLOUD = "hpqx9xjh"
PRESET = "food-atlas"
FOLDER = "food-atlas/app"
ENDPOINT = f"https://api.cloudinary.com/v1_1/{CLOUD}/image/upload"

IMAGES = {
    "charminar": pathlib.Path("assets/images/charminar.png"),
}
CONFIG = pathlib.Path("lib/core/config/app_images.dart")


def upload(path: pathlib.Path) -> str:
    boundary = uuid.uuid4().hex
    body = bytearray()

    def field(name: str, value: str) -> None:
        body.extend(f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"\r\n\r\n{value}\r\n'.encode())

    field("upload_preset", PRESET)
    field("folder", FOLDER)
    field("public_id", path.stem)
    mime = "image/png" if path.suffix.lower() == ".png" else "image/jpeg"
    body.extend(
        f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="{path.name}"\r\n'
        f"Content-Type: {mime}\r\n\r\n".encode()
    )
    body.extend(path.read_bytes())
    body.extend(f"\r\n--{boundary}--\r\n".encode())

    request = urllib.request.Request(
        ENDPOINT,
        data=bytes(body),
        headers={"Content-Type": f"multipart/form-data; boundary={boundary}"},
    )
    with urllib.request.urlopen(request, timeout=120) as response:
        return json.loads(response.read())["secure_url"]


def main() -> int:
    if not CONFIG.parent.exists():
        print("Run this from the Flutter project folder (the one containing lib/).")
        return 1

    links = {}
    for key, path in IMAGES.items():
        if not path.exists():
            print(f"skip {key}: {path} not found")
            continue
        print(f"uploading {path} ...")
        links[key] = upload(path)
        print(f"  -> {links[key]}")

    if not links:
        print("Nothing uploaded.")
        return 1

    text = CONFIG.read_text(encoding="utf-8")
    for key, url in links.items():
        camel = key  # the Dart field names match the keys above
        text, n = re.subn(rf"static const {camel} = '[^']*';", f"static const {camel} = '{url}';", text)
        if n != 1:
            print(f"could not update {camel} in {CONFIG}")
            return 1
    CONFIG.write_text(text, encoding="utf-8")
    print(f"Updated {CONFIG}. Restart the app (press R in the Flutter terminal).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
