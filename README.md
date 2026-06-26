# QuickByte

QuickByte is a full-stack food delivery management system built for a Database Information Systems project. It models the main workflows of a delivery platform: customer ordering, restaurant order management, delivery partner assignment, admin monitoring, analytics, notifications, and concurrency-safe transaction handling.

The project is intentionally database-heavy. It includes MySQL schema scripts, seeded demo data, stored procedures, analytical SQL queries, and transaction scenarios that demonstrate row-level locking, rollback paths, and race-condition prevention.

## Features

- Role-based authentication for customers, restaurant owners, delivery partners, and admins
- Customer flow for browsing restaurants, viewing menus, cart checkout, payments, order tracking, ratings, and notifications
- Restaurant owner flow for restaurant profile management, menu management, order status updates, reviews, and dashboard stats
- Delivery partner flow for availability, accepting ready orders, updating delivery status, earnings, reviews, and notifications
- Admin dashboard for users, restaurants, orders, commissions, notifications, analytics, and transaction demos
- MySQL-backed transaction logic using `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SELECT ... FOR UPDATE`, and `SERIALIZABLE`
- Analytical SQL endpoints for revenue, customer behavior, delivery partner performance, menu insights, and rating analysis
- Seeded test data so the app can be demoed immediately after database setup

## Tech Stack

| Layer | Tools |
| --- | --- |
| Frontend | React, Vite, React Router, Axios, Framer Motion, React Hot Toast |
| Backend | Node.js, Express, MySQL2, JWT, bcryptjs, Express Validator |
| Database | MySQL, SQL triggers, stored procedures, indexes, transaction locks |
| Testing/Demos | Node scripts, MySQL transaction scripts, concurrency report |

## Project Structure

```text
.
|-- frontend/                 # React + Vite frontend
|   `-- src/
|       |-- pages/            # Customer, restaurant, delivery, admin, auth screens
|       |-- context/          # Auth and cart contexts
|       `-- api/              # Axios API client
|-- routes/                   # Express route modules
|-- middleware/               # JWT auth and role middleware
|-- db/                       # Database connection and transaction walkthrough
|-- utils/                    # Notification helper
|-- quickbyte_setup.sql       # Full MySQL reset, schema, triggers, and seed data
|-- quickbyte_schema.sql      # Schema/reference SQL
|-- database_procedures.sql   # Stored procedures for transaction workflows
|-- analytics_queries.sql     # SQL used by analytics endpoints
|-- transactions.sql          # Transaction examples mapped to app workflows
|-- CONCURRENCY_REPORT.md     # Explanation of concurrency handling
`-- server.js                 # Express API entry point
```

## Prerequisites

- Node.js 18 or newer
- npm
- MySQL Server
- MySQL Workbench or MySQL CLI

## Environment Variables

Create a `.env` file in the project root using `.env.example` as the template:

```env
PORT=5000
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=quickbyte
JWT_SECRET=replace_with_a_long_random_secret
```

## Database Setup

The recommended setup file is `quickbyte_setup.sql`. It drops and recreates the `quickbyte` database, creates all tables, adds demo records, and installs triggers.

Using MySQL Workbench:

1. Open `quickbyte_setup.sql`.
2. Run the whole script.
3. Confirm the `quickbyte` database exists.

Using the MySQL CLI:

```bash
mysql -u root -p < quickbyte_setup.sql
```

## Run Locally

Install backend dependencies:

```bash
npm install
```

Install frontend dependencies:

```bash
cd frontend
npm install
cd ..
```

Start the backend API:

```bash
npm run dev
```

Start the frontend in a second terminal:

```bash
cd frontend
npm run dev
```

Open the Vite URL shown in the terminal, usually:

```text
http://localhost:5173
```

The frontend calls the backend at:

```text
http://localhost:5000/api
```

## Demo Accounts

When using `quickbyte_setup.sql`, all seeded accounts use this password:

```text
password123
```

| Role | Mobile/Auth ID |
| --- | --- |
| Admin | `9999999999` |
| Customer | `8888888888` |
| Restaurant Owner | `7777777777` |
| Delivery Partner | `6666666666` |

## Main API Areas

| Route Group | Purpose |
| --- | --- |
| `/api/auth` | Register, login, and token validation |
| `/api/customer` | Restaurants, menus, orders, payments, ratings, profile, notifications |
| `/api/restaurant` | Restaurant profile, menu, orders, reviews, stats |
| `/api/delivery` | Availability, order acceptance, current delivery, history, earnings |
| `/api/admin` | Users, restaurants, orders, commissions, dashboard stats, notifications |
| `/api/analytics` | SQL analytics for ratings, revenue, orders, customers, and delivery partners |

## Database and Transaction Work

This project highlights transaction safety in realistic food delivery workflows:

- Order placement locks customer and menu item rows before stock is reduced.
- Customer cancellation and restaurant status updates lock the same order row before changing status.
- Payment processing locks the order row and checks existing payment records to prevent duplicate payment.
- Delivery partner assignment uses row locks and `SERIALIZABLE` isolation to prevent double booking.
- Menu item updates use transactional locking so stock/price edits do not clash with active checkout.

Useful SQL files:

- `quickbyte_setup.sql` - complete database setup with demo data and triggers
- `quickbyte_schema.sql` - schema-focused SQL with table and index definitions
- `database_procedures.sql` - stored procedures for core transaction flows
- `analytics_queries.sql` - analytical queries exposed through `/api/analytics`
- `transactions.sql` - transaction examples connected to app endpoints
- `db/transactions.sql` - two-session walkthrough for manual concurrency demos
- `CONCURRENCY_REPORT.md` - written explanation of implemented transaction protections

## Helpful Scripts

```bash
npm start
```

Runs the backend with Node.

```bash
npm run dev
```

Runs the backend with Nodemon.

```bash
node test_db.js
```

Checks whether the backend can connect to MySQL.

```bash
node test_concurrent.js
```

Runs a concurrency scenario against the local API and database.

```bash
cd frontend
npm run build
```

Builds the frontend for production.

## GitHub Notes

Do not commit:

- `.env`
- `node_modules/`
- `frontend/node_modules/`
- local logs or generated build folders

The included `.gitignore` already excludes these.
