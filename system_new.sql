-- ========== RBAC 权限模型 ==========

-- 用户表
CREATE TABLE lihy_Users
(
    id       SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100)       NOT NULL,
    ref_id   VARCHAR(20), -- 绑定学生或教师编号
    enable   BOOLEAN DEFAULT TRUE
);

-- 角色表
CREATE TABLE lihy_Roles
(
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

-- 权限表
CREATE TABLE lihy_Permissions
(
    id              SERIAL PRIMARY KEY,
    permission_code VARCHAR(100) UNIQUE NOT NULL,
    description     TEXT
);

-- 用户-角色映射表
CREATE TABLE lihy_User_Roles
(
    user_id INT REFERENCES lihy_Users (id) ON DELETE CASCADE,
    role_id INT REFERENCES lihy_Roles (id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, role_id)
);

-- 角色-权限映射表
CREATE TABLE lihy_Role_Permissions
(
    role_id       INT REFERENCES lihy_Roles (id) ON DELETE CASCADE,
    permission_id INT REFERENCES lihy_Permissions (id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

-- ========== 业务数据表 ==========

-- 地区表
CREATE TABLE lihy_Regions
(
    lhy_region_id   SERIAL PRIMARY KEY,
    lhy_region_name VARCHAR(50) NOT NULL UNIQUE
);

-- 专业表
CREATE TABLE lihy_Departments
(
    lhy_department_id   SERIAL PRIMARY KEY,
    lhy_department_name VARCHAR(100) NOT NULL UNIQUE
);

-- 班级表
CREATE TABLE lihy_Classes
(
    lhy_class_id      SERIAL PRIMARY KEY,
    lhy_class_name    VARCHAR(50) NOT NULL,
    lhy_department_id INT REFERENCES lihy_Departments (lhy_department_id) ON DELETE CASCADE,
    UNIQUE (lhy_class_name, lhy_department_id)
);

-- 学生表
CREATE TABLE lihy_Students
(
    lhy_student_number        VARCHAR(20) PRIMARY KEY,
    lhy_student_name          VARCHAR(50) NOT NULL,
    lhy_student_gender        VARCHAR(10) CHECK (lhy_student_gender IN ('男', '女', '其他')),
    lhy_student_age           INT CHECK (lhy_student_age >= 16 AND lhy_student_age <= 60),
    lhy_region_id             INT         REFERENCES lihy_Regions (lhy_region_id) ON DELETE SET NULL,
    lhy_student_total_credits INT         DEFAULT 0 CHECK (lhy_student_total_credits >= 0),
    lhy_class_id              INT         REFERENCES lihy_Classes (lhy_class_id) ON DELETE SET NULL,
    lhy_enrollment_date       DATE        DEFAULT CURRENT_DATE,
    lhy_student_status        VARCHAR(20) DEFAULT '在读' CHECK (lhy_student_status IN ('在读', '毕业', '休学', '退学'))
);

-- 教师表
CREATE TABLE lihy_Teachers
(
    lhy_teacher_number VARCHAR(20) PRIMARY KEY,
    lhy_teacher_name   VARCHAR(50) NOT NULL,
    lhy_teacher_gender VARCHAR(10) CHECK (lhy_teacher_gender IN ('男', '女', '其他')),
    lhy_teacher_age    INT CHECK (lhy_teacher_age >= 22 AND lhy_teacher_age <= 70),
    lhy_teacher_title  VARCHAR(50) CHECK (lhy_teacher_title IN ('助教', '讲师', '副教授', '教授', '研究员', '高级工程师')),
    lhy_teacher_phone  VARCHAR(20),
    lhy_teacher_email  VARCHAR(100),
    lhy_hire_date      DATE        DEFAULT CURRENT_DATE,
    lhy_teacher_status VARCHAR(20) DEFAULT '在职' CHECK (lhy_teacher_status IN ('在职', '退休', '离职'))
);

-- 课程表
CREATE TABLE lihy_Courses
(
    lhy_course_number  VARCHAR(20) PRIMARY KEY,
    lhy_course_name    VARCHAR(100) NOT NULL,
    lhy_teacher_number VARCHAR(20)  REFERENCES lihy_Teachers (lhy_teacher_number) ON DELETE SET NULL,
    lhy_academic_year  VARCHAR(9)   NOT NULL,                                   -- 学年，格式如2024/2025
    lhy_semester       INT          NOT NULL CHECK (lhy_semester IN (1, 2, 3)), -- 学期，1/2/3
    lhy_course_hours   INT CHECK (lhy_course_hours > 0 AND lhy_course_hours <= 200),
    lhy_course_type    VARCHAR(20) CHECK (lhy_course_type IN ('必修', '选修', '专业必修', '专业选修', '通识课')),
    lhy_course_credits INT CHECK (lhy_course_credits > 0 AND lhy_course_credits <= 10),
    lhy_course_exam_type VARCHAR(20) CHECK (lhy_course_exam_type IN ('考试','考察')),
    lhy_class_id       INT REFERENCES lihy_Classes (lhy_class_id) ON DELETE CASCADE,
    lhy_course_status  VARCHAR(20) DEFAULT '开设' CHECK (lhy_course_status IN ('开设', '停开', '暂停'))
);

-- 成绩表
CREATE TABLE lihy_Scores
(
    lhy_student_number VARCHAR(20) REFERENCES lihy_Students (lhy_student_number) ON DELETE CASCADE,
    lhy_course_number  VARCHAR(20) REFERENCES lihy_Courses (lhy_course_number) ON DELETE CASCADE,
    lhy_academic_year  VARCHAR(9)  NOT NULL,                                   -- 学年
    lhy_semester       INT         NOT NULL CHECK (lhy_semester IN (1, 2, 3)), -- 学期
    lhy_score          NUMERIC(5, 2) CHECK (lhy_score >= 0 AND lhy_score <= 100),
    lhy_teacher_number VARCHAR(20) REFERENCES lihy_Teachers (lhy_teacher_number) ON DELETE SET NULL,
    lhy_grade_level    VARCHAR(10) CHECK (lhy_grade_level IN ('优秀', '良好', '中等', '及格', '不及格')),
    lhy_exam_date      DATE,
    lhy_score_status   VARCHAR(20) DEFAULT '正常' CHECK (lhy_score_status IN ('正常', '缓考', '重修', '作弊')),
    PRIMARY KEY (lhy_student_number, lhy_course_number, lhy_academic_year, lhy_semester)
);