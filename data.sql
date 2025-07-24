SHOW SEARCH_PATH;





-- 插入地区数据
INSERT INTO lihy_regions (lhy_region_name) VALUES
                                                ('北京市'),
                                                ('上海市'),
                                                ('广州市'),
                                                ('深圳市'),
                                                ('杭州市');

-- 插入专业数据
INSERT INTO lihy_Departments (lhy_department_name) VALUES
                                                        ('计算机科学与技术'),
                                                        ('电子信息工程'),
                                                        ('工商管理'),
                                                        ('机械工程'),
                                                        ('外国语文学');

-- 插入班级数据 (每个专业2个班级)
INSERT INTO lihy_Classes (lhy_class_name, lhy_department_id) VALUES
                                                                  ('计算机1班', 1),
                                                                  ('计算机2班', 1),
                                                                  ('电子1班', 2),
                                                                  ('电子2班', 2),
                                                                  ('工商1班', 3),
                                                                  ('工商2班', 3),
                                                                  ('机械1班', 4),
                                                                  ('机械2班', 4),
                                                                  ('英语1班', 5),
                                                                  ('英语2班', 5);

-- 插入教师数据
INSERT INTO lihy_Teachers (lhy_teacher_number, lhy_teacher_name, lhy_teacher_gender, lhy_teacher_age, lhy_teacher_title, lhy_teacher_phone, lhy_teacher_email) VALUES
                                                                                                                                                 ('T001', '张教授', '男', 45, '教授', '13800138001','example@example.co'),
                                                                                                                                                 ('T002', '李副教授', '女', 38, '副教授', '13900139002','example@example.co'),
                                                                                                                                                 ('T003', '王讲师', '男', 32, '讲师', '13700137003','example@example.co'),
                                                                                                                                                 ('T004', '赵助教', '女', 26, '助教', '13600136004','example@example.co'),
                                                                                                                                                 ('T005', '钱研究员', '男', 50, '研究员', '13500135005','example@example.co');

-- 插入学生数据
INSERT INTO lihy_Students (lhy_student_number, lhy_student_name, lhy_student_gender, lhy_student_age, lhy_region_id, lhy_class_id) VALUES
                                                                                                                                                ('S2023001', '张三', '男', 20, 1, 1),
                                                                                                                                                ('S2023002', '李四', '女', 19, 2, 1),
                                                                                                                                                ('S2023003', '王五', '男', 21, 1, 2),
                                                                                                                                                ('S2023004', '赵六', '女', 20, 3, 2),
                                                                                                                                                ('S2023005', '钱七', '男', 22, 4, 3),
                                                                                                                                                ('S2023006', '孙八', '女', 19, 5, 3),
                                                                                                                                                ('S2023007', '周九', '男', 20, 1, 4),
                                                                                                                                                ('S2023008', '吴十', '女', 21, 2, 4),
                                                                                                                                                ('S2023009', '郑十一', '男', 20, 3, 5),
                                                                                                                                                ('S2023010', '王十二', '女', 19, 4, 5),
                                                                                                                                                ('S2023011', '李十三', '男', 21, 5, 6),
                                                                                                                                                ('S2023012', '刘十四', '女', 20, 1, 6),
                                                                                                                                                ('S2023013', '陈十五', '男', 22, 2, 7),
                                                                                                                                                ('S2023014', '杨十六', '女', 19, 3, 7),
                                                                                                                                                ('S2023015', '黄十七', '男', 20, 4, 8),
                                                                                                                                                ('S2023016', '赵十八', '女', 21, 5, 8),
                                                                                                                                                ('S2023017', '周十九', '男', 20, 1, 9),
                                                                                                                                                ('S2023018', '吴二十', '女', 19, 2, 9),
                                                                                                                                                ('S2023019', '郑二一', '男', 21, 3, 10),
                                                                                                                                                ('S2023020', '王二二', '女', 20, 4, 10);

-- 插入课程数据
INSERT INTO lihy_Courses (lhy_course_number, lhy_course_name, lhy_teacher_number, lhy_academic_year, lhy_semester, lhy_course_hours, lhy_course_type, lhy_course_credits, lhy_class_id) VALUES
('C001', '数据库原理', 'T001', '2023/2024', 1, 64, '专业必修', 4, 1),
('C002', '数据结构', 'T002', '2023/2024', 1, 48, '专业必修', 3, 1),
('C003', '计算机网络', 'T003', '2023/2024', 2, 64, '专业必修', 4, 2),
('C004', '操作系统', 'T001', '2023/2024', 2, 48, '专业必修', 3, 2),
('C005', '电路分析', 'T004', '2023/2024', 1, 48, '专业必修', 3, 3),
('C006', '信号与系统', 'T005', '2023/2024', 1, 64, '专业必修', 4, 4),
('C007', '管理学原理', 'T002', '2023/2024', 2, 48, '专业必修', 3, 5),
('C008', '市场营销', 'T003', '2023/2024', 2, 32, '专业选修', 2, 6),
('C009', '机械设计', 'T004', '2023/2024', 1, 64, '专业必修', 4, 7),
('C010', '英语写作', 'T005', '2023/2024', 1, 32, '通识课', 2, 9);

-- 插入成绩数据 (触发器会自动计算等级和学分)
INSERT INTO lihy_Scores (lhy_student_number, lhy_course_number, lhy_academic_year, lhy_semester, lhy_score, lhy_teacher_number, lhy_exam_date) VALUES
-- 计算机1班学生成绩
('S2023001', 'C001', '2023/2024', 1, 92, 'T001', '2023-12-20'),
('S2023001', 'C002', '2023/2024', 1, 88, 'T002', '2023-12-22'),
('S2023002', 'C001', '2023/2024', 1, 78, 'T001', '2023-12-20'),
('S2023002', 'C002', '2023/2024', 1, 95, 'T002', '2023-12-22'),
-- 计算机2班学生成绩
('S2023003', 'C003', '2023/2024', 2, 85, 'T003', '2024-06-15'),
('S2023003', 'C004', '2023/2024', 2, 92, 'T001', '2024-06-18'),
('S2023004', 'C003', '2023/2024', 2, 76, 'T003', '2024-06-15'),
('S2023004', 'C004', '2023/2024', 2, 81, 'T001', '2024-06-18'),
-- 其他班级学生成绩
('S2023005', 'C005', '2023/2024', 1, 65, 'T004', '2023-12-25'),
('S2023006', 'C006', '2023/2024', 1, 72, 'T005', '2023-12-26'),
('S2023007', 'C006', '2023/2024', 1, 92, 'T005', '2023-12-26'),
('S2023008', 'C005', '2023/2024', 1, 58, 'T004', '2023-12-25'),  -- 不及格成绩
('S2023009', 'C007', '2023/2024', 2, 79, 'T002', '2024-06-20'),
('S2023010', 'C008', '2023/2024', 2, 88, 'T003', '2024-06-22'),
('S2023011', 'C008', '2023/2024', 2, 93, 'T003', '2024-06-22'),
('S2023012', 'C007', '2023/2024', 2, 68, 'T002', '2024-06-20'),
('S2023013', 'C009', '2023/2024', 1, 84, 'T004', '2023-12-28'),
('S2023014', 'C009', '2023/2024', 1, 77, 'T004', '2023-12-28'),
('S2023017', 'C010', '2023/2024', 1, 91, 'T005', '2023-12-30'),
('S2023018', 'C010', '2023/2024', 1, 62, 'T005', '2023-12-30');

-- ========== RBAC 数据 ==========

-- 插入用户
INSERT INTO lihy_Users (username, password, ref_id) VALUES
                                                         ('admin', 'admin123', NULL),        -- 管理员
                                                         ('teacher_zhang', 't123456', 'T001'), -- 张教授
                                                         ('student_zhang', 's123456', 'S2023001'); -- 学生张三

-- 插入角色
INSERT INTO lihy_Roles (name, description) VALUES
                                                ('admin', '系统管理员'),
                                                ('teacher', '教师'),
                                                ('student', '学生');

-- 插入权限
INSERT INTO lihy_Permissions (permission_code, description) VALUES
                                                                 ('user:manage', '用户管理权限'),
                                                                 ('course:manage', '课程管理权限'),
                                                                 ('score:manage', '成绩管理权限'),
                                                                 ('student:view', '查看学生信息'),
                                                                 ('score:view', '查看成绩信息');

-- 分配用户角色
INSERT INTO lihy_User_Roles (user_id, role_id) VALUES
                                                    (1, 1),  -- admin用户拥有admin角色
                                                    (2, 2),  -- teacher_zhang用户拥有teacher角色
                                                    (3, 3);  -- student_zhang用户拥有student角色

-- 分配角色权限
INSERT INTO lihy_Role_Permissions (role_id, permission_id) VALUES
-- admin角色权限
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
-- teacher角色权限
(2, 2),
(2, 3),
(2, 4),
(2, 5),
-- student角色权限
(3, 4),
(3, 5);

ALTER TABLE lihy_teachers DROP CONSTRAINT lihy_teachers_lhy_teacher_phone_check;
ALTER TABLE lihy_teachers DROP CONSTRAINT lihy_teachers_lhy_teacher_email_check;