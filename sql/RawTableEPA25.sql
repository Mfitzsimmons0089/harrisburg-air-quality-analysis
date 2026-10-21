USE [HarrisburgAirQuality]
GO

/****** Object:  Table [dbo].[EPA_PM25_Raw]    Script Date: 10/21/2026 7:07:51 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[EPA_PM25_Raw](
	[Date] [date] NOT NULL,
	[Site_ID] [int] NOT NULL,
	[POC] [tinyint] NOT NULL,
	[Daily_Mean_PM2_5_Concentration] [float] NULL,
	[Units] [nvarchar](50) NOT NULL,
	[Daily_AQI_Value] [tinyint] NULL,
	[Local_Site_Name] [nvarchar](50) NOT NULL,
	[Daily_Obs_Count] [int] NOT NULL,
	[Percent_Complete] [tinyint] NOT NULL,
	[AQS_Parameter_Code] [int] NOT NULL,
	[AQS_Parameter_Description] [nvarchar](50) NOT NULL,
	[Method_Code] [int] NOT NULL,
	[Method_Description] [nvarchar](100) NOT NULL,
	[CBSA_Code] [smallint] NOT NULL,
	[CBSA_Name] [nvarchar](50) NOT NULL,
	[Site_Latitude] [float] NOT NULL,
	[Site_Longitude] [float] NOT NULL,
	[Dominant_Source] [nvarchar](1) NULL,
	[Elevation_m] [tinyint] NOT NULL,
	[Measurement_Scale] [nvarchar](50) NOT NULL,
	[Measurement_Scale_Definition] [nvarchar](50) NOT NULL,
	[Monitor_Type] [nvarchar](50) NOT NULL,
	[Monitoring_Objective] [nvarchar](50) NOT NULL,
	[NAAQS_Primary_Monitor] [nvarchar](50) NULL,
	[Networks] [nvarchar](1) NULL,
	[Probe_Height_m] [tinyint] NOT NULL,
	[QA_Primary_Monitor] [nvarchar](50) NULL
) ON [PRIMARY]
GO

