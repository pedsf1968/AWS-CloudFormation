# Copy files so S3

[CmdletBinding()]
param (
    [String]
    $bucket = "hawkfund-cloudformation",
    [String]
    $bucketKey = "",
    [String]
    $days = 1
)

# All project folders (numbered folders such as "19_NatGateway")
$resources = Get-ChildItem -Path $PSScriptRoot -Directory |
    Where-Object { $_.Name -match '^\d+_' } |
    Select-Object -ExpandProperty Name

foreach ($resource in $resources) {
    $files = $(Get-ChildItem -Path (Join-Path $PSScriptRoot $resource) -Filter *.yaml |where {$_.lastwritetime -gt (get-date).adddays(-$days)} | Select-Object Name)

    foreach ($f in $files) {
        $fileName =  $f.Name
        aws s3 cp (Join-Path $PSScriptRoot "$resource/$fileName") s3://$bucket/$resource/$fileName
    }
}

