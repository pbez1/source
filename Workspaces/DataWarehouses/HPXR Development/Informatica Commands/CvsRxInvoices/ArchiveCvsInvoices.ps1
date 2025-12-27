param
(
    [string] $InboundFromCaremarkDirectory,
    [string] $InformaticaSourceDirectory,
    [string] $InformaticaArchiveDirectory
)

# set this variable so that the script stops on the first error otherwise Powershell scripts continue to execute past the error.
$ErrorActionPreference = "Stop"

try
{
	if (!(Test-Path -Path $InboundFromCaremarkDirectory))
	{
		Throw "Could not find $InboundFromCaremarkDirectory"
	}

	if (!(Test-Path -Path $InformaticaSourceDirectory))
	{
		Throw "Could not find $InformaticaSourceDirectory"
	}

	if (!(Test-Path -Path $InformaticaArchiveDirectory))
	{
		Throw "Could not find $InformaticaArchiveDirectory"
	}

	# import in order to utilize .net zip functionality
	Add-Type -Assembly System.IO.Compression.FileSystem

	# archive original zip files by year in their original folder
	foreach ($zipfile in Get-ChildItem -Path $InboundFromCaremarkDirectory | Where-Object Name -Like '*.ZIP' | Select FullName, Name, Basename, Extension)
	{
		[System.IO.Compression.ZipArchive] $archive = [System.IO.Compression.ZipFile]::OpenRead($zipfile.FullName)

		# filter out where Length = 0 as these are directories
		foreach ($file in ($archive.Entries | Where-Object Length -GT 0))
		{

			[System.IO.StreamReader] $reader = New-Object -TypeName System.IO.StreamReader -ArgumentList $file.Open()

			# skip the first line as it only contains column headers
			$ignore = $reader.ReadLine()

			# using the second line, split the file based on the delimiter (;), get the second column's data, and remove any quotations around it to get the text date the file is for
			$dateText = $reader.ReadLine().Split([Char]";")[1].Replace("""", "")

			# parse the date and add a day to match the date this file should have been received from CVS
			$year = [System.DateTime]::Parse($dateText).Year

			# clean up $reader as it's an instance of IDisposable
			$reader.Dispose()
		}

		$archive.Dispose()

		$TargetPath = Join-Path -Path $InboundFromCaremarkDirectory -ChildPath $year

		# create the corresponding year directory for archiving this zip file if it doesn't exist
		if (!(Test-Path -Path $TargetPath))
		{
			Start-Job {
				param($InboundFromCaremarkDirectory, $year) New-Item -Path $InboundFromCaremarkDirectory -Name $year -ItemType Directory
			} -ArgumentList $InboundFromCaremarkDirectory, $year | Receive-Job -Wait
		}
		
		if (!(Test-Path -Path (Join-Path -Path $TargetPath -ChildPath $zipfile.Name)))
		{
			#place the zip file in the correct year folder
			Start-Job {
				param($zipfile, $TargetPath) Move-Item -Path $zipfile.FullName -Destination $TargetPath -Verbose
			} -ArgumentList $zipfile, $TargetPath | Receive-Job -Wait
		}
		else
		{
			$i = 1
			# while there is a file that already exists with the name filename_i, get the next value for i
			while (Test-Path -Path (Join-Path -Path $TargetPath -ChildPath ($zipfile.Basename + "_" + $i + $zipfile.Extension)))
			{
				$i = $i + 1
			}
			
			Start-Job {
				param($zipfile, $TargetPath, $i) Move-Item -Path $zipfile.FullName -Destination (Join-Path -Path $TargetPath -ChildPath ($zipfile.Basename + "_" + $i + $zipfile.Extension)) -Verbose
			} -ArgumentList $zipfile, $TargetPath, $i | Receive-Job -Wait
		}
	}

	# archive unzipped files on Informatica server

	# for each of the actual invoice files in the Informatica source directory
	foreach ($file in Get-ChildItem -Path $InformaticaSourceDirectory -File | Where-Object Name -Like "*.csv" | Select FullName, Name, Basename, Extension)
	{
		[System.IO.StreamReader] $reader = New-Object -TypeName System.IO.StreamReader -ArgumentList $file.FullName

		# skip the first line as it only contains column headers
		$ignore = $reader.ReadLine()

		# using the second line, split the file based on the delimiter (;), get the second column's data, and remove any quotations around it to get the text date the file is for
		$dateText = $reader.ReadLine().Split([Char]";")[1].Replace("""", "")

		# parse the date and add a day to match the date this file should have been received from CVS
		$year = [System.DateTime]::Parse($dateText).Year

		# clean up $reader as it's an instance of IDisposable
		$reader.Dispose()

		$TargetPath = Join-Path -Path $InformaticaArchiveDirectory -ChildPath $year

		# create the corresponding year directory for archiving this zip file if it doesn't exist
		if (!(Test-Path -Path $TargetPath))
		{
			Start-Job {
				param($InformaticaArchiveDirectory, $year) New-Item -Path $InformaticaArchiveDirectory -Name $year -ItemType Directory -Verbose
			} -ArgumentList $InformaticaArchiveDirectory, $year | Receive-Job -Wait
		}
		
		if (!(Test-Path -Path (Join-Path -Path $TargetPath -ChildPath $file.Name)))
		{
			#place the file in the correct year folder
			Start-Job {
				param($file, $TargetPath) Move-Item -Path $file.FullName -Destination $TargetPath -Verbose
			} -ArgumentList $file, $TargetPath | Receive-Job -Wait
		}
		else
		{
			$i = 1
			
			# while there is a file that already exists with the name filename_i, get the next value for i
			while (Test-Path -Path (Join-Path -Path $TargetPath -ChildPath ($file.Basename + "_" + $i + $file.Extension)))
			{
				$i = $i + 1
			}
			
			Start-Job {
				param($file, $TargetPath, $i) Move-Item -Path $file.FullName -Destination (Join-Path -Path $TargetPath -ChildPath ($file.Basename + "_" + $i + $file.Extension)) -Verbose
			} -ArgumentList $file, $TargetPath, $i | Receive-Job -Wait
		}
	}
}
catch 
{
	echo $PSItem.Exception.Message
	echo $PSItem.Exception.StackTrace
}