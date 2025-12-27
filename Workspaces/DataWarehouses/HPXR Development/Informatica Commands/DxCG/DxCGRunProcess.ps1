
$fileNameFullPath = '\\hackberry.pha.pacificsource.com\datarepository\Development\Interfaces\DxCG\Configuration Files\'+$args[0]
Write-Host     $fileNameFullPath

Invoke-Command -ComputerName "SPF-dxcg" -ScriptBlock {
    & 'C:\Program Files (x86)\Verscend\DxCG Intelligence 5.1.0\DxCG Intelligence Engine\dxcg.exe'  $using:fileNameFullPath > 'C:\DxCG Files\log.txt'
} -ConfigurationName DxCG