# #POC 
# Get-InstalledModule | ForEach-Object {
#     $modulePath = $_.InstalledLocation
#     $installDate = (Get-Item $modulePath).CreationTime
#     [PSCustomObject]@{
#         Name        = $_.Name
#         Version     = $_.Version
#         InstallDate = $installDate
#     }
# }
#  Get-Module -ListAvailable | Where-Object { $_.Name -like "*thread*" }

Import-Module ThreadJob

$task1 = Start-ThreadJob -ScriptBlock {
    function Write-CriticalError {
        param ([string]$Text)
        $esc = [char]27
        "$esc[5;37;41m $Text $esc[0m"
    }
    Write-CriticalError "test"
    get=Write-CriticalError "new"   
}


$task2 = Start-ThreadJob -ScriptBlock {
    param($files)

    function Does_FileExists {
        param (
            [string]$FilePath
        )
        if (Test-Path $FilePath) {
            return "$FilePath ✔️"
        } else {
            return "$FilePath ❌"
        }
    }

    $allExist = $true
    foreach ($file in $files) {
        $file = $file.Trim()
        $result = Does_FileExists -FilePath $file
        Write-Output $result
        if ($result -like "*❌") {
            $allExist = $false
        }
    }
    Write-Output "All files exist: $allExist"
} -ArgumentList $requiredFiles

$task3= Start-ThreadJob -ScriptBlock {
    
}



cls
$global:requiredFiles = @("$PWD\_CPbenchmarking.csv", "$PWD\_CPcommands.txt")

Wait-Job -Job $task1, $task2

# Capture and display output
$results1 = Receive-Job -Job $task1
$results2 = Receive-Job -Job $task2

$results1 | ForEach-Object { Write-Host $_ }
$results2 | ForEach-Object { Write-Host $_ }

# Clean up
Remove-Job -Job $task1, $task2

