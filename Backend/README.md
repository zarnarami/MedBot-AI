# MedBot-AI Backend (FastAPI + Firebase + Gemini AI)

## Setup (Windows)
```powershell
cd Backend
copy .env.example .env
# Edit .env and set FIREBASE_CREDENTIALS_PATH, FIREBASE_STORAGE_BUCKET, GEMINI_API_KEY
.\.venv\Scripts\uvicorn.exe app.main:app --host 127.0.0.1 --port 8000 --reload
```

## Swagger Docs
- http://127.0.0.1:8000/docs

## Tests
```powershell
cd Backend
.\.venv\Scripts\python.exe -m pytest tests/test_api.py -v
```
