-- Таблица камер
CREATE TABLE Cameras (
    id SERIAL PRIMARY KEY,
    model VARCHAR(100),
    location VARCHAR(255),
    ip_address VARCHAR(45),
    status VARCHAR(50)
);

-- Таблица сотрудников
CREATE TABLE Employees (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255),
    position VARCHAR(100)
);

-- Таблица записей
CREATE TABLE Recordings (
    id SERIAL PRIMARY KEY,
    camera_id INTEGER,
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    file_path VARCHAR(500),
    size BIGINT,
    FOREIGN KEY (camera_id) REFERENCES Cameras(id)
);

-- Таблица инцидентов
CREATE TABLE Incidents (
    id SERIAL PRIMARY KEY,
    description TEXT,
    type VARCHAR(100),
    threat_level VARCHAR(20),
    recording_id INTEGER,
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    FOREIGN KEY (recording_id) REFERENCES Recordings(id)
);

-- Таблица уязвимостей
CREATE TABLE Vulnerabilities (
    id SERIAL PRIMARY KEY,
    description TEXT,
    threat_level VARCHAR(20),
    camera_id INTEGER,
    detection_time TIMESTAMP,
    status VARCHAR(50),
    FOREIGN KEY (camera_id) REFERENCES Cameras(id)
);

-- Таблица мер
CREATE TABLE Countermeasures (
    id SERIAL PRIMARY KEY,
    description TEXT,
    incident_id INTEGER,
    employee_id INTEGER,
    fix_date DATE,
    status VARCHAR(50),
    FOREIGN KEY (incident_id) REFERENCES Incidents(id),
    FOREIGN KEY (employee_id) REFERENCES Employees(id)
);
