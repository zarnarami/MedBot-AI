# MedBot-AI API Reference

Base URL: `http://127.0.0.1:8000` (Android Emulator: `http://10.0.2.2:8000`)

- `GET /health` — Backend, Firebase, and Gemini configuration status
- `POST /api/v1/auth/register` — Register user in Firebase Auth + Firestore `users`
- `POST /api/v1/auth/login` — Firebase ID token guidance
- `GET / PUT /api/v1/users/me` — Authenticated user profile
- `GET / PUT /api/v1/health-profile` — Authenticated health profile
- `POST /api/v1/symptoms/analyze` — Save to `symptoms` + Gemini AI analysis
- `POST /api/v1/ai/chat` — Save to `consultations` + Gemini AI reply
- `GET /api/v1/home-remedies` — Home remedies
- `GET /api/v1/medical-suggestions` — Medical suggestions
- `GET /api/v1/medical-history` — User `symptoms`, `consultations`, `appointments`
- `GET /api/v1/doctors` & `GET /api/v1/doctors/{id}` — Verified doctors
- `POST /api/v1/appointments`, `GET /api/v1/appointments`, `PATCH /api/v1/appointments/{id}/cancel`
- `GET /api/v1/notifications`, `GET /api/v1/medical-records`, `PUT /api/v1/preferences/language`
- `GET /api/v1/admin/overview`, `PATCH /api/v1/admin/doctors/{id}/verify` (Admin role)
