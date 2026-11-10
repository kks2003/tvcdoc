SJASMPATH=..
EMUPATH=/home/attila/.ep128emu/files
FILENAME=tvcsmall1
rm $EMUPATH/$FILENAME.bin
$SJASMPATH/sjasm $FILENAME.asm $EMUPATH/$FILENAME.bin
# rm $EMUPATH/$FILENAME.cas
# wine "TVCTape 0.4.exe" $EMUPATH/$FILENAME.bin $EMUPATH/$FILENAME.cas

# ep128emu -tvc
# debug > page2 > upper left corner
# l "tvcsmall1.bin" 0 19ef
# ESC and 'run'
# (or start from the debugger, but this results in error at exit:)
# l "tvcsmall1.bin" 0 19ef
# ;1a03
# ESC

