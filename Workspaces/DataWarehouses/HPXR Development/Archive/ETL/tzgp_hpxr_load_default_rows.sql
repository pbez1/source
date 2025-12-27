
-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.BILLING_GRP_DIM
 
    WHERE BILLING_GRP_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.BILLING_GRP_DIM
            (BILLING_GRP_KEY,
             BILL_GRP_SRCKEY,
             BILL_GRP_ID,
             BILL_GRP_NAME,
             CLIENT_ID,
             CLIENT_NAME,
             ADDR_LN_1,
             ADDR_LN_2,
             ADDR_LN_3,
             CITY_NAME,
             STATE_CD,
             POSTAL_CD,
             COUNTY_NAME,
             COUNTRY_CD,
             PHONE_NUM,
             PHONE_EXT,
             FAX_NUM,
             FAX_EXT,
             EMAIL_ADDR,
             BILL_GRP_TYPE_CD,
             BILL_GRP_TYPE_DESC,
             BILL_GRP_STS_CD,
             BILL_GRP_STS_DESC,
             BILL_GRP_EFF_DT,
             BILL_GRP_TERM_DT,
             TERM_REAS_CD,
             TERM_REAS_DESC,
             BILL_GRP_RNSTMT_DT,
             BILL_GRP_CONV_DT,
             LIMIT_ADJ_MONTH,
             BILL_GRP_LANG_CD,
             BILL_GRP_LANG_DESC,
             EXT_ADDR_IND,
             MEDICARE_CONTRACT_IND,
             BILL_GRP_EIN,
             ERISA_PLAN_YR,
             SPLIT_BILL_IND,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              @lvcDefaultSrcKey,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              @lvcDefaultDate,
              @lvcDefaultDate,
              '',
              '',
              @lvcDefaultDate,
              @lvcDefaultDate,
              0,
              '',
              '',
              '',
              '',
              '',
              0,
              '',
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for BILLING_GRP_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END


-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.MEDICARE_EVENT_DIM
 
    WHERE MEDICARE_EVENT_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.MEDICARE_EVENT_DIM
            (MEDICARE_EVENT_KEY,
             MEDICARE_EVENT_CD,
             MEDICARE_EVENT_DESC,
             ELECTION_TYPE_CD,
             ELECTION_TYPE_DESC,
             RSKADJ_FACTOR_TYPE_CD,
             RSKADJ_FACTOR_TYPE_DESC,
             PREM_WITHHOLD_OPT_CD,
             PREM_WITHHOLD_OPT_DESC,
             PRIOR_COMRCL_OVER_RIDE_CD,
             PRIOR_COMRCL_OVER_RIDE_DESC,
             ENROLLMENT_SRC_CD,
             ENROLLMENT_SRC_DESC,
             RX_GROUP_CD,
             RX_GROUP_DESC,
             RX_BIN_CD,
             RX_BIN_DESC,
             RX_PCN_CD,
             RX_PCN_DESC,
             RX_COB_IND,
             RX_COB_BIN_CD,
             RX_COB_BIN_DESC,
             RX_COB_PCN_CD,
             RX_COB_PCN_DESC,
             SUBSIDY_LVL_CD,
             SUBSIDY_LVL_DESC,
             COPAY_CAT_CD,
             COPAY_CAT_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for MEDICARE_EVENT_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END

-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.MEDICARE_REGION_DIM
 
    WHERE MEDICARE_REGION_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.MEDICARE_REGION_DIM
            (MEDICARE_REGION_KEY,
             MEDICARE_STATE_CD,
             MEDICARE_STATE_DESC,
             MEDICARE_STATE_POSTAL_CD,
             MEDICARE_COUNTY_CD,
             MEDICARE_COUNTY_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for MEDICARE_REGION_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END

-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.MMR_DIM
 
    WHERE MMR_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.MMR_DIM
            (MMR_KEY,
             AGE_GRP_CD,
             AGE_GRP_DESC,
             OUT_AREA_IND,
             NEW_MCARE_BENFICRY_IND,
             MEDICAID_IND,
             PIP_DCG_CD,
             ADJ_RSN_CD,
             ADJ_RSN_DESC,
             CURR_MEDICAID_STS_CD,
             CURR_MEDICAID_STS_DESC,
             RISK_ADJUSTER_AGE_GRP_CD,
             RISK_ADJUSTER_AGE_GRP_DESC,
             RACE_CD,
             RACE_DESC,
             RA_FACTOR_TYPE_CD,
             RA_FACTOR_TYPE_DESC,
             ORIG_RSN_ENTITLEMENT_CD,
             ORIG_RSN_ENTITLEMENT_DESC,
             ENRLMT_SRC_CD,
             ENRLMT_SRC_DESC,
             PART_D_LOW_INC_CD,
             PART_D_LOW_INC_DESC,
             PART_D_LTERM_INST_CD,
             PART_D_LTERM_INST_DESC,
             MEMBERSHIP_STS_CD,
             MEMBERSHIP_STS_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for MMR_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END

-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.MMR_IND_DIM
 
    WHERE MMR_IND_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.MMR_IND_DIM
            (MMR_IND_KEY,
             PART_A_ENTITLEMENT_IND,
             PART_B_ENTITLEMENT_IND,
             HOSPICE_IND,
             ESRD_IND,
             AGED_DISABLED_MSP_IND,
             INSTITUTIONAL_IND,
             NURSING_HOME_CERT_IND,
             LONG_TERM_INST_IND,
             DEFAULT_IND,
             ESRD_MSP_IND,
             DE_MINIMIS_IND,
             FRAILITY_IND,
             LAG_IND,
             EMP_GRP_IND,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              '',
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for MMR_IND_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END

-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.MMR_MEMBER_DIM
 
    WHERE MMR_MEMBER_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.MMR_MEMBER_DIM
            (MMR_MEMBER_KEY,
             SURNAME,
             FIRST_INIT,
             SEX_CD,
             BIRTH_DT,
             EFF_DT,
             TERM_DT,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              '',
              @lvcDefaultDate,
              @lvcDefaultDate,
              @lvcDefaultDate,
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for MMR_MEMBER_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END

-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.PLAN_BENEFIT_DIM
 
    WHERE PLAN_BENEFIT_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.PLAN_BENEFIT_DIM
            (PLAN_BENEFIT_KEY,
             PLAN_BEN_PKG_CD,
             PLAN_BEN_PKG_DESC,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for PLAN_BENEFIT_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END

-- get row count from table where key is zero

   SELECT @lnRowCount = COUNT(*)
   
     FROM hpxradmin.RISK_ADJ_DIM
 
    WHERE RISK_ADJ_KEY = 0

-- check rowcount to decide whether to insert row

   IF @lnRowCount = 0
   BEGIN
   
-- insert default row

      INSERT INTO hpxradmin.RISK_ADJ_DIM
            (RISK_ADJ_KEY,
             HCC_CD,
             HCC_DESC,
             COEFF_RISK_FACTOR,
             INS_AUDIT_KEY,
             UPD_AUDIT_KEY) 
      VALUES (0,
              '',
              '',
              0,
              0,
              0)

-- set error code

      SELECT @lnError = @@ERROR

-- Check error code

      IF @lnError > 0 
      BEGIN

         RAISERROR ('ERROR: tzgp_hpxr_load_default_rows: Can not insert default row for RISK_ADJ_DIM.', 16, 1, @lnError)
         RETURN -1

      END

   END
