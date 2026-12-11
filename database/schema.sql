-- RailConnect | MySQL 8.0+
-- Railway reservation relational schema.
-- Run this file before sample_data.sql and queries.sql.

CREATE DATABASE IF NOT EXISTS railconnect
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE railconnect;

CREATE TABLE IF NOT EXISTS stations (
  station_id INT AUTO_INCREMENT PRIMARY KEY,
  station_code VARCHAR(8) NOT NULL UNIQUE,
  station_name VARCHAR(120) NOT NULL,
  city VARCHAR(100) NOT NULL,
  state_name VARCHAR(100),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS trains (
  train_id INT AUTO_INCREMENT PRIMARY KEY,
  train_number VARCHAR(12) NOT NULL UNIQUE,
  train_name VARCHAR(150) NOT NULL,
  train_type VARCHAR(40) NOT NULL DEFAULT 'EXPRESS',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS train_stops (
  train_stop_id INT AUTO_INCREMENT PRIMARY KEY,
  train_id INT NOT NULL,
  station_id INT NOT NULL,
  stop_number SMALLINT NOT NULL,
  arrival_time TIME NULL,
  departure_time TIME NULL,
  day_offset TINYINT UNSIGNED NOT NULL DEFAULT 0,
  UNIQUE KEY uq_train_stop_order (train_id, stop_number),
  UNIQUE KEY uq_train_station (train_id, station_id),
  KEY idx_stop_station (station_id, train_id),
  CONSTRAINT fk_train_stops_train
    FOREIGN KEY (train_id) REFERENCES trains(train_id)
    ON DELETE CASCADE,
  CONSTRAINT fk_train_stops_station
    FOREIGN KEY (station_id) REFERENCES stations(station_id)
    ON DELETE RESTRICT,
  CONSTRAINT chk_stop_number CHECK (stop_number > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS coaches (
  coach_id INT AUTO_INCREMENT PRIMARY KEY,
  train_id INT NOT NULL,
  coach_code VARCHAR(10) NOT NULL,
  class_code VARCHAR(20) NOT NULL,
  total_seats SMALLINT UNSIGNED NOT NULL,
  UNIQUE KEY uq_train_coach (train_id, coach_code),
  CONSTRAINT fk_coaches_train
    FOREIGN KEY (train_id) REFERENCES trains(train_id)
    ON DELETE CASCADE,
  CONSTRAINT chk_coach_seats CHECK (total_seats > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS seats (
  seat_id INT AUTO_INCREMENT PRIMARY KEY,
  coach_id INT NOT NULL,
  seat_number VARCHAR(10) NOT NULL,
  berth_type VARCHAR(20) NOT NULL DEFAULT 'SEAT',
  UNIQUE KEY uq_coach_seat (coach_id, seat_number),
  CONSTRAINT fk_seats_coach
    FOREIGN KEY (coach_id) REFERENCES coaches(coach_id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS passengers (
  passenger_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(190),
  phone VARCHAR(25),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_passenger_email (email)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bookings (
  booking_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  pnr VARCHAR(12) NOT NULL UNIQUE,
  train_id INT NOT NULL,
  booked_by_passenger_id INT NOT NULL,
  from_station_id INT NOT NULL,
  to_station_id INT NOT NULL,
  journey_date DATE NOT NULL,
  booking_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  booking_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
  total_fare DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  KEY idx_booking_train_date (train_id, journey_date, booking_status),
  KEY idx_booking_route (from_station_id, to_station_id, journey_date),
  CONSTRAINT fk_bookings_train
    FOREIGN KEY (train_id) REFERENCES trains(train_id),
  CONSTRAINT fk_bookings_booker
    FOREIGN KEY (booked_by_passenger_id) REFERENCES passengers(passenger_id),
  CONSTRAINT fk_bookings_from_station
    FOREIGN KEY (from_station_id) REFERENCES stations(station_id),
  CONSTRAINT fk_bookings_to_station
    FOREIGN KEY (to_station_id) REFERENCES stations(station_id),
  CONSTRAINT chk_booking_status
    CHECK (booking_status IN ('PENDING','CONFIRMED','PARTIALLY_CANCELLED','CANCELLED')),
  CONSTRAINT chk_booking_fare CHECK (total_fare >= 0),
  CONSTRAINT chk_booking_route CHECK (from_station_id <> to_station_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS booking_passengers (
  booking_passenger_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  booking_id BIGINT NOT NULL,
  passenger_id INT NOT NULL,
  seat_id INT NULL,
  passenger_fare DECIMAL(10,2) NOT NULL,
  passenger_status VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',
  UNIQUE KEY uq_booking_passenger (booking_id, passenger_id),
  KEY idx_booking_seat (seat_id, passenger_status),
  CONSTRAINT fk_booking_passengers_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
    ON DELETE CASCADE,
  CONSTRAINT fk_booking_passengers_passenger
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
  CONSTRAINT fk_booking_passengers_seat
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id),
  CONSTRAINT chk_passenger_fare CHECK (passenger_fare >= 0),
  CONSTRAINT chk_passenger_status
    CHECK (passenger_status IN ('CONFIRMED','WAITLISTED','CANCELLED'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
  payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  booking_id BIGINT NOT NULL,
  payment_reference VARCHAR(80) NOT NULL UNIQUE,
  amount DECIMAL(10,2) NOT NULL,
  payment_method VARCHAR(30) NOT NULL,
  payment_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
  paid_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_payment_booking_status (booking_id, payment_status),
  CONSTRAINT fk_payments_booking
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
  CONSTRAINT chk_payment_amount CHECK (amount >= 0),
  CONSTRAINT chk_payment_status
    CHECK (payment_status IN ('PENDING','SUCCESS','FAILED','REFUNDED'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cancellations (
  cancellation_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  booking_passenger_id BIGINT NOT NULL UNIQUE,
  cancellation_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  reason VARCHAR(255),
  refund_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
  CONSTRAINT fk_cancellations_booking_passenger
    FOREIGN KEY (booking_passenger_id)
    REFERENCES booking_passengers(booking_passenger_id),
  CONSTRAINT chk_refund_amount CHECK (refund_amount >= 0),
  CONSTRAINT chk_refund_status
    CHECK (refund_status IN ('PENDING','PROCESSED','REJECTED'))
) ENGINE=InnoDB;
