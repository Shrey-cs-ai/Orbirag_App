"""
FastAPI dependencies: get_current_user, require_admin.
"""

from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from database import get_db
from models import User
from services import auth_service, firebase_admin_service, user_service

bearer = HTTPBearer(auto_error=False)


def get_current_user(
    creds: HTTPAuthorizationCredentials | None = Depends(bearer),
    db: Session = Depends(get_db),
) -> User:
    if not creds or not creds.credentials:
        raise HTTPException(status_code=401, detail="Not authenticated")

    token = creds.credentials.strip()
    if not token:
        raise HTTPException(status_code=401, detail="Not authenticated")

    # 1. Try internal JWT token (admin / local auth)
    payload = auth_service.decode_token(token)
    if payload and payload.get("sub"):
        user = user_service.get_by_id(db, payload["sub"])
        if not user or not user.is_active:
            raise HTTPException(status_code=401, detail="User not found or inactive")
        return user

    # 2. Try Firebase ID token (student / mobile app auth)
    claims = firebase_admin_service.verify_firebase_token(token)
    if claims:
        uid = claims.get("uid") or claims.get("user_id") or claims.get("sub")
        if not uid:
            raise HTTPException(status_code=401, detail="Invalid Firebase token")
        email = claims.get("email")
        display_name = claims.get("name")
        photo_url = claims.get("picture")
        firebase_info = claims.get("firebase") or {}
        provider = (
            firebase_info.get("sign_in_provider", "unknown")
            if isinstance(firebase_info, dict)
            else "unknown"
        )
        user = user_service.upsert_user_from_firebase(
            db,
            firebase_uid=uid,
            email=email,
            display_name=display_name,
            provider=provider,
            photo_url=photo_url,
        )
        if not user or not user.is_active:
            raise HTTPException(status_code=401, detail="User not found or inactive")
        user._verified_uid = uid
        user._verified_email = email
        return user

    raise HTTPException(status_code=401, detail="Invalid or expired token")


def require_admin(user: User = Depends(get_current_user)) -> User:
    if user.role != "admin":
        raise HTTPException(status_code=403, detail="Admin access required")
    return user