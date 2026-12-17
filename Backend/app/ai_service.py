from typing import Any
from google import genai
from .config import settings

SAFETY_SYSTEM_PROMPT = """
You are MedBot-AI, a helpful healthcare information assistant.
STRICT MEDICAL SAFETY RULES:
1. Never provide a confirmed medical diagnosis.
2. Never prescribe medications or dosages.
3. Never recommend delaying emergency treatment.
4. Clearly highlight emergency warning signs if symptoms sound severe.
5. Always recommend consulting a qualified healthcare professional.
6. State clearly that AI guidance is not a replacement for a doctor.
7. Respond in the requested language: English ('en'), Hindi ('hi'), or Gujarati ('gu').
"""


class AIService:
    """Genuine Gemini AI integration via google-genai."""

    def __init__(self) -> None:
        self._client = (
            genai.Client(api_key=settings.gemini_api_key)
            if settings.is_ai_configured
            else None
        )

    @property
    def is_ready(self) -> bool:
        return self._client is not None

    def analyze_symptoms(
        self,
        *,
        problem: str,
        symptoms: str,
        duration: str,
        severity: str,
        additional_info: str = "",
        health_profile: dict[str, Any] | None = None,
        language: str = "en",
    ) -> dict[str, Any]:
        if not self.is_ready:
            raise RuntimeError(
                "GEMINI_API_KEY is not configured in Backend/.env. Cannot perform AI analysis."
            )

        profile_text = f"User Health Profile: {health_profile}" if health_profile else "No health profile provided."
        prompt = (
            f"{SAFETY_SYSTEM_PROMPT}\n"
            f"Target Language: {language}\n"
            f"{profile_text}\n"
            f"Health Problem: {problem}\n"
            f"Symptoms: {symptoms}\n"
            f"Duration: {duration}\n"
            f"Severity: {severity}\n"
            f"Additional Info: {additional_info}\n\n"
            "Provide:\n"
            "1. Symptom understanding & possible non-diagnostic causes\n"
            "2. Risk assessment (Low/Moderate/High)\n"
            "3. Safe home-care recommendations\n"
            "4. Recommended medical specialist\n"
            "5. Emergency warning signs to watch for\n"
            "6. Relevant follow-up questions"
        )
        response = self._client.models.generate_content(
            model=settings.gemini_model,
            contents=prompt,
        )
        return {
            "analysis": response.text or "",
            "model": settings.gemini_model,
            "language": language,
            "disclaimer": "AI guidance is not a replacement for a qualified doctor.",
        }

    def chat(
        self,
        *,
        message: str,
        language: str = "en",
        health_profile: dict[str, Any] | None = None,
    ) -> dict[str, Any]:
        if not self.is_ready:
            raise RuntimeError(
                "GEMINI_API_KEY is not configured in Backend/.env. Cannot generate AI chat response."
            )

        profile_text = f"User Health Profile: {health_profile}" if health_profile else ""
        prompt = (
            f"{SAFETY_SYSTEM_PROMPT}\n"
            f"Target Language: {language}\n"
            f"{profile_text}\n"
            f"User Message: {message}"
        )
        response = self._client.models.generate_content(
            model=settings.gemini_model,
            contents=prompt,
        )
        return {
            "reply": response.text or "",
            "model": settings.gemini_model,
            "language": language,
            "disclaimer": "AI guidance is not a replacement for a qualified doctor.",
        }


ai_service = AIService()
