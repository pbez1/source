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
                            ,T.[uda_477_10418] AS [Unit Test Description]
                        ,[Unit Test Group ID].Code AS [Unit Test Group ID_Code]
                        ,[Unit Test Group ID].Name AS [Unit Test Group ID_Name]
                        ,[Unit Test Group ID].ID AS [Unit Test Group ID_ID]
                        ,[Result Type ID].Code AS [Result Type ID_Code]
                        ,[Result Type ID].Name AS [Result Type ID_Name]
                        ,[Result Type ID].ID AS [Result Type ID_ID]
                            ,T.[uda_477_10421] AS [Warning Value]
                            ,T.[uda_477_10422] AS [Failure Value]
                            ,T.[uda_477_10423] AS [Business Rule]
                            ,T.[uda_477_10424] AS [Effective Date]
                            ,T.[uda_477_10425] AS [Expiration Date]
                        ,[Source Database ID].Code AS [Source Database ID_Code]
                        ,[Source Database ID].Name AS [Source Database ID_Name]
                        ,[Source Database ID].ID AS [Source Database ID_ID]
                            ,T.[uda_477_10427] AS [Source Script]
                        ,[Target Database ID].Code AS [Target Database ID_Code]
                        ,[Target Database ID].Name AS [Target Database ID_Name]
                        ,[Target Database ID].ID AS [Target Database ID_ID]
                            ,T.[uda_477_10429] AS [Target Script]
                    ,T.EnterDTM AS EnterDateTime
                    ,(SELECT UserName FROM mdm.tblUser WHERE ID = T.EnterUserID) AS EnterUserName
                    ,(SELECT Display_ID FROM mdm.tblModelVersion WHERE ID = T.EnterVersionID) AS EnterVersionNumber
                    ,T.LastChgDTM AS LastChgDateTime
                    ,(SELECT UserName FROM mdm.tblUser WHERE ID = T.LastChgUserID) AS LastChgUserName
                    ,(SELECT Display_ID FROM mdm.tblModelVersion WHERE ID = T.LastChgVersionID) AS LastChgVersionNumber
                    ,(SELECT ListOption FROM mdm.tblList WHERE ListCode = 'lstValidationStatus' AND OptionID = T.ValidationStatus_ID) AS ValidationStatus
                        FROM mdm.[tbl_33_477_EN] AS T 
                            INNER JOIN mdm.tblModelVersion AS V ON V.ID = T.Version_ID  
                            AND V.ID = 33
                        LEFT JOIN mdm.[tbl_33_478_EN] AS [Unit Test Group ID] ON [Unit Test Group ID].ID = T.[uda_477_10419]
                            AND [Unit Test Group ID].Version_ID = T.Version_ID
                        LEFT JOIN mdm.[tbl_33_475_EN] AS [Result Type ID] ON [Result Type ID].ID = T.[uda_477_10420]
                            AND [Result Type ID].Version_ID = T.Version_ID
                        LEFT JOIN mdm.[tbl_33_474_EN] AS [Source Database ID] ON [Source Database ID].ID = T.[uda_477_10426]
                            AND [Source Database ID].Version_ID = T.Version_ID
                        LEFT JOIN mdm.[tbl_33_474_EN] AS [Target Database ID] ON [Target Database ID].ID = T.[uda_477_10428]
                            AND [Target Database ID].Version_ID = T.Version_ID
                LEFT JOIN mdm.tblModelVersionFlag AS DV ON DV.ID =  V.VersionFlag_ID
                WHERE T.Status_ID IN (1,2) AND 
                      T.Version_ID = 33;
GO


