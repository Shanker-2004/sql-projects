-- STEP 1: Create database if not exists
IF DB_ID('TransportDB') IS NULL
    CREATE DATABASE TransportDB;
GO

USE TransportDB;
GO

-- STEP 2: Drop tables in correct order due to FK
IF OBJECT_ID('trips', 'U') IS NOT NULL DROP TABLE trips;
IF OBJECT_ID('stations', 'U') IS NOT NULL DROP TABLE stations;
IF OBJECT_ID('users', 'U') IS NOT NULL DROP TABLE users;
GO

-- STEP 3: Create tables
CREATE TABLE users (
    user_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100),
    age INT,
    user_type VARCHAR(20),
    city VARCHAR(50)
);

CREATE TABLE stations (
    station_id VARCHAR(10) PRIMARY KEY,
    station_name VARCHAR(50),
    city VARCHAR(50)
);

CREATE TABLE trips (
    trip_id VARCHAR(10) PRIMARY KEY,
    user_id VARCHAR(10),
    station_from VARCHAR(50),
    station_to VARCHAR(50),
    trip_date DATE,
    time_slot VARCHAR(20),
    fare INT,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
GO

-- STEP 4: Enable BULK INSERT
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure 'Ad Hoc Distributed Queries', 1;
RECONFIGURE;
GO

-- STEP 5: BULK INSERT data from CSV files (edit paths as needed)
BULK INSERT users
FROM 'C:\\Users\\Kinja\\Downloads\\users.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);

BULK INSERT stations
FROM 'C:\\Users\\Kinja\\Downloads\\stations.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);

BULK INSERT trips
FROM 'C:\\Users\\Kinja\\Downloads\\trips.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

-- STEP 6: DATA VERIFICATION
SELECT COUNT(*) AS total_users FROM users;
SELECT COUNT(*) AS total_stations FROM stations;
SELECT COUNT(*) AS total_trips FROM trips;

-- STEP 7: ANALYTICS QUERIES

-- Total trips per user
SELECT user_id, COUNT(*) AS trip_count
FROM trips
GROUP BY user_id;

-- Most used start station
SELECT station_from, COUNT(*) AS usage_count
FROM trips
GROUP BY station_from
ORDER BY usage_count DESC;

-- Total users per city
SELECT city, COUNT(*) AS users_in_city
FROM users
GROUP BY city;

-- Fare collection per time slot
SELECT time_slot, SUM(fare) AS total_fare
FROM trips
GROUP BY time_slot;

-- Top 5 users by total fare
SELECT t.user_id, u.name, SUM(t.fare) AS total_spent
FROM trips t
JOIN users u ON t.user_id = u.user_id
GROUP BY t.user_id, u.name
ORDER BY total_spent DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;
