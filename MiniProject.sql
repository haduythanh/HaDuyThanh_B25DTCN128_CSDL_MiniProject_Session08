CREATE DATABASE db_car;
USE db_car;

DROP DATABASE db_car;

CREATE TABLE Customers (
    customer_id VARCHAR(10) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    license_no VARCHAR(20) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL,
    address VARCHAR(200)
);

CREATE TABLE Staffs (
    staff_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    branch VARCHAR(50) NOT NULL,
    salary_base DECIMAL(15, 2) NOT NULL CHECK(salary_base >= 0),
    performance_score DECIMAL(3, 2) DEFAULT 0 CHECK(performance_score BETWEEN 0 AND 5)
);

CREATE TABLE Rentals (
    rental_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(10) NOT NULL,
    staff_id VARCHAR(10) NOT NULL,
    rental_date TIMESTAMP NOT NULL,
    return_date TIMESTAMP NOT NULL,
    status ENUM('Booked', 'PickedUp', 'Returned', 'Cancelled') NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (staff_id) REFERENCES Staffs(staff_id)
);

CREATE TABLE Payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    rental_id INT,
    payment_method VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(15, 2) CHECK(amount >= 0),
    FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id)
);

INSERT INTO Customers (customer_id, full_name, license_no, phone, address) VALUES 
('T001', 'Nguyen Van A', 'B2-012345678', '0901234567', '123 Le Loi, Quan 1, TP.HCM'),
('T002', 'Tran Thi B', 'A1-987654321', '0912345678', '456 Nguyen Hue, Quan 1, TP.HCM'),
('T003', 'Le Van C', 'C-555666777', '0987654321', '789 Dien Bien Phu, Binh Thanh, TP.HCM'),
('T004', 'Pham Minh D', 'B2-111222333', '0933444555', '101 Nguyen Trai, Quan 5, TP.HCM'),
('T005', 'Hoang Thi E', 'A1-444555666', '0944555666', '202 Tran Hung Dao, Quan 5, TP.HCM');

INSERT INTO Staffs (staff_id, full_name, branch, salary_base, performance_score) VALUES
('NV001', 'Nguyen Van A', 'Ha Noi', 15000000, 4.5),
('NV002', 'Tran Thi B', 'Ho Chi Minh', 18000000, 4.1),
('NV003', 'Le Van C', 'Da Nang', 12000000, 3.5),
('NV004', 'Pham Thi D', 'Ha Noi', 20000000, 5.0),
('NV005', 'Hoang Van E', 'Ho Chi Minh', 10000000, 2.0);

INSERT INTO Rentals (customer_id, staff_id, rental_date, return_date, status) VALUES
('T001', 'NV001', '2023-10-01', '2023-10-03', 'Returned'),
('T002', 'NV002', '2023-10-05', '2023-10-07', 'Returned'),
('T003', 'NV001', '2023-10-10', '2023-10-12', 'PickedUp'),
('T004', 'NV003', '2023-10-15', '2023-10-16', 'Booked'),
('T005', 'NV002', '2023-10-20', '2023-10-21', 'Cancelled');

INSERT INTO Payments (rental_id, payment_method, payment_date, amount) VALUES
(1, 'Credit Card', '2026-04-20', 1500000),
(2, 'Cash', '2026-04-21', 750000),
(3, 'Bank Transfer', '2026-04-22', 2000000),
(4, 'Credit Card', '2026-04-23', 5000000),
(5, 'E-Wallet', '2026-04-24', 1207500);

SELECT * FROM Customers;
SELECT * FROM Staffs;
SELECT * FROM Rentals;
SELECT * FROM Payments;

-- I. Khởi tạo và Cập nhật
UPDATE Customers 
SET address = 'Lien Chieu, Da Nang'
WHERE customer_id = 'T003';

UPDATE Staffs
SET salary_base = salary_base * 1.1 
AND performance_score = '4.8'
WHERE staff_id = 'NV002';

DELETE FROM Rentals 
WHERE status = 'Cancelled' 
AND rental_date < '2024-01-01';

ALTER TABLE Customers 
MODIFY COLUMN address VARCHAR(200) DEFAULT 'Unknown';

ALTER TABLE Staffs
ADD email VARCHAR(100) NOT NULL; 

UPDATE Payments 
SET amount = amount * 0.95
WHERE rental_id = 2;

ALTER TABLE Rentals
ADD CHECK(return_date >= rental_date);

-- II. Truy vấn dữ liệu cơ bản
SELECT full_name, performance_score, branch FROM Staffs
WHERE performance_score BETWEEN 4 AND 5 AND (branch = 'Ha Noi');

SELECT full_name, performance_score, branch FROM Staffs
WHERE full_name LIKE '%Hoang%';

SELECT rental_id, rental_date, status FROM Rentals
ORDER BY rental_date DESC;

SELECT * FROM Payments
WHERE payment_method = 'Credit Card'
ORDER BY payment_date DESC
LIMIT 3;

SELECT staff_id, full_name FROM Staffs
LIMIT 2 OFFSET 3;

SELECT * FROM Payments
WHERE amount BETWEEN 1000000 AND 5000000;

SELECT DISTINCT city 
FROM Staffs;

SELECT * FROM Staffs 
WHERE city IN ('Hanoi', 'Da Nang');

SELECT * FROM Rentals 
WHERE rental_date >= '2024-10-01' AND rental_date < '2024-11-01';

SELECT * FROM Customers 
WHERE license_no IS NULL;

-- III. Truy vấn nâng cao 
-- 11. Hiển thị rental_id, full_name (khách), full_name (nhân viên) và status của các hợp đồng có trạng thái 'PickedUp'.
SELECT r.rental_id, c.full_name AS customer_name, s.full_name AS staff_name, r.status
FROM Rentals AS r
INNER JOIN Customers AS c 
ON r.customer_id = c.customer_id
JOIN Staffs AS s 
ON r.staff_id = s.staff_id
WHERE r.status = 'PickedUp';

-- 12. Liệt kê tất cả nhân viên và mã hợp đồng họ đã xử lý (bao gồm cả nhân viên chưa có hợp đồng nào).
SELECT s.full_name, r.rental_id
FROM Staffs AS s
LEFT JOIN Rentals AS r 
ON s.staff_id = r.staff_id;

-- 13. Tính tổng doanh thu (SUM(amount)) thu được từ mỗi phương thức thanh toán.
SELECT payment_method, SUM(amount) AS total_revenue
FROM Payments
GROUP BY payment_method;

-- 14. Thống kê số lượng hợp đồng mỗi nhân viên đã thực hiện. Chỉ hiện người có trên 2 hợp đồng.
SELECT staff_id, COUNT(rental_id) AS total_rentals
FROM Rentals
GROUP BY staff_id
HAVING COUNT(rental_id) > 2;

-- 15. Tìm nhân viên có lương cơ bản cao hơn mức lương trung bình của toàn công ty.
SELECT staff_id, full_name, salary_base
FROM Staffs
WHERE salary_base > (SELECT AVG(salary_base) FROM Staffs);

-- 16. Hiển thị tên khách hàng và tổng tiền họ đã chi trả cho các hợp đồng đã hoàn tất ('Returned').
SELECT c.full_name, SUM(p.amount) AS total_spent
FROM Customers c
JOIN Rentals AS r
ON c.customer_id = r.customer_id
JOIN Payments AS p 
ON r.rental_id = p.rental_id
WHERE r.status = 'Returned'
GROUP BY c.customer_id, c.full_name;

-- 17. Xuất báo cáo gồm: rental_id, customer_name, staff_name, payment_method và amount.
SELECT r.rental_id, c.full_name AS customer_name, s.full_name AS staff_name, p.payment_method, p.amount
FROM Rentals AS r
JOIN Customers AS c 
ON r.customer_id = c.customer_id
JOIN Staffs AS s 
ON r.staff_id = s.staff_id
LEFT JOIN Payments AS p
ON r.rental_id = p.rental_id;