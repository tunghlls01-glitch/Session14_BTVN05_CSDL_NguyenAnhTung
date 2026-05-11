USE Session14_btvn01;
-- tìm giường
DELIMITER $$ 
CREATE PROCEDURE find_a_bed(IN p_dept_id INT, OUT p_bed_id INT)
BEGIN
	-- tìm 1 giường trong khoa 
	SELECT bed_id INTO p_bed_id
    FROM beds
    WHERE dept_id = p_dept_id AND patient_id IS NULL
    LIMIT 1;
END $$
DELIMITER ;

-- nhập viện 
DELIMITER $$
CREATE PROCEDURE emergency_hospitalization (IN p_appointment_id INT, IN p_patient_id INT, IN p_doctor_id INT, IN p_appointment_date DATETIME, IN p_dept_id INT, OUT p_message TEXT)
BEGIN 
	DECLARE v_bed_id INT;
    DECLARE v_patient_count INT;
    DECLARE v_dept_count INT;	
    START TRANSACTION;
    -- kiểm tra khoa tồn tại 
    SELECT COUNT(*) INTO v_dept_count
    FROM departments
    WHERE dept_id = p_dept_id;
    IF v_dept_count = 0 THEN 
		ROLLBACK;
        SET p_message = 'Lỗi: khoa không tồn tại';
	ELSE 
		-- kiểm tra bệnh nhân có ở giường đó không
        SELECT COUNT(*) INTO v_patient_count
        FROM beds
        WHERE patient_id = p_patient_id;
        IF v_patient_count > 0 THEN
			ROLLBACK;
            SET p_message = 'Lỗi: Bệnh nhân đang lưu trú';
		ELSE 
			-- gọi hàm tìm giường 
            CALL find_a_bed(p_dept_id, v_bed_id);
            -- hết giường 
            IF v_bed_id  IS NULL THEN 
				ROLLBACK;
                SET p_message = 'Lỗi: Khoa hiện đã hết giường';
			ELSE 
				-- tạo lịch khám
                INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
                VALUES (p_appointment_id, p_patient_id, p_doctor_id, p_appointment_date, 'Pending');
                -- gán giường mới
                UPDATE Beds
                SET patient_id = p_patient_id
                WHERE bed_id = v_bed_id;
                COMMIT;
                SET p_message = 'Nhập viện thành công';
            END IF;
		END IF;
	END IF;
END $$
DELIMITER ;

-- test--
-- nhập viên thành công
CALL emergency_hospitalization(2001, 3, 101, '2026-07-01 08:00:00',2,@msg);
SELECT @msg;
-- hết giường
CALL emergency_hospitalization(2002,3,101,'2026-07-01 09:00:00',3,@msg);
SELECT @msg;
-- bệnh nhân đang nội trú
CALL emergency_hospitalization(2003,1,101,'2026-07-01 10:00:00',2,@msg);
SELECT @msg;
-- khoa không tồn tại
CALL emergency_hospitalization(2004,3,101,'2026-07-01 11:00:00',999,@msg);
SELECT @msg;