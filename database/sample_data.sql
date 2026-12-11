-- RailConnect | sample records for MySQL 8.0+
USE railconnect;

INSERT INTO stations (station_code, station_name, city, state_name) VALUES
('MAS', 'Chennai Central', 'Chennai', 'Tamil Nadu'),
('KPD', 'Katpadi Junction', 'Vellore', 'Tamil Nadu'),
('SBC', 'KSR Bengaluru City', 'Bengaluru', 'Karnataka')
ON DUPLICATE KEY UPDATE station_name = VALUES(station_name);

INSERT INTO trains (train_number, train_name, train_type) VALUES
('12609', 'Chennai Express Demo', 'EXPRESS'),
('12675', 'Kovai Express Demo', 'INTERCITY')
ON DUPLICATE KEY UPDATE train_name = VALUES(train_name);

INSERT INTO train_stops
  (train_id, station_id, stop_number, arrival_time, departure_time, day_offset)
SELECT t.train_id, s.station_id, x.stop_number, x.arrival_time, x.departure_time, x.day_offset
FROM (
  SELECT '12609' AS train_number, 'MAS' AS station_code, 1 AS stop_number, NULL AS arrival_time, '18:00:00' AS departure_time, 0 AS day_offset
  UNION ALL SELECT '12609', 'KPD', 2, '20:05:00', '20:10:00', 0
  UNION ALL SELECT '12609', 'SBC', 3, '23:30:00', NULL, 0
  UNION ALL SELECT '12675', 'MAS', 1, NULL, '07:15:00', 0
  UNION ALL SELECT '12675', 'KPD', 2, '09:20:00', '09:25:00', 0
) AS x
JOIN trains t ON t.train_number = x.train_number
JOIN stations s ON s.station_code = x.station_code
ON DUPLICATE KEY UPDATE
  arrival_time = VALUES(arrival_time),
  departure_time = VALUES(departure_time),
  day_offset = VALUES(day_offset);

-- The demo coach has 12 sample seats; total_seats matches the inserted seat records.
INSERT INTO coaches (train_id, coach_code, class_code, total_seats)
SELECT train_id, 'S1', 'SLEEPER', 12 FROM trains WHERE train_number = '12609'
ON DUPLICATE KEY UPDATE total_seats = VALUES(total_seats);

INSERT INTO seats (coach_id, seat_number, berth_type)
SELECT c.coach_id, CONCAT('S', LPAD(n.seat_no, 2, '0')),
       CASE MOD(n.seat_no, 3)
         WHEN 1 THEN 'LOWER'
         WHEN 2 THEN 'MIDDLE'
         ELSE 'UPPER'
       END
FROM coaches c
JOIN (
  SELECT 1 AS seat_no UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
  UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
  UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
) n
WHERE c.coach_code = 'S1'
  AND NOT EXISTS (
    SELECT 1 FROM seats s
    WHERE s.coach_id = c.coach_id
      AND s.seat_number = CONCAT('S', LPAD(n.seat_no, 2, '0'))
  );

INSERT INTO passengers (full_name, email, phone)
SELECT 'Aarav Kumar', 'aarav.demo@example.com', '9000000001'
WHERE NOT EXISTS (SELECT 1 FROM passengers WHERE email = 'aarav.demo@example.com');

INSERT INTO passengers (full_name, email, phone)
SELECT 'Meera Ravi', 'meera.demo@example.com', '9000000002'
WHERE NOT EXISTS (SELECT 1 FROM passengers WHERE email = 'meera.demo@example.com');

INSERT INTO passengers (full_name, email, phone)
SELECT 'Ishaan Das', 'ishaan.demo@example.com', '9000000003'
WHERE NOT EXISTS (SELECT 1 FROM passengers WHERE email = 'ishaan.demo@example.com');

-- One confirmed sample booking so the reservation and revenue queries return data.
INSERT INTO bookings
  (pnr, train_id, booked_by_passenger_id, from_station_id, to_station_id,
   journey_date, booking_status, total_fare)
SELECT 'RC10000001', t.train_id, p.passenger_id, origin.station_id,
       destination.station_id, '2026-12-20', 'CONFIRMED', 850.00
FROM trains t
JOIN passengers p ON p.email = 'aarav.demo@example.com'
JOIN stations origin ON origin.station_code = 'MAS'
JOIN stations destination ON destination.station_code = 'SBC'
WHERE t.train_number = '12609'
ON DUPLICATE KEY UPDATE total_fare = VALUES(total_fare);

INSERT INTO booking_passengers
  (booking_id, passenger_id, seat_id, passenger_fare, passenger_status)
SELECT b.booking_id, p.passenger_id, s.seat_id, 850.00, 'CONFIRMED'
FROM bookings b
JOIN passengers p ON p.email = 'aarav.demo@example.com'
JOIN coaches c ON c.train_id = b.train_id AND c.coach_code = 'S1'
JOIN seats s ON s.coach_id = c.coach_id AND s.seat_number = 'S01'
WHERE b.pnr = 'RC10000001'
ON DUPLICATE KEY UPDATE seat_id = VALUES(seat_id);

INSERT INTO payments
  (booking_id, payment_reference, amount, payment_method, payment_status, paid_at)
SELECT b.booking_id, 'PAY-RC10000001', 850.00, 'UPI', 'SUCCESS', '2026-12-11 10:00:00'
FROM bookings b
WHERE b.pnr = 'RC10000001'
ON DUPLICATE KEY UPDATE amount = VALUES(amount), payment_status = VALUES(payment_status);
