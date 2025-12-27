param
(
    [ValidateSet("load", "archive")]
    [string] $OperationType # use 'load" or "archive" 
)

# set this variable so that the script stops on the first error otherwise Powershell scripts continue to execute past the error.
$ErrorActionPreference = "Stop"

$SourceDirectory = "C:\Users\ETLA08\Desktop\DTRR\TestFiles\Files\"
$IndirectFilepath = "C:\Users\ETLA08\Desktop\DTRR\TestFiles\Files\FilesToLoad.txt"
$ArchiveLocation = "C:\Users\ETLA08\Desktop\DTRR\TestFiles\Archive"
$DummyFilepath = Join-Path -Path $SourceDirectory -ChildPath "Dummy.txt"

try
{
    # $OperationType = "load"
    if ($OperationType.ToLower().Equals("load"))
    {
        # create dummy file if needed
        if (!(Test-Path -Path $DummyFilepath))
	    {
            Start-Job {
                param($DummyFilepath) New-Item -Path $DummyFilepath -ItemType "file" -Verbose
            } -ArgumentList $DummyFilepath | Receive-Job -Wait
	    }

        # write actual files to indirect file list
        Start-Job {
            param($IndirectFilepath, $DummyFilepath) Set-Content -Path $IndirectFilepath -Value $DummyFilepath -Verbose
        }  -ArgumentList $IndirectFilepath, $DummyFilepath | Receive-Job -Wait

        # write actual files to indirect file list
        Start-Job {
            param($IndirectFilepath, $SourceDirectory)

            # write rest of the files
            foreach ($file in Get-ChildItem -Path $SourceDirectory | Where-Object Name -Like "*DTRRD*" | Select FullName)
            {
                # add data to the file 
                Add-Content -Path $IndirectFilepath -Value ($file.FullName) 
            }
        }  -ArgumentList $IndirectFilepath, $SourceDirectory | Receive-Job -Wait
    }
    
    # archive the files was selected instead
    else
    {
        # for each CMS file
        foreach ($file in Get-ChildItem -Path $SourceDirectory | Where-Object Basename -Like "*DTRRD*" | Select FullName, Name, Basename)
        { 
            # if the file does not exist in the archive directory
            if (!(Test-Path -Path (Join-Path -Path $ArchiveLocation -ChildPath $file.Name)))
	        {
                #place the file in the correct year folder
                Start-Job {
                    param($file, $ArchiveLocation) Move-Item -Path $file.FullName -Destination $ArchiveLocation -Verbose
                } -ArgumentList $file, $ArchiveLocation | Receive-Job -Wait
	        }
            # if the file exists in the archive directory, append an incremental number to the filename to avoid overwriting existing files
	        else
	        {
		        $i = 1
                $newFilename = $file.Name + "_" + $i
		
		        # while there is a file that already exists with the name filename_i, get the next value for i
		        while (Test-Path -Path (Join-Path -Path $ArchiveLocation -ChildPath $newFilename))
		        {
			        $i = $i + 1
                    $newFilename = $file.Name + "_" + $i
		        }
                    
                Start-Job {
                    param($SourceFilepath, $TargetFilepath) Move-Item -Path $SourceFilepath -Destination $TargetFilepath -Verbose
                } -ArgumentList $file.FullName, (Join-Path -Path $ArchiveLocation -ChildPath $newFilename) | Receive-Job -Wait
	        }
        }
    }
}
catch
{
	echo $PSItem.Exception.Message
	echo $PSItem.Exception.StackTrace
}