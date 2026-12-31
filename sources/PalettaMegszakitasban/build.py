#!/usr/bin/env python3
"""A példák fordítása .CAS fájlba (sjasmplus kell):  python3 build.py"""
import pathlib, subprocess

here = pathlib.Path(__file__).resolve().parent
for src in sorted(here.glob("[0-9]_*.asm")):
    raw = src.with_suffix(".bin")
    subprocess.run(["sjasmplus", "--nologo", "--msg=war", f"--raw={raw}", src.name], cwd=here, check=True)
    prog = raw.read_bytes()
    raw.unlink()
    n, blokk = len(prog), len(prog) + 16
    f = bytearray(0x90)
    f[0] = 0x11                                             # puffertelt fájl
    f[2:4] = ((blokk + 127) // 128).to_bytes(2, "little")   # 128 bájtos blokkok száma
    f[4] = blokk % 128                                      # bájt az utolsó blokkban
    f[0x81] = 1                                             # program
    f[0x82:0x84] = n.to_bytes(2, "little")
    f[0x84] = 0xFF                                          # önindító
    f += prog
    f += bytes(-len(f) % 128)
    src.with_suffix(".CAS").write_bytes(f)
    print(src.with_suffix(".CAS").name, len(f), "bájt")
