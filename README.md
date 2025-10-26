# Restaurant Menu APP (Rails API Challenge)

This repository contains a Ruby on Rails API-only application built as part of a hiring process technical challenge.
The goal is to implement a system that can **import restaurant, menu, and menu item data from a JSON file**, persist it in the database, and provide proper logging, validations, and error handling.

<img width="900" height="300" alt="Frame" src="https://github.com/user-attachments/assets/51535125-8f61-444d-8dae-a775582cae84" />

---

## 📋 Requirements Implemented

- **HTTP endpoint** (`POST /import`) that accepts a JSON file upload (`multipart/form-data`) or raw JSON in the request body.
- **Importer service** (`Importers::RestaurantMenuImporterService`) that:
  - Parses JSON data.
  - Creates or reuses restaurants, menus, and menu items.
  - Prevents duplicate items within the same restaurant by reusing existing records (case-insensitive).
  - Assigns/updates price when an existing item is reused.
  - Returns structured logs for every entity processed.
  - Summarizes results with counts of **created**, **skipped**, and **failed**.
- **Models & validations**:
  - `Restaurant` → has many `menus` and `menu_items`.
  - `Menu` → belongs to a restaurant, has many `menu_items`.
  - `MenuItem` → belongs to a menu; validates presence of `name` and `price_cents`.
- **Specs**:
  - Model specs with `shoulda-matchers`.
  - Request specs covering the `/import` endpoint with both file uploads and raw JSON.
  - Service specs testing happy path and error scenarios.
- **Robust error handling** delegated entirely to the service (controller remains skinny).

---

## 🚀 Suggested Next Steps

**Static code analysis**

Add RuboCop to enforce style conventions, improve readability, and keep code consistent across the team.

**Resource ownership**

Introduce a resource owner model (like User or Admin) to scope records, ensuring that imports and queries are tied to a specific account instead of exposing all records.

**Authentication & Authorization**
Implement user authentication (with Devise Token Auth or JWT). If multiple roles are required, add an authorization layer (like Pundit) to enforce access control.

**API response consistency**
Introduce serializers (like ActiveModel::Serializer) to standardize JSON responses and decouple API structure from models.

**Pagination**
Apply pagination (like Kaminari) to keep responses performant and client-friendly, especially when dealing with large datasets.

**Search & filtering**
Add search/filtering capabilities with Ransack or a similar tool to make API endpoints more flexible and user-friendly.

---

# Getting started

Clone and set up the project as a standard Rails API

```bash
git clone menu-app-api
cd menu-app-api
bundle install
rails db:create db:migrate
```

Running the application

```bash
rails s
```

Running the tests

```bash
bundle exec rspec
```
