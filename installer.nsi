Unicode true
Name "SecureVault X 5.0"
OutFile "dist\SecureVault-X-v5.0-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\SecureVault-X"
RequestExecutionLevel user
SetCompressor /SOLID lzma
Page instfiles
UninstPage uninstConfirm
UninstPage instfiles
Section "SecureVault X"
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  File /r "dist\SecureVault-X-v5.0-Portable\*"
  CreateDirectory "$SMPROGRAMS\SecureVault X"
  CreateShortcut "$SMPROGRAMS\SecureVault X\SecureVault X.lnk" "$INSTDIR\InstalledLaunch.cmd" "" "$INSTDIR\SecureVaultX.exe"
  CreateShortcut "$SMPROGRAMS\SecureVault X\Uninstall.lnk" "$INSTDIR\Uninstall.exe"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\SecureVaultX" "DisplayName" "SecureVault X 5.0 (educational prototype)"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\SecureVaultX" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\SecureVaultX" "DisplayVersion" "5.0"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\SecureVaultX" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\SecureVaultX" "NoRepair" 1
SectionEnd
Section "Uninstall"
  SetShellVarContext current
  Delete "$SMPROGRAMS\SecureVault X\SecureVault X.lnk"
  Delete "$SMPROGRAMS\SecureVault X\Uninstall.lnk"
  RMDir "$SMPROGRAMS\SecureVault X"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\SecureVaultX"
  ; Only generated package files are deleted. No recursive removal of user data.
  !include "dist\uninstall-files.nsh"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  ; Vaults in $LOCALAPPDATA\SecureVault-X\Vaults are intentionally retained.
SectionEnd
