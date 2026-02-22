-- Создаем таблицу для аудита
CREATE TABLE Incident_Log (
    log_id SERIAL PRIMARY KEY,
    incident_id INTEGER,
    operation_type VARCHAR(10), -- 'INSERT' или 'UPDATE'
    old_value TEXT,             -- JSON или текст старых данных
    new_value TEXT,             -- JSON или текст новых данных
    changed_by VARCHAR(100),    -- Пользователь СУБД
    change_time TIMESTAMP DEFAULT NOW()
);
-- Добавляем поля в таблицу Incidents
ALTER TABLE Incidents
ADD COLUMN status VARCHAR(50) DEFAULT 'Open',
ADD COLUMN last_modified TIMESTAMP DEFAULT NOW(),
ADD COLUMN vulnerability_id INTEGER;
ALTER TABLE Incidents
ADD CONSTRAINT fk_incident_vuln
FOREIGN KEY (vulnerability_id) REFERENCES Vulnerabilities(id);







-- Триггер аудита инцидентов
CREATE OR REPLACE FUNCTION log_incident_changes_func()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        INSERT INTO Incident_Log (incident_id, operation_type, new_value, changed_by)
        VALUES (NEW.id, 'INSERT', row_to_json(NEW)::text, current_user);
        RETURN NEW;
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO Incident_Log (incident_id, operation_type, old_value, new_value, changed_by)
        VALUES (NEW.id, 'UPDATE', row_to_json(OLD)::text, row_to_json(NEW)::text, current_user);
        RETURN NEW;
    END IF;
    RETURN NULL;
END;
$$;
-- Создание триггера
CREATE TRIGGER trg_audit_incident
AFTER INSERT OR UPDATE ON Incidents
FOR EACH ROW
EXECUTE FUNCTION log_incident_changes_func();






-- Триггер корректности стеери угрозы
CREATE OR REPLACE FUNCTION check_threat_level_func()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.threat_level NOT IN ('Low', 'Medium', 'High', 'Critical') THEN
        RAISE EXCEPTION 'Некорректный уровень угрозы: %. Допустимы: Low, Medium, High, Critical', NEW.threat_level;
    END IF;
    RETURN NEW;
END;
$$;
-- Создание триггера
CREATE TRIGGER trg_check_threat
BEFORE INSERT OR UPDATE ON Incidents
FOR EACH ROW
EXECUTE FUNCTION check_threat_level_func();






-- Триггер предотвращения удаления инцидента если он не завершен
CREATE OR REPLACE FUNCTION prevent_incident_delete_func()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.status != 'Closed' THEN
        RAISE EXCEPTION 'Удаление запрещено! Инцидент ID % имеет статус %. Сначала закройте его.', OLD.id, OLD.status;
    END IF;
    RETURN OLD;
END;
$$;
-- Создание триггера
CREATE TRIGGER trg_prevent_delete
BEFORE DELETE ON Incidents
FOR EACH ROW
EXECUTE FUNCTION prevent_incident_delete_func();






-- Триггер автозаполнения last modified
CREATE OR REPLACE FUNCTION update_last_modified_func()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.last_modified = NOW();
    RETURN NEW;
END;
$$;
-- Создание триггера
CREATE TRIGGER trg_update_timestamp
BEFORE UPDATE ON Incidents
FOR EACH ROW
EXECUTE FUNCTION update_last_modified_func();







-- Триггер связи уязвимостей с инцидентами
CREATE OR REPLACE FUNCTION reopen_vulnerability_func()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
    vuln_status VARCHAR;
BEGIN
    IF NEW.vulnerability_id IS NOT NULL THEN
        SELECT status INTO vuln_status FROM Vulnerabilities WHERE id = NEW.vulnerability_id;


        IF vuln_status = 'Fixed' THEN
            UPDATE Vulnerabilities
            SET status = 'Reopened'
            WHERE id = NEW.vulnerability_id;

            RAISE NOTICE 'Внимание! Уязвимость ID % была переоткрыта из-за нового инцидента.', NEW.vulnerability_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$;
-- Создание триггера
CREATE TRIGGER trg_reopen_vuln
BEFORE INSERT ON Incidents
FOR EACH ROW
EXECUTE FUNCTION reopen_vulnerability_func();
