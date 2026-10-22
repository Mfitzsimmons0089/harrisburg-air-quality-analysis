WITH CTE AS
(
SELECT [Date]
	  ,COUNT(*) AS Records_Per_Date
FROM EPA_PM25_Raw
GROUP BY [Date]
)

SELECT Records_Per_Date
	  ,COUNT([Date]) AS Number_Of_Dates
FROM CTE
GROUP BY Records_Per_Date
ORDER BY Records_Per_Date