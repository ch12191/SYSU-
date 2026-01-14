SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0; -- 暂时关闭外键检查，确保批量插入不报错

-- 1. 插入科室数据
INSERT INTO `Departments` (`dept_name`, `location`) VALUES
('内科', '门诊楼 2层 A区'),
('外科', '门诊楼 3层 B区'),
('儿科', '门诊楼 2层 C区');

-- 2. 插入员工数据 (9人)
INSERT INTO `Staff` (`name`, `role`, `dept_id`, `phone`, `status`) VALUES
-- 内科 (1)
('张志远', 'Doctor', 1, '13800138001', 'Active'), -- ID 1
('李晓梅', 'Doctor', 1, '13900139002', 'Active'), -- ID 2
-- 外科 (2)
('王建国', 'Doctor', 2, '13700137003', 'Active'), -- ID 3
('刘芳',   'Doctor', 2, '13600136004', 'Active'), -- ID 4
-- 儿科 (3)
('陈晨',   'Doctor', 3, '13500135005', 'Active'), -- ID 5
('杨昊',   'Doctor', 3, '13300133006', 'Active'), -- ID 6
-- 辅助
('赵敏',   'Nurse',  1, '15800158007', 'Active'), -- ID 7
('孙磊',   'Admin',  NULL, '18900189008', 'Active'), -- ID 8
('周婷',   'FrontDesk', NULL, '18600186009', 'Active'); -- ID 9

-- 3. 插入医生详情数据 (关联 Staff ID)
INSERT INTO `Doctor` (`staff_id`, `name`, `title`, `license_number`, `dept_id`) VALUES
(1, '张志远', '主任医师',   '11010119800101001X', 1),
(2, '李晓梅', '主治医师',   '11010119850202002X', 1),
(3, '王建国', '副主任医师', '11010119780303003X', 2),
(4, '刘芳',   '住院医师',   '11010119900404004X', 2),
(5, '陈晨',   '副主任医师', '11010119820505005X', 3),
(6, '杨昊',   '主治医师',   '11010119950606006X', 3);

-- 4. 插入诊室数据
INSERT INTO `ConsultingRooms` (`room_number`, `dept_id`) VALUES
('201诊室', 1), ('202诊室', 1), -- 内科
('301诊室', 2), ('302诊室', 2), -- 外科
('205诊室', 3), ('206诊室', 3); -- 儿科

-- 5. 【新增】插入药品数据 (补全缺失逻辑)
INSERT INTO `Medicines` (`name`, `specification`, `unit`, `price`, `stock`) VALUES 
('阿莫西林胶囊', '0.25g*24粒', '盒', 15.50, 1000),
('布洛芬缓释胶囊', '0.3g*20粒', '盒', 22.00, 500),
('感冒灵颗粒', '10g*9袋', '盒', 12.00, 800),
('头孢拉定胶囊', '0.25g*24粒', '盒', 18.00, 600);

-- 6. 插入初始排班数据 (使用 2026年日期以便测试)
INSERT INTO `Schedules` (`doctor_id`, `room_id`, `work_date`, `start_time`, `end_time`, `is_available`) VALUES
-- 内科
(1, 1, '2026-01-13', '08:00:00', '12:00:00', TRUE),
(1, 1, '2026-01-13', '14:00:00', '18:00:00', TRUE),
(2, 2, '2026-01-13', '08:00:00', '12:00:00', TRUE),
-- 外科
(3, 3, '2026-01-13', '08:00:00', '12:00:00', TRUE),
-- 儿科
(5, 5, '2026-01-13', '08:00:00', '12:00:00', TRUE);


-- 1. 补全病人数据 (添加更多病人)
-- =============================================
INSERT INTO `Patients` (`name`, `gender`, `birth_date`, `phone`, `id_card`, `balance`) VALUES
('李四', 'M', '1985-03-15', '13800138100', '110101198503150011', 200.00),
('王五', 'F', '1990-07-22', '13800138101', '110101199007220022', 150.50),
('赵六', 'M', '1978-11-05', '13800138102', '110101197811050033', 300.00),
('钱七', 'F', '2000-02-18', '13800138103', '110101200002180044', 80.00),
('孙八', 'M', '1995-09-30', '13800138104', '110101199509300055', 120.00);

-- =============================================
-- 2. 补全预约数据 (Appointments)
-- 注意：预约时间应在医生排班时间内
-- =============================================
INSERT INTO `Appointments` (`patient_id`, `dept_id`, `doctor_id`, `appt_time`, `status`, `create_time`) VALUES
-- 已签到完成的预约 (用于测试预约就诊流程)
(1, 1, 1, '2026-01-13 09:30:00', 'Completed', '2026-01-10 10:00:00'),
(2, 1, 2, '2026-01-13 10:15:00', 'Completed', '2026-01-11 11:00:00'),
(3, 2, 3, '2026-01-13 08:45:00', 'Completed', '2026-01-09 09:00:00'),

-- 已预约但未到院的
(4, 3, 5, '2026-01-14 09:00:00', 'Scheduled', '2026-01-12 14:00:00'),
(5, 2, 4, '2026-01-14 10:30:00', 'Scheduled', '2026-01-13 15:00:00'),

-- 已取消的预约
(6, 1, 1, '2026-01-12 11:00:00', 'Cancelled', '2026-01-10 10:30:00');

-- =============================================
-- 3. 补全就诊数据 (Consultations)
-- 包括预约签到和现场挂号
-- =============================================
INSERT INTO `Consultations` (`patient_id`, `dept_id`, `room_id`, `doctor_id`, `appt_id`, `visit_time`, `status`) VALUES
-- 通过预约签到的就诊
(1, 1, 1, 1, 1, '2026-01-13 09:30:00', 'Finished'),  -- 对应预约ID 1
(2, 1, 2, 2, 2, '2026-01-13 10:15:00', 'Finished'),  -- 对应预约ID 2
(3, 2, 3, 3, 3, '2026-01-13 08:45:00', 'Finished'),  -- 对应预约ID 3

-- 现场挂号的就诊
(4, 3, 5, 5, NULL, '2026-01-13 11:00:00', 'Finished'),
(5, 2, 4, 4, NULL, '2026-01-13 14:30:00', 'Finished'),
(6, 1, 1, 1, NULL, '2026-01-13 15:15:00', 'Finished'),
(7, 2, 3, 3, NULL, '2026-01-13 16:00:00', 'Finished'),

-- 当前正在等待/就诊中的
(8, 1, 2, 2, NULL, '2026-01-14 09:00:00', 'Waiting'),
(9, 3, 5, 5, NULL, '2026-01-14 09:30:00', 'In_Consultation'),
(10, 2, 4, 4, NULL, '2026-01-14 10:00:00', 'Waiting');

-- =============================================
-- 4. 补全病历数据 (MedicalRecords)
-- 每个已完成就诊对应一个病历
-- =============================================
INSERT INTO `MedicalRecords` (`consultation_id`, `chief_complaint`, `diagnosis`, `advice`) VALUES
(1, '咳嗽、发热3天', '急性支气管炎', '多喝水，注意休息，按时服药'),
(2, '头痛、乏力', '普通感冒', '多休息，补充维生素C'),
(3, '右下腹疼痛1天', '急性阑尾炎', '建议住院手术治疗'),
(4, '发热、流涕2天', '上呼吸道感染', '注意保暖，多喝水'),
(5, '外伤后右臂疼痛', '软组织挫伤', '冷敷，减少活动'),
(6, '头晕、恶心', '低血糖', '按时进餐，避免饥饿'),
(7, '膝关节疼痛', '关节炎', '避免剧烈运动，热敷');

-- =============================================
-- 5. 补全处方数据 (Prescriptions)
-- 每个病历对应一个处方
-- =============================================
INSERT INTO `Prescriptions` (`record_id`, `doctor_id`, `prescription_date`, `total_amount`) VALUES
(1, 1, '2026-01-13', 68.50),
(2, 2, '2026-01-13', 45.00),
(3, 3, '2026-01-13', 1250.00),
(4, 5, '2026-01-13', 28.00),
(5, 4, '2026-01-13', 120.00),
(6, 1, '2026-01-13', 34.50),
(7, 3, '2026-01-13', 85.00);

-- =============================================
-- 6. 补全处方明细数据 (PrescriptionDetails)
-- 每个处方包含1-3种药品
-- =============================================
INSERT INTO `PrescriptionDetails` (`prescription_id`, `medicine_id`, `usage_method`, `quantity`, `unit_price`) VALUES
-- 处方1明细 (急性支气管炎)
(1, 1, '口服，一日三次，每次2粒', 2, 15.50),
(1, 3, '冲服，一日两次，每次1袋', 1, 12.00),
(1, 5, '口服，一日一次', 1, 8.50),

-- 处方2明细 (普通感冒)
(2, 2, '口服，一日两次，每次1粒', 1, 22.00),
(2, 3, '冲服，一日三次，每次1袋', 2, 12.00),

-- 处方3明细 (急性阑尾炎 - 手术用药)
(3, 1, '术前抗感染，一日三次', 10, 15.50),
(3, 2, '术后镇痛，一日两次', 5, 22.00),
(3, 4, '术后抗感染，一日三次', 8, 18.00),

-- 处方4明细 (上呼吸道感染)
(4, 3, '冲服，一日三次，每次1袋', 2, 12.00),

-- 处方5明细 (软组织挫伤)
(5, 2, '口服，一日两次，每次1粒', 2, 22.00),
(5, 4, '口服，一日三次，每次2粒', 3, 18.00),

-- 处方6明细 (低血糖)
(6, 5, '口服，一日一次，每次1片', 4, 8.50),

-- 处方7明细 (关节炎)
(7, 2, '口服，一日两次，每次1粒', 2, 22.00),
(7, 5, '口服，一日一次，每次1片', 5, 8.50);

-- =============================================
-- 7. 补全发票数据 (Invoices)
-- 每个已完成的就诊对应一个发票
-- =============================================
INSERT INTO `Invoices` (`consultation_id`, `total_amount`, `insurance_pay`, `self_pay`, `status`, `pay_time`) VALUES
(1, 68.50, 51.38, 17.12, 'Paid', '2026-01-13 10:15:00'),
(2, 45.00, 33.75, 11.25, 'Paid', '2026-01-13 11:00:00'),
(3, 1250.00, 1000.00, 250.00, 'Paid', '2026-01-13 09:30:00'),
(4, 28.00, 21.00, 7.00, 'Paid', '2026-01-13 11:45:00'),
(5, 120.00, 90.00, 30.00, 'Paid', '2026-01-13 15:00:00'),
(6, 34.50, 25.88, 8.62, 'Paid', '2026-01-13 15:45:00'),
(7, 85.00, 63.75, 21.25, 'Paid', '2026-01-13 16:30:00'),

-- 新增一个未支付的发票 (用于测试结算流程)
(8, 0.00, 0.00, 0.00, 'Unpaid', NULL),
(9, 0.00, 0.00, 0.00, 'Unpaid', NULL);

-- =============================================
-- 8. 补全收入报表数据 (IncomeReport)
-- 生成2026-01-13的收入报表
-- =============================================
INSERT INTO `IncomeReport` (`report_date`, `dept_id`, `doctor_id`, `total_income`, `visit_count`) VALUES
('2026-01-13', 1, 1, 103.00, 2),  -- 内科张志远：68.5 + 34.5
('2026-01-13', 1, 2, 45.00, 1),   -- 内科李晓梅：45.0
('2026-01-13', 2, 3, 1335.00, 2), -- 外科王建国：1250 + 85
('2026-01-13', 2, 4, 120.00, 1),  -- 外科刘芳：120
('2026-01-13', 3, 5, 28.00, 1);   -- 儿科陈晨：28

-- =============================================
-- 9. 补全排班数据 (Schedules)
-- 添加更多日期的排班
-- =============================================
INSERT INTO `Schedules` (`doctor_id`, `room_id`, `work_date`, `start_time`, `end_time`, `is_available`) VALUES
-- 2026-01-14的排班
(1, 1, '2026-01-14', '08:00:00', '12:00:00', TRUE),
(2, 2, '2026-01-14', '14:00:00', '18:00:00', TRUE),
(3, 3, '2026-01-14', '08:00:00', '12:00:00', TRUE),
(4, 4, '2026-01-14', '14:00:00', '18:00:00', TRUE),
(5, 5, '2026-01-14', '08:00:00', '12:00:00', TRUE),
(6, 6, '2026-01-14', '14:00:00', '18:00:00', TRUE),

-- 2026-01-15的排班
(1, 1, '2026-01-15', '08:00:00', '12:00:00', TRUE),
(2, 2, '2026-01-15', '14:00:00', '18:00:00', TRUE),
(3, 3, '2026-01-15', '08:00:00', '12:00:00', TRUE),
(4, 4, '2026-01-15', '14:00:00', '18:00:00', FALSE), -- 不可用
(5, 5, '2026-01-15', '08:00:00', '12:00:00', TRUE),
(6, 6, '2026-01-15', '14:00:00', '18:00:00', TRUE);

-- =============================================
-- 10. 补全员工数据 (Staff)
-- 添加更多科室的医生
-- =============================================
-- 首先添加几个新科室
INSERT INTO `Departments` (`dept_name`, `location`) VALUES
('妇产科', '门诊楼4层D区'),
('眼科', '门诊楼3层E区'),
('耳鼻喉科', '门诊楼3层F区');

-- 添加更多医生和护士
INSERT INTO `Staff` (`name`, `role`, `dept_id`, `phone`, `status`) VALUES
-- 妇产科医生
('林芳', 'Doctor', 4, '13800138200', 'Active'),
('徐静', 'Doctor', 4, '13800138201', 'Active'),
-- 眼科医生
('郑雨', 'Doctor', 5, '13800138202', 'Active'),
-- 耳鼻喉科医生
('周涛', 'Doctor', 6, '13800138203', 'Active'),
-- 更多护士
('护士李', 'Nurse', 2, '13800138204', 'Active'),
('护士王', 'Nurse', 3, '13800138205', 'Active'),
('护士张', 'Nurse', 4, '13800138206', 'Active');

-- 添加医生详情
INSERT INTO `Doctor` (`staff_id`, `name`, `title`, `license_number`, `dept_id`) VALUES
(10, '林芳', '主任医师', '11010119731212012X', 4),
(11, '徐静', '副主任医师', '11010119851313013X', 4),
(12, '郑雨', '主治医师', '11010119840909009X', 5),
(13, '周涛', '副主任医师', '11010119910707007X', 6);

-- =============================================
-- 11. 补全诊室数据 (ConsultingRooms)
-- 为新科室添加诊室
-- =============================================
INSERT INTO `ConsultingRooms` (`room_number`, `dept_id`) VALUES
('401诊室', 4), -- 妇产科
('402诊室', 4),
('501诊室', 5), -- 眼科
('601诊室', 6); -- 耳鼻喉科

-- =============================================
-- 12. 补全药品数据 (Medicines)
-- 添加更多药品
-- =============================================
INSERT INTO `Medicines` (`name`, `specification`, `unit`, `price`, `stock`) VALUES
('板蓝根颗粒', '10g*20袋', '盒', 15.00, 300),
('京都念慈庵枇杷膏', '300ml', '瓶', 45.00, 150),
('维生素C片', '100mg*60片', '瓶', 8.50, 500),
('钙尔奇D片', '600mg*30片', '瓶', 68.00, 200),
('氧氟沙星滴眼液', '5ml:15mg', '支', 12.50, 400),
('盐酸左氧氟沙星片', '0.1g*12片', '盒', 28.00, 250),
('蒙脱石散', '3g*10袋', '盒', 25.00, 180),
('藿香正气水', '10ml*10支', '盒', 16.00, 220),
('云南白药气雾剂', '85g+60g', '套', 42.00, 100);

-- 更新处方明细中unit_price为药品当前价格
UPDATE `PrescriptionDetails` pd
JOIN `Medicines` m ON pd.medicine_id = m.medicine_id
SET pd.unit_price = m.price;


-- 更新处方总金额为明细金额之和
UPDATE `Prescriptions` p
JOIN (
    SELECT prescription_id, SUM(quantity * unit_price) as total
    FROM `PrescriptionDetails`
    GROUP BY prescription_id
) pd ON p.prescription_id = pd.prescription_id
SET p.total_amount = pd.total;

-- 更新患者余额 (模拟一些患者有余额)
UPDATE `Patients` 
SET `balance` = CASE `patient_id`
    WHEN 1 THEN 150.00
    WHEN 2 THEN 200.50
    WHEN 3 THEN 50.00
    WHEN 4 THEN 300.00
    WHEN 5 THEN 120.00
    WHEN 6 THEN 80.00
    WHEN 7 THEN 450.00
    WHEN 8 THEN 75.00
    WHEN 9 THEN 180.00
    WHEN 10 THEN 220.00
    ELSE `balance`
END;

-- 为未完成的就诊添加病历和处方 (模拟正在进行的诊疗)
INSERT INTO `MedicalRecords` (`consultation_id`, `chief_complaint`, `diagnosis`, `advice`) VALUES
(8, '咽痛、咳嗽', '咽喉炎', '待检查后确定'),
(9, '视力模糊', '近视待查', '建议验光'),
(10, '耳痛、听力下降', '中耳炎待查', '建议耳镜检查');

-- 为这些病历添加临时处方
INSERT INTO `Prescriptions` (`record_id`, `doctor_id`, `prescription_date`, `total_amount`) VALUES
(8, 2, '2026-01-14', 0.00),
(9, 5, '2026-01-14', 0.00),
(10, 4, '2026-01-14', 0.00);

SET FOREIGN_KEY_CHECKS = 1; -- 重新启用外键检查

-- =============================================
-- 患者角色测试 (app_patient@localhost)
-- 测试权限：只能调用预约存储过程和查看基础信息
-- =============================================

-- 测试1：查看科室信息（允许）
SELECT '患者测试1：查看所有科室信息' AS 测试说明;
START TRANSACTION;
SELECT dept_id, dept_name, location 
FROM Departments 
ORDER BY dept_id;
ROLLBACK;

-- 测试2：查看医生信息（允许）
SELECT '患者测试2：查看所有医生信息' AS 测试说明;
START TRANSACTION;
SELECT d.doctor_id, d.name, d.title, d.license_number, dept.dept_name
FROM Doctor d
JOIN Departments dept ON d.dept_id = dept.dept_id
ORDER BY d.doctor_id;
ROLLBACK;

-- 测试3：查看员工信息（允许）
SELECT '患者测试3：查看员工信息' AS 测试说明;
START TRANSACTION;
SELECT staff_id, name, role, phone, status 
FROM Staff 
WHERE role = 'Doctor' 
ORDER BY staff_id;
ROLLBACK;

-- 测试4：尝试查看病人信息（应该失败 - 无权限）
SELECT '患者测试4：尝试查看其他病人信息（应无权限）' AS 测试说明;
START TRANSACTION;
-- 这个查询应该失败，因为患者角色没有Patients表的SELECT权限
BEGIN
    DECLARE CONTINUE HANDLER FOR 1142
    BEGIN
        SELECT '权限不足：患者角色无法查看其他病人信息' AS 错误信息;
    END;
    
    SELECT * FROM Patients LIMIT 1;
END;
ROLLBACK;

-- 测试5：尝试查看就诊记录（应该失败 - 无权限）
SELECT '患者测试5：尝试查看就诊记录（应无权限）' AS 测试说明;
START TRANSACTION;
BEGIN
    DECLARE CONTINUE HANDLER FOR 1142
    BEGIN
        SELECT '权限不足：患者角色无法查看就诊记录' AS 错误信息;
    END;
    
    SELECT * FROM Consultations LIMIT 1;
END;
ROLLBACK;

-- 测试6：尝试调用前台挂号存储过程（应该失败 - 无权限）
SELECT '患者测试6：尝试调用现场挂号存储过程（应无权限）' AS 测试说明;
START TRANSACTION;
BEGIN
    DECLARE CONTINUE HANDLER FOR 1370
    BEGIN
        SELECT '权限不足：患者角色无法执行现场挂号操作' AS 错误信息;
    END;
    
    -- 这个调用应该失败，因为患者角色没有sp_register_walkin的执行权限
    CALL sp_register_walkin(
        '测试患者', 'M', '2000-01-01', '13888888888', 
        '110101200001011111', 1, 1, 1
    );
END;
ROLLBACK;


-- =============================================
-- 管理员角色测试 (user_admin_zhang@localhost)
-- 测试权限：管理功能、报表查询、详情查看
-- =============================================

-- 测试1：调用诊室管理存储过程（查看模式）
SELECT '管理员测试1：调用诊室管理存储过程查看诊室' AS 测试说明;
START TRANSACTION;
CALL sp_ManageConsultingRoom('SELECT', NULL, NULL, NULL);
ROLLBACK;

-- 测试2：调用排班管理存储过程（查看模式）
SELECT '管理员测试2：调用排班管理存储过程查看排班' AS 测试说明;
START TRANSACTION;
CALL sp_ManageSchedule('SELECT', NULL, NULL, NULL, NULL, NULL, NULL);
ROLLBACK;

-- 测试3：调用收入查询存储过程
SELECT '管理员测试3：调用收入查询存储过程' AS 测试说明;
START TRANSACTION;
CALL sp_QueryIncomeStats('DATE', '2026-01-13');
CALL sp_QueryIncomeStats('DEPT', NULL);
CALL sp_QueryIncomeStats('DOCTOR', NULL);
ROLLBACK;



-- 测试4：查看收入报表（允许）
SELECT '管理员测试4：直接查看收入报表' AS 测试说明;
START TRANSACTION;
SELECT report_id, report_date, dept_id, doctor_id, 
       total_income, visit_count 
FROM IncomeReport 
ORDER BY report_date DESC, total_income DESC;
ROLLBACK;

-- 测试5：查看员工表（允许）
SELECT '管理员测试5：直接查看员工信息' AS 测试说明;
START TRANSACTION;
SELECT staff_id, name, role, dept_id, phone, status 
FROM Staff 
ORDER BY staff_id;
ROLLBACK;

-- 测试6：查看医生表（允许）
SELECT '管理员测试6：直接查看医生信息' AS 测试说明;
START TRANSACTION;
SELECT doctor_id, staff_id, name, title, license_number, dept_id 
FROM Doctor 
ORDER BY doctor_id;
ROLLBACK;



-- 测试7：尝试调用患者预约存储过程（应该失败 - 无权限）
SELECT '管理员测试7：尝试调用患者预约存储过程（应无权限）' AS 测试说明;
START TRANSACTION;
BEGIN
    DECLARE CONTINUE HANDLER FOR 1370
    BEGIN
        SELECT '权限不足：管理员角色无法执行患者预约操作' AS 错误信息;
    END;
    
    -- 这个调用应该失败，因为管理员角色没有sp_create_appointment的执行权限
    CALL sp_create_appointment(
        '测试', 'M', '2000-01-01', '13888888888', 
        '110101200001011111', 1, 1, '2026-01-15 10:00:00'
    );
END;
ROLLBACK;



-- =============================================
-- 前台角色测试 (user_front_lili@localhost)
-- 测试权限：挂号、签到、结算、查看相关视图和表
-- =============================================

-- 测试1：查看患者简略状态视图（允许）
SELECT '前台测试1：查看患者简略状态视图' AS 测试说明;
START TRANSACTION;
SELECT * FROM v_patient_simple_status 
ORDER BY visit_time DESC 
LIMIT 10;
ROLLBACK;

-- 测试2：查看排班表（允许）
SELECT '前台测试2：查看排班信息' AS 测试说明;
START TRANSACTION;
SELECT schedule_id, doctor_id, room_id, work_date, 
       start_time, end_time, is_available 
FROM Schedules 
WHERE work_date = '2026-01-13'
ORDER BY start_time;
ROLLBACK;

-- 测试3：查看诊室信息（允许）
SELECT '前台测试3：查看诊室信息' AS 测试说明;
START TRANSACTION;
SELECT room_id, room_number, dept_id 
FROM ConsultingRooms 
ORDER BY room_id;
ROLLBACK;

-- 测试4：查看发票信息（允许）
SELECT '前台测试4：查看发票信息' AS 测试说明;
START TRANSACTION;
SELECT invoice_id, consultation_id, total_amount, 
       insurance_pay, self_pay, status, pay_time 
FROM Invoices 
WHERE status = 'Paid'
ORDER BY pay_time DESC 
LIMIT 10;
ROLLBACK;

-- 测试5：尝试查看病人详情（应该失败 - 无直接查询权限）
SELECT '前台测试5：尝试直接查询病人表（应无权限）' AS 测试说明;
START TRANSACTION;
BEGIN
    DECLARE CONTINUE HANDLER FOR 1142
    BEGIN
        SELECT '权限不足：前台角色无法直接查询病人表' AS 错误信息;
    END;
    
    -- 这个查询应该失败，因为前台角色没有Patients表的SELECT权限
    SELECT * FROM Patients LIMIT 1;
END;
ROLLBACK;

-- 测试6：尝试查看科室信息（应该失败 - 无直接查询权限）
SELECT '前台测试6：尝试直接查询科室表（应无权限）' AS 测试说明;
START TRANSACTION;
BEGIN
    DECLARE CONTINUE HANDLER FOR 1142
    BEGIN
        SELECT '权限不足：前台角色无法直接查询科室表' AS 错误信息;
    END;
    
    -- 这个查询应该失败，因为前台角色没有Departments表的SELECT权限
    SELECT * FROM Departments;
END;
ROLLBACK;

-- 测试7：尝试调用管理存储过程（应该失败 - 无权限）
SELECT '前台测试7：尝试调用管理类存储过程（应无权限）' AS 测试说明;
START TRANSACTION;
BEGIN
    DECLARE CONTINUE HANDLER FOR 1370
    BEGIN
        SELECT '权限不足：前台角色无法执行管理类操作' AS 错误信息;
    END;
    
    -- 这个调用应该失败，因为前台角色没有sp_QueryIncomeStats的执行权限
    CALL sp_QueryIncomeStats('DATE', '2026-01-13');
END;
ROLLBACK;







-- =============================================
-- 数据库复杂统计查询测试
-- =============================================
-- 查询1: 药品销售与库存综合分析
-- 分析各药品的销售情况、库存周转和收入贡献
SELECT 
    m.medicine_id,
    m.name AS 药品名称,
    m.specification AS 规格,
    m.price AS 单价,
    COALESCE(SUM(pd.quantity), 0) AS 总销售数量,
    COALESCE(SUM(pd.quantity * pd.unit_price), 0) AS 总销售金额,
    m.stock AS 当前库存,
    ROUND(COALESCE(SUM(pd.quantity), 0) / NULLIF((COALESCE(SUM(pd.quantity), 0) + m.stock), 0) * 100, 2) AS 销售占比百分比,
    CASE 
        WHEN m.stock > 0 THEN ROUND(COALESCE(SUM(pd.quantity), 0) * 30.0 / m.stock, 2)
        ELSE NULL 
    END AS 预估库存周转天数,
    ROUND(COALESCE(SUM(pd.quantity * pd.unit_price), 0) / 
          NULLIF((SELECT SUM(total_amount) FROM invoices WHERE status = 'Paid'), 0) * 100, 2) AS 占总收入百分比
FROM medicines m
LEFT JOIN prescriptiondetails pd ON m.medicine_id = pd.medicine_id
LEFT JOIN prescriptions p ON pd.prescription_id = p.prescription_id
WHERE (p.prescription_date BETWEEN '2026-01-01' AND '2026-01-31') OR p.prescription_date IS NULL
GROUP BY m.medicine_id, m.name, m.specification, m.price, m.stock
ORDER BY 总销售金额 DESC, 预估库存周转天数 IS NULL, 预估库存周转天数 ASC;
 
-- 查询2: 医生排班效率与就诊量分析
-- 分析各医生排班时间、实际就诊量和时间利用率
SELECT 
    s.staff_id AS 员工ID,
    d.name AS 医生姓名,
    dept.dept_name AS 科室,
    COUNT(DISTINCT sch.work_date) AS 排班天数,
    SUM(TIME_TO_SEC(TIMEDIFF(sch.end_time, sch.start_time))) / 3600 AS 排班总小时数,
    COUNT(DISTINCT c.consultation_id) AS 实际就诊数,
    COUNT(DISTINCT CASE WHEN c.status = 'Finished' THEN c.consultation_id END) AS 已完成就诊数,
    ROUND(COUNT(DISTINCT c.consultation_id) / 
          NULLIF(SUM(TIME_TO_SEC(TIMEDIFF(sch.end_time, sch.start_time))) / 3600, 0) * 60, 2) AS 平均就诊间隔分钟,
    ROUND(COUNT(DISTINCT CASE WHEN c.status = 'Finished' THEN c.consultation_id END) * 100.0 / 
          NULLIF(COUNT(DISTINCT c.consultation_id), 0), 2) AS 就诊完成率百分比,
    SUM(i.total_amount) AS 产生总收入,
    ROUND(SUM(i.total_amount) / NULLIF(COUNT(DISTINCT c.consultation_id), 0), 2) AS 平均就诊收入
FROM staff s
INNER JOIN doctor d ON s.staff_id = d.staff_id
INNER JOIN departments dept ON d.dept_id = dept.dept_id
LEFT JOIN schedules sch ON s.staff_id = sch.doctor_id 
    AND sch.work_date BETWEEN '2026-01-13' AND '2026-01-15'
    AND sch.is_available = 1
LEFT JOIN consultations c ON d.doctor_id = c.doctor_id 
    AND DATE(c.visit_time) BETWEEN '2026-01-13' AND '2026-01-15'
LEFT JOIN invoices i ON c.consultation_id = i.consultation_id
WHERE s.role = 'Doctor' 
    AND s.status = 'Active'
GROUP BY s.staff_id, d.name, dept.dept_name
HAVING 排班天数 > 0 OR 实际就诊数 > 0
ORDER BY 科室, 平均就诊收入 DESC;
 
 
-- 查询3: 科室收入多维分析
-- 分析各科室的收入构成、医生贡献度和时间趋势
SELECT 
    dept.dept_id AS 科室ID,
    dept.dept_name AS 科室名称,
    DATE(i.pay_time) AS 收入日期,
    COUNT(DISTINCT i.invoice_id) AS 收费单据数,
    COUNT(DISTINCT c.consultation_id) AS 就诊人次,
    COUNT(DISTINCT d.doctor_id) AS 接诊医生数,
    SUM(i.total_amount) AS 总收入,
    SUM(i.insurance_pay) AS 医保支付总额,
    SUM(i.self_pay) AS 自费总额,
    ROUND(SUM(i.insurance_pay) / NULLIF(SUM(i.total_amount), 0) * 100, 2) AS 医保支付比例百分比,
    ROUND(SUM(i.self_pay) / NULLIF(SUM(i.total_amount), 0) * 100, 2) AS 自费比例百分比,
    ROUND(SUM(i.total_amount) / NULLIF(COUNT(DISTINCT c.consultation_id), 0), 2) AS 人均就诊费用,
    ROUND(SUM(i.total_amount) / NULLIF(COUNT(DISTINCT d.doctor_id), 0), 2) AS 医生人均创收,
    RANK() OVER (ORDER BY SUM(i.total_amount) DESC) AS 收入排名,
    ROUND((SUM(i.total_amount) - LAG(SUM(i.total_amount)) OVER (PARTITION BY dept.dept_id ORDER BY DATE(i.pay_time))) / 
          NULLIF(LAG(SUM(i.total_amount)) OVER (PARTITION BY dept.dept_id ORDER BY DATE(i.pay_time)), 0) * 100, 2) AS 环比增长百分比
FROM departments dept
LEFT JOIN consultations c ON dept.dept_id = c.dept_id
LEFT JOIN doctor d ON c.doctor_id = d.doctor_id
LEFT JOIN invoices i ON c.consultation_id = i.consultation_id
WHERE i.status = 'Paid' 
    AND i.pay_time IS NOT NULL
    AND DATE(i.pay_time) BETWEEN '2026-01-13' AND '2026-01-14'
GROUP BY dept.dept_id, dept.dept_name, DATE(i.pay_time)
HAVING SUM(i.total_amount) > 0
ORDER BY 科室ID, 收入日期 DESC, 总收入 DESC;
 
-- =============================================
-- 数据库完整性约束测试
-- 测试目的：验证外键约束、关联完整性、业务逻辑约束
-- 所有操作都在事务中，最后回滚，不改变数据库内容
-- =============================================
 
-- 测试1：外键约束 - 患者表与就诊表的关联
SELECT '测试1：尝试删除一个被就诊记录引用的患者（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被就诊记录引用的患者
DELETE FROM Patients WHERE patient_id = 1;
ROLLBACK;
 
-- 测试2：外键约束 - 科室表与其他表的关联
SELECT '测试2：尝试删除一个被其他表引用的科室（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被医生表引用的科室
DELETE FROM Departments WHERE dept_id = 1;
ROLLBACK;
 
-- 测试3：外键约束 - 员工表与医生表的关联
SELECT '测试3：尝试删除一个被医生表引用的员工（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被医生表引用的员工
DELETE FROM Staff WHERE staff_id = 1;
ROLLBACK;
 
-- 测试4：外键约束 - 医生表与就诊表的关联
SELECT '测试4：尝试删除一个被就诊记录引用的医生（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被就诊记录引用的医生
DELETE FROM Doctor WHERE doctor_id = 1;
ROLLBACK;
 
-- 测试5：外键约束 - 诊室表与排班表的关联
SELECT '测试5：尝试删除一个被排班表引用的诊室（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被排班表引用的诊室
DELETE FROM ConsultingRooms WHERE room_id = 1;
ROLLBACK;
 
-- 测试6：外键约束 - 排班表与员工表的关联
SELECT '测试6：尝试删除一个被排班表引用的员工（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被排班表引用的员工
DELETE FROM Staff WHERE staff_id = 1;
ROLLBACK;
 
-- 测试7：外键约束 - 就诊表与预约表的关联
SELECT '测试7：尝试删除一个被就诊记录引用的预约（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被就诊记录引用的预约
DELETE FROM Appointments WHERE appt_id = 1;
ROLLBACK;
 
-- 测试8：外键约束 - 病历表与就诊表的关联
SELECT '测试8：尝试删除一个被病历记录引用的就诊（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试删除一个被病历记录引用的就诊
DELETE FROM Consultations WHERE consultation_id = 1;
ROLLBACK;
 
 
-- 测试9：级联删除约束 - 员工表到医生表的级联删除
SELECT '测试15：验证员工表的删除是否会级联删除医生表记录' AS 测试说明;
START TRANSACTION;
-- 检查员工ID=1对应的医生记录是否存在
SELECT '删除前：' AS 状态, COUNT(*) AS 医生记录数 FROM Doctor WHERE staff_id = 1;
-- 尝试删除员工，观察级联效果
DELETE FROM Staff WHERE staff_id = 1;
-- 检查删除后医生记录是否也被删除
SELECT '删除后：' AS 状态, COUNT(*) AS 医生记录数 FROM Doctor WHERE staff_id = 1;
ROLLBACK;
 
 
-- 测试10：唯一约束 - 患者身份证号的唯一性
SELECT '测试19：尝试插入重复身份证号的患者（应失败）' AS 测试说明;
START TRANSACTION;
-- 尝试插入一个重复身份证号的患者
INSERT INTO Patients (name, gender, birth_date, phone, id_card, balance)
VALUES ('重复测试', 'M', '1990-01-01', '13888888888', '110101200002180044', 100.00);
ROLLBACK;
