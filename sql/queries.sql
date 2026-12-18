-- MODIFYING DATA
-- Question 1: Insert some data into a table
INSERT INTO cd.facilities (
    facid, name, membercost, guestcost,
    initialoutlay, monthlymaintenance
)
VALUES
    (9, 'Spa', 20, 30, 100000, 800);

-- Question 2: Insert calculated data into a table
INSERT INTO cd.facilities (
    facid, name, membercost, guestcost,
    initialoutlay, monthlymaintenance
)
VALUES
    (
        (
            SELECT
                MAX(facid) + 1
            FROM
                cd.facilities
        ),
        'Spa',
        20,
        30,
        100000,
        800
    );

-- Question 3: Update some existing data
UPDATE
    cd.facilities
SET
    initialoutlay = 10000
WHERE
    name = 'Tennis Court 2';

-- Question 4: Update a row based on the contents of another row
WITH
    target AS (
        SELECT
            membercost * 1.1 as new_membercost,
            guestcost * 1.1 as new_groupcost
        FROM
            cd.facilities
        WHERE
            facid = 0
    )
UPDATE
    cd.facilities
SET
    membercost = target.new_membercost,
    guestcost = target.new_groupcost
    FROM
  target
WHERE
    facid = 1;

-- Question 5: Delete all bookings
TRUNCATE TABLE cd.bookings;

-- Question 6: Delete a member from the cd.members table
DELETE FROM
    cd.members
WHERE
    memid = 37;

-- BASICS
-- Question 7:
SELECT
    facid,
    name,
    membercost,
    monthlymaintenance
FROM
    cd.facilities
WHERE
    membercost > 0
  AND membercost < monthlymaintenance / 50;

-- Question 8: Basic string searches
SELECT
    *
FROM
    cd.facilities
WHERE
    name LIKE '%Tennis%';

-- Question 9: Matching against multiple possible values
SELECT
    *
FROM
    cd.facilities f
WHERE
    facid IN (1, 5);

-- Question 10: Working with dates
SELECT
    memid, surname, firstname, joindate
FROM
    cd.members
WHERE
    joindate >= '2012-09-01';

-- Question 11: Combining results from multiple queries
SELECT
    surname
FROM
    cd.members
UNION
SELECT
    name AS surname
FROM
    cd.facilities;

-- JOINS
-- Question 12: Retrieve the start times of members' bookings
SELECT
    b.starttime
FROM
    cd.bookings b
        INNER JOIN cd.members m ON b.memid = m.memid
WHERE
    m.firstname = 'David'
  AND m.surname = 'Farrell';

-- Question 13: Work out the start times of bookings for tennis courts
select
    b.starttime AS start,
    f.name
from
    cd.bookings b
        LEFT JOIN cd.facilities f ON b.facid = f.facid
WHERE b.starttime >= '2012-09-21'
  AND b.starttime < '2012-09-22'
  AND f.name LIKE 'Tennis%'
ORDER BY
    b.starttime;

-- Question 14: Produce a list of all members, along with their recommender
SELECT m.firstname AS memfname,
       m.surname AS memsname,
       r.firstname AS recfname,
       r.surname AS recsname
FROM cd.members m
         LEFT JOIN cd.members r
                   ON m.recommendedby = r.memid
ORDER BY m.surname, m.firstname;

-- Question 15: Produce a list of all members who have recommended another member
WITH
    recommenders AS (
        SELECT
            DISTINCT recommendedby AS memid
        FROM
            cd.members
    )
SELECT
    firstname,
    surname
FROM
    cd.members m
        INNER JOIN recommenders r ON m.memid = r.memid
ORDER BY
    surname,
    firstname;

-- Question 16: Produce a list of all members, along with their recommender, using no joins.
SELECT
    DISTINCT m.firstname || ' ' || m.surname AS member,
             (
                 SELECT
                     r.firstname || ' ' || r.surname
                 FROM
                     cd.members r
                 WHERE
                     r.memid = m.recommendedby
             ) AS recommender
FROM
    cd.members m
ORDER BY
    member;

-- AGGREGATION
-- Question 17: Count the number of recommendations each member makes.
SELECT
    recommendedby,
    count(*)
FROM
    cd.members
WHERE
    recommendedby IS NOT NULL
GROUP BY
    recommendedby
ORDER BY
    recommendedby;

-- Question 18: List the total slots booked per facility
SELECT
    facid,
    SUM(slots) AS "Total Slots"
FROM
    cd.bookings
GROUP BY
    facid
ORDER BY
    facid;

-- Question 19: List the total slots booked per facility in a given month
SELECT
    facid,
    SUM(slots) AS "Total Slots"
FROM
    cd.bookings
WHERE
    starttime >= '2012-09-01'
  AND starttime < '2012-10-01'
GROUP BY
    facid
ORDER BY
    "Total Slots";

-- Question 20: List the total slots booked per facility per month
SELECT
    facid,
    EXTRACT(
            MONTH
            FROM
            starttime
    ):: int AS month,
  SUM(slots) AS "Total Slots"
FROM
    cd.bookings
WHERE
    starttime >= '2012-01-01'
  AND starttime < '2013-01-01'
GROUP BY
    facid,
    month
ORDER BY
    facid,
    month;

-- Question 21: Find the count of members who have made at least one booking
SELECT
    COUNT(DISTINCT memid)
FROM
    cd.bookings;

-- Question 22: List each member's first booking after September 1st 2012
SELECT
    m.surname,
    m.firstname,
    m.memid,
    MIN(b.starttime) AS firstbooking
FROM
    cd.members m
        INNER JOIN cd.bookings b ON m.memid = b.memid
WHERE
    b.starttime >= '2012-09-01'
GROUP BY
    m.memid,
    m.firstname,
    m.surname
ORDER BY
    m.memid;

-- Question 23: Produce a list of member names, with each row containing the total member count
SELECT
    COUNT(*) OVER() AS count,
  firstname,
  surname
FROM
    cd.members
ORDER BY
    joindate;

-- Question 24: Produce a numbered list of members
SELECT
    ROW_NUMBER() OVER(
    ORDER BY
      joindate
  ) as row_number,
    firstname,
    surname
FROM
    cd.members
ORDER BY
    joindate;

-- Question 25: Output the facility id that has the highest number of slots booked, again
WITH
    ranked_facilities AS (
        SELECT
            facid,
            SUM(slots) AS total_slots,
            RANK() OVER (
        ORDER BY
          SUM(slots) DESC
      ) AS rank
        FROM
            cd.bookings
        GROUP BY
            facid
    )
SELECT
    facid,
    total_slots
FROM
    ranked_facilities
WHERE
    rank = 1;

-- STRING
-- Question 26: Format the names of members
SELECT
    CONCAT(surname, ', ', firstname)
FROM
    cd.members;

-- Question 27: Find telephone numbers with parentheses
SELECT
    memid,
    telephone
FROM
    cd.members
WHERE
    telephone LIKE '%(%'
   OR telephone LIKE '%)%'

-- Question 28: Count the number of members whose surname starts with each letter of the alphabet
SELECT
    SUBSTRING(surname, 1, 1) AS letter,
    COUNT(*)
FROM
    cd.members
GROUP BY
    letter
ORDER BY
    letter;
