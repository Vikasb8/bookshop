# Contributing

Contributions that improve the learning experience are welcome. Examples
include clearer exercise instructions, additional beginner exercises,
database corrections, or more complete SQLite setup instructions.

## Before submitting a change

- Keep new examples compatible with SQLite.
- Avoid using syntax that SQLite 3.31 or older does not support.
- Keep exercise checkpoints accurate by checking the actual database.
- When adding a question, include its expected result and difficulty level.
- Keep worked answers in `solutions.sql`.
- Do not add real customer or financial data.

## Local verification

Rebuild a temporary database and confirm that the documentation counts still
match:

```sh
sqlite3 test.db < setup.sql
sqlite3 -header -column test.db "SELECT COUNT(*) FROM orders;"
sqlite3 -header -column test.db < solutions.sql
```

Remove the temporary database after testing.
