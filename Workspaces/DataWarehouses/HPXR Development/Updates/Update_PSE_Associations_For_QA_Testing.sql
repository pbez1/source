

-- Updates to Source PSE table for QA testing:
Update PSE.dbo.Associations Set RenewalMonth = 'November' Where ClientID IN (43110,65855,1014157)
Update PSE.dbo.Associations Set RenewalMonth = 'June' Where ClientID = 33879
Update PSE.dbo.Associations Set RenewalMonth = 'August' Where ClientID = 69062
Update PSE.dbo.Associations Set RenewalMonth = 'January' Where ClientID IN (52169,14102,61616)
