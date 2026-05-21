CREATE DATABASE learning_management;
USE learning_management;

-- Tạo bảng
CREATE TABLE courses (
	course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    course_code VARCHAR(50) UNIQUE NOT NULL,
    department VARCHAR(255) NOT NULL,
    creation_date DATE 
);

CREATE TABLE students (
	student_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    major VARCHAR(100) NOT NULL,
    phone_number VARCHAR(11) UNIQUE NOT NULL,
    gpa DECIMAL (2,1) DEFAULT 4.0 
);

CREATE TABLE enrollments (
	enrollment_id INT PRIMARY KEY ,
    course_id INT,
    student_id INT,
    enroll_time DATE DEFAULT( CURRENT_DATE) NOT NULL ,
    credits INT CHECK ( credits > 0 ),
    status VARCHAR(100) ,
    CONSTRAINT FOREIGN KEY (course_id) REFERENCES courses(course_id),
    CONSTRAINT FOREIGN KEY (student_id) REFERENCES students(student_id) 
);

CREATE TABLE enrollment_details (
	detail_id INT PRIMARY KEY,
    enrollment_id INT,
    attendance_check VARCHAR(150) NOT NULL,
    detail_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id) 
);

CREATE TABLE academic_logs (
	log_id INT PRIMARY KEY AUTO_INCREMENT, 
    detail_id INT,
    student_id INT,
    log_time DATETIME DEFAULT CURRENT_TIMESTAMP NOT NULL,
    note TEXT,
    CONSTRAINT FOREIGN KEY (detail_id) REFERENCES enrollment_details(detail_id),
    CONSTRAINT FOREIGN KEY (student_id) REFERENCES students(student_id)
);


-- PHẦN 2 
-- Câu 1:
INSERT INTO courses(course_name, course_code, department, creation_date)
VALUES ('Lập trình Java', 'JAVA01', 'CNTT', '2023-12-03'),
('Cấu trúc dữ liệu', 'DSA02', 'Khoa học máy tính', '1996-11-25'),
('Cơ sở dữ liệu', 'SQL03', 'CNTT', '2001-07-08'),
('Mạng máy tính', 'NET04', 'Truyền thông', '1998-01-19'),
('Trí tuệ nhân tạo', 'AI05', 'Khoa học máy tính', '2000-09-30');

INSERT INTO students (full_name, major, phone_number, gpa)
VALUES ('Nguyễn Văn Hải', 'Hệ thống TT', '0931112223', 3.8),
('Trần Thu Hà', 'Kỹ thuật PM', '0932223334', 4.0),
('Lê Quốc Tuấn', 'An toàn TT', '0933334445', 3.6),
('Pham Minh Châu', 'Dữ liệu lớn', '0934445556', 3.9),
('Hoàng Gia Bảo', 'Kỹ thuật PM', '0935556667', 3.7);

INSERT INTO enrollments (enrollment_id,course_id,student_id, enroll_time, credits, status)
VALUES ('7001', '1','1' , '2024-05-20 08:00', '3', 'Pending'),
('7002', '2', '2', '2024-05-20 09:30', '4', 'Completed'),
('7003', '3', '3', '2024-05-20 10:15', '3', 'Pending'),
('7004', '4', '4', '2024-05-20 07:00', '3', 'Completed'),
('7005', '5', '5', '2024-05-20 08:45', '4', 'Dropped');

INSERT INTO enrollment_details (detail_id,enrollment_id, attendance_check, detail_date)
VALUES ('8001','7002', 'Đủ điều kiện thi',' 2024-05-20 10:00'), 
('8002', '7004', 'Vắng 1 buổi',' 2024-05-21 08:00'), 
('8003','7001',  'Đang học',' 2024-05-20 09:00'), 
('8004', '7003', 'Nghỉ phép',' 2024-05-20 11:00'), 
('8005', '7005', 'Không đi học',' 2024-05-21 09:00');

INSERT INTO academic_logs(log_id, detail_id,student_id,log_time, note)
VALUES ('1','8003','1','2024-05-20 09:05', 'Bắt đầu lớp học'),
('2','8001','2','2024-05-20 09:05', 'Hoàn tất môn học'),
('3','8004','3','2024-05-20 09:05', 'Đang sắp xếp lịch bù'),
('4','8002','4','2024-05-20 09:05', 'Chờ phê duyệt điểm'),
('5','8005','5','2024-05-20 09:05', 'Hủy do vắng quá số buổi');

-- Câu 2:
SET SQL_SAFE_UPDATES = 0;

UPDATE enrollments
SET credits = credits + 1.0
WHERE status = 'Completed' AND enroll_time < '2000-01-01';

DELETE 
FROM academic_logs
WHERE log_time < '2024-05-20';

-- PHẦN 3
-- Câu 1:
SELECT full_name, major, gpa
FROM students
WHERE gpa > 3.8 OR major = 'Kỹ thuật PM';

-- Câu 2:
SELECT course_name, course_code
FROM courses
WHERE creation_date BETWEEN '1998-01-01' AND '2001-12-31' AND course_code LIKE 'A%';

-- Câu 3:
SELECT enrollment_id, enroll_time, credits
FROM enrollments
ORDER BY credits DESC
LIMIT 2 OFFSET 3 ;

-- PHẦN 4
-- Câu 1:

SELECT c.course_id, s.full_name, s.major, s.gpa, e.enroll_time
FROM students AS s
JOIN enrollments AS e 
ON s.student_id = e.student_id
JOIN courses AS c
ON e.course_id = c.course_id;

-- Câu 2:
SELECT s.full_name, SUM(e.credits) AS total_credit
FROM students AS s
JOIN enrollments AS e
ON s.student_id = e.student_id
WHERE status = 'Completed'
HAVING SUM(e.credits) > 120;

-- PHẦN 5
-- Câu 1:
CREATE INDEX  idx_credits_status
ON enrollments(status, credits);

-- Câu 2: 
CREATE VIEW view_student_name AS
SELECT s.full_name,
			COUNT(c.course_name) AS total_courses,
            SUM(e.credits) AS total_credit
FROM students AS s 
JOIN enrollments AS e
ON s.student_id = e.student_id
JOIN courses AS c
ON e.course_id = c.course_id
WHERE status <> 'Dropped'
GROUP BY s.full_name;

-- PHẦN 6:
DELIMITER //
CREATE TRIGGER trigger_after_update_enrollment_status
AFTER UPDATE ON status FOR EACH ROW
BEGIN
	IF status = 'Completed' THEN
    INSERT INTO academic_logs(detail_id,student_id, note)
    VALUES ('NEW.','1', 'Bắt đầu lớp học')
    END IF;
END//

DELIMITER ;

