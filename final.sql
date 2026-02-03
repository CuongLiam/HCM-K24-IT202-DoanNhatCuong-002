CREATE DATABASE final;
USE final;


-- =============================================================================
-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU (25 ĐIỂM)

-- DDL Thiết kế bảng
CREATE TABLE Customers(
	Customer_ID VARCHAR(20) PRIMARY KEY,
    Full_name VARCHAR(255) NOT NULL,
    Phone_Number VARCHAR(255) UNIQUE NOT NULL,
    Email VARCHAR(255) NOT NULL,
    Join_Date DATE DEFAULT '2026-2-3'
);

CREATE TABLE Insurance_Packages(
    Package_ID VARCHAR(20) PRIMARY KEY,
    Package_Name VARCHAR(255) NOT NULL,
    Max_Limit DECIMAL(15,2) CHECK (Max_Limit > 0), 
    Base_Premium DECIMAL(15,2) NOT NULL
);

CREATE TABLE Policies(
    Policy_ID VARCHAR(20) PRIMARY KEY,
    Customer_ID VARCHAR(20) NOT NULL,
    Package_ID VARCHAR(20) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    status ENUM('Active', 'Expired', 'Cancelled'),

    CONSTRAINT fk_policies_customers FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    CONSTRAINT fk_policies_packages FOREIGN KEY (Package_ID) REFERENCES Insurance_Packages(Package_ID)
);

CREATE TABLE Claims (
    Claim_ID VARCHAR(20) PRIMARY KEY,
    Policy_ID VARCHAR(20) NOT NULL,
    Claim_Date DATE NOT NULL,
    Claim_Amount DECIMAL(15,2) CHECK (Claim_Amount > 0), 
    status ENUM('Pending', 'Approved', 'Rejected') NOT NULL,

    CONSTRAINT fk_claims_policies FOREIGN KEY (Policy_ID) REFERENCES Policies(Policy_ID)
);

CREATE TABLE Claim_Processing_Log(
    Log_ID VARCHAR(20) PRIMARY KEY,
    Claim_ID VARCHAR(20) NOT NULL,
    Action_Detail VARCHAR(255) NOT NULL,
    Recorded_At DATETIME NOT NULL,
    Processor VARCHAR(255) NOT NULL,

    CONSTRAINT fk_log_claim FOREIGN KEY (Claim_ID) REFERENCES Claims(CLaim_ID)
);

-- DML CHÈN DỮ LIỆU MẪU

INSERT INTO Customers (Customer_ID, Full_Name, Phone_Number, Email, Join_Date) VALUES
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');

INSERT INTO Insurance_Packages (Package_ID, Package_Name, Max_Limit , Base_Premium ) VALUES
('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);

INSERT INTO Policies (Policy_ID, Customer_ID, Package_ID, Start_Date, End_Date, Status) VALUES
('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

INSERT INTO Claims (claim_id, policy_id, claim_date, claim_amount, status) VALUES
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor) VALUES
('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00:00', 'Admin_01'),
('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30:00', 'Admin_01'),
('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00:00', 'Admin_02'),
('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00:00', 'Admin_03'),
('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30:00', 'Accountant_01');


-- Tăng phí bảo hiểm cơ bản thêm 15% cho các gói có hạn mức > 500,000,000 VNĐ
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;

-- Xóa các nhật ký xử lý được ghi nhận trước ngày 20/6/2025
DELETE FROM Claim_Processing_Log
WHERE recorded_at < '2025-06-20 00:00:00';

-- SELECT * FROM Claim_Processing_Log;

-- =============================================================================
-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)

-- Câu 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026.
SELECT *
FROM Policies
WHERE Status = 'Active' AND YEAR(End_Date) = 2026;

-- Câu 2: Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây.
SELECT full_name, email
FROM Customers
WHERE full_name LIKE '%Hoàng%' AND YEAR(join_date) >= 2025;


-- Câu 3: Hiển thị top 3 yêu cầu bồi thường (Claims) có số tiền được yêu cầu cao nhất, bỏ qua yêu cầu cao nhất (lấy từ vị trí số 2 đến số 4).
SELECT *
FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;


-- =============================================================================
-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)

-- Câu 1: Sử dụng JOIN để hiển thị: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có).
SELECT c.full_name, ip.package_name, p.start_date, cl.claim_amount
FROM Customers c
JOIN Policies p ON c.customer_id = p.customer_id
JOIN Insurance_Packages ip ON p.package_id = ip.package_id
LEFT JOIN Claims cl ON p.policy_id = cl.policy_id;


-- Câu 2: Thống kê tổng số tiền bồi thường đã chi trả ('Approved') cho từng khách hàng. Chỉ hiện những người có tổng chi trả > 50.000.000 VNĐ.
SELECT c.customer_id, c.full_name, SUM(cl.claim_amount) AS total_approved_amount
FROM Customers c
JOIN Policies p ON c.customer_id = p.customer_id
JOIN Claims cl ON p.policy_id = cl.policy_id
WHERE cl.status = 'Approved'
GROUP BY c.customer_id, c.full_name
HAVING SUM(cl.claim_amount) > 50000000;

-- Câu 3: Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
SELECT ip.package_id, ip.package_name, COUNT(DISTINCT p.customer_id) AS customer_count
FROM Insurance_Packages ip
JOIN Policies p ON ip.package_id = p.package_id
GROUP BY ip.package_id, ip.package_name
ORDER BY customer_count DESC
LIMIT 1;


-- =============================================================================
-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)

-- Câu 1: Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
CREATE INDEX idx_policy_status_date ON Policies(status, start_date);

-- Câu 2: Tạo một View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, và Tổng phí bảo hiểm định kỳ họ phải trả.
CREATE VIEW vw_customer_summary AS
SELECT c.customer_id,c.full_name AS customer_name, COUNT(p.policy_id) AS total_policies,
	   SUM(ip.base_premium) AS total_premium_to_pay
FROM Customers c
LEFT JOIN Policies p ON c.customer_id = p.customer_id
LEFT JOIN Insurance_Packages ip ON p.package_id = ip.package_id
GROUP BY c.customer_id, c.full_name;

SELECT * FROM vw_customer_summary;


-- =============================================================================
-- PHẦN 5: TRIGGER (10 ĐIỂM)

-- Câu 1: Viết Trigger trg_after_claim_approved. Khi một yêu cầu bồi thường chuyển trạng thái sang 'Approved', tự động thêm một dòng vào Claim_Processing_Log với nội dung 'Payment processed to customer'.

DELIMITER $$
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
    IF NEW.status = 'Approved' AND OLD.status <> 'Approved' THEN
        INSERT INTO Claim_Processing_Log (
            log_id, claim_id, action_detail, recorded_at, processor
        )
        VALUES (
            CONCAT('L', LPAD(FLOOR(RAND() * 10000), 4, '0')),
            NEW.claim_id,
            'Payment processed to customer',
            NOW(),
            'System_Auto'
        );
    END IF;
END $$
DELIMITER ;

-- Test Trigger trg_after_claim_approved
-- UPDATE Claims SET status = 'Approved' WHERE claim_id = 'CLM902';
-- SELECT * FROM Claim_Processing_Log WHERE claim_id = 'CLM902';

-- Câu 2: Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'
DELIMITER $$
CREATE TRIGGER trg_prevent_delete_active_policy
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
    IF OLD.status = 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete an Active policy!';
    END IF;
END $$
DELIMITER ;

-- Test Trigger trg_prevent_delete_active_policy
-- DELETE FROM Policies WHERE policy_id = 'POL102';


-- =============================================================================
-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)

-- Câu 1: Viết Procedure sp_check_claim_limit nhận vào Mã yêu cầu bồi thường. Trả về tham số OUT message:
--   - 'Exceeded' nếu Số tiền yêu cầu > Hạn mức chi trả của gói bảo hiểm tương ứng.
--   - 'Valid' nếu Số tiền yêu cầu <= Hạn mức chi trả.

DELIMITER $$
CREATE PROCEDURE sp_check_claim_limit(
    IN p_claim_id VARCHAR(20),
    OUT message VARCHAR(20)
)
BEGIN
    DECLARE v_claim_amount DECIMAL(15,2);
    DECLARE v_max_limit DECIMAL(15,2);
    
    SELECT 
        cl.claim_amount,
        ip.max_limit
    INTO 
        v_claim_amount,
        v_max_limit
    FROM Claims cl
    JOIN Policies p ON cl.policy_id = p.policy_id
    JOIN Insurance_Packages ip ON p.package_id = ip.package_id
    WHERE cl.claim_id = p_claim_id;
    
    IF v_claim_amount > v_max_limit THEN
        SET message = 'Exceeded';
    ELSE
        SET message = 'Valid';
    END IF;
END $$
DELIMITER ;

-- Test Stored Procedure sp_check_claim_limit
-- CALL sp_check_claim_limit('CLM902', @result);
-- SELECT @result AS claim_limit_status;

-- Câu 2: Viết Procedure sp_cancel_policy để hủy một hợp đồng:
--   - Bắt đầu giao dịch (Transaction).
--   - Cập nhật trạng thái hợp đồng thành 'Cancelled'.
--   - Ghi log vào Claim_Processing_Log lý do 'Customer requested cancellation'.
--   - COMMIT nếu thành công, ROLLBACK nếu có lỗi xảy ra.

DELIMITER $$
CREATE PROCEDURE sp_cancel_policy(IN p_policy_id VARCHAR(10))
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_customer_id VARCHAR(10);
    
    DECLARE exit handler FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Failed to cancel policy. Transaction rolled back.';
    END;
    
    START TRANSACTION;
    
        SELECT status, customer_id
        INTO v_status, v_customer_id
        FROM Policies
        WHERE policy_id = p_policy_id
        FOR UPDATE;
        
        IF v_status IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Policy not found';
        END IF;
        
        -- Cập nhật trạng thái hợp đồng thành Cancelled
        UPDATE Policies
        SET status = 'Cancelled'
        WHERE policy_id = p_policy_id;
        
        -- Ghi log vào Claim_Processing_Log
        -- Lấy claim_id đầu tiên liên quan đến policy này
        INSERT INTO Claim_Processing_Log (
            log_id, claim_id, action_detail, recorded_at, processor
        )
        SELECT 
            CONCAT('L', LPAD(FLOOR(RAND() * 10000), 4, '0')),
            COALESCE(
                (SELECT claim_id FROM Claims WHERE policy_id = p_policy_id LIMIT 1),
                'CLM000'
            ),
            CONCAT('Customer requested cancellation for policy ', p_policy_id),
            NOW(),
            'System_CancelProc';
    
    -- Commit transaction
    COMMIT;
END $$
DELIMITER ;

-- Test Stored Procedure sp_cancel_policy
-- CALL sp_cancel_policy('POL104');
-- SELECT * FROM Policies WHERE policy_id = 'POL104';
-- SELECT * FROM Claim_Processing_Log ORDER BY recorded_at DESC LIMIT 3;

