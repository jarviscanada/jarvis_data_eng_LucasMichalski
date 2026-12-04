## Introduction

This project demonstrates the use of PostgreSQL to manage, manipulate, and analyze data within a relational database. The database represents a recreational club and contains information about its members, facilities, bookings, and member recommendations. The project explores how SQL can be used to address common business requirements, such as managing facility costs, retrieving booking information, tracking member activity, and analyzing facility usage.

The intended users include club administrators, data analysts, and developers who require access to operational data and insights. The project uses PostgreSQL as the relational database management system, Docker to containerize the database instance, Linux and Bash for environment management, IntelliJ IDEA for development, and Git and GitHub for version control. The SQL exercises demonstrate data manipulation, filtering, joins, aggregation, subqueries, common table expressions, window functions, and string manipulation.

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

### Modifying Data

##### Question 1: Insert some data into a table

```sql
INSERT INTO cd.facilities (
    facid, name, membercost, guestcost,
    initialoutlay, monthlymaintenance
)
VALUES
    (9, 'Spa', 20, 30, 100000, 800);
```

##### Question 2: Insert calculated data into a table

```sql
INSERT INTO cd.facilities (
    facid, name, membercost, guestcost,
    initialoutlay, monthlymaintenance
)
VALUES (
    (SELECT MAX(facid) + 1 FROM cd.facilities),
    'Spa',
    20,
    30,
    100000,
    800
);
```

##### Question 3: Update some existing data

```sql
UPDATE cd.facilities
SET initialoutlay = 10000
WHERE name = 'Tennis Court 2';
```

##### Question 4: Update a row based on the contents of another row

```sql
WITH target AS (
    SELECT
        membercost * 1.1 AS new_membercost,
        guestcost * 1.1 AS new_guestcost
    FROM cd.facilities
    WHERE facid = 0
)
UPDATE cd.facilities
SET membercost = target.new_membercost,
    guestcost = target.new_guestcost
FROM target
WHERE facid = 1;
```

##### Question 5: Delete all bookings

```sql
TRUNCATE TABLE cd.bookings;
```

##### Question 6: Delete a member from the cd.members table

```sql
DELETE FROM cd.members
WHERE memid = 37;
```

### Basics

##### Question 7: Control which rows are retrieved - part 2

```sql
SELECT
    facid,
    name,
    membercost,
    monthlymaintenance
FROM cd.facilities
WHERE membercost > 0
    AND membercost < monthlymaintenance / 50;
```

##### Question 8: Basic string searches

```sql
SELECT *
FROM cd.facilities
WHERE name LIKE '%Tennis%';
```

##### Question 9: Matching against multiple possible values

```sql
SELECT *
FROM cd.facilities f
WHERE facid IN (1, 5);
```

##### Question 10: Working with dates

```sql
SELECT
    memid,
    surname,
    firstname,
    joindate
FROM cd.members
WHERE joindate >= '2012-09-01';
```

##### Question 11: Combining results from multiple queries

```sql
SELECT surname
FROM cd.members
UNION
SELECT name AS surname
FROM cd.facilities;
```

### Joins

##### Question 12: Retrieve the start times of members' bookings

```sql
SELECT b.starttime
FROM cd.bookings b
    INNER JOIN cd.members m ON b.memid = m.memid
WHERE m.firstname = 'David'
    AND m.surname = 'Farrell';
```

##### Question 13: Work out the start times of bookings for tennis courts

```sql
SELECT
    b.starttime AS start,
    f.name
FROM cd.bookings b
    LEFT JOIN cd.facilities f ON b.facid = f.facid
WHERE b.starttime >= '2012-09-21'
    AND b.starttime < '2012-09-22'
    AND f.name LIKE 'Tennis%'
ORDER BY b.starttime;
```

##### Question 14: Produce a list of all members, along with their recommender

```sql
SELECT
    m.firstname AS memfname,
    m.surname AS memsname,
    r.firstname AS recfname,
    r.surname AS recsname
FROM cd.members m
    LEFT JOIN cd.members r ON m.recommendedby = r.memid
ORDER BY m.surname, m.firstname;
```

##### Question 15: Produce a list of all members who have recommended another member

```sql
WITH recommenders AS (
    SELECT DISTINCT recommendedby AS memid
    FROM cd.members
)
SELECT
    firstname,
    surname
FROM cd.members m
    INNER JOIN recommenders r ON m.memid = r.memid
ORDER BY surname, firstname;
```

##### Question 16: Produce a list of all members, along with their recommender, using no joins

```sql
SELECT DISTINCT
    m.firstname || ' ' || m.surname AS member,
    (
        SELECT r.firstname || ' ' || r.surname
        FROM cd.members r
        WHERE r.memid = m.recommendedby
    ) AS recommender
FROM cd.members m
ORDER BY member;
```

### Aggregation

##### Question 17: Count the number of recommendations each member makes

```sql
SELECT
    recommendedby,
    COUNT(*)
FROM cd.members
WHERE recommendedby IS NOT NULL
GROUP BY recommendedby
ORDER BY recommendedby;
```

##### Question 18: List the total slots booked per facility

```sql
SELECT
    facid,
    SUM(slots) AS "Total Slots"
FROM cd.bookings
GROUP BY facid
ORDER BY facid;
```

##### Question 19: List the total slots booked per facility in a given month

```sql
SELECT
    facid,
    SUM(slots) AS "Total Slots"
FROM cd.bookings
WHERE starttime >= '2012-09-01'
    AND starttime < '2012-10-01'
GROUP BY facid
ORDER BY "Total Slots";
```

##### Question 20: List the total slots booked per facility per month

```sql
SELECT
    facid,
    EXTRACT(MONTH FROM starttime)::int AS month,
    SUM(slots) AS "Total Slots"
FROM cd.bookings
WHERE starttime >= '2012-01-01'
    AND starttime < '2013-01-01'
GROUP BY facid, month
ORDER BY facid, month;
```

##### Question 21: Find the count of members who have made at least one booking

```sql
SELECT COUNT(DISTINCT memid)
FROM cd.bookings;
```

##### Question 22: List each member's first booking after September 1st 2012

```sql
SELECT
    m.surname,
    m.firstname,
    m.memid,
    MIN(b.starttime) AS firstbooking
FROM cd.members m
    INNER JOIN cd.bookings b ON m.memid = b.memid
WHERE b.starttime >= '2012-09-01'
GROUP BY m.memid, m.firstname, m.surname
ORDER BY m.memid;
```

##### Question 23: Produce a list of member names, with each row containing the total member count

```sql
SELECT
    COUNT(*) OVER () AS count,
    firstname,
    surname
FROM cd.members
ORDER BY joindate;
```

##### Question 24: Produce a numbered list of members

```sql
SELECT
    ROW_NUMBER() OVER (ORDER BY joindate) AS row_number,
    firstname,
    surname
FROM cd.members
ORDER BY joindate;
```

##### Question 25: Output the facility id that has the highest number of slots booked, again

```sql
WITH ranked_facilities AS (
    SELECT
        facid,
        SUM(slots) AS total_slots,
        RANK() OVER (ORDER BY SUM(slots) DESC) AS rank
    FROM cd.bookings
    GROUP BY facid
)
SELECT
    facid,
    total_slots
FROM ranked_facilities
WHERE rank = 1;
```

### String Manipulation

##### Question 26: Format the names of members

```sql
SELECT CONCAT(surname, ', ', firstname)
FROM cd.members;
```

##### Question 27: Find telephone numbers with parentheses

```sql
SELECT
    memid,
    telephone
FROM cd.members
WHERE telephone LIKE '%(%'
    OR telephone LIKE '%)%';
```

##### Question 28: Count the number of members whose surname starts with each letter of the alphabet

```sql
SELECT
    SUBSTRING(surname, 1, 1) AS letter,
    COUNT(*)
FROM cd.members
GROUP BY letter
ORDER BY letter;
```
