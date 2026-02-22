
BEGIN;


-- Триггер аудита (Incident_Log)

DO $$ BEGIN RAISE NOTICE 'Проверка триггера аудита (INSERT и UPDATE)'; END $$;

-- 1. Вставляем инцидент
INSERT INTO Incidents (description, type, threat_level, start_time, status)
VALUES ('Тест Аудита', 'TestType', 'Low', NOW(), 'Open');

-- 2. Обновляем его
UPDATE Incidents
SET description = 'Тест Аудита (Обновлен)'
WHERE description = 'Тест Аудита';

-- 3. Проверяем лог (должно быть 2 записи: INSERT и UPDATE)
SELECT log_id, operation_type, incident_id, change_time
FROM Incident_Log
WHERE incident_id = (SELECT id FROM Incidents WHERE description = 'Тест Аудита (Обновлен)')
ORDER BY log_id DESC;






-- Триггер проверки корректности (Threat Level)

DO $$ BEGIN RAISE NOTICE 'Проверка валидации уровня угрозы'; END $$;

-- Попытка вставить некорректное значение.
DO $$
BEGIN
    INSERT INTO Incidents (description, threat_level)
    VALUES ('Bad Threat Level', 'Super_Critical'); -- Такого уровня нет
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Триггер  сработал. Ошибка перехвачена: %', SQLERRM;
END $$;
-- Проверка: запись не должна была появиться
SELECT * FROM Incidents WHERE description = 'Bad Threat Level';






-- Триггер обновления last_modified
DO $$ BEGIN RAISE NOTICE 'Проверка авто-обновления last_modified '; END $$;

-- Вставляем запись
INSERT INTO Incidents (description, threat_level)
VALUES ('Тест Времени', 'Medium');

-- Имитация задержки (чтобы время отличалось)
SELECT pg_sleep(1);

-- Обновляем запись
UPDATE Incidents
SET threat_level = 'High'
WHERE description = 'Тест Времени';

-- Проверяем: last_modified должно быть больше start_time
SELECT description, start_time, last_modified,
       (last_modified > start_time) as time_updated_correctly
FROM Incidents
WHERE description = 'Тест Времени';







-- Триггер предотвращения удаления
DO $$ BEGIN RAISE NOTICE 'Проверка запрета удаления активных инцидентов'; END $$;

-- 1. Пытаемся удалить открытый инцидент
DO $$
BEGIN
    DELETE FROM Incidents WHERE description = 'Тест Времени';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Триггер сработал. Удаление заблокировано: %', SQLERRM;
END $$;

-- 2. Закрываем инцидент
UPDATE Incidents SET status = 'Closed' WHERE description = 'Тест Времени';

-- 3. Теперь удаляем
DELETE FROM Incidents WHERE description = 'Тест Времени';

DO $$ BEGIN
RAISE NOTICE 'Инцидент успешно удален после закрытия.';
END $$;






-- Триггер связи с уязвимостями (Reopen)
DO $$ BEGIN RAISE NOTICE 'Проверка переоткрытия уязвимости'; END $$;

-- 1. Создаем уязвимость со статусом 'Fixed'
INSERT INTO Vulnerabilities (description, threat_level, status)
VALUES ('Тестовая уязвимость', 'High', 'Fixed');

-- 2. Создаем инцидент, связанный с этой уязвимостью
INSERT INTO Incidents (description, threat_level, vulnerability_id)
VALUES (
    'Эксплойт для теста',
    'High',
    (SELECT id FROM Vulnerabilities WHERE description = 'Тестовая уязвимость' LIMIT 1)
);

-- 3. Проверяем статус уязвимости (должен стать 'Reopened')
SELECT description, status AS new_status
FROM Vulnerabilities
WHERE description = 'Тестовая уязвимость';




ROLLBACK;
