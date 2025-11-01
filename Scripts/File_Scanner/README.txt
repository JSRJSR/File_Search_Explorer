===============================================
    File & Folder Scanner - No Admin Required
===============================================

This package contains everything needed to run the File & Folder Scanner
without requiring administrator permissions.

FILES INCLUDED:
- FileFolderScanner_Standalone.ps1  (Main PowerShell script)
- Run_FileScanner.bat               (Easy-run batch file)
- README.txt                        (This file)

HOW TO USE:

Method 1 - Easy Run (Recommended):
1. Double-click "Run_FileScanner.bat"
2. Follow the on-screen prompts
3. No additional setup required!

Method 2 - Direct PowerShell:
1. Right-click "FileFolderScanner_Standalone.ps1"
2. Select "Run with PowerShell"
3. Follow the on-screen prompts

Method 3 - From Command Line:
1. Open Command Prompt or PowerShell
2. Navigate to this folder
3. Run: powershell -ExecutionPolicy Bypass -File "FileFolderScanner_Standalone.ps1"

FEATURES:
- Scans any folder for files and folders
- Exports results to CSV with detailed information
- Flexible output location options
- Progress indicator for large scans
- No admin permissions required
- Works on Windows 11 and Windows 10
- Automatically creates output directories
- Option to open results file when complete

TROUBLESHOOTING:
- If you get execution policy errors, use Method 1 (batch file)
- If PowerShell is not available, ensure Windows PowerShell is installed
- For network folders, ensure you have read access
- Large folders may take time to scan - be patient!

The script will create an "Output" folder in the same directory as the script
unless you specify a different location.

For support or questions, check the script comments or PowerShell help.
