-- =====================================================================
--  CASE 22. ONLINE EDUCATION PLATFORM
--  3-файл: Аналитикалық SQL сұраныстары
--  pgAdmin: Query Tool → сұранысты белгілеу → F5 (Execute)
-- =====================================================================


-- Q0. Әр кестедегі жазбалар саны (деректер көлемін тексеру)
SELECT 'students' AS table_name, COUNT(*) AS rows FROM students
UNION ALL SELECT 'instructors', COUNT(*) FROM instructors
UNION ALL SELECT 'course_categories', COUNT(*) FROM course_categories
UNION ALL SELECT 'courses', COUNT(*) FROM courses
UNION ALL SELECT 'course_modules', COUNT(*) FROM course_modules
UNION ALL SELECT 'lessons', COUNT(*) FROM lessons
UNION ALL SELECT 'course_discounts', COUNT(*) FROM course_discounts
UNION ALL SELECT 'enrollments', COUNT(*) FROM enrollments
UNION ALL SELECT 'lesson_progress', COUNT(*) FROM lesson_progress
UNION ALL SELECT 'quizzes', COUNT(*) FROM quizzes
UNION ALL SELECT 'quiz_questions', COUNT(*) FROM quiz_questions
UNION ALL SELECT 'quiz_attempts', COUNT(*) FROM quiz_attempts
UNION ALL SELECT 'certificates', COUNT(*) FROM certificates
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews;


-- #####################################################################
--  1-МОДУЛЬ. СҮЗУ ЖӘНЕ ШЫҒАРУ (SELECT, DISTINCT, WHERE, AND, OR, NOT,
--            BETWEEN, IN, LIKE, ORDER BY, LIMIT)
-- #####################################################################

-- Q1. Ең қымбат 10 жарияланған курс
SELECT course_id, title, level, price
  FROM courses
 WHERE status = 'published'
 ORDER BY price DESC
 LIMIT 10;

-- Q2. Студенттер тұратын қалалардың тізімі (қайталанбайтын)
SELECT DISTINCT city
  FROM students
 ORDER BY city;

-- Q3. Бағасы 20 000 – 50 000 ₸ аралығындағы орыс немесе ағылшын тіліндегі курстар
--     (көп шартты сүзу: BETWEEN + IN + AND)
SELECT title, language, level, price
  FROM courses
 WHERE price BETWEEN 20000 AND 50000
   AND language IN ('ru', 'en')
   AND status = 'published'
 ORDER BY price;

-- Q4. Gmail поштасын қолданатын Алматы немесе Астана студенттері (LIKE + OR + AND)
SELECT student_id, full_name, email, city
  FROM students
 WHERE email LIKE '%@gmail.com'
   AND (city = 'Алматы' OR city = 'Астана')
 ORDER BY full_name
 LIMIT 15;

-- Q5. Тегін емес және бастапқы деңгейде ЕМЕС курстар (NOT)
SELECT title, level, price
  FROM courses
 WHERE NOT level = 'beginner'
   AND price > 0
 ORDER BY level, price DESC;

-- Q6. 2026 жылдың күзінде (қыркүйек–қараша) тіркелген студенттер
SELECT full_name, city, registered_at
  FROM students
 WHERE registered_at BETWEEN '2026-09-01' AND '2026-11-30 23:59'
 ORDER BY registered_at DESC;

-- Q7. Атауында «Python», «SQL» немесе «Java» сөзі бар курстар
SELECT course_id, title, price
  FROM courses
 WHERE title LIKE '%Python%' OR title LIKE '%SQL%' OR title LIKE '%Java%';

-- Q8. 50%-дан астам прогресі бар, бірақ әлі аяқталмаған жазылымдар
SELECT enrollment_id, student_id, course_id, progress_percent, enrolled_at
  FROM enrollments
 WHERE status = 'active'
   AND progress_percent > 50
   AND NOT progress_percent = 100
 ORDER BY progress_percent DESC
 LIMIT 15;

-- Q9. Ұзақтығы 30 минуттан асатын видеосабақтар
SELECT lesson_id, title, duration_min
  FROM lessons
 WHERE lesson_type = 'video' AND duration_min > 30
 ORDER BY duration_min DESC;


-- #####################################################################
--  2-МОДУЛЬ. АГРЕГАТТАУ (COUNT, SUM, AVG, MIN, MAX)
-- #####################################################################

-- Q10. Платформаның жалпы көрсеткіштері
SELECT (SELECT COUNT(*) FROM students)                      AS students,
       (SELECT COUNT(*) FROM courses WHERE status = 'published') AS published_courses,
       (SELECT COUNT(*) FROM enrollments)                   AS enrollments,
       (SELECT COUNT(*) FROM certificates)                  AS certificates;

-- Q11. Сәтті төлемдерден түскен жалпы табыс, орташа чек, ең аз және ең көп төлем
SELECT COUNT(*)              AS payments,
       SUM(amount)           AS total_revenue,
       ROUND(AVG(amount), 2) AS avg_check,
       MIN(amount)           AS min_payment,
       MAX(amount)           AS max_payment
  FROM payments
 WHERE status = 'success' AND amount > 0;

-- Q12. Барлық тест әрекеттері бойынша орташа балл және өту пайызы
SELECT COUNT(*)                                         AS attempts,
       ROUND(AVG(score), 2)                             AS avg_score,
       MIN(score)                                       AS min_score,
       MAX(score)                                       AS max_score,
       ROUND(100.0 * SUM(CASE WHEN passed THEN 1 ELSE 0 END) / COUNT(*), 1) AS pass_rate
  FROM quiz_attempts;

-- Q13. Платформадағы барлық сабақтардың жалпы және орташа ұзақтығы
SELECT COUNT(*)                   AS lessons,
       SUM(duration_min)          AS total_minutes,
       ROUND(SUM(duration_min) / 60.0, 1) AS total_hours,
       ROUND(AVG(duration_min), 1) AS avg_minutes
  FROM lessons;

-- Q14. Курстардың орташа рейтингі (пікірлер бойынша)
SELECT COUNT(*) AS reviews, ROUND(AVG(rating), 2) AS avg_rating,
       MIN(created_at) AS first_review, MAX(created_at) AS last_review
  FROM reviews;

-- Q15. Сертификаттардағы орташа қорытынды балл
SELECT COUNT(*) AS certificates, ROUND(AVG(final_score), 2) AS avg_final_score,
       MAX(final_score) AS best_score
  FROM certificates;


-- #####################################################################
--  3-МОДУЛЬ. ТОПТАУ (GROUP BY) ЖӘНЕ СҮЗУ (HAVING)
-- #####################################################################

-- Q16. Әр қаладағы студенттер саны (кемінде 10 студент бар қалалар)
SELECT city, COUNT(*) AS students
  FROM students
 WHERE is_active
 GROUP BY city
HAVING COUNT(*) >= 10
 ORDER BY students DESC;

-- Q17. Төлем әдістері бойынша табыс (тек 1 млн ₸-дан асатындары)
SELECT method, COUNT(*) AS payments, SUM(amount) AS revenue
  FROM payments
 WHERE status = 'success'
 GROUP BY method
HAVING SUM(amount) > 1000000
 ORDER BY revenue DESC;

-- Q18. Айлық табыс динамикасы (2026 жыл, табысы 500 000 ₸-дан жоғары айлар)
SELECT TO_CHAR(paid_at, 'YYYY-MM') AS month,
       COUNT(*)                   AS payments,
       SUM(amount)                AS revenue
  FROM payments
 WHERE status = 'success' AND paid_at >= '2026-01-01'
 GROUP BY TO_CHAR(paid_at, 'YYYY-MM')
HAVING SUM(amount) > 500000
 ORDER BY month;

-- Q19. Курс деңгейі бойынша орташа баға және курс саны (кемінде 5 курс)
SELECT level, COUNT(*) AS courses, ROUND(AVG(price), 0) AS avg_price
  FROM courses
 WHERE status <> 'draft'
 GROUP BY level
HAVING COUNT(*) >= 5
 ORDER BY avg_price;

-- Q20. 3 және одан көп курсқа жазылған белсенді студенттер
SELECT student_id, COUNT(*) AS courses, ROUND(AVG(progress_percent), 1) AS avg_progress
  FROM enrollments
 WHERE status <> 'cancelled'
 GROUP BY student_id
HAVING COUNT(*) >= 3
 ORDER BY courses DESC, avg_progress DESC;

-- Q21. Тест бойынша орташа балл 70-тен төмен тесттер (ең «қиын» тесттер)
SELECT quiz_id, COUNT(*) AS attempts, ROUND(AVG(score), 1) AS avg_score
  FROM quiz_attempts
 WHERE attempt_no = 1
 GROUP BY quiz_id
HAVING AVG(score) < 70 AND COUNT(*) >= 5
 ORDER BY avg_score
 LIMIT 10;


-- #####################################################################
--  4-МОДУЛЬ. JOIN СҰРАНЫСТАРЫ
-- #####################################################################

-- Q22. INNER JOIN: курстар, олардың санаты және авторы
SELECT c.title, cc.name AS category, i.full_name AS instructor, c.price
  FROM courses c
 INNER JOIN course_categories cc ON cc.category_id = c.category_id
 INNER JOIN instructors i        ON i.instructor_id = c.instructor_id
 ORDER BY cc.name, c.title;

-- Q23. INNER JOIN (4 кесте): кім қай курсты сатып алды және қанша төледі
SELECT p.payment_id, s.full_name AS student, c.title AS course,
       p.amount, p.method, p.paid_at
  FROM payments p
  JOIN enrollments e ON e.enrollment_id = p.enrollment_id
  JOIN students s    ON s.student_id = e.student_id
  JOIN courses c     ON c.course_id = e.course_id
 WHERE p.status = 'success'
 ORDER BY p.paid_at DESC
 LIMIT 20;

-- Q24. LEFT JOIN: бір де бір курсқа жазылмаған студенттер
SELECT s.student_id, s.full_name, s.city, s.registered_at
  FROM students s
  LEFT JOIN enrollments e ON e.student_id = s.student_id
 WHERE e.enrollment_id IS NULL
 ORDER BY s.registered_at;

-- Q25. LEFT JOIN: әр курстағы студенттер саны (жазылушысы жоқ курстар да көрінеді)
SELECT c.title, c.status, COUNT(e.enrollment_id) AS students
  FROM courses c
  LEFT JOIN enrollments e ON e.course_id = c.course_id
 GROUP BY c.course_id, c.title, c.status
 ORDER BY students DESC;

-- Q26. RIGHT JOIN: барлық санаттар және олардағы курс саны
SELECT cc.name AS category, COUNT(c.course_id) AS courses
  FROM courses c
 RIGHT JOIN course_categories cc ON cc.category_id = c.category_id
 GROUP BY cc.name
 ORDER BY courses DESC;

-- Q27. FULL OUTER JOIN: курстар мен жеңілдіктер (жеңілдігі жоқ курстар да, курссыз кодтар да)
SELECT c.title, d.code, d.percent, d.valid_from, d.valid_to
  FROM courses c
  FULL OUTER JOIN course_discounts d ON d.course_id = c.course_id
 ORDER BY c.course_id, d.code;

-- Q28. UNION: платформаның барлық қатысушылары бір тізімде (студенттер + оқытушылар)
SELECT full_name, email, 'Студент' AS role FROM students WHERE city = 'Шымкент'
UNION
SELECT full_name, email, 'Оқытушы' AS role FROM instructors
 ORDER BY role, full_name;

-- Q29. 6 кестелі JOIN: сертификат алған студенттер, курс, санат және автор
SELECT cert.certificate_code, s.full_name AS student, c.title AS course,
       cc.name AS category, i.full_name AS instructor,
       cert.final_score, cert.issued_at::date AS issued
  FROM certificates cert
  JOIN enrollments e        ON e.enrollment_id = cert.enrollment_id
  JOIN students s           ON s.student_id = e.student_id
  JOIN courses c            ON c.course_id = e.course_id
  JOIN course_categories cc ON cc.category_id = c.category_id
  JOIN instructors i        ON i.instructor_id = c.instructor_id
 ORDER BY cert.final_score DESC
 LIMIT 15;

-- Q30. JOIN + модуль/сабақ: әр курстың құрылымы (модуль, сабақ, тест саны)
SELECT c.title,
       COUNT(DISTINCT m.module_id) AS modules,
       COUNT(DISTINCT l.lesson_id) AS lessons,
       COUNT(DISTINCT qz.quiz_id)  AS quizzes,
       SUM(l.duration_min)         AS minutes
  FROM courses c
  JOIN course_modules m ON m.course_id = c.course_id
  LEFT JOIN lessons l   ON l.module_id = m.module_id
  LEFT JOIN quizzes qz  ON qz.module_id = m.module_id
 GROUP BY c.course_id, c.title
 ORDER BY c.course_id;


-- #####################################################################
--  5-МОДУЛЬ. ШАРТТЫ ЛОГИКА (CASE WHEN)
-- #####################################################################

-- Q31. Студенттерді белсенділігі бойынша сегменттеу
SELECT s.full_name,
       COUNT(e.enrollment_id) AS courses,
       CASE WHEN COUNT(e.enrollment_id) = 0 THEN 'Пассивті'
            WHEN COUNT(e.enrollment_id) = 1 THEN 'Жаңа бастаушы'
            WHEN COUNT(e.enrollment_id) BETWEEN 2 AND 3 THEN 'Белсенді'
            ELSE 'VIP студент'
       END AS segment
  FROM students s
  LEFT JOIN enrollments e ON e.student_id = s.student_id
 GROUP BY s.student_id, s.full_name
 ORDER BY courses DESC
 LIMIT 20;

-- Q32. Жазылым статусы прогресс бойынша (оқу кезеңі)
SELECT e.enrollment_id, s.full_name, c.title, e.progress_percent,
       CASE WHEN e.status = 'cancelled'        THEN 'Тоқтатылған'
            WHEN e.progress_percent = 100      THEN 'Аяқтады'
            WHEN e.progress_percent >= 50      THEN 'Аяқтауға жақын'
            WHEN e.progress_percent > 0        THEN 'Оқып жатыр'
            ELSE 'Бастамаған'
       END AS stage
  FROM enrollments e
  JOIN students s ON s.student_id = e.student_id
  JOIN courses c  ON c.course_id = e.course_id
 ORDER BY e.progress_percent DESC
 LIMIT 20;

-- Q33. Тест нәтижесін бағалау шкаласы (A/B/C/D/F)
SELECT attempt_id, enrollment_id, score,
       CASE WHEN score >= 90 THEN 'A (өте жақсы)'
            WHEN score >= 75 THEN 'B (жақсы)'
            WHEN score >= 60 THEN 'C (қанағаттанарлық)'
            WHEN score >= 50 THEN 'D (әлсіз)'
            ELSE 'F (өтпеді)'
       END AS grade
  FROM quiz_attempts
 ORDER BY attempted_at DESC
 LIMIT 20;

-- Q34. Оқытушыларға бонус: табысы бойынша деңгей
SELECT full_name, gross_revenue,
       CASE WHEN gross_revenue >= 1500000 THEN 'Gold – 10% бонус'
            WHEN gross_revenue >= 800000  THEN 'Silver – 5% бонус'
            WHEN gross_revenue > 0        THEN 'Bronze – бонус жоқ'
            ELSE 'Сатылым жоқ'
       END AS bonus_level,
       ROUND(gross_revenue * CASE WHEN gross_revenue >= 1500000 THEN 0.10
                                  WHEN gross_revenue >= 800000  THEN 0.05
                                  ELSE 0 END, 0) AS bonus_amount
  FROM v_instructor_revenue
 ORDER BY gross_revenue DESC;

-- Q35. Курстарды баға санатына бөлу
SELECT title, price,
       CASE WHEN price = 0      THEN 'Тегін'
            WHEN price < 25000  THEN 'Бюджеттік'
            WHEN price < 50000  THEN 'Стандарт'
            ELSE 'Премиум'
       END AS price_segment
  FROM courses
 ORDER BY price;


-- #####################################################################
--  НЕГІЗГІ АНАЛИТИКАЛЫҚ ЕСЕПТЕР (кейс талабы бойынша)
-- #####################################################################

-- R1. Курсты толық аяқтау пайызы (Completion Rate) – курстар бойынша
SELECT title, enrolled, completed, completion_rate, avg_progress
  FROM v_course_completion
 WHERE enrolled > 0
 ORDER BY completion_rate DESC, enrolled DESC;

-- R1b. Платформа бойынша жалпы Completion Rate
SELECT COUNT(*) AS enrollments,
       COUNT(*) FILTER (WHERE status = 'completed') AS completed,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'completed') / COUNT(*), 1) AS completion_rate
  FROM enrollments
 WHERE status <> 'cancelled';

-- R2. Курстар бойынша орташа тест балы
SELECT c.title,
       COUNT(qa.attempt_id)         AS attempts,
       ROUND(AVG(qa.score), 1)      AS avg_score,
       ROUND(100.0 * AVG(CASE WHEN qa.passed THEN 1 ELSE 0 END), 1) AS pass_rate
  FROM quiz_attempts qa
  JOIN quizzes q         ON q.quiz_id = qa.quiz_id
  JOIN course_modules m  ON m.module_id = q.module_id
  JOIN courses c         ON c.course_id = m.course_id
 GROUP BY c.course_id, c.title
HAVING COUNT(qa.attempt_id) >= 10
 ORDER BY avg_score DESC;

-- R3. Ең табысты автор-оқытушылар (ТОП-10)
SELECT i.full_name, i.specialization,
       COUNT(DISTINCT c.course_id)              AS courses,
       COUNT(p.payment_id)                      AS sales,
       SUM(p.amount)                            AS gross_revenue,
       ROUND(SUM(p.amount) * i.revenue_share)   AS instructor_income,
       ROUND(AVG(r.rating), 2)                  AS avg_rating
  FROM instructors i
  JOIN courses c       ON c.instructor_id = i.instructor_id
  JOIN enrollments e   ON e.course_id = c.course_id
  JOIN payments p      ON p.enrollment_id = e.enrollment_id AND p.status = 'success'
  LEFT JOIN reviews r  ON r.enrollment_id = e.enrollment_id
 GROUP BY i.instructor_id, i.full_name, i.specialization, i.revenue_share
 ORDER BY gross_revenue DESC
 LIMIT 10;

-- R4. Санаттар бойынша табыс
SELECT cc.name AS category, COUNT(p.payment_id) AS sales, SUM(p.amount) AS revenue
  FROM course_categories cc
  JOIN courses c     ON c.category_id = cc.category_id
  JOIN enrollments e ON e.course_id = c.course_id
  JOIN payments p    ON p.enrollment_id = e.enrollment_id AND p.status = 'success'
 GROUP BY cc.name
 ORDER BY revenue DESC;

-- R5. Промокодтардың тиімділігі
SELECT d.code, d.percent, COUNT(p.payment_id) AS used,
       SUM(p.amount) AS revenue,
       SUM(c.price - p.amount) AS discount_given
  FROM course_discounts d
  JOIN courses c   ON c.course_id = d.course_id
  LEFT JOIN payments p ON p.discount_id = d.discount_id AND p.status = 'success'
 GROUP BY d.discount_id, d.code, d.percent
 ORDER BY used DESC
 LIMIT 10;

-- R6. Бизнес-функцияларды тексеру
SELECT fn_course_price(1)                                      AS price_without_code,
       fn_course_price(1, (SELECT code FROM course_discounts WHERE course_id = 1 LIMIT 1),
                       (SELECT valid_from FROM course_discounts WHERE course_id = 1 LIMIT 1)) AS price_with_code;


-- #####################################################################
--  6-МОДУЛЬ. ДЕРЕКТЕРДІ БАСҚАРУ (UPDATE, DELETE, ALTER TABLE, DROP TABLE)
--  Ескерту: бұл бөлім деректерді өзгертеді, оны соңында орындаңыз.
-- #####################################################################

-- M1. UPDATE: «Python негіздері» курсының бағасын 10%-ға көтеру
UPDATE courses
   SET price = ROUND(price * 1.10, -2)
 WHERE course_id = 1
RETURNING course_id, title, price;

-- M2. UPDATE: 2025 жылдан бері белсенділігі жоқ студенттерді белсенді емес деп белгілеу
UPDATE students s
   SET is_active = FALSE
 WHERE s.registered_at < '2025-06-01'
   AND NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.student_id)
RETURNING student_id, full_name, is_active;

-- M3. UPDATE + триггер: студент соңғы сабақты бітірді → курс аяқталады, сертификат автоматты түрде беріледі
--     (ең жоғары прогресі бар аяқталмаған жазылым үшін қалған сабақтарды «өтеміз»)
INSERT INTO lesson_progress (enrollment_id, lesson_id, completed_at, watch_time_min)
SELECT e.enrollment_id, l.lesson_id, now(), 15
  FROM (SELECT enrollment_id, course_id FROM enrollments
         WHERE status = 'active' ORDER BY progress_percent DESC, enrollment_id LIMIT 1) e
  JOIN course_modules m ON m.course_id = e.course_id
  JOIN lessons l        ON l.module_id = m.module_id
 WHERE NOT EXISTS (SELECT 1 FROM lesson_progress lp
                    WHERE lp.enrollment_id = e.enrollment_id AND lp.lesson_id = l.lesson_id);
SELECT * FROM certificates ORDER BY certificate_id DESC LIMIT 1;

-- M4. Тестті автоматты бағалау функциясы: жауаптар 'ABCDA' түрінде беріледі
SELECT fn_grade_quiz(1, (SELECT enrollment_id FROM enrollments WHERE course_id = 1 LIMIT 1), 'ABCDA') AS score;

-- M5. DELETE: 2025 жылдың бірінші жартысындағы сәтсіз төлемдерді тазалау
DELETE FROM payments
 WHERE status = 'failed' AND paid_at < '2025-07-01'
RETURNING payment_id, amount, paid_at;

-- M6. ALTER TABLE: студенттер кестесіне Telegram логинін қосу
ALTER TABLE students ADD COLUMN telegram VARCHAR(50);
UPDATE students SET telegram = '@' || split_part(email, '@', 1) WHERE student_id <= 5;
SELECT student_id, full_name, telegram FROM students ORDER BY student_id LIMIT 5;

-- M7. ALTER TABLE: пікір мәтініне ұзындық шектеуін қосу
ALTER TABLE reviews ADD CONSTRAINT chk_comment_length CHECK (char_length(comment) <= 1000);

-- M8. DROP TABLE: уақытша есеп кестесін құру және жою
CREATE TABLE tmp_monthly_report AS
SELECT TO_CHAR(paid_at, 'YYYY-MM') AS month, SUM(amount) AS revenue
  FROM payments WHERE status = 'success' GROUP BY 1;
SELECT * FROM tmp_monthly_report ORDER BY month;
DROP TABLE tmp_monthly_report;

-- M9. Триггердің қорғауы: сабағы жоқ курсты жариялау әрекеті ҚАТЕ береді (бұл күтілетін нәтиже)
UPDATE courses SET status = 'published' WHERE course_id = 30;
