epimgconv.exe -raw 0 -outfmt 50 -mode 9 -size 32 240 -nointerp 1 -dither 0 0 %1.bmp sidtvc.pic
copy %1.m64 sidfile.m64
sjasm -q sidtvc.src %1.BIN
tvctape -a 1 -c 1 -o %1.BIN %1.CAS
del sidtvc.pic
del sidfile.m64