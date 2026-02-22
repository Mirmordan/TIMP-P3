
-- Подсчет времени реакции сеотрудника
CREATE OR REPLACE FUNCTION get_avg_employee_response_time(p_emp_id INTEGER)
RETURNS INTERVAL
LANGUAGE plpgsql
AS $$
DECLARE
    avg_time INTERVAL;
BEGIN
    SELECT AVG(c.fix_date::timestamp - i.start_time)
    INTO avg_time
    FROM Countermeasures c
    JOIN Incidents i ON c.incident_id = i.id
    WHERE c.employee_id = p_emp_id;

    RETURN avg_time;
END;
$$;





-- Проверка соответствия уровня угрозы
CREATE OR REPLACE FUNCTION check_incident_threat_validity(p_incident_id INTEGER)
RETURNS BOOLEAN
LANGUAGE plpgsql
AS $$
DECLARE
    current_level VARCHAR;
    is_valid BOOLEAN;
BEGIN
    -- Получаем уровень угрозы
    SELECT threat_level INTO current_level
    FROM Incidents
    WHERE id = p_incident_id;

    -- Проверяем на вхождение в список допустимых значений
    IF current_level IN ('Low', 'Medium', 'High', 'Critical') THEN
        is_valid := TRUE;
    ELSE
        is_valid := FALSE;
    END IF;

    RETURN is_valid;
END;
$$;






-- Подсчет числа инцидентов в интервале времени
CREATE OR REPLACE FUNCTION count_incidents_in_period(p_start_date TIMESTAMP, p_end_date TIMESTAMP)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    incident_count INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO incident_count
    FROM Incidents
    WHERE start_time >= p_start_date AND start_time <= p_end_date;

    RETURN incident_count;
END;
$$;






-- Функция для анализа уязвимостей (топ частых)

CREATE OR REPLACE FUNCTION analyze_top_vulnerabilities(p_start_date TIMESTAMP, p_end_date TIMESTAMP)
RETURNS TABLE(vuln_description TEXT, occurrence_count BIGINT)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT description::TEXT, COUNT(*) as cnt
    FROM Vulnerabilities
    WHERE detection_time BETWEEN p_start_date AND p_end_date
    GROUP BY description
    ORDER BY cnt DESC;
END;
$$;
