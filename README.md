# RailConnect — Railway Reservation Database

RailConnect is a SQL-focused railway reservation database project. It models the core information needed to manage railway stations, train routes, schedules, coaches, seats, passengers, bookings, payments, cancellations, and reservation revenue.

## Project goals

- Organize train and station information.
- Represent a train's ordered route and stop timings.
- Store coach and seat inventory.
- Maintain passenger and booking records.
- Track payment and cancellation information.
- Support SQL queries for seat availability, booking status, and revenue analysis.

## Database platform

The SQL scripts in this repository target **MySQL 8.0+**.

## Repository layout

```text
Rail-Connect-/
├── database/
│   ├── schema.sql       # Tables, keys, constraints, and indexes
│   ├── sample_data.sql  # Small dataset for local practice
│   └── queries.sql      # Reservation and reporting queries
└── README.md
```

## Run the database scripts

1. Install MySQL 8.0 or later and start the MySQL server.
2. Open MySQL Workbench or a MySQL command-line client.
3. Run the scripts in this order:

```sql
SOURCE database/schema.sql;
SOURCE database/sample_data.sql;
SOURCE database/queries.sql;
```

Run the commands from the repository root, or use the equivalent full paths in your SQL client.

## Core entities

| Entity | Purpose |
|---|---|
| Stations | Station codes, names, and locations |
| Trains | Train identity and service information |
| Train stops | Ordered station stops and scheduled timings |
| Coaches | Coach inventory associated with a train |
| Seats | Seat and berth details within a coach |
| Passengers | Passenger contact information |
| Bookings | Journey, route, PNR, and booking status |
| Booking passengers | Passenger-level reservation and seat allocation |
| Payments | Payment reference, amount, and payment status |
| Cancellations | Cancellation and refund records |

## Example reporting tasks

- List trains between two stations.
- Display the ordered stops for a train.
- Find seats already allocated for a train on a journey date.
- Retrieve booking details using a PNR.
- Summarize confirmed, waitlisted, and cancelled passengers.
- Calculate booking and refund totals for a date range.
- Compare revenue across trains or journey dates.

## Design notes

- Primary keys identify each record.
- Foreign keys connect related railway entities.
- Unique constraints protect identifiers such as station codes, train numbers, and PNRs.
- Indexes support common route, journey-date, and booking lookups.
- Seat availability must be evaluated for a specific train and journey date; a seat is not globally unavailable just because it was used on another date.

## Scope and limitations

This is an educational relational-database project. The scripts provide a database model and example SQL workflows; they do not represent a live railway booking service or connect to a railway operator.

## Author

**Karthikeyan K**

[GitHub repository](https://github.com/karthikeyank98547-bit/Rail-Connect-)
