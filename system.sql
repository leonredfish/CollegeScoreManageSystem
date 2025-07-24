-- RBAC + 业务数据结构 + 触发器 + 存储过程
-- 适用于 openGauss

-- 清除旧表和视图（按依赖顺序删除）
SET SEARCH_PATH TO db_user65;

DROP VIEW IF EXISTS view_region_students, view_student_courses, view_teacher_courses, view_student_course_teacher_scores, view_student_full_info CASCADE;
DROP TABLE IF EXISTS lihy_Role_Permissions, lihy_User_Roles, lihy_Permissions, lihy_Roles, lihy_Users CASCADE;
DROP TABLE IF EXISTS lihy_Scores, lihy_Courses, lihy_Students, lihy_Teachers, lihy_Classes, lihy_Departments, lihy_Regions CASCADE;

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
    lhy_teacher_phone  VARCHAR(20) CHECK (lhy_teacher_phone ~ '^[0-9-+() ]+$'),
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

-- ========== 视图定义 ==========

-- 视图：地区学生信息查询
CREATE VIEW view_region_students AS
SELECT r.lhy_region_id,
       r.lhy_region_name,
       s.lhy_student_number,
       s.lhy_student_name,
       s.lhy_student_gender,
       s.lhy_student_age,
       s.lhy_student_total_credits,
       c.lhy_class_name,
       d.lhy_department_name,
       s.lhy_enrollment_date,
       s.lhy_student_status
FROM lihy_Regions r
         LEFT JOIN lihy_Students s ON r.lhy_region_id = s.lhy_region_id
         LEFT JOIN lihy_Classes c ON s.lhy_class_id = c.lhy_class_id
         LEFT JOIN lihy_Departments d ON c.lhy_department_id = d.lhy_department_id;

-- 视图：学生-课程信息查询
CREATE VIEW view_student_courses AS
SELECT s.lhy_student_number,
       s.lhy_student_name,
       s.lhy_student_gender,
       c.lhy_class_name,
       d.lhy_department_name,
       co.lhy_course_number,
       co.lhy_course_name,
       co.lhy_course_type,
       co.lhy_course_credits,
       co.lhy_course_hours,
       co.lhy_academic_year,
       co.lhy_semester,
       co.lhy_course_status
FROM lihy_Students s
         JOIN lihy_Classes c ON s.lhy_class_id = c.lhy_class_id
         JOIN lihy_Departments d ON c.lhy_department_id = d.lhy_department_id
         JOIN lihy_Courses co ON s.lhy_class_id = co.lhy_class_id;

-- 视图：教师-课程信息查询
CREATE VIEW view_teacher_courses AS
SELECT t.lhy_teacher_number,
       t.lhy_teacher_name,
       t.lhy_teacher_gender,
       t.lhy_teacher_title,
       t.lhy_teacher_status,
       co.lhy_course_number,
       co.lhy_course_name,
       co.lhy_course_type,
       co.lhy_course_credits,
       co.lhy_course_hours,
       co.lhy_academic_year,
       co.lhy_semester,
       c.lhy_class_name,
       d.lhy_department_name,
       co.lhy_course_status
FROM lihy_Teachers t
         LEFT JOIN lihy_Courses co ON t.lhy_teacher_number = co.lhy_teacher_number
         LEFT JOIN lihy_Classes c ON co.lhy_class_id = c.lhy_class_id
         LEFT JOIN lihy_Departments d ON c.lhy_department_id = d.lhy_department_id;

-- 视图：学生-课程-教师-成绩综合信息查询
CREATE VIEW view_student_course_teacher_scores AS
SELECT s.lhy_student_number,
       s.lhy_student_name,
       s.lhy_student_gender,
       s.lhy_student_age,
       cl.lhy_class_name,
       d.lhy_department_name,
       r.lhy_region_name,
       co.lhy_course_number,
       co.lhy_course_name,
       co.lhy_course_type,
       co.lhy_course_credits,
       co.lhy_course_hours,
       t.lhy_teacher_number,
       t.lhy_teacher_name AS lhy_teacher_name,
       t.lhy_teacher_title,
       sc.lhy_semester,
       sc.lhy_score,
       sc.lhy_grade_level,
       sc.lhy_exam_date,
       sc.lhy_score_status,
       CASE
           WHEN sc.lhy_score >= 60 THEN '是'
           ELSE '否'
           END            AS lhy_is_passed
FROM lihy_Students s
         LEFT JOIN lihy_Classes cl ON s.lhy_class_id = cl.lhy_class_id
         LEFT JOIN lihy_Departments d ON cl.lhy_department_id = d.lhy_department_id
         LEFT JOIN lihy_Regions r ON s.lhy_region_id = r.lhy_region_id
         LEFT JOIN lihy_Scores sc ON s.lhy_student_number = sc.lhy_student_number
         LEFT JOIN lihy_Courses co ON sc.lhy_course_number = co.lhy_course_number
         LEFT JOIN lihy_Teachers t ON sc.lhy_teacher_number = t.lhy_teacher_number;

-- 学生完整信息视图（不含成绩）
CREATE OR REPLACE VIEW view_student_full_info AS
SELECT s.lhy_student_number,
       s.lhy_student_name,
       s.lhy_student_gender,
       s.lhy_student_age,
       s.lhy_student_total_credits,
       s.lhy_enrollment_date,
       s.lhy_student_status,
       r.lhy_region_name,
       c.lhy_class_name,
       d.lhy_department_name
FROM lihy_Students s
         LEFT JOIN lihy_Regions r ON s.lhy_region_id = r.lhy_region_id
         LEFT JOIN lihy_Classes c ON s.lhy_class_id = c.lhy_class_id
         LEFT JOIN lihy_Departments d ON c.lhy_department_id = d.lhy_department_id;

-- ========== 存储过程与触发器 ==========

-- 自动更新成绩等级的触发器函数
CREATE OR REPLACE FUNCTION update_grade_level()
    RETURNS TRIGGER AS
$$
BEGIN
    -- 根据分数自动设置等级
    IF NEW.lhy_score >= 90 THEN
        NEW.lhy_grade_level := '优秀';
    ELSIF NEW.lhy_score >= 80 THEN
        NEW.lhy_grade_level := '良好';
    ELSIF NEW.lhy_score >= 70 THEN
        NEW.lhy_grade_level := '中等';
    ELSIF NEW.lhy_score >= 60 THEN
        NEW.lhy_grade_level := '及格';
    ELSE
        NEW.lhy_grade_level := '不及格';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 创建成绩等级自动更新触发器
CREATE TRIGGER trg_update_grade_level
    BEFORE INSERT OR UPDATE OF lhy_score
    ON lihy_Scores
    FOR EACH ROW
EXECUTE PROCEDURE update_grade_level();

-- 插入成绩时自动更新学分
CREATE OR REPLACE FUNCTION update_credit()
    RETURNS TRIGGER AS
$$
BEGIN
    UPDATE lihy_Students
    SET lhy_student_total_credits = lhy_student_total_credits + (SELECT lhy_course_credits
                                                                 FROM lihy_Courses
                                                                 WHERE lhy_course_number = NEW.lhy_course_number)
    WHERE lhy_student_number = NEW.lhy_student_number
      AND NEW.lhy_score >= 60; -- 只有及格才加学分
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_credit
    AFTER INSERT
    ON lihy_Scores
    FOR EACH ROW
EXECUTE PROCEDURE update_credit();

-- 存储过程：查询某学生平均成绩
CREATE OR REPLACE PROCEDURE get_student_avg(stu_id IN VARCHAR)
AS
DECLARE
    course_name VARCHAR(100);
    score       NUMERIC(5, 2);
    avg_score   NUMERIC(5, 2);
CURSOR C IS
    SELECT c.lhy_course_name,
               s.lhy_score,
               (SELECT AVG(s2.lhy_score)
                FROM lihy_Scores s2
                WHERE s2.lhy_student_number = stu_id)
        FROM lihy_Scores s
                 JOIN lihy_Courses c ON s.lhy_course_number = c.lhy_course_number
        WHERE s.lhy_student_number = stu_id;
BEGIN
    OPEN C;
    LOOP
        FETCH C INTO course_name, score, avg_score;
        EXIT WHEN C%NOTFOUND;
        RAISE INFO 'Course: %, Score: %, AvgScore: %', course_name, score, avg_score;
    END LOOP;
    CLOSE C;
END;



-- 存储过程：查询指定地区的学生总数
CREATE OR REPLACE PROCEDURE get_students_count_by_region(region_id_param IN INT)
AS
DECLARE
    region_name VARCHAR (50);
student_count BIGINT;
CURSOR C IS
SELECT r.lhy_region_name, COUNT(s.lhy_student_number)
FROM lihy_Regions r
         LEFT JOIN lihy_Students s ON r.lhy_region_id = s.lhy_region_id
WHERE r.lhy_region_id = region_id_param
GROUP BY r.lhy_region_id, r.lhy_region_name;
BEGIN
OPEN C;
LOOP
FETCH C INTO region_name, student_count;
EXIT WHEN C%NOTFOUND;
RAISE info 'Region: % , StudentCount: %', region_name, student_count;
END LOOP;
CLOSE C;
END;

-- 存储过程：查询指定地区的学生详细信息
CREATE OR REPLACE PROCEDURE get_students_by_region(IN region_id_param INT)
AS
DECLARE
    region_name VARCHAR (50);
student_no VARCHAR(20);
student_name VARCHAR(50);
student_gender VARCHAR(10);
student_age INT;
student_credits INT;
class_name VARCHAR(50);
department_name VARCHAR(100);
CURSOR C IS
SELECT r.lhy_region_name,
       s.lhy_student_number,
       s.lhy_student_name,
       s.lhy_student_gender,
       s.lhy_student_age,
       s.lhy_student_total_credits,
       c.lhy_class_name,
       d.lhy_department_name
FROM lihy_Regions r
         LEFT JOIN lihy_Students s ON r.lhy_region_id = s.lhy_region_id
         LEFT JOIN lihy_Classes c ON s.lhy_class_id = c.lhy_class_id
         LEFT JOIN lihy_Departments d ON c.lhy_department_id = d.lhy_department_id
WHERE r.lhy_region_id = region_id_param
ORDER BY s.lhy_student_number;
BEGIN
OPEN C;
LOOP
FETCH C INTO region_name, student_no, student_name, student_gender, student_age, student_credits, class_name, department_name;
EXIT WHEN C%NOTFOUND;
RAISE info 'Region: % , StudentNo: % , StudentName: % , Gender: % , Age: % , Credits: % , Class: % , Department: %',
                   region_name, student_no, student_name, student_gender, student_age, student_credits, class_name, department_name;
END LOOP;
CLOSE C;
END;

-- 存储过程：查询所有地区的学生统计信息
CREATE OR REPLACE PROCEDURE get_all_regions_student_stats()
AS
DECLARE
    region_id INT;
region_name VARCHAR(50);
student_count BIGINT;
avg_age NUMERIC(5,2);
avg_credit NUMERIC(5,2);
CURSOR C IS
SELECT r.lhy_region_id,
       r.lhy_region_name,
       COUNT(s.lhy_student_number),
       AVG(s.lhy_student_age::NUMERIC),
       AVG(s.lhy_student_total_credits::NUMERIC)
FROM lihy_Regions r
         LEFT JOIN lihy_Students s ON r.lhy_region_id = s.lhy_region_id
GROUP BY r.lhy_region_id, r.lhy_region_name
ORDER BY r.lhy_region_id;
BEGIN
OPEN C;
LOOP
FETCH C INTO region_id, region_name, student_count, avg_age, avg_credit;
EXIT WHEN C%NOTFOUND;
RAISE info 'RegionID: % , RegionName: % , StudentCount: % , AvgAge: % , AvgCredit: %',
                   region_id, region_name, student_count, avg_age, avg_credit;
END LOOP;
CLOSE C;
END;

-- 存储过程：教师修改学生成绩
CREATE OR REPLACE FUNCTION update_student_score(
    IN teacher_no VARCHAR, -- 教师编号
    IN student_no VARCHAR, -- 学生学号
    IN course_no VARCHAR, -- 课程编号
    IN academic_year VARCHAR, -- 学年，格式2024/2025
    IN semester INT, -- 学期，1/2/3
    IN new_score NUMERIC -- 新成绩
)
    RETURNS TABLE
( success BOOLEAN,
    message TEXT,
    old_score NUMERIC,
    credit_change INT)
AS
$$
DECLARE
    old_score_value NUMERIC;
    course_credit   INT;
    old_passed      BOOLEAN := FALSE;
    new_passed      BOOLEAN := FALSE;
    credit_delta    INT     := 0;
BEGIN
    -- 验证教师是否有权限修改此课程成绩
    IF NOT EXISTS (SELECT 1
                   FROM lihy_Courses
                   WHERE lhy_course_number = course_no
                     AND lhy_teacher_number = teacher_no) THEN
        RETURN QUERY SELECT FALSE, '错误：您没有权限修改此课程的成绩', NULL::NUMERIC, 0;
        RETURN;
    END IF;

    -- 验证成绩记录是否存在
    IF NOT EXISTS (SELECT 1
                   FROM lihy_Scores
                   WHERE lhy_student_number = student_no
                     AND lhy_course_number = course_no
                     AND lhy_academic_year = academic_year
                     AND lhy_semester = semester) THEN
        RETURN QUERY SELECT FALSE, '错误：找不到对应的成绩记录', NULL::NUMERIC, 0;
        RETURN;
    END IF;

    -- 验证新成绩范围
    IF new_score < 0 OR new_score > 100 THEN
        RETURN QUERY SELECT FALSE, '错误：成绩必须在0-100之间', NULL::NUMERIC, 0;
        RETURN;
    END IF;

    -- 获取原成绩和课程学分
    SELECT lhy_score
    INTO old_score_value
    FROM lihy_Scores
    WHERE lhy_student_number = student_no
      AND lhy_course_number = course_no
      AND lhy_academic_year = academic_year
      AND lhy_semester = semester;

    SELECT lhy_course_credits
    INTO course_credit
    FROM lihy_Courses
    WHERE lhy_course_number = course_no;

    -- 判断原成绩和新成绩是否及格（60分及以上为及格）
    old_passed := (old_score_value >= 60);
    new_passed := (new_score >= 60);

    -- 计算学分变化
    IF old_passed AND NOT new_passed THEN
        -- 原来及格，现在不及格：减少学分
        credit_delta := -course_credit;
    ELSIF NOT old_passed AND new_passed THEN
        -- 原来不及格，现在及格：增加学分
        credit_delta := course_credit;
    ELSE
        -- 都及格或都不及格：学分不变
        credit_delta := 0;
    END IF;

    -- 更新成绩
    UPDATE lihy_Scores
    SET lhy_score = new_score
    WHERE lhy_student_number = student_no
      AND lhy_course_number = course_no
      AND lhy_academic_year = academic_year
      AND lhy_semester = semester;

    -- 更新学生学分
    IF credit_delta != 0 THEN
        UPDATE lihy_Students
        SET lhy_student_total_credits = lhy_student_total_credits + credit_delta
        WHERE lhy_student_number = student_no;
    END IF;

    -- 返回成功信息
    RETURN QUERY SELECT TRUE,
                        FORMAT('成功：学生 %s 的 %s 课程成绩已从 %.2f 修改为 %.2f，学分变化：%s',
                               student_no, course_no, old_score_value, new_score,
                               CASE
                                   WHEN credit_delta > 0 THEN '+' || credit_delta
                                   WHEN credit_delta < 0 THEN credit_delta::TEXT
                                   ELSE '无变化'
                                   END),
                        old_score_value,
                        credit_delta;

END;
$$ LANGUAGE plpgsql;


-- 存储过程：教师查看自己教授课程的成绩列表
CREATE OR REPLACE FUNCTION get_teacher_course_scores(
    IN p_teacher_no VARCHAR,
    IN p_course_no VARCHAR DEFAULT NULL,
    IN p_academic_year VARCHAR DEFAULT NULL,
    IN p_semester INT DEFAULT NULL
)
    RETURNS TABLE
            (
                course_no     VARCHAR,
                course_name   VARCHAR,
                academic_year VARCHAR,
                semester      INT,
                student_no    VARCHAR,
                student_name  VARCHAR,
                score         NUMERIC,
                grade_level   VARCHAR,
                is_passed     BOOLEAN
            )
AS
$$
BEGIN
    RETURN QUERY
        SELECT c.lhy_course_number,
               c.lhy_course_name,
               s.lhy_academic_year,
               s.lhy_semester,
               s.lhy_student_number,
               st.lhy_student_name,
               s.lhy_score,
               s.lhy_grade_level,
               (s.lhy_score >= 60) as is_passed
        FROM lihy_Courses c
                 JOIN lihy_Scores s ON c.lhy_course_number = s.lhy_course_number
                 JOIN lihy_Students st ON s.lhy_student_number = st.lhy_student_number
        WHERE c.lhy_teacher_number = p_teacher_no
          AND (p_course_no IS NULL OR c.lhy_course_number = p_course_no)
          AND (p_academic_year IS NULL OR s.lhy_academic_year = p_academic_year)
          AND (p_semester IS NULL OR s.lhy_semester = p_semester)
        ORDER BY c.lhy_course_number, s.lhy_academic_year, s.lhy_semester, s.lhy_student_number;
END;
$$ LANGUAGE plpgsql;

-- 存储过程：教师批量录入/更新成绩
CREATE OR REPLACE FUNCTION batch_update_scores(
    IN teacher_no VARCHAR,
    IN course_no VARCHAR,
    IN semester VARCHAR,
    IN academic_year varchar,
    IN score_data TEXT -- JSON格式: [{"student_no":"S001","score":85}, ...]
)
    RETURNS TABLE
            (
                success         BOOLEAN,
                message         TEXT,
                processed_count INT,
                error_count     INT
            )
AS
$$
DECLARE
    score_record RECORD;
    processed    INT  := 0;
    errors       INT  := 0;
    result_msg   TEXT := '';
BEGIN
    -- 验证教师权限
    IF NOT EXISTS (SELECT 1
                   FROM lihy_Courses
                   WHERE lhy_course_number = course_no
                     AND lhy_teacher_number = teacher_no) THEN
        RETURN QUERY SELECT FALSE, '错误：您没有权限修改此课程的成绩', 0, 0;
        RETURN;
    END IF;

    -- 解析JSON数据并处理每条记录
    FOR score_record IN
        SELECT *
        FROM json_to_recordset(score_data::json)
                 AS x(student_no VARCHAR, score NUMERIC)
        LOOP
            BEGIN
                -- 检查成绩是否存在，存在则更新，不存在则插入
                IF EXISTS (SELECT 1
                           FROM lihy_Scores
                           WHERE lhy_student_number = score_record.student_no
                             AND lhy_course_number = course_no
                             AND lhy_semester = semester
                             AND lhy_academic_year = academic_year) THEN
                    -- 更新现有成绩
                    PERFORM update_student_score(
                            teacher_no,
                            score_record.student_no,
                            course_no,
                            semester,
                            academic_year,
                            score_record.score
                            );
                ELSE
                    -- 插入新成绩
                    INSERT INTO lihy_Scores (lhy_student_number, lhy_course_number, lhy_academic_year, lhy_semester,
                                              lhy_score,
                                              lhy_teacher_number, lhy_exam_date)
                    VALUES (score_record.student_no, course_no, academic_year, semester, score_record.score, teacher_no,
                            CURRENT_DATE);

                    -- 如果及格，增加学分
                    IF score_record.score >= 60 THEN
                        UPDATE lihy_Students
                        SET lhy_student_total_credits = lhy_student_total_credits + (SELECT lhy_course_credits
                                                                                     FROM lihy_Courses
                                                                                     WHERE lhy_course_number = course_no)
                        WHERE lhy_student_number = score_record.student_no;
                    END IF;
                END IF;

                processed := processed + 1;

            EXCEPTION
                WHEN OTHERS THEN
                    errors := errors + 1;
                    result_msg := result_msg || FORMAT('学生%s处理失败；', score_record.student_no);
            END;
        END LOOP;

    -- 返回处理结果
    IF errors = 0 THEN
        result_msg := FORMAT('成功处理%s条成绩记录', processed);
    ELSE
        result_msg := FORMAT('处理完成：成功%s条，失败%s条。%s', processed, errors, result_msg);
    END IF;

    RETURN QUERY SELECT (errors = 0), result_msg, processed, errors;

END;
$$ LANGUAGE plpgsql;

-- 存储过程：根据课程编号查询学生成绩信息
CREATE OR REPLACE PROCEDURE proc_re(inCno in varchar(20))
AS
DECLARE
    stu_Sno VARCHAR (20);
stu_Sname  VARCHAR(50) ;
cou_name  VARCHAR(100) ;
cou_Score   DECIMAL(5,2);
CURSOR  C  IS
SELECT s.lhy_student_number, s.lhy_student_name, c.lhy_course_name, sc.lhy_score
FROM lihy_Students s,
     lihy_Courses c,
     lihy_Scores sc
WHERE s.lhy_student_number = sc.lhy_student_number
  AND sc.lhy_course_number = c.lhy_course_number
  AND c.lhy_course_number = inCno;
BEGIN
OPEN C;
LOOP
FETCH C INTO stu_Sno, stu_Sname, cou_name, cou_Score;
EXIT WHEN C%NOTFOUND;
RAISE  info 'Sno: % , Sname: % , Cname: % , Score: %' , stu_Sno, stu_Sname, cou_name, cou_Score;
END LOOP;
CLOSE C;
END;

-- -- ========== 外键完整性维护触发器 ==========
--
-- -- 1. 删除学生时的触发器：自动删除相关成绩记录
-- CREATE OR REPLACE FUNCTION delete_student_scores()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 删除该学生的所有成绩记录
--     DELETE FROM lihy_Scores WHERE lhy_student_number = OLD.lhy_student_number;
--
--     -- 记录删除信息
--     RAISE NOTICE '已删除学生 % 的所有成绩记录', OLD.lhy_student_name;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_student_scores
--     BEFORE DELETE
--     ON lihy_Students
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_student_scores();
--
-- -- 2. 删除教师时的触发器：处理相关课程和成绩记录
-- CREATE OR REPLACE FUNCTION delete_teacher_relations()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 删除该教师教授课程的所有成绩记录
--     DELETE FROM lihy_Scores WHERE lhy_teacher_number = OLD.lhy_teacher_number;
--
--     -- 将该教师教授的课程的教师字段设为NULL
--     UPDATE lihy_Courses SET lhy_teacher_number = NULL WHERE lhy_teacher_number = OLD.lhy_teacher_number;
--
--     -- 记录删除信息
--     RAISE NOTICE '已处理教师 % 相关的课程和成绩记录', OLD.lhy_teacher_name;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_teacher_relations
--     BEFORE DELETE
--     ON lihy_Teachers
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_teacher_relations();
--
--
-- -- 3. 删除课程时的触发器：自动删除相关成绩记录
-- CREATE OR REPLACE FUNCTION delete_course_scores()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 删除该课程的所有成绩记录
--     DELETE FROM lihy_Scores WHERE lhy_course_number = OLD.lhy_course_number;
--
--     -- 记录删除信息
--     RAISE NOTICE '已删除课程 % 的所有成绩记录', OLD.lhy_course_name;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_course_scores
--     BEFORE DELETE
--     ON lihy_Courses
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_course_scores();
--
-- -- 4. 删除班级时的触发器：处理学生和课程关联
-- CREATE OR REPLACE FUNCTION delete_class_relations()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 将该班级的学生的班级字段设为NULL
--     UPDATE lihy_Students SET lhy_class_id = NULL WHERE lhy_class_id = OLD.lhy_class_id;
--
--     -- 删除该班级的所有课程（级联删除会自动处理成绩）
--     DELETE FROM lihy_Courses WHERE lhy_class_id = OLD.lhy_class_id;
--
--     -- 记录删除信息
--     RAISE NOTICE '已处理班级 % 相关的学生和课程记录', OLD.lhy_class_name;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_class_relations
--     BEFORE DELETE
--     ON lihy_Classes
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_class_relations();
--
-- -- 5. 删除专业时的触发器：处理班级关联
-- CREATE OR REPLACE FUNCTION delete_department_relations()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 删除该专业下的所有班级（会级联删除相关的学生和课程关联）
--     DELETE FROM lihy_Classes WHERE lhy_department_id = OLD.lhy_department_id;
--
--     -- 记录删除信息
--     RAISE NOTICE '已删除专业 % 下的所有班级及相关记录', OLD.lhy_department_name;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_department_relations
--     BEFORE DELETE
--     ON lihy_Departments
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_department_relations();
--
-- -- 6. 删除地区时的触发器：处理学生关联
-- CREATE OR REPLACE FUNCTION delete_region_relations()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 将该地区的学生的地区字段设为NULL
--     UPDATE lihy_Students SET lhy_region_id = NULL WHERE lhy_region_id = OLD.lhy_region_id;
--
--     -- 记录删除信息
--     RAISE NOTICE '已将地区 % 相关学生的地区信息设为空', OLD.lhy_region_name;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_region_relations
--     BEFORE DELETE
--     ON lihy_Regions
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_region_relations();
--
-- -- 7. 删除用户时的触发器：清理RBAC关联
-- CREATE OR REPLACE FUNCTION delete_user_rbac_relations()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 删除用户-角色关联
--     DELETE FROM lihy_User_Roles WHERE user_id = OLD.id;
--
--     -- 记录删除信息
--     RAISE NOTICE '已清理用户 % 的RBAC权限关联', OLD.username;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_user_rbac_relations
--     BEFORE DELETE
--     ON lihy_Users
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_user_rbac_relations();
--
-- -- 8. 删除角色时的触发器：清理权限关联
-- CREATE OR REPLACE FUNCTION delete_role_permissions()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 删除角色-权限关联
--     DELETE FROM lihy_Role_Permissions WHERE role_id = OLD.id;
--
--     -- 删除用户-角色关联
--     DELETE FROM lihy_User_Roles WHERE role_id = OLD.id;
--
--     -- 记录删除信息
--     RAISE NOTICE '已清理角色 % 的所有权限和用户关联', OLD.name;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_delete_role_permissions
--     BEFORE DELETE
--     ON lihy_Roles
--     FOR EACH ROW
-- EXECUTE PROCEDURE delete_role_permissions();
--
-- -- 9. 学分回退触发器：删除成绩时减少学分
-- CREATE OR REPLACE FUNCTION rollback_credit()
--     RETURNS TRIGGER AS
-- $$
-- BEGIN
--     -- 如果删除的成绩记录中学生通过了该课程（假设60分及以上为通过）
--     IF OLD.lhy_score >= 60 THEN
--         UPDATE lihy_Students
--         SET lhy_student_total_credits = lhy_student_total_credits - (SELECT lhy_course_credits
--                                                                      FROM lihy_Courses
--                                                                      WHERE lhy_course_number = OLD.lhy_course_number)
--         WHERE lhy_student_number = OLD.lhy_student_number;
--
--         RAISE NOTICE '学生 % 的学分已回退，减少 % 学分', OLD.lhy_student_number,
--             (SELECT lhy_course_credits FROM lihy_Courses WHERE lhy_course_number = OLD.lhy_course_number);
--     END IF;
--
--     RETURN OLD;
-- END;
-- $$ LANGUAGE plpgsql;
--
-- CREATE TRIGGER trg_rollback_credit
--     BEFORE DELETE
--     ON lihy_Scores
--     FOR EACH ROW
-- EXECUTE PROCEDURE rollback_credit();

-- ========== 使用说明和示例 ==========
/*
数据库结构修改说明：

1. 属性名称全面添加lhy_前缀：
   - 学生表：lhy_student_number, lhy_student_name, lhy_student_gender 等
   - 教师表：lhy_teacher_number, lhy_teacher_name, lhy_teacher_gender 等  
   - 课程表：lhy_course_number, lhy_course_name, lhy_course_type 等
   - 成绩表：lhy_score, lhy_semester, lhy_grade_level 等
   - 地区表：lhy_region_id, lhy_region_name
   - 专业表：lhy_department_id, lhy_department_name
   - 班级表：lhy_class_id, lhy_class_name

2. 用户自定义完整性约束：
   - 性别限制：CHECK (lhy_student_gender IN ('男', '女', '其他'))
   - 年龄限制：CHECK (lhy_student_age >= 16 AND lhy_student_age <= 60)
   - 成绩范围：CHECK (lhy_score >= 0 AND lhy_score <= 100)
   - 教师职称：CHECK (lhy_teacher_title IN ('助教', '讲师', '副教授', '教授', '研究员', '高级工程师'))
   - 课程类型：CHECK (lhy_course_type IN ('必修', '选修', '专业必修', '专业选修', '通识课'))
   - 成绩等级：CHECK (lhy_grade_level IN ('优秀', '良好', '中等', '及格', '不及格'))

3. 视图实现信息查询：
   - view_region_students: 地区学生信息查询
   - view_student_courses: 学生-课程信息查询  
   - view_teacher_courses: 教师-课程信息查询
   - view_student_course_teacher_scores: 学生-课程-教师-成绩综合信息查询
   - view_student_full_info: 学生完整信息查询（不含成绩）

4. 自动触发器功能：
   - 成绩等级自动更新（90+优秀，80+良好，70+中等，60+及格，<60不及格）
   - 学分自动计算（及格课程自动加学分）
   - 外键完整性维护（删除主记录时自动处理关联数据）

触发器功能详细说明：

1. trg_update_grade_level: 插入/更新成绩时自动设置等级
2. trg_update_credit: 插入及格成绩时自动增加学分
3. trg_delete_student_scores: 删除学生时自动删除该学生的所有成绩记录
4. trg_delete_teacher_relations: 删除教师时处理相关课程和成绩记录
5. trg_delete_course_scores: 删除课程时自动删除该课程的所有成绩记录
6. trg_delete_class_relations: 删除班级时处理学生关联和删除班级课程
7. trg_delete_department_relations: 删除专业时删除该专业下的所有班级
8. trg_delete_region_relations: 删除地区时将相关学生的地区设为NULL
9. trg_delete_user_rbac_relations: 删除用户时清理RBAC权限关联
10. trg_delete_role_permissions: 删除角色时清理权限和用户关联
11. trg_rollback_credit: 删除成绩时回退学生学分（仅针对及格成绩）

视图使用示例：

-- 查询所有地区的学生信息
SELECT * FROM view_region_students WHERE lhy_region_name = '北京市';

-- 查询某个学生的所有课程信息
SELECT * FROM view_student_courses WHERE lhy_student_number = 'S2021001';

-- 查询某个教师的所有课程信息  
SELECT * FROM view_teacher_courses WHERE lhy_teacher_number = 'T001';

-- 查询学生-课程-教师-成绩综合信息
SELECT * FROM view_student_course_teacher_scores 
WHERE lhy_student_number = 'S2021001' AND lhy_semester = '2024春';

-- 查询某个学生的完整信息（不含成绩）
SELECT * FROM view_student_full_info WHERE lhy_student_number = 'S2021001';

存储过程使用示例：

-- 查询某学生平均成绩
SELECT * FROM get_student_avg('S2021001');

-- 查询指定地区学生总数
SELECT * FROM get_students_count_by_region(1);

-- 查询指定地区学生详细信息
SELECT * FROM get_students_by_region(1);

-- 教师修改学生成绩
SELECT * FROM update_student_score('T001', 'S2021001', 'C001', '2024春', 85.5);

-- 教师查看课程成绩
SELECT * FROM get_teacher_course_scores('T001', 'C001', '2024春');

-- 批量录入成绩
SELECT * FROM batch_update_scores(
    'T001', 
    'C001', 
    '2024春', 
    '[{"student_no":"S2021001","score":85}, {"student_no":"S2021002","score":92}]'
);

这些修改确保了数据库的规范性、完整性和易用性，所有属性都使用了lhy_前缀。
*/
