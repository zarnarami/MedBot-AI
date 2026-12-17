# System Architecture

- **Client Apps**:
  - `Frontend/Flutter_App`: Cross-platform mobile/web app (Material 3, Medical Blue & White, EN/HI/GU localization).
  - `Frontend/Angular_Admin`: Responsive admin dashboard (Medical Blue & White, sidebar navigation, role-based access).
- **Backend (`Backend/app/`)**:
  - FastAPI REST API on `http://127.0.0.1:8000`.
  - Firebase Admin SDK for token verification, Firestore persistence, and Storage.
  - Gemini AI (`google-genai`) for symptom analysis and multilingual health chat with strict medical safety guardrails.
