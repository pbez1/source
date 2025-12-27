@echo on

rem cd C:\Program Files\Microsoft SQL Server\80\Tools\Binn

rem set spfserv=SPF-SV-BIQADB1
rem set interface=\MemberNameSearch
rem set myenvironment=\ProdQA

rem set package=\\Hackberry\CodeRepository%myenvironment%%interface%\Package


rem **********************
rem ** Populate Contact **
rem **********************

rem ----> Run package

D:
CD \Informatica\Commands
DTEXEC /FILE "D:\Informatica\Commands\PopulateContact.dtsx" /CONFIGFILE "D:\Informatica\Commands\PopulateContact.dtsConfig" >D:\Informatica\Commands\PopulateContact.log
if not %ERRORLEVEL% == 0 goto fail


rem ******************
rem ** End Of Job   **
rem ******************

:success
ECHO.
ECHO Populate Contact process finished successfully on %date% at %time%
goto done

:fail
ECHO.
ECHO Populate Contact process failed on %date% at %time% with error %errorlevel%
exit /b 1

:done
exit /b 0