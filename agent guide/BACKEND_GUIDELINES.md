# Ceygo Backend Engineering Guidelines
This document serves as the comprehensive source of truth for developing the backend of the Ceygo project. It outlines the core architecture, coding practices, guidelines for AI agents, and a detailed specification of the database architecture.

---

## 1. General Guidelines

### 1.1 Architecture & Tech Stack
- **Runtime Environment:** Node.js
- **Web Framework:** Express.js 
- **Database & Auth:** Supabase (PostgreSQL)
- **Environment Management:** `dotenv` for `.env` integration.

### 1.2 Structure & Modularity
Currently, the backend lives primarily in a monolithic `index.js`. As the project scales to incorporate the Partner Dashboard, shift towards an MVC or modular architecture:
```
Ceygo-backend/
├── src/
│   ├── routes/         # Express router definitions
│   ├── controllers/    # Business logic for endpoints
│   ├── middlewares/    # Custom middlewares (e.g., auth guards)
│   └── config/         # Supabase client instantiation
├── index.js            # Entry point
└── schema.sql          # Source of truth for Postgres Schema
```

### 1.3 Coding Standards
- **Routing:** Follow standard RESTful practices (e.g., `GET /api/tours`, `POST /api/tours`, `PUT /api/tours/:id`).
- **Error Handling:** All endpoints must be wrapped in `try/catch` blocks. Return consistent JSON formats for errors (`{ error: "message" }`) and successes (`{ message: "...", data: [...] }`).
- **Status Codes:** Use appropriate HTTP status codes: `200` (OK), `201` (Created), `400` (Bad Request), `401` (Unauthorized), `404` (Not Found), `500` (Internal Server Error).

---

## 2. Agent Guidelines
*Instructions for Antigravity or any AI coding assistants working on the Ceygo backend.*

1. **Context Awareness:** Always inspect `schema.sql` and `index.js` before making database or endpoint changes. Keep `schema.sql` updated as the single source of truth for schema definitions.
2. **Supabase Client Usage:** Use the standard Supabase JavaScript client (`@supabase/supabase-js`) for all database transactions instead of writing raw SQL queries.
3. **Authentication Context:** If an endpoint requires the user to be authenticated, ensure a middleware verifies the JWT token sent from the Ceygo frontend before processing the request.
4. **Resiliency:** Never leave trailing log statements that expose sensitive PI or environmental variables. Ensure all external requests have adequate timeouts or error fallbacks.
5. **No Harmful Overwrites:** When adding new routes, append them to existing structures rather than overwriting core configurations in Express unless explicitly requested.

---

## 3. Database Guidelines

### 3.1 Principles
- **Supabase PostgreSQL:** The primary data store is a PostgreSQL instance managed by Supabase.
- **Row Level Security (RLS):** All tables must enable RLS by default. Ensure adequate policies are in place so users can only access their own data.
- **Triggers & Functions:** Use PostgreSQL native functions and triggers for data synchronization (e.g., pulling Auth data into the `public.users` table automatically).

### 3.2 Migrations & Schema Changes
Do not make adjustments directly in the Supabase UI blindly.
1. Write the `CREATE TABLE` and `ALTER TABLE` commands in `schema.sql`.
2. Apply changes to the live DB.
3. Commit `schema.sql` into version control.

---

## 4. Database Table Structures

Below is the definitive schema layout for Ceygo, accounting for the existing platform and the **Partner Dashboard** features (Services, Orders, Inbox, Earnings).

### Core Tables

#### `public.users`
Automatically populated when an account is created via Supabase Auth.
- `id` (UUID, Primary Key, Foreign Key to `auth.users`)
- `full_name` (Text)
- `email` (Text)
- `role` (Text, ENUM: `'Partner' | 'Traveler'`)
- `created_at` (Timestampz, default `now()`)

#### `public.tours`
The original standalone entity representing standard platform tours.
- `id` (UUID, Primary Key, default `uuid_generate_v4()`)
- `title` (Text)
- `description` (Text)
- `price` (Numeric)
- `created_at` (Timestampz, default `now()`)

---

### Partner Features Expansion Tables

#### `public.services` (My Services / Gigs)
Services offered by partners on the platform.
- `id` (UUID, Primary Key)
- `partner_id` (UUID, Foreign Key to `users.id`)
- `title` (Text, Title of the service/gig)
- `description` (Text)
- `price` (Numeric)
- `status` (Text, ENUM: `'Active' | 'Paused' | 'Draft'`)
- `created_at` (Timestampz)
- `updated_at` (Timestampz)

#### `public.orders` (Active Orders)
When a traveler purchases a service.
- `id` (UUID, Primary Key)
- `service_id` (UUID, Foreign Key to `services.id`)
- `traveler_id` (UUID, Foreign Key to `users.id`)
- `partner_id` (UUID, Foreign Key to `users.id`)
- `status` (Text, ENUM: `'Pending' | 'Confirmed' | 'In Progress' | 'Completed' | 'Cancelled'`)
- `total_price` (Numeric)
- `due_date` (Timestampz)
- `created_at` (Timestampz)

#### `public.messages` (Inbox)
For communication between Partners and Travelers.
- `id` (UUID, Primary Key)
- `order_id` (UUID, Foreign Key to `orders.id` - Optional, links to a specific order)
- `sender_id` (UUID, Foreign Key to `users.id`)
- `receiver_id` (UUID, Foreign Key to `users.id`)
- `content` (Text)
- `is_read` (Boolean, default `false`)
- `created_at` (Timestampz)

#### `public.earnings` (Earnings Dashboard)
Financial logs for Partner payout tracking.
- `id` (UUID, Primary Key)
- `partner_id` (UUID, Foreign Key to `users.id`)
- `order_id` (UUID, Foreign Key to `orders.id`)
- `amount` (Numeric, The net earning after platform fees)
- `status` (Text, ENUM: `'Pending' | 'Cleared' | 'Withdrawn'`)
- `cleared_at` (Timestampz, nullable)
- `created_at` (Timestampz)
