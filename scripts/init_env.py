"""Create .env from .env.example and fill in generated secrets.

Run by start.bat. An existing .env is kept; only placeholder values are replaced,
so secrets that are already set never change.
"""

import base64
import os
import re
import secrets
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ENV = ROOT / ".env"
EXAMPLE = ROOT / ".env.example"

GENERATORS = {
    "JWT_SECRET_KEY": lambda: secrets.token_urlsafe(64),
    "ENCRYPTION_KEYS": lambda: "k1:" + base64.b64encode(os.urandom(32)).decode(),
    "POSTGRES_PASSWORD": lambda: secrets.token_hex(24),
}


def main() -> None:
    created = not ENV.exists()
    text = (EXAMPLE if created else ENV).read_text(encoding="utf-8")
    filled = []
    for name, generate in GENERATORS.items():
        pattern = re.compile(rf"^{name}=(.*)$", re.MULTILINE)
        match = pattern.search(text)
        if match and (not match.group(1).strip() or "replace-with" in match.group(1)):
            text = pattern.sub(lambda _: f"{name}={generate()}", text, count=1)
            filled.append(name)
    if created or filled:
        ENV.write_text(text, encoding="utf-8")
    if created:
        print("  Created .env with newly generated secrets.")
    elif filled:
        print(f"  Generated values for: {', '.join(filled)}")
    else:
        print("  .env already configured.")


if __name__ == "__main__":
    main()
