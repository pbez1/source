@echo on

rem =========================================================================
rem  Copy records from AIM flat file to CaseTrakker database and create authorizations.
rem =========================================================================

cd C:\Program Files\Microsoft SQL Server\80\Tools\Binn


rem ******************
rem **Global Varibles**
rem ******************

set myenvironment=\ProdQA
set myinterface=\AIM\PreAuth
set myserver=SPF-SV-QADVDB1\QA
set mytodatabase=casetrakker

set uncroot=\\Hackberry\datarepository%myenvironment%
set myflatfile=\Interfaces%myinterface%\pacificsource_certs_prod.txt
set logroot=\Interfaces%myinterface%\log
set coderoot=\\Hackberry\coderepository%myenvironment%\CaseTrakker\AIM\Package

net use t: /delete /yes
net use t: %uncroot%
t:
cd \Interfaces%myinterface%


if not exist %myflatfile% goto done



rem *******************
rem **Process PreAuth**
rem *******************

dtexec /FILE "%coderoot%\LoadAIMtoCaseTrakker.dtsx" /CONNECTION "AIM_flat_detail";"%myflatfile%" /CONNECTION "AIM_flat_header";"%myflatfile%" /CONNECTION CaseTrakker;"\"Data Source=%myserver%;Initial Catalog=%mytodatabase%;Provider=SQLNCLI10.1;Integrated Security=SSPI;Application Name=LoadAIMtoCaseTrakker-{C3B55DB2-2AD1-4ABB-835A-1A31C4902045};Auto Translate=False;\""  /CHECKPOINTING OFF  /REPORTING EWCDI 
if not %ERRORLEVEL% == 0 goto fail


rem *******************
rem **Clean up & exit**
rem *******************

del *.txt

:success
echo.
echo %myflatfile% transferred successfully to %mytodatabase% on %myserver%  %date% %time%
goto done

:fail
echo.
echo %myflatfile% transfer to %mytodatabase% failed on %myserver% With error %errorlevel%  %date% %time%
C:
net use t: /delete /yes
exit /b 1

:done
C:
net use t: /delete /yes
exit /b 0
