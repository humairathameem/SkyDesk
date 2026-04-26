# SkyDesk — Flight Reservation System

## Project Structure

```
flight_project/
├── app.py                  ← Flask backend (all routes)
├── schema.sql              ← MySQL DB schema + seed data
├── requirements.txt        ← Python dependencies
└── templates/
    ├── flights.html        ← Page 1: Browse & select flights
    ├── book.html           ← Page 2: Passenger + Payment form
    └── bookings.html       ← Page 3: All bookings (full JOIN)
```

## Setup & Run

### 1. Install Python dependencies
```bash
pip install flask mysql-connector-python
```

### 2. Set up MySQL database
Log into MySQL and run the schema file:
```bash
mysql -u root -p < schema.sql
```
Or manually:
```sql
source /path/to/schema.sql
```

### 3. Configure DB password
Open `app.py` and update the password in `get_db()`:
```python
password="yourpassword",   # ← change this to your MySQL root password
```

### 4. Run the Flask app
```bash
python app.py
```

### 5. Open in browser
- **Flights page:**   http://127.0.0.1:5000/flights
- **Bookings page:**  http://127.0.0.1:5000/bookings
- Root `/` auto-redirects to `/flights`

## Demo Flow

1. **`/flights`** — See all 5 seeded flights with airline, route, and seat count. Click **Book →** on any row.
2. **`/book?flight_id=N`** — Fill in passenger details and payment. Submit runs the full 5-step transaction (INSERT Passenger → INSERT Booking (Pending) → INSERT Payment → UPDATE Booking (Paid) → UPDATE Flight seats).
3. **`/bookings`** — See every booking with a full JOIN across all 6 tables: Airline, Airport, Flight, Passenger, Booking, Payment.

## Tables Covered

| Table     | Used in              |
|-----------|----------------------|
| Airline   | /flights, /bookings  |
| Airport   | /flights, /bookings  |
| Flight    | /flights, /book, /bookings |
| Passenger | /book (INSERT), /bookings |
| Booking   | /book (INSERT+UPDATE), /bookings |
| Payment   | /book (INSERT), /bookings |
