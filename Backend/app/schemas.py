from pydantic import BaseModel, EmailStr, Field


class RegisterRequest(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    mobile: str = Field(min_length=10, max_length=20)
    dob: str
    age: int = Field(ge=1, le=120)
    gender: str
    password: str = Field(min_length=6)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=6)


class UserProfileUpdate(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    mobile: str = Field(min_length=10, max_length=20)
    dob: str
    age: int = Field(ge=1, le=120)
    gender: str


class HealthProfilePayload(BaseModel):
    full_name: str
    age: int = Field(ge=1, le=120)
    gender: str
    height_cm: str
    weight_kg: str
    blood_group: str = ""
    existing_conditions: str = ""
    allergies: str = ""
    current_medications: str = ""
    previous_history: str = ""


class SymptomSubmission(BaseModel):
    problem: str = Field(min_length=2)
    symptoms: str = Field(min_length=2)
    duration: str
    severity: str
    additional_info: str = ""
    language: str = "en"


class AIChatRequest(BaseModel):
    message: str = Field(min_length=1)
    language: str = "en"


class DoctorRegisterRequest(BaseModel):
    full_name: str
    email: EmailStr
    specialization: str
    qualification: str
    experience_years: int = Field(ge=0, le=80)
    clinic_name: str
    location: str
    consultation_fee: str
    availability_slots: list[str] = Field(default_factory=list)


class AppointmentCreateRequest(BaseModel):
    doctor_id: str
    date: str
    time_slot: str
    patient_name: str
    notes: str = ""


class LanguagePreferenceRequest(BaseModel):
    language: str = Field(pattern="^(en|hi|gu)$")


class DoctorVerificationRequest(BaseModel):
    verified: bool
    notes: str = ""
