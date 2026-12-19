import cloudinary
import cloudinary.uploader
from fastapi import HTTPException

from app.config import settings


def init_cloudinary() -> bool:
    if (
        not settings.CLOUDINARY_CLOUD_NAME
        or not settings.CLOUDINARY_API_KEY
        or not settings.CLOUDINARY_API_SECRET
    ):
        return False

    cloudinary.config(
        cloud_name=settings.CLOUDINARY_CLOUD_NAME,
        api_key=settings.CLOUDINARY_API_KEY,
        api_secret=settings.CLOUDINARY_API_SECRET,
        secure=True,
    )
    return True


def upload_road_image(file_bytes: bytes, filename: str) -> dict:
    if not init_cloudinary():
        raise HTTPException(
            status_code=500,
            detail="Cloudinary credentials are not configured in backend/.env",
        )

    try:
        result = cloudinary.uploader.upload(
            file_bytes,
            folder="roadfix_ai/reports",
            resource_type="image",
            public_id=None,
            overwrite=False,
        )
        return {
            "secure_url": result.get("secure_url", ""),
            "public_id": result.get("public_id", ""),
        }
    except Exception as exc:
        raise HTTPException(
            status_code=502,
            detail=f"Cloudinary upload failed: {str(exc)}",
        ) from exc
