from flask import Flask, request, jsonify, render_template
from flask_mysqldb import MySQL
from flask_cors import CORS
from datetime import datetime
import os, re, math, uuid
from deepface import DeepFace

app = Flask(__name__)
CORS(app)

app.config['MYSQL_HOST'] = 'localhost'
app.config['MYSQL_USER'] = 'root'
app.config['MYSQL_PASSWORD'] = 'your password'
app.config['MYSQL_DB'] = 'smart_attendance'

mysql = MySQL(app)

@app.route("/")
def home():
    return "Smart Attendance Backend Running"

@app.route("/teacher")
def teacher():
    return render_template("teacher.html")

@app.route("/student")
def student():
    return render_template("student.html")


def calculate_distance(lat1, lon1, lat2, lon2):
    R = 6371000
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlambda = math.radians(lon2 - lon1)

    a = math.sin(dphi/2)**2 + math.cos(phi1)*math.cos(phi2)*math.sin(dlambda/2)**2
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1-a))
    return R * c


# ---------------- START SESSION ----------------
@app.route("/start-session", methods=["POST"])
def start_session():
    data = request.get_json()

    session_id = "SESSION_" + uuid.uuid4().hex[:6].upper()

    cur = mysql.connection.cursor()

    cur.execute("""
        INSERT INTO attendance_session
        (session_id, faculty_id, section_id, classroom_id, end_time)
        VALUES (%s,%s,%s,%s,NOW() + INTERVAL 5 MINUTE)
    """, (session_id, data['faculty_id'], data['section_id'], data['classroom_id']))

    mysql.connection.commit()
    cur.close()

    return jsonify({"session_id": session_id})


# ---------------- MARK ATTENDANCE ----------------
@app.route("/mark-attendance", methods=["POST"])
def mark_attendance():

    roll = request.form.get("roll_number")
    session_id = request.form.get("session_id")
    lat = request.form.get("latitude")
    lon = request.form.get("longitude")
    image = request.files.get("image")

    if not roll or not session_id:
        return jsonify({"status":"error","message":"Missing data"})

    # STRICT ROLL
    if not re.match(r"^23EG110C\d{2}$", roll):
        return jsonify({"status":"error","message":"Invalid Roll Number"})

    cur = mysql.connection.cursor()

    # SESSION
    cur.execute("""
    SELECT s.section_id, s.end_time,
           c.latitude, c.longitude, c.allowed_radius_meters
    FROM attendance_session s
    JOIN classroom c ON s.classroom_id=c.classroom_id
    WHERE s.session_id=%s
    """,(session_id,))

    data = cur.fetchone()

    if not data:
        return jsonify({"status":"error","message":"Session not found"})

    section_id, end_time, clat, clon, radius = data

    if datetime.now() > end_time:
        return jsonify({"status":"error","message":"Session expired"})

    # GPS
    dist = calculate_distance(float(lat), float(lon), float(clat), float(clon))

    if dist > float(radius):
        return jsonify({"status":"error","message":"Outside classroom"})

    # STUDENT
    cur.execute("SELECT student_id FROM students WHERE roll_number=%s",(roll,))
    st = cur.fetchone()

    if not st:
        return jsonify({"status":"error","message":"Student not found"})

    student_id = st[0]

    # DUPLICATE
    cur.execute("SELECT * FROM attendance_record WHERE session_id=%s AND student_id=%s",(session_id,student_id))
    if cur.fetchone():
        return jsonify({"status":"error","message":"Already marked"})

    # SAVE IMAGE
    temp = "temp.jpg"
    image.save(temp)

    stored = f"student_images/{roll}.jpg"

    try:
        DeepFace.extract_faces(temp, detector_backend="retinaface", enforce_detection=True)
    except:
        os.remove(temp)
        return jsonify({"status":"error","message":"No face detected"})

    result = DeepFace.verify(
        temp,
        stored,
        model_name="Facenet512",
        detector_backend="retinaface"
    )

    os.remove(temp)

    if result["distance"] > 0.25:
        return jsonify({"status":"error","message":"Face not matched"})

    # INSERT
    cur.execute("""
    INSERT INTO attendance_record
    (session_id, student_id, date, time, location_verified, face_verified, final_status)
    VALUES (%s,%s,CURDATE(),CURTIME(),1,1,'Present')
    """,(session_id,student_id))

    mysql.connection.commit()
    cur.close()

    return jsonify({"status":"success","message":"Attendance marked"})
if __name__ == "__main__":
    app.run(debug=True)