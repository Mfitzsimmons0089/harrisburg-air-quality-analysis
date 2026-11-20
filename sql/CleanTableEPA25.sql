USE [HarrisburgAirQuality]
GO

/****** Object:  Table [dbo].[EPA_PM25_Clean]    Script Date: 11/20/2026 12:05:25 AM ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[EPA_PM25_Clean]') AND type in (N'U'))
DROP TABLE [dbo].[EPA_PM25_Clean]
GO

/****** Object:  Table [dbo].[EPA_PM25_Clean]    Script Date: 11/20/2026 12:05:25 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[EPA_PM25_Clean](
	[Date] [date] NOT NULL,
	[Site_ID] [int] NOT NULL,
	[POC] [tinyint] NOT NULL,
	[Daily_Mean_PM2_5_Concentration] [float] NOT NULL,
	[Units] [nvarchar](50) NOT NULL,
	[Daily_AQI_Value] [smallint] NULL,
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
	[Elevation_m] [tinyint] NOT NULL,
	[Measurement_Scale] [nvarchar](50) NOT NULL,
	[Measurement_Scale_Definition] [nvarchar](50) NOT NULL,
	[Monitor_Type] [nvarchar](50) NOT NULL,
	[Monitoring_Objective] [nvarchar](50) NOT NULL,
	[NAAQS_Primary_Monitor] [nvarchar](50) NULL,
	[Probe_Height_m] [tinyint] NOT NULL,
	[QA_Primary_Monitor] [nvarchar](50) NULL,
	[Year] [int] NOT NULL,
	[Month_Number] [int] NOT NULL,
	[Month_Name] [nvarchar](10) NOT NULL,
	[Quarter] [int] NOT NULL,
	[Season] [nvarchar](10) NOT NULL,
	[AQI_Category] [nvarchar](30) NOT NULL,
	[PM2_5_Category] [nvarchar](30) NOT NULL,
 CONSTRAINT [PK_EPA_PM25_Clean] PRIMARY KEY CLUSTERED 
(
	[Date] ASC,
	[Site_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

