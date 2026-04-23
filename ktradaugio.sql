-- Tạo và chọn database
CREATE DATABASE CompanyDB
USE CompanyDB;

-- 1.1 Bảng Department (Phòng ban)
CREATE TABLE Department (
    dept_id   INT          NOT NULL AUTO_INCREMENT,
    dept_name VARCHAR(100) NOT NULL,
    location  VARCHAR(100),
    PRIMARY KEY (dept_id)
);

-- 1.2 Bảng Employee (Nhân viên)
CREATE TABLE Employee (
    emp_id     INT            NOT NULL AUTO_INCREMENT,
    emp_name   VARCHAR(100)   NOT NULL,
    gender     INT            DEFAULT 1,
    birth_date DATE,
    salary     DECIMAL(15, 2),
    dept_id    INT,
    PRIMARY KEY (emp_id),
    CONSTRAINT fk_emp_dept
        FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
        ON UPDATE CASCADE
);

-- 1.3 Bảng Project (Dự án)
CREATE TABLE Project (
    project_id   INT          NOT NULL AUTO_INCREMENT,
    project_name VARCHAR(150) NOT NULL,
    emp_id       INT,
    start_date   DATE         DEFAULT (CURRENT_DATE),
    end_date     DATE,
    PRIMARY KEY (project_id),
    CONSTRAINT fk_project_emp
        FOREIGN KEY (emp_id) REFERENCES Employee(emp_id)
);

-- 2.1 Thêm cột email (VARCHAR(100), UNIQUE) vào bảng Employee
ALTER TABLE Employee
    ADD COLUMN email VARCHAR(100) UNIQUE;

-- 2.2 Sửa kiểu dữ liệu project_name thành VARCHAR(200)
ALTER TABLE Project
    MODIFY COLUMN project_name VARCHAR(200) NOT NULL;

-- 2.3 Thêm ràng buộc CHECK: end_date >= start_date
ALTER TABLE Project
    ADD CONSTRAINT chk_project_dates
        CHECK (end_date IS NULL OR end_date >= start_date);

-- Bảng Department
INSERT INTO Department (dept_id, dept_name, location) VALUES
    (1, 'IT',        'Ha Noi'),
    (2, 'HR',        'HCM'),
    (3, 'Marketing', 'Da Nang');

-- Bảng Employee
INSERT INTO Employee (emp_id, emp_name, gender, birth_date, salary, dept_id, email) VALUES
    (1, 'Nguyen Van A', 1, '1990-01-15', 1500, 1, 'a@gmail.com'),
    (2, 'Tran Thi B',   0, '1995-05-20', 1200, 1, 'b@gmail.com'),
    (3, 'Le Minh C',    1, '1988-10-10', 2000, 2, 'c@gmail.com'),
    (4, 'Pham Thi D',   0, '1992-12-05', 1800, 3, 'd@gmail.com');

-- Bảng Project
INSERT INTO Project (project_id, project_name, emp_id, start_date, end_date) VALUES
    (101, 'Website Redesign',   1, '2024-01-01', '2024-06-01'),
    (102, 'Recruitment System', 3, '2024-02-01', '2024-08-01'),
    (103, 'Marketing Campaign', 4, '2024-03-01', NULL);

-- Tăng salary thêm 200 cho nhân viên thuộc phòng IT (dept_id = 1)
UPDATE Employee
SET salary = salary + 200
WHERE dept_id = 1;

-- Cập nhật end_date = '2024-12-31' cho các dự án đang NULL
UPDATE Project
SET end_date = '2024-12-31'
WHERE end_date IS NULL;

-- Xóa các dự án có start_date trước '2024-02-01'
DELETE FROM Project
WHERE start_date < '2024-02-01';

-- 4.1 CASE & AS: Hiển thị emp_name, email và gender_name
SELECT
    emp_name,
    email,
    CASE gender
        WHEN 1 THEN 'Nam'
        WHEN 0 THEN 'Nữ'
        ELSE 'Khác'
    END AS gender_name
FROM Employee;

-- 4.2 Hàm hệ thống: emp_name viết hoa và tuổi hiện tại
SELECT
    UPPER(emp_name) AS emp_name_upper,
    TIMESTAMPDIFF(YEAR, birth_date, CURDATE()) AS age
FROM Employee;

-- 4.3 INNER JOIN: emp_name, salary và dept_name
SELECT
    e.emp_name,
    e.salary,
    d.dept_name
FROM Employee e
INNER JOIN Department d ON e.dept_id = d.dept_id;

-- 4.4 ORDER BY & LIMIT: 2 nhân viên lương cao nhất
SELECT
    emp_id,
    emp_name,
    salary
FROM Employee
ORDER BY salary DESC
LIMIT 2;

-- 4.5 GROUP BY & HAVING: Số nhân viên theo phòng ban (>= 2 người)
SELECT
    d.dept_name,
    COUNT(e.emp_id) AS so_nhan_vien
FROM Employee e
INNER JOIN Department d ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name
HAVING COUNT(e.emp_id) >= 2;
-- 4.6 Scalar Subquery: Nhân viên có lương cao hơn lương trung bình
SELECT
    emp_id,
    emp_name,
    salary
FROM Employee
WHERE salary > (
    SELECT AVG(salary) FROM Employee
);

-- 4.7 IN Operator Subquery: Nhân viên đang tham gia ít nhất một dự án
SELECT
    emp_id,
    emp_name,
    email,
    salary
FROM Employee
WHERE emp_id IN (
    SELECT DISTINCT emp_id FROM Project WHERE emp_id IS NOT NULL
);

-- 4.8 Correlated Subquery: Nhân viên có lương cao nhất trong phòng ban của họ
SELECT
    e.emp_id,
    e.emp_name,
    e.salary,
    e.dept_id
FROM Employee e
WHERE e.salary = (
    SELECT MAX(e2.salary)
    FROM Employee e2
    WHERE e2.dept_id = e.dept_id
);
