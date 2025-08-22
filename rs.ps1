Import-Module ThreadJob
function Write-CritialError     {param ([string]$Text);$esc = [char]27; Write-Host "$esc[5;37;41m $Text $esc[0m"}


function Does_FileExists {
        param ([Parameter(Mandatory = $true)]
        [string]$FilePath)
        if (Test-Path $FilePath) {Write-Host -f green "$FilePath ✔️" ;return $true} else {Write-Host -f red "$FilePath ❌" ;return $false}
}



$job1 = Start-ThreadJob -ScriptBlock { Write-CritialError "test" }
$job2 = Start-ThreadJob -ScriptBlock { Get-Random }

Wait-Job -Job $job1, $job2
Receive-Job -Job $job1
Receive-Job -Job $job2

$computers=@null
$computers = @("1.1.1.1", "1.1.1.1", "8.8.8.8")

$computers = @("1.1.1.1", "goggle.co.uk", "8.8.8.8")

$results = $computers | ForEach-Object -Parallel {
    Test-Connection -ComputerName $_ -Count 1
} -AsJob | Wait-Job | Receive-Job

$results

write-host "$($results.address.IPAddressToString) $($results.status)"
