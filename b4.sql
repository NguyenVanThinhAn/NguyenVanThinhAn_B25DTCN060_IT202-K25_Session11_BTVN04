SET SQL_SAFE_UPDATES = false;
DROP DATABASE test;
CREATE DATABASE test;

USE test;

CREATE TABLE patient(
	id int primary key,
    name varchar(255),
    phone varchar(10) unique,
    face_patient varchar(255) check(face_patient IN("BHYT","VIP","THUONG")),
    total_debt decimal(10,4),
    total_price decimal(10,4)
);

INSERT INTO patient (id, name, phone, face_patient, total_debt, total_price) VALUES
(1, 'Nguyen Van An', '0901234567', 'BHYT', 200.0000, 1200.5000),
(2, 'Tran Thi Binh', '0912345678', 'VIP', 0.0000, 8500.0000),
(3, 'Le Van Cuong', '0923456789', 'THUONG', 500.7500, 2300.7500),
(4, 'Pham Thi Dung', '0934567890', 'BHYT', 0.0000, 500.0000),
(5, 'Hoang Van Em', '0945678901', 'VIP', 100.2500, 1750.2500),
(6, 'Do Thi F', '0956789012', 'THUONG', 999.9900, 999.9900),
(7, 'Bui Van G', '0967890123', 'BHYT', 50.0000, 300.0000);

CREATE INDEX patient_info ON patient(id,phone);

DELIMITER //
CREATE PROCEDURE get_patient(IN in_id int, IN in_phone varchar(10), OUT result_debt decimal(10,4), OUT result_msg varchar(255))
BEGIN
	DECLARE id_patient int default null;
    
    -- Tận dụng Index để truy vấn
    SELECT id
    INTO id_patient
    FROM patient
    WHERE id = in_id;
    
    IF id_patient IS NULL THEN
		SELECT id
		INTO id_patient
		FROM patient
		WHERE phone = in_phone;
	END IF;
    
    SELECT total_debt
    INTO result_debt
    FROM patient
    WHERE id = id_patient;
    
    IF result_debt is null THEN
		SET result_msg = "Không hợp lệ!";
        SET result_debt = 0;
	ELSE
		SET result_msg = "Tổng nợ:";
	END IF;
END //
DELIMITER ;

CALL get_patient(null,"0923456789",@debt,@msg);
SELECT @msg as "kết quả",@debt as "tổng nợ";

-- Luồng thiết kế:
-- input: id, phone. Hoặc không có 1 trong 2,hoặc cả 2.
-- Để tận dụng Index tạo trước đó, kiểm tra lần lượt từ trái qua phải. Id trước, nếu không có thì qua phone.
-- Khi đã có id chuẩn, kiểm bắt đầu lấy tiền nợ.
-- khi:
	-- Đã có tiền nợ: thông tin msg trả về sẽ là "Tổng nợ", tiền nợ trả về đã được ghi đè trước đó
    -- Không có tiền nợ: thông tin msg trả về sẽ là "Không hợp lệ", tiền nợ trả về tự động về 0
-- Note: khi không có ID và phone hợp lệ thì chắc chắn tiền nợ cũng sẽ là NULL => tự động về trường hợp không có tiền nợ => "không hợp lệ"
-- Sau khi lấy được msg và debt thì xuất ra kết quả thôi.