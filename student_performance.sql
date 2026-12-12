-- Student Performance and Academic Records Management
-- SQL dialect: MySQL 8.0+
-- Author: [Your Name]
-- Purpose: Practice database creation, CRUD, filtering, joins,
-- aggregate functions, grouping, subqueries, and ranking.

CREATE DATABASE IF NOT EXISTS student_performance;
USE student_performance;

-- 1. Create tables
DROP TABLE IF EXISTS marks;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS courses;

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    year_of_study INT NOT NULL,
    email VARCHAR(120) UNIQUE
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INT NOT NULL
);

CREATE TABLE marks (
    mark_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    marks_obtained DECIMAL(5,2) NOT NULL,
    exam_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    CHECK (marks_obtained BETWEEN 0 AND 100)
);

-- 2. Insert sample records
INSERT INTO students VALUES
(1, 'Aarav Sharma', 'CSE', 4, 'aarav@example.com'),
(2, 'Diya Reddy', 'AIML', 4, 'diya@example.com'),
(3, 'Kabir Rao', 'CSE', 3, 'kabir@example.com'),
(4, 'Meera Nair', 'ECE', 4, 'meera@example.com'),
(5, 'Ishaan Patel', 'AIML', 3, 'ishaan@example.com'),
(6, 'Ananya Das', 'CSE', 2, 'ananya@example.com');

INSERT INTO courses VALUES
(101, 'Database Management Systems', 4),
(102, 'Python Programming', 3),
(103, 'Data Structures', 4);

INSERT INTO marks VALUES
(1, 1, 101, 88, '2026-10-10'),
(2, 1, 102, 92, '2026-10-12'),
(3, 2, 101, 95, '2026-10-10'),
(4, 2, 102, 89, '2026-10-12'),
(5, 3, 101, 76, '2026-10-10'),
(6, 3, 103, 81, '2026-10-14'),
(7, 4, 101, 84, '2026-10-10'),
(8, 4, 103, 79, '2026-10-14'),
(9, 5, 102, 91, '2026-10-12'),
(10, 5, 103, 87, '2026-10-14'),
(11, 6, 101, 73, '2026-10-10'),
(12, 6, 102, 80, '2026-10-12');

-- 3. Basic retrieval
-- Q1. Display all students.
SELECT * FROM students;

-- Q2. Display students from the AIML department.
SELECT student_id, student_name
FROM students
WHERE department = 'AIML';

-- Q3. Display students in descending order of year of study.
SELECT *
FROM students
ORDER BY year_of_study DESC, student_name ASC;

-- 4. Aggregate functions
-- Q4. Find the average, highest, and lowest marks.
SELECT
    AVG(marks_obtained) AS average_marks,
    MAX(marks_obtained) AS highest_marks,
    MIN(marks_obtained) AS lowest_marks
FROM marks;

-- Q5. Count the number of students in each department.
SELECT department, COUNT(*) AS student_count
FROM students
GROUP BY department;

-- Q6. Show courses whose average mark is at least 85.
SELECT c.course_name, AVG(m.marks_obtained) AS average_marks
FROM courses c
JOIN marks m ON c.course_id = m.course_id
GROUP BY c.course_id, c.course_name
HAVING AVG(m.marks_obtained) >= 85;

-- 5. Joins
-- Q7. Display each student's marks with the course name.
SELECT s.student_name, c.course_name, m.marks_obtained
FROM students s
INNER JOIN marks m ON s.student_id = m.student_id
INNER JOIN courses c ON m.course_id = c.course_id
ORDER BY s.student_name, c.course_name;

-- Q8. Display all students, including those without marks.
SELECT s.student_name, m.course_id, m.marks_obtained
FROM students s
LEFT JOIN marks m ON s.student_id = m.student_id;

-- 6. Subqueries
-- Q9. Find students whose marks are above the overall average.
SELECT DISTINCT s.student_id, s.student_name
FROM students s
JOIN marks m ON s.student_id = m.student_id
WHERE m.marks_obtained > (SELECT AVG(marks_obtained) FROM marks);

-- Q10. Find the second-highest distinct mark.
SELECT MAX(marks_obtained) AS second_highest_mark
FROM marks
WHERE marks_obtained < (SELECT MAX(marks_obtained) FROM marks);

-- Q11. Find students who scored above the average in DBMS.
SELECT s.student_name, m.marks_obtained
FROM students s
JOIN marks m ON s.student_id = m.student_id
JOIN courses c ON m.course_id = c.course_id
WHERE c.course_name = 'Database Management Systems'
  AND m.marks_obtained > (
      SELECT AVG(m2.marks_obtained)
      FROM marks m2
      JOIN courses c2 ON m2.course_id = c2.course_id
      WHERE c2.course_name = 'Database Management Systems'
  );

-- 7. Ranking
-- Q12. Rank students by their average marks.
SELECT
    s.student_id,
    s.student_name,
    ROUND(AVG(m.marks_obtained), 2) AS average_marks,
    DENSE_RANK() OVER (ORDER BY AVG(m.marks_obtained) DESC) AS class_rank
FROM students s
JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.student_name;

-- 8. Update and delete examples (run separately if you want to see the effect)
-- Q13. Update a student's department.
-- UPDATE students SET department = 'CSE' WHERE student_id = 5;

-- Q14. Delete a mark record.
-- DELETE FROM marks WHERE mark_id = 12;

-- End of project.
