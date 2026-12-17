# Security & Compliance

1. **Authentication**: Firebase ID Tokens verified via `firebase_admin.auth.verify_id_token`.
2. **Authorization**: Role-Based Access Control (`user`, `doctor`, `admin`) via `require_role(...)`.
3. **Secrets**: Never commit `.env` or Firebase service account JSON files to Git.
4. **Medical Safety**: AI responses include disclaimers, never diagnose, and never prescribe medications/dosages.
