; Needs the plug-ins and include file that the tests mount at runtime:
;   <plugins>/x86-unicode/ExtArch.dll, <plugins>/ExtFlat.dll, <include>/ext.nsh
Unicode true
!include "ext.nsh"

OutFile "runtime-plugins.exe"
RequestExecutionLevel user

Section
  DetailPrint "${EXT_MESSAGE}"

  ExtArch::_FindProcess "explorer.exe"
  Pop $0

  ExtFlat::_FindProcess "explorer.exe"
  Pop $0

  ; Built-in plug-ins must still be found next to the mounted ones.
  NSxfer::Transfer /URL "https://example.com" /LOCAL "$TEMP\nsis-test.html" /END
  Pop $0
SectionEnd
