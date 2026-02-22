-- Добавляем сотрудника
INSERT INTO Employees (first_name, last_name, email, position)
VALUES ('Иван', 'Иванов', 'ivan@sec.co', 'Аналитик безопасности');

-- Добавляем камеру
INSERT INTO Cameras (model, location, ip_address, status)
VALUES ('Sony X100', 'Холл 1', '192.168.1.10', 'Active');

-- Добавляем запись
INSERT INTO Recordings (camera_id, start_time, end_time, size)
VALUES (1, '2023-10-01 10:00:00', '2023-10-01 12:00:00', 102400);

-- Добавляем инциденты
-- 1. Корректный уровень угрозы
INSERT INTO Incidents (description, type, threat_level, recording_id, start_time)
VALUES ('Подозрительное движение', 'Intrusion', 'High', 1, '2023-10-01 10:15:00');
-- 2. Некорректный уровень угрозы
INSERT INTO Incidents (description, type, threat_level, recording_id, start_time)
VALUES ('Сбой питания', 'System', 'Unknown_Level', 1, '2023-10-02 14:00:00');

-- Добавляем меры (Countermeasures) - связь сотрудника и инцидента

INSERT INTO Countermeasures (description, incident_id, employee_id, fix_date, status)
VALUES ('Изоляция сегмента сети', 1, 1, '2023-10-02', 'Resolved');

-- Добавляем уязвимости
INSERT INTO Vulnerabilities (description, threat_level, camera_id, detection_time, status)
VALUES
('Weak Password', 'Medium', 1, '2023-10-05 09:00:00', 'Open'),
('Outdated Firmware', 'High', 1, '2023-10-06 10:00:00', 'Open'),
('Weak Password', 'Medium', 1, '2023-10-07 11:00:00', 'Fixed');
