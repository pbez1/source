param
(
    [string] $SourceDirectory,        # the directory to pull the source zip files from
    [string] $TargetDirectory,        # the directory the unzipped files should end up in
    [string] $FilesToLoadFileFilepath # the filepath to place the file that will contain a list of filenames and filepaths to potentially load
)

# set this variable so that the script stops on the first error otherwise Powershell scripts continue to execute past the error.
$ErrorActionPreference = "Stop"

try
{
	if (!$SourceDirectory.EndsWith("\"))
	{
		$SourceDirectory = $SourceDirectory + "\"
	}

	if (!$TargetDirectory.EndsWith("\"))
	{
		$TargetDirectory = $TargetDirectory + "\"
	}

	$FilesDirectory = $TargetDirectory + "Files\"
	$TempDirectory = $TargetDirectory + "temp\"

	if (!(Test-Path -Path $SourceDirectory))
	{
		Throw "Could not find source directory"
	}

	if (!(Test-Path -Path $TargetDirectory))
	{
		Throw "Could not find target directory"
	}

	if ($SourceDirectory -eq $TargetDirectory)
	{
		Throw "Source directory cannot be the same as the target directory as files in the source directory will be deleted."
	}

	# Clear items from the target directory
	Start-Job {
		param($path, $exclude) Remove-Item -Path $path -Recurse -Verbose
	} -ArgumentList ($TargetDirectory + "*") | Receive-Job -Wait

	# Create $TempDirectory
	Start-Job {
		param($path) New-Item -Path $path -ItemType Directory -Verbose
	} -ArgumentList $TempDirectory | Receive-Job -Wait

	# Create Files directory
	Start-Job {
		param($path) New-Item -Path $path -ItemType Directory -Verbose
	} -ArgumentList $FilesDirectory

	# Get all zip files from the source directory
	Get-ChildItem -Path $SourceDirectory | Where-Object Name -Like "*.zip" | Copy-Item -Destination $TempDirectory -Verbose

	# for each zip file found
	foreach ($item in Get-ChildItem -Path $TempDirectory | Where-Object Name -Like "*.zip" | Select FullName, Name)
	{
		# create an unzipped folder to place this item in
		$folderName = $TempDirectory + "\unzipped\"

		# unzip the file and place in the unzipped folder
		Start-Job {
			param($source, $target) 
			Expand-Archive -Path $source -DestinationPath $target -Verbose
			Remove-Item -Path $source
		} -ArgumentList $item.FullName, $folderName | Receive-Job -Wait

		#find the unzipped file
		$unzippedFile = Get-ChildItem -Path $folderName -Recurse -File | Select FullName, Name
		
		# create a new stream reader to read from the file
		$reader = New-Object -TypeName System.IO.StreamReader -ArgumentList ($unzippedFile.FullName)
		
		# skip the first line as it only contains column names
		$ignore = $reader.ReadLine()

		# using the second line, split the file based on the delimiter (;), get the second column's data, and remove any quotations around it to get the text date the file is for
		$dateText = $reader.ReadLine().Split([Char]";")[1].Replace("""", "")

		# clean up $reader as it's an instance of IDisposable
		$reader.Dispose()

		# parse the date and add a day to match the date this file should have been received from CVS
		[System.DateTime] $date = [System.DateTime]::Parse($dateText).AddDays(1)

		# create a new filename YYYYMMDD_SourceZipFileName_DataFileName for the unzipped file
		$newFilename = $date.ToString("yyyyMMdd") + "_" + $item.Name.Replace(".ZIP.ZIP", "") + "_" + $unzippedFile.Name + ".csv"

		# rename and move the unzipped file
		Start-Job {
			param($file, $destination)
			Move-Item -Path $file -Destination $destination -Force -Verbose
		} -ArgumentList $unzippedFile.FullName, ($FilesDirectory + $newFilename) | Receive-Job -Wait

		# clean up the unzipped folder so we don't have to handle multiple files residing in it at the same time
		Start-Job {
			param($path)
			Remove-Item -Path $path -Recurse -Verbose
		} -ArgumentList $folderName | Receive-Job -Wait
	} #end foreach

	# set header data for filename/path file
	Start-Job {
		param($FilesToLoadFileFilepath) Set-Content -Path $FilesToLoadFileFilepath -Value "Filename|Filepath" -Force -Verbose
	} -ArgumentList $FilesToLoadFileFilepath | Receive-Job -Wait

	# add file names and filepaths for files that may need to be loaded into the CVS table
	Start-Job {
		param($FilesDirectory, $FilesToLoadFileFilepath) 
		Get-ChildItem -Path $FilesDirectory | 
			ForEach-Object { 
				# add data to the file 
				Add-Content -Path $FilesToLoadFileFilepath -Value ($_.Name + "|" + $_.FullName) 
			}
	} -ArgumentList $FilesDirectory, $FilesToLoadFileFilepath | Receive-Job -Wait
}
catch
{
	echo $PSItem.Exception.Message
	echo $PSItem.Exception.StackTrace
}