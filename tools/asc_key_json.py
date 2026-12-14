#!/usr/bin/env python3
"""Writes the App Store Connect API key of the Codemagic integration as the JSON
file fastlane reads (--api_key_path). Usage: asc_key_json.py <output file>

The private key arrives in APP_STORE_CONNECT_PRIVATE_KEY in more than one shape
(PEM, PEM with its line ends written as \\n, base64 of the PEM, bare base64 body):
all are brought back to a PEM. Nothing of the key is printed."""
import base64
import json
import os
import re
import sys

BEGIN, END = "-----BEGIN PRIVATE KEY-----", "-----END PRIVATE KEY-----"


def pem(raw: str) -> str:
    key = raw.strip().replace("\\n", "\n").replace("\r", "")
    if "BEGIN" not in key:
        try:
            decoded = base64.b64decode(key, validate=False).decode("ascii")
        except (ValueError, UnicodeDecodeError):
            decoded = ""
        if "BEGIN" in decoded:
            key = decoded.strip()
    body = re.sub(r"-----[A-Z ]+-----", "", key)
    body = re.sub(r"\s+", "", body)
    lines = [body[i:i + 64] for i in range(0, len(body), 64)]
    return "\n".join([BEGIN, *lines, END]) + "\n"


def resolve(value: str) -> str:
    """Codemagic hands a value over as itself, as @file:<path> or as @env:<NAME>."""
    for _ in range(3):
        if value.startswith("@file:"):
            value = open(os.path.expanduser(value[6:])).read()
        elif value.startswith("@env:"):
            value = os.environ[value[5:]]
        elif "BEGIN" not in value and len(value) < 200 and os.path.isfile(os.path.expanduser(value.strip())):
            value = open(os.path.expanduser(value.strip())).read()
        else:
            break
    return value


def main() -> None:
    first = os.environ["APP_STORE_CONNECT_PRIVATE_KEY"]
    shape = ("@file" if first.startswith("@file:") else "@env" if first.startswith("@env:")
             else "path" if first.startswith(("/", "~")) else "value")
    print(f"variable: {len(first)} characters, shape {shape}")
    raw = resolve(first)
    print(f"key as received: {len(raw)} characters, {raw.count(chr(10))} line ends, "
          f"header {'present' if 'BEGIN' in raw else 'absent'}")
    with open(sys.argv[1], "w") as out:
        json.dump({"key_id": os.environ["APP_STORE_CONNECT_KEY_IDENTIFIER"],
                   "issuer_id": os.environ["APP_STORE_CONNECT_ISSUER_ID"],
                   "key": pem(raw), "in_house": False}, out)
    os.chmod(sys.argv[1], 0o600)


if __name__ == "__main__":
    main()
