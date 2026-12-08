import os
from pathlib import Path
from typing import List, Dict, Optional

_init_attempted = False
_initialized = False
_firebase_auth = None
_google_request = None
_FIREBASE_PROJECT_ID = os.getenv("FIREBASE_PROJECT_ID", "orbirag-2816b")


def _ensure_initialized():
    global _init_attempted, _initialized, _firebase_auth
    if _firebase_auth is not None:
        return
    if _init_attempted:
        return
    _init_attempted = True

    try:
        import firebase_admin
        from firebase_admin import credentials, auth as fb_auth

        # Search possible locations for service account credentials
        base_dir = Path(__file__).resolve().parent.parent
        candidates = [
            os.getenv("FIREBASE_SERVICE_ACCOUNT"),
            os.getenv("FIREBASE_CREDENTIALS_PATH"),
            os.getenv("GOOGLE_APPLICATION_CREDENTIALS"),
            str(base_dir / "firebase-service-account.json"),
            str(base_dir.parent / "firebase-service-account.json"),
            str(Path.cwd() / "firebase-service-account.json"),
        ]

        cred_path = None
        for candidate in candidates:
            if candidate:
                p = Path(candidate)
                if p.exists() and p.stat().st_size > 0:
                    cred_path = p
                    break

        if not cred_path:
            print(f"[FirebaseAdmin] No service account found at {base_dir / 'firebase-service-account.json'}")
            _initialized = True
            _firebase_auth = None
            return

        if not firebase_admin._apps:
            cred = credentials.Certificate(str(cred_path))
            firebase_admin.initialize_app(cred)

        _firebase_auth = fb_auth
        _initialized = True
        print("[FirebaseAdmin] Ready")
    except Exception as e:
        print(f"[FirebaseAdmin] Init failed: {e}")
        _initialized = True
        _firebase_auth = None


def is_firebase_configured() -> bool:
    _ensure_initialized()
    return _firebase_auth is not None


def list_firebase_users(max_results: int = 500) -> List[Dict]:
    """
    Return a list of Firebase users as dicts with these fields:
    {
      "uid": str,
      "email": str | None,
      "display_name": str | None,
      "provider": str,          # e.g. "password", "google.com", "github.com"
      "disabled": bool,
      "created_at": str | None, # ISO 8601
      "last_sign_in": str | None,
      "photo_url": str | None,
    }
    """
    _ensure_initialized()
    if _firebase_auth is None:
        return []

    try:
        users: List[Dict] = []
        page = _firebase_auth.list_users()
        count = 0
        for u in page.iterate_all():
            providers = []
            try:
                if u.provider_data:
                    providers = [p.provider_id for p in u.provider_data]
            except Exception:
                pass

            users.append({
                "uid": u.uid,
                "email": u.email,
                "display_name": u.display_name,
                "provider": providers[0] if providers else "unknown",
                "disabled": bool(u.disabled),
                "created_at": (
                    u.user_metadata.creation_timestamp
                    if u.user_metadata else None
                ),
                "last_sign_in": (
                    u.user_metadata.last_sign_in_timestamp
                    if u.user_metadata else None
                ),
                "photo_url": u.photo_url,
            })
            count += 1
            if count >= max_results:
                break

        return users
    except Exception as e:
        print(f"[FirebaseAdmin] list_users failed: {e}")
        return []


def verify_firebase_token(id_token: str) -> Optional[Dict]:
    """
    Verify a Firebase ID token and return its decoded claims dict, or None if invalid.
    Uses firebase_admin when a service account is configured, otherwise falls back
    to Google's public OAuth2 Firebase token verification against the project ID.
    """
    if not id_token or not id_token.strip():
        return None
    token = id_token.strip()
    _ensure_initialized()

    if _firebase_auth is not None:
        try:
            return _firebase_auth.verify_id_token(token)
        except Exception as e:
            print(f"[FirebaseAdmin] verify_id_token failed: {e}")
            return None

    try:
        global _google_request
        from google.oauth2 import id_token as google_id_token
        from google.auth.transport import requests as google_requests

        if _google_request is None:
            _google_request = google_requests.Request()
        claims = google_id_token.verify_firebase_token(
            token, _google_request, audience=_FIREBASE_PROJECT_ID
        )
        return claims
    except Exception as e:
        print(f"[FirebaseAdmin] Public Firebase token verification failed: {e}")
        return None


# Initialize once on module load
_ensure_initialized()
