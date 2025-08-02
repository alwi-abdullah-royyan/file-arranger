@echo off
rem init
setlocal enabledelayedexpansion
set debug=0
if not exist tmpskip.ini echo. > tmpskip.ini
if not exist format.ini echo. > format.ini
if not exist whitelist.ini (
	echo bat > whitelist.ini
	echo log >> whitelist.ini
	echo ini >> whitelist.ini
)

rem Check disk space
for /f "delims=" %%a in ('WMIC LOGICALDISK where "DeviceID='%~d0'" get FreeSpace') do (
	if %%a GEQ 0 set freespace=%%a
)
set freespaceMB=!freespace:~0,-9!
if !freespaceMB! LSS 100 (
    echo Insufficient disk space! Available space: !freespaceMB! MB
    pause
	exit
)
echo -----categorizer-----
echo Available space: %freespaceMB% MB
echo press any key to execute the command.
pause>nul
echo __________________________
echo.
echo moving files...
echo DONT CLOSE THIS WINDOW
echo.

for /f "tokens=1,2 delims= " %%x in (format.ini) do ( 
	set "format=%%x"
	set "folder=%%y"
	if not exist !folder! mkdir !folder!
	if exist !format! for /f "delims=" %%a in ('dir /A-D-H /B !format!') do (
		set filename=%%a
		if exist "!filename!" if exist "!folder!\!filename!" (
			echo !folder!\!filename! already exists, Choose an action:
			echo 1. Overwrite
			echo 2. Delete
			echo 3. Skip
			set /p action=Enter choice:
			if !action!==1 (
				move "!filename!" "!folder!" 
			) else if !action!==2 (
				recycle !filename!
			) else (
				echo !filename! skipped!
				echo.
				echo !filename!>>tmpskip.ini
			)
		) else (
			move "!format!" "!folder!"
		)
		
		if not exist "!folder!\!filename!" ( 
			echo failed to move !filename!
			echo error moving !filename!>error.log
		) 
	)
)
echo complete
echo ____________________
echo checking files...
set whitelist=1
set dot=.
:start
	set lap=1
	for /f "delims=" %%x in ('dir /A-D-H /B') do (
		if !whitelist!==!lap! ( 
			set z=%%x
			for /f "delims=" %%y in (tmpskip.ini) do (
				set y=%%y
				if !y!==!z! (
					set /A whitelist=whitelist+1
					goto start
				)
			)
			set lap=2
			echo !z!>temp
			FOR %%? IN (temp) DO ( SET /A length=%%~z? - 2 )
			del temp
			goto check
		)
		set /a lap=lap+1
	)
	goto end
:check
	set check=!z:~-%lap%,1!
	if !lap!==!length! (
		set /A whitelist=whitelist+1
		goto start
	)
	if not !check!==!dot! (
		set /a lap=lap+1
		goto check
	)

	set /a lap=lap-1
	set format=!z:~-%lap%,99!
	
	for /f "delims=" %%x in (whitelist.ini) do (
		set y=%%x
		if !y!==!format! (
			set /A whitelist=whitelist+1
			goto start
		)
	)
	@REM check existing format
for /f "tokens=1,* delims= " %%x in (format.ini) do (
    set "y=%%x"
    if /i "!y!"=="*!format!" (
        echo Format !format! found in format.ini.
		set /A whitelist=whitelist+1
		pause
        goto start
    )
)


	
:found
cls
	echo new category found - !format!
	choice /c YN /n /m "press Y to move and N to add to ignore list: "
	if !errorlevel! equ 1 (
		goto add
	) else (
		goto ignore
	)
	goto found
	
:add
	echo where?
	set /p category=
	if exist !category! (
		move /-Y *.!format! !category!
		echo *.!format! !category!>>format.ini
		if exist *.!format! goto start
		
	) else (
		choice /c YN /n /m "category didnt exist^! do you want to make one^? y^/n: "
		if !errorlevel! equ 1 (
			mkdir !category! 
			move /-Y *!format! !category!
			echo *!format! !category!>>format.ini 
			if exist *.!format! goto start
		) else goto add
	)
	goto start
	
:ignore
	choice /c YN /n /m "ignore !format! format? y/Y"
	if !errorlevel! equ 1 (
		echo !format!>>whitelist.ini
	) else goto found
	goto start
:end
	if exist tmpskip.ini del tmpskip.ini
	echo Checking done!
	echo __________________________
	echo categorizing complete!
	pause
	exit
:error
	if exist tmpskip.ini del tmpskip.ini
	echo files failed to moved!
	echo __________________________
	pause
