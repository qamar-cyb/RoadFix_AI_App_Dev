import os
from dotenv import load_dotenv

load_dotenv()


class Settings:
    CLOUDINARY_CLOUD_NAME: str = os.getenv("CLOUDINARY_CLOUD_NAME", "")
    CLOUDINARY_API_KEY: str = os.getenv("CLOUDINARY_API_KEY", "")
    CLOUDINARY_API_SECRET: str = os.getenv("CLOUDINARY_API_SECRET", "")
    YOLO_MODEL_PATH: str = os.getenv("YOLO_MODEL_PATH", "models/best.pt")
    YOLO_CONFIDENCE_THRESHOLD: float = float(
        os.getenv("YOLO_CONFIDENCE_THRESHOLD", "0.35")
    )


settings = Settings()
