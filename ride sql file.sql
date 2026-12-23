create database ride_project;
use ride_project;
select * from rides_data;

ALTER TABLE drivers 
RENAME COLUMN `ï»¿DriverID` TO DriverID;
ALTER TABLE payments 
RENAME COLUMN `ï»¿PaymentID` TO PaymentID;
ALTER TABLE users 
RENAME COLUMN `ï»¿UserID` TO UserID;
ALTER TABLE `support ticket`
RENAME COLUMN `ï»¿TicketID` TO TicketID;

select * from rides_data ;
select * from drivers;
select * from users;
select * from supportticket;
select * from payments;

-- 1. Find all users who joined in 2024 and used a referral.
SELECT * FROM users
WHERE RIGHT(JoinDate, 4) = '2024'
AND ReferralUsed = 'Yes';

-- 2. List all rides over 30 km that were paid by Wallet and completed successfully.
select * from rides_data 
where Distance_km > 30 and PaymentMethod = "wallet"
and Status = "completed";
-- 3. Get the count of rides per driver.
SELECT DriverID, COUNT(*) AS TotalRides
FROM rides_data
GROUP BY DriverID;
-- 4. Which drivers have not completed any rides in the last 60 days?
               SELECT * FROM drivers
WHERE DriverID NOT IN (
  SELECT DriverID FROM rides_data
  WHERE RideDate >= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
  AND Status = 'Completed'
);
-- 5. Find all support tickets with status ≠ 'Resolved', showing user name, ride date, and issue type.
SELECT s.TicketID, u.Name AS UserName, r.RideDate, s.IssueType, s.Status
FROM supportticket as s
JOIN users u ON s.UserID = u.UserID
JOIN rides_data r ON s.RideID = r.RideID
WHERE s.Status != 'Resolved';

-- 6. Get average fare per vehicle type.
SELECT d.VehicleType, AVG(r.Fare) AS AvgFare
FROM drivers d
JOIN rides_data r ON d.DriverID = r.DriverID
GROUP BY d.VehicleType;

-- 7. How many rides were completed for each payment method per city?
SELECT u.City, p.PaymentMethod, COUNT(*) AS CompletedRides
FROM rides_data r
JOIN users u ON r.UserID = u.UserID
JOIN payments p ON r.RideID = p.RideID
WHERE r.Status = 'COMPLETED'
GROUP BY u.City, p.PaymentMethod;

-- 8. Get average distance and duration per driver.
SELECT DriverID, AVG(Distance_Km) AS AvgDistance, AVG(Duration_Min) AS AvgDuration
FROM rides_data
GROUP BY DriverID;

-- 9. Which drivers have the highest tip-to-fare ratio on average?
SELECT DriverID, AVG(Tip / Fare) AS TipFareRatio
FROM rides_data
WHERE Fare > 0
GROUP BY DriverID
ORDER BY TipFareRatio DESC;
-- 10. Show total number of support tickets per issue type per city.
SELECT s.IssueType, u.City, COUNT(*) AS TotalTickets
FROM supportticket s
join users u on s.userid = u.userid
GROUP BY s.IssueType, u.City;
-- 11. Rank drivers within each city by total rides completed.
SELECT u.City, r.DriverID, COUNT(*) AS TotalRides,
RANK() OVER (PARTITION BY u.City ORDER BY COUNT(*) DESC) AS DriverRank
FROM rides_data r
JOIN users u ON r.UserID = u.UserID
GROUP BY u.City, r.DriverID;

-- 12. Calculate cumulative revenue per user ordered by RideDate.
SELECT UserID, RideDate, Fare,
SUM(Fare) OVER (PARTITION BY UserID ORDER BY RideDate) AS CumulativeRevenue
FROM rides_data;

-- 13. Find the last ride date for each user.
SELECT UserID, MAX(RideDate) AS LastRideDate
FROM rides_data
GROUP BY UserID;
-- 14. For each ride, show the average fare given by that user (up to that point).
SELECT UserID, RideDate, Fare,
AVG(Fare) OVER (PARTITION BY UserID ORDER BY RideDate) AS AvgFareSoFar
FROM rides_data;

-- 15. Find users who have submitted support tickets but never tipped on any ride.
SELECT DISTINCT u.UserID, u.Name
FROM users u
JOIN supportticket s ON u.UserID = s.UserID
WHERE u.UserID NOT IN (
  SELECT UserID FROM rides_data WHERE Tip > 0
);
-- 16. Use a CTE to find drivers whose monthly average rating is increasing for the past 3 months.
WITH MonthlyAvg AS (
  SELECT DriverID, DATE_FORMAT(RideDate, '%Y-%m') AS Month, AVG(Rating) AS AvgRating
  FROM rides_data
  GROUP BY DriverID, Month
)
SELECT * FROM MonthlyAvg;
-- 17. Using a subquery, return the top 3 cities by total revenue.
SELECT u.City, SUM(r.Fare) AS TotalRevenue
FROM rides_data as r
join users u on r.userid = u.userid
GROUP BY u.City
ORDER BY TotalRevenue DESC
LIMIT 3;
-- 18. For each driver, find how many rides they completed in the same city as their home city (e.g., if Driver is from Delhi and took 3 rides starting from Delhi, then show count = 3).
SELECT d.DriverID, d.City AS HomeCity, COUNT(r.RideID) AS SameCityRides
FROM drivers d
JOIN rides_data r ON d.DriverID = r.DriverID 
join users u on r.userid = u.userid
where d.city = u.city
GROUP BY d.DriverID, d.City;
-- 19. Identify the most commonly used vehicle type among drivers with more than 1000 rides.
SELECT VehicleType, COUNT(*) AS DriverCount
FROM drivers
WHERE TotalRides > 1000
GROUP BY VehicleType
ORDER BY DriverCount DESC
LIMIT 1;
-- 20. Which users have taken more than 5 rides but have no payments marked as 'Success'?
SELECT UserID, COUNT(*) AS TotalRides
FROM rides_data
WHERE UserID NOT IN (
  SELECT UserID FROM payments WHERE Status = 'Success'
)
GROUP BY UserID
HAVING COUNT(*) > 5;
-- 21. Find drivers with the highest average fare per minute (Fare / Duration) for rides over 10km.
SELECT DriverID, AVG(Fare / Duration_Min) AS AvgFarePerMin
FROM rides_data
WHERE Distance_Km > 10
AND Duration_Min > 0
GROUP BY DriverID
ORDER BY AvgFarePerMin DESC;