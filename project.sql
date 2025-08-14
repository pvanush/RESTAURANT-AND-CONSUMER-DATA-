create database PROJECT;
USE PROJECT;

create table data_dictionary(
tablesdata varchar(40),
field varchar(50),
description varchar(70)
);
desc data_dictionary;

create table consumer_prefrence(
consumer_id varchar(20),
Preferred_Cuisine varchar(50)
);
desc consumer_prefrence;

CREATE TABLE consumers (
    Consumer_ID VARCHAR(20) PRIMARY KEY,
    City VARCHAR(100),
    State VARCHAR(100),
    Country VARCHAR(100),
    Latitude DECIMAL(9,6),
    Longitude DECIMAL(9,6),
    Smoker VARCHAR(10),
    Drink_Level VARCHAR(20),
    Transportation_Method VARCHAR(20),
    Marital_Status VARCHAR(20),
    Children VARCHAR(20),
    Age INT,
    Occupation VARCHAR(50),
    Budget VARCHAR(20)
);
desc consumers;

CREATE TABLE ratings (
    Consumer_ID VARCHAR(20),
    Restaurant_ID INT,
    Overall_Rating INT CHECK (Overall_Rating BETWEEN 0 AND 2),
    Food_Rating INT CHECK (Food_Rating BETWEEN 0 AND 2),
    Service_Rating INT CHECK (Service_Rating BETWEEN 0 AND 2),
    PRIMARY KEY (Consumer_ID, Restaurant_ID)
);
desc ratings;

CREATE TABLE restaurant_cuisines (
    Restaurant_ID INT,
    Cuisine VARCHAR(50),
    PRIMARY KEY (Restaurant_ID, Cuisine)
);
desc restaurant_cuisines;


CREATE TABLE restaurants (
    Restaurant_ID INT PRIMARY KEY,
    Name VARCHAR(100),
    City VARCHAR(100),
    State VARCHAR(100),
    Country VARCHAR(100),
    Zip_Code VARCHAR(20),
    Latitude DECIMAL(9,6),
    Longitude DECIMAL(9,6),
    Alcohol_Service VARCHAR(50),
    Smoking_Allowed VARCHAR(50),
    Price VARCHAR(20),
    Franchise VARCHAR(10),
    Area VARCHAR(50),
    Parking VARCHAR(50)
);
desc restaurants;
-----------------------------------------------------------------------------------------------------------------------------------------
-- using the Where clause 
-- 1. Consumers in Cuernavac
SELECT *
FROM consumers
WHERE City = 'Cuernavaca';

--  2. Students Who Are Smoker
SELECT Consumer_ID, Age, Occupation
FROM consumers
WHERE Occupation = 'Student' AND Smoker = 'Yes'; 

-- 3. Restaurants Serving Wine & Beer with Medium Price
SELECT Name, City, Alcohol_Service, Price
FROM restaurants
WHERE Alcohol_Service = 'Wine & Beer' AND Price = 'Medium';

-- 4.Franchise Restaurant
SELECT Name, City
FROM restaurants
WHERE Franchise = 'Yes';

-- 5. Highly Satisfactory Ratings (Overall_Rating = 2)
SELECT Consumer_ID, Restaurant_ID, Overall_Rating
FROM ratings
WHERE Overall_Rating = 2;

--------------------------------------------------------------------------------------------------------------------------------------------------
-- JOINS WITH SUB QUERY

-- 1. Restaurants with Overall Rating of 2
SELECT r.Name, r.City
FROM restaurants r
WHERE r.Restaurant_ID IN (
    SELECT Restaurant_ID
    FROM ratings
    WHERE Overall_Rating = 2
);



-- 2. Consumers Who Rated Restaurants in San Luis Potosi
SELECT DISTINCT c.Consumer_ID, c.Age
FROM consumers c
JOIN ratings r ON c.Consumer_ID = r.Consumer_ID
JOIN restaurants res ON r.Restaurant_ID = res.Restaurant_ID
WHERE res.City = 'San Luis Potosi';



-- 3. Mexican Restaurants Rated by Consumer 'U1001'SELECT DISTINCT R.Name
SELECT DISTINCT res.Name
FROM ratings r
JOIN restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
JOIN restaurants res ON r.Restaurant_ID = res.Restaurant_ID
WHERE rc.Cuisine = 'Mexican'
  AND r.Consumer_ID = 'U1001';



-- 4. Consumers Who Prefer American Cuisine and Have Medium Budget
SELECT DISTINCT c.*
FROM consumers c
JOIN consumer_prefrence cc ON c.Consumer_ID = cc.Consumer_ID
WHERE cc.Preferred_Cuisine = 'American'
  AND c.Budget = 'Medium';





-- 5. Restaurants with Below-Average Food Rating
SELECT res.Name, res.City
FROM restaurants res
JOIN ratings r ON res.Restaurant_ID = r.Restaurant_ID
WHERE r.Food_Rating < (
    SELECT AVG(Food_Rating)
    FROM ratings
);



-- 6. Consumers Who Rated Restaurants but NOT Italian Cuisine
SELECT DISTINCT c.Consumer_ID, c.Age, c.Occupation
FROM consumers c
JOIN ratings r ON c.Consumer_ID = r.Consumer_ID
WHERE c.Consumer_ID NOT IN (
    SELECT DISTINCT r.Consumer_ID
    FROM ratings r
    JOIN restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
    WHERE rc.Cuisine = 'Italian'
);




--  7. Restaurants Rated by Consumers Older Than 30
SELECT DISTINCT res.Name
FROM restaurants res
JOIN ratings r ON res.Restaurant_ID = r.Restaurant_ID
JOIN consumers c ON r.Consumer_ID = c.Consumer_ID
WHERE c.Age > 30;



-- 8. Mexican Cuisine Lovers Who Gave Overall Rating of 0
SELECT DISTINCT c.Consumer_ID, c.Occupation
FROM consumers c
JOIN consumer_prefrence cp ON c.Consumer_ID = cp.Consumer_ID
JOIN ratings r ON c.Consumer_ID = r.Consumer_ID
WHERE cp.Preferred_Cuisine = 'Mexican'
  AND r.Overall_Rating = 0;





--  9. Pizzeria Restaurants in Cities with Student Consumers
SELECT DISTINCT r.Name, r.City
FROM restaurants r
JOIN restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
WHERE rc.Cuisine = 'Pizzeria'
  AND r.City IN (
      SELECT DISTINCT City
      FROM consumers
      WHERE Occupation = 'Student'
  );



-- 10. Social Drinkers Who Rated Restaurants with No Parking
SELECT DISTINCT c.Consumer_ID, c.Age
FROM consumers c
JOIN ratings r ON c.Consumer_ID = r.Consumer_ID
JOIN restaurants res ON r.Restaurant_ID = res.Restaurant_ID
WHERE c.Drink_Level = 'Social Drinker'
  AND res.Parking = 'No';

--------------------------------------------------------------------------------------------------------------------
-- Questions Emphasizing WHERE Clause and Order of Execution---

-- 1. Students Who Rated More Than 2 Restaurants
SELECT r.Consumer_ID, COUNT(*) AS Rated_Count
FROM ratings r
JOIN consumers c ON r.Consumer_ID = c.Consumer_ID
WHERE c.Occupation = 'Student'
GROUP BY r.Consumer_ID
HAVING COUNT(*) > 2;



-- 2. Engagement Score = Age ÷ 10 (Only Score = 2 and Public Transport)
SELECT Consumer_ID, Age, Age DIV 10 AS Engagement_Score
FROM consumers
WHERE Age DIV 10 = 2 AND Transportation_Method = 'Public';



-- 3. Average Overall Rating for Restaurants in Cuernavaca > 1.0
SELECT res.Name, res.City, AVG(r.Overall_Rating) AS Avg_Rating
FROM restaurants res
JOIN ratings r ON res.Restaurant_ID = r.Restaurant_ID
WHERE res.City = 'Cuernavaca'
GROUP BY res.Restaurant_ID, res.Name, res.City
HAVING AVG(r.Overall_Rating) > 1.0;



-- 4. Married Consumers Where Food_Rating = Service_Rating and Overall_Rating = 2
SELECT DISTINCT c.Consumer_ID, c.Age
FROM consumers c
JOIN ratings r ON c.Consumer_ID = r.Consumer_ID
WHERE c.Marital_Status = 'Married'
  AND r.Overall_Rating = 2
  AND r.Food_Rating = r.Service_Rating;



-- 5. Employed Consumers Who Gave Food_Rating = 0 to Restaurants in Ciudad Victoria
SELECT DISTINCT c.Consumer_ID, c.Age, res.Name
FROM consumers c
JOIN ratings r ON c.Consumer_ID = r.Consumer_ID
JOIN restaurants res ON r.Restaurant_ID = res.Restaurant_ID
WHERE c.Occupation = 'Employed'
  AND r.Food_Rating = 0
  AND res.City = 'Ciudad Victoria';

-----------------------------------------------------------------------------------------------------------------------------------

-- Advanced SQL Concepts: Derived Tables, CTEs, Window 
-- Functions, Views, Stored Procedures

-- 1. Consumers in San Luis Potosi Who Rated Mexican Restaurants with Overall_Rating = 2
WITH SanLuisConsumers AS (
    SELECT Consumer_ID, Age
    FROM Consumers
    WHERE City = 'San Luis Potosi'
)

SELECT 
    C.Consumer_ID,
    C.Age,
    R.Name AS RestaurantName
FROM SanLuisConsumers C
JOIN Ratings RT ON C.Consumer_ID = RT.Consumer_ID
JOIN Restaurants R ON RT.Restaurant_ID = R.Restaurant_ID
WHERE RT.Overall_Rating = 2;



-- 2. Average Age by Occupation (Only Consumers Who Rated)
SELECT c.Occupation, AVG(c.Age) AS Avg_Age
FROM (
    SELECT DISTINCT Consumer_ID
    FROM ratings
) rated
JOIN consumers c ON rated.Consumer_ID = c.Consumer_ID
GROUP BY c.Occupation;



-- 3. Rank Ratings in Cuernavaca Restaurants by Overall_Rating
WITH CuernavacaRatings AS (
    SELECT r.Restaurant_ID, rt.Consumer_ID, rt.Overall_Rating
    FROM restaurants r
    JOIN ratings rt ON r.Restaurant_ID = rt.Restaurant_ID
    WHERE r.City = 'Cuernavaca'
)
SELECT *,
       RANK() OVER (PARTITION BY Restaurant_ID ORDER BY Overall_Rating DESC) AS RatingRank
FROM CuernavacaRatings;


-- 4. Show Each Rating and Consumer's Average Overall_Rating
SELECT rt.Consumer_ID, rt.Restaurant_ID, rt.Overall_Rating,
       AVG(rt2.Overall_Rating) AS Avg_Consumer_Rating
FROM ratings rt
JOIN ratings rt2 ON rt.Consumer_ID = rt2.Consumer_ID
GROUP BY rt.Consumer_ID, rt.Restaurant_ID, rt.Overall_Rating;



-- 5. Top 3 Preferred Cuisines for Low-Budget Students
WITH LowBudgetStudents AS (
    SELECT Consumer_ID
    FROM Students
    WHERE Budget = 'Low'
),
RankedPreferences AS (
    SELECT 
        cp.Consumer_ID,
        cp.Preferred_Cuisine,
        ROW_NUMBER() OVER (
            PARTITION BY cp.Consumer_ID 
            ORDER BY cp.Consumer_ID, cp.Preferred_Cuisine
        ) AS rn
    FROM Consumer_Preferences cp
    INNER JOIN LowBudgetStudents lbs
        ON cp.Consumer_ID = lbs.Consumer_ID
)
SELECT 
    restaurant_cuisines
FROM RankedPreferences
WHERE rn <= 3
ORDER BY Consumer_ID, rn;



-- 6. Ratings by U1008 and Next Restaurant's Rating
SELECT r1.Restaurant_ID, r1.Overall_Rating,
       r2.Overall_Rating AS Next_Rating
FROM (
    SELECT * FROM ratings WHERE Consumer_ID = 'U1008'
) r1
LEFT JOIN (
    SELECT * FROM ratings WHERE Consumer_ID = 'U1008'
) r2 ON r1.Consumer_ID = r2.Consumer_ID AND r1.Restaurant_ID < r2.Restaurant_ID
WHERE NOT EXISTS (
    SELECT 1 FROM ratings r3
    WHERE r3.Consumer_ID = r1.Consumer_ID
      AND r3.Restaurant_ID > r1.Restaurant_ID
      AND r3.Restaurant_ID < r2.Restaurant_ID
);



-- 7. Create View: HighlyRatedMexicanRestaurants
CREATE VIEW HighlyRatedMexicanRestaurants1 AS
SELECT 
    r.Restaurant_ID,
    r.Name,
    r.City
FROM 
    restaurants r
JOIN 
    restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
JOIN 
    ratings rev ON r.Restaurant_ID = rev.Restaurant_ID
WHERE 
    rc.Cuisine = 'Mexican'
GROUP BY 
    r.Restaurant_ID, r.Name, r.City
HAVING 
    AVG(rev.Overall_Rating) > 1.5;





-- 8. Consumers Who Prefer Mexican but Haven’t Rated HighlyRatedMexicanRestaurants
WITH MexicanLovers AS (
    SELECT Consumer_ID
    FROM consumer_prefrence
    WHERE Preferred_Cuisine = 'Mexican'
)
SELECT ml.Consumer_ID
FROM MexicanLovers ml
WHERE ml.Consumer_ID NOT IN (
    SELECT DISTINCT r.Consumer_ID
    FROM ratings r
    JOIN HighlyRatedMexicanRestaurants hrm ON r.Restaurant_ID = hrm.Restaurant_ID
);




-- 9. Stored Procedure: GetRestaurantRatingsAboveThreshold
CREATE VIEW HighlyRatedMexicanRestaurants AS
SELECT 
    r.Restaurant_ID,
    r.Name,
    r.City
FROM 
    restaurants r
JOIN 
    restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
JOIN 
    ratings rev ON r.Restaurant_ID = rev.Restaurant_ID
WHERE 
    rc.Cuisine = 'Mexican'
GROUP BY 
    r.Restaurant_ID, r.Name, r.City
HAVING 
    AVG(rev.Overall_Rating) > 1.5;




-- 10. Top 2 Highest-Rated Restaurants per Cuisine (Include Ties)
WITH CuisineRatings AS (
    SELECT 
        rc.Cuisine,
        res.Name AS Restaurant_Name,
        res.City,
        r.Overall_Rating,
        RANK() OVER (PARTITION BY rc.Cuisine ORDER BY r.Overall_Rating DESC) AS RatingRank
    FROM ratings r
    JOIN restaurant_cuisines rc ON r.Restaurant_ID = rc.Restaurant_ID
    JOIN restaurants res ON r.Restaurant_ID = res.Restaurant_ID
)
SELECT Cuisine, Restaurant_Name, City, Overall_Rating
FROM CuisineRatings
WHERE RatingRank <= 2;




-- 11. View + CTE: Top 5 Consumers by Average Rating and Mexican Count
CREATE VIEW ConsumerAverageRatings AS
SELECT Consumer_ID, AVG(Overall_Rating) AS Avg_Rating
FROM ratings
GROUP BY Consumer_ID;

WITH TopConsumers AS (
    SELECT Consumer_ID, Avg_Rating
    FROM ConsumerAverageRatings
    ORDER BY Avg_Rating DESC
    LIMIT 5
)
SELECT tc.Consumer_ID, tc.Avg_Rating,
       COUNT(*) AS Mexican_Rated_Count
FROM TopConsumers tc
JOIN ratings rt ON tc.Consumer_ID = rt.Consumer_ID
JOIN restaurants r ON rt.Restaurant_ID = r.Restaurant_ID
WHERE r.Cuisine = 'Mexican'
GROUP BY tc.Consumer_ID, tc.Avg_Rating;


-- 12. Stored Procedure: GetConsumerSegmentAndRestaurantPerformance
CREATE PROCEDURE GetConsumerSegmentAndRestaurantPerformance (
    IN input_Consumer_ID VARCHAR(10)
    )

SELECT Consumer_ID,
       Budget,
       CASE
           WHEN Budget = 'Low' THEN 'Budget Conscious'
           WHEN Budget = 'Medium' THEN 'Moderate Spender'
           WHEN Budget = 'High' THEN 'Premium Spender'
           ELSE 'Unknown Budget'
       END AS Spending_Segment
FROM consumers;
----------------------
WITH RestaurantAverages AS (
    SELECT Restaurant_ID, AVG(Overall_Rating) AS Avg_Rating
    FROM ratings
    GROUP BY Restaurant_ID
),
ConsumerRatings AS (
    SELECT rt.Consumer_ID, rt.Restaurant_ID, r.Name AS Restaurant_Name, rt.Overall_Rating
    FROM ratings rt
    JOIN restaurants r ON rt.Restaurant_ID = r.Restaurant_ID
    WHERE rt.Consumer_ID = 'U1008'  -- Replace with desired Consumer_ID
)
SELECT cr.Restaurant_Name,
       cr.Overall_Rating AS Consumer_Rating,
       ra.Avg_Rating AS Restaurant_Avg_Rating,
       CASE
           WHEN cr.Overall_Rating > ra.Avg_Rating THEN 'Above Average'
           WHEN cr.Overall_Rating = ra.Avg_Rating THEN 'At Average'
           ELSE 'Below Average'
       END AS Performance_Flag,
       RANK() OVER (ORDER BY cr.Overall_Rating DESC) AS Rating_Rank
FROM ConsumerRatings cr
JOIN RestaurantAverages ra ON cr.Restaurant_ID = ra.Restaurant_ID;










