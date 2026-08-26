# Project 7: Database ERD

**Kuvaka Business Hub | Master Project Portfolio**  
*Created by Fadzai*

---

## 1. Overview
The database architecture for **KuvakaHub** is designed to support robust user authentication, merchant post/order management, dynamic categorization via many-to-many junction tables, and persistent multi-turn conversational AI sessions.

---

## 2. Table Specifications & Relationships

```
┌──────────┐            1:N             ┌──────────┐
│  USERS   ├───────────────────────────►│  POSTS   │
└────┬─────┘                            └────┬─────┘
     │                                       │
 1:N │                                   M:N │ (via POST_CATEGORIES)
     ▼                                       ▼
┌──────────────┐                        ┌──────────────┐
│CONVERSATIONS │                        │  CATEGORIES  │
└────┬─────────┘                        └──────────────┘
     │ 1:N
     ▼
┌──────────────┐
│   MESSAGES   │
└──────────────┘
```

### Table Breakdown:
1. **`users` (Primary Resource):**
   - Stores authentication credentials, bcrypt password hashes, contact details, and user role (`USER`, `MERCHANT`, `ADMIN`).
   - Primary Key: `id` (UUID).
2. **`posts` (Main Marketplace & Orders Resource):**
   - Contains item title, content description, price, status (`DRAFT`, `PUBLISHED`, `ARCHIVED`), and timestamp metadata.
   - Primary Key: `id` (UUID), Foreign Key: `user_id` $\rightarrow$ `users(id)` with `ON DELETE CASCADE`.
3. **`categories` (Lookup Taxonomy):**
   - Standard taxonomy categories (e.g. `Agriculture`, `Groceries`, `Logistics`, `Artisans`).
   - Primary Key: `id` (UUID).
4. **`post_categories` (Junction Table for M:N):**
   - Bridges many-to-many relationships between `posts` and `categories`.
   - Composite Primary Key: `(post_id, category_id)`.
5. **`conversations` (AI Chat Session Parent):**
   - Maintains chat threads linked to a user.
   - Primary Key: `id` (UUID), Foreign Key: `user_id` $\rightarrow$ `users(id)`.
6. **`messages` (AI Message Exchanges):**
   - Individual turns containing `role` (`user`, `assistant`, `system`), `content`, and token metrics.
   - Primary Key: `id` (UUID), Foreign Key: `conversation_id` $\rightarrow$ `conversations(id)`.

---

## 3. Deliverables Checklist
- [x] `database-erd.png` (High-resolution visual diagram)
- [x] `database-schema.sql` (PostgreSQL DDL script)
- [x] `README.md` with schema documentation
