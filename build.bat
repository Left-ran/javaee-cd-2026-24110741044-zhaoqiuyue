@echo off
setlocal enabledelayedexpansion
set M2=%USERPROFILE%\.m2\repository
set CP=%M2%\javax\servlet\javax.servlet-api\4.0.1\javax.servlet-api-4.0.1.jar
set CP=%CP%;%M2%\javax\servlet\jsp\javax.servlet.jsp-api\2.3.3\javax.servlet.jsp-api-2.3.3.jar
set CP=%CP%;%M2%\jstl\jstl\1.2\jstl-1.2.jar
set CP=%CP%;%M2%\mysql\mysql-connector-java\5.1.47\mysql-connector-java-5.1.47.jar
set CP=%CP%;%M2%\com\alibaba\druid\1.2.8\druid-1.2.8.jar
set CP=%CP%;%M2%\commons-dbutils\commons-dbutils\1.7\commons-dbutils-1.7.jar
set CP=%CP%;%M2%\org\apache\poi\poi\4.1.2\poi-4.1.2.jar
set CP=%CP%;%M2%\org\apache\poi\poi-ooxml\4.1.2\poi-ooxml-4.1.2.jar
set CP=%CP%;%M2%\junit\junit\4.13.2\junit-4.13.2.jar
set CP=%CP%;%M2%\org\hamcrest\hamcrest-core\1.3\hamcrest-core-1.3.jar

if exist target\classes rmdir /s /q target\classes
mkdir target\classes
set SRC=
for /r "src\main\java" %%f in (*.java) do set SRC=!SRC! "%%f"
for /r "src\test\java" %%f in (*.java) do set SRC=!SRC! "%%f"
javac -encoding UTF-8 -source 1.8 -target 1.8 -cp "%CP%" -d target\classes !SRC!
echo COMPILE_EXIT=%ERRORLEVEL%
if exist "src\main\resources" xcopy /Y /E /Q "src\main\resources\*" "target\classes\" >nul
if exist "target\classes\druid.properties" (echo DRUID_OK) else (echo DRUID_MISSING)
