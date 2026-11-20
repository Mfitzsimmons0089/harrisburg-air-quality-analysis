/* =====================================================================
   Project II - PM2.5 Air Pollution in Harrisburg, PA
   Script 02: Building the clean table
   ---------------------------------------------------------------------
   Cleaning constraints:

     R1. The raw table is not modified. Cleaning goes into a new
         table, dbo.EPA_PM25_Clean.
     R2. Drop rows where Percent_Complete is 0
         (no valid measurement for AQI/PM2.5 that day).
     R3. One row per site per day: when a site reports on more than one
         POC (monitor), keep the POC with the most observations,
         tie-break by highest lowest POC, then
         lowest concentration.
     R4. Daily_AQI_Value is stored as SMALLINT in the clean table so
         AQI values above 255 fit.
     R5. Add columns Power BI will want: Year, Month_Number, Month_Name,
         Quarter, Season, AQI_Category.

   Run the whole script at once (F5). It is safe to re-run - it drops
   and rebuilds the clean table each time.
   ===================================================================== */
USE HarrisburgAirQuality
GO

/* STEP 1: Create the clean table ----------------------------------- */
IF OBJECT_ID('dbo.EPA_PM25_Clean', 'U') IS NOT NULL
    DROP TABLE dbo.EPA_PM25_Clean;

GO

CREATE TABLE dbo.EPA_PM25_Clean (
    [Date]                          DATE          NOT NULL,
    Site_ID                         INT           NOT NULL,
    POC                             TINYINT       NOT NULL,
    Daily_Mean_PM2_5_Concentration  FLOAT         NOT NULL,
    Units                           NVARCHAR(50)  NOT NULL,
    Daily_AQI_Value                 SMALLINT      NULL,     -- R4
    Local_Site_Name                 NVARCHAR(50)  NOT NULL,
    Daily_Obs_Count                 INT           NOT NULL,
    Percent_Complete                TINYINT       NOT NULL,
    AQS_Parameter_Code              INT           NOT NULL,
    AQS_Parameter_Description       NVARCHAR(50)  NOT NULL,
    Method_Code                     INT           NOT NULL,
    Method_Description              NVARCHAR(100) NOT NULL,
    CBSA_Code                       SMALLINT      NOT NULL,
    CBSA_Name                       NVARCHAR(50)  NOT NULL,
    Site_Latitude                   FLOAT         NOT NULL,
    Site_Longitude                  FLOAT         NOT NULL,
    Elevation_m                     TINYINT       NOT NULL,
    Measurement_Scale               NVARCHAR(50)  NOT NULL,
    Measurement_Scale_Definition    NVARCHAR(50)  NOT NULL,
    Monitor_Type                    NVARCHAR(50)  NOT NULL,
    Monitoring_Objective            NVARCHAR(50)  NOT NULL,
    NAAQS_Primary_Monitor           NVARCHAR(50)  NULL,
    Probe_Height_m                  TINYINT       NOT NULL,
    QA_Primary_Monitor              NVARCHAR(50)  NULL,
    -- derived columns for analysis / Power BI (R6)
    [Year]                          INT           NOT NULL,
    Month_Number                    INT           NOT NULL,
    Month_Name                      NVARCHAR(10)  NOT NULL,
    [Quarter]                       INT           NOT NULL,
    Season                          NVARCHAR(10)  NOT NULL,
    AQI_Category                    NVARCHAR(30)  NOT NULL,
    PM2_5_Category                  NVARCHAR(30)  NOT NULL
    CONSTRAINT PK_EPA_PM25_Clean PRIMARY KEY ([Date], Site_ID)
);
GO

/* ---------------------------------------------------------------------
   STEP 2: Load the clean table
   --------------------------------------------------------------------- */
WITH ValidRows AS 
    (SELECT r.*
     FROM dbo.EPA_PM25_Raw AS r
     WHERE r.Percent_Complete <> 0       -- R2: drop empty days
    ),

    OneRowPerDay AS 
    (SELECT v.*
           ,ROW_NUMBER() OVER 
               (PARTITION BY v.[Date], v.Site_ID
                ORDER BY v.Daily_Obs_Count DESC                -- R3: most observations wins
                        ,v.POC ASC                             -- tie-break 1
                        ,v.Daily_Mean_PM2_5_Concentration ASC  -- final tie-break:
                ) AS rn                                        -- deterministic pick for
     FROM ValidRows AS v
     )

INSERT INTO dbo.EPA_PM25_Clean (
    [Date], Site_ID, POC, Daily_Mean_PM2_5_Concentration, Units,
    Daily_AQI_Value, Local_Site_Name, Daily_Obs_Count, Percent_Complete,
    AQS_Parameter_Code, AQS_Parameter_Description, Method_Code, Method_Description,
    CBSA_Code, CBSA_Name, Site_Latitude, Site_Longitude,
    Elevation_m, Measurement_Scale, Measurement_Scale_Definition, Monitor_Type,
    Monitoring_Objective, NAAQS_Primary_Monitor, Probe_Height_m, QA_Primary_Monitor,
    [Year], Month_Number, Month_Name, [Quarter], Season, AQI_Category, PM2_5_Category
)

SELECT
    o.[Date], o.Site_ID, o.POC, o.Daily_Mean_PM2_5_Concentration, o.Units
   ,CAST(o.Daily_AQI_Value AS SMALLINT), o.Local_Site_Name, o.Daily_Obs_Count, o.Percent_Complete
   ,o.AQS_Parameter_Code, o.AQS_Parameter_Description, o.Method_Code, o.Method_Description
   ,o.CBSA_Code, o.CBSA_Name, o.Site_Latitude, o.Site_Longitude
   ,o.Elevation_m, o.Measurement_Scale, o.Measurement_Scale_Definition, o.Monitor_Type
   ,o.Monitoring_Objective, o.NAAQS_Primary_Monitor, o.Probe_Height_m, o.QA_Primary_Monitor
   ,YEAR(o.[Date])                                                      AS [Year]
   ,MONTH(o.[Date])                                                     AS Month_Number
   ,DATENAME(MONTH, o.[Date])                                           AS Month_Name
   ,DATEPART(QUARTER, o.[Date])                                         AS [Quarter]
   ,CASE WHEN MONTH(o.[Date]) IN (12, 1, 2) THEN 'Winter'               -- R5
         WHEN MONTH(o.[Date]) IN (3, 4, 5)  THEN 'Spring'
         WHEN MONTH(o.[Date]) IN (6, 7, 8)  THEN 'Summer'
         ELSE 'Fall' END                                                AS Season
   ,CASE WHEN o.Daily_AQI_Value IS NULL THEN 'No AQI'                   -- R5
         WHEN o.Daily_AQI_Value BETWEEN 0 AND 50  THEN 'Good'
         WHEN o.Daily_AQI_Value BETWEEN 51 AND 100 THEN 'Moderate'
         WHEN o.Daily_AQI_Value BETWEEN 101 AND 150 THEN 'Unhealthy for Sensitive Groups'
         WHEN o.Daily_AQI_Value BETWEEN 151 AND 200 THEN 'Unhealthy'
         WHEN o.Daily_AQI_Value BETWEEN 201 AND 300 THEN 'Very Unhealthy'
         ELSE 'Hazardous' END                                           AS AQI_Category
   ,CASE WHEN o.Daily_Mean_PM2_5_Concentration IS NULL THEN 'No AQI'                   -- R5
         WHEN o.Daily_Mean_PM2_5_Concentration BETWEEN 0 AND 9  THEN 'Good'
         WHEN o.Daily_Mean_PM2_5_Concentration BETWEEN 9.1 AND 35.4 THEN 'Moderate'
         WHEN o.Daily_Mean_PM2_5_Concentration BETWEEN 35.5 AND 55.4 THEN 'Unhealthy for Sensitive Groups'
         WHEN o.Daily_Mean_PM2_5_Concentration BETWEEN 55.5 AND 125.4 THEN 'Unhealthy'
         WHEN o.Daily_Mean_PM2_5_Concentration BETWEEN 125.5 AND 225.4 THEN 'Very Unhealthy'
         ELSE 'Hazardous' END                                           AS PM2_5_Category 
FROM OneRowPerDay AS o
WHERE o.rn = 1;   -- R3: keep only the winning row per site per day
GO


/* ---------------------------------------------------------------------
   STEP 3: Reconciliation - account for every dropped row.
   These numbers go straight into your report's data-cleaning section.
   --------------------------------------------------------------------- */
WITH ValidRows AS (
    SELECT [Date], Site_ID, POC, Daily_Obs_Count, Percent_Complete, Daily_Mean_PM2_5_Concentration
    FROM dbo.EPA_PM25_Raw
    WHERE Daily_Mean_PM2_5_Concentration IS NOT NULL   -- R2
      AND Percent_Complete > 0                         -- R4 (same filter as Step 2)
),
OneRowPerDay AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY [Date], Site_ID
                              ORDER BY Daily_Obs_Count DESC, Percent_Complete DESC,
                                       POC ASC, Daily_Mean_PM2_5_Concentration ASC) AS rn
    FROM ValidRows
)
SELECT
    (SELECT COUNT(*) FROM dbo.EPA_PM25_Raw)                    AS Raw_Rows,
    (SELECT COUNT(*) FROM OneRowPerDay)                        AS Rows_After_R2,
    (SELECT COUNT(*) FROM OneRowPerDay WHERE rn = 1)           AS Rows_Kept_After_POC_Rule,
    (SELECT COUNT(*) FROM dbo.EPA_PM25_Raw)
      - (SELECT COUNT(*) FROM OneRowPerDay)                    AS Removed_No_Valid_Measurement,
    (SELECT COUNT(*) FROM OneRowPerDay WHERE rn > 1)           AS Removed_Extra_POC_Rows,
    (SELECT COUNT(*) FROM dbo.EPA_PM25_Clean)                  AS Rows_In_Clean_Table;
GO


