"""Derive local Xcode OAuth settings from FlutterFire's ignored iOS plist."""

from pathlib import Path
import argparse
import plistlib
import re


def configure(root: Path, *, require_maps: bool = False) -> None:
    source = root / "ios/Runner/GoogleService-Info.plist"
    with source.open("rb") as handle:
        options = plistlib.load(handle)
    if options.get("BUNDLE_ID") != "cat.fiveguys.aprop":
        raise ValueError("Firebase iOS bundle must be cat.fiveguys.aprop")
    client = options.get("CLIENT_ID", "")
    reversed_client = options.get("REVERSED_CLIENT_ID", "")
    if not isinstance(client, str) or not re.fullmatch(
        r"[A-Za-z0-9_-]+\.apps\.googleusercontent\.com", client
    ):
        raise ValueError("Firebase plist is missing a valid iOS Google OAuth client")
    if reversed_client != ".".join(reversed(client.split("."))):
        raise ValueError("Firebase plist has an invalid reversed OAuth client")
    if require_maps:
        maps = root / "ios/Flutter/Maps.xcconfig"
        if not maps.exists() or not re.search(
            r"^\s*GOOGLE_MAPS_API_KEY\s*=\s*[A-Za-z0-9_-]+\s*$",
            maps.read_text(encoding="utf-8"), re.MULTILINE,
        ):
            raise ValueError("Configure the iOS Maps key in ignored ios/Flutter/Maps.xcconfig before exporting")
    target = root / "ios/Flutter/Firebase.xcconfig"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(
        "// Generated locally by tool/configure_ios_firebase.py; do not commit.\n"
        f"GOOGLE_IOS_CLIENT_ID = {client}\n"
        f"GOOGLE_REVERSED_CLIENT_ID = {reversed_client}\n",
        encoding="utf-8",
    )


def main(root: Path) -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-maps", action="store_true")
    args = parser.parse_args()
    try:
        configure(root, require_maps=args.require_maps)
    except (OSError, ValueError, plistlib.InvalidFileException) as error:
        raise SystemExit(f"iOS Firebase setup failed: {error}") from error
    print("Local iOS OAuth settings generated. No credentials were printed.")


if __name__ == "__main__":
    main(Path(__file__).resolve().parent.parent)
