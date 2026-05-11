-- Створення бази даних
CREATE DATABASE IF NOT EXISTS bus_station;
USE bus_station;

-- Лабораторна 1 & 3: Структура таблиць
CREATE TABLE IF NOT EXISTS routes (
    route_id INT PRIMARY KEY AUTO_INCREMENT,
    route_name VARCHAR(100) NOT NULL,
    distance_km INT NOT NULL
);

CREATE TABLE IF NOT EXISTS buses (
    bus_id INT PRIMARY KEY AUTO_INCREMENT,
    license_plate VARCHAR(20) UNIQUE NOT NULL,
    model VARCHAR(50) NOT NULL,
    capacity INT NOT NULL
);

CREATE TABLE IF NOT EXISTS drivers (
    driver_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    experience_years INT
);

CREATE TABLE IF NOT EXISTS trips (
    trip_id INT PRIMARY KEY AUTO_INCREMENT,
    route_id INT,
    bus_id INT,
    departure_time DATETIME NOT NULL,
    arrival_time DATETIME NOT NULL,
    FOREIGN KEY (route_id) REFERENCES routes(route_id),
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id)
);

CREATE TABLE IF NOT EXISTS tickets (
    ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    trip_id INT,
    passenger_name VARCHAR(100) NOT NULL,
    seat_number INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (trip_id) REFERENCES trips(trip_id)
);

-- Лабораторна 4 & 6: Індекси для оптимізації
CREATE INDEX idx_trips_route ON trips(route_id);
CREATE INDEX idx_tickets_trip ON tickets(trip_id);
CREATE INDEX idx_tickets_passenger ON tickets(passenger_name);

-- Лабораторна 5: Бізнес-правила (Тригер та Функція)
DELIMITER //

-- Перевірка, чи не зайняте місце перед продажем квитка
CREATE TRIGGER check_seat_availability
BEFORE INSERT ON tickets
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM tickets WHERE trip_id = NEW.trip_id AND seat_number = NEW.seat_number) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Це місце вже зайняте!';
    END IF;
END; //

-- Функція підрахунку квитків на рейс
CREATE FUNCTION get_total_tickets(p_trip_id INT) 
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE t_count INT;
    SELECT COUNT(*) INTO t_count FROM tickets WHERE trip_id = p_trip_id;
    RETURN t_count;
END; //

DELIMITER ;

-- Тестові дані (Лабораторна 2)
INSERT INTO routes (route_name, distance_km) VALUES ('Львів - Київ', 540), ('Львів - Варшава', 390);
INSERT INTO buses (license_plate, model, capacity) VALUES ('BC1111AA', 'Mercedes', 50);
INSERT INTO drivers (first_name, last_name, experience_years) VALUES ('Василь', 'Бичик', 5);