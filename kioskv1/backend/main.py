from fastapi import FastAPI, UploadFile, File
import cv2
import numpy as np
import mediapipe as mp
from mediapipe.tasks.python import vision
from mediapipe.tasks.python.core.base_options import BaseOptions
from mediapipe.tasks.python.vision.face_landmarker import FaceLandmarker, FaceLandmarkerOptions
from PIL import Image
import io
import math

app = FastAPI()

# ─────────────────────────────────────────
# Load Face Landmarker Model
# ─────────────────────────────────────────

options = FaceLandmarkerOptions(
    base_options=BaseOptions(model_asset_path="face_landmarker.task"),
    running_mode=vision.RunningMode.IMAGE,
    num_faces=2,
    output_face_blendshapes=False,
    output_facial_transformation_matrixes=False,
)

face_landmarker = FaceLandmarker.create_from_options(options)

previous_gray = None


# ─────────────────────────────────────────
# Utility Functions
# ─────────────────────────────────────────

def to_bool(x):
    return bool(x) if x is not None else False


def is_image_sharp(image):
    gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    variance = cv2.Laplacian(gray, cv2.CV_64F).var()
    return variance > 120


def detect_motion(image):
    global previous_gray
    gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)

    if previous_gray is None:
        previous_gray = gray
        return True

    diff = cv2.absdiff(previous_gray, gray)
    motion_score = np.mean(diff)

    previous_gray = gray
    return motion_score < 8


def head_tilt_ok(landmarks):
    left_eye = landmarks[33]
    right_eye = landmarks[263]

    dx = right_eye.x - left_eye.x
    dy = right_eye.y - left_eye.y

    angle = abs(math.degrees(math.atan2(dy, dx)))
    return angle < 10


def eye_aspect_ratio(landmarks, indices):
    p1 = np.array([landmarks[indices[1]].x, landmarks[indices[1]].y])
    p2 = np.array([landmarks[indices[5]].x, landmarks[indices[5]].y])
    p3 = np.array([landmarks[indices[2]].x, landmarks[indices[2]].y])
    p4 = np.array([landmarks[indices[4]].x, landmarks[indices[4]].y])
    p0 = np.array([landmarks[indices[0]].x, landmarks[indices[0]].y])
    p3h = np.array([landmarks[indices[3]].x, landmarks[indices[3]].y])

    vertical1 = np.linalg.norm(p2 - p4)
    vertical2 = np.linalg.norm(p3 - p1)
    horizontal = np.linalg.norm(p0 - p3h)

    return float((vertical1 + vertical2) / (2.0 * horizontal))


def build_response(face, centered, eyes, sharp, stable, tilt):
    return {
        "hasExactlyOneFace": to_bool(face),
        "isCentered": to_bool(centered),
        "eyesOpen": to_bool(eyes),
        "isSharp": to_bool(sharp),
        "isStable": to_bool(stable),
        "headTiltOk": to_bool(tilt),
        "allPassed": False
    }


# ─────────────────────────────────────────
# API Endpoint
# ─────────────────────────────────────────

@app.post("/validate-face")
async def validate_face(file: UploadFile = File(...)):
    try:
        contents = await file.read()
        image = Image.open(io.BytesIO(contents)).convert("RGB")
        image_np = np.array(image)

        mp_image = mp.Image(
            image_format=mp.ImageFormat.SRGB,
            data=image_np
        )

        result = face_landmarker.detect(mp_image)

        if not result.face_landmarks:
            return build_response(False, False, False, False, False, False)

        if len(result.face_landmarks) != 1:
            return build_response(False, False, False, False, False, False)

        landmarks = result.face_landmarks[0]

        # ───── Center Check ─────
        xs = [float(lm.x) for lm in landmarks]
        ys = [float(lm.y) for lm in landmarks]

        face_center_x = (min(xs) + max(xs)) / 2.0
        face_center_y = (min(ys) + max(ys)) / 2.0

        is_centered = (
            abs(face_center_x - 0.5) < 0.15 and
            abs(face_center_y - 0.5) < 0.15
        )

        # ───── Eye Detection ─────
        LEFT_EYE = [33, 160, 158, 133, 153, 144]
        RIGHT_EYE = [362, 385, 387, 263, 373, 380]

        left_ear = eye_aspect_ratio(landmarks, LEFT_EYE)
        right_ear = eye_aspect_ratio(landmarks, RIGHT_EYE)

        eyes_open = left_ear > 0.2 and right_ear > 0.2

        # ───── OpenCV Checks ─────
        image_cv = cv2.cvtColor(image_np, cv2.COLOR_RGB2BGR)

        sharp = is_image_sharp(image_cv)
        stable = detect_motion(image_cv)
        tilt_ok = head_tilt_ok(landmarks)

        all_passed = (
            is_centered and
            eyes_open and
            sharp and
            stable and
            tilt_ok
        )

        return {
            "hasExactlyOneFace": True,
            "isCentered": to_bool(is_centered),
            "eyesOpen": to_bool(eyes_open),
            "isSharp": to_bool(sharp),
            "isStable": to_bool(stable),
            "headTiltOk": to_bool(tilt_ok),
            "allPassed": to_bool(all_passed)
        }

    except Exception as e:
        print("Error:", e)
        return build_response(False, False, False, False, False, False)