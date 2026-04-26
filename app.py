from flask import Flask, render_template, request, redirect, url_for
import mysql.connector
from datetime import datetime

app = Flask(__name__)

# ── DB connection ────────────────────────────────────────────
def get_db():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="dbms123",
        database="flight_db"
    )


# ── /flights ─────────────────────────────────────────────────
@app.route("/flights")
def flights():
    conn = get_db()
    cur  = conn.cursor(dictionary=True)
    cur.execute("""
        SELECT
            f.FlightID,
            f.FlightNumber,
            f.DepartureDateTime,
            f.ArrivalDateTime,
            f.AvailableSeats,
            al.AirlineName,
            orig.AirportName  AS OriginName,
            orig.AirportCode  AS OriginCode,
            dest.AirportName  AS DestinationName,
            dest.AirportCode  AS DestinationCode
        FROM Flight f
        JOIN Airline al  ON f.AirlineID              = al.AirlineID
        JOIN Airport orig ON f.OriginAirportCode      = orig.AirportCode
        JOIN Airport dest ON f.DestinationAirportCode = dest.AirportCode
        ORDER BY f.DepartureDateTime
    """)
    flights = cur.fetchall()
    cur.close(); conn.close()
    return render_template("flights.html", flights=flights)


# ── /book ─────────────────────────────────────────────────────
@app.route("/book", methods=["GET", "POST"])
def book():
    flight_id = request.args.get("flight_id") or request.form.get("flight_id")

    if request.method == "GET":
        conn = get_db()
        cur  = conn.cursor(dictionary=True)
        cur.execute("""
            SELECT f.FlightID, f.FlightNumber,
                   orig.AirportName AS OriginName,
                   dest.AirportName AS DestinationName,
                   f.DepartureDateTime, f.ArrivalDateTime,
                   al.AirlineName
            FROM Flight f
            JOIN Airline al   ON f.AirlineID              = al.AirlineID
            JOIN Airport orig ON f.OriginAirportCode      = orig.AirportCode
            JOIN Airport dest ON f.DestinationAirportCode = dest.AirportCode
            WHERE f.FlightID = %s
        """, (flight_id,))
        flight = cur.fetchone()
        cur.close(); conn.close()
        return render_template("book.html", flight=flight)

    # POST ─ run the 5-step transaction
    first_name     = request.form["first_name"]
    last_name      = request.form["last_name"]
    email          = request.form["email"]
    passport       = request.form["passport_number"]
    payment_method = request.form["payment_method"]
    amount         = request.form["amount"]
    flight_id      = request.form["flight_id"]

    conn = get_db()
    cur  = conn.cursor()
    try:
        # 1. Insert Passenger
        cur.execute(
            "INSERT INTO Passenger (FirstName, LastName, Email, PassportNumber) VALUES (%s,%s,%s,%s)",
            (first_name, last_name, email, passport)
        )
        passenger_id = cur.lastrowid

        # 2. Insert Booking (Pending)
        cur.execute(
            "INSERT INTO Booking (FlightID, PassengerID, PaymentStatus) VALUES (%s,%s,'Pending')",
            (flight_id, passenger_id)
        )
        booking_id = cur.lastrowid

        # 3. Insert Payment
        cur.execute(
            "INSERT INTO Payment (BookingID, PaymentMethod, Amount, TransactionDateTime) VALUES (%s,%s,%s,%s)",
            (booking_id, payment_method, amount, datetime.now())
        )

        # 4. Update Booking → Paid
        cur.execute(
            "UPDATE Booking SET PaymentStatus='Paid' WHERE BookingID=%s",
            (booking_id,)
        )

        # 5. Reduce AvailableSeats
        cur.execute(
            "UPDATE Flight SET AvailableSeats = AvailableSeats - 1 WHERE FlightID=%s",
            (flight_id,)
        )

        conn.commit()
    except Exception as e:
        conn.rollback()
        cur.close(); conn.close()
        return f"<h2>Error: {e}</h2><a href='/flights'>Go back</a>", 500

    cur.close(); conn.close()
    return redirect(url_for("bookings"))


# ── /bookings ────────────────────────────────────────────────
@app.route("/bookings")
def bookings():
    conn = get_db()
    cur  = conn.cursor(dictionary=True)
    cur.execute("""
        SELECT
            b.BookingID,
            b.PaymentStatus,
            p.FirstName, p.LastName, p.Email,
            f.FlightNumber,
            f.DepartureDateTime,
            f.ArrivalDateTime,
            al.AirlineName,
            orig.AirportName  AS OriginName,
            orig.AirportCode  AS OriginCode,
            dest.AirportName  AS DestinationName,
            dest.AirportCode  AS DestinationCode,
            pay.PaymentMethod,
            pay.Amount,
            pay.TransactionDateTime
        FROM Booking b
        JOIN Passenger p  ON b.PassengerID             = p.PassengerID
        JOIN Flight f     ON b.FlightID                = f.FlightID
        JOIN Airline al   ON f.AirlineID               = al.AirlineID
        JOIN Airport orig ON f.OriginAirportCode        = orig.AirportCode
        JOIN Airport dest ON f.DestinationAirportCode   = dest.AirportCode
        JOIN Payment pay  ON b.BookingID               = pay.BookingID
        ORDER BY b.BookingID DESC
    """)
    bookings = cur.fetchall()
    cur.close(); conn.close()
    return render_template("bookings.html", bookings=bookings)


# ── root redirect ─────────────────────────────────────────────
@app.route("/")
def index():
    return redirect(url_for("flights"))


if __name__ == "__main__":
    app.run(debug=True)
