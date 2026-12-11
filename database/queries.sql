-- RailConnect | example SQL queries for MySQL 8.0+
USE railconnect;

-- 1. Find active trains that stop at both selected stations.
-- Change the station codes to search another route.
SELECT t.train_number, t.train_name
FROM trains t
JOIN train_stops origin_stop ON origin_stop.train_id = t.train_id
JOIN stations origin_station ON origin_station.station_id = origin_stop.station_id
JOIN train_stops destination_stop ON destination_stop.train_id = t.train_id
JOIN stations destination_station ON destination_station.station_id = destination_stop.station_id
WHERE origin_station.station_code = 'MAS'
  AND destination_station.station_code = 'SBC'
  AND origin_stop.stop_number < destination_stop.stop_number
  AND t.is_active = TRUE;

-- 2. Display the ordered timetable for a train.
SELECT t.train_number, t.train_name, ts.stop_number,
       s.station_code, s.station_name,
       ts.arrival_time, ts.departure_time, ts.day_offset
FROM trains t
JOIN train_stops ts ON ts.train_id = t.train_id
JOIN stations s ON s.station_id = ts.station_id
WHERE t.train_number = '12609'
ORDER BY ts.stop_number;

-- 3. Retrieve a booking using its PNR.
SELECT b.pnr, t.train_number, t.train_name, b.journey_date,
       fs.station_name AS from_station,
       ts.station_name AS to_station,
       b.booking_status, b.total_fare
FROM bookings b
JOIN trains t ON t.train_id = b.train_id
JOIN stations fs ON fs.station_id = b.from_station_id
JOIN stations ts ON ts.station_id = b.to_station_id
WHERE b.pnr = 'ENTER_PNR';

-- 4. Count confirmed, waitlisted, and cancelled passengers by train and date.
SELECT t.train_number, t.train_name, b.journey_date,
       bp.passenger_status, COUNT(*) AS passenger_count
FROM bookings b
JOIN trains t ON t.train_id = b.train_id
JOIN booking_passengers bp ON bp.booking_id = b.booking_id
GROUP BY t.train_number, t.train_name, b.journey_date, bp.passenger_status
ORDER BY b.journey_date, t.train_number, bp.passenger_status;

-- 5. Seat inventory for a train on a particular journey date.
-- This query counts seats assigned to confirmed passengers on that date.
SELECT t.train_number, c.coach_code,
       COUNT(s.seat_id) AS total_seats,
       COUNT(DISTINCT CASE
         WHEN b.booking_status = 'CONFIRMED'
          AND bp.passenger_status = 'CONFIRMED'
          AND b.journey_date = '2026-12-20'
         THEN bp.seat_id
       END) AS allocated_seats,
       COUNT(s.seat_id) - COUNT(DISTINCT CASE
         WHEN b.booking_status = 'CONFIRMED'
          AND bp.passenger_status = 'CONFIRMED'
          AND b.journey_date = '2026-12-20'
         THEN bp.seat_id
       END) AS unallocated_seats
FROM trains t
JOIN coaches c ON c.train_id = t.train_id
JOIN seats s ON s.coach_id = c.coach_id
LEFT JOIN booking_passengers bp ON bp.seat_id = s.seat_id
LEFT JOIN bookings b ON b.booking_id = bp.booking_id
WHERE t.train_number = '12609'
GROUP BY t.train_number, c.coach_code;

-- 6. Successful payment totals by train and journey date.
SELECT t.train_number, t.train_name, b.journey_date,
       SUM(p.amount) AS collected_amount
FROM payments p
JOIN bookings b ON b.booking_id = p.booking_id
JOIN trains t ON t.train_id = b.train_id
WHERE p.payment_status = 'SUCCESS'
GROUP BY t.train_number, t.train_name, b.journey_date
ORDER BY b.journey_date, collected_amount DESC;

-- 7. Refund summary.
SELECT c.refund_status, COUNT(*) AS cancellation_count,
       SUM(c.refund_amount) AS refund_total
FROM cancellations c
GROUP BY c.refund_status;

-- 8. Monthly successful collection.
SELECT DATE_FORMAT(p.paid_at, '%Y-%m') AS payment_month,
       SUM(p.amount) AS monthly_revenue
FROM payments p
WHERE p.payment_status = 'SUCCESS'
  AND p.paid_at IS NOT NULL
GROUP BY DATE_FORMAT(p.paid_at, '%Y-%m')
ORDER BY payment_month;
