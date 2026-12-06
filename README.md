<img width="552" height="552" alt="image" src="https://github.com/user-attachments/assets/a7eb37a1-84d2-4d42-b78d-9b4b4129379f" /># Event Registration & Ticketing System (EventTicketingDB)

A normalized (3NF) relational database in **SQL Server (T-SQL)** for managing live events, venues, ticket tiers, attendee registrations and payments. Built for the Database Systems course at DUET, Karachi.

## The problem
Managing events manually leads to overbooked tickets, mismatched attendee data and delayed revenue tracking. This database enforces integrity with constraints, validates ticket stock in a stored procedure, and provides ready-made reports for organizers.

## Database design
![ER Diagram](er_diagram.png)
Six core tables with primary keys, foreign keys and CHECK/UNIQUE constraints:

| Table | Purpose |
|---|---|
| `Venues` | Venue details and maximum capacity |
| `Events` | Events hosted at a venue, with date, time and status |
| `Tickets` | Ticket tiers per event (VIP, General, Student, etc.) with price and quantity |
| `Attendees` | Attendee profiles |
| `Registrations` | An attendee's booking of a ticket tier |
| `Payments` | One payment record per registration |

**Relationships:** Venues → Events (1:N), Events → Tickets (1:N), Attendees → Registrations (1:N), Tickets → Registrations (1:N), Registrations → Payments (1:1).

The schema is normalized to **1NF, 2NF and 3NF** to avoid redundancy and update anomalies.

## Key features
- **Data integrity:** CHECK constraints (positive capacity, non-negative prices, valid statuses and payment methods), UNIQUE email, and foreign keys with defined delete behavior.
- **View `vw_EventSalesSummary`:** reusable multi-table summary of tickets sold and revenue per event.
- **Stored procedure `sp_BookTicket`:** checks remaining stock, inserts the registration, calculates the bill and records the payment inside a transaction with rollback on error.
- **11 analytical queries:** upcoming events, revenue per event, ticket inventory, booking history, revenue by payment method, top spenders, venue capacity by city, high-revenue events, price statistics by category, pending/refunded follow-ups, and events with no confirmed sales.

## How to run
1. Open **SQL Server Management Studio (SSMS)** or Azure Data Studio.
2. Open `EventTicketingDB.sql` and execute it. It creates the database, tables, sample data, the view and the stored procedure.
3. Note: the script appears to reset an existing `EventTicketingDB` database, so do not run it against one you want to keep.
4. Test the booking procedure:
   ```sql
   EXEC sp_BookTicket @p_attendee_id = 1, @p_ticket_id = 1, @p_quantity = 2, @p_payment_method = 'Credit Card';
   SELECT * FROM vw_EventSalesSummary;
   ```

## Repository contents
- `EventTicketingDB.sql`: schema, sample data, view, stored procedure
- `Docs/`: project report (PDF) and presentation (PPTX)

## Known limitations and possible improvements
- `sp_BookTicket` checks stock before the transaction begins without locking, so two simultaneous bookings could oversell a ticket tier. Fix: perform the check inside the transaction with `UPDLOCK`/`HOLDLOCK` hints.
- The new registration ID is read with `MAX(registration_id)`; `SCOPE_IDENTITY()` is safer under concurrent use.
- Error handling could use `TRY...CATCH` with `THROW` instead of checking `@@ERROR`.
- Possible additions: indexes on frequently joined columns, a trigger to update ticket status, and a front-end application.

## Team (Group 14, Section A3)
- Abdul Ahad Siddiqui (25F-DS-130)
- Khetrai Malhi (25F-DS-127)
- Hyder (25F-DS-119)
- Zulqarnain (25F-DS-117)
- Abbas (25F-DS-138)

**Instructor:** Engr. Seema Bughio


