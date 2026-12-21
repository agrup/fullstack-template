import os
from dataclasses import dataclass

import firebase_admin
from firebase_admin import auth as firebase_auth, exceptions as firebase_exceptions

from src.core.config import settings


@dataclass(frozen=True, slots=True)
class AuthPayload:
    uid: str
    email: str | None = None


class InvalidTokenError(Exception):
    """The bearer token could not be verified."""


def _firebase_app() -> firebase_admin.App:
    try:
        return firebase_admin.get_app()
    except ValueError:
        # firebase-admin reads the emulator host from os.environ, not from our Settings.
        if settings.firebase_auth_emulator_host:
            os.environ.setdefault("FIREBASE_AUTH_EMULATOR_HOST", settings.firebase_auth_emulator_host)
        # No explicit credential: Application Default Credentials in the cloud; the emulator needs none.
        return firebase_admin.initialize_app(options={"projectId": settings.firebase_project_id})


def verify_id_token(token: str) -> AuthPayload:
    """Verify a Firebase ID token and return who it belongs to."""
    try:
        claims = firebase_auth.verify_id_token(token, app=_firebase_app())
    except (ValueError, firebase_exceptions.FirebaseError) as error:
        raise InvalidTokenError(str(error)) from error
    return AuthPayload(uid=str(claims["uid"]), email=claims.get("email"))
