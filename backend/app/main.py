from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from app.ai.detector import detector
from app.services.cloudinary_service import upload_road_image

app = FastAPI(
    title="RoadFix AI Backend",
    description="Cloudinary Image Upload & Custom YOLOv8 Auto-Fill API",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

ALLOWED_TYPES = {"image/jpeg", "image/jpg", "image/png", "image/webp"}
MAX_FILE_SIZE_BYTES = 10 * 1024 * 1024  # 10 MB


@app.get("/health")
def health_check():
    return {
        "status": "ok",
        "service": "RoadFix AI Backend",
        "yolo_model_loaded": detector.model_loaded,
    }


@app.post("/api/v1/analyze-and-upload")
async def analyze_and_upload(file: UploadFile = File(...)):
    if file.content_type not in ALLOWED_TYPES:
        raise HTTPException(
            status_code=400,
            detail="Invalid image format. Only JPEG, PNG, and WEBP are supported.",
        )

    file_bytes = await file.read()
    if not file_bytes:
        raise HTTPException(
            status_code=400, detail="Empty image file uploaded.")

    if len(file_bytes) > MAX_FILE_SIZE_BYTES:
        raise HTTPException(
            status_code=413,
            detail="Image exceeds 10 MB maximum size limit.",
        )

    # 1. Run Custom YOLOv8 Detection & Priority Auto-Fill
    ai_result = detector.analyze_image(file_bytes)

    # 2. Upload image to Cloudinary
    cloud_result = upload_road_image(file_bytes, file.filename or "hazard.jpg")

    return {
        "success": True,
        "image_url": cloud_result["secure_url"],
        "cloudinary_public_id": cloud_result["public_id"],
        "ai": ai_result,
    }
