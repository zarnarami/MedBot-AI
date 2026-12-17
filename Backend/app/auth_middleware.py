from typing import Any
from fastapi import Depends, Header, HTTPException, status
from .firebase_service import firebase_service


async def get_current_user(
    authorization: str | None = Header(default=None),
) -> dict[str, Any]:
    """Verifies Firebase Bearer ID token and returns decoded user claims."""
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing or invalid Authorization Bearer token.",
        )

    token = authorization.removeprefix("Bearer ").strip()
    if not firebase_service.is_ready:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=firebase_service.init_error or "Firebase Auth is not configured.",
        )

    try:
        decoded = firebase_service.verify_token(token)
        return decoded
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Invalid or expired Firebase token: {exc}",
        ) from exc


def require_role(*allowed_roles: str):
    """Role-based authorization dependency."""

    async def _role_checker(
        user: dict[str, Any] = Depends(get_current_user),
    ) -> dict[str, Any]:
        role = user.get("role", "user")
        if role not in allowed_roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Access denied. Required role: {', '.join(allowed_roles)}.",
            )
        return user

    return _role_checker
