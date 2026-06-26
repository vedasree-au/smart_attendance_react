CREATE DATABASE smart_attendance;
USE smart_attendance;

CREATE TABLE faculty (
    faculty_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    department VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);




CREATE TABLE section (
    section_id INT AUTO_INCREMENT PRIMARY KEY,
    section_name VARCHAR(10) NOT NULL,
    department VARCHAR(50),
    year INT NOT NULL
);




CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    roll_number VARCHAR(15) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    section_id INT,
    face_encoding LONGTEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (section_id) REFERENCES section(section_id)
        ON DELETE CASCADE
);







CREATE TABLE classroom (
    classroom_id INT AUTO_INCREMENT PRIMARY KEY,
    room_name VARCHAR(50),
    latitude DECIMAL(10,8) NOT NULL,
    longitude DECIMAL(11,8) NOT NULL,
    allowed_radius_meters INT DEFAULT 30
);



CREATE TABLE attendance_session (
    session_id VARCHAR(50) PRIMARY KEY,
    faculty_id INT NOT NULL,
    section_id INT NOT NULL,
    classroom_id INT NOT NULL,
    start_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    end_time DATETIME NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id),
    FOREIGN KEY (section_id) REFERENCES section(section_id),
    FOREIGN KEY (classroom_id) REFERENCES classroom(classroom_id)
);




CREATE TABLE attendance_record (
    attendance_id INT AUTO_INCREMENT PRIMARY KEY,
    session_id VARCHAR(50),
    student_id INT,
    date DATE NOT NULL,
    time TIME NOT NULL,
    location_verified BOOLEAN DEFAULT FALSE,
    face_verified BOOLEAN DEFAULT FALSE,
    final_status ENUM('Present','Absent','Rejected') DEFAULT 'Rejected',
    
    UNIQUE(session_id, student_id),
    
    FOREIGN KEY (session_id) REFERENCES attendance_session(session_id)
        ON DELETE CASCADE,
        
    FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON DELETE CASCADE
);


SELECT * FROM section;
INSERT INTO section (section_name, department, year)
VALUES ('C', 'CSE', 3);
SELECT * FROM section;

INSERT INTO students (roll_number, name, section_id, face_encoding)
SELECT 
    CONCAT('23EG110C', LPAD(n, 2, '0')) AS roll_number,
    CONCAT('Student_', n) AS name,
    1 AS section_id,
    NULL AS face_encoding
FROM (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
    UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10
    UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15
    UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20
    UNION ALL SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23 UNION ALL SELECT 24 UNION ALL SELECT 25
    UNION ALL SELECT 26 UNION ALL SELECT 27 UNION ALL SELECT 28 UNION ALL SELECT 29 UNION ALL SELECT 30
    UNION ALL SELECT 31 UNION ALL SELECT 32 UNION ALL SELECT 33 UNION ALL SELECT 34 UNION ALL SELECT 35
    UNION ALL SELECT 36 UNION ALL SELECT 37 UNION ALL SELECT 38 UNION ALL SELECT 39 UNION ALL SELECT 40
    UNION ALL SELECT 41 UNION ALL SELECT 42 UNION ALL SELECT 43 UNION ALL SELECT 44 UNION ALL SELECT 45
    UNION ALL SELECT 46 UNION ALL SELECT 47 UNION ALL SELECT 48 UNION ALL SELECT 49 UNION ALL SELECT 50
    UNION ALL SELECT 51 UNION ALL SELECT 52 UNION ALL SELECT 53 UNION ALL SELECT 54 UNION ALL SELECT 55
    UNION ALL SELECT 56 UNION ALL SELECT 57 UNION ALL SELECT 58 UNION ALL SELECT 59 UNION ALL SELECT 60
    UNION ALL SELECT 61 UNION ALL SELECT 62 UNION ALL SELECT 63 UNION ALL SELECT 64 UNION ALL SELECT 65
    UNION ALL SELECT 66
) numbers;

show tables;

SELECT COUNT(*) FROM students;




SELECT * FROM faculty;
INSERT INTO faculty (name, email, password_hash, department)
VALUES ('siva', 'siva@college.com', 'hashedpassword123', 'CSE-ds');


INSERT INTO classroom (room_name, latitude, longitude, allowed_radius_meters)
VALUES ('C301', 17.38504400, 78.48667100, 30);




INSERT INTO attendance_session 
(session_id, faculty_id, section_id, classroom_id, end_time)
VALUES 
('SESSION001', 1, 1, 1, NOW() + INTERVAL 5 MINUTE);



SELECT * FROM attendance_session;