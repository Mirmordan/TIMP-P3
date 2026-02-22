BEGIN;

-- Подсчет средней скорости реагирования
DO $$
BEGIN
    RAISE NOTICE ' Запуск функции: get_avg_employee_response_time(1)';
END $$;

SELECT
    1 AS employee_id,
    get_avg_employee_response_time(1) AS avg_response_time;






-- Проверка уровня угрозы
DO $$
BEGIN
    RAISE NOTICE 'Запуск функции: check_incident_threat_validity для первых 5 инцидентов';
END $$;

SELECT
    id AS incident_id,
    threat_level,
    check_incident_threat_validity(id) AS is_valid_status
FROM Incidents
ORDER BY id
LIMIT 5;






-- Суммарное количество инцидентов за период
DO $$
BEGIN
    RAISE NOTICE 'Запуск функции: count_incidents_in_period (с начала 2023 года по текущий момент)';
END $$;

SELECT
    '2023-01-01'::timestamp AS start_date,
    NOW()::timestamp AS end_date,
    count_incidents_in_period('2023-01-01 00:00:00', NOW()::timestamp) AS total_incidents;





-- Анализ уязвимостей (Топ частых)
DO $$
BEGIN
    RAISE NOTICE 'Запуск функции: analyze_top_vulnerabilities (возвращает таблицу)';
END $$;

SELECT *
FROM analyze_top_vulnerabilities('2023-01-01 00:00:00', NOW()::timestamp);






-- Завершение
DO $$
BEGIN
    RAISE NOTICE 'Тестирование завершено.';
END $$;
ROLLBACK;
