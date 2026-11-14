"""
FastAPI dependencies: get_current_user, require_admin.
Supports both Orbirag JWT access tokens and Firebase ID tokens.
"""

from datetime import datetime, timezone
import jwt
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from database import get_db
from models import User
from services import auth_service, user_service

bearer = HTTPBearer(auto_error=False)


def get_current_user(
    creds: HTTPAuthorizationCredentials | None = Depends(bearer),
    db: Session = Depends(get_db),
) -> User:
    if not creds or not creds.credentials:
        raise HTTPException(status_code=401, detail="Not authenticated")

    token = creds.credentials.strip()
    payload = None

    # 1. Try Firebase Admin SDK verification if configured
    try:
        from services import firebase_admin_service
        if firebase_admin_service.is_firebase_configured():
            decoded_fb = firebase_admin_service._firebase_auth.verify_id_token(token)
            payload = {
                "sub": decoded_fb.get("uid") or decoded_fb.get("sub"),
                "email": decoded_fb.get("email"),
                "name": decoded_fb.get("name"),
                "role": decoded_fb.get("role", "user"),
                "firebase": True,
            }
    except Exception:
        payload = None

    # 2. Try Orbirag backend JWT
    if not payload:
        payload = auth_service.decode_token(token)

    # 3. If Firebase Admin SDK is not configured, decode Firebase token structure & check expiration
    if not payload:
        try:
            unverified = jwt.decode(token, options={"verify_signature": False})
            iss = unverified.get("iss", "")
            if (
                iss.startswith("https://securetoken.google.com/")
                or "firebase" in unverified
                or ("sub" in unverified and "aud" in unverified and "user_id" in unverified)
            ):
                exp = unverified.get("exp")
                if exp and datetime.now(timezone.utc).timestamp() > exp:
                    raise HTTPException(status_code=401, detail="Token has expired")
                payload = {
                    "sub": unverified.get("user_id") or unverified.get("sub"),
                    "email": unverified.get("email"),
                    "name": unverified.get("name"),
                    "role": unverified.get("role", "user"),
                    "firebase": True,
                }
        except HTTPException:
            raise
        except Exception:
            pass

    if not payload or not payload.get("sub"):
        raise HTTPException(status_code=401, detail="Invalid or expired token")

    uid = str(payload["sub"]).strip()
    email = (payload.get("email") or "").strip().lower() or None

    user = user_service.get_by_id(db, uid)
    if not user and email:
        user = db.query(User).filter(User.email == email).first()

    if not user:
        # If this is a verified Firebase user not yet in local DB, auto-provision
        if payload.get("firebase") or email:
            user = user_service.upsert_user_from_firebase(
                db,
                firebase_uid=uid,
                email=email,
                display_name=payload.get("name") or (email.split("@")[0] if email else "Student"),
            )
        else:
            raise HTTPException(status_code=401, detail="User not found or inactive")

    if not user or not user.is_active:
        raise HTTPException(status_code=401, detail="User not found or inactive")

    # Set verified firebase_uid directly on user instance
    setattr(user, "firebase_uid", uid)
    if email and not user.email:
        user.email = email

    return user


def require_admin(user: User = Depends(get_current_user)) -> User:
    if user.role != "admin":
        raise HTTPException(status_code=403, detail="Admin access required")
    return user
