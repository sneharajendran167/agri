select* from crop_data;
use agri_data;

#1Year-wise Trend of Rice Production Across States (Top 3)
SELECT 
    Year,
    State_Name,
    ROUND(SUM(RICE_PRODUCTION_1000_tons), 2) AS Yearly_Rice_Production
FROM crop_data
WHERE State_Name IN (
    SELECT State_Name
    FROM (
        SELECT State_Name
        FROM crop_data
        GROUP BY State_Name
        ORDER BY SUM(RICE_PRODUCTION_1000_tons) DESC
        LIMIT 3
    ) AS TopStates
)
GROUP BY Year, State_Name
ORDER BY Year, State_Name;


#2.Top 5 Districts by Wheat Yield Increase Over the Last 5 Years
SELECT Dist_Name,
       ROUND(
           AVG(CASE WHEN Year = (SELECT MAX(Year) FROM crop_data)
                    THEN WHEAT_YIELD_Kg_per_ha END)-
           AVG(CASE WHEN Year = (SELECT MAX(Year)-4 FROM crop_data)
                    THEN WHEAT_YIELD_Kg_per_ha END), 2
       ) AS Yield_Increase
FROM crop_data
WHERE Year BETWEEN (SELECT MAX(Year)-4 FROM crop_data) AND (SELECT MAX(Year) FROM crop_data)
GROUP BY Dist_Name
ORDER BY Yield_Increase DESC
LIMIT 5;

#3.States with the Highest Growth in Oilseed Production (5-Year Growth Rate)
SELECT 
    State_Name,
    ROUND(
        (SUM(CASE WHEN Year = (SELECT MAX(Year) FROM crop_data) 
                  THEN OILSEEDS_PRODUCTION_1000_tons ELSE 0 END) -
         SUM(CASE WHEN Year = (SELECT MAX(Year)-4 FROM crop_data) 
                  THEN OILSEEDS_PRODUCTION_1000_tons ELSE 0 END)) /
        SUM(CASE WHEN Year = (SELECT MAX(Year)-4 FROM crop_data) 
                 THEN OILSEEDS_PRODUCTION_1000_tons ELSE 0 END) * 100, 2
    ) AS Growth_Percent
FROM crop_data
WHERE Year IN ((SELECT MAX(Year) FROM crop_data), (SELECT MAX(Year)-4 FROM crop_data))
GROUP BY State_Name
ORDER BY Growth_Percent DESC
LIMIT 5;


#4.District-wise Correlation Between Area and Production for Major Crops (Rice, Wheat, and Maize)
SELECT 
    Dist_Name,
    ROUND(((AVG(RICE_AREA_1000_ha * RICE_PRODUCTION_1000_tons) 
         - AVG(RICE_AREA_1000_ha) * AVG(RICE_PRODUCTION_1000_tons))/
        (STDDEV(RICE_AREA_1000_ha) * STDDEV(RICE_PRODUCTION_1000_tons))), 2) AS Rice_Corr,

    ROUND(((AVG(WHEAT_AREA_1000_ha * WHEAT_PRODUCTION_1000_tons) 
         - AVG(WHEAT_AREA_1000_ha) * AVG(WHEAT_PRODUCTION_1000_tons))/
        (STDDEV(WHEAT_AREA_1000_ha) * STDDEV(WHEAT_PRODUCTION_1000_tons))), 2) AS Wheat_Corr,

    ROUND(((AVG(MAIZE_AREA_1000_ha * MAIZE_PRODUCTION_1000_tons) 
         - AVG(MAIZE_AREA_1000_ha) * AVG(MAIZE_PRODUCTION_1000_tons))/
        (STDDEV(MAIZE_AREA_1000_ha) * STDDEV(MAIZE_PRODUCTION_1000_tons))), 2) AS Maize_Corr
FROM crop_data
GROUP BY Dist_Name
ORDER BY Dist_Name;

#5.Yearly Production Growth of Cotton in Top 5 Cotton Producing States
WITH top_states AS (
    SELECT 
        State_Name
    FROM crop_data
    GROUP BY State_Name
    ORDER BY SUM(COTTON_PRODUCTION_1000_tons) DESC
    LIMIT 5
)
SELECT 
    c.State_Name,
    c.Year,
    ROUND(SUM(c.COTTON_PRODUCTION_1000_tons), 2) AS Yearly_Cotton_Production,
    ROUND(((SUM(c.COTTON_PRODUCTION_1000_tons) -
                LAG(SUM(c.COTTON_PRODUCTION_1000_tons)) OVER (PARTITION BY c.State_Name ORDER BY c.Year)) /
                NULLIF(LAG(SUM(c.COTTON_PRODUCTION_1000_tons)) OVER (PARTITION BY c.State_Name ORDER BY c.Year), 0)) * 100, 2) AS Growth_Percent
FROM crop_data c
JOIN top_states t ON c.State_Name = t.State_Name
GROUP BY c.State_Name, c.Year
ORDER BY c.State_Name, c.Year;

#6.Districts with the Highest Groundnut Production in 2017
SELECT 
    Dist_Name,
    State_Name,
    GROUNDNUT_PRODUCTION_1000_tons AS Groundnut_Production
FROM crop_data
WHERE Year = 2017
ORDER BY Groundnut_Production DESC
LIMIT 5;

#7.Annual Average Maize Yield Across All States
SELECT 
    Year,
    State_Name,
    ROUND(AVG(MAIZE_YIELD_Kg_per_ha),2) AS Avg_Maize_Yield
FROM crop_data
GROUP BY Year,State_Name
ORDER BY Year,State_Name;

#8.Total Area Cultivated for Oilseeds in Each State
SELECT 
    State_Name,
    ROUND(SUM(OILSEEDS_AREA_1000_ha),2) AS Total_Oilseeds_Area
FROM crop_data
GROUP BY State_Name
ORDER BY Total_Oilseeds_Area DESC;

#9.Districts with the Highest Rice Yield
SELECT 
    Dist_Name,
    ROUND(AVG(RICE_YIELD_Kg_per_ha),2) AS Avg_Rice_Yield
FROM crop_data
GROUP BY Dist_Name
ORDER BY Avg_Rice_Yield DESC
LIMIT 10;

#10.Compare the Production of Wheat and Rice for the Top 5 States Over 10 Years
WITH top_states AS (
    SELECT 
        State_Name
    FROM crop_data
    GROUP BY State_Name
    ORDER BY SUM(RICE_PRODUCTION_1000_tons + WHEAT_PRODUCTION_1000_tons) DESC
    LIMIT 5
)
SELECT 
    c.Year,
    c.State_Name,
    ROUND(SUM(c.RICE_PRODUCTION_1000_tons), 2) AS Rice_Production,
    ROUND(SUM(c.WHEAT_PRODUCTION_1000_tons), 2) AS Wheat_Production
FROM crop_data c
JOIN top_states t ON c.State_Name = t.State_Name
WHERE c.Year >= (SELECT MAX(Year) - 9 FROM crop_data)
GROUP BY c.Year, c.State_Name
ORDER BY c.Year, c.State_Name;


