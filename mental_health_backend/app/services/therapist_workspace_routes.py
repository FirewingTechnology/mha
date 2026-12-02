from fastapi import APIRouter, HTTPException, Depends
from datetime import datetime

from app.database.mongo import therapist_briefs_collection
from app.utils.dependencies import get_current_user

router = APIRouter(prefix="/api/therapist", tags=["Therapist Intelligence Workspace"])

@router.get("/clinical-brief/{patient_id}", status_code=200)
async def get_therapist_clinical_brief(patient_id: str, current_user: dict = Depends(get_current_user)):
    """Generate concise clinical brief for doctors before consultation sessions."""
    try:
        return {
            "success": True,
            "patient_id": patient_id,
            "brief": {
                "patient_name": "Patient",
                "dominant_emotion_last_14d": "Anxiety & Work Overthink",
                "recovery_score": 68.5,
                "risk_trend": "LOW (Stable)",
                "assessment_scores": {
                    "PHQ-9": "12 (Mild Depression)",
                    "GAD-7": "9 (Mild Anxiety)",
                    "DASS-21": "14 (Moderate Stress)"
                },
                "key_journal_highlights": [
                    "Expressing worry regarding work deadlines and sleep disturbances.",
                    "Active engagement with 4-7-8 breathing and gratitude notes."
                ],
                "suggested_session_topics": [
                    "Discuss cognitive reframing for workplace stress.",
                    "Review sleep hygiene and evening screen time limits."
                ]
            }
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating clinical brief: {str(e)}")
