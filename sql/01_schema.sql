-- =====================================================================
--  CASE 22. ONLINE EDUCATION PLATFORM (Онлайн білім беру платформасы)
--  1-файл: Деректер қорының құрылымы (DDL)
--  ДҚБЖ: PostgreSQL
-- =====================================================================
--  Деректер қорын құру (pgAdmin-де бөлек орындалады):
--  CREATE DATABASE edu_platform ENCODING 'UTF8';
-- =====================================================================

DROP TABLE IF EXISTS reviews, payments, certificates, quiz_attempts, quiz_questions, quizzes,
    lesson_progress, enrollments, course_discounts, lessons, course_modules, courses,
    course_categories, instructors, students CASCADE;

-- ---------------------------------------------------------------------
-- 1. Студенттер (платформа пайдаланушылары)
-- ---------------------------------------------------------------------
CREATE TABLE students (
    student_id     SERIAL PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '%_@_%._%'),
    phone          VARCHAR(20)  UNIQUE,
    city           VARCHAR(50)  NOT NULL DEFAULT 'Алматы',
    birth_date     DATE CHECK (birth_date > '1940-01-01'),
    registered_at  TIMESTAMP    NOT NULL DEFAULT now(),
    is_active      BOOLEAN      NOT NULL DEFAULT TRUE
);

-- ---------------------------------------------------------------------
-- 2. Оқытушылар (курс авторлары)
-- ---------------------------------------------------------------------
CREATE TABLE instructors (
    instructor_id    SERIAL PRIMARY KEY,
    full_name        VARCHAR(100) NOT NULL,
    email            VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '%_@_%._%'),
    specialization   VARCHAR(100) NOT NULL,
    experience_years SMALLINT     NOT NULL DEFAULT 0 CHECK (experience_years BETWEEN 0 AND 50),
    revenue_share    NUMERIC(3,2) NOT NULL DEFAULT 0.70 CHECK (revenue_share BETWEEN 0 AND 1),
    hired_at         DATE         NOT NULL DEFAULT CURRENT_DATE,
    is_active        BOOLEAN      NOT NULL DEFAULT TRUE
);

-- ---------------------------------------------------------------------
-- 3. Курс санаттары (анықтамалық)
-- ---------------------------------------------------------------------
CREATE TABLE course_categories (
    category_id  SERIAL PRIMARY KEY,
    name         VARCHAR(60) NOT NULL UNIQUE,
    description  VARCHAR(255),
    created_at   TIMESTAMP   NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 4. Курстар
-- ---------------------------------------------------------------------
CREATE TABLE courses (
    course_id      SERIAL PRIMARY KEY,
    category_id    INT          NOT NULL REFERENCES course_categories(category_id),
    instructor_id  INT          NOT NULL REFERENCES instructors(instructor_id),
    title          VARCHAR(150) NOT NULL UNIQUE,
    level          VARCHAR(15)  NOT NULL DEFAULT 'beginner'
                   CHECK (level IN ('beginner', 'intermediate', 'advanced')),
    language       CHAR(2)      NOT NULL DEFAULT 'kk' CHECK (language IN ('kk', 'ru', 'en')),
    price          NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (price >= 0),
    duration_hours SMALLINT     NOT NULL CHECK (duration_hours > 0),
    status         VARCHAR(10)  NOT NULL DEFAULT 'draft'
                   CHECK (status IN ('draft', 'published', 'archived')),
    created_at     TIMESTAMP    NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 5. Курс модульдері (бөлімдері)
-- ---------------------------------------------------------------------
CREATE TABLE course_modules (
    module_id     SERIAL PRIMARY KEY,
    course_id     INT          NOT NULL REFERENCES courses(course_id) ON DELETE CASCADE,
    title         VARCHAR(150) NOT NULL,
    module_order  SMALLINT     NOT NULL CHECK (module_order > 0),
    description   VARCHAR(255),
    UNIQUE (course_id, module_order)
);

-- ---------------------------------------------------------------------
-- 6. Сабақтар (видеосабақтар, мәтін, практика)
-- ---------------------------------------------------------------------
CREATE TABLE lessons (
    lesson_id     SERIAL PRIMARY KEY,
    module_id     INT          NOT NULL REFERENCES course_modules(module_id) ON DELETE CASCADE,
    title         VARCHAR(150) NOT NULL,
    lesson_type   VARCHAR(10)  NOT NULL DEFAULT 'video'
                  CHECK (lesson_type IN ('video', 'text', 'practice')),
    video_url     VARCHAR(255),
    duration_min  SMALLINT     NOT NULL CHECK (duration_min > 0),
    lesson_order  SMALLINT     NOT NULL CHECK (lesson_order > 0),
    UNIQUE (module_id, lesson_order),
    CHECK (lesson_type <> 'video' OR video_url IS NOT NULL)
);

-- ---------------------------------------------------------------------
-- 7. Курс жеңілдіктері (промокодтар)
-- ---------------------------------------------------------------------
CREATE TABLE course_discounts (
    discount_id  SERIAL PRIMARY KEY,
    course_id    INT         NOT NULL REFERENCES courses(course_id) ON DELETE CASCADE,
    code         VARCHAR(30) NOT NULL UNIQUE,
    percent      SMALLINT    NOT NULL CHECK (percent BETWEEN 1 AND 90),
    valid_from   DATE        NOT NULL,
    valid_to     DATE        NOT NULL,
    is_active    BOOLEAN     NOT NULL DEFAULT TRUE,
    CHECK (valid_to >= valid_from)
);

-- ---------------------------------------------------------------------
-- 8. Курсқа жазылу (students ↔ courses M:M аралық кестесі)
-- ---------------------------------------------------------------------
CREATE TABLE enrollments (
    enrollment_id     SERIAL PRIMARY KEY,
    student_id        INT          NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    course_id         INT          NOT NULL REFERENCES courses(course_id),
    enrolled_at       TIMESTAMP    NOT NULL DEFAULT now(),
    status            VARCHAR(10)  NOT NULL DEFAULT 'active'
                      CHECK (status IN ('active', 'completed', 'cancelled')),
    progress_percent  NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (progress_percent BETWEEN 0 AND 100),
    completed_at      TIMESTAMP,
    UNIQUE (student_id, course_id),
    CHECK (completed_at IS NULL OR completed_at >= enrolled_at)
);

-- ---------------------------------------------------------------------
-- 9. Сабақ прогресі (enrollments ↔ lessons M:M аралық кестесі)
-- ---------------------------------------------------------------------
CREATE TABLE lesson_progress (
    progress_id     SERIAL PRIMARY KEY,
    enrollment_id   INT       NOT NULL REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    lesson_id       INT       NOT NULL REFERENCES lessons(lesson_id) ON DELETE CASCADE,
    completed_at    TIMESTAMP NOT NULL DEFAULT now(),
    watch_time_min  SMALLINT  NOT NULL DEFAULT 0 CHECK (watch_time_min >= 0),
    UNIQUE (enrollment_id, lesson_id)
);

-- ---------------------------------------------------------------------
-- 10. Тесттер (әр модульдің соңында)
-- ---------------------------------------------------------------------
CREATE TABLE quizzes (
    quiz_id         SERIAL PRIMARY KEY,
    module_id       INT          NOT NULL UNIQUE REFERENCES course_modules(module_id) ON DELETE CASCADE,
    title           VARCHAR(150) NOT NULL,
    pass_score      SMALLINT     NOT NULL DEFAULT 60 CHECK (pass_score BETWEEN 0 AND 100),
    time_limit_min  SMALLINT     NOT NULL DEFAULT 20 CHECK (time_limit_min > 0),
    max_attempts    SMALLINT     NOT NULL DEFAULT 3 CHECK (max_attempts BETWEEN 1 AND 10)
);

-- ---------------------------------------------------------------------
-- 11. Тест сұрақтары
-- ---------------------------------------------------------------------
CREATE TABLE quiz_questions (
    question_id     SERIAL PRIMARY KEY,
    quiz_id         INT          NOT NULL REFERENCES quizzes(quiz_id) ON DELETE CASCADE,
    question_order  SMALLINT     NOT NULL CHECK (question_order > 0),
    question_text   VARCHAR(255) NOT NULL,
    option_a        VARCHAR(150) NOT NULL,
    option_b        VARCHAR(150) NOT NULL,
    option_c        VARCHAR(150) NOT NULL,
    option_d        VARCHAR(150) NOT NULL,
    correct_option  CHAR(1)      NOT NULL CHECK (correct_option IN ('A', 'B', 'C', 'D')),
    points          SMALLINT     NOT NULL DEFAULT 1 CHECK (points > 0),
    UNIQUE (quiz_id, question_order)
);

-- ---------------------------------------------------------------------
-- 12. Тест тапсыру әрекеттері
-- ---------------------------------------------------------------------
CREATE TABLE quiz_attempts (
    attempt_id     SERIAL PRIMARY KEY,
    quiz_id        INT          NOT NULL REFERENCES quizzes(quiz_id) ON DELETE CASCADE,
    enrollment_id  INT          NOT NULL REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    attempt_no     SMALLINT     NOT NULL DEFAULT 1 CHECK (attempt_no > 0),
    score          NUMERIC(5,2) NOT NULL CHECK (score BETWEEN 0 AND 100),
    passed         BOOLEAN      NOT NULL DEFAULT FALSE,
    attempted_at   TIMESTAMP    NOT NULL DEFAULT now(),
    UNIQUE (quiz_id, enrollment_id, attempt_no)
);

-- ---------------------------------------------------------------------
-- 13. Сертификаттар (курс аяқталғанда автоматты түрде беріледі)
-- ---------------------------------------------------------------------
CREATE TABLE certificates (
    certificate_id    SERIAL PRIMARY KEY,
    enrollment_id     INT          NOT NULL UNIQUE REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    certificate_code  VARCHAR(30)  NOT NULL UNIQUE,
    issued_at         TIMESTAMP    NOT NULL DEFAULT now(),
    final_score       NUMERIC(5,2) CHECK (final_score BETWEEN 0 AND 100)
);

-- ---------------------------------------------------------------------
-- 14. Төлемдер
-- ---------------------------------------------------------------------
CREATE TABLE payments (
    payment_id     SERIAL PRIMARY KEY,
    enrollment_id  INT           NOT NULL REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    discount_id    INT           REFERENCES course_discounts(discount_id) ON DELETE SET NULL,
    amount         NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    method         VARCHAR(10)   NOT NULL CHECK (method IN ('card', 'kaspi', 'transfer')),
    status         VARCHAR(10)   NOT NULL DEFAULT 'success'
                   CHECK (status IN ('success', 'failed', 'refunded')),
    paid_at        TIMESTAMP     NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 15. Пікірлер (бір жазылымға – бір пікір)
-- ---------------------------------------------------------------------
CREATE TABLE reviews (
    review_id      SERIAL PRIMARY KEY,
    enrollment_id  INT       NOT NULL UNIQUE REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    rating         SMALLINT  NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment        TEXT,
    created_at     TIMESTAMP NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- Индекстер (жиі қолданылатын FK бағандар бойынша)
-- ---------------------------------------------------------------------
CREATE INDEX idx_courses_instructor  ON courses(instructor_id);
CREATE INDEX idx_courses_category    ON courses(category_id);
CREATE INDEX idx_enrollments_course  ON enrollments(course_id);
CREATE INDEX idx_progress_lesson     ON lesson_progress(lesson_id);
CREATE INDEX idx_attempts_enrollment ON quiz_attempts(enrollment_id);
CREATE INDEX idx_payments_enrollment ON payments(enrollment_id);

-- =====================================================================
--  БИЗНЕС-ФУНКЦИЯЛАР ЖӘНЕ ТРИГГЕРЛЕР
-- =====================================================================

-- (1) Курстың соңғы бағасын промокодпен есептеу
CREATE OR REPLACE FUNCTION fn_course_price(p_course_id INT, p_code VARCHAR DEFAULT NULL,
                                           p_date DATE DEFAULT CURRENT_DATE)
RETURNS NUMERIC AS $$
DECLARE
    v_price   NUMERIC;
    v_percent SMALLINT := 0;
BEGIN
    SELECT price INTO v_price FROM courses WHERE course_id = p_course_id;
    IF v_price IS NULL THEN
        RAISE EXCEPTION 'Курс табылмады: %', p_course_id;
    END IF;
    IF p_code IS NOT NULL THEN
        SELECT percent INTO v_percent FROM course_discounts
         WHERE course_id = p_course_id AND code = p_code AND is_active
           AND p_date BETWEEN valid_from AND valid_to;
    END IF;
    RETURN ROUND(v_price * (100 - COALESCE(v_percent, 0)) / 100, 2);
END;
$$ LANGUAGE plpgsql;

-- (2) Тест нәтижесін бағалау: өту/өтпеу және әрекет санын тексеру
CREATE OR REPLACE FUNCTION trg_quiz_attempt_check() RETURNS TRIGGER AS $$
DECLARE
    v_pass SMALLINT;
    v_max  SMALLINT;
BEGIN
    SELECT pass_score, max_attempts INTO v_pass, v_max FROM quizzes WHERE quiz_id = NEW.quiz_id;
    IF NEW.attempt_no > v_max THEN
        RAISE EXCEPTION 'Әрекеттер саны шектен асты (ең көбі % рет)', v_max;
    END IF;
    NEW.passed := NEW.score >= v_pass;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER quiz_attempt_check
BEFORE INSERT OR UPDATE OF score ON quiz_attempts
FOR EACH ROW EXECUTE FUNCTION trg_quiz_attempt_check();

-- (3) Жауаптар жолы бойынша тестті автоматты тексеру, мысалы: 'ABCD'
CREATE OR REPLACE FUNCTION fn_grade_quiz(p_quiz_id INT, p_enrollment_id INT, p_answers VARCHAR)
RETURNS NUMERIC AS $$
DECLARE
    v_total  INT;
    v_got    INT;
    v_score  NUMERIC(5,2);
    v_try    SMALLINT;
BEGIN
    SELECT SUM(points),
           SUM(CASE WHEN UPPER(SUBSTR(p_answers, question_order, 1)) = correct_option
                    THEN points ELSE 0 END)
      INTO v_total, v_got
      FROM quiz_questions WHERE quiz_id = p_quiz_id;
    v_score := ROUND(100.0 * v_got / NULLIF(v_total, 0), 2);

    SELECT COALESCE(MAX(attempt_no), 0) + 1 INTO v_try
      FROM quiz_attempts WHERE quiz_id = p_quiz_id AND enrollment_id = p_enrollment_id;

    INSERT INTO quiz_attempts (quiz_id, enrollment_id, attempt_no, score)
    VALUES (p_quiz_id, p_enrollment_id, v_try, v_score);
    RETURN v_score;
END;
$$ LANGUAGE plpgsql;

-- (4) Сабақ аяқталғанда курс прогресін қайта есептеу
CREATE OR REPLACE FUNCTION trg_update_progress() RETURNS TRIGGER AS $$
DECLARE
    v_enr    INT := COALESCE(NEW.enrollment_id, OLD.enrollment_id);
    v_total  INT;
    v_done   INT;
    v_last   TIMESTAMP;
BEGIN
    SELECT COUNT(*) INTO v_total
      FROM lessons l JOIN course_modules m ON m.module_id = l.module_id
      JOIN enrollments e ON e.course_id = m.course_id
     WHERE e.enrollment_id = v_enr;

    SELECT COUNT(*), MAX(completed_at) INTO v_done, v_last
      FROM lesson_progress WHERE enrollment_id = v_enr;

    UPDATE enrollments
       SET progress_percent = ROUND(100.0 * v_done / NULLIF(v_total, 0), 2),
           status       = CASE WHEN v_done = v_total THEN 'completed'
                               WHEN status = 'completed' THEN 'active' ELSE status END,
           completed_at = CASE WHEN v_done = v_total THEN v_last ELSE NULL END
     WHERE enrollment_id = v_enr;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER lesson_progress_changed
AFTER INSERT OR DELETE ON lesson_progress
FOR EACH ROW EXECUTE FUNCTION trg_update_progress();

-- (5) Курс аяқталғанда сертификатты автоматты генерациялау
CREATE OR REPLACE FUNCTION trg_issue_certificate() RETURNS TRIGGER AS $$
DECLARE
    v_score NUMERIC(5,2);
BEGIN
    -- қорытынды балл = әр тесттің ең жақсы нәтижесінің орташасы
    SELECT ROUND(AVG(best), 2) INTO v_score FROM (
        SELECT MAX(score) AS best FROM quiz_attempts
         WHERE enrollment_id = NEW.enrollment_id GROUP BY quiz_id) t;

    INSERT INTO certificates (enrollment_id, certificate_code, issued_at, final_score)
    VALUES (NEW.enrollment_id,
            'EDU-' || TO_CHAR(NEW.completed_at, 'YYYY') || '-' || LPAD(NEW.enrollment_id::text, 6, '0'),
            NEW.completed_at, v_score)
    ON CONFLICT (enrollment_id) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER issue_certificate
AFTER UPDATE OF status ON enrollments
FOR EACH ROW
WHEN (NEW.status = 'completed' AND OLD.status IS DISTINCT FROM 'completed')
EXECUTE FUNCTION trg_issue_certificate();

-- (6) Курс жариялану үшін кемінде бір сабағы болуы керек
CREATE OR REPLACE FUNCTION trg_course_publish_check() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'published' AND OLD.status <> 'published' AND NOT EXISTS (
        SELECT 1 FROM lessons l JOIN course_modules m USING (module_id)
         WHERE m.course_id = NEW.course_id) THEN
        RAISE EXCEPTION 'Сабағы жоқ курсты жариялауға болмайды (course_id=%)', NEW.course_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER course_publish_check
BEFORE UPDATE OF status ON courses
FOR EACH ROW EXECUTE FUNCTION trg_course_publish_check();

-- =====================================================================
--  ПРЕДСТАВЛЕНИЕЛЕР (VIEW) – басшылыққа арналған дайын есептер
-- =====================================================================

-- Курстар бойынша аяқтау пайызы (Completion Rate)
CREATE OR REPLACE VIEW v_course_completion AS
SELECT c.course_id, c.title,
       COUNT(e.enrollment_id)                                   AS enrolled,
       COUNT(*) FILTER (WHERE e.status = 'completed')           AS completed,
       ROUND(100.0 * COUNT(*) FILTER (WHERE e.status = 'completed')
             / NULLIF(COUNT(e.enrollment_id), 0), 1)            AS completion_rate,
       ROUND(AVG(e.progress_percent), 1)                        AS avg_progress
  FROM courses c LEFT JOIN enrollments e ON e.course_id = c.course_id
 GROUP BY c.course_id, c.title;

-- Оқытушылар табысы
CREATE OR REPLACE VIEW v_instructor_revenue AS
SELECT i.instructor_id, i.full_name,
       COUNT(DISTINCT c.course_id)                         AS courses,
       COUNT(p.payment_id)                                 AS sales,
       COALESCE(SUM(p.amount), 0)                          AS gross_revenue,
       ROUND(COALESCE(SUM(p.amount), 0) * i.revenue_share, 2) AS instructor_income
  FROM instructors i
  LEFT JOIN courses c     ON c.instructor_id = i.instructor_id
  LEFT JOIN enrollments e ON e.course_id = c.course_id
  LEFT JOIN payments p    ON p.enrollment_id = e.enrollment_id AND p.status = 'success'
 GROUP BY i.instructor_id, i.full_name, i.revenue_share;
