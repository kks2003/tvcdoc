tasm -80 -x -g3 -i -c -f00 hbf_p0.asm hbf_p0.rom
tasm -80 -x -g3 -i -c -f00 hbf_p1.asm hbf_p1.rom
tasm -80 -x -g3 -i -c -f00 hbf_p2.asm hbf_p2.rom
tasm -80 -x -g3 -i -c -fFF hbf_p3.asm hbf_p3.rom
copy hbf_p0.rom /B + hbf_p1.rom /B + hbf_p2.rom /B + hbf_p3.rom /B hbf.rom /B
del hbf_p?.rom
