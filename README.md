# 🛣️ RoadFix AI — Smart Road Hazard Detection & Geo-Reporting Platform

> **Building Safer Roads, Together.**  
> An AI-powered citizen reporting mobile application that detects road hazards in real time, tags exact GPS coordinates, and visualizes city-wide road conditions on an interactive map.

---

## 📌 Overview

**RoadFix AI** bridges the gap between citizens and municipal road maintenance authorities. Using a custom-trained **YOLOv8 object detection model** paired with **high-accuracy GPS tagging** and **interactive OpenStreetMap visualization**, citizens can report road hazards in seconds—while AI automatically identifies the damage category, estimates severity/priority, and pre-fills report details.

---

## 📱 Application Showcase

| Home Dashboard | AI Hazard Reporting | Explore Hazard Map |
| :---: | :---: | :---: |
| ![Home Dashboard](assets/screenshots/home_dashboard.jpeg) | ![Report Hazard Screen](assets/screenshots/report_submit.jpeg) | ![Explore Hazard Map](assets/screenshots/explore_map.jpeg) |
| *Citizen greeting, community safety hero card & quick hazard report CTA* | *Camera/gallery capture, GPS tagging & AI-assisted damage reporting* | *Interactive OpenStreetMap with color-coded High, Medium & Low pins* |

| My Reports & Status Tracking | Urdu Mode — Home (اردو) | User Profile & Settings |
| :---: | :---: | :---: |
| ![My Reports](assets/screenshots/my_reports.jpeg) | ![Urdu Mode Home](assets/screenshots/urdu_HomePage.jpeg) | ![User Profile](assets/screenshots/profile.jpeg) |
| *Filterable report history with AI confidence & live status badges* | *Instant one-tap switch between English and Urdu across the app* | *Account management, theme preferences, FAQs & support* |

---

## ✨ Key Features

* 🤖 **Custom YOLOv8 Hazard Detection:** Automatically identifies **Potholes**, **Cracks**, **Drain Holes**, and **Garbage / Debris** from camera or gallery images with **97.5% mAP@50** accuracy.
* ⚡ **Intelligent Auto-Fill & Priority Scoring:** Calculates hazard severity (`High`, `Medium`, `Low`) from bounding-box area ratio and detection confidence, pre-filling report descriptions automatically.
* 📍 **Dual-Mode Geo-Location Engine:**
  * **Camera Mode:** Fetches live GPS coordinates automatically in the background as soon as the camera opens.
  * **Gallery Mode:** Launches an interactive **OpenStreetMap + Place Search** picker so users can pin the exact road location for existing photos.
* 🗺️ **Live Interactive Hazard Map:** Displays real-time color-coded pins (`High` 🔴, `Medium` 🟠, `Low` 🟢) on OpenStreetMap with bottom-sheet previews and full report details.
* 🔐 **Hybrid Authentication Flow:** Supports **Email & Password** login as well as **Google Account Auto-Fill Sign-Up** (allowing users to set a dedicated password) and database-verified **Google Sign-In**.
* 🌐 **Bilingual & Theme-Aware UI:** Full support for **English & Urdu (اردو)** alongside **Light Mode**, **Dark Mode**, and **System Default** themes.
* 📊 **End-to-End Lifecycle Tracking:** Citizens can filter and monitor reports across `Pending`, `Verified`, `Approved`, and `Repaired` stages.

---

## 🧠 Custom YOLOv8 Model Benchmarks

Trained on a balanced, custom-curated 4-class road hazard dataset (309 augmented images across 60 epochs on Tesla T4 GPU):

| Hazard Class | Precision | Recall | mAP@50 | mAP@50-95 |
| :--- | :---: | :---: | :---: | :---: |
| **Drain Hole** | 97.8% | 100.0% | **100.0%** | 94.8% |
| **Garbage / Debris** | 98.5% | 100.0% | **100.0%** | 96.9% |
| **Pothole** | 98.5% | 97.3% | **98.9%** | 89.2% |
| **Cracks** | 94.5% | 71.8% | **91.0%** | 70.5% |
| **Overall (All Classes)** | **97.3%** | **92.3%** | **97.5%** | **87.9%** |

---

## 🏗️ System Architecture

```text
┌─────────────────────────┐       Multipart Image       ┌──────────────────────────┐
│   Flutter Mobile App    │ ──────────────────────────► │   FastAPI AI Backend     │
│  (Android / iOS / Web)  │                             │  • YOLOv8 (best.pt)      │
│                         │ ◄────────────────────────── │  • Priority Estimator    │
│  • Camera / Gallery     │   JSON (Class, Priority,    │  • Cloudinary Uploader   │
│  • Live GPS & OSM Map   │    Confidence, Image URL)   └──────────────────────────┘
│  • Bilingual (EN / UR)  │
└───────────┬─────────────┘
            │ Real-Time Streams & Auth
            ▼
┌───────────────────────────────────────────────────────┐
│                 Firebase Cloud Services               │
│  • Firebase Authentication (Email/Pass & Google)      │
│  • Cloud Firestore (`users` & `reports` collections)  │
└───────────────────────────────────────────────────────┘
```

---

## 🛠️ Tech Stack

* **Frontend (Mobile):** Flutter, Dart, Provider, `flutter_map` (OpenStreetMap), `geolocator`, `image_picker`, `google_sign_in`
* **Backend & AI:** Python, FastAPI, Uvicorn, Ultralytics YOLOv8, Pillow, Pydantic
* **Cloud & Database:** Firebase Authentication, Cloud Firestore, Cloudinary Media CDN

---

## 📂 Project Structure

```text
roadfix_ai/
├── assets/
│   └── screenshots/        # Application UI showcase screenshots
├── lib/
│   ├── core/               # Theme (Light/Dark), Colors, Constants & Bilingual Strings
│   ├── models/             # Report & User Data Models
│   ├── providers/          # ThemeProvider & SettingsProvider (Language/Preferences)
│   ├── screens/
│   │   ├── auth/           # Login, Sign-Up (Google Auto-Fill), Forgot Password, AuthGate
│   │   ├── home/           # Citizen Dashboard, Hero Action & Live Recent Reports
│   │   ├── map/            # Interactive OpenStreetMap with Priority Markers
│   │   ├── report/         # Camera/Gallery Picker, AI Banner, Location Search Sheet
│   │   ├── history/        # My Reports Filterable List & Report Detail View
│   │   ├── profile/        # User Profile, Edit Profile, Appearance & Help/FAQs
│   │   └── splash/         # Splash & Onboarding Flow
│   ├── services/
│   │   ├── ai/             # FastAPI Multipart Client (`AiApiService`)
│   │   ├── auth/           # Firebase & Google Auth Service
│   │   ├── firebase/       # Firestore CRUD & Live Streams (`ReportService`)
│   │   └── location/       # Runtime Permission & GPS Service
│   └── widgets/            # Reusable Navigation Bar & Google Sign-In Button
└── backend/
    ├── app/
    │   ├── ai/             # Custom YOLOv8 Inference & Priority Engine (`detector.py`)
    │   ├── services/       # Cloudinary Secure Upload Service
    │   ├── config.py       # Environment Configuration
    │   └── main.py         # FastAPI Endpoints (`/health`, `/api/v1/analyze-and-upload`)
    ├── models/             # Trained Model Weights (`best.pt`)
    └── requirements.txt    # Python Dependencies
```

---

## 🚀 Getting Started

### 1. Clone the Repository
```bash
git clone https://github.com
cd RoadFix_AI_App_Dev/roadfix_ai
```

### 2. Setup & Run FastAPI AI Backend
```bash
cd backend
python -m venv venv
# Windows PowerShell:
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```
Create a `.env` file inside `backend/`:
```env
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
YOLO_MODEL_PATH=models/best.pt
YOLO_CONFIDENCE_THRESHOLD=0.45
```
Place your trained `best.pt` inside `backend/models/best.pt` and start the server:
```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### 3. Setup & Run Flutter Mobile App
```bash
cd ..
flutter pub get
# If testing on an ADB-connected Android device:
adb reverse tcp:8000 tcp:8000
flutter run
```

---

## 👥 Author & Acknowledgments

* **Developer:** Qamar Abbasi ([@qamar-cyb](https://github.com))
* **AI Training & Dataset:** Custom-curated 4-Class Road Hazard Dataset trained with Ultralytics YOLOv8.
