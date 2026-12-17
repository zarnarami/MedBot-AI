# MedBot-AI System Documentation

Complete full-stack healthcare application with:
- **Flutter Mobile/Web App** (`Frontend/Flutter_App`)
- **Angular Admin Dashboard** (`Frontend/Angular_Admin`)
- **Python FastAPI Backend** (`Backend`)
- **Firebase** (Authentication, Cloud Firestore, Storage)
- **Gemini AI** (`google-genai`)

## Quick Start (Windows)

### 1. Backend (FastAPI)
```powershell
cd Backend
copy .env.example .env
# Add FIREBASE_CREDENTIALS_PATH and GEMINI_API_KEY in .env
.\.venv\Scripts\uvicorn.exe app.main:app --host 127.0.0.1 --port 8000 --reload
```
Swagger Docs: http://127.0.0.1:8000/docs

### 2. Angular Admin Dashboard
```powershell
cd Frontend/Angular_Admin
npm start
```
Admin URL: http://localhost:4200

### 3. Flutter Mobile App
```powershell
cd Frontend/Flutter_App
flutter pub get
flutter run
```
