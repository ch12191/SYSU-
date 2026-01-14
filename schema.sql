-- 1. 初始化数据库环境
CREATE DATABASE IF NOT EXISTS HOMS CHARACTER SET utf8mb4;
USE HOMS;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0; -- 临时关闭外键检查以顺利删表重建

-- =============================================
-- 2. 基础信息模块 (科室, 员工, 医生, 诊室)
-- =============================================

-- 2.1 科室表
DROP TABLE IF EXISTS `Departments`;
CREATE TABLE `Departments` (
  `dept_id` INT NOT NULL AUTO_INCREMENT COMMENT '科室ID',
  `dept_name` VARCHAR(50) NOT NULL COMMENT '名称',
  `location` VARCHAR(100) COMMENT '位置',
  PRIMARY KEY (`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='科室表';

-- 2.2 员工表 (基础身份)
DROP TABLE IF EXISTS `Staff`;
CREATE TABLE `Staff` (
  `staff_id` INT NOT NULL AUTO_INCREMENT COMMENT '员工ID',
  `name` VARCHAR(50) NOT NULL COMMENT '姓名',
  `role` ENUM('Doctor', 'Nurse', 'Admin', 'FrontDesk') NOT NULL COMMENT '角色',
  `dept_id` INT DEFAULT NULL COMMENT '所属科室',
  `phone` VARCHAR(20) DEFAULT NULL COMMENT '电话',
  `status` VARCHAR(20) DEFAULT 'Active' COMMENT '状态',
  PRIMARY KEY (`staff_id`),
  KEY `fk_staff_dept` (`dept_id`),
  CONSTRAINT `fk_staff_dept` FOREIGN KEY (`dept_id`) REFERENCES `Departments` (`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='员工表';

-- 2.3 医生表 (扩展信息)
DROP TABLE IF EXISTS `Doctor`;
CREATE TABLE `Doctor` (
  `doctor_id` INT NOT NULL AUTO_INCREMENT COMMENT '医生ID',
  `staff_id` INT NOT NULL COMMENT '员工ID',
  `name` VARCHAR(50) NOT NULL COMMENT '姓名',
  `title` VARCHAR(50) DEFAULT NULL COMMENT '职称',
  `license_number` VARCHAR(50) DEFAULT NULL COMMENT '执业证号',
  `dept_id` INT DEFAULT NULL COMMENT '科室ID',
  PRIMARY KEY (`doctor_id`),
  KEY `fk_doctor_staff` (`staff_id`),
  KEY `fk_doctor_dept` (`dept_id`),
  CONSTRAINT `fk_doctor_staff` FOREIGN KEY (`staff_id`) REFERENCES `Staff` (`staff_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_doctor_dept` FOREIGN KEY (`dept_id`) REFERENCES `Departments` (`dept_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='医生表';

-- 2.4 诊室表
DROP TABLE IF EXISTS `ConsultingRooms`;
CREATE TABLE `ConsultingRooms` (
  `room_id` INT NOT NULL AUTO_INCREMENT COMMENT '诊室ID',
  `room_number` VARCHAR(20) NOT NULL COMMENT '房间号',
  `dept_id` INT DEFAULT NULL,
  PRIMARY KEY (`room_id`),
  KEY `fk_room_dept` (`dept_id`),
  CONSTRAINT `fk_room_dept` FOREIGN KEY (`dept_id`) REFERENCES `Departments` (`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='诊室表';

-- =============================================
-- 3. 运营与资源模块 (排班, 报表)
-- =============================================

-- 3.1 收入报表
DROP TABLE IF EXISTS `IncomeReport`;
CREATE TABLE `IncomeReport` (
  `report_id` INT NOT NULL AUTO_INCREMENT COMMENT '报表ID',
  `report_date` DATE NOT NULL COMMENT '统计日期',
  `dept_id` INT DEFAULT NULL COMMENT '科室ID',
  `doctor_id` INT DEFAULT NULL COMMENT '医生ID',
  `total_income` DECIMAL(10,2) DEFAULT NULL COMMENT '总收入',
  `visit_count` INT DEFAULT NULL COMMENT '就诊数',
  PRIMARY KEY (`report_id`),
  KEY `fk_report_dept` (`dept_id`),
  KEY `fk_report_doctor` (`doctor_id`),
  CONSTRAINT `fk_report_dept` FOREIGN KEY (`dept_id`) REFERENCES `Departments` (`dept_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_report_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `Doctor` (`doctor_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收入报表';

-- 3.2 医生排班表
DROP TABLE IF EXISTS `Schedules`;
CREATE TABLE `Schedules` (
  `schedule_id` INT NOT NULL AUTO_INCREMENT,
  `doctor_id` INT NOT NULL,
  `room_id` INT DEFAULT NULL,
  `work_date` DATE NOT NULL COMMENT '日期',
  `start_time` TIME NOT NULL COMMENT '开始时间',
  `end_time` TIME NOT NULL COMMENT '结束时间',
  `is_available` BOOLEAN DEFAULT TRUE COMMENT '可用状态',
  PRIMARY KEY (`schedule_id`),
  KEY `fk_schedule_doctor` (`doctor_id`),
  KEY `fk_schedule_room` (`room_id`),
  CONSTRAINT `fk_schedule_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `Staff` (`staff_id`),
  CONSTRAINT `fk_schedule_room` FOREIGN KEY (`room_id`) REFERENCES `ConsultingRooms` (`room_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='医生排班表';

-- =============================================
-- 4. 核心业务模块 (病人, 预约, 就诊)
-- =============================================

-- 4.1 病人表
DROP TABLE IF EXISTS `Patients`;
CREATE TABLE `Patients` (
  `patient_id` INT NOT NULL AUTO_INCREMENT COMMENT '病人ID',
  `name` VARCHAR(50) NOT NULL,
  `gender` CHAR(1) DEFAULT NULL COMMENT '性别 M/F',
  `birth_date` DATE DEFAULT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `id_card` VARCHAR(18) DEFAULT NULL COMMENT '身份证号',
  `balance` DECIMAL(10, 2) DEFAULT 0.00 COMMENT '余额',
  PRIMARY KEY (`patient_id`),
  UNIQUE KEY `uk_id_card` (`id_card`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='病人表';

-- 4.2 预约表
DROP TABLE IF EXISTS `Appointments`;
CREATE TABLE `Appointments` (
  `appt_id` INT NOT NULL AUTO_INCREMENT,
  `patient_id` INT DEFAULT NULL,
  `dept_id` INT DEFAULT NULL,
  `doctor_id` INT DEFAULT NULL,
  `appt_time` DATETIME NOT NULL COMMENT '预约时间',
  `status` ENUM('Scheduled', 'Completed', 'Cancelled') DEFAULT 'Scheduled',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`appt_id`),
  KEY `fk_appt_patient` (`patient_id`),
  KEY `fk_appt_dept` (`dept_id`),
  KEY `fk_appt_doctor` (`doctor_id`),
  CONSTRAINT `fk_appt_dept` FOREIGN KEY (`dept_id`) REFERENCES `Departments` (`dept_id`),
  CONSTRAINT `fk_appt_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `Staff` (`staff_id`),
  CONSTRAINT `fk_appt_patient` FOREIGN KEY (`patient_id`) REFERENCES `Patients` (`patient_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约表';

-- 4.3 就诊信息表
DROP TABLE IF EXISTS `Consultations`;
CREATE TABLE `Consultations` (
  `consultation_id` INT NOT NULL AUTO_INCREMENT COMMENT '就诊ID',
  `patient_id` INT DEFAULT NULL,
  `dept_id` INT DEFAULT NULL,
  `room_id` INT DEFAULT NULL,
  `doctor_id` INT DEFAULT NULL,
  `appt_id` INT DEFAULT NULL COMMENT '关联预约ID',
  `visit_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `status` ENUM('Waiting', 'In_Consultation', 'Finished', 'Left') DEFAULT 'Waiting',
  PRIMARY KEY (`consultation_id`),
  KEY `fk_consult_patient` (`patient_id`),
  KEY `fk_consult_dept` (`dept_id`),
  KEY `fk_consult_room` (`room_id`),
  KEY `fk_consult_appt` (`appt_id`),
  CONSTRAINT `fk_consult_appt` FOREIGN KEY (`appt_id`) REFERENCES `Appointments` (`appt_id`),
  CONSTRAINT `fk_consult_dept` FOREIGN KEY (`dept_id`) REFERENCES `Departments` (`dept_id`),
  CONSTRAINT `fk_consult_patient` FOREIGN KEY (`patient_id`) REFERENCES `Patients` (`patient_id`),
  CONSTRAINT `fk_consult_room` FOREIGN KEY (`room_id`) REFERENCES `ConsultingRooms` (`room_id`),
  CONSTRAINT `fk_consult_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `Doctor` (`doctor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='就诊信息表';

-- =============================================
-- 5. 医疗与处方模块 (病历, 药品, 处方)
-- =============================================

-- 5.1 病历表
DROP TABLE IF EXISTS `MedicalRecords`;
CREATE TABLE `MedicalRecords` (
  `record_id` INT NOT NULL AUTO_INCREMENT,
  `consultation_id` INT DEFAULT NULL,
  `chief_complaint` TEXT COMMENT '主诉',
  `diagnosis` TEXT COMMENT '诊断',
  `advice` TEXT COMMENT '医嘱',
  PRIMARY KEY (`record_id`),
  KEY `fk_record_consult` (`consultation_id`),
  CONSTRAINT `fk_record_consult` FOREIGN KEY (`consultation_id`) REFERENCES `Consultations` (`consultation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='病历表';

-- 5.2 药品表
DROP TABLE IF EXISTS `Medicines`;
CREATE TABLE `Medicines` (
  `medicine_id` INT NOT NULL AUTO_INCREMENT COMMENT '药品ID',
  `name` VARCHAR(100) NOT NULL COMMENT '名称',
  `specification` VARCHAR(100) DEFAULT NULL COMMENT '规格',
  `unit` VARCHAR(20) DEFAULT NULL COMMENT '计价单位',
  `price` DECIMAL(10,2) DEFAULT NULL COMMENT '单价',
  `stock` INT DEFAULT 0 COMMENT '库存',
  PRIMARY KEY (`medicine_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品表';

-- 5.3 处方表
DROP TABLE IF EXISTS `Prescriptions`;
CREATE TABLE `Prescriptions` (
  `prescription_id` INT NOT NULL AUTO_INCREMENT COMMENT '处方ID',
  `record_id` INT NOT NULL COMMENT '病历ID',
  `doctor_id` INT NOT NULL COMMENT '医生ID',
  `prescription_date` DATE DEFAULT NULL COMMENT '开方日期',
  `total_amount` DECIMAL(10,2) DEFAULT NULL COMMENT '总金额',
  PRIMARY KEY (`prescription_id`),
  KEY `fk_presc_record` (`record_id`),
  KEY `fk_presc_doctor` (`doctor_id`),
  CONSTRAINT `fk_presc_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `Doctor` (`doctor_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_presc_record` FOREIGN KEY (`record_id`) REFERENCES `MedicalRecords` (`record_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='处方表';

-- 5.4 处方明细表
DROP TABLE IF EXISTS `PrescriptionDetails`;
CREATE TABLE `PrescriptionDetails` (
  `detail_id` INT NOT NULL AUTO_INCREMENT COMMENT '明细ID',
  `prescription_id` INT NOT NULL COMMENT '处方ID',
  `medicine_id` INT NOT NULL COMMENT '药品ID',
  `usage_method` VARCHAR(100) DEFAULT NULL COMMENT '用法',
  `quantity` INT DEFAULT NULL COMMENT '数量',
  `unit_price` DECIMAL(10,2) DEFAULT NULL COMMENT '单价',
  PRIMARY KEY (`detail_id`),
  KEY `fk_detail_presc` (`prescription_id`),
  KEY `fk_detail_med` (`medicine_id`),
  CONSTRAINT `fk_detail_med` FOREIGN KEY (`medicine_id`) REFERENCES `Medicines` (`medicine_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_detail_presc` FOREIGN KEY (`prescription_id`) REFERENCES `Prescriptions` (`prescription_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='处方明细表';

-- =============================================
-- 6. 财务模块 (发票)
-- =============================================

DROP TABLE IF EXISTS `Invoices`;
CREATE TABLE `Invoices` (
  `invoice_id` INT NOT NULL AUTO_INCREMENT,
  `consultation_id` INT DEFAULT NULL,
  `total_amount` DECIMAL(10, 2) DEFAULT NULL,
  `insurance_pay` DECIMAL(10, 2) DEFAULT 0.00 COMMENT '医保支付',
  `self_pay` DECIMAL(10, 2) DEFAULT 0.00 COMMENT '自费',
  `status` ENUM('Unpaid', 'Paid') DEFAULT 'Unpaid',
  `pay_time` DATETIME DEFAULT NULL,
  PRIMARY KEY (`invoice_id`),
  KEY `fk_invoice_consult` (`consultation_id`),
  CONSTRAINT `fk_invoice_consult` FOREIGN KEY (`consultation_id`) REFERENCES `Consultations` (`consultation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收费/发票表';

SET FOREIGN_KEY_CHECKS = 1;



-- 需求 ① ：预约挂号
DROP PROCEDURE IF EXISTS `sp_create_appointment`;
DELIMITER //
CREATE PROCEDURE `sp_create_appointment`(
    IN p_name VARCHAR(50),
    IN p_gender CHAR(1),
    IN p_birth_date DATE,
    IN p_phone VARCHAR(20),
    IN p_id_card VARCHAR(18),
    IN p_dept_id INT,
    IN p_doctor_id INT,
    IN p_appt_time DATETIME
)
BEGIN
    DECLARE v_patient_id INT;
    START TRANSACTION;
    -- 1. 处理患者信息 (存在则更新，不存在则插入)
    INSERT INTO `Patients` (`name`, `gender`, `birth_date`, `phone`, `id_card`, `balance`)
    VALUES (p_name, p_gender, p_birth_date, p_phone, p_id_card, 0.00)
    ON DUPLICATE KEY UPDATE
        `name` = p_name, `gender` = p_gender, `birth_date` = p_birth_date, `phone` = p_phone;
        
    SELECT `patient_id` INTO v_patient_id FROM `Patients` WHERE `id_card` = p_id_card;
    
    -- 2. 插入预约记录
    INSERT INTO `Appointments` (`patient_id`, `dept_id`, `doctor_id`, `appt_time`, `status`)
    VALUES (v_patient_id, p_dept_id, p_doctor_id, p_appt_time, 'Scheduled');
    
    COMMIT;
    SELECT CONCAT('预约成功，患者ID: ', v_patient_id) AS result;
END //
DELIMITER ;

-- 需求补充：预约患者到院签到
DROP PROCEDURE IF EXISTS `sp_appointment_checkin`;
DELIMITER //
CREATE PROCEDURE `sp_appointment_checkin`(
    IN p_appt_id INT,
    IN p_room_id INT 
)
BEGIN
    DECLARE v_patient_id INT;
    DECLARE v_dept_id INT;
    DECLARE v_doctor_id INT;
    
    START TRANSACTION;
    SELECT patient_id, dept_id, doctor_id INTO v_patient_id, v_dept_id, v_doctor_id
    FROM Appointments WHERE appt_id = p_appt_id;
    
    -- 插入就诊表
    INSERT INTO Consultations (patient_id, dept_id, room_id, doctor_id, appt_id, visit_time, status)
    VALUES (v_patient_id, v_dept_id, p_room_id, v_doctor_id, p_appt_id, NOW(), 'Waiting');
    
    -- 更新预约状态
    UPDATE Appointments SET status = 'Completed' WHERE appt_id = p_appt_id;
    COMMIT;
END //
DELIMITER ;

-- 需求 ② ：现场挂号/Walk-in
DROP PROCEDURE IF EXISTS `sp_register_walkin`;
DELIMITER //
CREATE PROCEDURE `sp_register_walkin`(
    IN p_name VARCHAR(50),
    IN p_gender CHAR(1),
    IN p_birth_date DATE,
    IN p_phone VARCHAR(20),
    IN p_id_card VARCHAR(18),
    IN p_dept_id INT,
    IN p_doctor_id INT,
    IN p_room_id INT
)
BEGIN
    DECLARE v_patient_id INT;
    START TRANSACTION;
    
    INSERT INTO `Patients` (`name`, `gender`, `birth_date`, `phone`, `id_card`, `balance`)
    VALUES (p_name, p_gender, p_birth_date, p_phone, p_id_card, 0.00)
    ON DUPLICATE KEY UPDATE `name` = p_name, `phone` = p_phone;
    
    SELECT `patient_id` INTO v_patient_id FROM `Patients` WHERE `id_card` = p_id_card;
    
    INSERT INTO `Consultations` (`patient_id`, `dept_id`, `room_id`, `doctor_id`, `visit_time`, `status`)
    VALUES (v_patient_id, p_dept_id, p_room_id, p_doctor_id, NOW(), 'Waiting');
    
    COMMIT;
    SELECT CONCAT('挂号成功，就诊ID: ', LAST_INSERT_ID()) AS result;
END //
DELIMITER ;

-- 需求 ③ ：缴费结算
DROP PROCEDURE IF EXISTS `sp_settle_payment`;
DELIMITER //
CREATE PROCEDURE `sp_settle_payment`(
    IN p_consultation_id INT
)
BEGIN
    DECLARE v_total_expense DECIMAL(10, 2) DEFAULT 0.00;
    DECLARE v_insurance DECIMAL(10, 2);
    DECLARE v_self_pay DECIMAL(10, 2);

    START TRANSACTION;
    -- 计算总费用
    SELECT IFNULL(SUM(p.total_amount), 0) INTO v_total_expense
    FROM `Prescriptions` p
    JOIN `MedicalRecords` m ON p.record_id = m.record_id
    WHERE m.consultation_id = p_consultation_id;
    
    SET v_insurance = v_total_expense * 0.75;
    SET v_self_pay = v_total_expense * 0.25;
    
    -- 生成发票
    INSERT INTO `Invoices` (`consultation_id`, `total_amount`, `insurance_pay`, `self_pay`, `status`, `pay_time`)
    VALUES (p_consultation_id, v_total_expense, v_insurance, v_self_pay, 'Paid', NOW());
    
    -- 更新状态
    UPDATE `Consultations` SET `status` = 'Left' WHERE `consultation_id` = p_consultation_id;
    
    COMMIT;
    SELECT CONCAT('结算成功，总金额: ', v_total_expense, ' (自费: ', v_self_pay, ')') AS result;
END //
DELIMITER ;

-- 需求 ④ ：生成每日收入报表
DROP PROCEDURE IF EXISTS `sp_generate_daily_income_report`;
DELIMITER //
CREATE PROCEDURE `sp_generate_daily_income_report`(
    IN p_report_date DATE
)
BEGIN
    START TRANSACTION;
    DELETE FROM `IncomeReport` WHERE `report_date` = p_report_date;
    
    INSERT INTO `IncomeReport` (`report_date`, `dept_id`, `doctor_id`, `total_income`, `visit_count`)
    SELECT
        DATE(i.pay_time),
        c.dept_id,
        c.doctor_id,
        SUM(i.total_amount),
        COUNT(c.consultation_id)
    FROM `Invoices` i
    JOIN `Consultations` c ON i.consultation_id = c.consultation_id
    WHERE DATE(i.pay_time) = p_report_date AND i.status = 'Paid'
    GROUP BY c.dept_id, c.doctor_id, DATE(i.pay_time);
    
    COMMIT;
    SELECT CONCAT('日期 ', p_report_date, ' 的收入报表已生成。') AS result;
END //
DELIMITER ;

-- 需求 ⑤ ：查看患者简略信息视图
CREATE OR REPLACE VIEW `v_patient_simple_status` AS
SELECT 
    c.consultation_id,
    p.name AS patient_name,
    p.gender,
    d.dept_name,
    doc.name AS doctor_name,
    r.room_number,
    c.status AS current_status,
    c.visit_time
FROM `Consultations` c
JOIN `Patients` p ON c.patient_id = p.patient_id
LEFT JOIN `Departments` d ON c.dept_id = d.dept_id
LEFT JOIN `Doctor` doc ON c.doctor_id = doc.doctor_id
LEFT JOIN `ConsultingRooms` r ON c.room_id = r.room_id
ORDER BY c.visit_time DESC;

-- 管理 1：诊室管理
DROP PROCEDURE IF EXISTS sp_ManageConsultingRoom;
DELIMITER //
CREATE PROCEDURE sp_ManageConsultingRoom(
    IN p_action VARCHAR(10),
    IN p_room_id INT,
    IN p_room_number VARCHAR(20),
    IN p_dept_id INT
)
BEGIN
    IF p_action = 'INSERT' THEN
        INSERT INTO ConsultingRooms (room_number, dept_id) VALUES (p_room_number, p_dept_id);
    ELSEIF p_action = 'UPDATE' THEN
        UPDATE ConsultingRooms SET room_number = p_room_number, dept_id = p_dept_id WHERE room_id = p_room_id;
    ELSEIF p_action = 'DELETE' THEN
        DELETE FROM ConsultingRooms WHERE room_id = p_room_id;
    ELSEIF p_action = 'SELECT' THEN
        SELECT r.*, d.dept_name FROM ConsultingRooms r LEFT JOIN Departments d ON r.dept_id = d.dept_id;
    END IF;
END //
DELIMITER ;

-- 管理 2：排班管理
DROP PROCEDURE IF EXISTS sp_ManageSchedule;
DELIMITER //
CREATE PROCEDURE sp_ManageSchedule(
    IN p_action VARCHAR(10),
    IN p_schedule_id INT,
    IN p_doctor_id INT,
    IN p_room_id INT,
    IN p_work_date DATE,
    IN p_start_time TIME,
    IN p_end_time TIME
)
BEGIN
    IF p_action = 'INSERT' THEN
        INSERT INTO Schedules (doctor_id, room_id, work_date, start_time, end_time)
        VALUES (p_doctor_id, p_room_id, p_work_date, p_start_time, p_end_time);
    ELSEIF p_action = 'UPDATE' THEN
        UPDATE Schedules SET doctor_id = p_doctor_id, room_id = p_room_id, work_date = p_work_date, 
        start_time = p_start_time, end_time = p_end_time WHERE schedule_id = p_schedule_id;
    ELSEIF p_action = 'DELETE' THEN
        DELETE FROM Schedules WHERE schedule_id = p_schedule_id;
    ELSEIF p_action = 'SELECT' THEN
        SELECT s.*, st.name AS doc_name, r.room_number 
        FROM Schedules s 
        JOIN Staff st ON s.doctor_id = st.staff_id 
        JOIN ConsultingRooms r ON s.room_id = r.room_id
        WHERE (p_doctor_id IS NULL OR s.doctor_id = p_doctor_id);
    END IF;
END //
DELIMITER ;

-- 管理 3：收入统计查询
DROP PROCEDURE IF EXISTS sp_QueryIncomeStats;
DELIMITER //
CREATE PROCEDURE sp_QueryIncomeStats(IN p_type VARCHAR(10), IN p_filter_date DATE)
BEGIN
    IF p_type = 'DATE' THEN
        SELECT report_date, SUM(total_income) AS income, SUM(visit_count) AS visits
        FROM IncomeReport WHERE report_date = p_filter_date GROUP BY report_date;
    ELSEIF p_type = 'DEPT' THEN
        SELECT d.dept_name, SUM(i.total_income) AS income, SUM(i.visit_count) AS visits
        FROM IncomeReport i JOIN Departments d ON i.dept_id = d.dept_id GROUP BY d.dept_name;
    ELSEIF p_type = 'DOCTOR' THEN
        SELECT doc.name, SUM(i.total_income) AS income, SUM(i.visit_count) AS visits
        FROM IncomeReport i JOIN Doctor doc ON i.doctor_id = doc.doctor_id GROUP BY doc.name;
    END IF;
END //
DELIMITER ;

-- 管理 4：病人模糊查询
DROP PROCEDURE IF EXISTS sp_QueryPatientDetails;
DELIMITER //
CREATE PROCEDURE sp_QueryPatientDetails(IN p_search_val VARCHAR(100))
BEGIN
    SELECT p.patient_id, p.name, p.gender, p.phone, p.id_card, c.visit_time, r.room_number, d.dept_name
    FROM Patients p
    LEFT JOIN Consultations c ON p.patient_id = c.patient_id
    LEFT JOIN ConsultingRooms r ON c.room_id = r.room_id
    LEFT JOIN Departments d ON c.dept_id = d.dept_id
    WHERE p.name = p_search_val OR p.phone = p_search_val OR p.id_card = p_search_val;
END //
DELIMITER ;

-- 管理 5：员工管理
DROP PROCEDURE IF EXISTS sp_ManageStaff;
DELIMITER //
CREATE PROCEDURE sp_ManageStaff(
    IN p_action VARCHAR(10),
    IN p_staff_id INT,
    IN p_name VARCHAR(50),
    IN p_role VARCHAR(20),
    IN p_dept_id INT,
    IN p_phone VARCHAR(20),
    IN p_status VARCHAR(20),
    IN p_title VARCHAR(50)
)
BEGIN
    IF p_action = 'SELECT' THEN
        SELECT s.*, doc.title FROM Staff s LEFT JOIN Doctor doc ON s.staff_id = doc.staff_id;
    ELSEIF p_action = 'UPDATE' THEN
        UPDATE Staff SET name = p_name, role = p_role, dept_id = p_dept_id, phone = p_phone, status = p_status 
        WHERE staff_id = p_staff_id;
        IF p_role = 'Doctor' THEN UPDATE Doctor SET title = p_title WHERE staff_id = p_staff_id; END IF;
    END IF;
END //
DELIMITER ;

SET FOREIGN_KEY_CHECKS = 1;


USE HOMS;
SET NAMES utf8mb4;

-- =============================================
-- 1. 创建三个核心角色
-- =============================================
-- 1. role_patient: 患者/外部应用接口
-- 2. role_front_desk: 前台挂号/收费员
-- 3. role_manager: 医务科/行政主管
DROP ROLE IF EXISTS 'role_patient', 'role_front_desk', 'role_manager';
CREATE ROLE 'role_patient', 'role_front_desk', 'role_manager';

-- =============================================
-- 2. 配置角色权限 - 角色 1: 患者 (role_patient)
-- =============================================
-- 需求分析: 
-- 1. 网上预约 (填写信息 -> 写入) -> sp_create_appointment
-- 2. 查看科室和医生列表 (用于预约时的选择) -> Departments, Doctor, Staff

-- A. 授予存储过程执行权
GRANT EXECUTE ON PROCEDURE HOMS.sp_create_appointment TO 'role_patient';

-- B. 授予基础信息查询权 (用于前端下拉框选择科室和医生)
GRANT SELECT ON HOMS.Departments TO 'role_patient';
GRANT SELECT ON HOMS.Doctor TO 'role_patient';
GRANT SELECT ON HOMS.Staff TO 'role_patient'; 
-- 注意：不授予 Patients 表的查询权，防止查看其他患者隐私

-- =============================================
-- 3. 配置角色权限 - 角色 2: 前台 (role_front_desk)
-- =============================================
-- 需求分析:
-- 1. 现场挂号 -> sp_register_walkin
-- 2. 预约签到 -> sp_appointment_checkin
-- 3. 缴费结算 -> sp_settle_payment
-- 4. 生成日报 -> sp_generate_daily_income_report
-- 5. 查看患者简略视图 -> v_patient_simple_status
-- 6. 查看排班表 (用于安排现场挂号) -> Schedules

-- A. 授予存储过程执行权
GRANT EXECUTE ON PROCEDURE HOMS.sp_register_walkin TO 'role_front_desk';
GRANT EXECUTE ON PROCEDURE HOMS.sp_appointment_checkin TO 'role_front_desk';
GRANT EXECUTE ON PROCEDURE HOMS.sp_settle_payment TO 'role_front_desk';
GRANT EXECUTE ON PROCEDURE HOMS.sp_generate_daily_income_report TO 'role_front_desk';

-- B. 授予视图和必要表的查询权
GRANT SELECT ON HOMS.v_patient_simple_status TO 'role_front_desk';
GRANT SELECT ON HOMS.Schedules TO 'role_front_desk';
GRANT SELECT ON HOMS.ConsultingRooms TO 'role_front_desk';
GRANT SELECT ON HOMS.Invoices TO 'role_front_desk'; -- 用于核对发票

-- =============================================
-- 4. 配置角色权限 - 角色 3: 管理人员 (role_manager)
-- =============================================
-- 需求分析:
-- 1. 诊室管理 -> sp_ManageConsultingRoom
-- 2. 排班管理 -> sp_ManageSchedule
-- 3. 收入查询 -> sp_QueryIncomeStats
-- 4. 患者查询 -> sp_QueryPatientDetails
-- 5. 员工管理 -> sp_ManageStaff

-- A. 授予管理类存储过程执行权
GRANT EXECUTE ON PROCEDURE HOMS.sp_ManageConsultingRoom TO 'role_manager';
GRANT EXECUTE ON PROCEDURE HOMS.sp_ManageSchedule TO 'role_manager';
GRANT EXECUTE ON PROCEDURE HOMS.sp_QueryIncomeStats TO 'role_manager';
GRANT EXECUTE ON PROCEDURE HOMS.sp_QueryPatientDetails TO 'role_manager';
GRANT EXECUTE ON PROCEDURE HOMS.sp_ManageStaff TO 'role_manager';

-- B. 授予数据报表和详情的查询权 (管理者通常需要查看详情)
GRANT SELECT ON HOMS.IncomeReport TO 'role_manager';
GRANT SELECT ON HOMS.Staff TO 'role_manager';
GRANT SELECT ON HOMS.Doctor TO 'role_manager';

-- =============================================
-- 5. 创建用户并分配角色 (模拟真实账号)
-- =============================================

-- 5.1 创建对应用户 (密码统一设为 'Password123!', 实际生产请用强密码)
DROP USER IF EXISTS 'app_patient'@'localhost';
DROP USER IF EXISTS 'user_front_lili'@'localhost'; -- 前台: 莉莉
DROP USER IF EXISTS 'user_admin_zhang'@'localhost'; -- 主管: 张主管

CREATE USER 'app_patient'@'localhost' IDENTIFIED BY 'Password123!';
CREATE USER 'user_front_lili'@'localhost' IDENTIFIED BY 'Password123!';
CREATE USER 'user_admin_zhang'@'localhost' IDENTIFIED BY 'Password123!';

-- 5.2 将角色授予用户
GRANT 'role_patient' TO 'app_patient'@'localhost';
GRANT 'role_front_desk' TO 'user_front_lili'@'localhost';
GRANT 'role_manager' TO 'user_admin_zhang'@'localhost';

-- 5.3 激活角色 (MySQL 默认登录后不激活角色，需设置默认角色)
SET DEFAULT ROLE 'role_patient' TO 'app_patient'@'localhost';
SET DEFAULT ROLE 'role_front_desk' TO 'user_front_lili'@'localhost';
SET DEFAULT ROLE 'role_manager' TO 'user_admin_zhang'@'localhost';

-- 刷新权限
FLUSH PRIVILEGES;

-- =============================================
-- 6. 验证测试
-- =============================================
SELECT '权限配置完成。请使用不同用户登录验证。' AS Status;

-- 验证查询 (查看当前用户和权限)
-- SELECT CURRENT_USER(), CURRENT_ROLE();
-- SHOW GRANTS FOR 'user_front_lili'@'localhost';