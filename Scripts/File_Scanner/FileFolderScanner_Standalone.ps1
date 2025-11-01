#Requires -Version 5.1
# Windows 11 Compatible File and Folder Scanner - Standalone Version
# Updated for Windows 11 and PowerShell 5.1+
# No admin permissions required

# Bypass execution policy for this session only
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force

Clear-Host

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "    File & Folder Scanner - Standalone Version" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

# Configuration - Modify these variables as needed
$TargetFolder = Read-Host "Enter the folder path to scan (or press Enter for current directory)"

# Output configuration
Write-Host "`nOutput Configuration:" -ForegroundColor Cyan
Write-Host "1. Use default output directory (.\Output\)" -ForegroundColor White
Write-Host "2. Specify custom output directory" -ForegroundColor White
Write-Host "3. Specify full output file path" -ForegroundColor White
$OutputChoice = Read-Host "`nChoose output option (1-3, or press Enter for default)"

# Build output path based on user choice
$BaseDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$DefaultOutputRoot = Join-Path -Path $BaseDir -ChildPath 'Output'
$DefaultFileName = "FileFolderList_{0}.csv" -f (Get-Date -Format 'yyyyMMdd_HHmmss')

switch ($OutputChoice) {
    "2" {
        $CustomDir = Read-Host "Enter custom output directory path"
        if (-not (Test-Path -Path $CustomDir)) {
            try {
                New-Item -ItemType Directory -Path $CustomDir -Force | Out-Null
                Write-Host "Created directory: $CustomDir" -ForegroundColor Green
            } catch {
                Write-Error "Failed to create directory: $($_.Exception.Message)"
                Write-Host "Using default output directory instead." -ForegroundColor Yellow
                $CustomDir = $DefaultOutputRoot
            }
        }
        $OutputPath = Join-Path -Path $CustomDir -ChildPath $DefaultFileName
    }
    "3" {
        $OutputPath = Read-Host "Enter full output file path (including filename)"
        $OutputDir = Split-Path -Path $OutputPath -Parent
        if (-not (Test-Path -Path $OutputDir)) {
            try {
                New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
                Write-Host "Created directory: $OutputDir" -ForegroundColor Green
            } catch {
                Write-Error "Failed to create directory: $($_.Exception.Message)"
                Write-Host "Using default output directory instead." -ForegroundColor Yellow
                $OutputPath = Join-Path -Path $DefaultOutputRoot -ChildPath $DefaultFileName
            }
        }
    }
    default {
        # Default option (1 or empty)
        $OutputRoot = $DefaultOutputRoot
        if (-not (Test-Path -Path $OutputRoot)) {
            try {
                New-Item -ItemType Directory -Path $OutputRoot -Force | Out-Null
            } catch {
                Write-Error "Failed to create output directory: $($_.Exception.Message)"
                Write-Host "Using current directory instead." -ForegroundColor Yellow
                $OutputRoot = (Get-Location).Path
            }
        }
        $OutputPath = Join-Path -Path $OutputRoot -ChildPath $DefaultFileName
    }
}

# If no folder specified, use current directory
if ([string]::IsNullOrWhiteSpace($TargetFolder)) {
    $TargetFolder = Get-Location
}

# Validate target folder exists
if (-not (Test-Path -Path $TargetFolder -PathType Container)) {
    Write-Error "The specified folder does not exist: $TargetFolder"
    Write-Host "Press any key to exit..."
    if ($Host.Name -notmatch 'ISE') {
        try {
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        } catch {
            # Ignore if not supported
        }
    }
    exit 1
}

Write-Host "Scanning folder: $TargetFolder" -ForegroundColor Green
Write-Host "Output will be saved to: $OutputPath" -ForegroundColor Yellow

# Store original location
$OriginalLocation = Get-Location

try {
    # Change to target directory
    Set-Location -Path $TargetFolder
    
    Write-Host "`nScanning in progress..." -ForegroundColor Yellow
    
    # Get all items (files and folders) recursively
    $AllItems = Get-ChildItem -Path . -Recurse | Sort-Object FullName
    
    # Create CSV content
    $CsvContent = @()
    $CsvContent += "Type,Name,FullPath,Size,LastModified,Extension"
    
    $ItemCount = 0
    foreach ($Item in $AllItems) {
        $ItemCount++
        if ($ItemCount % 100 -eq 0) {
            Write-Progress -Activity "Processing items" -Status "Processed $ItemCount of $($AllItems.Count) items" -PercentComplete (($ItemCount / $AllItems.Count) * 100)
        }
        
        $ItemType = if ($Item.PSIsContainer) { "Folder" } else { "File" }
        $ItemSize = if ($Item.PSIsContainer) { "N/A" } else { $Item.Length.ToString() }
        $ItemExtension = if ($Item.PSIsContainer) { "N/A" } else { $Item.Extension }
        
        $CsvContent += "$ItemType,$($Item.Name),$($Item.FullName),$ItemSize,$($Item.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss')),$ItemExtension"
    }
    
    Write-Progress -Activity "Processing items" -Completed
    
    # Write to CSV file
    try {
        $CsvContent | Out-File -FilePath $OutputPath -Encoding UTF8
        Write-Host "`nScan completed successfully!" -ForegroundColor Green
        Write-Host "Total items found: $($AllItems.Count)" -ForegroundColor Cyan
        Write-Host "Files: $(($AllItems | Where-Object { -not $_.PSIsContainer }).Count)" -ForegroundColor Cyan
        Write-Host "Folders: $(($AllItems | Where-Object { $_.PSIsContainer }).Count)" -ForegroundColor Cyan
        Write-Host "Output saved to: $OutputPath" -ForegroundColor Yellow
        
        # Try to open the output file
        $OpenFile = Read-Host "`nWould you like to open the output file? (y/n)"
        if ($OpenFile -eq "y" -or $OpenFile -eq "Y") {
            try {
                Start-Process -FilePath $OutputPath
            } catch {
                Write-Host "Could not open file automatically. Please open manually: $OutputPath" -ForegroundColor Yellow
            }
        }
        
    } catch {
        Write-Error "Failed to write output file: $($_.Exception.Message)"
    }
    
} catch {
    Write-Error "An error occurred: $($_.Exception.Message)"
} finally {
    # Return to original location
    Set-Location -Path $OriginalLocation
}

Write-Host "`nPress any key to exit..."
if ($Host.Name -notmatch 'ISE') {
    try {
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    } catch {
        # Ignore if not supported
    }
}
