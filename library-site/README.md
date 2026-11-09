# Кітапхана — regional library information system

Working web application for the coursework **"Creating a database for a library with a territorial
structure"** (Databases and SQL). It uses the six tables from the coursework
(`branch, book, inventory, reader, loan, book_return`) plus one extra table, `app_user`, for logins.

**Stack:** Python + Flask, **SQLite** database (a single file, `instance/library.db`), edited in **PyCharm**.
**Login:** every account signs in with its **IIN** (ЖСН, the 12-digit individual identification number) and a password.

Interface languages: **Kazakh (default) / English** (KK | EN switch in the header).

## Run it

### In PyCharm
1. **File → Open** and choose the `library-site` folder (the one that contains `run.py`).
2. PyCharm offers to create a virtual environment from `requirements.txt` - accept it
   (or: *Settings → Project → Python Interpreter → Add Interpreter → Virtualenv*, then open the
   terminal in PyCharm and run `pip install -r requirements.txt`).
3. Right-click `run.py` → **Run 'run'**. Open <http://127.0.0.1:5000>.
4. Tests: right-click the `tests` folder → **Run 'pytest in tests'** (PyCharm may ask to select pytest as the test runner).
5. To look inside the database: PyCharm **Database** panel → **+ → Data Source → SQLite** → pick `instance/library.db`.

### From a terminal
Requires Python 3.9+.

```bash
pip install -r requirements.txt     # just Flask (pytest is only for the tests)
python run.py                       # http://127.0.0.1:5000
```

The first start creates `instance/library.db` and fills it with demo data.
To reset the data at any time: `python seed.py`.  To run the tests: `python -m pytest -q`.

> **Upgrading an older copy?** The accounts table now has an `iin` column. Delete `instance/library.db`
> (or run `python seed.py`) so the database is created again with the new structure.

## Demo accounts

Log in with the **IIN** and password. The IINs are **made up for this project** (they pass the IIN checksum but do not belong to real people).

| Role | IIN (login) | Password |
|---|---|---|
| Administrator | `800115300012` | `Admin2026!` |
| Librarian (all branches) | `820302300022` | `Library2026!` |
| Branch staff (Central) | `850614300034` | `Staff2026!` |
| Branch staff (Saryarka) | `870921400043` | `Staff2026!` |
| Branch staff (Almaty) | `890128400056` | `Staff2026!` |
| Reader (Aidana) | `050407600060` | `Reader2026!` |
| Readers (Nurlan / Madina / Erlan) | `030811500077` / `070219600082` / `001125500095` | `Reader2026!` |

Anyone can also register as a reader on `/register` with their own IIN. The IIN must be exactly 12 digits (spaces are ignored).
Set `LIBRARY_STRICT_IIN=1` to also enforce the real IIN rules: valid birth date, century/sex digit and the official mod-11 check digit (see `library/iin.py`).
Set `LIBRARY_DEMO=0` to hide the demo logins on the login page.

## What it does

* **Public:** catalogue with search (Cyrillic, case-insensitive), genre / branch / availability filters, sorting,
  book page showing which branch has a free copy (coursework query 5), branch pages, "About" page with the ER diagram
  and the live table structure.
* **Reader:** own loans with due dates and overdue warnings, history, edit profile, change password.
* **Branch staff:** limited to their own branch: issue / return books, stock, readers.
* **Librarian:** all branches + add / edit / delete books and readers, transfer copies between branches.
* **Administrator:** analytics dashboard, user accounts (create, disable, reset password), branch management,
  the coursework SQL queries (5, 7, 10 + extras) running on live data with the SQL shown, CSV export, database backup.

## How it maps to the coursework

* Stock: `inventory.quantity` = copies on the shelf. Issuing a book and returning it each run as **one transaction**
  (coursework query 11); `CHECK (quantity >= 0)`, `UNIQUE (book_id, branch_id)` and `ON DELETE RESTRICT` are in the schema.
* Business rules: loan period 14 days, max 5 active loans per reader, no duplicate active loan of one title.
* Requirement 13 (access control): four roles, enforced on the server for every page.
* Requirement 14 (backup): admin → Branches → "Download backup".

## Security built in

Login by IIN (12 digits, validated server-side, shown masked on the profile page) · salted password hashes (never plain text) · CSRF token on every POST · all SQL uses bound parameters (no SQL injection) ·
HttpOnly / SameSite session cookie, new session on login · login lock after 5 failures · open-redirect protection ·
Content-Security-Policy and other security headers · roles checked server-side.
For a real deployment also set `LIBRARY_SECRET_KEY`, `LIBRARY_HTTPS=1`, `LIBRARY_DEMO=0` and serve with gunicorn/waitress behind HTTPS.

## About the data

Books are **real titles, authors and first-publication years** (Kazakh classics, world classics, AI / database textbooks).
The branch districts are real districts, but branch phone numbers, the 30 readers and the loan history are
**generated demo records**, not real people. All of it is editable in the site.

## Project layout

```
run.py, seed.py            start the site / recreate demo data
database/schema.sql        SQLite schema (used by the site)
database/schema_mysql.sql  same design for MySQL 8.0 (as in the coursework; not run here)
library/
  __init__.py              app factory, security headers
  db.py  auth.py           DB helpers + transactions · login, roles, CSRF
  services.py              business rules (issue / return / stock / transfer)
  views/                   public, auth, account, staff, admin pages
  templates/ static/       HTML (Jinja) · CSS, JS, fonts
  iin.py                   IIN validation (checksum) and masking
  translations.py         Kazakh / English text
tests/test_app.py          63 automated tests
```
