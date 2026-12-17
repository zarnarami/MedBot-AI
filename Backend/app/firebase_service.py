from datetime import datetime, timezone
from typing import Any
import firebase_admin
from firebase_admin import auth, credentials, firestore, storage
from .config import settings


class FirebaseService:
    """Manages Firebase Admin SDK (Auth, Firestore, Storage) without fake credentials."""

    def __init__(self) -> None:
        self._initialized = False
        self._db = None
        self._bucket = None
        self.init_error: str | None = None
        self._try_init()

    def _try_init(self) -> None:
        if not settings.is_firebase_configured:
            self.init_error = (
                "Firebase credentials not configured. Set FIREBASE_CREDENTIALS_PATH in Backend/.env."
            )
            return
        try:
            if not firebase_admin._apps:
                cred = credentials.Certificate(settings.firebase_credentials_path)
                options: dict[str, Any] = {}
                if settings.firebase_storage_bucket:
                    options["storageBucket"] = settings.firebase_storage_bucket
                firebase_admin.initialize_app(cred, options or None)
            self._db = firestore.client()
            if settings.firebase_storage_bucket:
                self._bucket = storage.bucket()
            self._initialized = True
            self.init_error = None
        except Exception as exc:  # pragma: no cover
            self.init_error = f"Firebase initialization failed: {exc}"
            self._initialized = False

    @property
    def is_ready(self) -> bool:
        return self._initialized and self._db is not None

    @property
    def db(self):
        if not self.is_ready:
            raise RuntimeError(self.init_error or "Firebase is not configured.")
        return self._db

    @property
    def bucket(self):
        if not self._bucket:
            raise RuntimeError("Firebase Storage bucket is not configured.")
        return self._bucket

    def verify_token(self, id_token: str) -> dict[str, Any]:
        if not self.is_ready:
            raise RuntimeError(self.init_error or "Firebase Auth is not configured.")
        return auth.verify_id_token(id_token)

    @staticmethod
    def now_iso() -> str:
        return datetime.now(timezone.utc).isoformat()


firebase_service = FirebaseService()
