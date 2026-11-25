## Introduction

## SQL Queries

##### Table Setup (DDL)

For simple setup, run the following bash command to execute clubdata.sql script.
```bash
psql -h 127.0.0.1 -p 5433 -U postgres -f clubdata.sql -d postgres -x -q
```

DDL Steps:
1. `CREATE DATABASE exercises;`
2. `CREATE SCHEMA cd;`
3. `CREATE TABLE members...;`
4. `CREATE TABLE facilities...;`
5. `CREATE TABLE bookings...;`

##### Question 1: Show all members

```sql
SELECT *
FROM cd.members
```

##### Question 2: Lorem ipsum...
```sql
SELECT blah blah
```

