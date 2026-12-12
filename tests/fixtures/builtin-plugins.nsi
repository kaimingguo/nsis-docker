; Uses every plug-in bundled in the image. Compile with -DANSI for an ANSI installer.
!ifdef ANSI
  Unicode false
  OutFile "builtin-plugins-ansi.exe"
!else
  Unicode true
  OutFile "builtin-plugins-unicode.exe"
!endif

RequestExecutionLevel user
InstallDir "$TEMP\nsis-test"

Section
  AccessControl::GrantOnFile "$INSTDIR" "(S-1-5-32-545)" "FullAccess"
  Pop $0

  nsProcess::_FindProcess "explorer.exe"
  Pop $0

  NSxfer::Transfer /URL "https://example.com" /LOCAL "$TEMP\nsis-test.html" /END
  Pop $0

  SimpleFC::IsFirewallEnabled
  Pop $0
  Pop $1

  SimpleSC::ExistsService "Spooler"
  Pop $0
SectionEnd
