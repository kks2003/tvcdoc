
rem del tvcsmall1.bin
..\sjasm.exe tvcsmall1.asm tvcsmall1.bin

@echo off
rem ep128emu -tvc
rem debug > page2 > upper left corner
rem l "tvcsmall1.bin" 0 19ef
rem ESC and 'run'
rem (or start from the debugger, but this results in error at exit:)
rem l "tvcsmall1.bin" 0 19ef
rem ;1a03
rem ESC

