-- connect to the exercises database
\connect exercises

-- create members table
CREATE TABLE IF NOT EXISTS cd.members (
	memid INTEGER NOT NULL,
	surname VARCHAR(200) NOT NULL,
	firstname VARCHAR(200) NOT NULL,
	address VARCHAR(300) NOT NULL,
	zipcode INTEGER NOT NULL,
	telephone VARCHAR(20) NOT NULL,
	recommendedby INTEGER,
	joindate TIMESTAMP NOT NULL,
	CONSTRAINT members_pk PRIMARY KEY (memid)
)

-- add self-referencing foreign key to cd.members
-- NOTE: this can be included in the create table command
-- NOTE: included separately for practice purposes
ALTER TABLE cd.members
ADD CONSTRAINT members_recommendedby_fk
FOREIGN KEY (recommendedby)
REFERENCES cd.members(memid)
ON DELETE SET NULL;

-- create facilities table
-- NOTE: facilities created before bookings for fk creation
CREATE TABLE IF NOT EXISTS cd.facilities (
	facid INTEGER NOT NULL,
	"name" VARCHAR(100) NOT NULL,
	member_cost NUMERIC NOT NULL,
	guest_cost NUMERIC NOT NULL,
	inital_outlay NUMERIC NOT NULL,
	monthly_maintenance NUMERIC NOT NULL,
	CONSTRAINT facilities_pk PRIMARY KEY (facid)
);

-- create bookings table
CREATE TABLE IF NOT EXISTS cd.bookings (
	bookid INTEGER NOT NULL,
	facid INTEGER NOT NULL,
	memid INTEGER NOT NULL,
	"starttime" TIMESTAMP NOT NULL,
	slots INTEGER NOT NULL,
	CONSTRAINT bookings_pk PRIMARY KEY (bookid),
	CONSTRAINT bookings_memid_fk
		FOREIGN KEY (memid)
		REFERENCES cd.members(memid),
	CONSTRAINT bookings_facid_fk
		FOREIGN KEY (facid)
		REFERENCES cd.facilities(facid)
);
