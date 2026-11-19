import os
import httpx
from pathlib import Path
from dotenv import load_dotenv

# Load .env from project root or current folder
for p in [Path(".env"), Path("../.env"), Path(__file__).resolve().parent.parent.parent / ".env"]:
    if p.exists():
        load_dotenv(p)
        break

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "")
GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-flash-lite-latest")

def get_gemini_advisory(req_data: dict, is_eligible: bool, reasons: list, readiness_score: int) -> str:
    """
    Calls Google Gemini to provide a personalized, medically-sound explanation
    and donor care advice according to Sri Lanka National Blood Transfusion Service (NBTS) standards.
    """
    if not GEMINI_API_KEY:
        return "Clinical NBTS standards evaluated. Maintain healthy hydration and balanced nutrition."

    prompt = f"""
You are the AI Clinical Advisor for BloodLink AI (National Blood Transfusion Service Sri Lanka).
Evaluate this donor's screening result and provide a compassionate, clear 2-3 sentence clinical summary with personalized advice.

Donor Data:
- Age: {req_data.get('age')} years
- Gender: {req_data.get('gender')}
- Weight: {req_data.get('weight_kg')} kg
- Is Eligible: {'YES - CLEAR TO DONATE' if is_eligible else 'TEMPORARILY DEFERRED'}
- Readiness Score: {readiness_score}/100
- Clinical Rule Reasons: {', '.join(reasons)}

Guidelines:
- If eligible: Encourage them, advise on drinking 500ml water and eating a healthy meal before donation.
- If deferred: Compassionately explain why (e.g. cooldown, recovery, weight) and state the importance of patient and donor safety.
- Keep it concise, friendly, professional, under 60 words. No markdown asterisks.
"""

    url = f"https://generativelanguage.googleapis.com/v1beta/models/{GEMINI_MODEL}:generateContent?key={GEMINI_API_KEY}"
    payload = {
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.3, "maxOutputTokens": 150}
    }

    try:
        with httpx.Client(timeout=8.0) as client:
            resp = client.post(url, json=payload)
            if resp.status_code == 200:
                data = resp.json()
                text = data["candidates"][0]["content"]["parts"][0]["text"].strip()
                return text
    except Exception as e:
        print(f"Gemini API advisory warning: {e}")

    return "Clinical NBTS standards evaluated. Maintain healthy hydration and balanced nutrition."


def ask_gemini_question(question: str) -> str:
    """
    Answers user questions regarding blood donation, preparation, eligibility, and blood safety
    following National Blood Transfusion Service (NBTS) Sri Lanka guidelines.
    """
    if not GEMINI_API_KEY:
        return "AI Service is operating in offline mode. Please consult your nearest NBTS blood bank for clinical inquiries."

    prompt = f"""
You are the BloodLink AI Assistant for the National Blood Transfusion Service (NBTS) Sri Lanka.
Answer the following blood donation question accurately, safely, and concisely (under 80 words):

Question: {question}

Guideline:
- Follow Sri Lanka NBTS standards (e.g., minimum 50 kg weight, 18-60 age, 4-month donation interval).
- Emphasize safety of both donor and patient.
- Keep the tone polite, supportive, and medical yet easy to understand. No markdown formatting.
"""

    url = f"https://generativelanguage.googleapis.com/v1beta/models/{GEMINI_MODEL}:generateContent?key={GEMINI_API_KEY}"
    payload = {
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.2, "maxOutputTokens": 180}
    }

    try:
        with httpx.Client(timeout=8.0) as client:
            resp = client.post(url, json=payload)
            if resp.status_code == 200:
                data = resp.json()
                return data["candidates"][0]["content"]["parts"][0]["text"].strip()
    except Exception as e:
        print(f"Gemini API question warning: {e}")

    return "For clinical guidelines, please contact the National Blood Transfusion Service Sri Lanka helpline at 011-2369931-4."
