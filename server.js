const express = require('express');
const mysql = require('mysql2');
const app = express();

app.use(express.json());

// Налаштування підключення до MySQL
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: '1234', npm init - y
    database: 'bus_station'
});

db.connect(err => {
    if (err) {
        console.error('Помилка підключення:', err);
        return;
    }
    console.log('Successfully connected to DB bus_station');
});

// GET: Отримати всі маршрути
app.get('/api/routes', (req, res) => {
    db.query('SELECT * FROM routes', (err, results) => {
        if (err) return res.status(500).send(err);
        res.json(results);
    });
});

// POST: Додати новий квиток (активує SQL тригер)
app.post('/api/tickets', (req, res) => {
    const { trip_id, passenger_name, seat_number, price } = req.body;
    const sql = 'INSERT INTO tickets (trip_id, passenger_name, seat_number, price) VALUES (?, ?, ?, ?)';

    db.query(sql, [trip_id, passenger_name, seat_number, price], (err, result) => {
        if (err) return res.status(400).json({ error: err.message });
        res.status(201).json({ message: 'Квиток успішно продано', id: result.insertId });
    });
});

// GET: Отримати кількість квитків через SQL функцію
app.get('/api/trips/:id/count', (req, res) => {
    db.query('SELECT get_total_tickets(?) AS total', [req.params.id], (err, results) => {
        if (err) return res.status(500).send(err);
        res.json(results[0]);
    });
});

const PORT = 3000;
app.listen(PORT, () => {
    console.log('Server is running on http://localhost:${PORT}');
});