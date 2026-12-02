# ONLINE-EDUCATION-PLATFORM

**CASE 22. Online Education Platform** – онлайн білім беру платформасының деректер қоры (PostgreSQL).

## Жоба құрамы

| Файл | Мазмұны |
|---|---|
| `sql/01_schema.sql` | Кестелер (15), шектеулер, триггерлер, функциялар, VIEW |
| `sql/02_data.sql` | Тест деректері (INSERT INTO) |
| `sql/03_queries.sql` | Аналитикалық SQL сұраныстары |
| `ERD.png` | ER-диаграмма |
| `Презентация_Case22.pptx` | Жоба презентациясы |

## Кестелер

`students`, `instructors`, `course_categories`, `courses`, `course_modules`, `lessons`, `enrollments`, `lesson_progress`, `quizzes`, `quiz_questions`, `quiz_attempts`, `certificates`, `payments`, `reviews`, `course_discounts`

## Іске қосу

```sql
CREATE DATABASE edu_platform;
```

Содан кейін `edu_platform` базасында ретімен орындау: `01_schema.sql` → `02_data.sql` → `03_queries.sql`.

Windows-та `Запустить_базу.bat` файлы PostgreSQL серверін (5433 порт) іске қосып, базаны автоматты түрде құрады.
