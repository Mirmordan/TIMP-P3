DO $$
BEGIN
    RAISE NOTICE 'Запрос 1: Инциденты и местоположение камер';
END $$;

SELECT
    i.id AS incident_id,
    i.description,
    c.location,
    c.model
FROM Incidents i
JOIN Recordings r ON i.recording_id = r.id
JOIN Cameras c ON r.camera_id = c.id;

DO $$
BEGIN
    RAISE NOTICE 'Запрос 2: Сотрудники и их действия по инцидентам';
END $$;

SELECT
    e.last_name,
    e.position,
    cm.description AS action_taken,
    i.type AS incident_type
FROM Employees e
JOIN Countermeasures cm ON e.id = cm.employee_id
JOIN Incidents i ON cm.incident_id = i.id;

DO $$
BEGIN
    RAISE NOTICE 'Запрос 3: Открытые уязвимости и IP камер';
END $$;

SELECT
    c.ip_address,
    c.model,
    v.description AS vulnerability,
    v.threat_level
FROM Cameras c
JOIN Vulnerabilities v ON c.id = v.camera_id
WHERE v.status != 'Fixed';

DO $$
BEGIN
    RAISE NOTICE 'Запрос 4: Файл записи и время начала инцидента';
END $$;

SELECT
    i.description,
    i.start_time,
    r.file_path,
    r.size
FROM Incidents i
JOIN Recordings r ON i.recording_id = r.id;

DO $$
BEGIN
    RAISE NOTICE 'Запрос 5: Количество инцидентов в каждой локации';
END $$;

SELECT
    c.location,
    COUNT(i.id) AS total_incidents
FROM Cameras c
JOIN Recordings r ON c.id = r.camera_id
JOIN Incidents i ON r.id = i.recording_id
GROUP BY c.location
ORDER BY total_incidents DESC;

DO $$
BEGIN
    RAISE NOTICE 'Все запросы выполнены.';
END $$;
