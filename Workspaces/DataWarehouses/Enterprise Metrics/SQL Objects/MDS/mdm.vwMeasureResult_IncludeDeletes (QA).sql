USE [MDS]
GO

/****** Object:  View [mdm].[vwMeasureResult_IncludeDeletes]    Script Date: 1/21/2014 4:27:29 PM ******/
DROP VIEW [mdm].[vwMeasureResult_IncludeDeletes]
GO

/****** Object:  View [mdm].[vwMeasureResult_IncludeDeletes]    Script Date: 1/21/2014 4:27:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
--select * from mdm.[vwMeasureResult_IncludeDeletes]
CREATE VIEW [mdm].[vwMeasureResult_IncludeDeletes]
                /*WITH ENCRYPTION*/
				AS SELECT 
                     T.ID AS ID
                    ,T.MUID AS MUID 
                    ,
                V.Name AS VersionName,V.Display_ID AS VersionNumber,DV.Name AS VersionFlag
                            ,T.[Name] AS [Name]
                            ,T.[Code] AS [Code]
                            ,T.[ChangeTrackingMask] AS [ChangeTrackingMask]
                        ,[Measure Definition].Code AS [Measure Definition_Code]
                        ,[Measure Definition].Name AS [Measure Definition_Name]
                        ,[Measure Definition].ID AS [Measure Definition_ID]
                            ,T.[uda_305_5910] AS [Period Date Start]
                            ,T.[uda_305_5911] AS [Period Date End]
                            ,T.[uda_305_5912] AS [Numerator Value]
                            ,T.[uda_305_5913] AS [Denominator Value]
                            ,T.[uda_305_5914] AS [Comments]
                    ,T.EnterDTM AS EnterDateTime
                    ,(SELECT UserName FROM mdm.tblUser WHERE ID = T.EnterUserID) AS EnterUserName
                    ,(SELECT Display_ID FROM mdm.tblModelVersion WHERE ID = T.EnterVersionID) AS EnterVersionNumber
                    ,T.LastChgDTM AS LastChgDateTime
                    ,(SELECT UserName FROM mdm.tblUser WHERE ID = T.LastChgUserID) AS LastChgUserName
                    ,(SELECT Display_ID FROM mdm.tblModelVersion WHERE ID = T.LastChgVersionID) AS LastChgVersionNumber
                    ,(SELECT ListOption FROM mdm.tblList WHERE ListCode = 'lstValidationStatus' AND OptionID = T.ValidationStatus_ID) AS ValidationStatus
					,case T.Status_ID
								when '1' then '0'
								when '2' then '1'
								else null
							end as Deleted
                        FROM mdm.[tbl_28_305_EN] AS T 
                            INNER JOIN mdm.tblModelVersion AS V ON V.ID = T.Version_ID  
                            AND V.ID = 28
                        LEFT JOIN mdm.[tbl_28_303_EN] AS [Measure Definition] ON [Measure Definition].ID = T.[uda_305_5909]
                            AND [Measure Definition].Version_ID = T.Version_ID
                LEFT JOIN mdm.tblModelVersionFlag AS DV ON DV.ID =  V.VersionFlag_ID
                WHERE T.Status_ID IN (1,2) AND 
                      T.Version_ID = 28;
GO


