from typing import Any
from fastapi import Depends, FastAPI, HTTPException, Query, status
from fastapi.middleware.cors import CORSMiddleware
from firebase_admin import auth as fb_auth
from .ai_service import ai_service
from .auth_middleware import get_current_user, require_role
from .config import settings
from .firebase_service import firebase_service
from .schemas import (
    AIChatRequest,
    AppointmentCreateRequest,
    DoctorRegisterRequest,
    DoctorVerificationRequest,
    HealthProfilePayload,
    LanguagePreferenceRequest,
    LoginRequest,
    RegisterRequest,
    SymptomSubmission,
    UserProfileUpdate,
)

app = FastAPI(
    title=settings.app_name,
    version="1.0.0",
    description="MedBot-AI Healthcare Backend API (FastAPI + Firebase + Gemini AI)",
    docs_url="/docs",
    redoc_url="/redoc",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


def _require_firebase():
    if not firebase_service.is_ready:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=firebase_service.init_error or "Firebase is not configured.",
        )
    return firebase_service.db


@app.get("/health", tags=["System"])
def health_check() -> dict[str, Any]:
    return {
        "status": "ok",
        "firebase_configured": firebase_service.is_ready,
        "firebase_message": firebase_service.init_error,
        "ai_configured": ai_service.is_ready,
        "ai_message": None if ai_service.is_ready else "GEMINI_API_KEY not configured",
    }


# 1. User Registration API
@app.post("/api/v1/auth/register", tags=["Authentication"], status_code=201)
def register_user(payload: RegisterRequest) -> dict[str, Any]:
    db = _require_firebase()
    try:
        user_record = fb_auth.create_user(
            email=payload.email,
            password=payload.password,
            display_name=payload.full_name,
        )
        fb_auth.set_custom_user_claims(user_record.uid, {"role": "user"})
        now = firebase_service.now_iso()
        db.collection("users").document(user_record.uid).set(
            {
                "uid": user_record.uid,
                "full_name": payload.full_name,
                "email": payload.email,
                "mobile": payload.mobile,
                "dob": payload.dob,
                "age": payload.age,
                "gender": payload.gender,
                "role": "user",
                "created_at": now,
                "updated_at": now,
            }
        )
        return {"uid": user_record.uid, "email": payload.email, "role": "user"}
    except Exception as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


# 2. User Authentication API (token verification / session info)
@app.post("/api/v1/auth/login", tags=["Authentication"])
def login_info(payload: LoginRequest) -> dict[str, Any]:
    _require_firebase()
    return {
        "message": "Authenticate with Firebase Client SDK (Flutter/Angular) and pass the Firebase ID Token in Authorization: Bearer <token>.",
        "email": payload.email,
    }


# 3. User Profile API
@app.get("/api/v1/users/me", tags=["Users"])
def get_my_profile(user: dict[str, Any] = Depends(get_current_user)) -> dict[str, Any]:
    db = _require_firebase()
    doc = db.collection("users").document(user["uid"]).get()
    if not doc.exists:
        raise HTTPException(status_code=404, detail="User profile not found.")
    return doc.to_dict() or {}


@app.put("/api/v1/users/me", tags=["Users"])
def update_my_profile(
    payload: UserProfileUpdate,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    data = payload.model_dump()
    data["updated_at"] = firebase_service.now_iso()
    db.collection("users").document(user["uid"]).set(data, merge=True)
    return {"status": "updated", "profile": data}


# 4. Health Information API
@app.get("/api/v1/health-profile", tags=["Health Profile"])
def get_health_profile(user: dict[str, Any] = Depends(get_current_user)) -> dict[str, Any]:
    db = _require_firebase()
    doc = db.collection("health_profiles").document(user["uid"]).get()
    return doc.to_dict() if doc.exists else {}


@app.put("/api/v1/health-profile", tags=["Health Profile"])
def upsert_health_profile(
    payload: HealthProfilePayload,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    data = payload.model_dump()
    data["uid"] = user["uid"]
    data["updated_at"] = firebase_service.now_iso()
    db.collection("health_profiles").document(user["uid"]).set(data, merge=True)
    return {"status": "saved", "health_profile": data}


# 5. Symptom Submission API & 6. Symptom Analysis API
@app.post("/api/v1/symptoms/analyze", tags=["Symptoms & AI"])
def submit_and_analyze_symptoms(
    payload: SymptomSubmission,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    if not ai_service.is_ready:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="GEMINI_API_KEY is not configured.",
        )
    hp_doc = db.collection("health_profiles").document(user["uid"]).get()
    hp = hp_doc.to_dict() if hp_doc.exists else None

    now = firebase_service.now_iso()
    report_ref = db.collection("symptoms").document()
    report_data = payload.model_dump()
    report_data.update(
        {
            "symptomId": report_ref.id,
            "userId": user["uid"],
            "createdAt": now,
        }
    )
    report_ref.set(report_data)

    analysis = ai_service.analyze_symptoms(
        problem=payload.problem,
        symptoms=payload.symptoms,
        duration=payload.duration,
        severity=payload.severity,
        additional_info=payload.additional_info,
        health_profile=hp,
        language=payload.language,
    )
    analysis_ref = db.collection("ai_analysis").document()
    analysis_doc = {
        "id": analysis_ref.id,
        "uid": user["uid"],
        "symptom_report_id": report_ref.id,
        **analysis,
        "created_at": now,
    }
    analysis_ref.set(analysis_doc)
    return {"report": report_data, "analysis": analysis_doc}


# 7. AI Chat API
@app.post("/api/v1/ai/chat", tags=["Symptoms & AI"])
def ai_chat(
    payload: AIChatRequest,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    if not ai_service.is_ready:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="GEMINI_API_KEY is not configured.",
        )
    hp_doc = db.collection("health_profiles").document(user["uid"]).get()
    hp = hp_doc.to_dict() if hp_doc.exists else None
    result = ai_service.chat(
        message=payload.message,
        language=payload.language,
        health_profile=hp,
    )
    now = firebase_service.now_iso()
    conv_ref = db.collection("consultations").document()
    conv_ref.set(
        {
            "consultationId": conv_ref.id,
            "userId": user["uid"],
            "user_message": payload.message,
            "AIRecommendations": result["reply"],
            "language": payload.language,
            "consultationDate": now,
            "status": "completed",
        }
    )
    return result


# 8. Home Remedies API
@app.get("/api/v1/home-remedies", tags=["Guidance"])
def get_home_remedies(user: dict[str, Any] = Depends(get_current_user)) -> list[dict[str, Any]]:
    db = _require_firebase()
    docs = db.collection("home_remedies").stream()
    return [d.to_dict() for d in docs]


# 9. Medical Suggestions API
@app.get("/api/v1/medical-suggestions", tags=["Guidance"])
def get_medical_suggestions(user: dict[str, Any] = Depends(get_current_user)) -> list[dict[str, Any]]:
    db = _require_firebase()
    docs = db.collection("medical_suggestions").stream()
    return [d.to_dict() for d in docs]


# 10. Medical History API
@app.get("/api/v1/medical-history", tags=["History & Records"])
def get_medical_history(user: dict[str, Any] = Depends(get_current_user)) -> dict[str, Any]:
    db = _require_firebase()
    uid = user["uid"]
    symptoms = [d.to_dict() for d in db.collection("symptoms").where("userId", "==", uid).stream()]
    chats = [d.to_dict() for d in db.collection("consultations").where("userId", "==", uid).stream()]
    appts = [d.to_dict() for d in db.collection("appointments").where("userId", "==", uid).stream()]
    return {"symptoms": symptoms, "consultations": chats, "appointments": appts}


# 11. Doctor Search API (only verified doctors)
@app.get("/api/v1/doctors", tags=["Doctors"])
def search_doctors(
    specialization: str | None = Query(default=None),
    location: str | None = Query(default=None),
) -> list[dict[str, Any]]:
    db = _require_firebase()
    query = db.collection("doctors").where("verified", "==", True)
    docs = [d.to_dict() for d in query.stream()]
    if specialization:
        docs = [d for d in docs if d.get("specialization", "").lower() == specialization.lower()]
    if location:
        docs = [d for d in docs if d.get("location", "").lower() == location.lower()]
    return docs


# 12. Doctor Details API
@app.get("/api/v1/doctors/{doctor_id}", tags=["Doctors"])
def get_doctor_details(doctor_id: str) -> dict[str, Any]:
    db = _require_firebase()
    doc = db.collection("doctors").document(doctor_id).get()
    if not doc.exists or not (doc.to_dict() or {}).get("verified", False):
        raise HTTPException(status_code=404, detail="Verified doctor not found.")
    return doc.to_dict() or {}


@app.post("/api/v1/doctors/register", tags=["Doctors"], status_code=201)
def register_doctor(
    payload: DoctorRegisterRequest,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    now = firebase_service.now_iso()
    doc_ref = db.collection("doctors").document(user["uid"])
    data = payload.model_dump()
    data.update({"id": doc_ref.id, "verified": False, "created_at": now, "updated_at": now})
    doc_ref.set(data)
    return data


# 13. Appointment Booking API (prevents duplicate bookings)
@app.post("/api/v1/appointments", tags=["Appointments"], status_code=201)
def book_appointment(
    payload: AppointmentCreateRequest,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    doc = db.collection("doctors").document(payload.doctor_id).get()
    if not doc.exists or not (doc.to_dict() or {}).get("verified", False):
        raise HTTPException(status_code=404, detail="Verified doctor not found.")

    existing = (
        db.collection("appointments")
        .where("doctor_id", "==", payload.doctor_id)
        .where("date", "==", payload.date)
        .where("time_slot", "==", payload.time_slot)
        .where("status", "==", "confirmed")
        .stream()
    )
    if any(True for _ in existing):
        raise HTTPException(status_code=409, detail="Selected time slot is already booked.")

    now = firebase_service.now_iso()
    appt_ref = db.collection("appointments").document()
    data = payload.model_dump()
    data.update(
        {
            "appointmentId": appt_ref.id,
            "userId": user["uid"],
            "status": "confirmed",
            "createdAt": now,
            "updatedAt": now,
        }
    )
    appt_ref.set(data)
    return data


# 14. Appointment Cancellation API
@app.patch("/api/v1/appointments/{appointment_id}/cancel", tags=["Appointments"])
def cancel_appointment(
    appointment_id: str,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    ref = db.collection("appointments").document(appointment_id)
    snap = ref.get()
    if not snap.exists:
        raise HTTPException(status_code=404, detail="Appointment not found.")
    data = snap.to_dict() or {}
    if data.get("uid") != user["uid"] and user.get("role") != "admin":
        raise HTTPException(status_code=403, detail="Not authorized to cancel this appointment.")
    ref.update({"status": "cancelled", "updated_at": firebase_service.now_iso()})
    return {"id": appointment_id, "status": "cancelled"}


# 15. Appointment History API
@app.get("/api/v1/appointments", tags=["Appointments"])
def list_appointments(user: dict[str, Any] = Depends(get_current_user)) -> list[dict[str, Any]]:
    db = _require_firebase()
    docs = db.collection("appointments").where("userId", "==", user["uid"]).stream()
    return [d.to_dict() for d in docs]


# 16. Notifications API
@app.get("/api/v1/notifications", tags=["Notifications"])
def list_notifications(user: dict[str, Any] = Depends(get_current_user)) -> list[dict[str, Any]]:
    db = _require_firebase()
    docs = db.collection("notifications").where("uid", "==", user["uid"]).stream()
    return [d.to_dict() for d in docs]


# 17. Language Preferences API
@app.put("/api/v1/preferences/language", tags=["Preferences"])
def set_language_preference(
    payload: LanguagePreferenceRequest,
    user: dict[str, Any] = Depends(get_current_user),
) -> dict[str, Any]:
    db = _require_firebase()
    db.collection("user_preferences").document(user["uid"]).set(
        {"language": payload.language, "updated_at": firebase_service.now_iso()},
        merge=True,
    )
    return {"language": payload.language}


# 18. Medical Records API
@app.get("/api/v1/medical-records", tags=["History & Records"])
def list_medical_records(user: dict[str, Any] = Depends(get_current_user)) -> list[dict[str, Any]]:
    db = _require_firebase()
    docs = db.collection("medical_records").where("uid", "==", user["uid"]).stream()
    return [d.to_dict() for d in docs]


# 19. Admin Management API
@app.get("/api/v1/admin/overview", tags=["Admin"])
def admin_overview(
    admin: dict[str, Any] = Depends(require_role("admin")),
) -> dict[str, Any]:
    db = _require_firebase()
    users_count = sum(1 for _ in db.collection("users").stream())
    doctors_count = sum(1 for _ in db.collection("doctors").stream())
    appointments_count = sum(1 for _ in db.collection("appointments").stream())
    return {
        "users_count": users_count,
        "doctors_count": doctors_count,
        "appointments_count": appointments_count,
        "ai_configured": ai_service.is_ready,
    }


# 20. Doctor Verification API
@app.patch("/api/v1/admin/doctors/{doctor_id}/verify", tags=["Admin"])
def verify_doctor(
    doctor_id: str,
    payload: DoctorVerificationRequest,
    admin: dict[str, Any] = Depends(require_role("admin")),
) -> dict[str, Any]:
    db = _require_firebase()
    ref = db.collection("doctors").document(doctor_id)
    if not ref.get().exists:
        raise HTTPException(status_code=404, detail="Doctor not found.")
    ref.update(
        {
            "verified": payload.verified,
            "verification_notes": payload.notes,
            "updated_at": firebase_service.now_iso(),
        }
    )
    return {"doctor_id": doctor_id, "verified": payload.verified}
