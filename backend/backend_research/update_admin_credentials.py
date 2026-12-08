"""Update the seeded admin login without recreating the database."""
import os
from pathlib import Path

from_env = Path(__file__).resolve().parent / ".env"
if not from_env.is_file():
    raise FileNotFoundError(f".env not found at {from_env}")

with from_env.open(encoding="utf-8") as env_file:
    for line in env_file:
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            key, value = line.split("=", 1)
            os.environ[key.strip()] = value.strip()

from database import SessionLocal
from models.admin_models import AdminUser
from services.admin_auth import hash_password

OLD_EMAIL = "admin@orbirag.local"
NEW_EMAIL = "orbiragadmin386@gmail.com"
NEW_PASSWORD = "orbirag@135"

with SessionLocal.begin() as db:
    admins = (
        db.query(AdminUser)
        .filter(AdminUser.email.in_((OLD_EMAIL, NEW_EMAIL)))
        .all()
    )
    if not admins:
        raise RuntimeError(
            f"No admin record found with either {OLD_EMAIL} or {NEW_EMAIL}"
        )
    if len(admins) > 1:
        raise RuntimeError(
            f"Both {OLD_EMAIL} and {NEW_EMAIL} exist; resolve the duplicate admin records first"
        )

    admin = admins[0]
    admin.email = NEW_EMAIL
    admin.password_hash = hash_password(NEW_PASSWORD)

print(f"Updated admin credentials for {NEW_EMAIL}")
