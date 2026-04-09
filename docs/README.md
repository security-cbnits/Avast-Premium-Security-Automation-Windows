README before RUN:

============================================================================================================================

STEP-1: Open PowerShell as Administrator

STEP-2: Navigate to the script folder using the cd command

Example:
cd "C:\Users\user\Downloads\Avast premium security automation_testing\scripts"

STEP-3: Run the installation command:

powershell.exe -ExecutionPolicy Bypass -NoProfile -File ".\avast_install.ps1" 
-InstallerPath "C:\Users\user\Downloads\Avast premium security automation_testing\installer\avast_premium_security_setup_online.exe"

============================================================================================================================


IMPORTANT NOTES:

1. Make sure the Avast installer file is present in the correct path:
   C:\Users\user\Downloads\Avast premium security automation_testing\installer\

2. Script must be executed with Administrator privileges.

3. Internet connection is required for installation.

4. During installation, Avast services will start automatically.

5. The script will:
   - Install Avast Premium Security
   - Validate services and protection status
   - Print detailed logs

============================================================================================================================


EXAMPLE COMMAND:

powershell.exe -ExecutionPolicy Bypass -NoProfile -File ".\avast_install.ps1" 
-InstallerPath "C:\Users\user\Downloads\Avast premium security automation_testing\installer\avast_premium_security_setup_online.exe"

============================================================================================================================


EXPECTED OUTPUT:

- Installation started
- Installation completed
- Services running (Antivirus, Firewall, Tools)
- Real-time protection active
- Avast registered in Windows Security Center
- Final validation passed

============================================================================================================================