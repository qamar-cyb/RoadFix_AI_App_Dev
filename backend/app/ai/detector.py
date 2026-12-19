import io
import os
from typing import Any, Dict, List

from PIL import Image

from app.config import settings

# Map your Google Colab YOLO dataset class names to RoadFix AI categories
CLASS_TO_HAZARD_MAP = {
    "pothole": "Pothole",
    "potholes": "Pothole",
    "d40": "Pothole",
    "crack": "Crack",
    "cracks": "Crack",
    "longitudinal crack": "Crack",
    "transverse crack": "Crack",
    "alligator crack": "Crack",
    "d00": "Crack",
    "d10": "Crack",
    "d20": "Crack",
    "debris": "Garbage / Debris",
    "garbage": "Garbage / Debris",
    "obstacle": "Garbage / Debris",
}


class RoadDamageDetector:
    def __init__(self) -> None:
        self.model = None
        self.model_loaded = False
        self._load_model()

    def _load_model(self) -> None:
        model_path = settings.YOLO_MODEL_PATH
        if not os.path.exists(model_path):
            self.model = None
            self.model_loaded = False
            return

        from ultralytics import YOLO

        self.model = YOLO(model_path)
        self.model_loaded = True

    def _map_hazard_type(self, raw_class: str) -> str:
        normalized = raw_class.strip().lower()
        return CLASS_TO_HAZARD_MAP.get(normalized, raw_class.title())

    def _compute_priority(self, confidence: float, area_ratio: float) -> str:
        # Assistive priority scoring based on bounding box coverage & confidence
        if area_ratio >= 0.12 or (area_ratio >= 0.06 and confidence >= 0.75):
            return "High"
        if area_ratio >= 0.03 or confidence >= 0.55:
            return "Medium"
        return "Low"

    def analyze_image(self, image_bytes: bytes) -> Dict[str, Any]:
        # Automatically load best.pt as soon as you place it in backend/models/
        if not self.model_loaded and os.path.exists(settings.YOLO_MODEL_PATH):
            self._load_model()

        image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        img_w, img_h = image.size
        total_area = max(float(img_w * img_h), 1.0)

        if not self.model_loaded or self.model is None:
            return {
                "model_ready": False,
                "detected": False,
                "hazard_type": "Pothole",
                "severity": "Medium",
                "detected_class": None,
                "confidence": 0.0,
                "suggested_description": (
                    "Photo uploaded to Cloudinary. Waiting for Google Colab trained "
                    "models/best.pt file—you can review or edit fields manually."
                ),
                "detections": [],
            }

        results = self.model.predict(
            source=image,
            conf=settings.YOLO_CONFIDENCE_THRESHOLD,
            verbose=False,
        )

        detections: List[Dict[str, Any]] = []
        for res in results:
            names = res.names
            if res.boxes is None:
                continue
            for box in box_list if (box_list := res.boxes) is not None else []:
                cls_id = int(box.cls[0].item())
                conf = float(box.conf[0].item())
                x1, y1, x2, y2 = [float(v) for v in box.xyxy[0].tolist()]
                box_area = max((x2 - x1) * (y2 - y1), 0.0)
                area_ratio = box_area / total_area
                raw_label = str(names.get(cls_id, f"class_{cls_id}"))
                mapped_type = self._map_hazard_type(raw_label)
                priority = self._compute_priority(conf, area_ratio)

                detections.append(
                    {
                        "raw_class": raw_label,
                        "hazard_type": mapped_type,
                        "confidence": round(conf, 4),
                        "priority": priority,
                        "area_ratio": round(area_ratio, 4),
                        "bbox": [round(x1, 1), round(y1, 1), round(x2, 1), round(y2, 1)],
                    }
                )

        if not detections:
            return {
                "model_ready": True,
                "detected": False,
                "hazard_type": "Pothole",
                "severity": "Low",
                "detected_class": "No Hazard Detected",
                "confidence": 0.0,
                "suggested_description": (
                    "No obvious road damage detected above confidence threshold. "
                    "Please review or describe the hazard manually."
                ),
                "detections": [],
            }

        detections.sort(key=lambda d: d["confidence"], reverse=True)
        primary = detections[0]
        conf_pct = round(primary["confidence"] * 100, 1)

        suggested_desc = (
            f"AI Detected: {primary['hazard_type']} ({conf_pct}% confidence) "
            f"with {primary['priority']} priority."
        )
        if len(detections) > 1:
            suggested_desc += f" Total {len(detections)} damaged regions identified."

        return {
            "model_ready": True,
            "detected": True,
            "hazard_type": primary["hazard_type"],
            "severity": primary["priority"],
            "detected_class": primary["raw_class"],
            "confidence": primary["confidence"],
            "suggested_description": suggested_desc,
            "detections": detections,
        }


detector = RoadDamageDetector()
