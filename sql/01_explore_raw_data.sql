/* =====================================================================
   Project II - PM2.5 Air Pollution in Harrisburg, PA
   Script 01: Understanding raw data
   ---------------------------------------------------------------------
   Run each query one at a time.
   ===================================================================== */
USE HarrisburgAirQuality

/* 1. Size and date range ------------------- */
SELECT COUNT(*)	              AS Total_Rows
	  ,MIN([Date])            AS Earliest_Date
	  ,MAX([Date])            AS Latest_Date
      ,COUNT(DISTINCT [Date]) AS Unique_Dates
FROM dbo.EPA_PM25_Raw


/* 2. How many records per date? ------------------- */
WITH CTE AS
(SELECT [Date]
	   ,COUNT(*) AS Records_Per_Date
 FROM EPA_PM25_Raw
 GROUP BY [Date]
)

SELECT Records_Per_Date
	  ,COUNT([Date]) AS Number_Of_Dates
FROM CTE
GROUP BY Records_Per_Date
ORDER BY Records_Per_Date


/* 3. Sites other than Harrisburg ------------------- */
SELECT Site_ID
      ,Local_Site_Name
      ,Site_Latitude
      ,Site_Longitude
      ,COUNT(*)			 AS Row_Count
FROM dbo.EPA_PM25_Raw
GROUP BY Site_ID, Local_Site_Name, Site_Latitude, Site_Longitude
ORDER BY Site_ID


/* 4. Kinds of parameter codes and units --------------------------------- */
SELECT AQS_Parameter_Code
      ,AQS_Parameter_Description
      ,Units
      ,COUNT(*) AS Row_Count
FROM dbo.EPA_PM25_Raw
GROUP BY AQS_Parameter_Code, AQS_Parameter_Description, Units
ORDER BY AQS_Parameter_Code


/* 5. Nulls ---------------------------------------------- */
SELECT SUM(CASE WHEN Daily_Mean_PM2_5_Concentration IS NULL THEN 1 ELSE 0 END) AS Null_Concentration
      ,SUM(CASE WHEN Daily_AQI_Value              IS NULL THEN 1 ELSE 0 END) AS Null_AQI
      ,SUM(CASE WHEN [Date]                       IS NULL THEN 1 ELSE 0 END) AS Null_Date
      ,SUM(CASE WHEN Site_ID                      IS NULL THEN 1 ELSE 0 END) AS Null_Site_ID
FROM dbo.EPA_PM25_Raw

--These nulls values for aqi and pm2.5 will be removed


/* 6. Exact duplicates? -------------------------------------------------- */
SELECT [Date]
      ,Site_ID 
      ,POC
      ,COUNT(*) AS Copies
FROM dbo.EPA_PM25_Raw
GROUP BY [Date], Site_ID, POC
HAVING COUNT(*) > 1


/* 7. Monitors (POC) per site? --------------------- */
SELECT Site_ID
      ,POC
      ,COUNT(*)    AS Row_Count
      ,MIN([Date]) AS First_Date
      ,MAX([Date]) AS Last_Date
FROM dbo.EPA_PM25_Raw
GROUP BY Site_ID, POC
ORDER BY Site_ID, POC


/* 8. MIN/MAX of AQI/PM2.5 ---------------------------------------- */
SELECT MAX(Daily_AQI_Value)                 AS Max_AQI
      ,MIN(Daily_AQI_Value)                 AS Min_AQI
      ,AVG(Daily_AQI_Value)                 AS Avg_AQI
      ,MIN(Daily_Mean_PM2_5_Concentration)  AS Min_Concentration
      ,MAX(Daily_Mean_PM2_5_Concentration)  AS Max_Concentration
      ,AVG(Daily_Mean_PM2_5_Concentration)  AS Avg_Concentration
FROM dbo.EPA_PM25_Raw


/* 9. Types of Monitors ---------------------------------------- */
SELECT Method_Code
      ,Method_Description
      ,COUNT(*) AS Row_Count
FROM dbo.EPA_PM25_Raw
GROUP BY Method_Code, Method_Description
ORDER BY Row_Count DESC


/* 10. Quick look at the coded columns ---------------------------------- */
SELECT DISTINCT Dominant_Source 
FROM dbo.EPA_PM25_Raw

SELECT DISTINCT Networks        
FROM dbo.EPA_PM25_Raw

SELECT DISTINCT NAAQS_Primary_Monitor
               ,QA_Primary_Monitor
FROM dbo.EPA_PM25_Raw


/* 11. Percent Complete ---------------------------------- */
SELECT Percent_Complete
      ,COUNT(*) AS Row_Count
FROM dbo.EPA_PM25_Raw
GROUP BY Percent_Complete
ORDER BY Percent_Complete
-- 0% has same amount of missing records as AQI and PM2.5. Should verify


/* 11. 0% Percent Complete correlation to null AQI/PM2.5---------------------------------- */
SELECT DISTINCT Daily_AQI_Value
               ,Daily_Mean_PM2_5_Concentration
FROM dbo.EPA_PM25_Raw
WHERE Percent_Complete = 0