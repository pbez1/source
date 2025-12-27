param
(
    [string]$BenchmarkingSourceDirectory,
    [string]$LogFileDirectory
)

$ErrorActionPreference = "Stop"

try
{
    $logFileName = $MyInvocation.MyCommand.Name.Replace('.ps1', '') + "_" + (Get-Date -Format "yyyyMMdd_Hmmss") + ".txt"
    Start-Transcript -Path (Join-Path -Path $LogFileDirectory -ChildPath $logFileName) -IncludeInvocationHeader

    foreach($file in Get-ChildItem -Path $BenchmarkingSourceDirectory |
            Where-Object {$_.Name -like 'PACIFIC_SOURCE_BM_OUTPUT_HCG_*' -or `
                          $_.Name -like 'PACIFIC_SOURCE_BM_OUTPUT_HCG_AUDIT_*' -or `
                          $_.Name -like 'PACIFIC_SOURCE_BM_OUTPUT_HCG_BENEFIT_ADJ_*'} |
            Select FullName)
    {
        (Get-Content $file.FullName) -replace "`0", "" | 
            Set-Content -Path $file.FullName -Verbose
    }
}
catch
{
    echo $PSItem.Exception.Message
	echo $PSItem.Exception.StackTrace
}