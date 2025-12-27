
/*

Script:  
Created Date: 9/26/2016
Created By:  Jody Pilsworth

Modifications:
Date		Developer	Change
---------------------------------------------------------------------------
09/26/2016	JEP			Created
10/03/2016	JEP			Added MEM_KEY
10/19/2016	JEP			Amended schema for latest file structure
10/25/2016	JEP			Changed base table location to HPXR_STAGE

*/


--USE HPXR
USE HPXR_STAGE
GO

IF OBJECT_ID('stage.ACXIOM_RAW_DATA') IS NOT NULL Drop Table stage.ACXIOM_RAW_DATA;
GO


/****** Object:  Table [stage].[ACXIOM_RAW_DATA]    Script Date: 7/18/2014 11:00:02 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [stage].[ACXIOM_RAW_DATA]
(
	MEM_KEY INTEGER NOT NULL,
	FirstName VARCHAR(20),
	MiddleInitial CHAR(1),
	LastName VARCHAR(40),
	AddressLine1 VARCHAR(100),
	AddressLine2 VARCHAR(100),
	City VARCHAR(100),
	StateCode VARCHAR(10),
	PostalCode VARCHAR(10),
	MasterMemberID VARCHAR(20),
	BusinessSegment VARCHAR(255),
	FacetsMemberID VARCHAR(20) NOT NULL,
	AllergyRelatedInterest CHAR(1),
	ArthritisMobilityInterest CHAR(1),
	CholesterolFocus CHAR(1),
	DiabeticInterest CHAR(1),
	DisabledInterest CHAR(1),
	HomeopathicInterest CHAR(1),
	OrganicFocus CHAR(1),
	OrthopedicInterest CHAR(1),
	SeniorNeedsInterest CHAR(1),
	BuyingChannelPrefPropensityScoreInternet VARCHAR(2),
	BuyingChannelPrefPropensityScoreMail VARCHAR(2),
	BuyingChannelPrefPropensityScorePhone VARCHAR(2),
	MediaChannelUsageInternet VARCHAR(2),
	MediaChannelUsageCellPhone VARCHAR(2),
	MediaChannelUsagePrimetimeTV VARCHAR(2),
	MediaChannelUsageDaytimeTV VARCHAR(2),
	MediaChannelUsageOutdoor VARCHAR(2),
	MediaChannelUsageYellowpages VARCHAR(2),
	MediachannelUsageRadio VARCHAR(2),
	MediaChannelUsageMagazine VARCHAR(2),
	MediaChannelUsageNewspaper VARCHAR(2),
	AntiAging CHAR(1),
	Cardiac CHAR(1),
	DietWeightLoss CHAR(1),
	FemaleWellness CHAR(1),
	GreenProducts CHAR(1),
	JointMobility CHAR(1),
	MedSupplies CHAR(1),
	MedSuppliesAllergyRelated CHAR(1),
	MedSuppliesAlternativeMedicine CHAR(1),
	MedSuppliesArthritisMobility CHAR(1),
	MedSuppliesDiabetic CHAR(1),
	MedSuppliesOrthopedic CHAR(1),
	MedSuppliesSeniorNeeds CHAR(1),
	MedSuppliesSightRelated CHAR(1),
	MedSuppliesSunProtection CHAR(1),
	NewAge CHAR(1),
	NutraceuticalsVitamins CHAR(1),
	PotencyProstate CHAR(1),
	VitaminsNutrition CHAR(1),
	WeightGainMuscleBuilding CHAR(1),
	SmokingTobacco CHAR(1),
	InternetOnlineServiceUser CHAR(1),
	ExerciseHealthGrouping CHAR(1),
	HomePropertyTypeDetail CHAR(1),
	HomeYearBuiltActual VARCHAR(4),
	OccupationFirstIndividual CHAR(1),
	HomeOwnerRenter CHAR(1),
	HomeLengthofResidence VARCHAR(2),
	DwellingType CHAR(1),
	MaritalStatus CHAR(1),
	BaseRecordVerificationDate VARCHAR(5),
	MailOrderBuyer CHAR(1),
	AgeTwoYearIncrementsFirstIndividual VARCHAR(2),
	AgeTwoYearIncrementsSecondIndividual VARCHAR(2),
	MailOrderResponder CHAR(1),
	PresenceChildrenNew CHAR(1),
	AgeTwoYearIncrementsInputIndividual VARCHAR(2),
	NumberAdults CHAR(1),
	OccupationInputIndividual CHAR(1),
	InfoBasePositiveMatchIndicator CHAR(1),
	NumberSources VARCHAR(2),
	EstimatedHouseholdIncome CHAR(1),
	EstimatedHomeMarketValue CHAR(1),
	VehicleNumberOwned CHAR(1),
	VehicleDominantLifestyleIndicator CHAR(1),
	OnlinePurchasingIndicator CHAR(1),
	GenderInputIndividual CHAR(1),
	OverallMatchIndicator CHAR(1),
	RetailLastActivityDate VARCHAR(8),
	RetailPurchMostFrequentCategory VARCHAR(2),
	EducationFirstIndividual CHAR(1),
	EducationSecondIndividual CHAR(1),
	EducationInputIndividual CHAR(1),
	SuppressionMailDMA CHAR(1),
	LifestageClusterCode VARCHAR(2),
	LifestageClusterCodePrecisionLevel CHAR(1),
	LifestageInsuranceGrpClusterCode VARCHAR(3),
	LifestageInsuranceGrpClusterCodePrecisionLevel CHAR(1),
	NumberofChildren100Pct CHAR(1),
	NumberofChildren100PctPrecisionLevel CHAR(1),
	TruckOwner CHAR(1),
	MotorcycleOwner CHAR(1),
	RVOwner CHAR(1),
	MailOrderApparelFemale CHAR(1),
	MailOrderApparelJewelry CHAR(1),
	MailOrderApparelMaleApparel CHAR(1),
	MailOrderApparelPlusSizeWomensClothing CHAR(1),
	MailOrderApparelTeenFashion CHAR(1),
	MailOrderApparelUnknownType CHAR(1),
	MailOrderArtAntique CHAR(1),
	MailOrderArtsandCrafts CHAR(1),
	MailOrderAutoSupplies CHAR(1),
	MailOrderBeauty CHAR(1),
	MailOrderBook CHAR(1),
	MailOrderChildrensMerchandise CHAR(1),
	MailOrderCollectible CHAR(1),
	MailOrderComputerSoftware CHAR(1),
	MailOrderElectronic CHAR(1),
	MailOrderEquestrian CHAR(1),
	MailOrderFood CHAR(1),
	MailOrderGeneralGiftsMerchandise CHAR(1),
	MailOrderGift CHAR(1),
	MailOrderHealth CHAR(1),
	MailOrderHomeFurnishingDecorating CHAR(1),
	MailOrderMerchandiseHighTicket CHAR(1),
	MailOrderMerchandiseLowTicket CHAR(1),
	MailOrderMusic CHAR(1),
	MailOrderGardening CHAR(1),
	MailOrderHuntingFishing CHAR(1),
	MailOrderPetSupplies CHAR(1),
	MailOrderSportsGolf CHAR(1),
	MailOrderSports CHAR(1),
	MailOrderTravel CHAR(1),
	MailOrderVideoDVD CHAR(1),
	HouseholdMales1824 CHAR(1),
	HouseholdFemales1824 CHAR(1),
	HouseholdUnknownGender1824 CHAR(1),
	HouseholdMales2534 CHAR(1),
	HouseholdFemales2534 CHAR(1),
	HouseholdUnknownGender2534 CHAR(1),
	HouseholdMales3544 CHAR(1),
	HouseholdFemales3544 CHAR(1),
	HouseholdUnknownGender3544 CHAR(1),
	HouseholdMales4554 CHAR(1),
	HouseholdFemales4554 CHAR(1),
	HouseholdUnknownGender4554 CHAR(1),
	HouseholdMales5564 CHAR(1),
	HouseholdFemales5564 CHAR(1),
	HouseholdUnknownGender5564 CHAR(1),
	HouseholdMales6574 CHAR(1),
	HouseholdFemales6574 CHAR(1),
	HouseholdUnknownGender6574 CHAR(1),
	HouseholdMales75Plus CHAR(1),
	HouseholdFemales75Plus CHAR(1),
	HouseholdUnknownGender75Plus CHAR(1),
	ChildrenMale0002 CHAR(1),
	ChildrenFemale0002 CHAR(1),
	ChildrenUnknownGender0002 CHAR(1),
	ChildrenMale0305 CHAR(1),
	ChildrenFemale0305 CHAR(1),
	ChildrenUnknownGender0305 CHAR(1),
	ChildrenMale0610 CHAR(1),
	ChildrenFemale0610 CHAR(1),
	ChildrenUnknownGender0610 CHAR(1),
	ChildrenMale1115 CHAR(1),
	ChildrenFemale1115 CHAR(1),
	ChildrenUnknownGender1115 CHAR(1),
	ChildrenMale1617 CHAR(1),
	ChildrenFemale1617 CHAR(1),
	ChildrenUnknownGender1617 CHAR(1),
	FirstIndividualFirstName VARCHAR(10),
	FirstIndividualMiddleInitial CHAR(1),
	FirstIndividualGender CHAR(1),
	SecondIndividualFirstName VARCHAR(10),
	SecondIndividualMiddleInitial CHAR(1),
	SecondIndividualGender CHAR(1),
	BankCardHolder CHAR(1),
	GasDeptRetailCardHolder CHAR(1),
	TravelEntertainmentCardHolder CHAR(1),
	CreditCardHolderUnknownType CHAR(1),
	PremiumCardHolder CHAR(1),
	UpscaleDeptStoreCardHolder CHAR(1),
	RetailPurchMembershipWarehouse CHAR(1),
	RetailPurchCatalogShowroomRetailBuyer CHAR(1),
	RetailPurchMainStreetRetail CHAR(1),
	RetailPurchHighVolumeLowEndDeptStoreBuyer CHAR(1),
	RetailPurchStandardRetail CHAR(1),
	RetailPurchSportingGoods CHAR(1),
	RetailPurchSpecialtyApparel CHAR(1),
	RetailPurchSpecialty CHAR(1),
	RetailPurchComputerElectronicsBuyers CHAR(1),
	RetailPurchFurnitureBuyers CHAR(1),
	RetailPurchHomeOfficeSupply CHAR(1),
	RetailPurchHomeImprovement CHAR(1),
	RetailPurchUpscaleRetailHighEnd CHAR(1),
	RetailPurchUpscaleSpecialtyTravelPersonalSvc CHAR(1),
	RetailPurchFinSvcsBank CHAR(1),
	RetailPurchFinSvcsInstallCredit CHAR(1),
	RetailPurchOilCompany CHAR(1),
	RetailPurchFinSvcsInsurance CHAR(1),
	RetailPurchTVMailOrder CHAR(1),
	RetailPurchGrocery CHAR(1),
	RetailPurchMisc CHAR(1),
	CurrentInd CHAR(1) NOT NULL,	--Y/N to indicate whether this is the latest record for a particular member
	DateLoaded DateTime NOT NULL,
	FileLoaded VARCHAR(256) NOT NULL,
 CONSTRAINT [PK_ACXIOM_RAW_DATA] PRIMARY KEY CLUSTERED 
(
	FacetsMemberID ASC,
	FileLoaded ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


-- Revoking Access to the Table to HPXR DataReader 
--GRANT SELECT ON stage.ACXIOM_RAW_DATA TO [PACIFICSOURCE\IT-Business Intelligence&Government Programs];
--REVOKE SELECT ON stage.ACXIOM_RAW_DATA TO [PACIFICSOURCE\IT-Business Intelligence&Government Programs];
--DENY SELECT ON stage.ACXIOM_RAW_DATA TO [PACIFICSOURCE\IT-Business Intelligence&Government Programs];
--DENY SELECT ON dbo.vwACXIOM_RAW_DATA TO [PACIFICSOURCE\IT-Business Intelligence&Government Programs];
--DENY SELECT ON stage.ACXIOM_RAW_DATA TO [PACIFICSOURCE\Analytics];
--GO

--Select * From sys.database_permissions Where type = 'SL'

USE HPXR
GO

IF OBJECT_ID('dbo.vwACXIOM_RAW_DATA ') IS NOT NULL Drop View dbo.vwACXIOM_RAW_DATA ;
GO

CREATE VIEW dbo.vwACXIOM_RAW_DATA 
AS 
SELECT 
	[MEM_KEY]
      --,[FirstName]
      --,[MiddleInitial]
      --,[LastName]
      --,[AddressLine1]
      --,[AddressLine2]
      ,[City]
      ,[StateCode]
      ,[PostalCode]
      ,[MasterMemberID]
      ,[BusinessSegment]
      ,[FacetsMemberID]
      ,[AllergyRelatedInterest]
      ,[ArthritisMobilityInterest]
      ,[CholesterolFocus]
      ,[DiabeticInterest]
      ,CASE WHEN [DisabledInterest] = 'Y' THEN '1' ELSE [DisabledInterest] END AS DisabledInterest
      ,[HomeopathicInterest]
      ,[OrganicFocus]
      ,[OrthopedicInterest]
      ,[SeniorNeedsInterest]
      ,[BuyingChannelPrefPropensityScoreInternet]
      ,[BuyingChannelPrefPropensityScoreMail]
      ,[BuyingChannelPrefPropensityScorePhone]
      ,[MediaChannelUsageInternet]
      ,[MediaChannelUsageCellPhone]
      ,[MediaChannelUsagePrimetimeTV]
      ,[MediaChannelUsageDaytimeTV]
      ,[MediaChannelUsageOutdoor]
      ,[MediaChannelUsageYellowpages]
      ,[MediachannelUsageRadio]
      ,[MediaChannelUsageMagazine]
      ,[MediaChannelUsageNewspaper]
      ,[AntiAging]
      ,[Cardiac]
      ,[DietWeightLoss]
      ,[FemaleWellness]
      ,[GreenProducts]
      ,[JointMobility]
      ,[MedSupplies]
      ,[MedSuppliesAllergyRelated]
      ,[MedSuppliesAlternativeMedicine]
      ,[MedSuppliesArthritisMobility]
      ,[MedSuppliesDiabetic]
      ,[MedSuppliesOrthopedic]
      ,[MedSuppliesSeniorNeeds]
      ,[MedSuppliesSightRelated]
      ,[MedSuppliesSunProtection]
      ,[NewAge]
      ,[NutraceuticalsVitamins]
      ,[PotencyProstate]
      ,[VitaminsNutrition]
      ,[WeightGainMuscleBuilding]
      ,[SmokingTobacco]
      ,[InternetOnlineServiceUser]
      ,[ExerciseHealthGrouping]
      ,[HomePropertyTypeDetail]
      ,[HomeYearBuiltActual]
      ,[OccupationFirstIndividual]
      ,[HomeOwnerRenter]
      ,[HomeLengthofResidence]
      ,[DwellingType]
      ,[MaritalStatus]
      ,[BaseRecordVerificationDate]
      ,[MailOrderBuyer]
      ,[AgeTwoYearIncrementsFirstIndividual]
      ,[AgeTwoYearIncrementsSecondIndividual]
      ,[MailOrderResponder]
      ,[PresenceChildrenNew]
      ,[AgeTwoYearIncrementsInputIndividual]
      ,[NumberAdults]
      ,[OccupationInputIndividual]
      ,[InfoBasePositiveMatchIndicator]
      ,[NumberSources]
      ,[EstimatedHouseholdIncome]
      ,[EstimatedHomeMarketValue]
      ,[VehicleNumberOwned]
      ,[VehicleDominantLifestyleIndicator]
      ,[OnlinePurchasingIndicator]
      ,[GenderInputIndividual]
      ,[OverallMatchIndicator]
      ,[RetailLastActivityDate]
      ,[RetailPurchMostFrequentCategory]
      ,[EducationFirstIndividual]
      ,[EducationSecondIndividual]
      ,[EducationInputIndividual]
      ,[SuppressionMailDMA]
      ,[LifestageClusterCode]
      ,[LifestageClusterCodePrecisionLevel]
      ,[LifestageInsuranceGrpClusterCode]
      ,[LifestageInsuranceGrpClusterCodePrecisionLevel]
      ,[NumberofChildren100Pct]
      ,[NumberofChildren100PctPrecisionLevel]
      ,[TruckOwner]
      ,[MotorcycleOwner]
      ,[RVOwner]
      ,[MailOrderApparelFemale]
      ,[MailOrderApparelJewelry]
      ,[MailOrderApparelMaleApparel]
      ,[MailOrderApparelPlusSizeWomensClothing]
      ,[MailOrderApparelTeenFashion]
      ,[MailOrderApparelUnknownType]
      ,[MailOrderArtAntique]
      ,[MailOrderArtsandCrafts]
      ,[MailOrderAutoSupplies]
      ,[MailOrderBeauty]
      ,[MailOrderBook]
      ,[MailOrderChildrensMerchandise]
      ,[MailOrderCollectible]
      ,[MailOrderComputerSoftware]
      ,[MailOrderElectronic]
      ,[MailOrderEquestrian]
      ,[MailOrderFood]
      ,[MailOrderGeneralGiftsMerchandise]
      ,[MailOrderGift]
      ,[MailOrderHealth]
      ,[MailOrderHomeFurnishingDecorating]
      ,[MailOrderMerchandiseHighTicket]
      ,[MailOrderMerchandiseLowTicket]
      ,[MailOrderMusic]
      ,[MailOrderGardening]
      ,[MailOrderHuntingFishing]
      ,[MailOrderPetSupplies]
      ,[MailOrderSportsGolf]
      ,[MailOrderSports]
      ,[MailOrderTravel]
      ,[MailOrderVideoDVD]
      ,[HouseholdMales1824]
      ,[HouseholdFemales1824]
      ,[HouseholdUnknownGender1824]
      ,[HouseholdMales2534]
      ,[HouseholdFemales2534]
      ,[HouseholdUnknownGender2534]
      ,[HouseholdMales3544]
      ,[HouseholdFemales3544]
      ,[HouseholdUnknownGender3544]
      ,[HouseholdMales4554]
      ,[HouseholdFemales4554]
      ,[HouseholdUnknownGender4554]
      ,[HouseholdMales5564]
      ,[HouseholdFemales5564]
      ,[HouseholdUnknownGender5564]
      ,[HouseholdMales6574]
      ,[HouseholdFemales6574]
      ,[HouseholdUnknownGender6574]
      ,[HouseholdMales75Plus]
      ,[HouseholdFemales75Plus]
      ,[HouseholdUnknownGender75Plus]
      ,[ChildrenMale0002]
      ,[ChildrenFemale0002]
      ,[ChildrenUnknownGender0002]
      ,[ChildrenMale0305]
      ,[ChildrenFemale0305]
      ,[ChildrenUnknownGender0305]
      ,[ChildrenMale0610]
      ,[ChildrenFemale0610]
      ,[ChildrenUnknownGender0610]
      ,[ChildrenMale1115]
      ,[ChildrenFemale1115]
      ,[ChildrenUnknownGender1115]
      ,[ChildrenMale1617]
      ,[ChildrenFemale1617]
      ,[ChildrenUnknownGender1617]
      ,[FirstIndividualFirstName]
      ,[FirstIndividualMiddleInitial]
      ,[FirstIndividualGender]
      ,[SecondIndividualFirstName]
      ,[SecondIndividualMiddleInitial]
      ,[SecondIndividualGender]
      ,[BankCardHolder]
      ,[GasDeptRetailCardHolder]
      ,[TravelEntertainmentCardHolder]
      ,[CreditCardHolderUnknownType]
      ,[PremiumCardHolder]
      ,[UpscaleDeptStoreCardHolder]
      ,[RetailPurchMembershipWarehouse]
      ,[RetailPurchCatalogShowroomRetailBuyer]
      ,[RetailPurchMainStreetRetail]
      ,[RetailPurchHighVolumeLowEndDeptStoreBuyer]
      ,[RetailPurchStandardRetail]
      ,[RetailPurchSportingGoods]
      ,[RetailPurchSpecialtyApparel]
      ,[RetailPurchSpecialty]
      ,[RetailPurchComputerElectronicsBuyers]
      ,[RetailPurchFurnitureBuyers]
      ,[RetailPurchHomeOfficeSupply]
      ,[RetailPurchHomeImprovement]
      ,[RetailPurchUpscaleRetailHighEnd]
      ,[RetailPurchUpscaleSpecialtyTravelPersonalSvc]
      ,[RetailPurchFinSvcsBank]
      ,[RetailPurchFinSvcsInstallCredit]
      ,[RetailPurchOilCompany]
      ,[RetailPurchFinSvcsInsurance]
      ,[RetailPurchTVMailOrder]
      ,[RetailPurchGrocery]
      ,[RetailPurchMisc]
      ,[CurrentInd]
      ,[DateLoaded]
      ,[FileLoaded]
From HPXR_STAGE.stage.ACXIOM_RAW_DATA;
GO

-- Setting the SQL Security
--CREATE ROLE View_Acxiom;
GO
--GRANT SELECT ON stage.ACXIOM_RAW_DATA TO View_Acxiom;
--GRANT SELECT ON dbo.vwACXIOM_RAW_DATA TO View_Acxiom;
GO
--sp_addrolemember View_Acxiom,[PACIFICSOURCE\e0698];
--sp_addrolemember View_Acxiom,[PACIFICSOURCE\IT-Business Intelligence&Government Programs];
GO

USE HPXR_STAGE
GO
GRANT SELECT ON stage.ACXIOM_RAW_DATA TO [PACIFICSOURCE\e0125];
GO



/*

Truncate Table [HPXR_STAGE].[stage].[ACXIOM_RAW_DATA]

Testing:

Select Count(*) From [stage].[ACXIOM_RAW_DATA]

Select * From [stage].[ACXIOM_RAW_DATA] Where FacetsMemberID = '122349092-00'

Select * From [stage].[ACXIOM_RAW_DATA] Where LastName = 'Pilsworth'

Select * From HPXR.dbo.vwACXIOM_RAW_DATA
Select * From HPXR_STAGE.[stage].[ACXIOM_RAW_DATA]

Select DisabledInterest,Count(*) From HPXR.dbo.vwACXIOM_RAW_DATA Group By DisabledInterest

-- Post ETL SQL
Update AcxiomOld
Set [CurrentInd] = 'N'
From [stage].[ACXIOM_RAW_DATA] AS AcxiomOld
	Inner Join [stage].[ACXIOM_RAW_DATA] AS AcxiomNew
		ON AcxiomOld.[FacetsMemberID] = AcxiomNew.[FacetsMemberID]
			AND AcxiomOld.[DateLoaded] < AcxiomNew.[DateLoaded];

-- Testing Update parms
Select 
	AcxiomOld.FacetsMemberID
	,AcxiomOld.[FileLoaded]
	,AcxiomOld.[DateLoaded]
	,AcxiomOld.[CurrentInd]
	,AcxiomNew.FacetsMemberID
	,AcxiomNew.[FileLoaded]
	,AcxiomNew.[DateLoaded]
	,AcxiomNew.[CurrentInd]
From [stage].[ACXIOM_RAW_DATA] AS AcxiomOld
	Inner Join [stage].[ACXIOM_RAW_DATA] AS AcxiomNew
		ON AcxiomOld.[FacetsMemberID] = AcxiomNew.[FacetsMemberID]
			AND AcxiomOld.[DateLoaded] < AcxiomNew.[DateLoaded]



Select BaseRecordVerificationDate, count(*) 
From [stage].[ACXIOM_RAW_DATA]
Group By BaseRecordVerificationDate
Order By BaseRecordVerificationDate DESC

Select RetailLastActivityDate, count(*) 
From [stage].[ACXIOM_RAW_DATA]
Group By RetailLastActivityDate
Order By RetailLastActivityDate DESC

Old Schema:

	--InfoBasePositiveMatchIndicator CHAR(1),
	--NumberSources CHAR(2),
	--OverallMatchIndicator CHAR(1),
	--SuppressionMailDMA CHAR(1),
	--LifestageClusterCode CHAR(2),
	--LifestageClusterCodePrecisionLevel CHAR(1),
	--LifestageInsuranceGrpClusterCode CHAR(3),
	--LifestageInsuranceGrpClusterCodePrecisionLevel CHAR(1),
	--EstimatedHouseholdIncome CHAR(1),
	--HouseholdFemales1824 CHAR(1),
	--HouseholdFemales2534 CHAR(1),
	--HouseholdFemales3544 CHAR(1),
	--HouseholdFemales4554 CHAR(1),
	--HouseholdFemales5564 CHAR(1),
	--HouseholdFemales6574 CHAR(1),
	--HouseholdFemales75Plus CHAR(1),
	--HouseholdMales1824 CHAR(1),
	--HouseholdMales2534 CHAR(1),
	--HouseholdMales3544 CHAR(1),
	--HouseholdMales4554 CHAR(1),
	--HouseholdMales5564 CHAR(1),
	--HouseholdMales6574 CHAR(1),
	--HouseholdMales75Plus CHAR(1),
	--HouseholdUnknownGender1824 CHAR(1),
	--HouseholdUnknownGender2534 CHAR(1),
	--HouseholdUnknownGender3544 CHAR(1),
	--HouseholdUnknownGender4554 CHAR(1),
	--HouseholdUnknownGender5564 CHAR(1),
	--HouseholdUnknownGender6574 CHAR(1),
	--HouseholdUnknownGender75Plus CHAR(1),
	--AgeTwoYearIncrementsFirstIndividual CHAR(2),
	--AgeTwoYearIncrementsSecondIndividual CHAR(2),
	--AgeTwoYearIncrementsInputIndividual CHAR(2),
	--BuyingChannelPrefPropensityScoreInternet CHAR(2),
	--BuyingChannelPrefPropensityScoreMail CHAR(2),
	--BuyingChannelPrefPropensityScorePhone CHAR(2),
	--MediaChannelUsageInternet CHAR(2),
	--MediaChannelUsageCellPhone CHAR(2),
	--MediaChannelUsagePrimetimeTV CHAR(2),
	--MediaChannelUsageDaytimeTV CHAR(2),
	--MediaChannelUsageOutdoor CHAR(2),
	--MediaChannelUsageYellowpages CHAR(2),
	--MediachannelUsageRadio CHAR(2),
	--MediaChannelUsageMagazine CHAR(2),
	--MediaChannelUsageNewspaper CHAR(2),
	--AllergyRelatedInterest CHAR(1),
	--ArthritisMobilityInterest CHAR(1),
	--CholesterolFocus CHAR(1),
	--DiabeticInterest CHAR(1),
	--DisabledInterest CHAR(1),
	--HomeopathicInterest CHAR(1),
	--OrganicFocus CHAR(1),
	--OrthopedicInterest CHAR(1),
	--SeniorNeedsInterest CHAR(1),
	--InternetOnlineServiceUser CHAR(1),
	--MotorcycleOwner CHAR(1),
	--RVOwner CHAR(1),
	--TruckOwner CHAR(1),
	--VehicleNumberOwned CHAR(1),
	--VehicleDominantLifestyleIndicator CHAR(1),
	--OccupationInputIndividual CHAR(1),
	--GenderInputIndividual CHAR(1),
	--EducationInputIndividual CHAR(1),
	--NumberofChildren100Pct CHAR(1),
	--NumberofChildren100PctPrecisionLevel CHAR(1),
	--ChildrenFemale0002 CHAR(1),
	--ChildrenFemale0305 CHAR(1),
	--ChildrenFemale0610 CHAR(1),
	--ChildrenFemale1115 CHAR(1),
	--ChildrenFemale1617 CHAR(1),
	--ChildrenMale0002 CHAR(1),
	--ChildrenMale0305 CHAR(1),
	--ChildrenMale0610 CHAR(1),
	--ChildrenMale1115 CHAR(1),
	--ChildrenMale1617 CHAR(1),
	--ChildrenUnknownGender0002 CHAR(1),
	--ChildrenUnknownGender0305 CHAR(1),
	--ChildrenUnknownGender0610 CHAR(1),
	--ChildrenUnknownGender1115 CHAR(1),
	--ChildrenUnknownGender1617 CHAR(1),
	--OccupationFirstIndividual CHAR(1),
	--MaritalStatus CHAR(1),
	--FirstIndividualFirstName VARCHAR(10),
	--FirstIndividualMiddleInitial CHAR(1),
	--FirstIndividualGender CHAR(1),
	--SecondIndividualFirstName VARCHAR(10),
	--SecondIndividualMiddleInitial CHAR(1),
	--SecondIndividualGender CHAR(1),
	--BaseRecordVerificationDate VARCHAR(10),
	--PresenceChildrenNew CHAR(1),
	--NumberAdults CHAR(1),
	--EducationFirstIndividual CHAR(1),
	--EducationSecondIndividual CHAR(1),
	--SmokingTobacco CHAR(1),
	--ExerciseHealthGrouping CHAR(1),
	--HomePropertyTypeDetail CHAR(1),
	--HomeYearBuiltActual CHAR(4),
	--HomeOwnerRenter CHAR(1),
	--HomeLengthofResidence CHAR(2),
	--DwellingType CHAR(1),
	--EstimatedHomeMarketValue CHAR(1),
	--AntiAging CHAR(1),
	--Cardiac CHAR(1),
	--DietWeightLoss CHAR(1),
	--FemaleWellness CHAR(1),
	--GreenProducts CHAR(1),
	--JointMobility CHAR(1),
	--MedSupplies CHAR(1),
	--MedSuppliesAllergyRelated CHAR(1),
	--MedSuppliesAlternativeMedicine CHAR(1),
	--MedSuppliesArthritisMobility CHAR(1),
	--MedSuppliesDiabetic CHAR(1),
	--MedSuppliesOrthopedic CHAR(1),
	--MedSuppliesSeniorNeeds CHAR(1),
	--MedSuppliesSightRelated CHAR(1),
	--MedSuppliesSunProtection CHAR(1),
	--NewAge CHAR(1),
	--NutraceuticalsVitamins CHAR(1),
	--PotencyProstate CHAR(1),
	--VitaminsNutrition CHAR(1),
	--WeightGainMuscleBuilding CHAR(1),
	--MailOrderApparelFemale CHAR(1),
	--MailOrderApparelJewelry CHAR(1),
	--MailOrderApparelMaleApparel CHAR(1),
	--MailOrderApparelPlusSizeWomensClothing CHAR(1),
	--MailOrderApparelTeenFashion CHAR(1),
	--MailOrderApparelUnknownType CHAR(1),
	--MailOrderArtAntique CHAR(1),
	--MailOrderArtsandCrafts CHAR(1),
	--MailOrderAutoSupplies CHAR(1),
	--MailOrderBeauty CHAR(1),
	--MailOrderBook CHAR(1),
	--MailOrderChildrensMerchandise CHAR(1),
	--MailOrderCollectible CHAR(1),
	--MailOrderComputerSoftware CHAR(1),
	--MailOrderElectronic CHAR(1),
	--MailOrderEquestrian CHAR(1),
	--MailOrderFood CHAR(1),
	--MailOrderGardening CHAR(1),
	--MailOrderGeneralGiftsMerchandise CHAR(1),
	--MailOrderGift CHAR(1),
	--MailOrderHealth CHAR(1),
	--MailOrderHomeFurnishingDecorating CHAR(1),
	--MailOrderHuntingFishing CHAR(1),
	--MailOrderMerchandiseHighTicket CHAR(1),
	--MailOrderMerchandiseLowTicket CHAR(1),
	--MailOrderMusic CHAR(1),
	--MailOrderPetSupplies CHAR(1),
	--MailOrderSports CHAR(1),
	--MailOrderSportsGolf CHAR(1),
	--MailOrderTravel CHAR(1),
	--MailOrderVideoDVD CHAR(1),
	--MailOrderBuyer CHAR(1),
	--MailOrderResponder CHAR(1),
	--BankCardHolder CHAR(1),
	--CreditCardHolderUnknownType CHAR(1),
	--GasDepartmentRetailCardHolder CHAR(1),
	--PremiumCardHolder CHAR(1),
	--TravelEntertainmentCardHolder CHAR(1),
	--UpscaleDeptStoreCardHolder CHAR(1),
	--OnlinePurchasingIndicator CHAR(1),
	--RetailLastActivityDate CHAR(8),
	--RetailPurchCatalogShowroomRetailBuyer CHAR(1),
	--RetailPurchComputerElectronicsBuyers CHAR(1),
	--RetailPurchFinSvcsBank CHAR(1),
	--RetailPurchFinSvcsInstallCredit CHAR(1),
	--RetailPurchFinSvcsInsurance CHAR(1),
	--RetailPurchFurnitureBuyers CHAR(1),
	--RetailPurchGrocery CHAR(1),
	--RetailPurchHighVolumeLowEndDeptStoreBuyer CHAR(1),
	--RetailPurchHomeImprovement CHAR(1),
	--RetailPurchHomeOfficeSupply CHAR(1),
	--RetailPurchMainStreetRetail CHAR(1),
	--RetailPurchMembershipWarehouse CHAR(1),
	--RetailPurchMisc CHAR(1),
	--RetailPurchOilCompany CHAR(1),
	--RetailPurchSpecialty CHAR(1),
	--RetailPurchSpecialtyApparel CHAR(1),
	--RetailPurchSportingGoods CHAR(1),
	--RetailPurchStandardRetail CHAR(1),
	--RetailPurchTVMailOrder CHAR(1),
	--RetailPurchUpscaleRetailHighEnd CHAR(1),
	--RetailPurchUpscaleSpecialtyTravelPersonalSvc CHAR(1),
	--RetailPurchMostFrequentCategory CHAR(2),


*/

