<!-- TVC PDF -> Markdown | Forras: Z80_Assembly_Language_Subroutines_1983.pdf | Oldalak: 1-512 -->
<!-- Keszult: 2026-10-01 18:08:32 (Beagyazott OCR szovegbol kinyerve) -->

<!-- page:1 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:2 -->
Z80® **Assembly Language Subroutines**

---

<!-- page:3 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:4 -->
## Z80® Assembly Language Subroutines
Lance A. Leventhal Winthrop Saville 

OsbornejMcGraw- **Hill** Berkeley, California

---

<!-- page:5 -->
###### Disclaimer of Warranties and Limitation of Liabilities
The authors have taken due care in preparing this book and the programs in it, including research, development, and testing to ascertain their effectiveness. The authors and the publisher make no expressed or implied warranty of any kind with regard to these programs or the supplementary documentation in this book. In no event shall the authors or the publisher be liable for incidental or consequential damages in connection with or arising out of the furnishing, performance, or use of any of these programs. 

Z80 is a registered trademark of Zilog, Inc. 

ZID and ZSID are trademarks of Digital Research Corp. 

ED is a product of Digital Research Corp. 

IBM is a registered trademark of IBM. 

Teletype is a registered trademark of Teletype Corp. 

Published by Osborne/McGraw-Hill 2600 Tenth Street Berkeley, California 94710 U.S.A. 

For information on translations and book distributors outside of the U.S.A., please write to Osborne/ McGraw-Hill at the above address. 

###### Z80® ASSEMBLY LANGUAGE SUBROUTINES 

Copyright ©1983 by McGraw-Hill, Inc. All rights reserved. Printed in the United States of America. Except as permitted under the Copyright Act of 1976, no part of this publication may be reproduced or distributed in any form or by any means, or stored in a data base or retrieval system, without the prior written permission of the publisher, with the exception that the program listings may be entered, stored, and executed in a computer system, but they may not be reproduced for publication. 

1234567890 DODO 89876543 

ISBN 0-931988-91-8 

Cover by Jean Lake 

Text design by Paul Butzler

---

<!-- page:6 -->
#### Contents
- Preface Vll 

- 1 General Programming Methods 1 2 Implementing Additional Instructions and Addressing Modes 71 3 Common Programming Errors 139 Introduction to the Program Section 161 

- 4 Code Conversion 167 5 Array Manipulation and Indexing 195 6 Arithmetic 217 

- 7 Bit Manipulation and Shifts 267 

- 8 String Manipulation 288 

- 9 Array Operations 319 

- 10 Input/Output 356 

- 11 Interrupts 394 

- A Z80 Instruction Set Summary 433 

- B Programming Reference for the Z80 PIO Device 457 

C ASCII Character Set 463 Glossary 465 Index 489 

v

---

<!-- page:7 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:8 -->
##### Preface
This book is intended to serve as a source and a reference for the assembly language programmer. It contains an overview of assembly language programming for a particular microprocessor and a collection of useful subroutines. **In** the subroutines, a standard format, documentation package, and parameter passing techniques were used. The rules of the most popular assemblers have been followed, and the purpose, procedure, parameters, results, execution time, and memory usage of each routine have been described. 

The overview sections summarize assembly language programming for those who do not have the time or need for a complete textbook; the Assembly Language Programming series provides more extensive discussions. Chapter 1 introduces assembly language programming for the particular processor and summarizes the major features that make this processor different from other microprocessors and minicomputers. Chapter 2 shows how to implement instructions and addressing modes that are not explicitly available. Chapter 3 describes common programming errors. 

The collection of subroutines emphasizes common tasks that occur in many applications. These tasks include code conversion, array manipulation, arithmetic, bit manipulation, shifting functions, string manipulation, sorting, and searching. We have also provided examples ofIl 0 routines, interrupt service routines, and initialization routines for common family chips such as parallel interfaces, serial interfaces, and timers. You should be able to use these programs as subroutines in actual applications and as starting points for more complex programs. 

This book is intended for the person who wants to use assembly language immediately, rather than just learn about it. The reader could be 

- An engineer, technician, or programmer who must write assembly language programs for a design project. 

- A microcomputer user who wants to write an _110_ driver, a diagnostic program, a utility, or a systems program in assembly language. 

**vii**

---

<!-- page:9 -->
**viii** ZSO ASSEMBLY LANGUAGE SUBROUTINES 

- An experienced assembly language programmer who needs a quick review of techniques for a particular microprocessor. 

- A systems designer who needs a specific routine or technique for immediate use. 

- A high-level language programmer who must debug or optimize programs at the assembly level or must link a program written in a high-level language to one written in assembly language. 

- A maintenance programmer who must understand quickly how specific assembly language programs work. 

- A microcomputer owner who wants to understand the operating system for a particular computer or who wants to modify standard _110_ routines or systems programs. 

- A student, hobbyist, or teacher who wants to see examples of working assembly language programs. 

This book can also serve as a supplement for students of the Assembly Language Programming series. 

This book should save the reader time and effort. The reader should not have to write, debug, test, or optimize standard routines or search through a textbook for particular examples. The reader should instead be able to obtain easily the specific information, technique, or routine that he or she needs. This book has been organized and indexed for rapid use and reference. 

Obviously, a book with such an aim demands feedback from its readers. Although all the programs have been thoroughly tested and carefully documented, please inform the publisher if you find any errors. If you have suggestions for better methods or for additional topics, routines, programming hints, or index entries, please tell us about them. We have used our programming experience to develop this book, but your help is needed to improve it. We would greatly appreciate your comments, criticisms, and suggestions. 

###### NOMENCLATURE
We have used the following nomenclature in this book to describe the architecture of the Z80 processor, to specify operands, and to represent general values of numbers and addresses.

---

<!-- page:10 -->
PREFACE **ix** 

###### zao Architecture
###### _Byte-length registers include_ 

|A (accumulator)|R (refresh)|
|---|---|
|B|A'|
|C|S'|
|D|e|
|E|D'|
|H|E'|
|L|H'|
|F (flags)|L'|
|I (interrupt vector)|F|

Of these, the primary user registers are the first seven: A, B, C, D, E, H, and L. The I (interrupt vector) register contains the more significant byte (page number) of interrupt service addresses in Interrupt Mode 2. The R (refresh) register contains a memory refresh counter. The F (flag) register consists of a set of bits with independent functions and meanings, organized as shown in the following diagram: 

<!-- Start of picture text -->
7  6  5  4  3  2  o -Bit Number
I  S  I  Z  I  X  lAc!  X  !P/OI  N ! C  Processor Status Register F
f
Carry
Addl  Subtract
Parity  I  Overflow
Not Used (Logic I)
Auxiliary Carry
Not Used (Logic I)
Zero
Sign
<!-- End of picture text -->

###### _Register pairs and word-length registers include_ 

AF (Accumulator and flags, accumulator most significant) AF (Registers Nand F, _N_ most significant) BC (Registers Band C, B most significant) Be (Registers B' and e, B' most significant) DE (Registers D and E, D most significant) DE' (Registers D' and E', D' most significant) HL (Registers Hand L, H most significant) HL' (Registers H' and L', H' most significant) IX (Index register X or IX) IY (Index register Y or IY) PC (Program counter) SP (Stack pointer) 

###### _Flags include_ 

_Addl_ Subtract (N) Carry (C) Auxiliary Carry (Ad

---

<!-- page:11 -->
- X Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Parity / Overflow (P /0 or P / V) Sign (S) Zero (Z) 

These flags are arranged in the F register as shown previously. 

_Miscellaneous facilities include_ 

Interrupt Flip-flop I (lFFI) Interrupt Flip-flop 2 (lFF2) 

###### Z80 Assembler
_Delimiters include_ 

After a label, except for EQU, DEFL, and MACRO, which require a space space After an operation code Between operands in the operand (address) field Before a comment (,) Around memory references 

All operands are treated as data unless they are enclosed in parentheses. 

_Pseudo-Operations include_ 

DB orDEFB Define byte; place byte-length data in memory. DEFL Define label (may be redefined later). DEFM Define string; place ASCII data in memory. DS orDEFS Define storage; allocate bytes of memory. DWorDEFW Define word; place word-length data in memory. END End of program. EQU Equate; define the attached label. ORG Set origin; place subsequent object code starting at the specified address. 

_Designations include_ 

Number systems: 

B (suffix) Binary D (suffix) Decimal H (suffix) Hexadecimal Q (suffix) Octal 

The default mode is decimal; hexadecimal numbers must start with a digit (you must add a leading zero if the number starts with a letter). 

Others: 

- 'or" "ASCII (characters surrounded by single or double quotation marks) 

- $ Current value of location (program) counter

---

<!-- page:12 -->
PREFACE xi 

###### General Nomenclature
ADDR ADDRI ADDR2 BASE BICON CONST DEST 

HIGH INDIR 

LOW MASK n 

A l6-bit address in data memory 

A l6-bit address in data memory 

- A l6-bit address in data memory 

- A constant l6-bit address in data memory 

- An 8-bit data item in binary format 

- A constant 8-bit data item 

- A l6-bit address in program memory, the destination for a jump instruction 

- A l6-bit data item 

A l6.-bit address in data memory, the starting address for an indirect address. The indirect address is stored in memory locations INDIR and INDIR+ I. 

- A 16-bit data item 

- An 8-bit number used for masking 

A bit position in a byte; possible values are 

- through 7 

NPARAM NEXT NRESLT NTIMES NTIML NTIMM 

NUM NUMI NUM2 

OFF 

OFFSET 

oper 

OPER OPERI OPER2 reg regl RETPT rp rph rpl rpl rplh rpll rp2 rp2h rp21 SPTR STRNG SUM TEMP VAL16 VAL16H VAL16L VALUE xy 

A 16-bit data item 

- A l6-bit address in program memory 

- A l6-bit data item 

An 8-bit data item 

An 8-bit data item 

An 8-bit data item 

A 16-bit data item 

A 16-bit address in data memory A 16-bit address in data memory An 8-bit fixed offset An 8-bit fixed offset An 8-bit data item, a register, (HL), or an indexed address A l6-bit address in data memory A 16-bit address in data memory A 16-bit address in data memory A primary user register (A, B, C, D, E, H, or L) A primary user register A 16-bit address in program memory A primary register pair (BC, DE, or HL) The more significant byte of rp The less significant byte of rp A primary register pair The more significant byte of rp I The less significant byte of rp I Another primary register pair, not the same as rp I The more significant byte of rp2 The less significant byte of rp2 A 16-bit address in data memory A 16-bit address in data memory A 16-bit address in data memory A 16-bit address in data memory A 16-bit data item The more significant byte of VAL16 The less significant byte of VAL16 An 8-bit data item An index register, either IX or IY

---

<!-- page:13 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:14 -->
##### Chapter 1 **General Programming Methods** 

Some general methods for writing assembly language programs for the Z80 microprocessor are presented in this chapter. **In** addition, techniques for performing the following operations are explained: 

- Loading and saving registers 

- Storing data in memory 

- Arithmetic and logical functions 

- Bit manipulation and testing 

- Testing for specific values 

- Numerical comparisons 

- Looping (repeating sequences of operations) 

- Array processing and manipulation 

- Table lookup 

- Character code manipulation 

- Code conversion 

- Multiple-precision arithmetic 

- Multiplication and division 

- List processing 

- Processing of data structures. 

Also included in this chapter are special sections that describe passing parameters to subroutines, general methods for writing _110_ drivers and interrupt service routines, and ways of making programs run faster or use less memory. 

The operations described are required in such applications as instrumentation, test equipment, computer peripherals, communications equipment, industrial control, process control, business equipment, aerospace and military systems, and consumer products. Microcomputer users will employ these operations in writing _110_ drivers, utility programs, diagnostics, and systems software, and in understanding, debugging, and improving programs written in high-level languages. This chapter provides a brief 

1

---

<!-- page:15 -->
2 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

guide to Z80 assembly language programming for those who have an immediate application in mind. 

###### SUMMARY FOR EXPERIENCED PROGRAMMERS
For those who are familiar with assembly language programming on other computers, we provide here a brief review of the peculiarities of the Z80. Being aware of these unusual features can save a lot of time and trouble. 

1. Arithmetic and logical operations are allowed only between the accumulator and a byte of immediate data, the contents of a general-purpose register, the contents of the address in register pair HL, or the contents of an indexed address. Arithmetic and logical instructions do _not_ allow direct addressing. 

For example, the alternatives for the OR instruction are OR CONST, where CONST is a fixed data byte; OR reg, where reg is an 8-bit general-purpose register; OR (HL); and OR (xy+OFF). The third alternative logically ORs the accumulator with the data byte located at the address in HL. The fourth alternative logically ORs the accumulator with the data byte located at an indexed address; the processor determines the address by adding the 8-bit offset OFF to a 16-bit index register. 

2. The accumulator and register pair HL are special. The accumulator is the only byte-length register that can be loaded or stored directly. The accumulator is also the only register that can be complemented, negated, shifted with a single-byte instruction, loaded indirectly from the addresses in register pairs BC or DE, stored indirectly at the addresses in register pairs BC or DE, or used in IN and OUT instructions with direct addressing. 

HL is the only register pair that can serve as an indirect address in arithmetic or logical instructions or in loading or storing registers other than the accumulator. HL is also the only register pair that can be transferred to the program counter or stack pointer. Furthermore, HL serves as a double-length accumulator in 16-bit addition and subtraction. Register pair DE is also special because the instruction EX DE,HL can exchange it with HL. Thus, the Z80's registers are highly asymmetric, and the programmer must carefully choose which data and addresses go in which registers. 

3. There are often several names for the same physical register. The registers A, B, C, D, E, H, and L are all available as 8-bit registers. The register pairs BC (B more significant), DE (D more significant), and HL (H more significant) are also available as 16-bit register pairs in many instructions. The terms "register pair B," "registers B and C," and "register pair BC" all have the same meaning, and there are similar variations for registers D and E and Hand L. Note that the register pair and the two single registers are physically identical and cannot be used for different purposes at the same time.

---

<!-- page:16 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS 3 

In fact, Hand L are almost always used to hold an indirect address because ofthe availability of instructions that access the data at that address as well as special instructions like LD SP,HL; lP (HL); EX (SP),HL; and EX DE,HL. Register pair DE is used for a second address when one is needed because of the EX DE,HL instruction. Registers Band C are generally used as separate 8-bit registers for temporary data storage and counters. 

4. The effects of instructions on flags are extremely inconsistent. Some particularly unusual effects are (a) logical instructions clear the Carry, (b) one-byte accumulator rotate instructions affect no flags other than the Carry, (c) load, store, transfer, increment register pair or index register, and decrement register pair or index register instructions affect no flags at all, and (d) 16-bit addition (ADD HL or ADD xy) affects only the Carry flag. Table A-I in Appendix A can be used as an aid in determining how an instruction affects the flags. 

5. There is no indirect addressing through memory locations. The lack of indirect addressing is overcome by loading the indirect address into register pair HL. Thus, indirect addressing is a two-step process. The indirect address can also be loaded into registers pair BC or DE, but it can then only be used to load or store the accumulator. 

6. The Z80's indexing allows only an 8-bit fixed offset in the instruction. Its main purpose is to implement postindexing and to allow offsets in data structures. A more general form of indexed addressing requires an explicit 16-bit addition of register pairs using HL as a 16-bit accumulator. Thus, indexing usually requires several steps: The index must be loaded into one register pair, the base address must be .loaded into another register pair (one pair must be HL), the two must be added explicitly (using AD D HL,rp), and the sum must be used as an indirect address (by referring to (HL». Generalized indexing on the Z80 is a long, awkward process. 

7. There is a combined Parity/Overflow indicator. This flag indicates even parity after all instructions that affect it except addition and subtraction. Then it indicates the occurrence of two's complement overflow. 

8. Many common instructions are missing but can easily be simulated with register operations. Some examples are clearing the accumulator (use SUB A or XOR A), clearing the Carry flag (use AND A or OR A), and logically shifting the accumulator left (use ADD A,A). Either AND A or OR A clears the Carry flag and sets the other flags according to the contents of the accumulator. But remember, loading a register does not affect any flags. 

9. There are both relative and absolute branches (using the operation codes lR and lP, respectively). Both addressing methods are allowed for unconditional branches. The sets of conditional branches differ; relative branches exist only for the Carry and Zero flags, whereas absolute branches exist for the Carry, Sign, Parity/Overflow, and Zero flags. What is interesting here is that the relative branches occupy less memory

---

<!-- page:17 -->
###### 4 ZSO ASSEMBLY LANGUAGE SUBROUTINES 

than the corresponding absolute branches (2 bytes rather than 3) but execute more slowly if the branch is taken (12 cycles rather than 10). 

10. Increment and decrement instructions behave differently, depending on whether they are applied to 8-bit or 16-bit operands. Decrementing or incrementing an 8-bit register affects all flags except the Carry. Decrementing or incrementing a 16-bit register pair or index register does not affect any flags at all. A 16-bit register pair can be used as a counter, but the only way to test the pair for zero is to logically OR the two bytes together in the accumulator. The 16-bit instructions are intended primarily for address calculations, not for data manipulation. 

11. Instructions that are additions to the original 8080 instruction set occupy more memory and execute more slowly than other instructions with similar functions and addressing modes. Among them are bit manipulation, arithmetic shift, logical shift, shifts of registers other than the accumulator, and some loads. These instructions execute more slowly because they require a prefix byte that tells the processor the instruction is not an original 8080 instruction and the next byte is the real operation code. Weller makes it easier to recognize the secondary instructions by using mnemonics derived from the 8080 instruction set.l 

12. Certain registers and facilities are clearly secondary in importance. The programmer should employ them only when the primary registers and facilities are already in use or too inconvenient to use. The secondary facilities, like the secondary instructions, represent additions to the underlying 8080 microprocessor. The most important additions are index registers IX and IY; many instructions use these registers, but they take more memory and much more time than instructions that use the other register pairs. Another addition is the primed register set. Only two instructions (EX ' AF,AF' and EXX) allow access to the primed set, and for this reason programmers generally reserve it for functions such as fast interrupt response. 

13. Operations that can be done directly to a general-purpose register are shift it, transfer it to or from another register, load it with a constant, increment it by 1, or decrement it by 1. These operations can also be performed indirectly on the memory address in HL or on a memory location addressed via indexing. 

14. Only register pairs or index registers can be moved to or from the stack. One pair is AF, which consists of the accumulator (more significant byte) and the flags (less significant byte). The CALL and RET instructions transfer addresses to or from the stack; there are conditional calls and returns but they are seldom used. 

15. The Z80 has a readable interrupt enable flag. One can determine its value by executing LD A,I or LD A,R. Either instruction moves the Interrupt flip-flop to the Parity / Overflow flag. That flag then reflects the state of the interrupt system at a particular time, and thus can be used to restore the state after the processor executes code that must run with interrupts disabled.

---

<!-- page:18 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS 5 

16. The Z80 uses the following common conventions: 

· The 16-bit addresses are stored with the less significant byte first (that is, at the lower address). The order of the bytes in an address is the same as in the 8080, 8085, and 6502 microprocessors, but the opposite of that used in the 6800 and 6809. 

· The stack pointer contains the lowest address actually occupied by the stack. This convention is also used in the 8080, 8085, and 6809 microprocessors, but the obvious alternative (next available address) is used in the 6502 and 6800. Z80 instructions store data in the stack using predecrementing (they subtract 1 from the stack pointer before storing a byte) and load data from the stack using postincrementing (they add 1 to the stack pointer after loading a byte). 

· The interrupt (enable) flag is 1 to allow interrupts and 0 to disallow them. This convention is the same as in the 8080 and 8085, but the opposite of that used in the 6502,6800, and 6809. 

###### REGISTER SET
Z80 assembly language programming is complicated by the asymmetry of the processor's instruction set. Many instructions apply only to particular registers, register pairs, or sets of registers. Almost every register has its own unique features, and almost every instruction has its own peculiarities. Table 1-1 lists the 8-bit registers and the instructions that use them. Table 1-2 lists the 16-bit registers and the instructions that use them (of course, all instructions change the program counter implicitly). Table 1-3 lists the indirect addresses contained in on-board register pairs and the instructions that use them. Table 1-4 lists the instructions that apply only to the accumulator, and Table 1-5 lists the instructions that apply only to particular 16-bit registers. Table 1-6 lists the instructions that apply to the stack. 

The general uses of the registers are as follows: 

· The accumulator, the center of data processing, is the source of one operand and destination of the result for most arithmetic, logical, and other processing operations. 

· Register pair **HL** is the primary memory address register. Instructions can often refer to the data at the address in **HL,** that is, (HL). 

· Register pair DE is the secondary memory address register because the programmer can exchange its contents with **HL** using EX DE,HL. 

· Registers Band C (register pair BC) are general-purpose registers used mainly for counters and temporary data storage. Register B is often used as a loop counter because of its special usage in the DJNZ instruction. 

· Index registers IX and IY are used when the programmer is referring to memory addresses by means of fixed offsets from a variable base. These registers also serve as backups to **HL** when that register pair is occupied.

---

<!-- page:19 -->
6 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table 1·1.** Eight-Bit Registers and Applicable Instructions 

|8-Bit Register|Instructions|
|---|---|
|A only|CPL, DAA; IN A,(port); LD (ADDR),LD (BC or DE), NEG;
OUT (port),A; RLA, RLCA, RLD, RRA, RRCA,RRD.|
|A,B,C,D,E,H,L|ADCA;ADDA;AND,CP,DEC; IN reg,(C); INC, LD, OR;
OUT (C),reg; RL, RLC,RR,RRC, SBCA;SLA, SRA,
SRL, SUB, XOR|
|B only|DJNZ,IND, INDR, INI, INIR, OTDR, OTIR, OUTD, OUTI|
|Conly|IN reg,(C); OUT (C),reg; IND, INDR, INI, INIR, OTDR,
OTIR, OUTD, OUTI|
|F (flags)|CCF,SCF(see alsoAFregister pair)|
|I (interrupt vector)|LD I,A;LDA,I|
|R (refresh)|LDR,A;LDA,R|

**Table 1·2.** Sixteen-Bit Registers and Applicable Instructions 

|16-Bit Register|Instructions|
|---|---|
|AF|POP; PUSH; EX AF,AF'|
|AF'|EX AF,AF'|
|BC|ADC HL,ADDxy,ADDHL,CPD,CPDR,CPI,CPIR,
DEC, EXX, INC, LD, LDD, LDDR, LDI, LDIR, POP,
PUSH, SBC HL|
|Be'|EXX|
|DE|ADCHL,ADDxy,ADDHL, DEC; EX DE,HL; EXX, INC,
LD,LDD,LDDR,LDI, LDIR, POP, PUSH, SBC HL|
|DE'|EXX|
|HL|ADCHL,ADDHL,CPD,CPDR,CPI,CPIR,DEC; EX
DE,HL; EX (SP),HL; EXX, INC, IND, INDR, IN!, INIR,
LD,LDD,LDDR,LDI, LDIR, OTDR, OTIR, OUTD,
OUTI, POP, PUSH, SBC HL|
|HL'|EXX|
|IX|ADDIX, LD, POP, PUSH; EX (SP),IX|
|IY|ADDIY,LD, POP, PUSH; EX (SP),IY|
|Program Counter|CALL instructions, Jp,JR,RETURN instructions, RETI,
RETN,RST|
|Stack Pointer|CALL instructions,ADDHL, DEC, INC, LD, POP,PUSH,
RETURNinstructions, RST|

---

<!-- page:20 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS 7 

**Table 1·3.** Indirect Addresses and Applicable Instructions 

|LocationofAddress|Instructions|
|---|---|
|Register pair BC|LDA,(BC);LD(BC),A|
|Register pair DE|LDA,(DE);LD(DE),A|
|Register pair HL*|ADCA;ADDA; AND, CP, DEC, INC, JP, LD, OR, SBC
A;SUB, XOR|
|Stack Pointer|CALL instructions, POP,PUSH,RETURNinstructions,
RST|
|Index register
XorY|JP|

* Index register X or Y can also be used as an indirect address for the same instructions as HL by specifying indexed addressing with a fixed offset of zero. 

**Table 1 ....** Instructions That Apply Only to the Accumulator 

|Instruction|Function|
|---|---|
|ADCA|Add with carry|
|ADDA|Add|
|AND|LogicalANDimmediate|
|CPL|One's complement|
|CP|Compare|
|DAA|Decimal adjust (decimal correction)|
|IN A,(port)|Input direct|
|LDA,(ADDR)|Load direct|
|LDA,(rp)|Load indirect|
|NEG|Two's complement (negate)|
|OR|Logical OR|
|OUT (port),A|Outputdirect|
|RLA|Rotate accumulator leftthroughcarry|
|RLCA|Rotate accumulator left|
|RRA|Rotate accumulator rightthroughcarry|
|RRCA|Rotate accumulator right|
|SBCA|Subtract with borrow|
|SUB|Subtract|
|XOR|Logical EXCLUSIVE OR|

---

<!-- page:21 -->
8 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table 1·5.** Instructions That Apply Only to One or Two 16-Bit Registers 

|Instruction|16· Bit Registers|Function|
|---|---|---|
|EXAF,AF'|AF,AF'|Exchange program status with alternate
program status|
|EXDE,HL|DE,HL|ExchangeHLwithDE|
|EX(SP),HL|HL|ExchangeHLwith topofstack|
|EX (SP),xy|IXorIY|Exchange index register withtopofstack|
|LDSP,HL|HL,SP|Load stack pointer fromHL|
|LDSp,xy|IXorIY,SP|Load stack pointer from index register|

**Table 1·6.** Instructions That Use the Stack 

|Instruction|Function|
|---|---|
|Call instructions|Jumpandsave programcounterin stack (including
conditionals)|
|EX(SP),HL|ExchangeHLwithtopof stack|
|EX (SP),xy|Exchange index register with topofstack|
|POP|Load registerpairfrom stack|
|PUSH|Store register pair in stack|
|RETURNinstructions|Load program counter from stack (including
conditionals)|
|RST|Jumpto vector addressandsave program
counter in stack|

We may describe the special features of particular registers as follows: 

. Accumulator. Only single register that can be loaded or stored directly. Only 8-bit register that can be shifted with a one-byte instruction. Only register that can be complemented, decimal adjusted, or negated with a single instruction. Only register that can be loaded or stored using the addresses in register pairs BC or DE. Only register that can be stored in an output port or loaded from an input port using direct addressing. Source and destination for all 8-bit arithmetic and logical instructions except DEC and INC. Only registerthat can be transferred to or from the interrupt vector (I) or refresh (R) register. 

. Register pair HL. Only register pair that can be used indirectly in the instructions ADC, ADD, AND, CMP, DEC, INC, OR, SBC, SUB, and XOR. Source and destination for the instructions ADC HL, ADD HL, and SBC HL. Only register pair

---

<!-- page:22 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS 9 

that can be exchanged with register pair DE or with the top of the stack. Only register pair that can have its contents moved to the stack pointer (LD SP,HL) or the program counter (lP (HL». Only register pair that can be shifted with a single instruction (ADD HL,HL). Automatically used as a source address register in block move, block compare, and block output instructions. Automatically used as a destination address register in block input instructions. 

· Register pair DE. Only register pair that can exchanged with HL (EX DE,HL). Automatically used as a destination address register in block move instructions. 

· Register pair Be. Automatically used as a counter in block move and block compare instructions. 

· Register B. Automatically used as a counter in the D1NZ instruction and in block input and output instructions. 

· Register C. Only register that can be used as an indirect port address for input and output. Automatically used as a port address in block input and output instructions. 

· Index registers IX and IY. Only address registers that allow an indexed offset. Used as source and destination in ADD xy instruction. Can be exchanged with the top of the stack, moved to the stack pointer or program counter, or shifted with ADD xy,xy. 

· Stack pointer. Automatically postincremented by instructions that load data from the stack and predecremented by instructions that store data in the stack. Only address register that can be used to transfer other register pairs to or from memory (PUSH and POP) or to transfer the program counter to or from memory (CALL instructions and RETURN instructions). 

Note the following: 

· The A register is the only 8-bit register that can be loaded from memory or stored in memory using direct addressing. 

• Only the address in register pair HL or an address obtained via indexing can be used in operations other than loading and storing the accumulator. That is, only the data at the address in HL or at an indexed address can be moved to or from a user register, decremented, incremented, or used in arithmetic and logical operations. 

· Only DEC reg and INC reg perform 8-bit arithmetic operations without involving the accumulator (of course, DEC and INC may be applied to the accumulator). 

· Only index registers IX and IY allow an offset from a base address. The data at the indexed address can be. used like the data at the address in HL. 

· The index registers IX and IY make useful backups to HL because of the availability of the 16-bit instructions ADD xy; EX (SP),xy; lP (xy); and LD SP,xy.

---

<!-- page:23 -->
10 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### Register Transfers
The LD instruction can transfer any 8-bit general-purpose register (A, B, C, D, E, H, or L) to any other 8-bit general-purpose register. The flag (F) register can only be transferred to or from the stack along with the accumulator (PUSH AF and POP AF). Register pairs DE and HL can be exchanged using EX DE,HL. 

- The common transfer instructions are 

- LD A,reg transfers the contents of reg to the accumulator 

- LD reg,A transfers the contents of the accumulator to reg 

- LD reg,(HL) loads reg with the contents of the memory address in register pair HL 

- LD (HL),reg stores reg at the memory address in register pair HL 

- EX DE,HL exchanges register pair DE with HL. 

The destination always comes first in the operand field ofLD. That is, LD regl,reg2 transfers the contents of reg2 to reg I , the opposite of the convention proposed in IEEE Standard 694 for assembly language instructions.<sup>2</sup> The LD changes the destination, but leaves the source as it was. Note that EX DE,HL changes all four registers (D, E, H, and L); it is thus equivalent to four LDs plus some intermediate steps that save one byte of data while transferring another. 

###### LOADING REGISTERS FROM MEMORY
The Z80 microprocessor has five addressing modes that can be used to load registers from memory. These addressing modes are: Direct (from a specific memory address), Immediate (with a specific value), Indirect (from an address stored in a register pair), Indexed (from an address obtained by adding a fixed offset to an index register), and Stack (from the top of the stack).3 

###### Direct Loading of Registers
The accumulator, a primary register pair (BC, DE, or HL), the stack pointer, or an index register can be loaded from memory using direct addressing. 

_Examples_ 

1. LD A,(2050H) 

This instruction loads the accumulator (register A) from memory location 205016.

---

<!-- page:24 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **11** 

###### 2. LD HL,(OAOOOH) 

This instruction loads register L from memory location AOOO 16 and register H from memory location. A00116 Note the standard Z80 practice of storing 16-bit numbers with the less significant byte at the lower address, followed by the more significant byte. 

###### 3. LD SP,(9A12H) 

This instruction loads the stack pointer from memory locations 9 A 12 16 (less significant byte) and 9A1316 (more significant byte). 

###### Immediate Loading of Registers
Immediate addressing can be used to load any register, register pair, or index register with a specific value. The register pairs include the stack pointer. 

_Examples_ 

1. LD C,6 

This instruction loads register C with the number 6. The 6 is an 8-bit data item, not a 16-bit address. Do not confuse the number 6 with the address 000616. 

###### 2. LD DE,15E3H 

This instruction loads register D with 1516 and register E with E316. 

3. LD IY,OB7EEH 

This instruction loads index register IY with B7EEI6. 

###### Indirect Loading of Registers
The instruction LD reg,(HL) can load any register from the address in register pair HL. The instruction LD A,( rp) can load the accumulator using the address in a register pair (BC, DE, or HL). Note that there is no instruction that loads a register pair indirectly. 

_Examples_ 

###### 1. LD D,(HL) 

This instruction loads register D from the memory address in register pair HL. The assembly language instruction takes the form "LD destination register, source register"; the order of the operands is the opposite of that proposed for IEEE Standard 694.4

---

<!-- page:25 -->
**12** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### 2. **LD** A,(BC) 

This instruction loads the accumulator from the memory address in register pair BC. Note that you cannot load any register except A using BC or DE indirectly. 

###### Indexed Loading of Registers
The instruction LD A,(xy+OFFSET) loads the accumulator from the indexed address obtained by adding the 8-bit number OFFSET to the contents of an index register. Note that OFFSET is a fixed 8-bit number (its value is part of the program), while the index register contains a 16-bit address that can be changed.<sup>5</sup> If OFFSET = 0, indexing is equivalent to indirection, but it is slower since the processor still must perform the address addition. 

###### Stack loading of Registers
The instruction POP rp or POP xy loads a register pair or an index register from the top of the stack and adjusts the stack pointer appropriately. One register pair for POP rp is AF, which consists of the accumulator (more significant byte) and the flags (less significant byte). No instructions load 8-bit registers from the stack or use the stack pointer indirectly without changing it (although EX (SP),HL and EX (SP),xy have no net effect on the stack pointer since they transfer data both to and from the stack). 

###### _Examples_ 

1. POP DE 

This instruction loads register pair DE from the top of the stack and increments the stack pointer by 2. Register E is loaded first. 

###### 2. **POPIY** 

This instruction loads index register IY from the top of the stack and increments the stack pointer by 2. The less significant byte of IY is loaded first. The stack has the following special features: 

· The stack pointer contains the address of the most recently occupied location. The stack can be anywhere in memory. 

· Data is stored in the stack using predecrementing-the instructions decrement the stack pointer by I _before_ storing each byte. Data is loaded from the stack using postincrementing-the instructions increment the stack pointer by I _after_ loading each byte. 

· As is typical with microprocessors, there are no overflow or underflow indicators.

---

<!-- page:26 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **13** 

###### STORING REGISTERS IN MEMORY
The Z80 has four addressing modes that can be used to store registers in memory. These modes are: Direct (at a specific memory address), Indirect (at an address stored in a register pair), Indexed (at an address calculated by adding an 8-bit offset to the contents of an index register), and Stack (at the top of the stack). 

###### Direct Storage of Registers
Direct addressing can be used to store the accumulator, a register pair (BC, DE, or HL), the stack pointer, or an index register. 

_Examples_ 

1. LD (35C8H),A 

This instruction stores the accumulator in memory location 35C816. 

2. LD (203AH),HL 

This instruction stores register L in memory location _203A16_ and register H in memory location 203B16. 

###### 3. LD (OA57BH),SP 

This instruction stores the stack pointer in memory locations A57B 16 (less significant byte) and _A57C16_ (more significant byte). . 

###### Indirect Storage of Registers
The instruction LD (HL},reg can store any register at the address in register pair HL. The instruction LD (rp},A can store the accumulator at the address in a register pair (BC, DE, or HL). Note that there is no instruction that stores a register pair indirectly. 

_Examples_ 

###### 1. LD (HL),C 

This instruction stores register C at the address in register pair HL. The form is "move to address in HL from C." 

###### 2. LD (DE),A 

This instruction stores the accumulator at the memory address in register pair DE. Note that you cannot store any register except A using BC or DE indirectly.

---

<!-- page:27 -->
**14** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### Indexed Storage of Registers
The instruction LD (xy+OFFSET),A stores the accumulator at the indexed address obtained by adding the 8-bit number OFFSET to the contents of an index register. If OFFSET = 0, the indexed address is simply the contents of the index register, and indexing is reduced to a slow version of indirect addressing. 

###### Stack Storage of Registers
The instruction PUSH rp or PUSH xy stores a register pair or an index register at the top of the stack and adjusts the stack pointer appropriately. One register pair is AF, consisting of the accumulator (more significant byte) and the flags (less significant byte). There is no instruction that stores an 8-bit register in the stack. 

_Examples_ 

###### 1. PUSHBC 

This instruction stores register pair BC at the top of the stack and decrements the stack pointer by 2. Note that a is stored first, so C ends up at the top of the stack. 

###### 2. PUSH IX 

This instruction stores index register IX at the top of the stack and decrements the stack pointer by 2. Note that the less significant byte of IX is stored last, and thus it ends up at the top of the stack. 

###### **OTHER** LOADING AND **STORING OPERATIONS** 

Other loading and storing operations require more than one instruction. Some typical examples are 

1. Direct loading of a register other than A. 

LD A.(ADDR) LD reg. A 

An alternative is 

LD HL.ADDR LD reg. (HU 

The second approach leaves A unchanged, but makes HL an indirect addressing pair. Of course, the address in HL would then be available for later use.

---

<!-- page:28 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **15** 

2. Indirect loading of a register (from the address in memory locations INDIR and INDIR+I). 

LD HL, (INDIR) ;GET INDIRECT ADDRESS LD reg,(HU ;LOAD DATA INDIRECTLY 

3. Direct storage of a register other than A. 

LD A,reg LD (ADDR),A 

An alternative is 

LD HL.ADDR LD (HU • reg 

4. Indirect storage of a register (at the address in memory locations INDIR and INDIR+I). LD HL. (INDIR) ;GET THE INDIRECT ADDRESS LD (HU • reg ;STORE DATA THERE 

###### STORING VALUES IN RAM
The usual ways to initialize RAM locations are (1) through the accumulator, (2) using register pair HL directly or indirectly, and (3) using an index register with a fixed offset. 

_Examples_ 

I. Store an 8-bit item (VALUE) in address ADDR. 

LD A.VALUE LD (ADDR),A 

or 

LD HL.ADDR LD (HU , VALUE 

If VALUE = 0, we could use SUB A or XOR A instead ofLD A, 0. Note, however, that SUB A or XOR A affects the flags, whereas LD A,O does not. 

2. Store a 16-bit item (VALl6) in addresses ADDR and ADDR+ I (MSB in ADDR+I). 

LD HL,VAL16 LD (ADDR). HL

---

<!-- page:29 -->
**16** ZSO ASSEMBLY LANGUAGE SUBROUTINES 

3. Store an 8-bit item (VALUE) at the address in memory locations INDIR and INDIR+I. 

LD HL, (INDIR) ;GET INDIRECT ADDRESS LD (HU ,VALUE ;STORE DATA INDIRECTLY 

4. Store an 8-bit item (VALUE) nine bytes beyond the address in memory locations INDIR and INDIR+ 1. 

LD A,VALUE LD xy, (INDIR) ;GET BASE ADDRESS LD (xy+9),A ;STORE DATA 9 BYTES BEYOND BASE 

Here the indirect address is the base address of an array or other data structure. 

###### ARITHMETIC AND LOGICAl OPERATIONS
Most arithmetic and logical operations (addition, subtraction, AND, OR, EXCLUSIVE OR, and comparison) can be performed only between the accumulator and an 8-bit register, a byte of immediate data, or a byte of data in memory addressed through register pair HL or via indexing. Note that arithmetic and logical instructions do _not_ allow direct addressing. If a result is produced (comparison does not produce any), it replaces the operand in the accumulator. 

_Examples_ 

1. Logically OR the accumulator with register C. 

OR C 

OR C logically ORs register C with the accumulator and places the result in the accumulator. The programmer only has to specify one operand; the other operand and the destination of the result are always the accumulator. 

2. Add register B to the accumulator. 

ADD A,B 

ADD A,B adds register B to the accumulator (register A) and places the result in the accumulator. In the instructions ADC, ADD, and SBC, the programmer must specify both operands. The reason is that the Z80 also has the instructions ADC HL (add register pair to HL with carry), ADD HL (add register pair to HL), ADD xy (add register pair or index register to index register), and SBC HL (subtract register pair from HL with borrow). Note the inconsistency here: Both operands must be specified in ADC, ADD, and SBC, but only one operand in SUB; furthermore, the Z80 has an ADD xy instruction, but no ADC xy or SBC xy instruction. Since the 16-bit arithmetic instructions are mainly intended for addressing, we will discuss them later.

---

<!-- page:30 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **17** 

3. Logicallv AND the accumulator with the binary constant BICON. 

AND BICON 

Immediate addressing is the default mode; no special operation code or designation is necessary. 

4. Logically OR the accumulator with the data at the address in register pair HL. 

OR (HU 

Parentheses indicate a reference to the contents of a memory address. Other operations require more than one instruction. Some typical examples are: Add memory locations OPER I and OPER2, place sum in memory location SUM. 

LD A, (OPER1.l ;OET FIRST OPERAND LD B,A LD A, (OPER2) ;OET SECOND OPERAND ADD A,B LD (SlIM),A ;SAVE SUM or LD HL,OPERl LD A, (HU ;OET FIRST OPERAND LD HL,OPER2 ADD A, (HU ;ADD SECOND OPERAND LD HL,SlIM LD (HU,A ;SAVE SLIM 

We can shorten the second alternative considerably if the operands and the sum occupy consecutive memory addresses. For example, if OPER2 = OPERI + 1 and SUM = OPER2 + I, we have 

LD HL,OPERl LD A, (HU ;OET FIRST OPERAND INC HL ADD A, (HU ;ADD SECOND OPERAND INC HL LD (HU,A ;SAVE SUM 

Add a constant (VALUE) to memory location OPER. 

LD A, (OPER) ADD A,VALUE LD (OPER),A 

or 

LD HL,OPER LD A, (HU ADD A,VALUE LD (HU,A

---

<!-- page:31 -->
**18** Z80 ASSEMBLY LANGU/"IGE SUBROUTINES 

If VALUE = I, we can shorten the second alternative to 

LD HL,OPER INC (HU 

You can use DEC (HL) similarly without changing the accumulator, but both DEC (HL) and INC (HL) affect all the flags except Carry. 

###### BIT MANIPUlATION
The Z80 has specific instructions for setting, clearing, or testing a single bit in a register or memory location. Other bit operations require a series of single-bit instructions or logical instructions with appropriate masks. Complementing (CPL) applies only to the accumulator. Chapter 7 contains additional examples of bit manipulation. The specific bit manipulation instructions are 

SET n,reg RES n,reg BIT n,reg 

Sets bit n of register reg 

Clears bit n of register reg 

Tests bit n of register reg, setting the Zero flag if that bit is 0 and clearing the Zero flag if it is 1. 

All three instructions can also be applied to (HL) or to an indexed address. Note that the bit position is not a variable; it is part of the instruction." 

Other bit operations can be implemented by applying logical instructions to the accumulator as follows: 

Set bits to I by logically ORing them with l's in the appropriate positions. 

Clear bits by logically ANDing them with O's in the appropriate positions. Invert (complement) bits by logically EXCLUSIVE ORing them with I's in the appropriate positions . 

. Test bits (for all O's) by logically ANDing them with I's in the appropriate positions. 

This approach is inconvenient since the logical instructions can only be applied to the accumulator. It does, however, allow the programmer to invert bits and change several bits at the same time. 

_Examples_ 

I. Set bit 6 of the accumulator. 

SET 6,A

---

<!-- page:32 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **19** 

or 

OR 01000000B ;SET BIT 6 BY ORING WITH 1 

Logically ORing a bit with 0 leaves it unchanged. 

2. Clear bit 3 of the accumulator. 

RES 3,A 

or 

AND 11110111B ;CLEAR BIT 3 BY ANDING WITH 0 

Logically ANDing a bit with I leaves it unchanged. 

3. Invert (complement) bit 2 of the accumulator. 

XOR 00000100B ; INVERT BIT 2 BY XORING WITH 1 

Logically EXCLUSIVE ORing a bit with 0 leaves it unchanged. Here there is no special bit manipulation instruction. Fortunately, setting and clearing bits are much more common operations than complementing bits. 

4. Test bit 5 of the accumulator. In other words, clear the Zero flag if bit 5 is I, and set it if bit 5 is O. 

BIT 5, A 

or 

AND 00100000B ;TEST BIT 5 BY ANDING WITH 1 

Note the inversion here in either alternative: The Zero flag is set to I if the bit is 0, and to 0 if the bit is 1. 

5. Set bit 4 of register D. 

SET 4,0 

To use a logical function, we would have to load the data into the accumulator and load the result back into register D. 

6. Invert (complement) bit 7 of memory location ADDR. 

LD A, (ADDR) ;GET DATA XOR 10000000B ;COMPLEMENT BIT 7 LD (ADDR), A ;RETURN RESULT TO MEMORY 

7. Set bit 0 of the memory location five bytes beyond the address in INDIR and INDlR+I. 

LD xy,(ADDR) :GET INDIRECT ADDRESS SET 0, (xy+5) ;SET BIT 0 OF BYTE 5

---

<!-- page:33 -->
**20** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

You can change more than one bit at a time by using a series of bit manipUlation instructions or by using the logical functions with appropriate masks. 

8. Set bits 4 and 5 of the accumulator. 

or 

|OR|00110000B|:SETBITS|4AND5BYORINGWITH1|
|---|---|---|---|
|SET|4,A|:SETBIT 4|FIRST|
|SET|5,A|:ANDTHEN|SETBIT 5|

9. Invert (complement) bits 0 and 7 of the accumulator. 

XOR 10000001B :INVERT BITS 0 AND 7 BY XORING WITH 1 

A handy shortcut to change bit 0 of a register or memory location is to use INC to set it (if you know that it is 0) and DEC to clear it (if you know that it is 1). You can also use either INC or DEC to complement bit 0 if you are not using the other bits of a register or memory location. These shortcuts are useful when you are storing a single I-bit flag in a register or memory location. 

###### SHIFT OPERATIONS
The Z80 has shift instructions that operate on any register or memory location. Special instructions apply only to the accumulator, register pair HL, or an index register. Chapter 7 contains further examples of shift operations. 

The instructions RL and RR rotate a register or memory location and the Carry flag as if they formed a 9-bit register. Figures 1-1 and 1-2 show the effects of RL and RR. The instructions RLC and RRC rotate the register or memory location alone as shown in Figures 1-3 and 1-4. The bit shifted off the end still appears in the Carry flag as well as in the bit position at the other end. The instructions SLA and SRL perform logical shifts (as shown in Figures 1-5 and 1-6) which fill the bit at the far right or left with a O. SRA performs an arithmetic shift (see Figure 1-7) which preserves the sign bit by extending (copying) it to the right. Note that RL and RR preserve the old Carry flag (in either bit 0 or bit 7), whereas the other shift instructions destroy it. 

Certain special instructions are shorter and faster than the regular shifts in specific situations. One-byte circular shifts (RLA, RLCA, RRA, RRCA) apply only to the accumulator. Adding a register to itself (ADD A,A; ADD HL,HL; ADD xy,xy) is equivalent to a logical left shift, while adding a register to itself with Carry (ADC A,A or ADC HL,HL) is equivalent to a left rotate through Carry. 

_Examples_ 

1. Rotate accumulator right two positions without the Carry. RRCA RRCA

---

<!-- page:34 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **21** 

<!-- Start of picture text -->
Original contents of Carry flag and register or memory location
Carry  Data
o  IB71BdB51B41B31B2IBdBoi
After RL (rotate left through Carry)
Carry  Data
~ I B61  B51 B41 B31 B21  B)  1 Bo 1 C  1
<!-- End of picture text -->

**Figure 1·1.** The RL (rotate left through Carry) instruction 

<!-- Start of picture text -->
Original contents of Carry flag and register or memory location
Carry  Data
@]  IB71B61B51B41B31B2IBdBoi
After RR (rotate right through Carry)
Carry  Data
~ 1 C  1 B71  B61 B51 B41  B31 B21 B)  1
<!-- End of picture text -->

**Figure 1·2.** The RR (rotate right through Carry) instruction 

<!-- Start of picture text -->
Original contents of Carry flag and register or memory location
Carry  Data
o  IB71B61B51B41B31B2IBdBoi
After RLC (rotate left)
Carry  Data
~ 1 B61 Bs! B41 B31 B21  B)  1 Bo 1 B71
<!-- End of picture text -->

**Figure 1·3.** The RLC (rotate left) instruction

---

<!-- page:35 -->
**22** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

<!-- Start of picture text -->
Original contents of Carry flag and register or memory location
Carry  Data
@]  I B71 B6  I B51 B41 B31 B21 Bd Bo  I
After RRC (rotate right)
Carry  Data
ru  IBoIB71B61BslB41B31B21Bd
<!-- End of picture text -->

**Rgure 1-4.** The RRC (rotate right) instruction 

<!-- Start of picture text -->
Original contents of Carry flag and register or memory location
After SLA (shift left arithmetic)
<!-- End of picture text -->

**Rgure 1·5.** The SLA (shift left arithmetic) instruction 

<!-- Start of picture text -->
Original contents of Carry flag and register or memory location
After SRL (shift right logical)
<!-- End of picture text -->

**Rgure 1·6.** The SRL (shift right logical) instruction

---

<!-- page:36 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **23** 

Original contents of Carry flag and register or memory location 

After SRA (shift right arithmetic) 

**Rgure1·7.** The SRA (shift right arithmetic) instruction 

Note the special form for the accumulator. 

2. Shift accumulator left logically two positions. 

SLA A SLA A 

A shorter, faster alternative is 

ADD A,A ADD A,A 

The instruction ADD A,A is equivalent to a logical left shift of A. Note that ADD A,A is a one-byte instruction, whereas SLA is always at least a two-byte instruction since it is an addition to the 8080 instruction set. 

3. Shift register C right logically one position. 

SRL C 

4. Shift register pair HL left logically two positions. 

ADD HL,HL ADD HL,HL 

ADD HL, HL is a one-byte logical left shift of HL. 

Shift instructions can also be applied to memory locations addressed either through register pair HL or through indexing from IX or IY. 

5. Shift memory location ADDR right one position, preserving the sign bit (bit 7). 

LD HL,ADDR SRA (HU 

Shifting while preserving the sign bit is called _sign extension._ A shift that operates in

---

<!-- page:37 -->
**24** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

this manner is called an _arithmetic shift,_ since it preserves the sign of a two's complement number. It can therefore be used to divide or normalize signed numbers. 

6. Rotate right the memory location eight bytes beyond the address in INDIR and INDIR+l. 

LD xy, (INDIR) ;GET INDIRECT ADDRESS RR (xy+8) ~ROTATE BYTE 8 RIGHT 

###### MAKING DECISIONS
In this section procedures are presented for making the following three types of decisions: 

Branching if a bit is set or cleared 

- Branching if two values are equal or not equal 

- Branching if one value is greater or less than another. 

The first type of decision allows the processor to sense the value of a flag, switch, status line, or other binary (ON/OFF) input. The second type of decision allows the processor to determine whether an input or a result has a specific value (an input is a specific command character or terminator, or a result is 0). The third type of decision allows the processor to determine whether a value is above or below a numerical threshold (a value is valid or invalid, or is above or below a warning level or setpoint). Assuming that the primary value is in the accumulator and the secondary value (if needed) is at address ADDR, the procedures are as follows.

---

<!-- page:38 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **25** 

###### Branching Set or Cleared Bit
Determine if a bit is set or cleared with the BIT instruction. The operands are the bit position and the register or memory address (either the one in HL or one accessed via indexing). The Zero flag reflects the bit value and can be used for branching. 

_Examples_ 

1. Branch to DEST if bit 5 of the accumulator is 1. 

BIT 5, A JR NZ,DEST 

JP (absolute addressing) can be used instead of JR (relative addressing). The Zero flag is set to 1 if and only if bit 5 of A is o. 

2. Branch to DEST if bit 2 of register C is O. 

BIT 2, C JR Z, DEST 

3. Branch to DEST if bit 6 of memory location ADDR is 1. LD HL,ADDR BIT 6, (HU JR NZ,DEST 

4. Branch to DEST if bit 3 of the memory location seven bytes beyond the address in INDIR and INDIR + 1 is O. 

LD xy, (INDIR.l BIT 3, (xy+7.l **.** JR Z, DEST 

There are shortcuts for bits 0, 6, and 7 of the accumulator. 

5. Branch to DEST if bit 7 of the accumulator is 1. 

AND A ;ESTABLISH SIGN FLAG JP M,DEST 

There is no relative jump based on the Sign flag. 

6. Branch to DEST if bit 6 of the accumulator is o. 

ADD A,A ;ESTABLISH SIGN FLAG FROM BIT 6 JP P,DEST 

7. Branch to DEST if bit 0 of the accumulator is 1.

---

<!-- page:39 -->
**26** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

RRA ;MOVE BIT 0 TO CARRY JR C,DEST 

Here we have the choice of either a relative or an absolute jump. 

###### Branching Based on Equality
Determine if the value in the accumulator is equal to another value by subtraction. The Zero flag is set to I if the values are equal. Compare instructions (CP) are more useful than subtract instructions (SBC or SUB) because compares preserve the value in the accumulator for later operations. Note, however, that the Z80 has a 16-bit subtract with borrow instruction (SBC HL), but no 16-bit compare or subtract instruction. 

_Examples_ 

1. Branch to DEST if the accumulator contains the number VALUE. 

CP VALUE ;DOES A CONTAIN VALUE? JR Z,DEST ;YES, BRANCH 

2. Branch to DEST if the contents of the accumulator are not equal to the contents of memory location ADDR. 

LD HL,ADDR CP (HU ;IS A THE SAME AS DATA IN MEMORY? JR NZ,DEST ;NO, BRANCH 

There are shortcuts if VALUE is 0, 1, or FF 16. 

3. Branch to DEST if the accumulator contains 0. 

AND A ;ESTABLISH ZERO FLAG JR Z,DEST ,BRANCH IF A CONTAINS ZERO 

4. Branch to DEST if the accumulator does not contain FF 16. 

INC A ;ESTABLISH ZERO FLAG JR NZ,DEST ;BRANCH IF A WAS NOT FF 

This procedure can be applied to any 8-bit register or to a memory location addressed through HL or via indexing. 

5. Branch to DEST if the accumulator contains 1. 

DEC A ,ESTABLISH ZERO FLAG JR Z,DEST ,BRANCH IF A WAS 1

---

<!-- page:40 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **27** 

6. Branch to DEST if memory location ADDR contains O. 

LD HL,ADDR INC (HU ;ESTABLISH ZERO FLAG IN TWO STEPS DEC (HU JR Z,DEST ;BRANCH IF ADDR CONTAINS ZERO 

This procedure will also work on data at an indexed address or in registers B, C, D, E, H, or L. 

7. Branch to DEST if register pair HL contains VAL16. 

AND A ; CLEAR CARRY, DON"T CHANGE A LD rp,VAL16 sec HL,rp ;DOES HL CONTAIN VAL16? JR Z,DEST ;YES, BRANCH 

The 16-bit subtraction instruction always includes the Carry and is available only for HL and another register pair (BC, DE, or SP). 

###### Branching Based on Magnitude Comparisons
Determine if the value in the accumulator is greater than or less than some other value by subtraction. If, as is typical, the values are unsigned, the Carry flag indicates which is larger. In general, 

. Carry = I if the value subtracted is larger than the value in the accumulator (that is, if a borrow is required). 

. Carry = 0 if the value in the accumulator is larger or if the two values are equal. 

Since subtracting equal values makes the Carry 0, the alternatives (considering the accumulator as the primary operand) are 

Primary operand less than secondary operand (Carry set) 

Primary operand greater than or equal to secondary operand (Carry cleared). 

If the alternatives you need are "less than or equal to" and "greater than," you can simply exchange the primary and secondary operands (that is, from Y - X instead of X-Y)o 

_Examples_ 

1. Branch to DEST if the contents of the accumulator are greater than or equal to the number VALUE. 

CP VALUE ;IS A ABOVE VALUE? JR NC,DEST ;YES. BRANCH

---

<!-- page:41 -->
**28** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

2. Branch to DEST if the contents of memory address OPERI are less than the contents of memory address OPER2. 

LD A,(OPER1) ;GET FIRST OPERAND LD HL,OPER2 CP (HU ; IS IT LESS THAN SECOND OPERAND? ,JR C,DEST ;YES, BRANCH 

3. Branch to DEST if the contents of memory address OPERI are less than or equal to the contents of memory address OPER2. 

LD A,<OPER2) ;GET SECOND OPERAND LD HL,OPERl CP (HU ;IS IT GREATER THAN OR EQUAL TO FIRST? ,JR NC,DEST ;YES, BRANCH 

If we loaded the accumulator with OPERI and compared to OPER2, we could branch only on the conditions 

OPERI greater than or equal to OPER2 (Carry cleared) 

OPERI less than OPER2 (Carry set). 

Since neither is what we want, we must reverse the order in which the operands are handled. 

4. Branch to DEST if the contents of register pair HL are greater than or equal to VALl6. 

AND A ;CLEAR CARRY LD rp,VAL16 ;IS HL ABOVE VAL16? SBC HL,r'p .... R NC,DEST ;YES, BRANCH 

If the values are signed, we must allow for the possible occurrence of two's complement overflow.<sup>7</sup> This is the situation in which the difference between the numbers cannot be contained in seven bits and, therefore, the sign bit is changed. For example, if one number is +7 and the other is -125, the difference is -132, which is beyond the capacity of eight bits (it is less than -128, the most negative number that eight bits can hold). 

If overflow is a possibility, we can determine if it occurred by examining the Parity / Overflow flag after the addition or subtraction instruction. If that flag is I, overflow did occur. The mnemonics here are confusing, since the Parity/Overflow flag normally indicates whether the result has even parity; the branches are therefore PE (Parity Even or Overflow Set) and PO (Parity Odd or Overflow Clear). Weller clarifies the situation by defining additional mnemonics JV and JNy'8 

Thus, in the case of signed numbers, we must allow for the following possibilities: 

, The result has the sign (positive or negative, as shown by the Sign flag) that we want, and the Parity/Overflow flag indicates that the sign is valid.

---

<!-- page:42 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **29** 

The result does not have the sign that we want, but the Parity/Overflow flag indicates that two's complement overflow has changed the real sign. 

We have to look for both a true positive (the sign we want, unaffected by overflow) or a false negative (the opposite of the sign we want, but inverted by two's complement overflow). 

###### _Examples_ 

1. Branch to DEST if the accumulator contains a signed number greater than or equal to the number VALUE. 

||CP|VALUE|;PERFORMTHECOMPARISON|
|---|---|---|---|
||JP|PE.FNEG|;DIDOVERFLOWOCCUR?|
||JP|P.DEST|;NO.BRANCHIFRESULTPOSITIVE|
||JR|DONE||
|FNEG;|JP|M.DEST|;YES.BRANCHIFRESULTNEGATIVE|
|DONE:|NOP|||

There are no relative jumps based on the Parity/Overflow flag. 

2. Branch to DEST if the accumulator contains a signed number less than the contents of memory address ADDR. 

||LD
CP|HL.ADDR
(HU|;PERFORMTHECOMPARISON|
|---|---|---|---|
||JP
JP|PE.FPOS
M.DEST|;DIDOVERFLOWOCCUR?
;NO.BRANCHIFRESULTNEGATIVE|
||JR|DONE||
|FPOS:|JP|P.DEST|;YES.BRANCHIFRESULTPOSITIVE|
|DONE:|NOP|||

Remember, lP PE means "jump on overflow," while lP PO means "jump on no overflow." 

The programmer should also note that this is one of the few cases in which the Z80 is not fully upward-compatible with the 8080 microprocessor.<sup>9</sup> The 8080 has no overflow indicator and the P flag always indicates even parity. 

There are some cases in which overflow cannot occur and all we must do is use the Sign flag instead of the Carry flag for branching. These cases are the following: 

. The two numbers have the same sign. When this occurs, the difference is smaller in magnitude than the larger of the two numbers and overflow cannot occur. You can easily determine if two numbers have the same sign by EXCLUSIVE ORing them together and checking the Sign flag. Remember, the EXCLUSIVE OR of two bits is 1 if and only if the two bits have different values. 

XOR VALUE ;COULD OVERFLOW OCCUR? JP P.NOOVF ;NOT IF SIGNS ARE THE SAME

---

<!-- page:43 -->
**30** Z80 ASSEMBLV LANGUAGE SUBROUTINES 

. A value is being compared with zero. In this case, the Sign flag must be set and examined. 

_Examples_ 

1. Jump to DEST if the accumulator contains a signed positive number. 

AND A ;SET FLAGS FROM VALUE IN A . .JP P, DEST 

2. Jump to DEST if an 8-bit register contains a signed negative number. 

INC reg ;SET FLAGS FROM VALUE IN REGISTER DEC reg .JP M, DEST 

This sequence does not affect the accumulator or the register. 

3. Jump to DEST if memory location ADDR contains a signed positive number. 

LD HL,ADDR ;POINT TO DATA IN MEMORY INC (HU DEC (HU **.** .IP P, DEST ;BRANCH IF DATA IS POSITIVE 

This sequence does not affect the accumulator or the memory location. 

Tables 1-7 and 1-8 summarize the common instruction sequences for making decisions with the Z80 microprocessor. Table 1-7 lists the sequences that depend only on the value in the accumulator; Table 1-8 lists the sequences that depend on numerical comparisons between the value in the accumulator and a specific number, the contents of a register, or the contents of a memory location (addressed through HL or an index register). Table 1-9 contains the sequences that depend only on the contents of a memory location. 

###### LOOPING
The simplest way to implement a loop (that is, to repeat a sequence of instructions) with the Z80 microprocessor is to perform the following steps: 

I. Load register B with the number of times the sequence is to be repeated. 

2. Execute the sequence. 

3. Use the DJNZ instruction to decrement register B and return to Step 2 if the result is not O. 

The DJNZ instruction is useful for loop control since it combines a decrement and a conditional relative branch. Note that DJNZ always operates on register Band

---

<!-- page:44 -->
CHAPTER 1· GENERAL PROGRAMMING METHODS **31** 

**Table 1·7.** Decision Sequences Depending on the Accumulator Alone 

|Condition|Flag Setting Instruction|ConditionalJump|
|---|---|---|
|Any bit = 0|BIT n,A|JRZorJPZ|
|Any bit = I|BIT n,A|JRNZorJPNZ|
|Bit 7 = 0|RLA, RLCA,orADDA,A|JRNCorJPNC|
|Bit7=I|RLA, RLCA,orADDA,A|JRCorJPC|
|Bit6=0|ADDA,A|JPP|
|Bit6=I|ADDA,A|JPM|
|Bit0=0|RRAorRRCA|JRNCorJPNC|
|BitO=I|RRAorRRCA|JRCorJPC|
|Equals zero|ANDAorORA|JRZorJPZ|
|Not equal to zero|ANDAorORA|JRNZorJPNZ|
|Positive (MSB = 0)|ANDAorORA|JPP|
|Negative (MSB = I)|ANDAorOR A|JPM|

**Table 1·8.** Decision Sequences Depending on Numerical Comparisons with the Accumulator (Using CP) 

|Condition|ConditionalJump|
|---|---|
|Equal|JRZorJPZ|
|Not equal|JRNZorJPNZ|
|Greater thanorequal (unsigned)|JRNCorJPNC|
|Less than (unsigned)|JRCorJPC|
|Greaterthanorequal (signed)|JPP (assumingnooverflow)|
|Less than (signed)|JPM (assuming no overflow)|

Note: All conditions assume that the accumulator contains the primary operand; for example, less than means "accumulator less than other operand." 

**Table 1·9.** Decision Sequences Depending on a Memory Location Alone 

|Condition|Flag Setting Instruction(s)|ConditionalJump|
|---|---|---|
|Any bit = 0|BIT n, (HL)or(xy+OFFSET)|JRZorJPZ|
|Any bit = I|BIT n,(HL)or(xy+OFFSET)|JRNZorJPNZ|
|=0|INC,DEC|JRZorJPZ|
|=1'0|INC, DEC|JRNZorJPNZ|

---

<!-- page:45 -->
**32** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

branches if B is not decremented to 0 - the instruction set does not provide any other combinations. However, DJNZ has limitations: It allows only an 8-bit counter and an 8-bit offset for the relative branch (the branch is thus limited to 129 bytes forward or 126 backward from the first byte of the instruction). 

Typical programs look like the following: 

LOOP: 

LD B.NTIMES JNTIMES = NUMBER OF REPETITIONS Instructions to be rep~ated 

DJNZ LOOP 

We could, of course, use other 8-bit registers or count up rather than counting down. These alternative approaches would require a slightly different initialization, an explicit DEC or INC instruction, and a conditional JR or JP instruction. In any case, the instructions to be repeated must not interfere with the counting of the repetitions. Note that register B is special, and most programmers reserve it as a loop counter. 

The 8-bit length of register B limits this simple loop to 256 repetitions. The programmer can provide larger numbers of repetitions by nesting single-register loops or by using a register pair as illustrated in the following examples: 

. Nested loops 

|LOOPO:
LOOPI:|LD
LD|C.NTIMM
B.NTIML|JSTARTOUTERCOUNTER
;STARTINNERCOUNTER|
|---|---|---|---|
|||Instructions|toberepeated|
||DJNZ
DEC
|LOOPI
C
|JDECREMENTINNERCOUNTER
JDECREMENTOUTERCOUNTER|
||JR|NZ,LOOPO||

The outer loop restores the inner counter (register B) to its starting value (NTIML) after each decrement of the outer counter (register C). The nesting produces a mUltiplicative factor-the instructions starting at LOOPI are repeated NTIMM X NTIML times. We use register B as the inner counter to take maximum advantage of DJNZ. (Clearly, the inner loop is executed many more times than the outer loop.) 

. A register pair as 16-bit counter 

LD BC, NTIMES ;INITIALIZE 16-BIT COUNTER LOOP: Instructions to be repeated DEC BC LD A,B JTEST 16-BIT COUNTER FOR ZERO OR C JR NZ,LOOP

---

<!-- page:46 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **33** 

The extra steps are necessary because DEC rp (or DEC xy) does not affect the Zero flag (so there is no way of telling if the count has reached 0). The simplest way to determine if a 16-bit register pair contains 0 is to logically OR the two registers. The result of the logical OR is 0 if and only if all bits in both registers are O's. Check this procedure by hand if you are not sure why it works. A major drawback to this approach is its use of the accumulator, which requires saving the previous contents if they are needed in the next iteration. 

###### ARRAY MANIPUlATION
The simplest way to access a particular element of an array is to place the element's address in register pair HL. In this way, it is possible to 

· Manipulate the element by referring to it indirectly, that is, as (HL). 

· Access the succeeding element (at the next higher address) by using INC to increment register pair HL or access the preceding element (at the next lower address) by using DEC to decrement HL. 

· Access an arbitrary element by loading another register pair with the element's offset from the address in HL and using the ADD HL instruction. If the offset is fixed, we can also use indexing from a base address in either index register. 

Typical array manipulation procedures are easy to program if the array is onedimensional and the elements each occupy one byte. Some examples are 

· Add an element of an array to the accumulator. Assume that the address of the element is in register pair HL. Update HL so that it contains the address of the succeeding 8-bit element. 

Check to see if an element of an array is 0 and add 1 to register C if it is. Assume that the element's address is in register pair HL. Update HL so that it contains the address of the preceding 8-bit element. 

||LD|A,(HU|;GETCURRENTELEMENT|
|---|---|---|---|
||AND|A|;ISITZERO?|
||,JR|NZ,UPDDT||
||INC|C|;YES,ADD1TOCOUNTOFZEROS|
|UPDDT:|DEC|HL|;ADDRESSPRECEDINGELEMENT|

· Load the accumulator with the 35th element of an array. Assume that the base address of the array is in register pair HL. 

|LD|DE,35|GETOFFSETFORREQUIREDELEMENT|
|---|---|---|
|ADD|
HL,DE|
CALCULATEADDRESSOFELEMENT|
|LD|
A,(HL)|OBTAINTHEELEMENT|

---

<!-- page:47 -->
**34** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

ADD HL,DE performs a 16-bit addition, using register pair HL as a 16-bit accumulator. Note that the 16-bit offset in register pair DE can be either positive or negative. The following single instruction performs the same task if the offset is an 8-bit unsigned number and the base address is in an index register: 

LD A,(xy+35) ;OBTAIN THE ELEMENT IN ONE STEP 

Manipulating array elements becomes more difficult if more than one element is needed during each iteration (as in a sort that requires interchanging of elements), if the elements are more than one byte long, or if the elements are themselves addresses (as ina table of starting addresses). The basic problems are the lack of indexing with a variable offset and the lack of instructions that access 16-bit items indirectly. Some examples of more general array manipulation are 

. Load register pair DE with a 16-bit element of an array (stored LSB first). The starting address ofthe element is in register pair HL. Update HL so that it points to the next 16-bit element. 

|LD|E,(HU
;GETLSB|OFELEMENT|
|---|---|---|
|INC|HL||
|LD|D,(HU
;GETMSB|OFELEMENT|
|INC|HL
;ADDRESS|NEXTELEMENT|

Exchange an element of an array with its successor if the two are not already in descending order. Assume that the elements are 8-bit unsigned numbers and that the address of the current element is in register pair HL. Update HL so that it contains the address of the successor element. 

||LD
INC|A,(HU
(HU|;GETCURRENTELEMENT|
|---|---|---|---|
||CP|(HU|; I SITLESSTHANSUCCESSOR?|
||JR|NC,DONE|;NO,NOINTERCHANGENECESSARY|
||LD|B,(HU|;YES,STARTTHEINTERCHANGE|
||LD|(HU,A|;CURRENTELEMENTTONEWPOSITION|
||DEC|HL||
||LD
INC|(HU,B
HL|;SUCCESSORELEMENTTONEWPOSITION|
|DONE:|NOP|||

This procedure is awkward because the processor can address only one element at a time using HL. Clearly, the problem would be even more serious if the two elements were more than one position apart. 

An alternative approach is to use an index register; that is, 

||LD|A,(xy+O)|;GETCURRENTELE|MENT|
|---|---|---|---|---|
||CP|(Xy+1)|;ISITLESSTHAN|SUCCESSOR?|
||JR|NC,DONE|;NO,NOINTERCHA|NGENECESSARY|
||LD|B, (Xy+O)|;YES,STARTTHE|INTERCHANGE|
||LD|(xy+1),A|;CURRENTELEMENT|TONEWPOSITION|
||LD|(xy+O),B|;SUCCESSORELEME|NTTONEWPOSITION|
|DONE:|INC|xy|;MOVEONTONEXT|PAIR|

---

<!-- page:48 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **35** 

Load the accumulator from the 12th indirect address in a table. Assume that the base address of the table is in register pair HL. 

LD DE,24 ;GET DOUBLED OFFSET FOR ELEMENT ADD HL,DE ;CALCULATE STARTING ADDRESS OF ELEMENT LD E, (HU ;GET LSB OF INDIRECT ADDRESS INC HL LD D, (HU ;GET MSB OF INDIRECT ADDRESS LD A, <DE) ; OBTAIN DATA FROM INDIRECT ADDRE::;S 

An alternative approach using an index register is 

LD A,(xy+24) ;GET LSB OF INDIRECT ADDRESS LD E,A LD A,(xy+25) ;GET MSB OF INDIRECT ADDRESS LD D,A LD A, <DE) ;OBTAIN DATA FROM INDIRECT ADDRESS 

Note that in either approach you must double the index to handle tables containing addresses, since each 16-bit address occupies two bytes of memory. 

Some ways to simplify array processing are 

· Keep the base address of the table or array in register pair DE (or BC), so ADD HL or ADD xy does not destroy it. 

· Use ADD A,A to double an index in the accumulator. The doubled index can then be used to handle arrays or tables consisting of 16-bit elements. ADD HL,HL or ADD xy,xy may be used to double 16-bit indexes. 

· Use EX DE,HL to move addresses to and from register pair HL. 

Chapters 5 and 9 contain further examples of array manipulation. 

###### Block Move and Block Compare Instructions
Another way to simplify array processing is to use the Z80's block move and block compare instructions. The block move instructions not only transfer data from one memory location to another without using the accumulator, but they also update the array pointers and decrement a 16-bit loop counter. Thus, a block move instruction can replace a sequence of load, increment, and decrement instructions. Repeated block move instructions continue transferring data, updating the pointers, and decrementing the counter until the counter is decremented to zero. Block compare instructions are similar to block moves, except that only a single pointer is involved (the other operand is in the accumulator), and the repeated versions also terminate if the operands being compared are equal (this is referred to as a _true comparison)._ 

A further convenience of block moves and block compares is that they solve the problem of testing a 16-bit counter for O. Both block moves and block compares clear

---

<!-- page:49 -->
**36** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

the Parity/Overflow flag if the 16-bit counter (always in register pair BC) is decremented to zero, and set the Parity/Overflow flag otherwise. Note that the indicator is the Parity/Overflow flag, _not_ the Zero flag. 

The block move and compare instructions are the following: 

· LDI (LDD) moves a byte of data from the address in HL to the address in DE, decrements BC, and increments (decrements) DE and HL. 

· LDIR (LDDR) repeats LDI (LDD) until BC is decremented to o. 

· CPI (CPD) compares the accumulator to the data at the address in HL, decrements BC, and increments (decrements) HL. Both CPI and CPD set the Zero flag if the operands being compared are equal, and clear the Zero flag otherwise. 

· CPIR (CPDR) repeats CPI (CPD) until BC is decremented to O. 

Note that block moves reserve BC, DE, and HL for special purposes, while block compares reserve only BC and HL. 

_Examples_ 

1. Move a byte of data from memory location ADDRI to memory location ADDR2. 

|LD|BC.l|~NUMBEROFBYTESTOMOVE=1|
|---|---|---|
|LD|DE.ADDRl|~INITIALIZESOURCEPOINTER|
|LD|HL.ADDR2|~INITIALIZEDESTINATIONPOINTER|
|LDI|orLDD|~MOVEABYTEOFDATA|

Obviously, the overhead of loading all the register pairs makes it uneconomical to use LDI or LDD to move a single byte of data. 

2. Move two bytes of data from memory locations ADDRI and ADDRI+ I to memory locations ADDR2 and ADDR2+ 1. 

<!-- Start of picture text -->
LD  BC.2  ;NUMBER  OF  BYTES  TO  MOVE  = 2
LD  DE.ADDRl  ; INITIALIZE  SOURCE  POINTER
LD  HL.ADDR2  ;INITIALIZE  DESTINATION  POINTER
LDIR  ;MOVE  TWO  BYTES  OF  DATA
<!-- End of picture text -->

###### or 

<!-- Start of picture text -->
LD  BC.2  ;NUMBER  OF  BYTES  TO  MOVE  = 2
LD  DE.ADDR1+l  ; INITIALIZE  SOURCE  POINTER
LD  HL.ADDR2+1  ; INITIALIZE  DESTINATION  POINTER
LDDR  ;MOVE  TWO  BYTES  OF  DATA
<!-- End of picture text -->

The block move instructions become more useful as the number of bytes to be moved increases.

---

<!-- page:50 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **37** 

3. Move ten bytes of data from memory locations starting at ADDRI to memory locations starting at ADDR2. 

LD BC,10 ;NUMBER OF BYTES TO MOVE = 10 LD DE,ADDRl ;INITIALIZE SOURCE POINTER LD HL,ADDR2 ; INITIALIZE DESTINATION POINTER LDIR ;MOVE TEN BYTES OF DATA 

or 

LD BC,10 ;NUMBER OF BYTES TO MOVE = 10 LD DE,ADDR1+9 ;INITIALIZE SOURCE POINTER LD HL,ADDR2+9 ,INITIALIZE DESTINATION POINTER LDDR ;MOVE TEN BYTES OF DATA 

4. Examine memory locations starting at ADDR until one is encountered that contains 0 or until 256 bytes have been examined. 

LD BC,100H ;MAXIMUM LENGTH = 100 HEX = 256 LD HL,ADDR ;POINT TO START OF SEARCH AREA SUB A ;GET ZERO FOR COMPARISON CPIR 

The final value of the Zero flag indicates why the program exited. 

Zero flag = 1 if the program found a 0 in memory. 

Zero flag = 0 if the program decremented BC to O. 

The block move and block compare instructions are convenient, but their forms are restricted and their applications are limited. The programmer must remember the following: 

. BC always serves as the counter; it is decremented after each iteration. The Parity / Overflow flag _(not_ the Zero flag) indicates whether BC has been decremented to O. Be careful-the P / V flag is set to 0 ifBC has been decremented toO; the polarity is opposite of that used with the Zero flag. Thus, after a block move or block compare, the relevant conditional branches have the following meanings: 

lP PE means "branch if BC has not been decremented to 0." 

lP PO means "branch if BC has been decremented to 0." 

HL always serves as the source pointer in block moves and as the memory pointer in block compares. HL is incremented or decremented _after_ the data is transferred or a comparison is performed. 

. DE always serves as the destination pointer in block moves; it is not used in block compares. Like HL, DE is incremented or decremented _after_ the data is transferred. Note also that LDI and LDIR increment both HL and DE, while LDD and LDDR decrement both pairs.

---

<!-- page:51 -->
**38** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

• Repeated block comparisons exit if either a true comparison occurs or Be is decremented to O. Testing the Zero flag will determine which condition caused the exit. 

###### TABLE LOOKUP
Although the Z80 processor has indexing, the calculations required for table lookup must be performed explicitly using the ADD HL or ADD xy instruction. This is because the Z80's indexing assumes a variable 16-bit address in an index register and a fixed 8-bit offset. As with array manipulation, table lookup is simple if the table consists of 8-bit data items; it is more complicated if the table contains longer items or addresses. The instructions EX DE,HL and lP (HL) or lP (xy) can be useful, but require the programmer to place the results in specific 16-bit registers. 

_Examples_ 

1. Load the accumuiator with an element from a table. Assume that the base address of the table is BASE (a constant) and the 16-bit index is in memory locations INDEX and INDEX+I (MSB in INDEX+1). 

|LD|DE.BASE|;OETBASEADDRESS|
|---|---|---|
|LD|HL.(INDEX)|;OETINDEX|
|ADD|
HL.DE|
;CALCULATEADDRESSOFELEMENT|
|LD|A.(HU|
;OBTAINTHEELEMENT|

Reversing the roles of DE and HL would slow down the program since LD DE,(ADDR) executes more slowly and occupies more memory than does LD HL,(ADDR). This asymmetry is caused by the fact that only LD HL,(ADDR) is an original 8080 instruction; the direct loads of other register pairs (including the stack pointer) are additions to the underlying 8080 instruction set. 

2. Load the accumulator with an element from a table. Assume that the base address of the table is BASE (a constant) and the index is in the accumulator. 

|LD|L.A|;EXTENDINDEXTO16 BITSINHL|
|---|---|---|
|LD|H.O||
|LD|DE.BASE|;OETBASEADDRESS|
|ADD
|HL.DE|;CALCULATEADDRESSOFELEMENT
|
|LD|A.(HU|;OBTAINTHEELEMENT|

3. Load register pair DE with a 16-bit element from a table. Assume that the base address of the table is BASE (a constant) and the index is in the accumulator. 

ADD A.A ;DOUBLE INDEX FOR 16-BIT ELEMENTS LD L,A ;EXTEND INDEX TO 16 BITS LD H,O

---

<!-- page:52 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **39** 

LD BC,BASE ;GET BASE ADDRESS ADD HL,BC ;CALCULATE STARTING ADDRESS LD E, (HU ;GET LSB OF ELEMENT INC HL LD D, (HU ;GET MSB OF ELEMENT 

You can also use the instruction ADD HL,HL to double the index; it is slower than ADD A,A but it automatically handles cases in which the doubled index is too large for 8 bits. 

4. Transfer control Uump) to a 16-bit address obtained from a table. Assume that the base address ofthe table is BASE (a constant) and the index is in the accumulator. 

|ADD|A,A|;DOUBLEINDEXFOR16-BITELEMENTS
|
|---|---|---|
|LD|L,A|;EXTENDINDEXTO16BITS|
|LD|H,O||
|LD|BC,BASE|;GETBASEADDRESS|
|ADD|HL,BC|;CALCULATESTARTINGADDRESS|
|LD|E,(HU|;GETLSBOFDESTINATION|
|INC|HL
||
|LD|D,(HU|;GETMSBOFDESTINATION|
|EX|DE,HL||
|.JP|(HU|;,JUMPTODESTINATION|

The common uses of jump tables are to implement CASE statements (multi-way branches used in languages such as FORTRAN, Pascal, and PLjI), to decode commands from a keyboard, and to respond to function keys on a terminal. 

###### CHARACTER MANIPUlATION
The easiest way to manipulate characters on the Z80 processor is to treat them as unsigned 8-bit numbers. The letters and digits form ordered subsequences of the ASCII character set (for example, the ASCII version of the letter A is one less than the ASCII version of B). Appendix C contains a complete ASCII character set. 

_Examples_ 

1. Branch to address DEST if the accumulator contains ASCII E. 

CP "E" ;IS DATA ASCII E? ... IR Z,DEST ;YES, BRANCH 

2. Search a string starting at address STRNG until a non-blank character is found. 

||LD|HL,STRNG|;POINTTO|STARTOFSTRING|
|---|---|---|---|---|
|EXAMC:|LD|A,(HL)|;GETNEXT|CHARACTER|
||CP||;ISITA|BLANK?|
||JR|NZ,DONE|;NO,DONE||

---

<!-- page:53 -->
**40** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

INC HL ~YES. PROCEED TO NEXT CHARACTER JP EXAMC DONE: NOP LD HL.STRNG-l ~POINT TO BYTE BEFORE STRING EXAMC: INC HL LD A. (HU ,GET NEXT CHARACTER CP ~ IS IT A BLANK? JR Z.EXAMC ,YES. KEEP LOOKING 

or 

We could make either version execute faster by placing the blank character in a general-purpose register (for example, register C) and comparing each character with that register (using CP C) rather than with an immediate data value. 

We could also use the block compare instructions which combine the comparison and the incrementing ofthe pointer in HL. The CPI instruction, for example, not only compares the accumulator with the data at the address in HL, but also increments HL and decrements Be. Thus, the program using CPI is 

LD HL.STRNG ,POINT TO START OF STRING LD A." ~OET A BLANK FOR COMPARISON EXAMC: CPI ,IS NEXT CHARACTER A BLANK? JR Z.EXAMC ,YES. KEEP LOOKINO 

The CPI instruction sets the Zero flag to I if the operands being compared are equal and to 0 ifthey are not equal. It also sets the Parity / Overflow flag to 0 if it decrements BC to 0 and to I if it does not, thus allowing the programmer to check easily for the termination of the string as well as for a true comparison. We cannot use CPIR here, since it would terminate as soon as a blank character (rather than a non-blank character) was found. 

3. Branch to address DEST if the accumulator contains a letter between C and F, inclusive. 

CP "C'" ~IS DATA BELOW C? JR C.DONE ,YES. DONE CP "0" ,IS DATA BELOW G? JR C.DEST ,YES. MUST BE BETWEEN C AND F DONE: NOP 

We have taken advantage of the fact that G follows F numerically in ASCII, just as it does in the alphabet. Chapter 8 contains further examples of string manipulation. 

###### CODE CONVERSION
You can convert data from one code to another using arithmetic or logical operations (if the relationship is simple) or lookup tables (if the relationship is complex).

---

<!-- page:54 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **41** 

_Examples_ 

1. Convert an ASCII digit to its binary-coded decimal (BCD) equivalent. 

SUB ~O~ ;CONVERT ASCII TO BCD 

Since the ASCII digits form an ordered subsequence of the code, all that must be done is subtract the offset (ASCII 0). 

You can also clear bits 4 and 5 with the instruction 

AND 11001111B ;CONVERT ASCII TO BCD 

Either the arithmetic instruction or the logical instruction will convert ASCII 0 (3016) to decimal 0 (0016). 

2. Convert a binary-coded-decimal (BCD) digit to its ASCII equivalent. 

ADD A,~O~ ;CONVERT BCD TO ASCII 

The inverse conversion is equally simple. Bits 4 and 5 can be set with the instruction OR 00110000B ;CONVERT BCD TO ASCII 

Either the arithmetic instruction or the logical instruction will convert decimal 6 (0616) to ASCII 6 (3616). 

3. Convert one 8-bit code to another using a lookup table. Assume that the lookup table starts at address NEWCD and is indexed by the value in the original code (for example, the 27th entry is the value in the new code corresponding to 27 in the original code). Assume that the data is in memory location CODE. 

LD A, (CODE) ;GET THE OLD CODE LD L,A ;EXTEND INDEX TO 16 BITS LD H,O LD DE,NEWCD ;GET BASE ADDRESS ADD HL,DE ;CALCULATE ADDRESS OF ELEMENT LD A, (HU ;GET THE ELEMENT 

Indexed addressing cannot be used here, since memory location CODE contains a variable value. 

Chapter 4 contains further examples of code conversion. 

###### MULTIPLE·PRECISION ARITHMETIC
Multiple-precision arithmetic requires a series of 8-bit operations. They are . Clear the Carry flag initially, since there is never a carry into or borrow from the least significant byte.

---

<!-- page:55 -->
**42** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

. Use the Add with Carry (ADC) or Subtract with Carry (SBC) instruction to perform an 8-bit operation and include the carry or borrow from the previous operation. 

A typical 64-bit addition program is 

||LD
|B,S
|,NUMBEROFBYTES=8
|
|---|---|---|---|
||SUB|A|;CLEARCARRYINITIALLY
|
||LD
|HL,NUMI
|,POINTTOSTARTOFNUMBERS|
||LD
|DE,NUM2
||
|ADDS:|LD
|A,(DE)
|,OETABYTEOFONEOPERAND
|
||ADC
|A,(HU
|,ADDABYTEOFTHEOTHEROPERAND
|
||LD
|(HU,A|,STORETHES-BITSUM
|
||INC
|DE|;UPDATEPOINTERS|
||INC|HL||
||DJNZ|ADDS|,COUNTBYTEOPERATIONS|

Chapter 6 contains further examples. 

###### MULTIPLICATION AND DIVISION
There are many ways to implement multiplication. One approach is to convert multiplication by a small integer into a specific short sequence of additions and left shifts. 

_Examples_ 

1. Multiply the contents of the accumulator by 2. 

ADD. A, A , DOUBLE A Multiply the contents of the accumulator by of the accumulator by the accumulator by 5. LD B,A ADD A,A ,A TIMES 2 ADD A,A ,A TIMES 4 ADD A,B ;A TIMES :5 

2. Multiply the contents of the accumulator by of the accumulator by the accumulator by 5. 

Both examples assume that no carries ever occur. ADD HL could be similarly used to produce a 16-bit result. 

This approach is often handy in accessing elements of two-dimensional arrays. For example, assume a set oftemperature readings taken at four different positions in each of three different storage tanks. Organize the readings as a two-dimensional array T(I,l), where I is the tank number (I, 2, or 3) and _1_ identifies the position in the tank (I, 2, 3, or 4). Store the reading in the computer's memory one after another as follows, starting with the reading at position I of tank I: 

BASE T<1,1> Reading at tank 1, position 1 BASE+l 1< 1,2) Reading at tank 1, position 2 BASE+2 T(1,3) Reading at tank 1, position 3

---

<!-- page:56 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **43** 

BASE+3 T< 1. 4) Reading at tank 1. pl::.si t ion 4 BASE+4 T<2,1) Reading at tank "-, '" PCIS i t ion 1 BASE+5 T(2,2) Reading at tank 2, position 2 BASE+6 T<2,3) Reading at tank 2, position 3 BASE+7 T<2,4) Reading at tank 2, pc,sition 4 BASE+8 T<3,1) Reading at tank 3, position 1 BASE+9 T<3,2) Reading at tank 3, position 2 BASE+I0 T(3,3) Reading at tank 3, posit ion 3 BASE+ll T<3,4) Reading at tank 3, pc'sition 4 

Generally, the reading T(I,J) is located at address BASE + 4 * (1-1) + (1-1). IfI is in the accumulator and J is in register B, the accumulator can be loaded with T(I,J) as follows: 

DEC A ;OFFSET FOR TANK I ADD A,A ;2 * (1-1) ADD A,A ;4 * (1-1) ADD A,B ;ADD OFFSET FOR POSITION J DEC A ;4 * (1-1) + (J-l) LD L,A ;EXTEND INDEX TO 16 BITS LD H,O LD DE, BASE ;GET BASE ADDRESS OF READINGS ADD HL,DE ;ACCESS DESIRED READING LD A, (HU ; FETCH T (I , • ..1) 

Extending this approach to handle arrays with more dimensions is shown in Chapter 5. 

Division by a power of 2 can be implemented as a series of right logical shifts. 

_Example_ 

Divide the contents of the accumulator by 4. 

SRL A ;DIVIDE A BY 2 SRL A ;AND THEN BY 2 AGAIN 

01 

RRA ;DIVIDE A BY 4 BY ROTATING IT TWICE RRA AND 00111111 B ; MAKE SH I FTS LOG I CAL BY CLEAR I NG MSB'- S 

The second alternative uses the one-byte instruction RRA, rather than the two-byte instruction SRL A. When mUltiplying or dividing signed numbers, be careful to separate the signs from the magnitudes. Replace logical shifts with arithmetic shifts that preserve the value of the sign bit. 

Other approaches to multiplication and division include algorithms involving shifts and additions (multiplication) or shifts and subtractions (division) as described in Chapter 6, and lookup tables as discussed previously in this chapter.

---

<!-- page:57 -->
44 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### LIST PROCESSING
Additional information on the following material can be found in an article by K.S. Shankar published in _IEEE Computer._ 10 

Lists can be processed like arrays if the elements are stored in consecutive addresses. If the elements are queued or chained, however, the limitations of the instruction set are evident because 

Indexed addressing allows only an 8-bit fixed offset. 

No indirect addressing is available, except through register pairs or index registers. Addresses in register pairs or index registers can be used only to retrieve or store 8-bit data. 

_Examples_ 

1. Retrieve an address stored starting at the address in register pair HL. Place the retrieved address in HL. 

LD E, (HU ;OET LSB OF LINK INC HL LD D, (HU ;OET MSB OF LINK EX DE,HL ;REPLACE CURRENT POINTER WITH LINK 

This procedure allows you to move from one element to another in a linked list. 

2. Retrieve data from the address currently in memory locations INDIR and INDIR+ 1 and increase that address by 1. 

LD HL,(INDIR);GET POINTER FROM MEMORY LD A, (HL) ;GET DATA USING POINTER INC HL ;UPDATE POINTER BY 1 LD <INDIR), HL 

This procedure allows the use of the address in memory as a pointer to the next available location in a buffer. 

3. Store an address from DE starting at the address currently in register pair HL. Increment HL by 2. 

LD (HL),E ;STORE LSB OF POINTER INC HL LD (HL),D ;STORE MSB OF POINTER INC HL ;COMPLETE UPDATING OF HL 

This procedure allows building a list of addresses. Such a list could be used, for example, to write threaded code in which each routine concludes by transferring control to its successor. The list could also contain the starting addresses of a series of test procedures or tasks or the addresses of memory locations or _II_ 0 devices assigned by the operator to particular functions.

---

<!-- page:58 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **45** 

###### GENERAL DATA STRUCTURES
Additional information on the following material can be found in the book _Data Structures Using Pascal_ by A. Tenenbaum and M. Augenstein. I I There are several versions of this book by the same authors for different languages and computers. 

More general data structures can be handled using the procedures for array manipulation, table lookup, and list processing that have been described earlier. The key limitations in the instruction set are the same ones mentioned in the discussion of list processing. 

###### _Examples_ 

1. Queues or **linked** lists. Assume there is a queue header consisting of the base address of the first element in memory locations HEAD and HEAD+ 1. If there are no elements in the queue, HEAD and HEAD+ 1 both contain O. The first two locations in each element contain the base address of the next element or 0 if there is no next element. 

. Add an element to the head of the queue. Assume that the element's base address is in DE. 

|LD
LD
|HL,HEAD
A,(HU
|;REPLACEHEAD,SAVINGOLDVALUE
;MOVELESSSIGNIFICANTBYTES|
|---|---|---|
|LD
INC|(HU,E
HL||
|LD
|B,(HU
|;MOVEMORESIGNIFICANTBYTES|
|LD|(HU,D||
|LD
|<DE),A
|;NEWHEADPOINTSTOOLDHEAD
|
|LD
INC
|A,B
DE
|;INCLUDINGMORESIGNIFICANTBYTES|
|LD|(DE), A||

Remove an element from the head of the queue and set the Zero flag if no element is available. Place the base address of the element (or 0 if there is no element) in DE. 

||LD|HL,HEAD
|;OBTAINHEADOFQUEUE
|
|---|---|---|---|
||LD
INC|E,(HU
HL|;LESS SIGNIFICANTBYTE|
||LD
LD|D,(HU
A,D|;MORESIGNIFICANTBYTE|
||OR|E|;ANYELEMENTSINQUEUE?
|
||.JR
INC
LD|Z,DONE
DE
A,(DE)
|;NO,DONE
;YES,MAKENEXTELEMENTNEWHEAD|
||LD
DEC|(HU,A
DE|;MORESIGNIFICANTBYTE|
||DEC|HL
||
||LD|(DE),A|;LESSSIGNIFICANTBYTE|
||LD|(HU,A||
|DONE:|NOP|||

---

<!-- page:59 -->
**46** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Since no instruction after OR E affects any flags, the final value of the Zero flag indicates whether the queue was empty. 

2. Stacks. Assume there is a stack structure consisting of 8-bit elements. The address of the next empty location is in addresses SPTR and SPTR+ 1. The lowest address that the stack can occupy is LOW and the highest address is HIGH. Note that this software stack grows up in memory (toward higher addresses), whereas the Z80's hardware stack grows down (toward lower addresses). 

. If the stack overflows, set the Carry flag and exit. Otherwise, store the accumulator in the stack and increase the stack pointer by 1. Overflow means that the stack has expanded beyond its assigned area. 

||LD
EX
|HL.(SPTR)
DE.HL
|,GETTHESTACKPOINTER
|
|---|---|---|---|
||LD
ADD|HL.-(HIGH+l)
HL.DE
|,CHECKFORSTACKOVERFLOW
,SETCARRYIFSTACKOVERFLOWS
|
||JR
|C.DONE
|,ANDEXITONOVERFLOW
|
||EX
|DE.HL|,GETSTACKPOINTERBACK
|
||LD
|(HU.A
|,STOREACCUMULATORINSTACK
|
||INC
LD
|HL
(SPTR).HL|,UPDATESTACKPOINTER|
|DONE:|NOP|||

. If the stack underflows, set the Carry flag and exit. Otherwise, decrease the stack pointer by 1 and load the accumulator from the stack. Underflow means that an attempt has been made to remove data from an empty stack. 

||LD
|HL.(SPTR)
|,GETTHESTACKPOINTER|
|---|---|---|---|
||EX
|DE.HL
||
||LD
|HL.-(LOW+l)
|,CHECKFORSTACKUNDERFLOW
|
||ADD
|HL.DE
|,CLEARCARRYIFSTACKUNDERFLOWS
|
||JR
|NC.DONE
|,ANDEXITONUNDERFLOW
|
||EX
|DE.HL
|;GETSTACKPOINTERBACK
|
||DEC
|HL|,UPDATESTACKPOINTER
|
||LD
|A,(HU
|;LOADACCUMULATORFROMSTACK
|
||LD
|(SPTR).HL|,RESTORESTACKPOINTER
|
|DONE:|CCF||,SETCARRYONUNDERFLOW|

Both example programs utilize the fact that ADD HL affects only the Carry flag. Remember, AD D HL does not affect the Zero flag. Note also that DEC rp and INC rp do not affect any flags. 

###### PARAMETER PASSING TECHNIQUES
The most common ways to pass parameters on the Z80 microprocessor are 

**1. In** registers. Seven 8-bit primary user registers (A, B, C, D, E, H, and L) are available, and the three register pairs (BC, DE, and HL) and two index registers (IX

---

<!-- page:60 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS 47 

and IY) may be used readily to pass addresses. This approach is adequate in simple cases, but it lacks generality and can handle only a limited number of parameters. The programmer must remember the normal uses of the registers in assigning parameters. In other words, 

· The accumulator is the obvious place to put a single 8-bit parameter. 

· Register pair HL is the obvious place to put a single address-length (16-bit) parameter. 

· Register pair DE is a better place to put a second address-length parameter than register pair Be, because of the EX DE,HL instruction. 

· An index register (IX or IY) is the obvious place to put the base address of a data structure when elements are available at fixed offsets. 

This approach is reentrant as long as the interrupt service routines save and restore all the registers. 

2. **In** an assigned area of memory. There are two ways to implement this approach. One is to place the base address of the assigned area in an index register. Then particular parameters may be accessed with fixed offsets. The problem here is that the Z80's indexing is extremely time-consuming. An alternative is to place the base address in HL. Then parameters must be retrieved in consecutive order, one byte at a time. 

In either alternative, the calling routine must store the parameters in memory and load the starting address into the index register or HL before transferring control to the subroutine. This approach is general and can handle any number of parameters, but it requires a lot of management. If different areas of memory are assigned for each call or each routine, a unique stack is essentially created. If a common area of memory is used, reentrancy is lost. In this method, the programmer is responsible for assigning areas of memory, avoiding interference between routines, and saving and restoring the pointers required to resume routines after subroutine calls or interrupts. 

3. **In** program memory immediately following the subroutine call. If this approach is used, remember the following: 

. The base address of the memory area is at the top of the stack; that is, the base address is the normal return address, the location of the instruction immediately following the call. The base address can be moved to an index register by popping the stack with 

POP Xy :RETRIEVE BASE ADDRESS OF PARAMETERS 

N ow access the parameters with fixed offsets from the index register. For example, the accumulator can be loaded with the first parameter by using the instruction 

LD A, (Xy+O) :MOVE FIRST PARAMETER TO A

---

<!-- page:61 -->
**48** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

. All parameters must be fixed for a given call, since the program memory is typically read-only . 

. The subroutine must calculate the actual return address (the address immediately following the parameter area) and place it on top of the stack before executing a RET instruction. 

###### _Example_ 

Assume that subroutine SUBR requires an 8-bit parameter and a 16-bit parameter. Show a main program that calls SUBR and contains the required parameters. Also show the initial part of the subroutine that retrieves the parameters, storing the 8-bit item in the accumulator and the 16-bit item in register pair HL, and places the correct return address at the top of the stack. 

###### _Subroutine call_ 

CALL SUBR ;EXECUTE SUBROUTINE DEFB PAR8 ;8-BIT PARAMETER DEFW PAR16 ; 16-BIT PARAMETER next instruction 

###### _Subroutine_ 

SUBR: POP xy ;POINT TO START OF PARAMETER AREA LD A, (Xy+1) ;GET LSB OF 16-BIT PARAMETER LD E,A LD A,(xy+2) ;GET MSB OF 16-BIT PARAMETER LD D,A LD A,(xy+O) ;GET 8-BIT PARAMETER LD BC,3 ;UPDATE RETURN ADDRESS ADD xy,BC PUSH xy remainder of subroutine ••• RET ;RETURN TO NEXT INSTRUCTION 

The initial POP xy instruction loads the index register with the return address that CALL SUBR saved at the top of the stack. In fact, the return address does not contain an instruction; instead, it contains the first parameter (PAR8). The next instructions move the parameters to their respective registers. Finally, adding 3 to the return address and saving the sum in the stack makes the final RET instruction transfer control back to the instruction following the parameters. 

This approach allows parameter lists of any length. However, obtaining the parameters from memory and adjusting the return address is awkward at best; it becomes a longer and slower process as the number of parameters increases.

---

<!-- page:62 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **49** 

4. **In** the stack. When using this approach, remember the following: 

· CALL stores the return address at the top of the stack. The parameters that the calling routine placed in the stack begin at address ssss + 2, where ssss is the contents of the stack pointer. The l6-bit return address occupies the top two locations of the stack, and the stack pointer itself always refers to the lowest occupied address, not the highest empty one. 

· The subroutine can determine the value of the stack pointer (the location of the parameters) by (a) storing it in memory with LD (ADDR),SP or (b) using the sequence 

LD HL,O ~MOVE STACK POINTER TO HL ADD HL,SP 

This sequence places the stack pointer in register pair HL (the opposite of LD SP,HL). We can use an index register instead of HL if HL is reserved for other purposes. 

· The calling program must place the parameters in the stack and assign space for the results before calling the subroutine. It must also remove the parameters from the stack (often referred to as _cleaning the stack)_ afterward. Cleaning the stack is simple if the programmer always places the parameters above the empty area assigned to the results. Then the parameters can be removed, leaving the results at the top. The next example illustrates how this is done. An obvious alternative is for the results to replace some or all of the parameters. 

Stack locations can be allocated dynamically for results with the sequence 

LD HL,-NRESLT ~LEAVE ROOM FOR RESLILTS ADD HL,SP LD SP,HL 

This sequence leaves NRESLT empty locations at the top of the stack as shown in Figure 1-8. Of course, if NRESLT is small, simply executing DEC SP NRESLT times will be faster and shorter. The same approaches can be used to provide stack locations for temporary storage. 

###### _Example_ 

Assume that subroutine SUBR requires an 8-bit parameter and a l6-bit parameter, and that it produces two 8-bit results. Show a call of SUBR, the placing of the parameters in the accumulator and register pair HL, and the cleaning of the stack after the return. Figure 1-9 shows the appearance of the stack initially, after the subroutine call, and at the end. Using the stack for parameters and results will generally keep the parameters at the top of the stack in the proper order. In this case, there is no need to save the parameters or assign space in the stack for the results (they will replace some or all of the original parameters). However, space must be assigned on the stack for temporary storage to maintain generality and reentrancy.

---

<!-- page:63 -->
###### **50** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### _Calling program_ 

|LD|HL,-2|;LEAVEROOMONSTACKFORRESULT|
|---|---|---|
|ADD|HL,SP|;AGENERALWAYTOADJUSTSP|
|LD|SP,HL
||
|LD|HL,(PAR16|);OBTAIN16-BITPARAMETER|
|PUSH|HL
|;MOVE16-BITPARAMETERTOSTACK
|
|LD
|A,(PAR8)|;OBTAIN8-BITPARAMETER
|
|PUSH|AF|;MOVE8-BITPARAMETERTOSTACK|
|INC|SP|;REMOVEEXTRANEOUSBYTE|
|CALL|SUBR
|;EXECUTESUBROUTINE
|
|LD|HL,3|;CLEANPARAMETERSFROMSTACK|
|ADD|HL,SP||
|LD|SP,HL|;RESULTISNOWATTOPOFSTACK|

###### _Subroutine_ 

|SUBR:|LD
ADD
|HL,2
HL,SP|;POINTTOSTARTOFPARAMETERAREA
|
|---|---|---|---|
||LD
INC
|A,(HU
HL
|;GET8-BITPARAMETER
|
||LD
INC
|E,(HU
HL|;GET16-BITPARAMETER|
||LD
|D,(HU
||
||INC
|HL
||
||EX|DE,HL||
|||•remainder|ofsubroutine|
||RET|||

The first three instructions of the calling program could be replaced with two DEC SP instructions, and the last three instructions with three INC SP instructions. Note that only 16-bit register pairs can be moved to or from the stack. Remember, AF consists of the accumulator (MSB) and the flags (LSB). 

<!-- Start of picture text -->
ssss - NRESLT
E7:rt;t~~~; {
results in the  1-----1
stack  1-----1
ssss
1------1  •  1--------"
Stack  Stack
Pointer  Pointer
No values are placed in the locations.
The initial contents of the stack pointer are ssss.
<!-- End of picture text -->

**Figure 1·8.** The stack before and after assigning NRESL T empty locations for results

---

<!-- page:64 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **51** 

<!-- Start of picture text -->
Initial State of  Stack After Execution  Final State of
the Stack  0  fCALL SUBR  t e tac h S  k
ssss-7
LSB of return
address
MSB of return
address
8-bit
parameter
LSB  of l6-bit
parameter
MSB of 16-bit  ssss-2
parameter
Empty byte  Result #1
for result #1
Empty byte  Result #2
for result #2
ssss  ,  1
Stack  Stack  Stack
Pointer  Pointer  Pointer
<!-- End of picture text -->

The initial contents of the stack pointer are ssss. 

**Figure 1·9.** The effect of a subroutine on the stack 

###### SIMPLE INPUT/OUTPUT
Simple inputl output can be performed using either 8-bit device (port) addresses or full 16-bit memory addresses. The advantages of device addresses are that they are short and provide a separate address space for _110_ ports. The disadvantages are that only a few instructions (IN, OUT, and block _110_ instructions) use device addresses. If, on the other hand, _110_ devices occupy memory addresses, any instruction that references memory can also perform _II_ O. The problems with this approach are that it is non-standard, it makes it difficult for a reader to differentiate _110_ transfers from memory transfers, and it requires that some memory address space be reserved for _II_ 0 devices. 

###### _Examples_ 

I. Load the accumulator from input port 2. 

IN A,(2) ;READ FROM PORT 2 or LD C,2 ;PLlT PORT ADDRESS IN C IN A, (C) ;READ FROM PORT 2

---

<!-- page:65 -->
**52** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

The second alternative is longer but more flexible. The IN reg,(C) instruction allows the data to be obtained from any port and loaded into any register. On the other hand, IN A,(port) is limited to loading the accumulator from a fixed port address. The Sign and Zero flags can be set by IN reg,(C) for later testing, whereas IN A,(port) does not affect the flags. 

2. Load the accumulator from the input port addressed by the contents of memory location IPORT. 

LD A,(IPORT) ;GET DEVICE (PORT) ADDRESS LD C,A IN A,(C) ;READ DATA FROM INPUT PORT 

The port address can be readily changed (by changing RAM location IPORT) to accommodate multiple input devices attached to a single CPU or to handle different device addresses used in different models, configurations, or computers. 

3. Load the accumulator from the input port assigned to the memory address in HL. 

Here the same input routine can obtain data from any memory address. Of course, that memory address is no longer available for normal use, thus reducing the actual memory capacity of the computer. 

4. Store the accumulator in output port 6. 

or 

In the second alternative, the indirect port address can be changed easily to accommodate a different set of I/O ports or variable I/O devices. 

5. Store the accumulator in the output port addressed by the contents of memory location OPORT. 

LD HL,OPORT ;OBTAIN PORT ADDRESS LD C, (HU OUT (C),A ;SEND DATA TO OUTPUT PORT 

Here the port address is a variable. 

6. Store the accumulator in the output port assigned to the memory address in HL. 

LD (HU,A ;SEND DATA TO OUTPUT PORT

---

<!-- page:66 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **53** 

Here the same output routine can send data to any memory address. 

7. Set the Zero flag if bit 5 of port D416 is o. 

IN A, (OD4H) ;READ DATA FROM PORT D4 BIT S,A ; TEST BIT S 

If the bit position to be tested is 0, 6, or 7, a shift or AND A instruction can be used to test it. 

8. Load the Carry flag from bit 7 of the input port assigned to memory address 33A516· 

or 

LD A, (33ASH) ;OBTAIN DATA RLA ;MOVE SIGN BIT TO CARRY LD HL,(33A5H) RL (HU ;MOVE SIGN BIT OF INPUT DATA TO CARRY 

RL (HL) could have unpredictable side effects, since it will attempt to store its result back in the input port. Although the port is addressed as a memory location, it may not be writable (that is, it might act like a ROM location). For example, it could be attached to a set of switches that the microprocessor obviously cannot change. 

9. Set bit 5 of output port A516. 

LD A, 00 1 OOOOOB ;SET BIT S TO 1 OUT <OASH) , A ;MOVE THE BIT TO PORT AS 

To leave the other bits of port A516 unchanged, a copy of the data in RAM is needed. Then the following sequence will set bit 5 to 1. 

LD A, (COPY) ;GET COPY OF DATA SET S,A ;SET BIT S OUT (OASH),A ;UPDATE OUTPUT DATA LD (COPY),A ;UPDATE COPY OF DATA 

Note that the CPU cannot generally read an output port, and the input port with the same device address is not necessarily the same physical location. 

10. Clear bit 3 of the output port assigned to memory address B07016. 

LD HL, OB070H RES 3, (HU ; CLEAR BIT 3 

Even though the output port is addressed as a memory location, it may not be readable. If it is not, the overall effect of RES 3,(HL) will be uncertain; the instruction will surely clear bit 3, but it will assign the other bits of the port the values supposedly obtained by reading from them. These values are generally arbitrary unless the port is

---

<!-- page:67 -->
54 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

latched and buffered. Saving a copy of the data in RAM location TEMP removes the uncertainty. Now bit 3 can be cleared with the sequence 

|LD|HL,TEMP|||
|---|---|---|---|
|RES|3,(HL)|;SET BIT 3OF|COpy|
|LD|DE,B070H|||
|LDI||;SET BIT 3OF|OUTPUTDATAALSO|

###### Block Input and Output Instructions
The Z80 has special instructions that combine input or output with counting and updating of a memory pointer. These so-called block 1/ 0 instructions work much like the block move and block compare instructions discussed earlier. All block I/O instructions move data either from memory to an output port or from an input port to memory (without involving the accumulator), update (either increment or decrement) the memory pointer in register pair HL, and decrement the counter in register B. Note that block I/O instructions use an 8-bit byte counter in register B, whereas block move and block compare instructions use a 16-bit counter in Be. In block I/O instructions, register C always contains the device address. The only meaningful flag is the Zero flag; it is set to I if the instruction decrements B to 0, and to 0 otherwise. 

Repeated block I/O instructions continue transferring data, updating HL, and decrementing B until B is decremented to O. The drawback here is that continuous data transfers make sense only if the I/O device operates at the same speed as the processor. Obviously, most I/O devices operate much more slowly than the processor, and the programmer must introduce a delay between transfers. For example, the processor cannot transfer a block of data to or from a keyboard, printer, video display, or magnetic tape unit without waiting between characters. Thus, repeated block I/O instructions are useful only to transfer data to devices that operate at processor speed, such as a buffer memory or a peripheral chip. 

The Z80's block I/O instructions are the following: 

· INI (IN D) moves a byte of data from the port address in C to the memory address in HL, increments (decrements) HL, and decrements B. 

· INIR (INOR) repeats INI (INO) until B is decremented to O. 

· OUTI (OUTO) moves a byte of data from the memory address in HL to the port address in C, increments (decrements) HL, and decrements B. 

• OTIR (OTOR) repeats OUTI (OUTO) until B is decremented to O. 

Note that block I/O instructions reserve B, C, and HL, but not DE. These instructions also change all the flags except Carry, although only the Zero flag is meaningful.

---

<!-- page:68 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **55** 

_Examples_ 

1. Move a byte of data from memory address ADDR to output port OPORT. 

LD B,1 ;NUMBER OF BYTES = 1 LD C,OPORT ;PORT ADDRESS = OPORT LD HL,ADDR ;INITIALIZE MEMORY POINTER OUTI ;MOVE A BYTE OF DATA 

Obviously, the overhead of loading the registers makes it uneconomical to use OUTI to send a single byte of data. 

2. Move two bytes of data from input port IPORT to memory addresses ADDR and ADDR+ 1. Use subroutine DELAY to wait before each transfer; assume that DELAY provides the proper time interval without affecting any registers. 

||LD
LD|**B,.2**
C,IPORT
|;NUMBEROFBYTES=2
;PORTADDRESS=IPORT
|
|---|---|---|---|
||LD|HL,ADDR|; INITIALIZEMEMORYPOINTER
|
|INBYT:|CALL|DELAY|;WAITBEFOREEACHINPUTBYTE|
||INI||;READABYTEANDUPDATE|
||JR|NZ,INBYT||

The Zero flag indicates whether the counter in B has been decremented to O. Not only does INI transfer the data directly into memory, but it also increments HL and decrements B. 

3. Move ten bytes of data from memory addresses starting with ADDR to output port OPORT. Use subroutine DELAY to wait between bytes. 

||LD|B,10|;NUMBEROFBYTES=10|
|---|---|---|---|
||LD|C,OPORT|;PORTADDRESS=OPORT|
||LD|HL,ADDR|;INITIALIZEMEMORYPOINTER|
|OUTBYT:|OUTI||;WRITEABYTEANDUPDATE|
||CALL|DELAY|;WAITBETWEENBYTES|
||JR|NZ,OUTBYT||

We cannot use the repeated block output instruction OTIR, since it does not allow a delay between bytes. 

4. Move 30 bytes of data from an input buffer addressed through input port IPORT to memory addresses starting with ADDR. Assume that the processor can read successive bytes of data from the buffer without waiting. 

LD B,30 ;NUMBER OF BYTES = 30 LD C,IPORT ;PORT ADDRESS = IPORT LD HL,ADDR ;INITIALIZE MEMORY POINTER INIR ;READ A BLOCK OF DATA 

This sequence does not allow any programmed delay between input operations, so it makes sense only if the input device operates at the same speed as the processor.

---

<!-- page:69 -->
**56** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### LOGICAL AND PHYSICAL DMCES
One way to allow references to I/O devices by number is to use an 1/ 0 device table. An I/O device table assigns the actual I/O addresses _(physical devices)_ to the device numbers _(logical devices)_ to which a program refers. A systems program then uses the table to convert the device numbers into actual I/O addresses. 

The same applications program can be made to utilize different I/O devices by making the appropriate changes in the I/O device table. A program written in a high-level language may, for example, refer to input device #2 and output device #5. For testing purposes, an operator may assign devices #2 and #5 to be the input and output ports, respectively, of his or her console. For normal stand-alone operation, the operator may assign device #2 to be an analog input unit and device #5 the system . printer. For operation by remote control, the operator may assign devices #2 and #5 to be communications units used for input and output. 

This distinction between logical and physical devices can be implemented by using the instructions IN reg,(C) and OUT (C),reg. If a device table starting in address IOTBL and consisting of 8-bit device addresses is used, input and output are generalized as follows: 

Load the accumulator from a fixed device number DNUM. 

|LD
LD
IN|A.(IOTBL+DNUM)
C.A
.
A.(C)|;GETDEVICEADDRESS
,OBTAINDATAFROMDEVICE|
|---|---|---|
|Load the a|ccumulator from the|device number in memory location DEVNO.|
|LD
LD
LD|A.(DEVNO)
L.A
H.O|;GETDEVICENUMBER
;MAKEDEVICENUMBERINTOINDEX|
|LD
ADD
LD
IN|DE.IOTBL
HL.DE
C.(HL>
A.(C)|,GETBASEADDRESSOFDEVICETABLE
,ACCESSACTUALDEVICEADDRESS
,OBTAINDEVICEADDRESS
,'OBTAINDATAFROMDEVICE|
|Store the ac|cumulator in a fixe|d device number DNUM.|
|LD
LD
OUT|HL,IOTBL+DNUM
C,(HL>
(C),A|,GETDEVICEADDRESS
;SENDDATATODEVICE|

Store the accumulator in the device number in memory location DEVNO. 

|LD|B,A|,SAVEOUTPUTDATA|
|---|---|---|
|LD|A,<DEVNO)|,GETDEVICENUMBER|
|LD|L,A|,MAKEDEVICENUMBERINTOINDEX|
|LD|H.O||
|LD|DE,IOTBL|,GETBASEADDRESSOFDEVICETABLE|
|ADD|HL,DE
|,ACCESSACTUALDEVICEADDRESS|
|LD
|C,(HL>
|;OBTAINDEVICEADDRESS|
|OUT|(C),B|,SENDDATATODEVICE|

---

<!-- page:70 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS 57 

In real applications (see Chapter 10), the device table generally contains the starting addresses of _110_ subroutines _(drivers)_ rather than actual device addresses. 

###### STATUS AND CONTROL
Status and control signals can be handled like any other data. The only special problem is that the processor cannot ordinarily read output ports. To know the current contents of an output port, retain a copy in RAM of the data stored there. 

_Examples_ 

1. Branch to address DEST if bit 3 of input port 6 is 1. 

IN A.(6) ;READ STATUS FROM PORT 6 BIT 3.A ; TEST BIT 3 ,JR NZ. DEST ;BRANCH IF BIT 3 IS 1 

2. Branch to address DEST if bits 4,5, and 6 of input port STAT are 5 (101 binary). 

IN A.(STAT) ;READ STATUS AND 01110000B ;MASK OFF BITS 4.5,AND 6 CP 01010000B ;IS STATUS FIELD = 5? JR Z.DEST ;YES, BRANCH TO DEST 

3. Set bit 5 of output port CNTL to 1. Assume that a copy of the data is in a table starting at address OUTP. 

LD HL.OUTP+CNTL ;GET COPY OF DATA LD A. (HU OR 00100000B ;SET BIT 5 OF PORT OUT (CNTU.A ;SEND DATA TO OUTPUT PORT LD (HU .A;UPDATE COpy OF DATA 

Update the copy every time the data is changed. 

4. Set bits 2, 3, and 4 of output port CNTL to 6 (110 binary). Assume that a copy of the data is in a table starting at address OUTP. 

LD HL.OUTP+CNTL ; GET COPY OF DATA LD A. (HU AND 11100011B ;CLEAR BITS 2.3. AND 4 OR 00011000B ;SET CONTROL FIELD TO 6 OUT (CNTU.A ;SEND DATA TO OUTPUT PORT LD (HU.A ;UPDATE COpy OF DATA 

Retaining copies of the data in memory (or using the values stored in a latched, buffered output port) allows changing part of the data without affecting other parts that may have unrelated meanings. For example, changing the state of one indicator

---

<!-- page:71 -->
**58** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

light (such as a light that indicated remote operation) will not affect other indicator lights attached to the same port. Similarly, changing one control line (for example, a line that determined whether an object was moving in the positive or negative X-direction) would not affect other control lines attached to the same port. 

5. Branch to address DEST if bit 7 of input port IPORT is O. 

LD C,IPORT ;ESTABLISH PORT ADDRESS IN A, (C) ;READ DATA FROM PORT .... P Z,DEST ;BRANCH IF INPUT BIT 7 IS 0 

The instruction IN reg,(C) affects the Sign and Zero flags, whereas IN A,(port) does not. 

###### PERIPHERAL CHIPS
The most common peripheral chips in Z80-based computers are the PIO (Parallel Input/Output device), SIO (Serial Input/Output device), and CTC (Clock/Timer Circuit). All these devices can perform many functions, much as the microprocessor itself can. Of course, peripheral chips perform fewer different functions than processors, and the range offunctions is much more limited. The idea behind programmable peripheral chips is that each chip contains many useful circuits; the designer selects the one he or she wants to use by storing arbitrary codes in control registers, much like selecting circuits from a designer's casebook by specifying arbitrary page numbers or other designations. The advantages of programmable chips are that a single board containing such devices can handle many applications, and changes or corrections can be made by changing selection codes rather than by redesigning circuit boards. The disadvantages of programmable chips are the lack of standards and the difficulty of learning and explaining how specific chips operate. 

Chapter 10 contains typical initialization routines for the PIO, SIO, and CTC devices. (The PIO and CTC are discussed in detail in the _Osborne_ 4 & _8-Bit Microprocessor Handbook._ 12) We will provide only a brief overview of the PIO device here, since it is the most widely used. Bas and Kaynak describe a typical industrial application using a PIO.I3 

###### **PIO** (Parallel Input/Output **Device) General Description** 

The PIO contains two 8-bit ports, A and B. Each port contains 

- An 8-bit output register. 

- An 8-bit input register.

---

<!-- page:72 -->
CHAPTER 1· GENERAL PROGRAMMING METHODS **59** 

A 2-bit mode control register, which indicates whether the port is in an output, input, bidirectional, or control mode. 

· An 8-bit input/ output control register, which determines whether the corresponding data pins are inputs (1) or outputs (0) in the control mode. 

· Two control lines (STB and RDY) that can be used for handshaking signals (the contents of the mode control register determine how these lines operate). 

· An interrupt enable bit. 

· A 2-bit mask control register (used only in the control mode) that determines the active polarity of the inputs and whether they will be logically ANDed or ORed to form an interrupt signal. 

· An 8-bit mask register (used only in the control mode) that determines which port lines will be monitored to form the interrupt signal. 

· An 8-bit vector address register used with the interrupt system. 

Here, the important points are the input and output registers, the mode control register, the input/ output control register, and the control lines. The interrupt-related features of the PIO are discussed in _Z80 Assembly Language Programming._ 14 

The meanings of the bits in the various control and mask registers are related to the underlying hardware and are entirely arbitrary as far as the programmer is concerned. Tables are provided here and in Appendix B for looking them up. 

Each PIO occupies four input port addresses and four output port addresses. The B/ A SEL (Port B or A select) and _Cj_ D SEL (Control or Data select) lines choose one of the four ports as described in Table 1-10. Most often, designers attach address line Ao to B/ A SEL and Al to _Cj_ D SEL. The PIO then occupies the four consecutive port addresses given in the last column of Table 1-10. 

Clearly, there are far more internal control registers than there are port addresses available. In fact, all the control registers for each port occupy one address determined 

**Table 1·10.** PIO Addresses 

|Controlor
Dataselect|PortBorA
Select|Register
Addressed|PortAddress(Starting
withPIOADD)|
|---|---|---|---|
|0|0|DataRegister A|PIOADD|
|0|I|DataRegister B|PIOADD+I|
|I|0|ControlA|PIOADD+2|
|I|I|ControlB|PIOADD+3|

The port addresses assume that C; D SEL is tied to Al and Bj A SEL to Ao.

---

<!-- page:73 -->
**60** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table 1·11.** Addressing of PIO Control Registers 

|Register|Addressing|
|---|---|
|ModeControl|D3=D2= D j=Do= I|
|Input/OutputControl|Nextbyte afterportplaced in mode 3|
|Mask Control Register|D3=0,D2= D j=Do= I|
|Interrupt Mask Register|N ext byte after mask control register accessed withD4=I|
|InterruptEnable|D3=D2=0,D j=Do= I|
|Interrupt Vector|Do=I|

by the C/O SEL connection. Thus, some of the data bits sent to a control register are actually used for addressing. Note the following situations (see Table 1-11): 

· If Do = 0, the remaining data bits are loaded into the interrupt vector register. 

· If 03= Oand 02= 01 = 00= I, the remaining data bits are loaded into the mask control register. If 04 = I, the next control byte is loaded into the interrupt mask register. Interrupts can be enabled (07 = I) or disabled (07 = 0) with 03 = 02 = 0, 0 1 = 00= 1. 

· If 03,02,01, and Do are alII's, the remaining data bits are loaded into the mode control register. If 07 = 06 = 1 (that is, the port has been placed in the control mode), the next control byte is loaded into the input/ output control register. 

This sharing of an external address means 

· The programmer must be careful to specify the proper addresses, data values, ancl order of operations. The actual destination of an OUT instruction directed to a PIO control address depends on the data value and may also depend on the OUT instruction that preceded it. 

· The programmer should document the PIO initialization in detail. The device is complex, and a reader cannot be expected to understand the initializing sequence. 

The control registers of the PIO are usually initialized only in an overall startup routine. Other routines typically refer only to the PIO input and output registers. Since all of its control registers share a port address, a repeated block output instruction (OTIR or OTOR) can be used to initialize a PI~. No timing problem occurs, since the PIO operates at the same speed as the CPU. Chapter 10 contains an example showing the use of repeated block output instructions to initialize PIOs and other peripheral chips.

---

<!-- page:74 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **61** 

###### PIO Operating Modes
A startup program selects the operating mode of a PIO port by writing a control byte to the PIO in the form shown in Figure 1-10. The lower table in Figure 1-10 describes the operating modes and their associated control bytes. Note that only bits 6 (Mo) and 7 (MI) affect the operating mode; bits 4 and 5 are not used and bits 0 through 3 are used for addressing. When power is turned on, the PIO comes up in mode I (input). The modes may be summarized as follows: 

. Mode 0 - **Output** (bit 7 = bit 6 = 0) 

Writing data into the port's output register latches the data and causes it to appear on the port's data bus. The Ready (ROY) line goes high to indicate Data Ready; it remains high until the peripheral sends a rising edge (a O-to-l or low-to-high transition) on the Strobe (STB) line to indicate Data Accepted or Device Ready. The rising edge of STB causes an interrupt if the interrupt is enabled . 

. Mode **1- Input** (bit 7 = 0, bit 6 = I) 

The peripheral latches data into the port's input register using the Strobe signal. The rising edge of STB causes an interrupt (if enabled) and deactivates ROY (makes it 0). When the CPU reads the data, ROY goes high to indicate Data Accepted or Input Register Empty. Note that the peripheral can strobe data into the register regardless of the state of ROY. The programmer is therefore responsible for guarding against overrun (new data being placed in the register before the CPU has read the old data). 

<!-- Start of picture text -->
Set Mode
Ml  MO  Mode
0  0  Output
0  I  Input
I  0  Bidirectional
I  I  Bit  Control
PIO  Control  Byte
Mode  Meaning
(Binary)  (Hex)
0  Output  00001111  OF
I  Input  01001ll1  4F
2  Bidirectional  10001ll1  8F
3  Control  1I001111  CF
Note that bits 4 and 5 are  not used and could have
any values.
<!-- End of picture text -->

If a port is placed in mode 3. the next byte sets the I/O control register: 

<!-- Start of picture text -->
1/0= I Sets bit to  Input
1/0= 0  Sets bit to Output
<!-- End of picture text -->

**Figure 1·10.** Mode control for the Z80 PIO

---

<!-- page:75 -->
**62** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

· **Mode** 2 - **Bidirectional** (bit 7 = 1, bit 6 = 0) 

Since this mode uses all four handshake lines, it is allowed only on port A. The port A RDY and STB signals are used for output control and the port B RDY and STB signals are used for input control. The only difference between this mode and a combination of modes 0 and 1 is that data from the port A Output register is enabled onto the port's data bus only when A STB is active. This allows the port A bus to be used bidirectionally under the control of A STB (Output Data Request) and B STB (Input Data Available). Note that operations on input register A govern port B's control signals in this mode. 

· **Mode 3-Control** (bit 7 = 1, bit 6 = 1) 

This mode does not use the RDY and STB signals. It is intended for status and control applications in which each bit has an individual meaning. When mode 3 is selected, the next control byte sent to the PIO defines the directions of the port's bus lines. A 1 in a bit position makes the corresponding bus line an input, whereas a 0 makes it an output. 

Note the following features of the PIO's operating modes: 

· In modes 0, 1, and 2, the peripheral indicates Data Ready, Device Ready, or Data Accepted with a rising edge on the STB line. This edge also causes an interrupt if the interrupt is enabled. 

· In modes 0, 1, and 2, the PIO indicates Data Ready, Input Buffer Empty, or Data Accepted by sending RDY high. This signal remains high until the next rising edge on STB. 

• The bidirectional mode (mode 2) applies only to port A, and port B must be placed in mode 3 (control) since all the handshaking lines are already committed. 

· The input/ output control register is used only in the control mode (mode 3). Otherwise, the entire 8-bit port is used for either input or output. 

· There is no way for the processor to determine if a pulse has occurred on STB if interrupts are not being used. The PIO is designed for use in interrupt-driven systems rather than in programmed I/O systems. STB should be tied low if it is not being used. 

· The processor cannot control the RDY lines directly. The RDY line on a port goes high when data is transferred to or from the port and goes low on the rising edge of STB. 

· The contents of the output register can be read if the port is in the output or bidirectional mode. If the port is in the control mode, the output register data from the lines assigned as outputs can be read. The contents of control registers cannot be read. If a program needs to know their contents, it must save copies in RAM of the values stored there. 

· If the RDY output is tied to the STB input on a port in the output mode, RDY will go high for one clock period after each output operation. This brief pulse can be used to multiplex displays.

---

<!-- page:76 -->
CHAPTER 1: GENERAL PROGRAMMING METHODS **63** 

###### PIO Initialization
When power is turned on, the PIa comes up in the input mode with all interrupts disabled and inhibited and control signals deactivated (low). The steps in initializing a PIa port are 

. Select the operating mode by writing the appropriate control byte into the mode control register. Interrupt control as well as I/O mode information may have to be sent. 

. If in mode 3, establish the directions of the 1/ a pins by writing a control byte into the input/ output control register. This byte must follow the control byte that selected mode 3. 

_Examples_ 

1. Make port B output. 

LD A,OOOOll11B ;MAKE PORT B OUTPUT OUT (PIOCRB),A 

Bits 0 through 3 of the control byte are all I 's to address the mode control register. Bits 6 and 7 are both O's to put the port in the output mode. Bits 4 and 5 are not used. 

2. Make port A input. 

LD A,01001111B ;MAKE PORT A INPUT OUT (PIOCRA>, A 

Bit 7 = 0 and bit 6 = I to put the port in the input mode. 

3. Make port A bidirectional. 

LD A,10001111B ;MAKE PORT A BIDIRECTIONAL OUT (PIOCRA),A 

Bit 7 = I and bit 6 = 0 to put the port in the bidirectional mode. Remember that only port A can be operated in the bidirectional mode, and that port B must then be operated in the control mode. 

4. Make port A control with all lines inputs. 

LD A,l1001111B ;MAKE PORT A CONTROL OUT (PIOCRA},A LD A,l1111111B ;ALL BITS INPUTS OUT (PIOCRA),A 

The first OUT instruction puts port A in the control mode, since bits 6 and 7 are both 1. The second OUT operation to the same address loads a different register (the

---

<!-- page:77 -->
64 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

inputj output control register). A 0 in a bit position of that register makes the corresponding pin an output, while a 1 makes it an input. The polarity here is arbitrary, and many bidirectional devices use the opposite convention. 

5. Make port B control with all lines outputs. 

LD A,11001111B ;MAKE PORT B CONTROL OUT (PIOCRB),A SUB A ; ALL B ITS OUTPUTS OUT (PIOCRB),A 

The second byte is directed automatically to the inputj output control register if the first byte puts the port in the control mode. 

6. Make port A control with lines 1, 5, and 6 inputs and lines 0, 2, 3,4, and 7 outputs. 

LD A,11001111B ;MAKE PORT A CONTROL OUT (PIOCRA),A LD A,01100010B ;1,5,6 IN--O,2,3,4,7 OUT 

###### INTERRUPT SERVICE ROUTINES
More information on material in this section can be found in the book _Practical Microcomputer Programming: The Z80_ by w.J. Weller, Chapter 16. 

Z80 interrupt systems may operate in any of three modes.<sup>ls</sup> In all three modes, the processor responds to an interrupt by executing a CALL or RST instruction which transfers control to a specific memory address and saves the current program counter at the top of the stack. Table 1-12 lists the destination addresses for the RST instructions and the non-maskable interrupt. No other registers (besides the program counter) are saved automatically. 

There are two common approaches to saving registers: 

. If there is only a single level of interrupts, primary registers may be saved in the alternate set. The service routine begins with 

EX AF, AF'" ; SAVE PRIMARY REGISTERS IN ALTERNATES EXX 

The EXX instruction exchanges registers B, C, D, E, H, and L with their primed equivalents. The service routine must end by restoring the original primary registers with 

EXX ;RESTORE ORIGINAL PRIMARY REGISTERS EX AF ,AF" 

This approach assumes that the alternate (primed) registers are reserved for use in interrupt service routines.

---

<!-- page:78 -->
CHAPTER 1. GENERAL PROGRAMMING METHODS **65** 

**Table 1·12.** Destination Addresses for RST (Restart) Instructions and the Non-Maskable Interrupt 

|RSTInstruction|Operation Code|Destinat|ion Address|
|---|---|---|---|
|(Mnemonic)|(Hex)|||
|||(Hex)|(Decimal)|
|RSTO|C7|0000|0|
|RST8|CF|0008|08|
|RSTIOH|D7|0010|16|
|RST18H|DF|0018|24|
|RST20H|E7|0020|32|
|RST28H|EF|0028|40|
|RST30H|F7|0030|48|
|RST38H|FF|0038|56|
|Non-maskable
interrupt||0066|102|

. If there are several levels of interrupts, each service routine must save all registers that it uses in the stack. Since the Z80 has so many registers, most programmers keep their service routines simple so that they must save only a few registers. Otherwise, the overhead involved in servicing interrupts (sometimes called the _interrupt latency)_ becomes excessive. A typical sequence for saving the primary registers in the stack is 

The opposite sequence restores the primary registers. 

|POP|HL
;RESTORE|REGISTERS|
|---|---|---|
|POP|DE||
|POP|BC||
|POP|AF||

Interrupts must be reenabled explicitly with EI immediately before the RET instruction that terminates the service routine. The EI instruction delays the actual enabling of interrupts for one instruction cycle to avoid unnecessary stacking of return addresses (that is, an RET instruction can remove the return address from the stack before a pending interrupt is recognized). 

You must be careful to save any write-only registers that may have to be restored at the end of the routine. For example, the PIa's control registers are all write-only, and

---

<!-- page:79 -->
**66** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

many external priority registers are also write-only. Copies of such registers must be saved in RAM and restored from the stack. A typical example is 

PUSH AF ;SAVE REGISTERS PUSH BC PUSH DE PUSH HL LD A, (PRTY) ;SAVE OLD PRIORITY PUSH AF LD A, NPRTY ;GET NEW PRIORITY OUT PPORT ;PLACE IT IN EXTERNAL PRIORITY REGISTER LD (PRTY),A ;SAVE COPY OF NEW PRIORITY IN RAM 

The restoration procedure must recover the previous priority as well as the original contents ofthe registers. 

|POP|AF|;RESTOREOLDPRIORITY|
|---|---|---|
|OUT|PPORT|;PLACEITINEXTERNALPRIORITYREGISTER|
|LD|(PRTY),A|;SAVECOPYOFPRIORITYINRAM|
|POP
|HL
|;RESTOREREGISTERS|
|POP|DE||
|POP|BC||
|POP|AF||

To achieve general reentrancy, the stack must be used for all temporary storage beyond that provided by the registers. As noted in the discussion of parameter passing, space is assigned on the stack (NPARAM bytes) with the sequence 

LD HL,-NPARAM ;ASSIGN NPARAM EMPTY BYTES ADD HL,SP LD SP,HL 

Later, of course, the temporary storage area is discarded with the sequence 

LD HL,NPARAM ;REMOVE NPARAM BYTES FROM STACK ADD HL,SP LD SP,HL 

If NPARAM is small, save execution time and memory by replacing these sequences with NPARAM DEC SP or INC SP instructions. Chapter 11 contains examples of simple interrupt service routines. 

Interrupt service routines that are based on signals from Z80 peripheral chips (PIOs, SIOs, or CTCs) or that utilize the non-maskable input require special terminating instructions. These special instructions restore the program counter from the top of the stack just like the normal RET. The RETI (return from interrupt) instruction also signals the peripheral chips that the service routine has been completed, thus unblocking lower priority interrupts. The RETN (return from non-maskable interrupt) instruction also restores the interrupt enable logic, thus reenabling interrupts if (and only if) they were enabled when the non-maskable interrupt occurred.

---

<!-- page:80 -->
CHAPTER 1· GENERAL PROGRAMMING METHODS 67 

###### MAKING PROGRAMS RUN FASTER
More information on material in this section can be found in an article by T. Dollhoff, "Microprocessor Software: How to Optimize Timing and Memory Usage. Part Four: Techniques for the Zilog Z80," _Digital Design,_ February 1977, pp. 44-45. 

In general, programs can be made to run substantially faster only by first determining where they spend their time. This requires determining which loops (other than delay routines) the processor is executing most often. Reducing the execution time of a frequently executed loop will have a major effect because of the mUltiplying factor. It is thus critical to determine how often instructions are being executed and to work on loops in the order of their frequency of execution. 

Once it is determined which loops the processor executes most frequently, reduce their execution time with the following techniques: 

· Eliminate redundant operations. These may include a constant that is being added during each iteration or a special case that is being tested repeatedly. Another example is a constant value or a memory address that is being fetched from memory each time rather than being stored in a register or register pair. 

· Reorganize the loop to reduce the number of jump instructions. You can often eliminate branches by changing the initial conditions, inverting the order of operations, or combining operations. In particular, you may find it helpful to initialize everything one step back, thus making the first iteration the same as all the others. Inverting the order of operations can be helpful if numerical comparisons are involved, since the equality case may not have to be handled separately. Reorganization may also combine condition checking inside the loop with the overall loop control. 

o Use in-line code rather than subroutines. This will save at least a CALL and RET. 

· Use the stack rather than specific memory addresses for temporary storage. Remember that EX HL,(SP) exchanges the top of the stack with register pair HL and thus can serve to both restore an old value and save the current one. 

o Assign registers to take maximum advantage of such specialized instructions as LD HL,(ADDR); LD (ADDR),HL; EX DE, HL; EX HL,(SP); DJNZ; and the block move, compare, and _110_ instructions. Thus it is preferable to always use B or BC for a counter, HL for an indirect address, and DE for another indirect address if needed. 

o Use the block move, block compare, and block _110_ instructions to handle blocks of data. These instructions can replace an entire program sequence, since they combine counting and updating of pointers with the actual data manipulation or transfer operations. Note, in particular, that the block move and block I _10_ instructions transfer data to or from memory without using the accumulator. 

o Use the 16-bit instructions whenever possible to manipulate 16-bit data. These instructions are ADC, ADD, DEC, EX, INC, LD, POP, PUSH, and SBC.

---

<!-- page:81 -->
**68** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

· Use instructions that operate directly on data in user registers or in memory to avoid having to save and restore the accumulator, HL, or an index register. These instructions include DEC, EX, INC, LD, POP, PUSH, and the bit manipulation and shift instructions. 

· Minimize the use of the index registers, since they always require extra execution time and memory. The index registers are generally used only as backups to HL and in handling data structures that involve many fixed offsets. 

· Minimize the use of special Z80 instructions that require a 2-byte operation code. These always require extra execution time and memory. Examples are BIT, RES, SET, SLA, SRA, and SRL, as well as some load instructions such as LD DE,(ADDR), LD (ADDR),BC, and LD SP,(ADDR). 

· Take advantage of specialized short instructions such as the accumulator shifts (RLA, RLCA, RRA, and RRCA) and DJNZ. 

· Use absolute jumps (JP) rather than relative jumps (JR). The absolute jumps take less time if a branch actually occurs. 

· Organize sequences of conditional jumps to minimize average execution time. Branches that are often taken should come before ones that are seldom taken, for example, checking for a result being negative (true 50% of the time if the value is random) before checking for it to be zero (true less than 1 % of the time if the value is random). 

· Test for conditions under which a sequence has no effect and branch around it if the conditions hold. This will be profitable if the sequence is long, and it frequently does not change the result. A typical example is the propagation of carries through higher order bytes. If a carry seldom occurs, it will be faster on the average to test for it rather than simply propagate a O. 

A general way to reduce execution time is to replace long sequences of instructions with tables. A single table lookup can perform the same operation as a sequence of instructions if there are no special exits or program logic involved. The cost is extra memory, but that may be justified if the memory is available. If enough memory is available, a lookup table may be a reasonable approach even if many of its entries are repetitive-that is, even if many inputs produce the same output. In addition to its speed, table lookup is also general, easy to program, and easy to change. 

###### MAKING PROGRAMS USE LESS MEMORY
Only by identifying common instruction sequences and replacing those sequences with subroutine calls can a program be made to use significantly less memory. The result is a single copy of each sequence; the cost is the extra execution time of the

---

<!-- page:82 -->
CHAPTER 1 GENERAL PROGRAMMING METHODS **69** 

CALL and RET instructions. The more instructions placed in subroutines, the more memory is saved. Of course, such subroutines are typically not general and may be difficult to understand or use. Some sequences may even be available in a monitor or other systems program. Then those sequences can be replaced with calls to the systems program as long as the return is handled properly. 

Some methods that reduce execution time also reduce memory usage. In particular, eliminating redundant operations, reorganizing loops, using the stack, organizing the use of registers, using the l6-bit registers, using block instructions and short forms, operating directly on memory or registers, and minimizing the use of the index registers and special Z80 instructions reduce both memory usage and execution time. Of course, using in-line code rather than loops and subroutines reduces execution time but increases memory usage. Absolute and relative jumps represent a minor tradeoff between memory and execution time; absolute jumps are faster (if a branch occurs) but use more memory. 

Lookup tables generally use extra memory but save execution time. Some ways to reduce their memory requirements are to eliminate intermediate values and interpolate the results, eliminate redundant values with special tests, and reduce the range of input values.<sup>16</sup> ,17 Often a few prior tests or restrictions will greatly reduce the size of the required table. 

###### REFERENCES
1. Weller, WJ., _Practical Microcomputer Programming: The Z80,_ Evanston, Ill.: Northern Technology Books, 1979. 

2. Fisher, W.P., "Microprocessor Assembly Language Draft Standard," _IEEE Computer,_ December 1979, pp. 96-109. Further discussions of the draft standard appear on pp. 79-80 of _IEEE Computer,_ April 1980 and on pp. 8-9 of _IEEE Computer,_ May 1981. See also Duncan, F.G., "Level-Independent Notation for Microcomputer Programs," _IEEE Micro,_ May 1981, pp. 47-56. 

3. Osborne, A. _An Introduction to Microcomputers: Volume_ 1- _Basic Concepts, 2nd ed.,_ Berkeley, Calif.: Osborne/ McGraw-Hill, 1980. 

4. Fisher, op.cit. 

5. Osborne, op. cit. 

6. Weller, op.cit., p. 224. 

7. Ibid., pp. 19-26. 

8. Ibid. 

9. Ibid., p. 69.

---

<!-- page:83 -->
**70** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

10. Shankar, K.S., "Data Structures and Abstractions," _IEEE Computer,_ April, 1980, pp. 67-77. 

11. Tenenbaum, A. and M. Augenstein, _Data Structures Using Pascal,_ Englewood Cliffs, N.J.: Prentice-Hall, 1981. 

12. Osborne, A. and G. Kane, 4 & _8-Bit Microprocessor Handbook,_ Berkeley, Calif.: Osborne/ McGraw-Hill, 1981, pp. 7-45 to 7-54 (PIa), pp. 7-54 to 7-62 (CTC). 

13. Bas, S. and O. Kaynak, "Microprocessor Controlled Single Phase Cycloconverter," 1981 IECI Proceedings on Industrial Applications of Mini and Microcomputers, pp. 39-44. Available from IEEE, 445 Hoes Lane, Piscataway, N.J. 08854 (catalog no. 81CHI714-5). 

14. Leventhal, L., _Z80 Assembly Language Programming,_ Berkeley, Calif.: Osborne/ McGraw-Hill, 1979, Chapter 12. 

15. Ibid. 

16. Seim, T.A., "Numerical Interpolation for Microprocessor-Based Systems," _Computer Design,_ February 1978, pp. 111-1l6. 

17. Abramovich, A. and T.R. Crawford, "An Interpolating Algorithm for Control Applications on Microprocessors," 1978 IECI Proceedings on Industrial Applications of Microprocessors, pp. 195-201. This Proceedings is available from IEEE, 445 Hoes Lane, Piscataway, N.J. 08854.

---

<!-- page:84 -->
##### Chapter 2 **Implementing** Additional Instructions **and Addressing Modes** 

This chapter shows how to implement instructions and addressing modes that are not included in the Z80 instruction set. Of course, no instruction set can ever include all possible combinations. Designers must choose a set based on how many operation codes are available, how easily an additional combination could be implemented, and how often it would be used. A description of additional instructions and addressing modes does not imply that the basic instruction set is incomplete or poorly designed. The chapter will concentrate on additional instructions and addressing modes that are 

   - Obvious parallels to those included in the instruction set. 

   - Described in Fischer's "Microprocessor Assembly Language Standard".! 

   - Discussed in Volume I of _An Introduction to Microcomputers._<sup>2</sup> 

- Implemented on other microprocessors, especially ones that are closely related or 

- partly compatible. 3 

This chapter should be of particular interest to those who are familiar with the assembly languages of other computers. 

###### INSTRUCTION SET EXTENSIONS
**In** describing extensions to the instruction set, we follow the organization suggested in the draft standard for IEEE Task P694.4 Instructions are divided into the following groups (listed in the order in which they are discussed): arithmetic, logical, data transfer, branch, skip, subroutine call, subroutine return, and miscellaneous. For each type of instruction, types of operands are discussed in the following order: byte (8-bit), word (l6-bit), decimal, bit, nibble or digit, and multiple. **In** describing addressing modes, we use the following order: direct, indirect, immediate, indexed, 

**71**

---

<!-- page:85 -->
**72** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

register, autopreincrement, autopostincrement, autopredecrement, autopostdecrement, indirect preindexed (also called preindexed or indexed indirect), and indirect postindexed (also called postindexed or indirect indexed). 

###### ARITHMETIC INSTRUCTIONS
This group includes addition, addition with Carry, subtraction, subtraction in reverse, subtraction with Carry (borrow), increment, decrement, multiplication, division, comparison, two's complement (negate), and extension. Instructions that do not clearly fall into a particular category are repeated for convenience. 

###### Addition Instructions (Without Carry)
1. Add memory location ADDR to accumulator. LD HL,ADDR ;POINT TO DATA ADD A, (HL) :THEN ADD IT 2. Add Carry to accumulator. ADC A,O ;ACC = ACC + CARRY + 0 3. Decimal add Carry to accumulator. ADC A,O :ACC = ACC + CARRY + 0 DAA IN DECIMAL 4. Decimal add VALUE to accumulator. ADD A,VALUE ;ACC = ACC + VALUE DAA IN DECIMAL 5. Decimal add register to accumulator. ADD A,rE/9 ;ACC = ACC + REG DAA IN DECIMAL 6. Add 16-bit number VALl6 to HL. LD rp, VAL16 ADD HL,rp ;HL = HL + VAL16 

rp can be either BC or DE. 

7. Add 16-bit number VALl6 to an index register. LD rp,VAL16 ADD xY,rp ;XY = XY + VAL16 

rp can be either BC or DE.

---

<!-- page:86 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **73** 

8. Add memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) to HL. LD rp,<ADDR) ADD HL,rp 

The 16-bit data is stored in the usual Z80 format with the less significant byte first (at the lower address). 

9. Add memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) to an index register. LD rp,<ADDR) ADD KY,rp 

10. Add memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) to memory locations SUM and SUM+l (MSB in SUM+I). 

LD HL, (SUM) ~GET CURRENT SUM LD DE, <ADDR) ~ADD ELEMENT ADD HL,DE LD <SUM),HL ~SAVE UPDATED SUM 

11. Add the 16-bit number VALl6 to memory locations ADDR and ADDR+ 1 (MSB in ADDR+I). 

LD HL,(SUM) ~GET CURRENT SUM LD DE,VAL16 ~ADD ELEMENT ADD HL,DE LD (SUM),HL ~SAVE UPDATED SUM 

###### Addition Instructions (with Carry)
1. Add memory location ADDR to accumulator with Carry. 

LD HL,ADDR ~POINT TO DATA ADC A, (HU ~THEN ADD IN DATA 

2. Add Carry to accumulator. 

ADC A,O ~ACC = ACC + CARRY + 0 3. Decimal add VALUE to accumulator with Carry. ADC A,VALUE ~ACC = ACC + VALUE + CARRY DAA IN DECIMAL 4. Decimal add register to accumulator with Carry. ADC A,reg ~ACC = ACC + REG + CARRY DAA IN DECIMAL

---

<!-- page:87 -->
**74** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

5. Add 16-bit number VAL16 to HL with Carry. 

LD rp,VAL16 ADC HL,rp ;HL = HL + VAL16 + CARRY 

6. Add memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) to HL with Carry. 

LD rp,(ADDR) ADC HL,rp ; HL = HL + ,(ADDR) + CARRY 

###### Subtraction Instructions (Without Borrow)
1. Subtract memory location ADDR from accumulator. 

LD HL,ADDR ;POINT TO DATA SUB (HU ;THEN SUBTRACT IT Subtract borrow (Carry) from accumulator. sec A,O ;ACC = ACC - CARRY Decimal subtract VALUE from accumulator. SUB VALUE ;ACC = ACC - VALUE DAA IN DECIMAL Decimal subtract register from accumulator. SUB reg ;ACC = ACC - REG DAA IN DECIMAL 

2. Subtract borrow (Carry) from accumulator. 

3. Decimal subtract VALUE from accumulator. 

4. Decimal subtract register from accumulator. 

Since the Z80 has an Add/ Subtract flag, it can perform decimal subtraction directly. On the 8080 and 8085 processors, the programmer must implement decimal subtraction as the addition of a negative number. 

5. Subtract register pair from HL. 

AND A ;CLEAR CARRY SBC HL,rp ;SUBTRACT REGISTER PAIR WITH CARRY 

The Z80 has a subtract register pair with Carry instruction, but no plain subtract register pair (without Carry). 

6. Subtract 16-bit number VAL16 from HL. 

LD rp,-VAL16 ADD HL,rp 

or 

AND A ;CLEAR CARRY LD rp, VAL16 sec HL,rp ;SUBTRACT 16-BIT NUMBER FROM HL

---

<!-- page:88 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIOf\JS AND ADDRESSING MODES **75** 

rp can be either BC or DE. Carry is an inverted borrow in the first alternative and a true borrow in the second. The first alternative is 0 bviously much shorter, particularly since SBC HL requires a 2-byte operation code. 

7. Subtract memory locations ADDR and ADDR+I (MSB in ADDR+I) from HL. 

AND A ;CLEAR CARRY LD rp, (ADDR) ;THEN SUBTRACT WITH CARRY SBC HL,r-p 

There is no subtract register pair (without Carry) instruction. 

###### Subtraction in Reverse Instructions
1. Subtract accumulator from VALUE and place difference in accumulator. 

or 

NEG ; NEGATE A ADD A,VALUE ;FORM - A + VALUE LD reg, A ;CALCULATE VALUE - ACC LD A,VALUE SUB reg 

The Carry is an inverted borrow in the first method and a true borrow in the second. 

2. Subtract accumulator from register and place difference in accumulator. 

NEG ;NEGATE A ADD A,reg ;FORM - A + REG 

The Carry is an inverted borrow; that is, it is I if the subtraction does not require a borrow. 

3. Decimal subtract accumulator from VALUE and place difference in accumulator. 

LD reg,A ; CALCULATE VALUE - ACC LD A,VALUE SUB reg DAA 

4. Decimal subtract accumulator from register and place difference in accumulator. 

LD regl,A ;CALCULATE REG - ACC LD A,reg SUB regl DAA ;IN DECIMAL

---

<!-- page:89 -->
**76** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### Subtraction with Borrow (Carry) Instructions
1. Subtract memory location ADDR from accumulator with borrow. 

LD HL.ADDR ;POINT TO DATA SBC A, (HU ; THEN SUBTRACT WITH BORROW 

2. Subtract borrow (Carry) from accumulator. 

SBC A.O ;FORM A - BORROW 

3. Decimal subtract inverted borrow from accumulator (Carry = 1 if no borrow was generated, 0 if a borrow was generated). 

ADC A,99H ;ADD 99 PLUS CARRY DAA 

The final Carry is 1 if the subtraction generates a borrow and 0 if it does not. 

4. Decimal subtract VALUE from accumulator with borrow. 

SBC A,VALUE ;A = A - VALUE - BORROW DAA IN DECIMAL 

5. Decimal subtract register from accumulator with borrow. 

SBC A, t-eg ;A = A - REG - BORROW DAA IN DECIMAL 

6. Subtract l6-bit number VAL16 from HL with borrow. 

LD l'"P,VAL16 SBC HL.l'"P ;HL = HL - VAL16 - BORROW 

###### Increment Instructions
1. Increment memory location ADDR. 

LD HL.ADDR INC (HU 

2. Increment accumulator, setting the Carry flag if the result is O. 

ADD A,l 

Remember that INC does not affect Carry, but it does affect the Zero flag.

---

<!-- page:90 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **77** 

3. Decimal increment accumulator (add 1 to A in decimal). ADD A,1 DAA 

You cannot use INC, since it does not affect Carry. 

4. Decimal increment register (add 1 to reg in decimal). 

LD A,reg ADD A,1 DAA LD reg, A 

DAA applies only to the accumulator. 

5. Increment memory locations ADDR and ADDR+l (MSB in ADDR + 1). LD HL,(ADDR) INC HL ;16-BIT INCREMENT LD (ADDR),HL LD HL,ADDR INC (HU ; INCREMENT LSB JR NZ,DONE INC HL ;ADD CARRY TO MSB INC (HU DEC HL DONE: NOP 

or 

The second alternative leaves ADDR in HL for later use. 

6. Increment register pair, setting the Zero flag if the result is O. 

INC rp ;16-BIT INCREMENT LD A, tOpl ;TEST RESULT FOR ZERO OR rph 

This sequence destroys the old contents of the accumulator and the flags. OR clears Carry. 

###### Decrement Instructions
1. Decrement memory location ADDR. 

LD HL,ADDR DEC (HU

---

<!-- page:91 -->
**78** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

2. Decrement accumulator, setting Carry flag if a borrow is generated. SUB 1 

3. Decrement accumulator, setting Carry flag if no borrow is generated. 

ADD A,OFFH 

4. Decimal decrement accumulator (subtract I from A in decimal). SUB 1 DAA 

DEC cannot be used here, since it does not affect Carry. 

5. Decimal decrement register (subtract I from reg in decimal). 

LD A,reg SUB 1 DAA LD reg, A 

DAA applies only to the accumulator. 

6. Decrement memory locations ADDR and ADDR+I (MSB in ADDR+I). LD HL,(ADDR) DEC HL ; 16-BIT DECREMENT LD (ADDR),HL 

7. Decrement register pair, setting the Zero flag if the result is O. 

DEC rp ; 16-BIT DECREMENT LD A,rpl ;TEST 16-BIT RESULT FOR ZERO OR rph 

This sequence destroys the old contents of the accumulator and changes the other flags. OR clears the Carry flag. 

###### Multiplication Instructions
1. Multiply accumulator by 2. 

ADD A,A 

2. Multiply accumulator by 3 (using reg for temporary storage). 

LD reg, A SAVE A ADD A,A 2 X A ADD A,reg 3 X A

---

<!-- page:92 -->
CHAPTER 2. IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **79** 

3. Multiply accumulator by 4. 

ADD A.A ;2 X A ADD A,A ;4 X A 

We can easily extend cases 1, 2, and 3 to multiplication by other small integers. 

4. Multiply register by 2. 

SLA reg 5. Multiply register by 4. SLA reg ; MUL TI PL Y BY 2 SLA reg ;AND THEN BY 2 AGAIN 

Since SLA is a 2-byte instruction, it eventually becomes faster to move the data to the accumulator and use the I-byte instruction ADD A, A. 

6. MUltiply register pair HL by 2. ADD HL,HL 

7. Multiply register pair HL by 3 (using rp for temporary storage). 

LD rph,H LD rpl,L ADD HL.HL ;2 X HL ADD HL,rp ;3 X HL 

Note that you cannot use EX DE,HL here, since it changes HL. 

8. Multiply an index register by 2. 

ADD xy,Xy 

9. Multiply memory locations ADDR and ADDR+ I (MSB in ADDR+ 1) by 2. LD HL,ADDR SLA (HU ;SHIFT LSB LEFT LOGICALLY INC HL RL (HU ;THEN ROTATE MSB TO PICK UP CARRY LD xy,ADDR SLA (Xy+O) ;SHIFT LSB LEFT LOGICALLY RL (xy+l) ;THEN ROTATE MSB TO PICK UP CARRY 

or 

Note that you must rotate the more significant byte to pick up the Carry produced by shifting the less significant byte.

---

<!-- page:93 -->
**80** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### Division Instructions
1. Divide accumulator by 2 unsigned. 

SRL A ;DIVIDE BY 2, CLEARING SIGN 

2. Divide accumulator by 4 unsigned. 

or 

SRL A ;DIVIDE BY 2, CLEARING SIGN SRL A ; THEN BY 2 AGAIN RRA ;ROTATE A RIGHT TWICE RRA AND 00111111B ; THEN CLEAR 2 MSB" S 

Since SRL is a 2-byte instruction, it eventually becomes faster to use the I-byte instruction RRA and clear the more significant bits explicitly at the end. 

3. Divide accumulator by 2 signed. 

SRA A ;DIVIDE BY 2, EXTENDING SIGN 

4. Divide memory locations ADDR and ADDR+l (MSB in ADDR+l) by 2 unsigned. 

LD XY,ADR SRL (XY+l) ;SHIFT MSB RIGHT LOGICALLY RR (XY+(I) ;THEN ROTATE LSB RIGHT 

Rotating the less significant byte picks up the Carry from the more significant byte. 

5. Divide memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) by 2 signed. 

LD XY,ADR SRA (XY+1) ;SHIFT MSB RIGHT ARITHMETICALLY RR (XY+(I) ;THEN ROTATE LSB RIGHT 

6. Divide register pair by 2 unsigned. 

SRL r-ph ;SHIFT MSB RIGHT LOGICALLY RR rpl ;THEN ROTATE LSB RIGHT 

7. Divide register pair by 2 signed. SRA rph ;SHIFT MSB RIGHT ARITHMETICALLY RR rpl ;THEN ROTATE LSB RIGHT

---

<!-- page:94 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **81** 

###### Comparison Instructions
1. Compare VALUE with accumulator bit by bit, setting each bit position that is different. 

XOR VALUE 

Remember, the EXCLUSIVE OR of two bits is I if and only if the two bits are different. 

2. Compare register with accumulator bit by bit, setting each bit position that is different. 

XOR reg Compare register pairs (rp and HL). Set Carry and HL). Set Carry HL). Set Carry Carry if rp is larger (unsigned) than HL and clear Carry otherwise. AND A ; CLEAR CARRY SBC HL,rp 

3. Compare register pairs (rp and HL). Set Carry and HL). Set Carry HL). Set Carry Carry if rp is larger (unsigned) than HL and clear Carry otherwise. 

This sequence changes HL. 

4. Compare register pair HL with 16-bit number VALl6. 

or 

LD rp,-VAL16 ;FORM HL - VAL16 BY ADDING ADD HL,rp AND A ;CLEAR CARRY LD rp,VAL16 SBC HL,rp 

Carry is an inverted borrow after the first alternative and a true borrow after the second. Both sequences change HL and rp. 

5. Compare index register with 16-bit number VALl6. Clear Carry if VALl6 is greater than index register and set Carry otherwise. 

LD rp, -VAL16 ;FORM INDEX REGISTER - VAL16 ADD xY,rp 

Carry is an inverted borrow here, since we are subtracting by adding the two's complement. 

6. Compare register pair with memory locations ADDR and ADDR+ I (MSB in ADDR+I). AND A ;CLEAR CARRY LD rp,(ADDR) ;SUBTRACT REGISTER PAIR SBC HL,rp 

Carry is a true borrow.

---

<!-- page:95 -->
**82** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

7. Compare index register with memory locations ADDR and ADDR+ 1 (MSB in ADDR+l). 

PUSH xy ;MOVE INDEX REGISTER TO HL POP HL AND A ;CLEAR CARRY LD rp,(ADDR) ;FORM INDEX REGISTER - OTHER OPERAND sec HL,rp 

The Z80 has no SBC xy instruction. 

8. Compare stack pointer with the 16-bit number VAL16. 

LD HL,O ;MOVE STACK POINTER TO HL ADD HL,SP LD rp,-VAL16 ADD HL,rp 

Carry is an inverted borrow. 

9. Compare stack pointer with memory locations ADDR and ADDR+ 1 (MSB in ADDR+l). 

LD HL,O ;MOVE STACK POINTER TO HL ADD HL,SP LD rp, (ADDR) AND A ;CLEAR CARRY sec HL,rp ;FORM SP - MEMORY 

Carry is a true borrow. 

###### Two's Complement (Negate) Instructions
1. Negate register. 

SUB A ;FORM 0 - REG SUB reg LD reg, A 

or 

LD A,reg NEG LD reg, A 

2. Negate memory location ADDR. 

SUB A LD HL,ADDR

---

<!-- page:96 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **83** 

||SUB
LD|(HU
(HU.A|,FORM0 -
(MEMORY)|
|---|---|---|---|
|or||||
||LD
LD
NEG|HL.ADDR
A.(HU|,FORM-
(ADDR)|
||LD|(HU.A||
|3.|Negate reg|ister pair.||
||LD
CPL|A.rph|,16-BITONE~SCOMPLEMENT|
||LD|rph.A||
||LD
CPL|
A.rpl||
||LD
INC|rpl.A
rp|,ADD1FORTWO~SCOMPLEMENT|
|or||||
||LD
AND
SBC|HL.O
A
HL.rp|,FORM0 -
(RP)
;CLEARCARRY|

The second sequence leaves the negative in HL; it can then be moved easily to another register pair. 

4. Negate memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1). 

LD HL.O ,FORM 0 - (MEMORY) LD rp.(ADDR) AND A SBC HL.rp LD (ADDR). HL 

5. Nine's complement accumulator (that is, replace (A) with 99-(A». LD reg. A LD A.99H SUB reg 

No DAA is necessary, since 99 - (A) is always a valid BCD number if the accumulator originally contained a valid BCD number. 

6. Ten's complement accumulator (that is, replace (A) with lOQ-(A». NEG ,FORM 0 - ACCUMULATOR DAA ,THEN DECIMAL ADJUST

---

<!-- page:97 -->
84 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### Extend Instructions
l. Extend accumulator to a 16-bit unsigned number in a register pair. 

LD rpl,A ;S-BIT MOVE LD rph,O ;EXTEND S BITS TO 16 BITS 

This procedure allows you to use the value in the accumulator as an index. ADD HL or ADD xy will then add the index to the base. 

2. Extend accumulator to a 16-bit signed number in a register pair. 

|LD|rpl,A|;S-BITMOVE|
|---|---|---|
|ADD|A,A|;MOVESIONBITTOCARRY|
|SBC|A.A|;SUBTRACTSIONBITFROMZERO|
|LD|rph,A|;EXTEND8 BITSTO16 BITSSIONED|

SBC A,A produces 00 if Carry is 0 and FF'6 if Carry is 1. It thus extends Carry across the entire accumulator. 

3. Extend memory location ADDR to a 16-bit signed number in memory locations ADDR (LSB) and ADDR+ 1 (MSB). 

|LD
|HL,ADDR|;FETCHNUMBER|
|---|---|---|
|LD|A,(HU||
|ADD|A,A|;MOVESIONTOCARRY|
|SBC|A.A|;FORMSIONBYTE(00ORFF)
|
|INC|HL
|;STORESIONBYTE|
|LD|(HL>,A||

4. Extend bit 0 of accumulator across entire accumulator; that is, (A)= 00 ifbitO= o and FF16 if bit 0 = l. 

RRA ;MOVE BIT 0 TO CARRY SBC A.A ;FORM 0 - BIT 0 

5. Sign function. Replace the value in the accumulator by 00 if it is positive and by FF 16 if it is negative. 

ADD A,A ;MOVE SION BIT TO CARRY SBC A.A ;FORM 0 - SION BIT

---

<!-- page:98 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **85** 

###### LOGICAL INSTRUCTIONS
This group includes logical AND, logical OR, logical EXCLUSIVE OR, logical NOT (complement), shift, rotate, and test instructions. Also included are arithmetic instructions (such as adding the accumulator to itself) that perform logical functions. 

###### Logical AND Instructions
1. Clear bits of accumulator. 

**AND MASK ;CLEAR BITS BY MASKING** 

MASK has O's in the bit positions to be cleared and I's in the positions to be left unchanged. For example: 

**AND 11011011B ;CLEAR BITS 2 AND 5** 

Remember, logically ANDing a bit with I does not affect its value. Since RES can clear only one bit at a time, the following sequence would be needed to produce an equivalent result: 

**RES 2,A ;CLEAR BIT 2 RES 5,A ;AND THEN CLEAR BIT 5** 

2. Bit test-set the flags as if accumulator had been logically ANDed with a register or memory location, but do not change the accumulator. 

**LD** reg, A **;SAVE ACCUMULATOR LD HL,ADDR AND (HU ;PERFORM LOGICAL AND LD A,reg ;RESTORE ACCUMULATOR** 

LD does not affect any flags. 

3. Test bits of accumulator. Set the Zero flag to I if all the tested bits are 0 and to 0 otherwise. 

**AND MASK ;TEST BITS BY MASKING** 

MASK has I's in the positions to be tested and O's elsewhere. The Zero flag is set to I if all the tested bit positions are 0, and to 0 otherwise. Since the **BIT** instruction can test only one bit position at a time, AND MASK is equivalent to a sequence of **BIT** instructions and conditional jumps. For example: 

**AND 010000010B ;TEST BITS 1 AND 6 FOR ZERO**

---

<!-- page:99 -->
**86** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

is equivalent to the sequence 

BIT 6. A ;TEST BIT 6 FOR ZERO ... IR NZ. DONE ;BRANCH IF IT IS NOT ZERO BIT 1. A ;THEN TEST BIT 1 FOR ZERO DONE: NOP 

4. Logical AND immediate with flags (condition codes). Logically AND a byte of immediate data with the Flag register, clearing those flags that are logically ANDed with O's. 

PUSH AF ;MOVE AF TO A REGISTER PAIR POP rp LD A.MASK ;CLEAR FLAGS AND rpl LD rpl.A PUSH rp ;RESTORE AF WITH FLAGS CLEARED POP AF 

This sequence changes a register pair (Be, DE, or HL). 

###### Logical OR Instructions
1. Set bits of accumulator. 

OR MASK ;SET BITS BY MASKING 

MASK has 1 's in the bit positions to be set and O's elsewhere. For example: 

OR 00010010B ;SET BITS 1 AND 4 

Remember, logically ORing a bit with 0 does not affect its value. Since SET can set only one bit at a time, we would need the following sequence to produce the same result: 

SET I.A ;SET BIT 1 SET 4.A ;AND THEN SET BIT 4 

2. Test a register pair for O. Set the Zero flag if both halves of a register pair are O. LD A.rph ;TEST REGISTER PAIR FOR ZERO OR rpl 

The Zero flag is set if and only ifboth halves of register pair rp are O. The accumulator and the other flags are also changed. 

3. Logical OR immediate with flags (condition codes). Logically OR a byte of immediate data with the flag register, setting those flags that are logically ORed with 1 'so 

PUSH AF ;MOVE AF TO A REGISTER PAIR POP rp

---

<!-- page:100 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES 87 

LD A,MASK ;SET FLAGS OR rpl LD rpl, A PlISH rp ;RESTORE AF WITH FLAGS SET POP AF 

This sequence changes a register pair (BC, DE, or HL). 

###### Logical EXCLUSIVE OR Instructions
I. Complement bits of accumulator. 

XOR MASK ;COMPLEMENT BITS BY MASKING 

MASK has I 's in the bit positions to be complemented and O's in the positions that are to be left unchanged. For example: 

XOR 11000000B ;COMPLEMENT BITS 6 AND 7 

Remember, logically EXCLUSIVE ORing a bit with 0 leaves it unchanged. 

2. Complement accumulator, setting flags. 

XOR 11111111B ;INVERT AND SET FLAGS 

Logically EXCLUSIVE ORing with all I's inverts all the bits. This instruction differs from CPL only in that it affects the flags, whereas CPL does not. 

3. Compare register with accumulator bit by bit, setting each bit position that is different. 

XOR reg ;BIT BY BIT COMPARISON 

The EXCLUSIVE OR function is the same as a "not equal" function. Note that the Sign flag is I if the two operands have different values in bit 7. 

4. Add register to accumulator logically (that is, without any carries between bit positions). 

XOR reg ;LOGICAL ADDITION 

The EXCLUSIVE OR function is also the same as a bit-by-bit sum with no carries. Logical sums are often used to form checksums and error-detecting or error-correcting codes. 

###### Logical NOT Instructions
1. Complement accumulator, setting flags.

---

<!-- page:101 -->
**88** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

XOR 11111111B ; INVERT AND SET FLAGS 

Logically EXCLUSIVE ORing with all l's inverts all the bits. This instruction differs from CPL only in that it affects the flags, whereas CPL does not. 

2. Complement bits of accumulator. 

XOR MASK ;COMPLEMENT BIT BY MASKING 

MASK has l's in the bit positions to be complemented and O's in the positions that are to be left unchanged. For example: 

XOR 01010001B ;COMPLEMENT BITS 0, 4, AND 6 

Remember, logically EXCLUSIVE ORing a bit with 0 leaves it unchanged. 

3. Complement memory location ADDR. 

LD HL,ADDR LD A, (HU ;OBTAIN DATA CPL ; COMPLEMENT LD (HU,A ;RESTORE RESULT 

CPL applies only to the accumulator. 

4. Complement bit 0 of a register. 

INC reg 

or 

DEC reg 

Either instruction may, of course, affect the other bits in the register. The final value of bit 0 will surely be 0 if it was originally I and if it was originally O. 

5. Complement bit 0 of a memory location. 

LD HL,ADDR INC (HU 

or 

LD HL,ADDR DEC (HU 

6. Complement digit of accumulator. 

Less significant digit 

XOR 00001111 B ;COMPLEMENT LESS SIGNIFICANT DIGIT

---

<!-- page:102 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **89** 

More significant digit 

XOR 11110000B ~COMPLEMENT MORE SIGNIFICANT DIGIT 

These procedures are useful if the accumulator contains a decimal digit in negative logic, such as the input from a typical ten-position rotary or thumbwheel switch. 

7. Complement a register pair. 

LD HL,OFFFFH ~SET HL TO ALL ONES AND A ~CLEAR CARRY sac HL,rp ~SUBTRACT REGISTER PAIR FROM ALL ONES 

The result ends up in HL. 

###### Shift Instructions
I. Shift accumulator left logically. 

ADD A.A ~SHIFT A LEFT LOGICALLY 

Adding the accumulator to itself is equivalent to a logical left shift. 

2. Shift register pair HL left logically. 

ADD HL,HL ~SHIFT HL LEFT LOGICALLY 

3. Shift index register left logically. 

ADD XY,XY ~SHIFT IX OR IY LEFT LOGICALLY 

4. Shift register pair right logically. 

SRL rph ~SHIFT MSB RIGHT LOGICALLY RR rpl ~AND THEN ROTATE Lsa RIGHT 

The key point here is that the less significant byte must be rotated to pick up the Carry from the logical shifting of the more significant byte. 

5. Shift register pair right arithmetically. 

SRA rph ~SHIFT MSB RIGHT ARITHMETICALLY RR rpl ~AND THEN ROTATE LSB RIGHT 

The rotation of the less significant byte is the same as in the logical shift. 

6. Shift memory locations ADDR and ADDR+l (MSB in ADDR+l) left logically.

---

<!-- page:103 -->
**90** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

|LD|HL,ADDR||
|---|---|---|
|SLA|(HU|~SHIFTLSBLEFTLOGICALLY|
|INC|HL||
|RL|(Hl-)|~ANDTHENROTATEMSBLEFT|

or 

LD xy,ADDR SLA (Xy+O) ~SHIFT LSB LEFT LOGICALLY RL (xy+l) ~AND THEN ROTATE MSB LEFT 

To produce a 16-bit left shift, you must shift the less significant byte first and then rotate the more significant byte. 

7. Shift memory locations ADDR and ADDR+ 1 (MSB m ADDR+ 1) right logically. 

or 

|LD|HL,ADDR+l
||
|---|---|---|
|SRL
DEC|(HU
HL
|~SHIFTMSBRIGHTLOGICALLY|
|RR|(HU|~ANDTHENROTATELSBRIGHT|
|LD|xy,ADDR
||
|SRL|(Xy+1)
|~SHIFTMSBRIGHTLOGICALLY|
|RR|(Xy+O)|~ANDTHENROTATELSBRIGHT|

8. Digit swap accumulator. That is, exchange the four least significant bits with the four most significant bits. 

|RLCA|~DIGITSHIFT=4LEFTROTATES|
|---|---|
|RLCA||
|RLCA||
|RLCA||

or 

|RRCA|~DIGIT|SHIFT
4RIGHTROTATES|
|---|---|---|
|RRCA|||
|RRCA|||
|RRCA|||

9. Normalize accumulator. That is, shift the accumulator left until its most significant bit is 1. Do not shift at all if the accumulator contains O. 

||AND|A|;TESTACCUMULATOR|
|---|---|---|---|
||**.**JP|M,DONE|;EXIT IFALREADYNORMALIZED|
||..JR|Z,DONE|;EXITIFZERO|
|SHIFT:|ADD|A,A|;OTHERWISE,SHIFT ALEFT1BIT|
||,..IP|
p,SHIFT|
;KEEPSHIFTINGUNTILNORMALIZED|
|DONE:|NOP|||

---

<!-- page:104 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **91** 

10. Normalize register pair HL. That is, shift the l6-bit number left until its most significant bit is 1. Do not shift the number at all if it is o. 

|SHIFT:|LD
OR
.JR
ADD
.JR|A.H
L
Z.DONE
HL.HL
NC.SHIFT|,ISENTIRENUMBERO?
,YES.DONE
,SHIFTNUMBERLEFT1BIT
,KEEPSHIFTINGUNTILCARRY
IS1|
|---|---|---|---|
||RR|H|,THENSHIFTBACKONCE|
|DONE:|RR
NOP|L||

ADD HL affects the Carry but not the Sign or Zero flag. 

###### Rotate Instructions
1. Rotate register pair right. 

RRC rpl ,COPY BIT 0 FOR ROTATION RL rpl ,CARRY = BIT 0 RR rph ,ROTATE MSB WITH BIT 0 RR rpl ,THEN ROTATE LSB RIGHT 

• 

The RRC rpl instruction places bit 0 both in bit 7 and in the Carry flag; RL rpl then restores the register but leaves the original bit 0 in the Carry. 

2. Rotate register pair left. 

RLC rph ,COPY BIT 15 FOR ROTATION RR rph ,CARRY = BIT 15 RL rpl ,ROTATE LSB WITH BIT 15 RL rph ,THEN ROTATE MSB LEFT 

RLC rph places bit 7 of the more significant byte both in bit 0 and in the Carry. RR rph then restores the register but leaves the original bit 7 (bit 15 of the l6-bit register pair) in the Carry. 

3. Rotate accumulator left through Carry, setting flags. 

ADC A.A ,ROTATE LEFT AND SET FLAGS 

This instruction is the same as RLA, except that it affects all the flags whereas RLA affects only the Carry. 

4. Rotate register pair right through Carry. 

RR rph ,ROTATE MSB RIGHT WITH CARRY RR rpl ,THEN ROTATE LSB RIGHT WITH CARRY

---

<!-- page:105 -->
**92** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

5. Rotate register pair left through Carry. 

RL rpl ;ROTATE LSB LEFT WITH CARRY RL rph ;ROTATE MSB LEFT WITH CARRY 

6. Rotate memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) right 1 bit position through Carry. 

or 

|LD|HL.ADDR+l
||
|---|---|---|
|RR
DEC|(HU
HL
 
;ROTATEMSB|RIGHTWITHCARRY|
|RR|(HU
;THENROTATE|LSBRIGHTWITHCARRY|
|LD|xy.ADDR||
|RR|
(Xy+1)
 
;ROTATEMSB|RIGHTWITHCARRY|
|RR|(Xy+O)
;THENROTATE|LSBRIGHTWITHCARRY|

7. Rotate memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) left one bit position through Carry. 

or 

|LD|HL.ADDR
||
|---|---|---|
|RL
INC|(HU
HL
|;ROTATELSBLEFTWITHCARRY|
|RL|(HU|;THENROTATEMSBLEFTWITHCARRY|
|LD
|xy.ADDR
||
|RL|(Xy+O)
|;ROTATELSBLEFTWITHCARRY|
|RL|(xy+1)|;THENROTATEMSBLEFTWITHCARRY|

###### Test Instructions
1. Test accumulator. Set flags according to the value in the accumulator without changing that value. 

or 

AND A ;TEST ACCUMULATOR OR A ;TEST ACCUMULATOR 

Both alternatives clear the Carry. 

2. Test register. Set flags according to the value in a register without changing that value. 

INC reg ;TEST REGISTER DEC reg 

This sequence does not affect the Carry or the accumulator.

---

<!-- page:106 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **93** 

3. Test memory location. Set flags according to the value in memory location ADDR without changing that value. 

LD HL,ADDR ;TEST MEMORY LOCATION ADDR INC (HU DEC (HU 

This sequence does not affect the Carry or the accumulator. 

4. Test register pair. Set the Zero flag according to the value in a register pair without changing that value. 

LD A,rph ;TEST REGISTER PAIR OR rpl 

This sequence changes the accumulator and the other flags. 

5. Test index register. Set the Zero flag according to the value in an index register without changing that value. 

PUSH Xy ;MOVE INDEX REG TO REGISTER PAIR POP rp LD A,rph ;TEST REGISTER PAIR OR rpl 

This sequence changes a register pair, the accumulator, and the other flags. 

6. Test a pair of memory locations. Set the Zero flag according to the contents of memory locations ADDR and ADDR+ 1. 

LD HL,(ADDR) ;TEST A MEMORY WORD LD A,H OR L 

This sequence changes HL, the accumulator, and the other flags. 

7. Test bits of accumulator. Set the Zero flag if all the tested bits are O's and clear the Zero flag otherwise. 

AND MASK ;TEST BITS BY MASKING 

MASK has l's in the bit positions to be tested and O's elsewhere. The Zero flag is set to I if all the tested bits are O's and to 0 otherwise. For example: 

AND 10000001B ;TEST BITS 0 AND 7 

The Zero flag is set to I if bits 0 and 7 of the accumulator are both zero, and to 0 otherwise. The BIT instruction, on the other hand, can only handle one bit at a time; for example: 

BIT 7, A ; TEST BIT 7

---

<!-- page:107 -->
**94** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

To duplicate the AND instruction, we would need the sequence 

BIT 7,A ; TEST BIT 7 JR NZ,DONE ;EXIT IF IT IS 1 BIT O,A ;TEST BIT 0 DONE: NOP 

8. Compare register with accumulator bit by bit. Set each bit position that is different to 1. 

XOR reg ;BIT-BY-BIT COMPARISON The EXCLUSIVE OR function is the same as a "not equal" function. 

9. Bit test. Set flags as ifthe accumulator had been logically ANDed with a memory location, but do not change the accumulator. 

LD l-eg, A ;SAVE ACCUMULATOR LD HL,ADDR AND (HU ;PERFORM LOGICAL AND LD A,reg ;RESTORE ACCUMULATOR 

###### DATA TRANSFER INSTRUCTIONS
In this group, we consider load, store, move, exchange, input, output, clear, and set instructions. We also include arithmetic instructions (such as subtracting the accumulator from itself) that move a specific value or the contents of another register to the accumulator or other destination without changing any data. 

###### Load Instructions
1. Load register direct. 

LD A, (ADDR) LD reg, A 

or 

LD HL,ADDR LD reg, (HU 

The first alternative uses the accumulator, while the second alternative uses register pair HL. 

2. Load register indirect. 

- . From address in HL

---

<!-- page:108 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **95** 

LD reg, (HL) From address in BC or DE LD A,(rp) LD reg, A 

Note that only the accumulator can be loaded indirectly via BC or DE. 

From address in an index register 

LD reg, (Xy+O) Load flag register with the 8-bit number VALUE. LD rpl,VALUE ;PUT VALUE IN LSB OF REGISTER PAIR PUSH rp ;MOVE TO FLAGS THROUGH STACK POP AF 

3. Load flag register with the 8-bit number VALUE. 

The limitation of pushing and popping register pairs causes some unnecessary operations. 

4. Load interrupt vector register with the 8-bit number VALUE. 

LD A, VALUE LD I,A 

5. Load refresh register with the 8-bit number VALUE. LD A, VALUE LD R,A 

6. Load flag register direct from memory location ADDR. LD HL,(ADDR) ;LOAD L FROM AD DR PUSH HL ;HL TO STACK, L ON TOP POP AF ;HL TO AF WITH L TO FLAGS 

This procedure allows a user to initialize the flag register for debugging or testing purposes. Note that it changes the accumulator and the less significant byte of a register pair. 

7. Load interrupt vector register direct from memory location ADDR. LD A, (ADDR) LD I,A 

8. Load refresh register direct from memory location ADDR. 

LD A, (ADDR) LD R,A

---

<!-- page:109 -->
**96** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

9. Load register pair HL indirect from address in HL. 

LD A, (HU ,LOAD LSB INC HL LD H, (HU ,LOAD MSB LD L,A 

10. Load register pair (BC or DE) indirect from address in HL. 

LD rpl, (HU ,LOAD LSB INC HL LD rph, (HU ,LOAD MSB DEC HL ,RESTORE HL TO ORIGINAL VALUE 

11. Load alternate processor status (AF') from stack. 

POP AF EX AF,AF'" 

12. Load memory locations PTR and PTR+ I (MSB in PTR+ I) with ADDR. 

LD HL,ADDR ,GET INDIRECT ADDRESS LD (PTR),HL ,STORE INDIRECT ADDRESS IN MEMORY 

###### Store Instructions
1. Store register direct. 

LD A,reg LD (ADDR),A 

or 

LD HL,ADDR LD (HU ,reg 

The first alternative uses the accumulator, whereas the second uses register pair HL. 

2. Store register indirect. 

At address in HL 

LD (HU ,reg At address in DE or Be LD A,reg LD (rp),A 

Only the accumulator can be stored at the address in BC or DE.

---

<!-- page:110 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **97** 

At address in an index register 

LD (xy+O),reg 

3. Store flag register direct. 

PUSH AF ;F TO TOP OF STACK POP HL ;F TO L LD (ADDR),HL ;F TO ADDR, DESTROY ADDR+l or PUSH AF ;F TO TOP OF STACK POP HL ;F TO L LD A,L ;F TO A STA ADDR ;F TO AD DR 

4. Store interrupt vector register direct. LD A,I LD (ADDR),A 

5. Store refresh register direct. LD A,R LD (ADDR),A 

6. Store register pair (BC or DE) indirect at address in HL. LD (HL),rpl ;STORE LSB INC HL LD (HL),rph ;STORE MSB DEC HL ;RETURN HL TO ORIGINAL VALUE 

The register pair is stored in memory in the usual upside-down fashion. 

7. Store alternate processor status (AF') in stack. EX AF,AF'" PUSH AF 

###### Move Instructions
1. Transfer accumulator to flag register. 

LD rpl,A PUSH rp POP AF 

The flag register is the less significant byte of register pair AF. This sequence also changes the accumulator and the less significant byte of a register pair (i.e., C, E, or L).

---

<!-- page:111 -->
**98** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

2. Transfer flag register to accumulator. 

PUSH AF POP rp MOV A.rpl 

This sequence changes register pair rp. 

3. Move register pair I to register pair 2. 

LD rp21, rp 11 LD rp2h.rplh 

This sequence transfers the contents of register pair rp I to rp2 without changing rp 1. Remember, EX DE,HL exchanges register pairs DE and HL specifically. 

4. Move stack pointer to HL. 

LD HL,O ADD HL,SP 

5. Move stack pointer to an index register. 

LD xy,O ADD Xy,SP 

6. Move index register to register pair. 

PUSH xy POP rp 

7. Move register pair to index register. 

PUSH rp POP xy 

8. Move index register IX to index register IY. 

PUSH IX POP IV 

9. Move index register IY to index register IX. 

PUSH IV POP IX 

10. Move HL to program counter. 

JP (HU

---

<!-- page:112 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **99** 

11. Move index register to program counter. 

JP (Xy) 

12. Move memory locations ADDR and ADDR+ 1 (MSB in ADDR+ 1) to the program counter (an indirect jump). 

13. Move multiple (fill). Place the accumulator in successive memory locations starting at the address in register pair HL. The number of bytes to be filled (one or more) is in register B. 

FILBYT: LD (HL>,A ;FILL A MEMORY LOCATION INC HL ;POINT TO NEXT LOCATION DJNZ FILBYT ;COUNT BYTES 

This routine can initialize an array or buffer. If more than 256 bytes are to be filled, the repeated block move instructions become handy. The approach is to fill the first byte from the accumulator and then use a repeated block move to fill the succeeding bytes. The destination pointer is always one byte ahead of the source pointer, so the data being moved is always the same. 

LD (HL> ,A ;FILL THE FIRST BYTE MANUALLY LD D,H ; DESTINATION POINTER IS 1 BYTE UP LD E,L INC DE DEC BC ;COUNT DOWN 1 BYTE LDIR ;FILL THE REST AUTOMATICALLY 

###### Exchange Instructions
1. Exchange registers using the accumulator. 

LD A,l"egl LD regl,l"eg2 LD reg2,A 

2. Exchange register pairs. 

DE with HL 

EX DE,HL HL PUSH BC BC TO TOP OF STACK EX HL,(SP) BC TO HL, HL TO TOP OF STACK POP BC HL TO BC 

Be with HL

---

<!-- page:113 -->
**100** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

EX HL,(SP) exchanges HL with the top of the stack. 

general, rp 1 with rp2 

PUSH rpl ;PUT RP1, RP2 IN STACK PUSH rp2 POP rpl ;EXCHANGE BY POPPING IN WRONG ORDER POP rp2 

3. Exchange stack pointer with HL. 

EX DE,HL ;HL TO DE LD HL,O ;SP TO HL ADD HL,SP EX DE,HL ;SP TO DE, RESTORE HL LD SP,HL ; HL TO SP EX DE,HL ;SP TO HL 

This procedure can be used to differentiate between the user stack and the operating system or monitor stack. 

4. Exchange index register with register pair. 

PUSH xy ;SAVE INDEX REG, REG PAIR IN STACK PUSH rp POP xy ;EXCHANGE BY POPPING IN WRONG ORDER POP rp 

5. Exchange index registers. 

PUSH IX ;SAVE BOTH INDEX REGISTERS IN STACK PUSH IY POP IX ;EXCHANGE BY POPPING IN WRONG ORDER POP IV 

###### Clear Instructions
1. Clear the accumulator. 

SUB A 

or 

XOR A 

or 

LD A,O 

The third alternative executes more slowly and occupies more memory than the other two, but does not affect the flags.

---

<!-- page:114 -->
CHAPTER 2 IMPLEMENTI NG ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **101** 

2. Clear a register. 

LD reg,O 

3. Clear memory location ADDR. 

SlIB A LD (ADDR),A 

or 

LD HL,ADDR LD (HU,O 

The second alternative executes more slowly than the first, but does not affect the accumulator or the flags. Of course, it does use register pair HL. 

4. Clear a register pair. 

LD rp,O 

5. Clear memory locations ADDR and ADDR+ 1. 

LD HL,O LD (ADDR),HL 

HL is faster to use here than DE or Be. 

6. Clear Carry flag. 

AND A 

or 

OR A 

Any other logical instruction (except CPL) will also clear the Carry, but these two are particularly useful because they do not change the accumulator. Remember, ANDing or ORing a bit with itself does not affect its value. To clear Carry without affecting any other flags, use the sequence 

SCF ;FIRST SET CARRY FLAG CCF ;THEN CLEAR CARRY BY COMPLEMENTING 

7. Clear bits of accumulator. 

AND MASK ;CLEAR BITS BY MASKING 

MASK has O's in the bit positions to be cleared and l's in the positions that are to be left unchanged. For example: 

AND 10111110B ;CLEAR BITS 0 AND 6 

RES can clear only one bit at a time.

---

<!-- page:115 -->
**102** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### Set Instructions
1. Set the accumulator to FF 16 (all l's in binary). 

LD A.OFFH 

or 

SlIB A DEC A 

2. Set register to FF 16. LD reg.OFFH 

3. Set memory location ADDR to FF 16. LD A.OFFH LD (ADDR).A LD HL.ADDR LD (HU ,OFFH 

or 

4. Set bits of accumulator. OR MASK ;SET BITS BY MASKING MASK has l's in the bit positions to be set and D's elsewhere. For example: OR 10110000B ;SET BITS 4, 5. AND 7 The SET instruction can set only one bit at a time. 

###### BRANCH (JUMP) INSTRUCTIONS
###### Unconditional Branch Instructions
1. Jump indirect. 

To address in HL JP (HU 

To address at the top of the stack RET 

Note that RET isjust an ordinary indirect jump that obtains its destination from the

---

<!-- page:116 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL I NSTRUCTIONS AND ADDRESSING MODES **103** 

top of the stack. RET can be used for purposes other than returning from a subroutine. 

To address in DE 

To address in Be 

LD H,B LD L,C ,jp (HU 

or 

PUSH BC RET 

The second alternative is much slower than the first (21 cycles as compared to 12 cycles), but does not change HL. 

To address in an index register 

JP (xy) To address in memory locations ADDR and ADDR+ 1 LD HL,ADDR ;FETCH INDIRECT ADDRESS JP (HU ;AND BRANCH TO IT 

2. Jump indexed, assuming that the base of the address table is in register pair HL and the index is in the accumulator. 

ADD A,A ;DOUBLE INDEX FOR 2-BYTE ENTRIES LD E,A ;EXTEND INDEX TO 16 BITS LD D,O ADD HL,DE ;CALCULATE ADDRESS OF ELEMENT LD E, (HU ; FETCH ELEMENT FROM ADDRESS TABLE INC HL LD D, (HU EX DE,HL ;AND JUMP TO IT JP (HU 

We have assumed that the address table (jump table) consists of as many as 128 2-byte entries, stored in the usual Z80 format with the less significant byte at the lowel address. A typical table would be 

JTAB: 

DW ROUTO ;ADDRESS ENTRY (,I DW ROUTt ;ADDRESS ENTRY 1 DW ROUT2 ;ADDRESS ENTRY 2 

3. Jump and link; that is, transfer control to address DEST, saving the current program counter in register pair HL.

---

<!-- page:117 -->
**104** Z80 ASSEMBLV LANGUAGE SUBROUTINES 

LD HL,HERE ;LOAD HAND L WITH LINK HERE: JP DEST ;TRANSFER CONTROL 

This procedure can provide a subroutine capability that does not use the stack. The subroutine can return control by adjusting the link and executing lP (HL). For example, to return control to the instruction immediately following lP DEST, the subroutine would have to add 3 to HL (since lP DEST occupies 3 bytes). Of course, the link could also be changed to HERE+3. 

###### Conditional Branch Instructions
1. Branch if O. 

Branch if accumulator contains 0 

AND A ;TEST ACCUMULATOR JR Z,DEST 

Branch if a register contains 0 

INC reg ;TEST REGISTER DEC reg JR Z,DEST 

Branch if memory location ADDR contains 0 

LD HL,ADDR ;TEST MEMORY LOCATION INC (HU DEC (HL-) JR Z,DEST 

or 

LD A,(ADDR) ;TEST MEMORY LOCATION AND A JR Z,DEST 

Branch if a register pair contains 0 

LD A,rph ;TEST REGISTER PAIR OR rpl JR Z,DEST 

Branch if an index register contains 0 

PUSH Xy ;MOVE INDEX REGISTER TO REGISTER PAIR POP rp LD A,rph ;TEST REGISTER PAIR OR rpl JR Z,DEST

---

<!-- page:118 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **105** 

Branch if memory locations ADDR and ADDR+ 1 both contain 0 

LD HL, (ADDR) ;TEBT A 16-BIT NUMBER IN MEMORY LD A,H OR L JR Z, DEBT 

Branch if a bit of a register is 0 

BIT N, reg ;TEST BIT N OF REGISTER .JR Z, DEST 

Special cases are 

Branch if bit 7 of the accumulator is 0 

AND A ;TEST BIT 7 OF ACCUMULATOR JP P,DEST 

or 

RLA ;MOVE BIT 7 TO CARRY .JR NC,DEST 

The second alternative allows relative jumps, but it also changes the accumulator. 

Branch if bit 6 of the accumulator is 0 

ADD A,A ;SET SIGN FROM BIT 6 ... IP P, DEST ; THEN TEST SIGN FLAG 

Branch if bit 0 of the accumulator is 0 

RRA ;MOVE BIT 0 TO CARRY JR NC,DEST ;AND TEST CARRY Branch if a bit of a memory location is 0 LD HL,ADDR BIT N, (HU ;TEST BIT N OF MEMORY LOCATION AD DR JR Z,DEST Branch if interrupts are disabled (that is, if interrupt flip-flop IFF2 is 0) LD A,I ;MOVE IFF2 TO P/V FLAG ... IP PO, DEST 

The instruction LD A,I and LD A,R both move interrupt enable flip-flop IFF2 to the Parity/Overflow flag. This sequence can be used to save the current interrupt status before executing a routine that must run with interrupts disabled. That status can then be restored afterward. 

2. Branch if not O. 

Branch if accumulator does not contain 0 

AND A ;TEST ACCUMULATOR ,JR NZ, DEST

---

<!-- page:119 -->
**106** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Branch if a register does not contain 0 

or 

INC reg ;TEST REGISTER DEC reg JR NZ,DEST Branch if memory location ADDR does not contain 0 ADDR does not contain 0 does not contain 0 LD HL,ADDR ;TEST MEMORY LOCATION INC (HU DEC (HU ,..IR NZ,DEST LD A, (ADDR) ;TEST MEMORY LOCATION AND A JR NZ,DEST 

Branch if memory location ADDR does not contain 0 ADDR does not contain 0 does not contain 0 

.. ' Branch if register pair does not contain 0 

LD A,rph ;TEST REGISTER PAIR OR rpl JR NZ,DEST 

Branch if index register does not contain 0 

PUSH Xl' ;TRANSFER INDEX REGISTER TO REG PAIR POP rp LD A,rph ;TEST REGISTER PAIR OR rpl JR NZ,DEST 

Branch if memory locations ADDR and ADDR+ 1 do not both contain 0 LD HL.(ADDR) ;TEST 16-BIT NUMBER IN MEMORY LD A,H OR L JR NZ,DEST 

Branch if a bit of a register is 1 

BIT N,reg ;TEST BIT N OF REGISTER JR NZ,DEST 

Special cases are 

Branch if bit 7 of the accumulator is 1 

AND A ;TEST BIT 7 OF ACCUMULATOR JP M,DEST 

or 

RLA ;MOVE BIT 7 TO CARRY JR C,DEST 

The second alternative allows relative jumps, but it also changes the accumulator.

---

<!-- page:120 -->
CHAPTER 2: IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **107** 

Branch if bit 6 of the accumulator is I ADD A,A ;SET SIGN FROM BIT 6 JP M,DEST ;THEN TEST SIGN FLAG Branch if bit 0 of the accumulator is I RRA ;MOVE BIT 0 TO CARRY JR C,DEST ;THEN TEST CARRY Branch if a bit of a memory location is 1 LD HL,ADDR BIT N, (HU ;TEST BIT N OF MEMORY LOCATION ADDR JR NZ,DEST Branch if interrupts are enabled (that is, if interrupt flip-flop IFF2 is 1) LD A,I ;MOVE IFF2 TO P/V FLAG JP PE,DEST 

The instructions LD A,I and LD A,R both move interrupt enable flip-flop IFF2 to the Parity/Overflow flag. This sequence can be used to save the current interrupt status before executing a routine that must run with interrupts disabled. That status can be restored afterward. 

3. Branch if Equal. 

Branch if (A) = VALUE 

CP VALUE ;COMPARE BY SUBTRACTING JR Z,DEST 

The following special cases apply to any register or to a memory location addressed using HL or through indexing. 

Branch if (reg) = I 

DEC reg ;CHECK BY DECREMENTING JR Z,DEST ;AND TESTING RESULT FOR ZERO 

This procedure can be applied to any primary register, to the memory location addressed through HL, or to memory locations addressed via indexing. 

Branch if (reg) = FF 16 

INC reg ;CHECK BY INCREMENTING JR Z,DEST ;AND TESTING RESULT FOR ZERO 

This procedure can be applied to any primary register, to the memory location addressed through HL, or to memory locations addressed via indexing. 

Branch if (A) = (reg)

---

<!-- page:121 -->
**108** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Branch if (A) = (ADDR) 

LD HL.ADDR ;COMPARE 8Y SU8TRACTING CP (HU JR _I._ DEST 

Branch if (rp) = VAL16 

LD HL.VAL16 AND A ;CLEAR CARRY S8C HL.rp JR I.DEST 

Carry must be cleared, since the Z80 lacks a 16-bit subtract instruction without Carry. Note that the two's complement of VAL16 cannot be added using AD D HL, since that instruction does not affect the Zero flag. 

Branch if (HL) = (rp) 

AND A ;CLEAR CARRY S8C HL.rp JR _I._ DEST 

_Note:_ Do not use either of the next two sequences to test for stack overflow or underflow, since intervening operations could change the stack pointer by more than 1. 

Branch if (SP) = VAL16 

LD HL.VAL16 AND A ;CLEAR CARRY S8C HL,SP JR _I,_ DEST 

Branch if (SP) = (HL) 

AND A ;CLEAR CARRY S8C HL,SP JR I,DEST 

Branch if (xy) = VAL16 PUSH xy ;MOVE INDEX REGISTER TO REGISTER PAIR POP rp LD HL,VAL16 ;THEN COMPARE REGISTER PAIR, VAL16 AND A ;CLEAR CARRY SBC HL,SP JR I,DEST 

ADD xy cannot be used to add the two's complement of VAL16, since ADD xy does not affect the Zero flag. 

4. Branch if Not Equal. 

Branch if (A)"# VALUE 

CP VALUE ;COMPARE BY SUBTRACTING JR NI,DEST

---

<!-- page:122 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **109** 

The following special cases apply to any register or to a memory location addressed using HL or through indexing. 

|Branch i
|f (reg)#- I
||
|---|---|---|
|DEC
JR|reg
NZ,DEST|:CHECKBYDECREMENTING
:ANDTESTINGRESULTFORZERO|
|Branch i
|f (reg)#- FF16
||
|INC
..JR|reg
NZ,DEST|:CHECKBYINCREMENTING
:ANDTESTINGRESULTFORZERO|
|Branch i|f (A)#- (reg)||
|CP|reg|;COMPAREBYSUBTRACTING|
|JR|
NZ,DEST||
|Branch i
|f (A)#- (ADDR)
||
|LD
CP
**.** .JR|HL,ADDR
(HU
NZ,DEST|;COMPAREBYSUBTRACTING|
|Branchi
LD
AND|f(rp)#- VALl6
HL,VAL16
A|;CLEARCARRY|
|SBC
..JR|HL,rp
NZ,DEST||
|Branch i
|f (HL)#- (rp)
||
|AND
SBC
,JR|A
HL,rp
NZ,DEST|;CLEARCARRY|

_Note:_ You should not use either of the next two sequences to test for stack overflow or underflow, since intervening operations could change the stack pointer by more than 1. 

Branch if (SP) #- VALl6 

LD HL, VAL16 AND A ;CLEAR CARRY SSC HL,SP ,JR NZ,DEST Branch if (SP) #- (HL) AND A ;CLEAR CARRY SBC HL,SP JR NZ,DEST 

Branch if (xy) #- VALl6 PUSH Xy ;MOVE INDEX REGISTER TO REGISTER PAIR POP rp

---

<!-- page:123 -->
**110** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

LD HL.VAL16 ;THEN COMPARE REGISTER PAIR AND VAL16 AND A ;CLEAR CARRY SBC HL.rp • ...IR NZ. DEST 

ADD xy cannot be used to add the two's complement of VALl6, since ADD xy does not affect the Zero flag. 

5. Branch if Positive. 

Branch if contents of accumulator are positive 

AND A ;TEST ACCUMULATOR JP P.DEST 

Branch if contents of a register are positive 

INC reg ;TEST REGISTER DEC reg JP P.DEST 

Branch if contents of memory location ADDR are positive 

LD HL.ADDR ;TEST MEMORY LOCATION INC (HU DEC (HU JP P.DEST 

or 

LD A. (ADDR) ;TEST MEMORY LOCATION AND A JP P.DEST 

Branch if contents of a register pair are positive 

INC rph ;TEST MORE SIGNIFICANT BYTE ONLY DEC rph ",IP P.DEST 

Branch if contents of index register are positive 

PUSH xy ;TRANSFER INDEX REGISTER TO AF POP AF AND A ;TEST MORE SIGNIFICANT BYTE ONLY ..JP P.DEST 

Branch if 16-bit number in memory locations ADDR and ADDR + I (MSB in ADDR + 1) is positive 

LD A. (ADDR+l) ;TEST MORE SIGNIFICANT BYTE ONLY AND A JP P.DEST

---

<!-- page:124 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **111** 

or 

LD HL,ADDR+l ,TEST SIGN BIT OF MSB BIT 7, (HU JR Z,DEST 

6. Branch if Negative. 

or 

or 

Branch if contents of accumulator are negative AND A ,TEST ACCUMULATOR JP M,DEST Branch if contents of a register are negative INC reg ,TEST PRIMARY REGISTER DEC reg JP M,DEST Branch if contents of memory location ADDR are negative LD HL,ADDR ,TEST MEMORY LOCATION INC (HU DEC (HU JP M,DEST LD A, (ADDR) ,TEST MEMORY LOCATION AND A JP M,DEST Branch if contents of a register pair are negative INC rph ,TEST MORE SIGNIFICANT BYTE ONLY DEC rph JP M,DEST Branch if contents of an index register are negative PUSH xy ,MOVE INDEX REGISTER TO AF POP AF AND A ,TEST MORE SIGNIFICANT BYTE ONLY JP M,DEST Branch if 16-bit number in memory locations ADDR and ADDR + 1 (MSB in ADDR + 1) is negative LD A, (ADOR+l) ,TEST MORE SIGNIFICANT BYTE ONLY AND A JP M,DEST LD HL,ADDR+l ,TEST SIGN BIT OF MSB BIT 7, (HU JR NZ,DEST

---

<!-- page:125 -->
**112** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### 7. Signed Branches. 

These sequences must allow for two's complement overflow. After a comparison, the setting of the Parity / Overflow flag indicates that overflow occurred. The branches are lP PE (Branch on Overflow) and lP PO (Branch on No Overflow). The idea then is to force a branch if the specified condition holds and overflow did not occur (a true positive), or if the condition does not hold but overflow did occur (a false negative). The operand in the initial comparison (indicated as _oper)_ could be a data byte, a register, (HL), or an indexed address. 

Branch if accumulator is greater than other operand (signed) 

||CP
,JP|oper
PE,CHRVS|;PERFORMCOMPARISON
;BRANCHIFOVERFLOWOCCURRED|
|---|---|---|---|
||,JP
,JR
**.** JR|M,DONE
NZ,DEST
DONE|;NOOVERFLOW-
NOBRANCHONNEGATIVE
BRANCHIFRESULTNON-ZEROPOSITIVE|
|CHRVS:
DONE:|,JP
NOP|M,DONE|;BRANCHIFNEGATIVEBUTOVERFLOW|

This sequence forces a branch if the result is greater than 0 and overflow did not occur, or if the result is less than 0 but overflow did occur. 

Branch if accumulator is greater than or equal to other operand (signed) 

||CP|oper|;PERFORMC|OMPARISON|
|---|---|---|---|---|
||.JP|
PE,CHRVS|
;BRANCHI F|OVERFLOWOCCURRED|
||,JP|
P,DEST|
;BRANCHIF|NOOVERFLOW,POSITIVE|
||,JR|DONE|||
|CHRVS:|
,JP|M,DEST|;BRANCHIF|OVERFLOW,NEGATIVE|
|DONE:|
NOP||||

This sequence forces a branch if the result is greater than or equal to 0 and overflow did not occur, or if the result is less than 0 but overflow did occur. 

Branch if accumulator is less than other operand (signed) 

||CP
,JP|oper
PE,CHRVS|;PERFORMC
;BRANCHIF|OMPARISON
 OVERFLOWOCCURRED|
|---|---|---|---|---|
||,JP
,JR|M,DEST
DONE|;BRANCHIF|NOOVERFLOW,NEGATIVE|
|CHRVS:
DONE:|,JP
NOP|P,DEST|;BRANCHIF|OVERFLOW,POSITIVE|

This sequence forces a branch if the result is less than 0 and overflow did not occur, or if the result is greater than or equal to 0 and overflow did occur. 

Branch if accumulator is less than or equal to other operand (signed) 

||CP|oper
;PERFORM|C|OMPARISON|
|---|---|---|---|---|
||,-,p|PE,CHRVS
;BRANCH|IF|OVERFLOWOCCURRED|
||...IP|M,DEST
;BRANCH|IF|NOOVERFLOW,NEGATIVE|
||,JR|Z,DEST
;BRANCH|IF|NOOVERFLOW,ZERO|
||...IR|DONE|||
|CHRVS:|,JP|M,DONE|||

---

<!-- page:126 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **113** 

,JR NZ. DEST ;BRANCH IF OVERFLOW, POSITIVE DONE: NOP 

This sequence forces a branch if the result is less than or equal to 0 and overflow did not occur, or if the result is greater than 0 and overflow did occur. 

8. Branch if Higher (Unsigned). 

Branch if the operands being compared are not equal and the comparison does not require a borrow. The special problem here is avoiding a branch when the operands are equal. 

Branch if (A) > VALUE (unsigned) 

CP VALUE ;COMPARE BY SUBTRACTING JR C,DONE ;NO BRANCH IF BORROW NEEDED JR NZ,DEST ;BRANCH IF NO BORROW, NOT EQUAL DONE: NOP 

Comparing equal numbers clears Carry. An alternative approach is 

CP VALUE+l ;COMPARE BY SUBTRACTING VALUE+l JR NC.DEST ;BRANCH IF NO BORROW NEEDED 

Branch if (A) > (reg) (unsigned) 

CP reg ;COMPARE BY SUBTRACTING JR G,DONE ;NO BRANCH IF BORROW NEEDED ,JR NZ,DEST ;BRANCH IF NO BORROW, NOT EQUAL DONE: NOP or LD regl,A ;FORM REG - A LD A,reg CP regl \.IR NC,DEST ;BRANCH IF BORROW NEEDED or INC reg ;FORM A - REG - 1 CP reg \.IR NC.DEST ; BRANCH IF NO BORROW NEEDED In the third alternative, we could replace INC reg with DEC A, thus changing the accumulator instead of the register. 

Branch if (A) > (ADDR) (unsigned) 

LD HL,ADDR CP (HU ;COMPARE BY SUBTRACTING \.IR C, DONE ;NO BRANCH IF BORROW NEEDED \.IR NZ. DEST ;BRANCH IF NO BORROW, NOT EQUAL DONE: NOP 

or

---

<!-- page:127 -->
**114** Z80 ASSEMBL V LANGUAGE SUBROUTI NES 

LD reg, A ;FORM (ADDR) - A LD A, (ADDR) CP reg JR C,DEST ;BRANCH IF BORROW NEEDED Branch if (HL) > (rp) (unsigned) SCF ;SET CARRY FLAG SBC HL,rp JR NC,DEST ;BRANCH IF NO BORROW NEEDED Branch if (HL) > VALl6 (unsigned) LD rp.-VAL16-1 ;FORM HL - VAL16 - 1 ADD HL.rp JR C.DEST ;BRANCH IF NO BORROW NEEDED 

Carry is an inverted borrow here, since we are subtracting by adding the two's complement. 

Branch if (SP) > (HL) (unsigned) 

AND A ;CLEAR CARRY FLAG SBC HL.SP . JR C.DEST Branch if (SP) > VALl6 (unsigned) LD HL.-VAL16-1 ;FORM SP - VAL16 - 1 ADD HL.SP JR C.DEST ;BRANCH IF NO BORROW GENERATED Branch if (xy) > VALl6 (unsigned) LD rp.-VAL16-1 ;FORM XY - VAL16 - 1 ADD xy.rp JR C.DEST ;BRANCH IF NO BORROW GENERATED Branch if (xy) > (HL) (unsigned) PUSH Xy ;MOVE INDEX REGISTER TO REGISTER PAIR POP rp AND A ;CLEAR CARRY FLAG SBC HL.rp JR C.DEST 

9. Branch if Not Higher (Unsigned). 

Branch if the operands being compared are equal or the comparison requires a borrow. The special problem here is forcing a branch if the operands are equal. 

Branch if (A) :::; VALUE (unsigned) 

CP VALUE ;COMPARE BY SUBTRACTING JR C.DEST ;BRANCH IF BORROW NEEDED JR Z.DEST OR IF EQUAL 

or

---

<!-- page:128 -->
CHAPTER 2. IMPLEMENTI NG ADDITIONAL I NSTRUCTI ONS AND ADDRESS I NG MODES **115** 

CP VALlIE+1 ;COMPARE BY SlIBTRACTING VALlIE+1 ... IR C.DEST ;BRANCH IF BORROW NEEDED 

Branch if (A) ::; (reg) (unsigned) 

CP reg ; COMPARE BY SlIBTRACT! NG ... IR C. DEST ;BRANCH IF BORROW NEEDED ... IR Z. DEST OR IF EQUAL or LD reg1.A ;FORM REG - A LD A.reg CP reg1 ...IR NC.DEST ;BRANCH IF NO BORROW NEEDED or INC reg ;FORM A - REG - 1 CP reg ... IR C. DEST ;BRANCH IF BORROW NEEDED In the third alternative, we could replace INC reg with DEC A, thus changing the the third alternative, we could replace INC reg with DEC A, thus changing the accumulator instead of the register. of the register. the register. Branch if (A)::; (ADDR) (unsigned) LD HL.ADDR CP (HU ;COMPARE BY SlIBTRACTING ... IR C. DEST ;BRANCH IF BORROW NEEDED ...IR Z.DEST OR IF EQUAL or LD reg. A ;FORM (ADDR.l - A LD (ADDR).A CP reg ...IR N(:.DEST ;BRANCH IF NO BORROW NEEDED Branch if (HL)::; (rp) (unsigned) SCF ;SET CARRY FLAG SBC HL.rp ;FORM HL - RP - 1 ...IR C.DEST ;BRANCH IF BORROW NEEDED Branch if (HL) ::; VALl6 (unsigned) LD rp.-VAL16-1 ADD HL.rp ;FORM HL - VAL16 - 1 ...IR NC.DEST ;BRANCH IF BORROW NEEDED Branch if (SP)::; (HL) (unsigned) AND A ;CLEAR CARRY SBC HL.SP ;FORM HL - SP ...IR NC.DEST ;BRANCH IF NO BORROW NEEDED 

In the third alternative, we could replace INC reg with DEC A, thus changing the the third alternative, we could replace INC reg with DEC A, thus changing the accumulator instead of the register. of the register. the register.

---

<!-- page:129 -->
**116** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Branch if (SP):::; VAL16 (unsigned) 

LD HL,-VAL16-1 ;FORM SP - VAL16 - 1 ADD HL,SP .JR NC,DEST ;BRANCH IF BORROW NEEDED Branch if (xy) :::; VAL16 (unsigned) LD rp,-VAL16-1 ;FORM XY - VAL16 - 1 ADD xY,rp ,JR NC,DEST ;BRANCH IF BORROW NEEDED Branch if (xy):::; (HL) (unsigned) PUSH }(y ;MOVE INDEX REGISTER TO REGISTER PAIR POP rp AND A ;CLEAR CARRY SBC HL,rp ;FORM HL - XY ,JR NC,DEST ;BRANCH IF NO BORROW NEEDED 

10. Branch if Lower (Unsigned). Branch if the unsigned comparison requires a borrow. 

Branch if (A) < VALUE (unsigned) 

CP VALUE ;COMPARE BY SUBTRACTING .JR C, DEST ;BRANCH IF BORROW NEEDED 

Branch if (A) < (reg) (unsigned) CP reg ;COMPARE BY SUBTRACTING ,JR C,DEST ;BRANCH IF BORROW NEEDED Branch if (A) < (ADDR) (unsigned) LD HL,ADDR CP (HU ;COMPARE BY SUBTRACTING .JR C,DEST Branch if (HL) < (rp) (unsigned) AND A ;FORM HL - RP SBC HL,rp .JR C,DEST ;BRANCH IF BORROW NEEDED Branch if (HL) < VAL16 (unsigned) LD t-p, -VAL16 ;FORM HL - VAL16 ADD HL,rp ,JR NC,DEST ;BRANCH IF BORROW NEEDED Branch if (SP) < (HL) (unsigned) SCF ;FORM HL - SP-l SBC HL,SP ... IR NC, DEST ;BRANCH IF NO BORROW NEEDED

---

<!-- page:130 -->
CHAPTER 2. IMPLEMENTING ADDITIONAL INSmUCTIONSAND ADDRESSING MODES **117** 

Branch if (SP) < VAL16 (unsigned) LD HL, -VAL16 ;FORM SP - VAL16 ADD HL,SP JR NC,DEST ;BRANCH IF NO BORROW NEEDED Branch if (xy) < VAL16 (unsigned) LD rp,-VAL16 ;FORM XY - VAL16 ADD >:Y,rp JR NC,DEST ;BRANCH IF NO BORROW NEEDED Branch if (xy) < (HL) (unsigned) PUSH Xy ; MOVE INDEX REGISTER TO REGISTER PAIR POP rp SCF ; FORM HL - XY-l SBC HL,t-p ,-IR NC,DEST ; BRANCH IF NO BORROW NEEDED 

I I. Branch if Not Lower (U nsigned). Branch if the unsigned comparison does not require a borrow. 

Branch if (A) 2': VALUE (unsigned) CP VALUE ;COMPARE BY SUBTRACTING JR NC,DEST ;BRANCH IF NO BORROW NEEDED Branch if (A) 2': (reg) (unsigned) CP reg ;COMPARE BY SUBTRACTING JR NC,DEST ;BRANCH IF NO BORROW NEEDED Branch if (A) 2': (ADDR) (unsigned) LD HL,ADDR CP (HU ;COMPARE BY SUBTRACTING ,-IR NC,DEST ;BRANCH IF NO BORROW NEEDED Branch if (HL) 2': (rp) (unsigned) AND A ;FORM HL - RP SBC HL, tOP ,-IR NC, DEST ;BRANCH IF NO BORROW NEEDED Branch if (HL) 2': VAL16 (unsigned) LD rp, -VAL16 ; FORM HL - VAL16 ADD HL, tOP ,-IR C,DEST ;BRANCH IF NO BORROW NEEDED Branch if (SP) 2': (HL) (unsigned) SCF ; FORM HL - SP-l SBC HL,SP ,-IR C,DEST ;BRANCH IF BORROW NEEDED

---

<!-- page:131 -->
**118** ZSO ASSEMBLY LANGUAGE SUBROUTINES 

Branch if (SP) 2: VALl6 (unsigned) 

LD HL, -VAL16 ; FORM SP - VAL16 ADD HL,rp ,JR C:, DEST : BRANCH I F NO BORROW NEEDED Branch if (xy) 2: VALl6 (unsigned) LD rp,-VAL16 :FORM XY - VAL16 ADD Xy,SP JR C,DEST :BRANCH IF NO BORROW NEEDED Branch if (xy) 2: (HL) (unsigned) PUSH xy :TRANSFER INDEX REG TO REGISTER PAIR POP tOP SCF :FORM HL - XY - 1 SBC HL.rp ,JR C,DEST :BRANCH IF BORROW NEEDED 

Branch if (xy) 2: VALl6 (unsigned) 

Branch if (xy) 2: (HL) (unsigned) 

###### SKIP INSTRUCTIONS
Skip instructions can be implemented on the Z80 microprocessor by using jump instructions with the proper destination. That destination should be one instruction beyond the one that follows the jump sequentially. The actual number of bytes skipped will vary, since Z80 instructions vary from one to four bytes in length. 

###### SUBROUTINE CALL INSTRUCTIONS
###### **Unconditional** Call Instructions 

An indirect call on the Z80 microprocessor can be implemented by calling a routine that performs an indirect jump. An RET instruction at the end of the subroutine will then transfer control back to the original calling point. The main program performs 

CALL TRANS 

where subroutine TRANS transfers control to the ultimate destination. Note that TRANS ends with a jump, not with a return. Typical TRANS routines are 

. To address in HL 

TRANS: ... IP (HU :ENTRY POINT IN HL . To address in an index register TRANS: JP (Xy) :ENTRY POINT IN AN INDEX REGISTER

---

<!-- page:132 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **119** 

· To address in DE 

or 

TRANS: PUSH Be ;ENTRY POINT IN Be RET 

The second alternative is longer, but leaves HL unchanged. 

· To address in memory locations ADDR and ADDR + 1 

TRANS: LD HL,(ADDR) ;ENTRY POINT AT ADDR **.** .IP (HU 

· To address at the top of the stack. Here we must exchange the return address with the top of the stack. This can be done in the main program as follows: 

LD HL,RETPT ;GET RETURN POINT ADDRESS EX HL,(SP) ;PUT RETURN ADDRESS ON STACK . ..IP (HL.l ;AND JUMP TO OLD TOP OF STACK 

The exchange can allow later resumption of a suspended program or provide a special exit to an error-handling routine. 

You can implement indexed calls in the same way as indirect calls. The CALL instruction transfers control to a routine that performs an indexed jump as shown earlier. That routine ends with an ordinary jump instruction (typically lP (HL)) that does not affect the stack. An RET instruction at the end of the actual subroutine will the!efore_ transfer control back to the original calling point. 

If the main program executes CALL lMPIND with the index in the accumulator and the starting address of the jump table in register pair HL, the indexed jump routine IS 

|,-IMPIND:|ADD
LD
|A,A
E,A
|;DOUBLEINDEXFOR2-BYTEENTRIES
;EXTENDINDEXTO16BITS|
|---|---|---|---|
||LD|D,O||
||ADD|HL,DE|;CALCULATEADDRESSOFELEMENT|
||LD
INC|E,(HU
HL
|;FETCHELEMENTFROMADDRESSTABLE|
||LD|D,(HU||
||EX
|DE,HL
|;ANDJUMPTOIT|
||**.** .IP|(HL)||

One problem with indexed and indirect calls is that the transfer routines may interfere with the subroutines. For example, the indexed jump routine lMPIND changes the accumulator, register pair DE, register pair HL, and the flags. Thus, none

---

<!-- page:133 -->
**120** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

of these registers can be used to pass parameters to the subroutine. The programmer must always remember that the intermediate transfer routines are interposed between the main program and the actual subroutine. A similar interposition occurs when operating system routines transfer control from one task to another or from a main program to an _110_ driver or an interrupt service routine. 

###### **Conditional** Call Instructions 

Conditional calls can be implemented on the Z80 by using the sequences shown for conditional branches. The only change is that jumps to the actual destination must be replaced with calls (for example, replace lR NZ,DEST with CALL NZ,DEST or lP P,DEST with CALL P,DEST). 

###### SUBROUTINE RETURN INSTRUCTIONS
###### Unconditional Return Instructions
The RET instruction returns control automatically to the address saved at the top of the stack. If the return address is saved elsewhere (for example, in a register pair or in two fixed memory locations) you can transfer control to it by performing an indirect jump. 

###### Conditional Return Instructions
Conditional returns can be implemented on the Z80 microprocessor by using the sequences shown earlier for conditional branches. The only change is that you must replace jumps to the actual destination with RETs (for example, replace lR NC, DEST with RET NC or lP M,DEST with RET M). 

###### Return with Skip Instructions
. Return control to the address at the top of the stack after it has been incremented by an offset NEXT. This sequence lets you transfer control past parameters, data, and other non-executable items. 

POP DE ;OET RETURN ADDRESS LD HL,NEXT ;OFFSET TO NEXT EXECUTABLE INSTRUCTION ADD HL,DE ",IP (HU ;AND RETURN

---

<!-- page:134 -->
CHAPTER 2. IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **121** 

. Change the return address to RETPT. Assume that the return address is currently stored at the top of the stack. 

LD HL,RETPT ;CHANGE RETURN ADDRESS TO RETPT EX HL, (SP) 

EX HL,(SP) exchanges HL with the top of the stack. This procedure allows you to force a special exit to an error routine or other exception-handling program without changing the logic of the subroutine or losing track of the original return address. 

###### Return from Interrupt Instructions
If the initial portion of the interrupt service routine saves all the primary registers and the index registers with the sequence 

PUSH AF ;SAVE PRIMARY REGISTERS PUSH BC PUSH DE PUSH HL PUSH IX ;SAVE INDEX REGISTERS PUSH IY 

a standard return sequence is 

POP IY ;RESTORE INDEX REGISTERS POP IX POP HL ;RESTORE PRIMARY REGISTERS POP DE POP BC POP AF EI ;REENABLE INTERRUPTS RETI 

The order of restoration is the opposite of the order in which the registers were saved. The instruction EI must come immediately before RETI to avoid unnecessary stacking of return addresses. 

###### MISCELlANEOUS INSTRUCTIONS
In this category, we include no operations, push, pop, halt, wait, trap (break or software interrupt), decimal adjust, enabling and disabling of interrupts, translation (table lookup), and other instructions that do not fall into any of the earlier categories. 

1. No Operation Instructions. 

Like NOP itself, any LD instruction with the same source and destination register does nothing except advance the program counter. These additional no-ops are

---

<!-- page:135 -->
**122** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

LD A,A LD B,B LD C,C LD D,D LD E,E LD H,H LD L,L 

2. Push Instructions. 

Push a single register (A, B, D, or H) 

PUSH tOP ;PUSH THE REGISTER PAIR INC SP ;EUT DROP THE LESS SIGNIFICANT HALF 

The register pair could be AF. Programmers generally prefer to combine byte-length operands or simply waste a byte of the stack rather than attempt to push a single byte. 

Push memory location ADDR 

LD A, (ADDR) ;OBTAIN.DATA FROM MEMORY PUSH AF ;PUSH DATA, FLAGS INC SP ;THEN DROP THE FLAGS 

ADDR could be an external priority or control register (or a copy of an external register). 

Push memory locations ADDR and ADDR+ I 

LD HL,(ADDR) ;PUSH A PAIR OF MEMORY LOCATIONS PUSH HL the interrupt flip-flop IFF2 LD A,I ;MOVE IFF2 TO PARITY/OVERFLOW FLAG PUSH AF 

Push the interrupt flip-flop IFF2 

This sequence allows you to save the interrupt status in the Parity / Overflow flag (bit 2 of register F) for later restoration. 

3. Pop (Pull) Instructions . 

. Pop a single register (A, B, D, or H), assuming that it has been saved as shown previously 

DEC SP ;BACK UP THE STACK POINTER POP tOP ;POP THE REGISTER PAIR 

This sequence changes the less significant half of the register pair unpredictably. 

. Pop memory location ADDR, assuming that it has been saved at the top of the stack 

DEC SP ;BACK UP THE STACK POINTER POP AF ;POP ACCUMULATOR AND FLAGS LD (ADDR),A ;RESTORE DATA TO MEMORY

---

<!-- page:136 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **123** 

This sequence changes the flags unpredictably. ADDR could be an external priority or control register (or a copy of an external register). 

> . Pop memory locations ADDR and ADDR + 1, assuming that they were saved as shown previously 

Sometimes you must push and pop key memory locations and other values beside the registers. 

|Restor|e interr|upt status, assuming that it has been saved at the topofthe stack.|
|---|---|---|
||POP
JP|AF
;OBTAINPREVIOUSINTERRUPTSTATUS
PE,ENABLE|
||DI
,..IR|;DISABLEINTERRUPTSIFPREVIOUSLYSO
DONE|
|ENABLE:
DONE:|EI
NOP|;ENABLEINTERRUPTSIFPREVIOUSLYSO|

The interrupt flip-flop IFF2 is saved in the Parity/Overflow flag; interrupts were previously enabled if that flag is 1 and disabled if it is O. 

###### Wait Instructions
The simplest way to implement a wait on the Z80 microprocessor is to use an endless loop such as 

HERE: JP HERE 

The processor will execute JP until it is interrupted and will resume executing it after the interrupt service routine returns control. Of course, regular interrupts must have been enabled (with EI) or the processor will execute the endless loop indefinitely. The non-maskable interrupt can interrupt at any time without being enabled. 

###### Trap Instructions
The common Z80 traps (also called breaks or software interrupts) are the RST instructions (see the list in Table 1-9). RST n calls the subroutine starting at address n. Thus, for example, RST 0 transfers control to memory address 0000 after saving the current program counter in the stack. Similarly, RST 30H transfers control to memory address 003016 after saving the current program counter in the stack. The interrupt system generally uses the RST instructions, but the programmer can dedicate unused ones to common subroutines, error traps, or supervisor entry points. RST then serves as a I-byte call.

---

<!-- page:137 -->
**124** ZSO ASSEMBLY LANGUAGE SUBROUTINES 

###### Adjust Instructions
1. Branch if accumulator does not contain a valid decimal (BCD) number. 

LD reg,A ;SAVE COPY OF ACCUMULATOR ADD A,O ;THEN DECIMAL ADJUST ACCUMULATOR DAA CMP reg ;DID DECIMAL ADJUST CHANGE A? JR NZ,DEST ;YES, A WAS NOT DECIMAL 

2. Decimal increment accumulator (add I to A in decimal). 

ADD A,l ;ADD 1 IN DECIMAL DAA 

3. Decimal decrement accumulator (subtract 1 from A in decimal). 

or 

SUB 1 ;SUBTRACT 1 IN DECIMAL DAA ADD A,99H ;SUBTRACT 1 BY ADDING 99 DAA 

The second alternative is compatible with the 8080 and 8085 processors, where DAA works properly only after addition instructions. 

###### Enable and Disable Interrupt Instructions
1. Enable interrupts but save previous value of interrupt flip-flop 2 (the interrupt status). 

LD A, I ;MOVE INTERRUPT FLIP-FLOP TO P/V FLAG PUSH AF ;SAVE OLD IFF2 IN STACK EI ;THEN ENABLE INTERRUPTS 

2. Disable interrupts but save previous value of interrupt flip-flop 2 (the interrupt status). 

LD A, I ;MOVE INTERRUPT FLIP-FLOP TO P/V FLAG PUSH AF ;SAVE OLD IFF2 IN STACK DI ;THEN DISABLE INTERRUPTS 

3. Restore interrupt status, assuming that it is currently saved in the Parity _I_ Overflow flag at the top of the stack. 

POP. AF ;OBTAIN PREVIOUS INTERRUPT STATUS JP PE,ENABLE ;WERE INTERRUPTS ENABLED ORIGINALLY?

---

<!-- page:138 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **125** 

DI ;NO, THEN DISABLE THEM NOW JR DONE ENABLE: EI ;YES, THEN ENABLE THEM NOW DONE: NOP 

After LD A,I or LD A,R, jp PE means "branch if interrupts are enabled,"while jp PO means "branch if interrupts are disabled." 

###### Translate Instructions
1. Translate the accumulator into the corresponding entry in a table starting at the address in register pair HL. 

LD E,A ;EXTEND OPERAND TO 16-BIT INDEX LD D,O ADD HL,DE ;USE OPERAND TO ACCESS TABLE LD A, (HU ;REPLACE OPERAND WITH TABLE ENTRY 

This procedure can be used to convert data from one code to another. 

2. Translate the accumulator into the corresponding 16-bit entry in a table starting at the address in register pair HL. Place the entry in HL. 

EX DE,HL ;MOVE STARTING ADDRESS TO DE LD L,A ;EXTEND OPERAND TO 16-BIT INDEX LD H,O ADD HL,HL ;DOUBLE INDEX FOR 2-BYTE ENTRIES ADD HL,DE ;CALCULATE INDEXED ADDRESS LD E, (HU ;OBTAIN ENTRY INC HL LD D, (HU EX DE,HL ;MOVE ENTRY TO HL 

Using ADD HL,HL to double the operand allows it to take on any 8-bit value (using ADD _A,A_ would limit us to values below 128). 

###### Miscellaneous Instructions
1. Allocate space on the stack; decrease the stack pointer to provide NUM empty locations at the top. 

LD HL,-NUM ;ADD NUM EMPTY BYTES TO TOP OF STACK ADD HL,SP LD SP,HL ;SP = SP - NUM 

An alternative is a series of DEC SP instructions. 

2. Deallocate space from the stack; increase the stack pointer to remove NUM temporary locations from the top.

---

<!-- page:139 -->
**126** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

LD HL,NUM ;DELETE NUM BYTES FROM STACK ADD HL.SP LD SP,HL ;SP = SP + NUM 

An alternative is a series of INC SP instructions. 

###### ADDITIONAL ADDRESSING MODES
. **Indirect** Addressing. Indirect addressing can be provided on the Z80 processor by loading the indirect address into register pair HL. Then addressing through HL provides the equivalent of true indirect addressing. This is a two-step process that generally requires HL, although BC or DE can be employed to load and store the accumulator. The index registers may also be used, although at the cost of extra execution time and memory. Note that indexed addressing with a 0 offset is simply a slow version of indirect addressing. 

_Examples_ 

1. Load the accumulator indirectly from the address in memory locations ADDR and ADDR+l. 

or 

LD HL,(ADDR) ;FETCH INDIRECT ADDRESS LD A. (HU ;FETCH DATA INDIRECTLY LD xy.(ADDR) ;FETCH INDIRECT ADDRESS LD A, (Xy+O) ;FETCH DATA INDIRECTLY 

2. Store the accumulator indirectly at the address in memory locations ADDR and ADDR+l. 

or 

LD HL,(ADDR) ;FETCH INDIRECT ADDRESS LD (HU,A ;STORE DATA INDIRECTLY LD xy,(ADDR) ;FETCH INDIRECT ADDRESS LD (xy+O),A ;STORE DATA INDIRECTLY 

3. Load the accumulator indirectly from the address in register pair HL (that is, from the address stored starting at the address in HL). 

LD E,(HL) ;FETCH INDIRECT ADDRESS INC HL LD D, (HU LD A, (DE) ;FETCH DATA INDIRECTLY

---

<!-- page:140 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **127** 

4. Load the accumulator indirectly from the address in an index register (that is, from the address stored starting at the address in an index register). 

LD L,(xy+O) ;FETCH INDIRECT ADDRESS LD H,(xy+l) LD A, (HU ;FETCH DATA INDIRECTLY 

5. Store the accumulator indirectly at the address in register pair HL (that is, at the address stored starting at the address in HL). 

LD E, (HU ;FETCH INDIRECT ADDRESS INC HL LD D, (HU LD (DE), A ;STORE DATA INDIRECTLY 

6. Store the accumulator indirectly at the address in an index register (that is, at the address stored starting at the address in an index register). 

LD L,(xy+O) ;FETCH INDIRECT ADDRESS LD H,(xy+l) LD (HU,A ;STORE DATA INDIRECTLY 

7. Jump indirectly to the address in memory locations ADDR and ADDR+ 1. 

or 

LD HL,(ADDR) ;FETCH INDIRECT ADDRESS JP (HL) ;AND TRANSFER CONTROL TO IT LD Xy, (ADDR) ;FETCH INDIRECT ADDRESS JP (Xy) ;AND TRANSFER CONTROL TO IT 

Indirection can be repeated indefinitely to provide multi-level indirect addressing. For example, the following routine uses the indirect address indirectly to load the accumulator: 

LD E, (HU ;FETCH FIRST INDIRECT ADDRESS INC HL LD D, (HU EX DE,HL LD E, (HU ;USE INDIRECT ADDRESS INDIRECTLY INC HL LD D, <HU LD A, (DE) ;FETCH DATA INDIRECTLY 

Indirect addresses should be stored in memory in the usual Z80 format~that is, with the less significant byte first (at the lower address). 

. Indexed Addressing. Indexed addressing can be provided by using ADD HL to add the base and the index. Obviously, the explicit addition requires extra execution time. The index registers are useful when the index is fixed (as in a data structure) or when HL is already occupied.

---

<!-- page:141 -->
**128** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

_Examples_ 

1. Load the accumulator from an indexed address obtained by adding the accumulator to a fixed base address. 

|LD|DE,BASE|;GETBASEADDRESS|
|---|---|---|
|LD|L,A|;EXTENDINDEXTO16 BITS|
|LD|H,O||
|ADD|
HL,DE|;CALCULATEINDEXEDADDRESS|
|LD|
A,(HL>|
;FETCHDATAFROMINDEXEDADDRESS|

2. Load the accumulator from an indexed address obtained by adding the accumulator to memory locations BASE and BASE+ 1. 

LD HL,(BASE) ;GET BASE ADDRESS LD E,A ;EXTEND INDEX TO 16 BITS LD D,O ADD HL,DE ;CALCULATE INDEXED ADDRESS LD A, (HL> ;FETCH DATA FROM INDEXED ADDRESS 

3. Load the accumulator from an indexed address obtained by adding memory locations INDEX and INDEX+ I to register pair HL. 

LD DE, <INDEX) ;GET INDEX FROM MEMORY ADD HL,DE ;CALCULATE INDEXED ADDRESS LD A, (HL> ;FETCH DATA FROM INDEXED ADDRESS 

4. Jump indexed to a jump instruction in a list. The index is in the accumulator and the base address of the list is in register pair HL. 

LD B,A ;MULTIPLY INDEX TIMES 3 ADD A,A ADD B,A LD C,A ;EXTEND INDEX TO 16 BITS LD B,O ADD HL,BC ;CALCULATE INDEXED ADDRESS JP (HL> ;AND TRANSFER CONTROL THERE 

The following is a typical list starting at address BASE: 

BASE: JP SUBO ;JUMP TO SUBROUTINE 0 JP SUB1 ;JUMP TO SUBROUTINE 1 JP SUB2 ;JUMP TO SUBROUTINE 2 

Since each JP instruction occupies three bytes, we must multiply the index by 3 before adding it to the base address. If the list is more than 256 bytes long, we can use the following procedure to multiply the index by 3: 

EX DE,HL ;SAVE BASE ADDRESS IN DE LD L,A ;EXTEND INDEX TO 16 BITS LD H,O LD B,L ;COPY INDEX INTO BC

---

<!-- page:142 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **129** 

LD C,H ADD HL,HL ;DOUBLE INDEX ADD HL,BC ;TRIPLE INDEX ADD HL,DE ;CALCULATE INDEXED ADDRESS ,JP (HU ;AND TRANSFER CONTROL THERE 

Autopreincrementing. In autopreincrementing, the address register is incremented automatically before it is used. Autopreincrementing can be provided on the Z80 by incrementing a register pair before using it as an address. 

_Examples_ 

Load the accumulator using autopreincrementing on register pair HL. 

INC HL ;AUTOPREINCREMENT HL LD A, (HU ;FETCH DATA 

Store the accumulator using autopreincrementing on register pair DE. 

INC DE ;AUTOPREINCREMENT DE LD (DE), A ;STORE DATA 

Load register pair DE starting at the address two larger than the contents of HL. 

INC HL ;AUTOPREINCREMENT HL BY 2 INC HL LD E, (HU ;FETCH LSB INC HL LD D, (HU ;FETCH MSB 

Autoincrementing by 2 is essential in handling arrays of addresses or 16-bit data items . 

. Store the accumulator using autopreincrementing on memory locations ADDR and ADDR+1. 

LD HL, (ADDR) ;AUTOPREINCREMENT INDIRECT ADDRESS INC HL LD (HU,A ;STORE DATA LD (ADDR),HL ;UPDATE INDIRECT ADDRESS 

Autopreincrementing can be combined with indirection. Here memory locations ADDR and ADDR + I could point to the last occupied location in a buffer . 

. Transfer control to the address stored starting at an address two larger than the contents of memory locations NXTPGM and NXTPGM+ 1. 

LD HL,(NXTPGM) ;GET POINTER INC HL ;AUTOPREINCREMENT POINTER INC HL LD (NXTPGM),HL ;UPDATE POINTER LD E, (HU ;FETCH STARTING ADDRESS INC HL

---

<!-- page:143 -->
**130** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

LD D, (HU EX DE,HL ;AND TRANSFER CONTROL TO IT ....IP (HU 

Here NXTPGM and NXTPGM + I point to the starting address of the routine that the processor has just executed. Initially, NXTPGM and NXTPGM + I would contain BASE-2, where BASE is the starting address of a table of routines. A typical table would be 

|BASE:|DW|ROUTO|;STARTINGADDRESSFORROUTINE0|
|---|---|---|---|
||DW|ROUT1|;STARTINGADDRESSFORROUTINE1|
||DW|ROUT2|;STARTINGADDRESSFORROUTINE2|
||DW|ROUT3|;STARTINGADDRESSFORROUTINE3|

Autopostincrementing. In autopostfncrementing, the address register is incremented after it is used. Autopostincrementing can be provided on the Z80 by incrementing a register pair after using it as an address. Note that the Z80 autopostincrements the stack pointer when it executes POP and RET. 

_Examples_ 

Load the accumulator using autopostincrementing on register pair HL. 

LD A, (HU ;FETCH DATA INC HL ;AUTOPOSTINCREMENT HL 

Store the accumulator using autopostincrementing on register pair DE. 

LD <DE),A ;STORE DATA INC DE ;AUTOPOSTINCREMENT DE Load register pair DE starting at the address in HL. Then increment HL by 2. LD E,(HL) ;FETCH LSB INC HL LD D,(HL) ;FETCH MSB INC HL 

Autoincrementing by 2 is essential in handling arrays of addresses or 16-bit data items. Note that postincrementing is generally simpler and more natural than preincrementing . 

. Store the accumulator using autopostincrementing on memory locations ADDR and ADDR+l. 

LD HL, (ADDR) ;FETCH INDIRECT ADDRESS LD (HL.l, A ;STORE DATA INC HL ;AUTOPOSTINCREMENT INDIRECT ADDRESS LD (ADDR), HL 

Autopostincrementing can be combined with indirection. Here memory locations ADDR and ADDR+ 1 could point to the next empty location in a buffer.

---

<!-- page:144 -->
CHAPTER 2 IMPLEMENTING ADDITIONAL INSTRUCTIONSANDADDRESSING MODES **131** 

• Transfer control to the address stored at the address in memory locations NXTPGM and NXTPGM+l. Then increment those locations by 2. 

|LD|HL,(NXTPGM)||
|---|---|---|
|LD
INC|E, (HU
HL|,FETCHSTARTINGADDRESS|
|LD|D,(HU||
|INC|HL|,COMPLETEAUTOPOSTINCREMENT|
|LD|(NXTPGM),HL||
|EX|
DE,HL|,TRANSFERCONTROLTOSTARTADDRESS|
|JP|(HU||

Here NXTPGM and NXTPGM+ 1 point to the starting address ofthe next routine the processor is to execute. Initially, NXTPGM and NXTPGM+ 1 would contain BASE, the starting address of a table of routines. A typical table would be 

|BASE:|DW|ROUTO|,STARTINGADDRESSFORROUTINE0|
|---|---|---|---|
||DW|ROUTt|,STARTINGADDRESSFORROUTINE1
|
||DW|ROUT2|,STARTINGADDRESSFORROUTINE2
|
||DW|ROUT3|,STARTINGADDRESSFORROUTINE3|

Autopredecrementing. In autopredecrementing, the address register is decremented automatically before it is used. Autopredecrementing can be provided on the Z80 processor by decrementing a register pair before using it as an address. Note that the processor autopredecrements the stack pointer when it executes PUSH and CALL. 

_Examples_ 

Load the accumulator using autopredecrementing on register pair HL. 

DEC HL ;AUTOPREDECREMENT HL LD A, (HL) ;FETCH DATA 

Store the accumulator using autopredecrementing on register pair DE. 

DEC DE ;AUTOPREDECREMENT DE LD (DE),A ,STORE DATA 

Load register pair DE starting at the address two smaller than the contents of HL. 

DEC HL ;FETCH MSB LD D, (HU DEC HL ,FETCH LSB LD E, (HU 

Autodecrementing by 2 is essential in handling arrays of addresses or 16-bit data items. Note that predecrementing is generally simpler and more natural than postdecrementing . 

. Store the accumulator using autopredecrementing on memory locations ADDR and ADDR+l.

---

<!-- page:145 -->
**132** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

LD HL. (ADDR) ,AUTOPREINCREMENT INDIRECT ADDRESS DEC HL LD (HU,A ;STORE DATA LD (ADDR),HL ;UPDATE INDIRECT ADDRESS 

Autodecrementing can be combined with indirection. Here memory locations ADDR and ADDR+ I could point to the last occupied location in a stack. 

. Transfer control to the address stored at an address two smaller than the contents of memory locations NXTPGM and NXTPGM+ 1. 

LD HL.(NXTPGM) ;FETCH STARTING ADDRESS DEC HL LD 0, (HU DEC HL LD E. (HU LD (NXTPGM),HL ;STORE AUTOPREDECREMENTED POINTER EX DE,HL ;TRANSFER CONTROL TO START ADDRESS JP (HU 

Here NXTPGM and NXTPGM+ 1 point to the starting address of the most recently executed routine in a list. Initially, NXTPGM and NXTPGM+ 1 would contain FINAL+2, where FINAL is the address of the last entry in a table of routines. A typical table would be 

||OW|ROUTO|;STARTINOADDRESSFORROUTINE0|
|---|---|---|---|
||OW|ROUT!|;STARTINOADDRESSFORROUTINE1|
|FINAL:|OW|ROUTL|;STARTINOADDRESSFORLASTROUTINE|

Here we work through the table backward. This approach is useful in evaluating mathematical formulas entered from a keyboard. If, for example, the computer must evaluate the expression 

Z = LN (A x SIN (B x EXP(C x V»~) 

it must work backward. That is, the order of operations is 

- Calculate C x Y 

- Calculate EXP (C x Y) 

- Calculate B x EXP(C x Y) 

- Calculate SIN (B x EXP(C x Y)) 

- Calculate A x SIN (B x EXP(C x Y)) 

- Calculate LN(A x SIN(B x EXP(C x Y))) . 

Working backward is convenient when the computer cannot start a task until it has received an entire line or command. It must then work back to the beginning.

---

<!-- page:146 -->
CHAPTER 2. IMPLEMENTING ADDITIONAL INSTI<UCTIONSAND ADDRESSING MODES **133** 

· Autopostdecrementing. In autopostdecrementing, the address register is decremented automatically after it is used. Autopostdecrementing can be implemented on the Z80 by decrementing a register pair after using it as an address. 

_Examples_ 

Load the accumulator using autopostdecrementing on register pair HL. 

LD A, (HU ;FETCH DATA DEC HL ; AUTOF'OSTDECREMENT HL 

Store the accumulator using autopostdecrementing on register pair DE. 

LD (DE), A ;STORE DATA DEC DE ;AUTOPOSTDECREMENT DE 

Load register pair DE starting at the address in HL. Afterward, decrement HL by 2. 

INC HL ; FETCH MSB LD D, (HU DEC HL ; FETCH LSB LD E, (HU DEC HL ; AUTOPOSTDECREMENT HL BY 2 DEC HL 

Autodecrementing by 2 is essential in handling arrays of addresses or 16-bit data items. 

· Store the accumulator using autopostdecrementing on memory locations ADDR and ADDR+1. 

LD HL,(ADDR) ;FETCH INDIRECT ADDRESS LD (HU,A ;STORE DATA DEC HL ;AUTOPOSTDECREMENT INDIRECT ADDRESS LD (ADDR.l,HL 

Autopostdecrementing can be combined with indirection. Here memory locations ADDR and ADDR+ I could point to the next empty location in a buffer. 

· Transfer control to the address stored at the address in memory locations NXTPGM and NXTPGM + 1. Then decrement those locations by 2. 

LD HL,(NXTPGM) ;FETCH POINTER INC HL ;FETCH STARTING ADDRESS LD D, (HU DEC HL LD E, (HU DEC HL ;AUTOPOSTDECREMENT POINTER DEC HL LD (NXTPGM),HL EX DE, HL ; ,JUMP TO START! NG ADDRESS ,JP (HU 

Here NXTPGM and NXTPGM+ I point to the starting address of the next routine

---

<!-- page:147 -->
**134** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

the processor is to execute. Initially, NXTPGM and NXTPGM+ 1 contain FINAL, the address of the last entry in a table of routines. A typical table would be 

||DW|ROUTO|;STARTINGADDRESSOFROUTINE0|
|---|---|---|---|
||DW|ROUT!|;STARTINGADDRESSOFROUTINE!|
|FINAL:|DW|ROUTL|;STARTINGADDRESSOFLASTROUTINE|

Here the computer works through the table backward. This approach is useful in interpreting commands entered in the normalleft-to-right manner from a keyboard. For example, assume that the operator of a process controller enters the command SETTEMP(POSITION 2)= MEAN(TEMP(POSITION 1), TEMP(POSITION 3)). The controller program must execute the command working right-to-Ieft and starting from inside the inner parentheses as follows: 

1. Determine the index corresponding to POSITION 1. 

2. Obtain TEMP(POSITION 1) from a table of temperature readings. 

3. Determine the index corresponding to POSITION 3. 

4. Obtain TEMP(POSITION 3) from a table of temperature readings. 

5. Evaluate MEAN(TEMP(POSITION 1), TEMP(POSITION 3)) by executing the MEAN program with the two entries as data. 

6. Determine the index corresponding to POSITION 2. 

7. Execute the SET function, which presumably involves setting controls and parameters to achieve the desired value of TEMP (POSITION 2). 

The operator enters the command working left to right and from outer parentheses to inner parentheses. The computer, on the other hand, must execute it inside out (starting from the inner parentheses) and right to left. Autodecrementing is obviously a handy way to implement this reversal. 

. Indirect preindexed addressing (preindexing). In preindexing, the processor must first calculate an indexed address and then use that address indirectly. Since the indexed table must consist of 2-byte indirect addresses, the indexing must involve a multiplication by 2. 

_Examples_ 

. Load the accumulator using preindexing. The base address is in an index register and the index is a constant INDEX. 

|LD|L,(xy+2lonNDEX)|OBTAINLSBOFADDRESS
|
|---|---|---|
|LD|
H,(xy+2*INDEX+!)|OBTAINMSBOFADDRESS|
|LD|
A,(HU|OBTAINDATAINDIRECTLY|

---

<!-- page:148 -->
CHAPTER 2: IMPLEMENTING ADDITIONAL INSTRUCTIONS AND ADDRESSING MODES **135** 

Because of the limitations of Z80 indexing, this approach works only when INDEX is a constant. 

. Load the accumulator using preindexing. The base address is in register pair HL and the index is in the accumulator. 

|ADD|ArA|,DOUBLEINDEXFOR2-BYTEENTRIES|
|---|---|---|
|LD|ErA
|,EXTENDINDEXTO16 BITS|
|LD|DrO||
|ADD
|HLrDE
|,CALCULATEINDEXEDADDRESS|
|LD
|Er(HU|,OBTAININDIRECTADDRESS|
|INC|HL
||
|LD
|Dr(HU
||
|LD|Ar(DE)|,OBTAINDATAINDIRECTLY|

Store the accumulator using pre indexing. The base address is in memory locations ADDR and ADDR+ I and the index is a constant INDEX. 

|LD|XYr(ADDR)|,OBTAINBASEADDRESS|
|---|---|---|
|LD|
Lr (xy+2*INDEX)
|,OBTAININDIRECTADDRESS|
|LD|Hr (xy+2*INDEX+l)||
|LD|(HL)rA|,STOREDATAINDIRECTLY|

Store the accumulator using preindexing. The base address is in memory locations ADDR and ADDR+l and the index is in memory location INDEX. 

LD HLr(ADDR) ,FETCH BASE ADDRESS LD BrA ,SAVE DATA LD Ar <INDEX) ,FETCH INDEX ADD ArA ;DOUBLE INDEX FOR 2-BYTE ENTRIES LD ErA ,EXTEND INDEX TO 16 BITS LD DrO ADD HLrDE ,CALCULATE INDEXED ADDRESS LD Er (HU ;OBTAIN INDIRECT ADDRESS INC HL LD Dr (HU EX DErHL ,STORE DATA INDIRECTLY LD (HUrB 

Transfer control (jump) to the address obtained indirectly from the table starting at address JTAB. The index is in the accumulator. 

ADD ArA ,DOUBLE INDEX FOR 2-BYTE ENTRIES LD ErA ,EXTEND INDEX TO 16 BITS LD DrO LD HLrJTAB ,OET BASE ADDRESS ADD HLrDE ,CALCULATE INDEXED ADDRESS LD Er (HU ,OBTAIN INDIRECT ADDRESS INC HL LD Dr (HU EX DErHL ,JUMP TO INDIRECT ADDRESS JP (HU

---

<!-- page:149 -->
**136** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

The table starting at address JTAB would appear as follows: 

|JTAB:|DW|ROUTO
;STARTING|ADDRESSOFROUTINE0|
|---|---|---|---|
||DW|ROUT1
 
;STARTING|ADDRESSOFROUTINE1|
||DW|ROUT2
 
;STARTING|ADDRESSOFROUTINE2|

Indirect postindexed addressing (postindexing). In postindexing, the processor must first obtain an indirect address and then apply indexing with that address as the base. Thus the indirect address tells the processor where the table or array starts. 

_Examples_ 

. Load a register using postindexing. The base address is in memory locations ADDR and ADDR+ I and the index is a constant OFFSET. 

LD xy,(ADDR) ;OBTAIN BASE ADDRESS INDIRECTLY LD reg, (xy+OFFSET);OBTAIN DATA 

This approach is useful when AD DR and ADDR+ I contain the base address of a data structure and OFFSET is the fixed distance from the base address to a particular data item. 

. Load the accumulator using postindexing. The base address is in memory locations ADDR and ADDR+I and the index is in the accumulator. 

|LD|HL,(ADDR)|;OBTAINBASEADDRESSINDIRECTLY|
|---|---|---|
|LD|E,A|;EXTENDINDEXTO16BITS|
|LD|D,O||
|ADD|HL,DE|;CALCULATEINDEXEDADDRESS|
|LD|A,(HU|;OBTAINDATA|

Store a register using postindexing. The base address is in memory locations ADDR and ADDR+I and the index is a constant OFFSET. 

LD xy,(ADDR) ;OBTAIN BASE ADDRESS INDIRECTLY LD (xy+OFFSET),reg;STORE DATA POSTINDEXED 

Store the accumulator using postindexing. The base address is in memory locations ADDR and ADDR+ I and the index is in memory location INDEX. 

|LD
|HL,(ADDR)
|;OBTAINBASEADDRESSINDIRECTLY
|
|---|---|---|
|LD
|B,A
|;SAVEDATA
|
|LD|A,(INDEX)|;OBTAININDEX|
|LD
|E,A|;EXTENDINDEXTO16BITS|
|LD
|D,O
||
|ADD
|HL,DE|;CALCULATEINDEXEDADDRESS
|
|LD|(HU,B|;STOREDATA|

By changing the contents of memory locations AD DR and ADDR + I, we can make this routine operate on many different arrays.

---

<!-- page:150 -->
CHAPTER 2. IMPLEMENTING ADDITIONAL INSTRUCTIONSANDADDRESSING MODES **137** 

. Transfer control Uump) to the address 0 btained by indexing from the base address in memory locations ADDR and ADDR+ 1. The index is a constant OFFSET 

|LD|xy.(ADDR)|;OBTAI N|BASEADDRESSINDIRECTLY|
|---|---|---|---|
|LD|L.(xy+OFFSET)|;OBTAIN|LSBOFDESTINATION|
|LD|
H.(xy+OFFSET+l);|OBTAIN|MSBOFDESTINATION|
|**.** ..IP|
(HU|
;JUMPTO|DESTINATION|

This procedure is useful when a data structure contains the starting address of a routine at a fixed offset. The routine could, for example, be a driver for an I/O control block, an error routine for a mathematical function, or a control equation for a process loop . 

. Transfer control Uump) to the address obtained by indexing from the base address in memory locations ADDR and ADDR+ 1. The index is in the accumulator. 

|LD|B.A|;TRIPLEINDEXFOR3-BYTEENTRIES|
|---|---|---|
|ADD|A.A||
|ADD|A.B||
|LD|E.A|;EXTENDINDEXTO16 BITS|
|LD|D.O||
|LD|HL.(ADDR)|;OBTAINBASEADDRESSINDIRECTLY|
|ADD
|HL.DE|;CALCULATEINDEXEDADDRESS|
|",IP|(HU|;ANDTRANSFERCONTROLTOIT|

The table contains 3-byte JP instructions; a typical example is 

|BASE:|JP
|ROUTO|;",lUMPTOROUTINE0|
|---|---|---|---|
||",IP
|ROUT1|;JUMPTOROUTINE1|
||",IP|ROUT2|;'-'LIMPTOROUTINE2|

The address BASE must be placed in memory locations ADDR and ADDR+ 1. 

###### REFERENCES
1. Fisher, W.P., "Microprocessor Assembly Language Draft Standard," _IEEE Computer,_ December 1979, pp. 96-lO9. (See also Distler, R.J. and M.A. Shaver, "Trial Implementation Reveals Errors in IEEE Standard," _IEEE Computer,_ July 1982, pp.76-77.) 

2. Osborne, A., _An Introduction to Microcomputers. Volume_ 1: _Basic Concepts._ 2nd ed. Berkeley, Calif.: Osborne/McGraw-Hill, 1980. 

3. Leventhal, L.A., _8080A/8085 Assembly Language Programming._ Berkeley, Calif.: Osborne/McGraw-Hill, 1978. 

4. Fischer, op. cit.

---

<!-- page:151 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:152 -->
##### Chopter3 **Common Programming Errors** 

This chapter describes common errors in Z80 assembly language programs. The final section describes common errors in input/ output drivers and interrupt service routines. Our aims here are the following: 

- To warn programmers of potential trouble spots and sources of confusion. 

- To describe likely causes of programming errors. 

- To emphasize the techniques and warnings presented in Chapters I and 2. 

- To inform maintenance programmers of likely places to look for errors and misinterpretations. 

- To provide the beginner with a starting point in the difficult process of locating and correcting errors. 

Of course, no list of errors can be complete. Only the most common errors are emphasized - not the infrequent or subtle errors that frustrate even the experienced programmer. However, most errors are remarkably obvious once uncovered, and this discussion should help in debugging most programs. 

###### CATEGORIZATION OF PROGRAMMING ERRORS
Common Z80 programming errors can be divided into the following categories: . Reversing the order of operands or parts of operands. Typical errors include reversing source and destination in load instructions, inverting the format in which 16-bit quantities are stored, and inverting the direction of subtractions or comparisons. 

**139**

---

<!-- page:153 -->
**140** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

· Using the flags improperly. Typical errors include using the wrong flag (such as Sign instead of Carry), branching after instructions that do not affect a particular flag, inverting branch conditions (particularly those involving the Zero flag), branching incorrectly in equality cases, and changing a flag accidentally before branching. 

· Confusing registers and register pairs. A typical error is operating on a register instead of on a register pair. 

• Confusing addresses and data. The most common error is omitting the parentheses around an address and hence accidentally using immediate addressing instead of direct addressing. Another error is confusing registers or register pairs with the memory locations addressed via register pairs. 

• Using the wrong formats. Typical errors include using BCD (decimal) instead of binary, or vice versa, and using binary or hexadecimal instead of ASCII. 

· Handling arrays incorrectly. The usual problem is going outside the array's boundaries. 

· Ignoring implicit effects. Typical errors include using the accumulator, a register pair, the stack pointer, flags, or memory locations without considering the effects of intervening instructions. Most errors arise from instructions that have unexpected, implicit, or indirect effects. 

· Failing to provide proper initial conditions for routines or for the microcomputer as a whole. Most routines require the initialization of counters, indirect addresses, base addresses, registers, flags, and temporary storage locations. The microcomputer as a whole requires the initialization ofthe interrupt system and all global RAM addresses. (Note particularly indirect addresses and counters.) 

· Organizing the program incorrectly. Typical errors include skipping or repeating initialization routines, failing to update counters or address registers, and forgetting to save intermediate or final results. 

A common source of errors that is beyond the scope of this discussion is conflict between user programs and systems programs. A simple example of conflict is for a user program to save data in memory locations that a systems program also uses. The user program's data thus changes mysteriously whenever the systems program is executed. 

More complex sources of conflict include the interrupt system, input/ output ports, the stack, and the flags. After all, systems programs must employ the same resources as user programs. Systems programs generally attempt to save and restore the user's environment, but they often have subtle or unexpected effects. Making an operating system transparent to the user is a pro blem comparable to devising a set of regulations, laws, or tax codes that have no loopholes or side effects.

---

<!-- page:154 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **141** 

###### REVERSING THE ORDER OF OPERANDS
The following instructions and conventions are the most common sources of errors: 

· The LD D,S instruction moves the contents of S to D. Reversing the source and the destination in LD instructions is probably the single most common error in Z80 assembly language programs. The best way to avoid this problem is to use the operator notation described by Duncan.<sup>l</sup> 

· 16-bit addresses and data items are assumed to be stored with their less significant bytes first (that is, at the lower address). This convention becomes particularly confusing in instructions that load or store register pairs or use the stack. 

· The CP instruction subtracts its operand from the accumulator, not the other way around. Thus, CP sets the flags as if the processor had calculated (A) - OPER, where OPER is the operand specified in the instruction. 

_Examples_ 

**1. LD** A,B 

This instruction loads the accumulator from register B. Since it does not change B, the instruction acts like "copy B into A." 

###### 2. **LD** (HL),A 

This instruction stores the accumulator at the memory address in register pair HL. Since it does not change the accumulator, the instruction acts like "copy A into memory addressed by HL." 

###### 3. **LD** (2040H),A 

The address 204016 occupies the two bytes of program memory immediately following the operation code; 4016 comes first and 2016 last. This order is particularly important to remember when entering or changing an address at the object code level during debugging. 

###### 4. PUSHHL 

This instruction stores register pair HL in memory at the addresses immediately below the initial contents of the stack pointer (that is, at addresses S-l and S-2 if S is the initial contents of the stack pointer). Register H is stored at address S-l and L at S-2 in the usual upside-down format. 

###### 5. **LD** HL,(2050H) 

This instruction loads register L from memory address 205016 and H from 205116.

---

<!-- page:155 -->
**142** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

6. **LD (3600H),HL** 

This instruction stores register L at memory address 360016 and H at address 360116. 

###### 7. **CPB** 

This instruction sets the flags as if register B had been subtracted from the accumulator. 

###### 8. CP25H
This instruction sets the flags as if the number 2516 had been subtracted from the accumulator. 

###### USING THE FLAGS INCORRECTLY
Z80 instructions have widely varying effects on the flags. There are few general rules, and even instructions with similar meanings may work differently. Cases that require special' caution are 

· Data transfer instructions such as LD and EX (except EX AF, AF') do not affect any flags. You may need an otherwise superfluous arithmetic or logical instruction (such as AND A, DEC, INC, or OR A) to set the flags. 

· The Carry flag acts as a borrow after CP, SBC, or SUB instructions; that is, the Carry is set if the 8-bit unsigned subtraction requires a borrow. If, however, you implement subtraction by adding the two's or ten's complement of the subtrahend, the Carry is an inverted borrow; that is, the Carry is cleared if the 8-bit unsigned subtraction requires a borrow and set if it does not. 

• After a comparison (CP), the Zero flag indicates whether the operands are equal; it is set if they are equal and cleared if they are not. There is an obvious source of confusion here - JZ means "j urn p if the result is 0, " that is, "jump ifthe Zero flag is 1. " JNZ, of course, has the opposite meaning. 

· When comparing unsigned numbers, the Carry flag indicates which number is larger. CP sets Carry if the accumulator is less than the other operand and clears it if the accumulator is greater than or equal to the other operand. Note that the Carry is cleared if the operands are equal. If this division of cases ("greater than or equal" and "less than'') is not what you want (that is, you wantthe division to be "greater than" and "less than or equal''), you can reverse the subtraction, subtract 1 from the accumulator, or add 1 to the other operand. 

· In comparing signed numbers, the Sign flag indicates which operand is larger unless two's complement overflow occurs (see Chapter 1). CP sets the Sign flag ifthe accumulator is less than the other operand and clears it if the accumulator is greater

---

<!-- page:156 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **143** 

than or equal to the other operand. Note that comparing equal operands clears the Sign flag. As with the unsigned numbers, you can handle the equality case in the opposite way by adjusting either operand or by reversing the subtraction. If overflow occurs (signified by the setting of the Parity / Overflow flag), the sense ofthe Sign flag is inverted. 

· All logical instructions except CPL clear the Carry flag. AND A or OR A is, in fact, a quick, simple way to clear Carry without affecting any registers. CPL affects no flags at all (XOR OFFH is an equivalent instruction that affects the flags). 

· The common way to execute code only if a condition is true is to branch around it if the condition is false. For example, to increment register B if Carry is I, use the sequence 

The branch occurs if Carry is O. 

· Many 16-bit arithmetic instructions have little effect on the flags. INC and DEC do not affect any flags when applied to register pairs or index registers; ADD HL and ADD xy affect only the Carry flag. The limited effects on the flags show that these instructions are intended for address arithmetic, not for the processing of 16-bit data. Note, however, that ADC HL and SBC HL affect all the flags and can be used for ordinary processing of 16-bit data. 

· INC and DEC do not affect the Carry flag. This allows them to be used for counting in loops that perform multiple byte arithmetic. (The Carry is needed to transfer carries or borrows between bytes.) The 8-bit versions of INC and DBC do, however, affect the Zero and Sign flags, and you can use those effects to determine whether a carry or borrow occurred. 

· The special instructions RLCA, RLA, RRCA, and RRA affect only the Carry flag. 

· Special-purpose arithmetic and logical instructions such as ADD A,A (logical left shift accumulator), ADC A,A (rotate left accumulator), SUB A (clear accumulator), and AND A or OR A (test accumulator) affect all the flags. 

· PUSH and POP instructions do not affect the flags, except for POP AF which changes all the flags. Remember, AF consists of the accumulator (MSB) and the flags (LSB). 

_Examples_ 

1. The sequence 

LD A, (2040H) JR Z,DONE

---

<!-- page:157 -->
**144** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

has unpredictable results, since LD does not affect the flags. To produce a jump if memory location 204016 contains 0, use 

LD A.(2040H) AND A JTEST ACCUMULATOR JR Z.DONE 

OR A may be used instead of AND A. 

2. The sequence 

LD A.E .JP p. DEST 

has unpredictable results, since LD does not affect the flags. Either of the following sequences forces a jump if register E is positive: 

LD A.E AND A .JP P.DEST 

or 

SUB A OR E JP P.DEST 

3. The instruction CP 25H sets the Carry flag as follows: 

• Carry = I if the contents of A are between 00 and 2416. 

- . Carry = 0 if the contents of A are between 2516 and FF 16. 

The Carry flag is set if A contains an unsigned number less than the other operand and is cleared if A contains an unsigned number greater than or equal to the other operand. 

If you want to set Carry if the accumulator contains 2516, use CP 26H instead ofCP 25H. That is, we have 

CP 25H JR C.LESS JBRANCH IF (A) LESS THAN 25 

or 

CP 26H JR C.LESSEQ JBRANCH IF (A) 25 OR LESS 

4. the sequence 

RLA JP P.DONE 

has unpredictable results, since RLA does not affect the Sign flag. The correct sequence (producing a circular shift that affects the flags) is 

ADC A.A ;SHIFT CIRCULAR. SETTING FLAGS .JP P. DONE

---

<!-- page:158 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **145** 

Of course, you can also use the somewhat slower 

RLA RLA JR C,DONE 

This approach allows a relative branch. 

5. The sequence 

INC B JR C,OVRFLW 

has unpredictable results, since INC does not affect the Carry flag. The correct sequence is 

INC B JR Z,OVRFLW 

since INC does affect the Zero flag when it is applied to an 8-bit operand. 

6. The sequence 

DEC B JR C,OVRFLW 

has unpredictable results, since DEC does not affect the Carry flag. If B cannot contain a number larger than 8016 (unsigned), you can use 

DEC B JP M,OVRFLW 

since DEC does affect the Sign flag (when applied to an 8-bit operand). Note, however, that you will get an erroneous branch if B initially contains 8116. 

A longer but more general sequence is 

Note that register B will contain 0 (not FF16) if the program branches to address OVRFLW. 

7. The sequence 

DEC BC JR NZ,LOOP 

has unpredictable results, since DEC does not affect any flags when it is applied to a 16-bit operand. The correct sequence for decrementing and testing a 16-bit counter in register pair BC is 

DEC BC LD A,C ,CHECK IF BC HAS ANY 1 BITS OR B JR NZ,LOOP ,BC CANNOT BE ZERO IF ANY BITS ARE 1

---

<!-- page:159 -->
**146** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

This sequence affects the accumulator and all the flags, including Carry (which OR clears). 

8. AND A or OR A clears Carry without affecting any registers. To clear Carry without affecting the other flags, use the sequence 

SCF :FIRST SET THE CARRY FLAG CCF :THEN CLEAR IT BY COMPLEMENTING 

9. SUB A or XOR A clears the accumulator, the Carry flag, and the Sign flag (and sets the Zero flag). To clear the accumulator without affecting the flags, use LD A,O. 

10. The sequence 

ADD HL,DE JR Z,BNDRY 

has unpredictable results, since ADD HL does not affect the Zero flag. To force a branch if the sum is 0, you must test HL explicitly as follows: 

ADD HL,DE LD A,H :TEST HAND L FOR ZERO OR L JR Z,BNDRY 

An alternative is 

AND A :CLEAR CARRY ADC HL,DE JR Z,BNDRY 

Unlike ADD HL, ADC HL affects the Zero flag. 

###### CONFUSING REGISTERS AND REGISTER PAIRS
The rules to remember are 

· ADC, ADD, DEC, INC, LD, and SBC can be applied to either 8-bit operands or 16-bit register pairs. ADD, DEC, INC, and LD can also be applied to index registers. 

AND, OR, SUB, and XOR can only be applied to 8-bit operands. 

· EX, POP, and PUSH can only be applied to register pairs or index registers. 

- (rp) refers to the byte of memory located at the address in the register pair. It does 

- not refer to either half of the register pair itself. 

One common error is that of referring to H or L instead of (HL). The use of register pairs to hold addresses means that certain transfers are uncommon. For example, LD

---

<!-- page:160 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **147** 

L,(HL) would load register L from the address in HL; HL would then contain one byte of an address (in H) and one byte of data (in L). While this is legal, it is seldom useful. 

_Examples_ 

###### 1. LD A,H 

This instruction moves register H to the accumulator. lt does not change register H or any memory location. 

###### 2. LD A,(BC) 

This instruction loads the accumulator from the memory address in register pair BC. lt does not affect either register B or register C. 

3. LD H,O 

This instruction places 0 in register H. It does not affect memory. 

###### 4. LD(HL),A 

This instruction stores the accumulator in the memory location addressed by register pair HL. It does not affect either H or L. A sequence that loads HL with an address indirectly is 

|LD|E. (HU|;GETLSBOFINDIRECTADDRESS|
|---|---|---|
|INC|
HL||
|LD|D.(HU|;GETMSBOFINDIRECTADDRESS|
|EX|DE.HL|;PUTINDIRECTADDRESSINHL|

We may limit ourselves to a single temporary register (the accumulator) by loading the more significant byte directly into H as follows: 

|LD|A.(HU|;GETLSBOFINDIRECTADDRESS|
|---|---|---|
|INC|
HL||
|LD|H.(HU|;GETMSBOFINDIRECTADDRESS|
|LD|
L.A|;MOVELSBOFADDRESSTOL|

This takes the same number of clock cycles as the previous sequence, but uses A instead of DE for temporary storage. 

###### 5. LD HL,2050H 

This instruction loads 205016 into register pair HL (2016 into Hand 5016 into L). 

###### 6. ADD A,(HL) 

This instruction adds the memory byte addressed via register pair HL to the accumulator. It does not affect either H or L.

---

<!-- page:161 -->
**148** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### 7. ADDHL,HL 

This instruction adds register pair HL to itself, thus shifting HL left 1 bit logically. This instruction does not affect the accumulator or access data from memory. 

###### CONFUSING ADDRESSES AND DATA
The rules to remember are 

· LD requires an address when you want to move data to or from memory. That address must be placed in parentheses. 

· The standard assembler treats all operands as data unless they are enclosed in parentheses. Thus, if you omit the parentheses around an address, the assembler will treat it as a data item. 

• DJNZ, JP, JR, and CALL always require addresses. 

There is some confusion with addressing terminology in jump instructions. These instructions essentially treat their operands as if one level of indirection had been removed. For example, we say that JP 2040H uses direct addressing, yet we do not place the address in parentheses. Furthermore, JP 2040H loads 204016 into the program counter, much as LD HL,2040H loads 204016 into register pair HL. LD HL,(2040H) loads the contents of memory locations 204016 and 204116 into register pair HL. Note also that JP (HL) loads HL into the program counter; it does not use HL indirectly or access the memory at all. 

_Examples_ 

1. LD A,40H loads the number 4016 into the accumulator. LD A,(40H) loads the contents of memory location 004016 into the accumulator. 

2. LD HL,OCOOH loads OC0016 into register pair HL (OCI6 into Hand 0016 into L). LD HL,(OCOOH) loads the contents of memory locations OC0016 and OCOl16 into register pair HL (the contents of OCOO16 into L and the contents of OCOl16 into H). 

3. JP (xy) transfers control to the address in an index register. No indexing is performed, nor is the address used to access memory. 

Confusing addresses and their contents is a common error in handling data structures. For example, the queue of tasks to be executed by a piece of test equipment might consist of a block of information for each task. That block might contain 

- Starting address of the test routine 

Number of seconds for which the test is to run

---

<!-- page:162 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **149** 

Address in which the result is to be saved 

Upper and lower thresholds against which the result is to be compared 

Base address of the next block in the queue. 

Thus, the block contains data, direct addresses, and indirect addresses. Typical errors that a programmer could make are 

· Transferring control to the memory locations containing the starting address of the test routine, rather than to the actual starting address. 

Storing the result in the block rather than in the address specified in the block. 

Using a threshold as an address rather than as data. 

Assuming that the next block starts in the current block, rather than at the base address given in the current block. 

Jump tables are another common source of errors. The following are alternative implementations: 

· Form a table of jump instructions and transfer control to the correct element (for example, to the third jump instruction). 

· Form a table of destination addresses and transfer control to the contents of the correct element (for example, to the address in the third element). 

You will surely have problems if the processor uses jump instructions as addresses or VIce versa. 

###### FORMAT ERRORS
The rules you should remember for the standard Z80 assembler are 

· An H at the end of a number indicates hexadecimal and a B indicates binary. 

- The default mode for numbers is decimal; that is, the assembler assumes all 

- numbers to be decimal unless they are specifically marked otherwise. 

· All operands are treated as data unless they are enclosed in parentheses. Operands enclosed in parentheses are assumed to be memory addresses. 

· A hexadecimal number that starts with a letter digit (A, B, C, D, E, or F) must be preceded by 0 (for example, OCFH instead of CFH) for the assembler to interpret it correctly. Of course, the leading 0 does not affect the value of the number. 

· All arithmetic and logical operations are binary, except DAA, which corrects the result of an 8-bit binary addition or subtraction to the proper BCD value.

---

<!-- page:163 -->
**150** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

You should beware of the following common errors: 

• Omitting the H from a hexadecimal operand. The assembler will assume it to be decimal if it contains no letter digits and to be a name if it starts with a letter. The assembler will indicate an error only if it cannot interpret the operand as either a decimal number or a name. 

· Omitting the B from a binary operand. The assembler will assume it to be decimal. 

· Confusing decimal (BCD) representations with binary representations. Remember, ten is not an integral power of two, so the binary and BCD representations are not the same beyond nine. BCD constants must be designated as hexadecimal numbers, not as decimal numbers. 

· Confusing binary or decimal representations with ASCII representations. An ASCII input device produces ASCII characters and an ASCII output device responds to ASCII characters. 

###### _Examples_ 

1. LD A,(2000) 

This instruction loads the accumulator from memory address 200010 (070016), not address 200016. The assembler will not produce an error message, since 2000 is a valid decimal number. 

###### 2. AND 00000011 

This instruction logically ANDs the accumulator with the decimal number 11 (10112), not with the binary number 11 (310). The assembler will not produce an error message, since 00000011 is a valid decimal number despite its unusual form. 

###### 3. ADD A,40 

This instruction adds the number 4010 to the accumulator. Note that 4010 is not the same as BCD 40, which is 4016; 4010 = 2816. The assembler will not produce an error message, since 40 is a valid decimal number. 

###### 4. LD A,3 

This instruction loads the accumulator with the number 3. If this value is now sent to an ASCII output device, the device will respond as if it had received the character ETX (0316), not the character 3 (3316). The correct version is 

LD ;OET AN ASCII 3

---

<!-- page:164 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **151** 

If memory location 204016 contains a single digit, the sequence 

LD A, (2040H) OUT c.DEVCE), A 

will not print that digit on an ASCII output device. The correct sequence is LD A, (2040H) ;GET DECIMAL DIGIT ADD A, ~O·' ; AD,JUST TO ASCI I OUT <DEVCE), A 

If input port INDEV contains a single ASCII decimal digit, the sequence IN A, <INDEV) LD (2040H),A 

will not store the actual digit in memory location 204016. Instead, it will store the ASCII version, which is the actual digit plus 3016. The correct sequence is 

IN A, <INDEV.I ;GET ASCII DIGIT SUB ·'0' ;AD,JUST TO DECIMAL LD (2040H.I, A 

Performing decimal arithmetic on the Z80 is awkward, since a DAA instruction is required after each 8-bit addition or subtraction. Chapter 6 contains programs for decimal arithmetic operations. Since DAA does not work properly after DEC or INC, the following sequences are necessary to perform decimal increment and decrement by 1: 

Add 1 to the accumulator in decimal. 

ADD A,1 DAA 

Subtract 1 from the accumulator in decimal. SUB 1 DAA or ADD A,99H DAA 

In the second alternative, Carry is an inverted borrow. 

###### HANDLING ARRAYS INCORRECTLY
The most common problems here are executing an extra iteration or stopping one short. Remember, memory locations BASE through BASE+ N contain N+ 1 bytes, not N bytes. It is easy to forget the last entry or drop the first one. On the other hand, if you have N entries, they will occupy memory locations BASE through BASE+ N-l; now it is easy to find yourself working beyond the end of the array.

---

<!-- page:165 -->
**152** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### IMPLICIT EFFECTS
Some implicit effects you should remember are 

· The clearing of Carry by all logical operations except CPL. 

· The moving of the interrupt flip-flop IFF2 to the Parity / Overflow flag by LD A,I and LD A,R. 

· The use of the data at the address in HL by the digit rotations RRD and RLD. 

· The use of the memory address one larger than the specified one by LD rp,(ADDR), LD (ADDR),rp, LD xy,(ADDR), and LD (ADDR),xy. 

· The changing of the stack pointer by POP, PUSH, CALL, RET, RET!, RETN, and RST. 

The saving of the return address in the stack by CALL and RST. 

The decrementing of register B by DJNZ. 

The implicit effects on BC, DE, and HL of the block compare, input, move, and output instructions. 

· The use of the Parity / Overflow flag by LDD, LDI, CPD, CPDR, CPI, and CPIR to indicate whether the counter in BC has been decremented to O. 

_Examples_ 

###### 1. AND **OOOOllllB** 

This instruction clears the Carry, as well as performing a logical operation. 

###### 2. **LD** A,I 

This instruction not only loads the accumulator, but also moves the interrupt flip-flop IFF2 to the Parity/Overflow flag. The interrupt status can then be saved before the computer executes a routine that must run with interrupts disabled. 

###### 3. **RRD** 

This instruction performs a 4-bit (digit) circular shift right involving the accumulator and the memory location addressed by HL. The results are 

· The 4 least significant bits of A go into the 4 most significant bits of the memory location. 

· The 4 most significant bits of the memory location go into its 4 least significant bits.

---

<!-- page:166 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **153** 

The 4 least significant bits of the memory location go into the 4 least significant bits of A. 

The result is thus a 4-bit right rotation ofthe 12-bit number made up of the 4 LSBs of the accumulator and the memory byte. 

###### 4. LD HL,(16EFH) 

This instruction loads register L from memory location 16EF 16 and H from memory location 16F016. Note the implicit use of address 16F016. 

###### 5. POPHL 

This instruction not only loads register pair HL from memory, but also increments the stack pointer by 2. 

###### 6. CALLSUBR 

This instruction not only transfers control to address SUBR, but it also saves the address of the next sequential instruction in the stack. Furthermore, CALL decrements the stack pointer by 2. 

###### 7. DJNZ LOOP 

This instruction decrements register B and branches to address LOOP if the result is not O. Note that register B is implied as the counter. 

###### 8. LDD 

This instruction moves data from the address in HL to the address in DE. It also decrements BC, DE, and HL by 1. The Parity/Overflow flag _(not_ the Zero flag) is cleared _(not_ set) if BC is decremented to 0; the Parity/Overflow flag is set otherwise. 

###### 9. CPIR 

This instruction compares the accumulator with the memory byte at the address in HL. After the comparison, it increments HL by 1 and decrements BC by 1. It repeats these operations until it decrements BC to 0 (indicated by the Parity/Overflow flag being cleared) or until the comparison sets the Zero flag. Note that CPIR updates BC and HL before it tests for an exit condition. 

###### 10. OUTI 

This instruction transfers data from the memory address in HL to the output port in C. It then decrements B (not BC) by 1 and increments HL by 1. OUTI sets the Zero flag to 1 if it decrements BC to 0; it clears the Zero flag otherwise.

---

<!-- page:167 -->
**154** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### INITIALIZATION ERRORS
Initialization routines must perform the following tasks, either for the microcomputer system as a whole or for particular routines: 

· Load all RAM locations with initial values. This includes indirect addresses and other temporary storage. You cannot assume that a memory location contains 0 just because you have not used it. 

· Load all registers and flags with initial values. Reset initializes the interrupt system by disabling regular interrupts and selecting Mode O. The startup program for an interrupt-driven system must set the interrupt mode (if it is not 0), initialize the stack pointer, and load the interrupt vector register (in Mode 2). 

· Initialize all counters and indirect addresses. Pay particular attention to register pairs that are used as address registers; you must initialize them before using instructions that refer to them indirectly. 

###### ORGANIZING THE PROGRAM INCORRECTLY
The following problems are the most common: 

· Accidentally reinitializing a register, register pair, flag, memory location, counter, or indirect address. Be sure that your branches do not result in the repetition of initialization instructions. 

· Failing to update a counter, index register, address register, or indirect address. A problem here may be a path that branches around the updating instructions or changes values before executing those instructions. 

· Forgetting to save results. It is remarkably easy to calculate a result and then load something else into the accumulator. Identifying this kind of error is frustrating and time-consuming, since all the instructions that calculate the result work properly and yet the result itself is being lost. For example, a branch may transfer control to an instruction that writes over the result. 

· Forgetting to branch around instructions that should not be executed in a particular path. Remember, the computer will execute instructions consecutively unless told to do otherwise. Thus, the computer may fall through to a section ofthe program that you expect it to reach only via a branch. An unconditional jump instruction will force a branch around the section that should not be executed.

---

<!-- page:168 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **155** 

###### ERROR RECOGNITION BY ASSEMBLERS
Most assemblers will recognize some common errors immediately, such as 

· Undefined operation code (usually a misspelling or the omission of a colon after a label). 

Undefined name (often a misspelling or an omitted definition). 

- Illegal character (for example, a 2 in a binary number or a B in a decimal number). 

- Illegal format (for example, an incorrect delimiter or the wrong operands). 

- Illegal value (usually a number too large for 8 or 16 bits). 

Missing operand. 

Double definition (two different values assigned to one name). 

Illegal label (for example, a label attached to a pseUdo-operation that does not allow a label). 

· Missing label (for example, on an EQU pseudo-operation that requires one). 

These errors are annoying but easy to correct. The only problem comes when an error (such as omitting the semicolon from a comment line) confuses the assembler completely and results in a series of meaningless error messages. 

There are, however, many simple errors that assemblers will not recognize. The programmer should be aware that his or her program may contain such errors even if the assembler does not report them. Typical examples are 

· Omitted lines. Obviously, the assembler cannot tell that you have omitted a line completely unless it contains a label or definition that is used elsewhere. The easiest lines to omit are ones that are repetitious or seem unnecessary. Typical repetitions are series of shifts, branches, increments, or decrements. Instructions that often appear unnecessary include AND A, DEC HL, INC HL, OR A, and SUB A. 

· Omitted designations. The assembler cannot tell if you meant an operand to be hexadecimal or binary unless the omission results in an illegal character (such as C in a decimal number). Otherwise, the assembler will assume all numbers to be decimal. Problems occur with hexadecimal numbers that contain no letter digits (such as 44 or 2050) and with binary numbers (such as 00000110). 

· Omitted parentheses. The assembler cannot tell if you meant to refer to a memory address unless omitting the parentheses results in an error. Many instructions, such as LD A,(40H), INC (HL), DEC (HL), and LD HL,(2050H), are also valid without parentheses. 

· Misspellings that are still valid. Typical examples are typing AND or ADC instead of ADD, DI instead of EI, or D instead of E. Unless the misspelling is invalid, the

---

<!-- page:169 -->
**156** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

assembler has no way of sensing an error. Valid misspellings are often a problem if you use names that look alike, such as XXX and XXXX, LI21 and LI12, or VARlI and VARII. 

· Designating instructions as comments. If you place a semicolon at the start of an instruction line, the assembler will treat the line as a comment. This can be a perplexing error, since the line appears in the listing but is not assembled into code. 

Sometimes you can confuse an assembler by entering completely invalid instructions. An assembler may accept them simply because its developer never anticipated such mistakes. The results can be unpredictable, much like the result of accidentally entering your weight instead of your age or your telephone number instead of your credit card number on a form. Some cases in which a Z80 assembler can go wrong are 

· If you specify a single register instead of a register pair. Some assemblers will accept instructions like LD A,(L), ADD HL,D, or LD E,2040H. They will produce meaningless object code without any indication of error. 

· If you enter an invalid digit, such as X in a decimal or hexadecimal number or 7 in a binary number. Some assemblers will assign arbitrary values to such invalid digits. 

· If you enter an invalid operand such as 40H in RST, AF in LD, or SP in PUSH or POP. Some assemblers will accept these and generate meaningless code. 

The assembler will only recognize errors that its developer anticipated. Programmers are often able to make mistakes the developer never imagined, much as automobile drivers are often capable of getting into predicaments that no highway engineer or traffic policeman ever thought possible. Note that only a line-by-line hand checking of the program will find errors that the assembler does not recognize. 

###### COMMON ERRORS IN I/O DRIVERS
Since most errors in _110_ drivers involve both hardware and software, they are difficult to categorize. Some things you should watch for are 

· Confusing input ports and output ports. Input port 2016 and output port 2016 are different in most systems. Even when the two ports are the same physically, it may still be impossible to read back output data unless the port is latched and buffered. 

· Attempting to perform operations that are physically impossible. Reading data from an output device (such as a display) or sending data to an input device (such as a keyboard) makes no physical sense. However, accidentally using the wrong port number will cause no assembly errors; the port, after all, exists and the assembler has no way of knowing that certain operations cannot be performed on it. Similarly, a program may attempt to save data in an unassigned address or in a ROM.

---

<!-- page:170 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **157** 

Forgetting implicit hardware effects. At times, transferring data to or from a port will change the status lines automatically (as in most PIa modes). Even reading or writing the port while debugging a program will change status lines. When using memory-mapped _1/0,_ be particularly careful of instructions like comparisons and BIT that read a memory address even though they do not change any registers. Similarly, instructions like BIT, RES, SET, DEC, INC, and shifts can both read and write a memory address. Automatic port operations can save parts and simplify programs, but you must remember how they work and when they occur. 

· Reading or writing without checking status. Many devices can only accept or provide data when a status line indicates they are ready. Transferring data to or from them at other times will have unpredictable results. 

· Ignoring the differences between input and output. Remember that an input device normally starts out _not ready_ - it has no data available although the computer is ready to accept data. On the other hand, an output device normally starts out _ready_ - that is, it could accept data but the computer usually has none to send it. In many situations (particularly when using PIOs), you may have to send a null character (something that has no effect) to each output port just to change its state from _ready_ to _not ready_ initially. 

· Failing to keep a copy of output data. Generally, you will not be able to read data back from an output port. You must save a copy in memory ifit could be needed later to repeat a transmission, change some bits, or restore interrupt status (the data could, for example, be the current priority level). 

· Reading data before it is stable or while it is changing. Be sure that you understand exactly when the data from the input device is guaranteed to be stable. In the case of switches that may bounce, you may want to sample them twice (more than a debouncingtime apart) before taking any action. In the case of keys that may bounce, you may want to take action only when they are released rather than when they are pressed. Acting on release also forces the operator to release the key rather than holding it down. In the case of persistent data (such as in serial _1/0),_ you should center the reception (that is, read the data near the centers of the pulses rather than at the edges where the values may be changing). 

· Forgetting to reverse the polarity of data being transferred to or from devices that operate in negative logic. Many simple _110_ devices, such as switches and displays, use negative logic; a logic 0 means that a switch is closed or a display is lit. Common ten-position switches or dials also often produce data in negative logic, as do many encoders. The solution is simple -complement the data using CPL after reading it or before sending it. 

· Confusing actual _110_ ports with registers that are inside _110_ chips. Programmable _110_ devices, such as the CTC, PIa, and SIO, typically have control or command registers that determine how the device operates and status registers that reflect the

---

<!-- page:171 -->
**158** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

current state of the device or the transfer. These registers are inside the chips; they are not connected to peripherals. Transferring data to or from these registers is not the same as transferring data to or from actual _110_ ports. 

· Using bidirectional ports improperly. Many devices, such as the PI~, have bidirectional _110_ ports that can be used either fot input or output. Normally, resetting the computer makes these ports inputs in order to avoid initial transients, so the program must explicitly change them to outputs if necessary. Be particularly careful of instructions that read bits or ports that are designated as outputs or that write into bits or ports designated as inputs. The only way to determine what will happen is to read the documentation for the specific device. 

· Forgetting to clear status after performing an _110_ operation. Once the processor has read data from a port or written data into a port, that port should revert to the _not ready_ state. Some I _10_ devices change the status of their ports automatically after input or output operations, but others either do not or they change status automatically only after input. Leaving the status set can result in an endless loop or erratic operation. 

###### COMMON ERRORS IN INTERRUPT SERVICE ROUTINES
Many errors that are related to interrupts involve both hardware and software. The following are some of the more common mistakes: 

· Failing to reenable interrupts. The Z80 disables interrupts automatically after accepting one, but does not reenable interrupts unless it executes EI. 

· Failing to save registers. The Z80 does not automatically save any registers except the program counter, so any registers that the service routine uses must be saved explicitly in the stack. 

· Saving or restoring registers in the wrong order. Registers must be restored in the opposite order from that in which they were saved. 

· Enabling interrupts before initializing modes, priorities, the interrupt vector register, or other parameters of the interrupt system. 

· Forgetting that the response to an interrupt includes saving the program counter at the top of the stack. The return address will thus be on top of whatever else is in the stack. 

· Not disabling the interrupt during multi-byte transfers or instruction sequences that cannot be interrupted. In particular, watch for possible partial updating of data (such as time) that a service routine may use.

---

<!-- page:172 -->
CHAPTER 3 COMMON PROGRAMMING ERRORS **159** 

· Failing to reenable interrupts after a sequence that must be run with interrupts disabled. One problem here is that interrupts should not be enabled afterward if they were not enabled originally. This requirement is difficult to meet on the Z80 since its interrupt enable is not directly readable. The only way to access the interrupt flip-flop is by executing LD A,I or LD A,R; either instruction moves the interrupt flip-flop to the Parity _I_ Overflow flag. 

· Failing to clear the signal that caused the interrupt. The service routine must clear the interrupt even if no _110_ operations are necessary. For example, even when the processor has no data to send to an interrupting output device, it must nonetheless either clear or disable the interrupt. Otherwise, the processor will get caught in an endless loop. Similarly, a real-time clock will typically require no servicing other than an updating of time, but the service routine still must clear the clock interrupt. This clearing may involve reading a timer register. 

· Failing to communicate with the main program. The main program will not know that the interrupt has been serviced unless it is informed explicitly. The usual way to inform the main program is to have the service routine change a flag. The main program can tell from the flag's value whether the service routine has been executed. This procedure works like a postal pairon raising a flag to indicate that there is mail to be picked up. The letter carrier lowers the flag after picking up the mail. Note that this simple procedure means that the main program must examine the flag often enough to avoid missing changes in its value. Of course, the programmer can always provide a buffer that can hold many data items. 

· Failing to save and restore priority. The priority of an interrupt is often held in a write-only register or in a memory location. That priority must be saved just like a CPU register and restored properly at the end of the service routine. If the priority register is write-only, a copy of its contents must be saved in memory. 

###### REFERENCES
1. Duncan, F.G., "Level-Independent Notation for Microcomputer Programs," _IEEE Micro,_ May 1981, pp. 47-52.

---

<!-- page:173 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:174 -->
#### Introduction to the Program Section
The program section contains sets of assembly language subroutines for the Z80 microprocessor. Each subroutine is documented with an introductory section and comments and is followed by at least one example of its use. The introductory material contains the following information about the purpose of the routine: its procedure and the registers that are used; the execution time, program size, and data memory required for the routine; as well as special cases, entry conditions, and exit conditions. 

We have made each routine as general as possible. This is particularly difficult for the inputl output _(II_ 0) and interrupt service routines described in Chapters 10 and ll, since these routines are always computer-dependent in practice. In such cases, we have limited the computer-dependence to generalized input and output handlers and interrupt managers. We have drawn specific examples from computers based on the CP _1M_ operating system, but the general principles are applicable to other Z80-based computers as well. 

In all routines, we have used the following parameter passing techniques: 

I. A single 8-bit parameter is passed in the accumulator. A second 8-bit parameter is passed in register B, and a third in register C. 

2. A single 16-bit parameter is passed in register pair HL with the more significant byte in H. A second 16-bit parameter is passed in register pair DE with the more significant byte in D. 

3. Large numbers of parameters are passed in the stack, either directly or indirectly. We assume that subroutines are entered via a CALL instruction that places the return address at the top of the stack, and hence on top of the parameters. 

Where there has been a choice between execution time and memory usage, we have generally chosen to minimize execution time. We have therefore avoided slowly executing instructions such as stack transfers and instructions that use the index registers, even when they would make programs shorter. However, we have used 

**161**

---

<!-- page:175 -->
**162** Z80 ASSEMBLV LANGUAGE SUBROUTINES 

relative jumps whenever possible rather than the slightly faster but longer absolute jumps to make programs easier to relocate. 

We have also chosen the approach that minimizes the number of repetitive calculations. For example, in the case of array indexing, the number of bytes between the starting addresses of elements differing only by one in a particular subscript (known as the _size_ of that subscript) depends only on the number of bytes per element and the bounds of the array. Thus, the sizes of the various subscripts can be calculated as soon as the bounds ofthe array are known; the sizes are therefore used as parameters for the indexing routines, so that they need not be calculated each time a particular array is indexed. 

As for execution time, we have specified it for most short routines. For longer routines we have given an approximate execution time. The execution time of programs involving many branches will obviously depend on which path the computer follows in a particular case. This is further complicated for the Z80 because conditionaljump instructions themselves require different numbers of clock cycles depending on whether the branch is taken. Thus, a precise execution time is often impossible to define. The documentation always contains at least one typical example showing an approximate or maximum execution time. 

Although we have drawn examples from CP / M-based systems, we have not made our routines compatible with the 8080 or 8085 processors. Readers who need routines that can run on any of these processors should refer to the 8080/8085 version of this book. We have considered the Z80 as an independent processor and have taken advantage of such features as block moves, block compares, loop control instructions, and relative jumps. 

Our philosophy on error indicators and special cases has been the following: 

l. Routines should provide an easily tested indicator (such as the Carry flag) of whether any errors or exceptions have occurred. 

2. Trivial cases, such as no elements in an array or strings of zero length, should result in immediate exits with minimal effect on the underlying data. 

3. Incorrectly specified data (such as a maximum string length of zero or an index beyond the end of an array) should result in immediate exits with minimal effect on the underlying data. 

4. The documentation should include a summary of errors and exceptions (under the heading of "Special Cases"). 

5. Exceptions that may actually be convenient for the user (such as deleting more characters than could possibly be left in a string rather than counting the precise number) should be handled in a reasonable way, but should still be indicated as errors. 

Obviously, no method of handling errors or exceptions can ever be completely consistent or well-suited to all applications. And rather than assume that the user will

---

<!-- page:176 -->
INTRODUCTION TO THE PROGRAM SECTION **163** 

always provide data in the proper form, we believe a reasonable set of subroutines must deal with this issue. 

The subroutines are listed as follows: 

###### Code Conversion
- 4A Binary to BCD Conversion 167 

- 4B BCD to Binary Conversion 170 4C Binary to Hexadecimal ASCII Conversion 172 4D Hexadecimal ASCII to Binary Conversion 175 4E Conversion of a Binary Number to Decimal ASCII 178 4F Conversion of ASCII Decimal to Binary 183 4G Lower-Case to Upper-Case Translation 187 4H ASCII to EBCDIC Conversion 189 41 EBCDIC to ASCII Conversion 192 

###### Array Manipulation and Indexing
- 5A Memory Fill 195 5B Block Move 198 5C Two-Dimensional Byte Array Indexing 201 5D Two-Dimensional Word Array Indexing 205 5E N-Dimensional Array Indexing 209 

###### Arithmetic
6A 16-Bit Multiplication 217 6B 16-Bit Division 220 6C 16-Bit Comparison 225 6D Multiple-Precision Binary Addition 228 6E Multiple-Precision Binary Subtraction 231 6F Multiple-Precision Binary Multiplication 234 6G Multiple-Precision Binary Division 239

---

<!-- page:177 -->
**164** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- 6H Multiple-Precision Binary Comparison 245 61 Multiple-Precision Decimal Addition 248 6J Multiple-Precision Decimal Subtraction 251 6K Multiple-Precision Decimal Multiplication 254 6L Multiple-Precision Decimal Division 260 6M Multiple-Precision Decimal Comparison 266 

###### Bit Manipulations and Shifts
- 7A Bit Field Extraction 267 

- 7B Bit Field Insertion 270 7C Multiple-Precision Arithmetic Shift Right 273 7D Multiple-Precision Logical Shift Left 276 7E Multiple-Precision Logical Shift Right 279 7F Multiple-Precision Rotate Right 282 7G Multiple-Precision Rotate Left 285 

###### String Manipulation
- 8A String Compare 288 8B String Concatenation 292 8C Find the Position of a Substring 297 8D Copy a Substring from a String 302 8E Delete a Substring from a String 308 8F Insert a Substring into a String 313 

###### Array Operations
- 9A 8-Bit Array Summation 319 9B l6-Bit Array Summation 322 

- 9C Find Maximum Byte-Length Element 325 9D Find Minimum Byte-Length Element 328 9E Binary Search 331

---

<!-- page:178 -->
INTRODUCTION TO THE PROGRAM SECTION **165** 

9F Quicksort 336 

9G RAM Test 347 

9H Jump Table 352 

###### Input/Output
lOA Read a Line from a Terminal 356 lOB Write a Line to an Output Device 365 IOC CRC-16 Checking and Generation 368 10D I/O Device Table Handler 373 IOE Initialize I/O Ports 385 IOF Delay Milliseconds 391 

###### Interrupts
- lIA Unbuffered Input/Output Using an SIO 394 lIB Unbuffered Input/Output Using a PIO 404 lIC Buffered Input/Output Using an SIO 413 11 D Real-Time Clock and Calendar 425

---

<!-- page:179 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:180 -->
###### Binary to **BCD Conversion** (BN2BCD) 

4A 

Converts one byte of binary data to two bytes of BCD data. 

_Procedure:_ The program subtracts 100 repeatedly from the original data to determine the hundreds digit, then subtracts 10 repeatedly from the remainder to determine the tens digit, and finally shifts the tens digit left four positions and combines it with the ones digit. 

- Registers Used: AF, C, HL 

- Execution Time: 497 cycles maximum; depends on the number of subtractions required to determine the tens and hundreds digits 

- Program Size: 27 bytes 

Data Memory Required: None 

###### Entry Conditions
###### Exit Conditions
Binary data in A 

Hundreds digit in H Tens and ones digits in L 

###### Examples
|1.|Data:
Result:|(A)=6EI6(110decim
(H)=01 16(hundreds
(L)=1016(tensando|al)
digit)
nes digits)
2.
Data:
Result:
(A)=B716(183decimal)
(H)=01 16(hundreds digit)
(L)=8316(tens and ones digits)|
|---|---|---|---|
|||TitIe
Name:|BinarytoBCDconversion
BN2BCD|
|||Put"pose:|Convet"tonebytec.fbinat"ydatato:.t.....o
bytesc.fBCDdata|
|||Entry:|RegisterA
binat"ydata|
|||Exit:|RegisterH
HighbyteofBCDdata
|
||||Reg istet"L
Lo.....
byteofBCDdata|
|||Registet"sused:|AF,C,HL|

**167**

---

<!-- page:181 -->
**168** CODE CONVERSION 

Time: 497 cycles maximum Size: Program 27 bytes BN2BCD: ~CALCULATE 100'S DIGIT - DIVIDE BY 100 ~ H = QUOTI ENT ~ A = REMAINDER LD H,OFFH ~START QUOTIENT AT -1 D100LP: INC H ~ADD 1 TO QUOTIENT SUB 100 ;SUBTRACT 100 JR NC,D100LP ,JUMP IF DIFFERENCE STILL POSITIVE ADD A,100 ~ADD THE LAST 100 BACK ~CALCULATE 10'S AND 1'S DIGITS , DIVIDE REMAINDER OF THE 100'S DIGIT BY 10 ~ L = 10'S DIGIT ; A 1"S DIGIT LD L,OFFH ~START QUOTIENT AT -1 D10LP: INC L ~ADD 1 TO QUOTIENT SUB 10 ,SUBTRACT 10 JR NC,D10LP ,JUMP IF DIFFERENCE STILL POSITIVE ADD A,10 ~ADD THE LAST 10 BACK ~COMBINE 1'S AND 10'S DIGITS LD C,A ~SAVE 1'S DIGIT IN C LD A,L RLCA ;MOVE 10'S TO HIGH NIBBLE OF A RLCA RLCA RLCA OR C ;OR IN THE 1'S DIGIT ~RETURN WITH L = LOW BYTE, H = HIGH BYTE LD L,A RET SAMPLE EXECUTION: SC4A: ~CONVERT OA HEXADECIMAL TO 10 BCD LD A,OAH CALL BN2BCD ~H = 0, L 10H ~CONVERT FF HEXADECIMAL TO 255 BCD

---

<!-- page:182 -->
4A BINARY TO BCD CONVERSION (BN2BCD) **169** 

LD A,OFFH CALL BN2BCD ;H = 02H, L 55H ;CONVERT 0 HEXADECIMAL TO 0 BCD LD A,O CALL BN2BCD ;H = 0, L 0 .JR SC4A END

---

<!-- page:183 -->
**BCD to Binary Conversion** (BCD2BN) 

4B 

Converts one byte of BCD data to one byte of binary data. 

_Procedure:_ The program masks off the more significant digit, multiplies it by 10 using shifts (10=8+2, and mUltiplying by 8 or by 2 is equivalent to three or one left shifts, respectively). Then the program adds the product to the less significant digit. 

Registers Used: AF, Be Execution Time: 60 cycles Program Size: 14 bytes Data Memory Required: None 

###### Entry Conditions
###### Exit Conditions
BCD data in A 

Binary data in A 

###### Examples
<!-- Start of picture text -->
I.  Data:  (A)  =  99 16  2.  Data:  (A)  =  23 16
Result:  (A)  =  63 16  =  9910  Result:  (A) = 1716 = 23 10
<!-- End of picture text -->

|Title
Name:||BCDtobinaryconversion
BCD2BN|
|---|---|---|
|Purpose:||ConvertonebyteofBCDdatatoone
byteofbinarydata|
|Entry:||RegisterA
BCDdata|
|Exit:||RegisterA=Binarydata|
|Registers|used:|A,B,C,F|
|Time:||60cycles|

###### 170

---

<!-- page:184 -->
4B BCD TO BINARY CONVERSION (BCD2BN) **171** 

###### Size: Program 14 bytes 

BCD2BN: 

|;MULT
;UPPE|IPLYUPPERNIBBLE
RNIBBLE*10=|BY10ANDSAVEIT
UPPERNIBBLE*(8+2)|
|---|---|---|
|LD
AND
RRCA|B.A
OFOH|;SAVEORIGINALBCDVALUEINB
;MASKOFFUPPERNIBBLE
;SHIFTRIGHT1 BIT
*|
|LD
RRCA|C.A|;C=UPPERNIBBLE 8
; SHIFTRIGHT2MORETiMES
*|
|RRCA
ADD|A.C|;A =UPPERNIBBLE 2
*|
|LD|C.A|;C=UF'PERNIBBLE (8+2)|
|;GET 
;BINA|LOWERNIBBLEAND
RYEQUIVALENTOF|ADDITTOTHE
 THEUPPERNIBBLE|
|LD|A.B|;GETORIGINALVALUEBACK|
|AND|OFH|;MASKOFFUPPERNIBBLE|
|ADD
RET|A.C|;ADDTO(BINARYUPPERNIBBLE|

###### SAMPLE EXECUTION: 

SC4B: 

|;CONVE
LD
CALL|RT0BCD
A.O
BCD2BN|TO0H|EXADECIMAL
; A =OH|
|---|---|---|---|
|;CONVE
LD
CALL|RT99BCD
A.099H
BCD2BN|TO63|HEXADECIMAL
;A=63H|
|;CONVE
LD|RT23BCD
A.23H|TO17|HEXADECIMAL|
|CALL|BCD2BN||;A=17H|
|,.JR|SC4B|||
|END||||

---

<!-- page:185 -->
###### **Binary to Hexadecimal ASCII Conversion** (BN2HEX) 

4C 

Converts one byte of binary data to two ASCII characters corresponding to the two hexadecimal digits. 

_Procedure:_ The program masks off each hexadecimal digit separately and converts it to its ASCII equivalent. This involves a simple addition of 3016 if the digit is decimal. If the digit is non-decimal, an additional 7 must be added to 

**Registers Used:** AF, B, HL **Execution Time:** 162 cycles plus two extra cycles for each non-decimal digit **Program Size:** 28 bytes **Data Memory Required:** None 

account for the break between ASCII 9 (3916) and ASCII A (4116). 

###### Entry Conditions
###### Exit Conditions
Binary data in A 

ASCII version of more significant hexadecimal digit in H 

ASCII version of less significant hexadecimal digit in L 

###### Examples
|I.
Data:|(A)=FB'6|2.
Data:|(A)=59'6|
|---|---|---|---|
|Result:|(H)=46'6(ASCII F)|Result:|(H)=35'6(ASCII5)|
||(L)=42'6(ASCIIB)||(L)=39'6 (ASCII9)|

|TitIe
Name:|BinarytohexASCII
BN2HEX|
|---|---|
|PUt"pose:|Convertonebyteofbinarydatato
twoASCIIcharacters|
||RegisterA=Binarydata|

###### 172

---

<!-- page:186 -->
4C BINARY TO HEXADECIMAL ASCII CONVERSION (BN2HEX) **173** 

Exit: Register H = ASCII more significant digit Register L = ASCII less significant digit Register-s used: AF,B,HL Time: Approximately 162 cycles Size: Program 28 bytes 

BN2HEX: 

;CONVERT HIGH NIBBLE LD B,A ;SAVE ORIGINAL BINARY VALUE AND OFOH ;GET HIGH NIBBLE RRCA ;MOVE HIGH NIBBLE TO LOW NIBBLE RRCA RRCA RRCA CALL NASCII ;CONVERT HIGH NIBBLE TO ASCII LD H,A ;RETURN HIGH NIBBLE IN H ;CONVERT LOW NIBBLE LD A,B AND OFH ;GET LOW NIBBLE CALL NASCII ;CONVERT LOW NIBBLE TO ASCII LD L,A ;RETURN LOW NIBBLE IN L RET 

###### NASCI I: 

NASI: 

> , ----------------------------------; SUBROUTI NE ASC I I ; PURPOSE: CONVERT A HEXADECIMAL DIGIT TO ASCI I ; ENTRY: A = BINARY DATA IN LOWER NIBBLE ;EXIT: A = ASCII CHARACTER ;REGISTERS USED: A,F ----------------------------------, CP 10 ,-IR C,NASI ;JUMP IF HIGH NIBBLE < 10 ADD A,7 ; ELSE ADD 7 SO AFTER ADD I NG .' 0" THE ; CHARACTER WILL BE IN 'A' .. 'F' ADD A, "'0' ;ADD ASCII 0 TO MAKE A CHARACTER RET 

SAMPLE EXECUTION: 

SC4C: 

|;CONVERT0TO'00"
 
|
|---|
|LD
A,O|

---

<!-- page:187 -->
**174** CODE CONVERSION 

CALL BN2HEX : H=~O~=30H, L="O/=30H ;CONVERT FF HEX TO "FF/ LD A,OFFH CALL BN2HEX :H='F'=46H, L=~F'=46H ; CONVERT 23 HEX TO "23/ LD A,23H CALL BN2HEX : H=" 2' =32H, L=" 3" =3:3H JR SC4C END

---

<!-- page:188 -->
###### Hexadecimal ASCII to Binary
###### **Conversion** (HEX2BN) 

###### 4D 

Converts two ASCII characters (representing two hexadecimal digits) to one byte of binary data. 

_Procedure:_ The program converts each ASCII character separately to a hexadecimal digit. This involves a simple subtraction of 3016 (ASCII 0) if the digit is decimal. If the digit is non-decimal, another 7 must be subtracted to account for the break between ASCII 9 (3916) and ASCII A (4116). The program then shifts the more significant digit left four bits and combines it with the 

**Registers** Used: AF, B **Execution** Time: 148 cycles plus two extra cycles for each non-decimal digit **Program Size:** 24 bytes **Data Memory Required:** None 

less significant digit. The program does not check the validity of the ASCII characters (that is, whether they are indeed the ASCII representations of hexadecimal digits). 

###### Entry Conditions
###### Exit Conditions
More significant ASCII digit in H, less significant ASCII digit in L 

Binary data in A 

###### Examples
<!-- Start of picture text -->
1.  Data:  (H)  =  4416  (ASCII D)  2.  Data:  (H)  =  31 16  (ASCII  1)
(L)  =  37 16  (ASCII 7)  (L)  =  42 16  (ASCII B)
Result:  (A)  =  D7 16  Result:  (A)  =  IB16
<!-- End of picture text -->

<!-- Start of picture text -->
Ti  tle  Hex ASCII  to  binary
Name:  HEX2BN
Purpose:  Convert  two  ASCII  characters  to  one
byte  of  binary  data
Entry:  Register  H  =  ASCII more  significant  digit
<!-- End of picture text -->

**175**

---

<!-- page:189 -->
**176** CODE CONVERSION 

|||Register|L=ASCIIlesssignificantdigit|
|---|---|---|---|
||Exit:
Registe|Register
r"sused:AF, B|A =Binarydata|
||Time:|Approxim|ately148cycles|
||**Size:**|Program|24bytes|
|HEX2BN:||||
||LD|A,L|;GETLOWCHARACTER|
||CALL|A2HEX|;CONVERTITTOHEXADECIMAL|
||LD|B,A|;SAVEHEXVALUEINB|
||LD|A,H|;GETHIGHCHARACTER|
||CALL|A2HEX|;CONVERTITTOHEXADECIMAL|
||RRCA
RRCA||;SHIFTHEXVALUETOUPPER4BITS|
||RRCA
RRCA|||
||OR
RET|B|;ORINLOWHEXVALUE|

> , --------------------------------------; SUBROUTINE: A2HEX ; PURPOSE: CONVERT ASCII DIGIT TO A HEX DIGIT : ENTRY: A = ASCII HEXADECIMAL DIGIT :EXIT: A = BINARY VALUE OF ASCII DIGIT ;REGISTERS USED: A,F ;-------------------------------------A2HEX: SUB "0'" ;SUBTRACT ASCII OFFSET CP 10 **.** JR C,A2HEXl ;BRANCH IF A IS A DECIMAL DIGIT SUB 7 ;ELSE SUBTRACT OFFSET FOR LETTERS A2HEX 1: RET SAMPLE EXECUTION: 

|SC4D:|;CONVE|RT"C7"TOC7|HEXADECIMAL|
|---|---|---|---|
||LD|H,"C"||
||LD|L,'7"||
||CALL|HEX2BN|;A=C7H|
||;CONVE|RT"2F'TO2F|HEXADECIMAL|
||LD|H,"2"||
||LD|
L,"F"||

---

<!-- page:190 -->
4D HEXADECIMAL ASCII TO BINARY CONVERSION (HEX2BN) **177** 

**CALL HEX2BN ;A=2FH ;CONVERT** ~2A~ **TO 2A HEXADECIMAL LD H.** ~2~ **LD** L.~A" **CALL HEX2BN ;A=2AH JR SC4D** 

**END**

---

<!-- page:191 -->
**Conversion of a Binary Number to Decimal ASCII** (BN2DEC) 

4E 

Converts a 16-bit signed binary number into an ASCII string. The string consists of the length of the number in bytes, an ASCII minus sign (if needed), and the ASCII digits. Note that the length is a binary number, not an ASCII number. 

_Procedure:_ The program takes the absolute value of the number if it is negative. The program then keeps dividing the absolute value by 10 until the quotient becomes O. It converts each digit of the quotient to ASCII by adding ASCII 0 and concatenates the digits along with an ASCII 

###### Entry Conditions
Base address of output buffer in **HL** Value to convert in DE 

**Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 7200 cycles **Program Size:** 107 bytes 

**Data Memory Required:** Four bytes anywhere in memory for the buffer pointer (two bytes starting at address BUFPTR), thelength ofthe buffer (one byte at address CURLEN), and the sign of the original value (one byte at address NGFLAG). This data memory does not include the output buffer which should be seven bytes long. 

minus sign (in front) if the original number was negative. 

###### Exit Conditions
Order in buffer: 

Length of the string in bytes (a binary number) ASCII - (if original number was negative) ASCII digits (most significant digit first) 

###### Examples
- I. Data: Value to convert = 3EB7'6 Result (in output buffer): 

05 (number of bytes in buffer) 31 (ASCII I) 36 (ASCII 6) 30 (ASCII 0) 35 (ASCII 5) 35 (ASCII 5) That is, 3EB7'6 = 16055 10 

2. Data: Value to convert = FFC8'6 Result (in output buffer): 

   - 03 (number of bytes in buffer) 2D (ASCII-) 35 (ASCII 5) 36 (ASCII 6) That is, FFC8'6 = -5610, when considered as a signed two's complement number 

**178**

---

<!-- page:192 -->
4E CONVERSION OF A BINARY NUMBER TO DECIMAL ASCII (BN2DEC) **179** 

|Title
Name:|BinarytodecimalASCII
BN2DEC|
|---|---|
|Purpose:|Converta16-bitsignedbinarynumber
toASCIIdata|
|Entry:|RegisterH=
RegisterL
RegisterD=
RegisterE=
Highbyteofoutputbufferaddress
Lowbyteofoutputbufferaddress
Highbyteofvaluetoconvert
Lowbyteofvaluetoconvert|
|Exit:|Thefirstbyteofthebufferisthelength,
followedbythecharacters.|
|Registersused:.|AF,BC,DE,HL|
|Time:|Approximately7,200cycles|
|Size:|Program107bytes
Data
4bytes|

BN2DEC: 

|;SAVE
|PARAMETERS
||
|---|---|---|
|LD
|(BUFPTR),HL
|;STORETHEBUFFERPOINTER|
|EX|DE,HL
||
|LD|A,O||
|LD
|(CURLEN),A
|;CURRENTBUFFERLENGTHIS0|
|LD|A,H
||
|LD|(NGFLAG),A|;SAVESIGNOFVALUE|
|OR|A
|;SETFLAGSFROMVALUE|
|JP|P,CNVERT|;JUMPIFVALUEISPOSITIVE|
|EX|DE,HL|;ELSETAKEABSOLUTEVALUE(0
-
VALUE)|
|LD|HL,O||
|OR
|A|;CLEARCARRY|
|SBC|HL,DE|;SUBTRACTVALUEFROM0|

;CONVERT VALUE TO A STRING 

CNVERT: 

;HL **:=** HL DIV 10 (DIVIDEND, QUOTIENT) ;DE **:=** HL MOD 10 (REMAINDER) LD E,O ;REMAINDER = 0 LD 8,16 ;16 BITS IN DIVIDEND OR A ;CLEAR CARRY TO START 

DVLOOP: 

;SHIFT THE NEXT BIT OF THE QUOTIENT INTO BIT 0 OF THE DIVIDEND ; SHIFT NEXT MOST SIGNIFICANT BIT OF DIVIDEr.D INTO

---

<!-- page:193 -->
**180** CODE CONVERSION 

||~
LEA
~HLHO
~
IN 
~EIS|STSIGNIFICANT BITOFREMAINDER
LDSBOTHDIVIDENDANDQUOTIENT.QUOTIENTISSHIFTED
ASTHEDIVIDENDISSHIFTEDOUT.
THEREMAINDER.|
|---|---|---|
||~DOA 
,
CAR
|24-BITSHIFT LEFT, SHIFTING
RYTOL, LTOH,HTOE
 
|
||RL
|L
;CARRY(NEXTBITOFQUOTIENT)TOBIT 0
 
|
||RL
|H
; SHIFTHIGHBYTE
 
|
||RL|E
;SHIFTNEXTBITOFDIVIDEND|
||;IFRE
;
QUO|MAINDERIS
TIENT1'-'
.:>1
 
10ORMORE,NEXTBITOF
(THIS BITISPLACEDINCARRY)|
||LD|A,E
|
||SUB|10
~SUBTRACT10FROMREMAINDER
|
||CCF
,JR
LD|NC,DECCNT
E,A
;COMPLEMENTCARRY
; (THISISNEXTBITOFQUOTIENT)
;,JUMPIFREMAINDERISLESSTHAN10
~OTHERWISEREMAINDER=DIFFERENCE
;BETWEENPREVIOUSREMAINDERAND10|
|DECCNT:||
|
||D,JNZ|DVLOOP
;CONTINUEUNTILALLBITSAREDONE|
||;SHIFT
|
LASTCARRY
 
INTO
QUOTIENT
|
||RL|L
~LASTBITOFQUOTIENTTOBIT0|
||RL|H|
||~INSER|T
THENEXT
CHARACTERINASCII|
|CHINS:|||
||LD
ADD|A,E
A,"0"
~CONVERT0•••9TOASCII'0'•••'9'|
||CALL|INSERT|
||~IFQU
|OTIENTISNOT0THENKEEPDIVIDING
|
||LD
|A,H
|
||OR
|L
|
||JR|NZ,CNVERT|
|EXIT:|LD|A,(NGFLAG)|
||OR
|A|
||,JP|P,POS
  
~BRANCHI FORICiINALVALUEWASPOSI TIVE|
||LD|A,.'_.'
~ELSE|
||CALL|INSERT
~PUTAMINUSSIGNINFRONT|
|POS:|||
||RET|~RETURN|

---

<!-- page:194 -->
4E CONVERSION OF A BINARY NUMBER TO DECIMAL ASCII (BN2DEC) **181** 

|INSERT:|**------**
,
;SUBRO
;PURPO
;ENTRY
;EXIT:
;REGIS
**------**
,|**-----------------**
UTINE:INSERT
SE:INSERTTHECH
FRONTOFTHE
:CURLEN=LENGTH
BUFPTR=CURREN
 
REGISTERAINSE
TERSUSED:AF,B,C
**-----------------**|**-----------**
ARACTERINREGISTERAATTHE
BUFFER
 OFBUFFER
TADDRESSOFLASTCHARACTERINBUFFER
RTEDIMMEDIATELYAFTERLENGTHBYTE
,D,E
**-----------**|
|---|---|---|---|
||PUSH
PUSH|HL
AF|;SAVEHL
;SAVECHARACTERTOINSERT|
||;MOVE
LD
LD
LD|ENTIREBUFFER
HL,(BUFPTR.\
D,H
EL
UP|1BYTEINMEMORY
;GETBUFFERPOINTER
;HL=SOURCE(CURRENTENDOFBUFFER)|
||
INC
LD
LD|,
DE
(BUFPTR.\,DE
A,(CURLEN.\|;DE=DESTINATION(CURRENTEND+1)
;STORENEWBUFFERPOINTER
|
||OR
.JR|A
Z,EXITMR|;TESTFORCURLEN=0
;.JUMPIFZERO(NOTHINGTOMOVE,
|
||||;.JUSTSTORETHECHARACTER.\|
||LD|C,A
|
;BC=LOOPCOUNTER|
||LD|B,O||
||LDDR||;MOVEENTIREBUFFERUP1BYTE|
|EXITMR:|LD|A,(CURLEN.\|;INCREMENTCURRENTLENGTHBY1|
||INC
LD
LD
EX
POP
LD
POP
RET|A
(CURLEN.\,A
(HU,A
DE,HL
AF
(HU,A
HL|;UPDATELENGTHBYTEOFBUFFER
;HLPOINTSTOFIRSTCHARACTERINBUFFER
;GETCHARACTERTOINSERT
;INSERTCHARACTERATFRONTOFBUFFER
;RESTOREHL|
||;DATA|||
|BUFPTR:
CURLEN:
NGFLAG:|
DS
DS
DS|2
1
1|;ADDRESSOFLASTCHARACTERINBUFFER
;CURRENTLENGTHOFBUFFER
;SIGNOFORI G INALVALUE|
||SAMPLE|EXECUTION:||
|SC4E:|;CONVE
LD
LD
CALL|RT0TO.'0·'
HL.BUFFER
DE,O
BN2DEC|;HL=BASEADDRESSOFBUFFER
;DE=0
;CONVERT
;BUFFERSHOULD=.'0·'|

---

<!-- page:195 -->
###### **182** CODE CONVERSION 

;CONVERT 32767 TO ~32767"' LD HL,BUFFER ;HL = BASE ADDRESS OF BUFFER LD DE, 32767 ;DE = 32767 CALL BN2DEC ; CONVERT ; BUFFER SHOULD = "32767"' ;CONVERT -32768 TO ~-32768" LD HL,BUFFER ;HL = BASE ADDRESS OF BUFFER LD DE,-32768 ; DE = -3271':'8 CALL BN2DEC ; CONVERT .JR SC4E ; BUFFER SHOULD = ~-32768' BUFFER: DS 7 ;7-BYTE BUFFER END

---

<!-- page:196 -->
**Conversion of ASCII Decimal to** 

###### **Binary** (DEC2BN) 

Converts an ASCII string consisting of the length of the number (in bytes), a possible ASCII - or + sign, and a series of ASCII digits to two bytes of binary data. Note that the length is an ordinary binary number, not an ASCII number. 

_Procedure:_ The program sets a flag if the first. ASCII character is a minus sign and skips over a leading plus sign. It then converts each subsequent digit to decimal by subtracting ASCII 0, mUltiplies the previous digits by 10 (using the fact that 10 = 8 + 2, so a multiplication by 10 can be reduced to left shifts and additions), and adds the new digit to the product. Finally, the program subtracts the result from 0 if the original number was negative. The program exits immediately, setting the Carry flag, if it finds some- 

###### Entry Conditions
Base address of string in **HL** 

4F 

**Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 152 cycles per byte plus a maximum of 186 cycles overhead 

**Program Size:** 79 bytes 

**Data Memory Required:** One byte anywhere in RAM (address NGFLAG) for a flag indicating the sign of the number 

###### Special Cases:
I. If the string contains something other than a leading sign or a decimal digit, the program returns with the Carry flag set to I. The result in HL is invalid. 

2. If the string contains only a leading sign (ASCII + or ASCII -), the program returns with the Carry flag set to I and a result of o. 

thing other than a leading sign or a decimal digit in the string. 

###### ExIt Conditions
Binary value in **HL** 

Carry flag is 0 if the string was valid; Carry flag is I if the string contained an invalid character. 

Note that the result is a signed two's complement 16-bit number. 

###### Examples
1. Data: String consists of 04 (number of bytes in string) 31 (ASCII I) 32 (ASCII 2) 33 (ASCII 3) 34 (ASCII 4) 

Result: (H) = 0416 (more significant byte of binary data) 

(L) = 0216 (less significant byte of binary data) That is, the number + I ,23410 = 040216 

That is, the number is + 1 ,23410 

**183**

---

<!-- page:197 -->
###### **184** CODE CONVERSION 

2. Data: String consists of 06 (number of bytes in string) 2D (ASCII-) 33 (ASCII 3) 32 (ASCII 2) 37 (ASCII 7) 35 (ASCII 5) 30 (ASCII 0) 

Result: (H) = 8016 (more significant byte of binary data) (L) = 1216 (less significant byte of binary data) That is, the number - 32, 75010 = 8012 16 

That is, the number is -32,75010 

Title Decimal AsciI to binary Name: DEC2BN Purpose: Convert ASCII characters to two bytes of binary data Entry: HL = Base address of input buffer Exit: HL Binary value if no errors then Carry = 0 else Carry Registers used: A F. BC. DE. HL Time: Approximately 152 cycles per byte plus a maximum of **186** cycles overhead Size: Program 79 bytes Data 1 byte 

DEC2BN: 

,INITIALIZE - SAVE LENGTH. CLEAR SIGN AND VALUE LD A. (HU ,SAVE LENGTH IN B LD B.A INC HL ,POINT TO BYTE AFTER LENGTH SUB A LD (NGFLAG).A ,ASSUME NUMBER IS POSITIVE LD DE.O ,START WITH VALUE = 0 ,CHECK FOR EMPTY BUFFER **OR B** ,IS BUFFER LENGTH ZERO?

---

<!-- page:198 -->
4F CONVERSION OF ASCII DECIMAL TO BINARY (DEC2BN) **185** 

• .JR Z,EREXIT ;YES, EXIT WITH VALUE = 0 ; CHECK FOR MINUS OR PLUS SIGN IN FRONT INIT1: LD A, (HU ;GET FIRST CHARACTER CP .'-," ;IS IT A MINUS SIGN? ,JR NZ,PLUS ; NO, BRANCH LD A,OFFH LD (NGFLAG),A ;YES, MAKE SIGN OF NUMBER NEGATIVE ..JR SKIP ;SKIP OVER MINUS SIGN PLUS: CP .'+.' ;IS FIRST CHARACTER A PLUS SIGN? ..JR NZ,CHKDIG ; NO, START CONVERSION S~:'IP: INC HL ; S~: I P OVER THE SIGN BYTE DEC B ;DECREMENT COUNT JR Z,EREXIT ; ERROR EXIT IF ONLY A SIGN IN BUFFER 

;CONVERSION LOOP ; CONTINUE UNTIL THE BUFFER IS EMPTY ; OR A NON-NUMERIC CHARACTER IS FOUND 

CNVERT: LD A, (HU ;GET NEXT CHARACTER CHKDIG: SUB "0·' ..JR C, EREXIT ;ERROR IF < ·'0·' (NOT A DIGIT) CP 9+1 JR NC,EREXIT ;ERROR IF ><sup>~9'"</sup> (NOT A DIGIT) LD C,A ; CHARACTER IS DIGIT, SAVE IT 

;VALID DECIMAL DIGIT SO VALUE := VALUE * 10 VALUE * (8 + 2) ; (VALUE * 8) + (VALUE * 2) PUSH HL ; SAVE BUFFER PO INTER EX DE. HL ; HL = VALUE ADD HL,HL ; * 2 LD E.L ;SAVE TIMES 2 IN DE LD D,H ADD HL.HL ; * 4 ADD HL.HL ; * 8 ADD HL.DE ;VALUE = VALUE * (8+2) 

;ADD IN THE NEXT DIGIT ; VALUE := VALUE + DIGIT LD E.C ;MOVE NEXT DIGIT TO E LD 0.0 ; HIGH BYTE IS 0 ADD HL.DE ; ADD DIGIT TO VALUE EX DE,HL ;DE = VALUE POP HL ;POINT TO NEXT CHARACTER INC HL DJNZ CNVERT ;CONTINUE CONVERSION ;CONVERSION IS COMPLETE. CHECK SIGN EX DE,HL ;HL = VALUE LD A, (NGFLAG) OR A

---

<!-- page:199 -->
**186** CODE CONVERSION 

||..JR
EX
LD
OR
SBC|Z,OKEXIT
DE,HL
HL,O
A
HL,DE|;..JUMPIFTHEVALUEWASPOSITIVE
;ELSEREPLACEVALUEWITH-VALUE
;CLEARCARRY
;SUBTRACTVALUEFROM0|
|---|---|---|---|
|OKEXIT:|;NOER
|RORS,EXITWITH|CARRYCLEAR
|
||OR
RET|A|;CLEARCARRY|
|EREXIT:|;ANERR
|OR.EXITWITHC
|ARRYSET
|
||EX
SCF
RET|DE,HL|;HL=VALUE
;SETCARRYTOINDICATEERROR|
|NGFLAG:|;DATA
DS|1|;SIGNOFNUMBER|
||SAMPLE|EXECUTION:||
|SC4F:|;CONVER
LD
CALL|T.'1234"
HL,SI
DEC2BN|;HL=BASEADDRESSOFS1
;H=04,L=D2HEX|
||;CONVER
LD
CALL|T
/+32767~
HL,S2
DEC2BN|;HL=BASEADDRESSOFS2
;H=7F,L=FFHEX|
||;CONVER
LD
CALL|T
~-32768~
HL,S3
DEC2BN|;HL=BASEADDRESSOFS3
;H=80HEX,L=00HEX|
||..JR|SC4F||
|SI:|DB|4,.'1234~||
|S2:
|DB
|6,"+32767~
||
|S3:|DB
END|6,"-32768~||

---

<!-- page:200 -->
###### Lower-Case to Upper-Case
###### **Translation** (LC2UC) 

4G 

Converts an ASCII lower-case letter to its upper-case equivalent. 

_Procedure:_ The program uses comparisons to determine whether the data is an ASCII lowercase letter. If it is, the program subtracts 20,6 from it, thus converting it to its upper-case equivalent. If it is not, the program leaves it unchanged. 

**Registers Used:** AF 

**Execution Time:** 45 cycles if the original character is a lower-case letter, fewer cycles otherwise **Program Size:** 11 bytes **Data Memory Required:** None 

###### Entry Conditions
###### Exit Conditions
Character in A 

If an ASCII lower-case letter is present in A, then its upper-case equivalent is returned in A. In all other cases, A is unchanged. 

###### Examples
|I.|Data:
Result:|(A)=62'6(ASCIIb)
(A)=4216(ASCIIB)|2.
Data:
Result:|(A)=54'6(ASCIIT)
(A)=5416(ASCIIT)|
|---|---|---|---|---|
|||Title
Name:|Lower-casetoupper-case
LC2UC|translation|
|||Put-pose:|ConvertoneASCIIcharac
lowercaseifnecessary|tertouppercasefrom|
|||Enh'Y:|RegisterA
Lower-case|ASCIIcharacter|
|||Exit:|RegisterA=Upper-case
islowerca|ASCIIcharacterifA
se,elseAisunchanged|
|||Registersused:|A F||

**187**

---

<!-- page:201 -->
**188** CODE CONVERSION 

Time: 45 cycles if A is lower case. less otherwise **Size:** Program 11 bytes Data none LC2UC: CP "a'" .JR C,EXIT ; BRANCH IF < "a" (NOT LOWER CASE) CP .' z '+1 .JR NC.EXIT ; BRANCH IF :> ~ z·" (NOT LOWER CASE) SUB "a"-/A" ; CHANGE ... a· .... "'z'" into ·'A·' •• ,··z·" EXIT: RET 

SAMPLE EXECUTION: 

SC4G: ;CONVERT LOWER CASE E TO UPPER CASE LD A. /e" CALL LC2UC ;A=/E/=45H ;CONVERT LOWER CASE Z TO UPPER CASE LD A. / z" CALL LC2UC ; A= .. ' Z "=5AH ;CONVERT UPPER CASE A TO UPPER CASE A LD A. "A" CALL LC2UC ;A=/A/=41H .JR SC4G 

END

---

<!-- page:202 -->
###### **ASCII to EBCDIC Conversion** (ASC2EB) 

4H 

Converts an ASCII character to its EBCDIC equivalent. 

_Procedure:_ The program uses a simple table lookup with the data as the index and address EBCDIC as the base. A printable ASCII character with no EBCDIC equivalent is translated to an EBCDIC space (4016); a non-printable ASCII character with no EBCDIC equivalent is translated to an EBCDIC NUL (0016). 

**Registers Used:** AF, DE, HL 

**execution Time:** 55 cycles 

**Program Size:** II bytes, plus 128 bytes for the conversion table 

**Data Memory Required:** None 

###### Entry Conditions
###### Exit Conditions
ASCII character in A 

EBCDIC equivalent in A 

###### Examples
- I. Data: (A) = 35'6 (ASCII 5) 3. Data: (A) = 2A'6 (ASCII *) Result: (A) = F5'6 (EBCDIC 5) Result: (A) = 5C'6 (EBCDIC *) 

- 2. Data: (A) = 77'6 (ASCII w) Result: (A) = A6'6 (EBCDIC w) 

|Title
Name:|ASCIItoEBCDICconversion
ASC2EB|
|---|---|
|PUt-pose:|ConvertanASCIIcharactertoits
correspondingEBCDICcharacter|
|Enh'Y:|RegisterA
ASCI Ichat"acter"|
|Edt:|RegisterA
EBCDICcharacter.|

**189**

---

<!-- page:203 -->
**190** CODE CONVERSION 

Registers used: AF,DE,HL Time: 55 cycles Size: Program 11 bytes Data 128 bytes for the table 

ASC2EB: LD HL,EBCDIC ;GET BASE ADDRESS OF EBCDIC TABLE AND 0111111113 ;BE SURE BIT 7 = 0 LD E,A ;USE ASCII AS INDEX INTO EBCDIC TABLE LD D,O ADD HL,DE LD A, (HU ;GET EBCDIC RET 

;ASCII TO EBCDIC TABLE 

A PRINTABLE ASCII CHARACTER WITH NO EBCDIC EQUIVALENT IS TRANSLATED TO AN EBCDIC SPACE (040H), A NONPRINTABLE ASCII CHARACTER ; WITH NO EQUIVALENT IS TRANSLATED TO A EBCDIC NUL (oOOH) EBCDIC: 

||NUL
SOH
STX
ETX
EOT
ENQ
ACK
BEL|;ASCII|
|---|---|---|
|DB|
000H,OOlH,002H,003H,037H,02DH,02EH,02FH|
;EBCDIC|
|;|BS
HT
LF
VT
FF
CR
SO
SI|;ASCII|
|DB|016H,005H,025H,00BH,00CH,OODH,OOEH,00FH|;EBCDIC|
||DLE
DCl
DC2
DC3
DC4
NAK
SYN
ETB|;ASCII|
|DB|010H,011H,012H,013H,03CH,03DH,032H,026H|;EBCDIC|
||CAN
EM
SUB
ESC
IFS
IGS
IRS
IUS|;ASCII|
|DB|018H,019H,03FH,027H,01CH,01DH,01EH,01FH
|;EBCDIC|
|,|SPACE!
..
$ ;:;
&|; ASCII|
|DB|040H,05AH,07FH,07BH,05BH,06CH,050H,OODH|;EBCDIC
|
|,|(
)
l*
+,
/|;ASCII|
|DB|04DH,05DH,05CH,04EH,06BH,060H,04BH,061H
 
|;EBCDIC
|
||o
1
2
345
6
7
|;ASCII
|
|DB|OFOH,OFIH,OF2H,OF3H,OF4H,OF5H,OF6H,OF7H|;EBCDIC|
|,|8
9
<
>?|;ASCII|
|DB|OF8H,OF9H,07AH,05EH,04CH,07EH,06EH,06FH|;EBCDIC|
|;|@
ABC
D
E
F
G|;ASCII|
|DB|07CH,OCIH,OC2H,OC3H,OC4H,OC5H,OC6H,OC7H|;EBCDIC|
|,|H
I
J
K
L
M
N
0|;ASCII|
|DB|OC8H,OC9H,ODIH,OD2H,OD3H,OD4H,OD5H,OD6H|;EBCDIC|
|,|P
Q
R
STU
V
W|;ASCII|
|DB|
OD7H,OD8H,OD9H,OE2H,OE3H,OE4H,OE5H,OE6H
 
 
 
 
 
|;EBCDIC
|
||X
Y
Z
(
\
]
A|;ASCII|
|DB|OE7H,OE8H,OE9H,040H,OEOH,040H,040H,06DH|;EBCDIC|
|,|abc
d
_e_
f
g|;ASCII|
|DB|
009H,081H,082H,083H,084H,085H,086H,087H|;EBCDIC|
||hi
j
kim
n
0|;ASCII|
|DB|
088H,089H,091H,092H,093H, 094H,095H, 096H|;EBCDIC|
|,|p
q
r
stu
v
w|; ASCII|
|DB|
 
097H,098H,099H,OA2H,OA3H,OA4H,OA5H,OA6H
 
 
 
|
;EBCDIC
|
||)(
y
z
{
}
DEL
|; ASCII
|
|DB|OA7H,OA8H,OA9H,OCOH,06AH,ODOH,OAIH,007H|;EBCDIC|

---

<!-- page:204 -->
4H ASCII TO EBCDIC CONVERSION (ASC2EB) **191** 

###### SC4H:
**SAMPLE EXECUTION: ; CONVERT ASC I I** -' A -' **TO EBCD I** C **LD A,** -'A-' **; ASCI I** ---A-' **CALL ASC2EB ; EBCD I** C -' A -' **OC 1 H ; CONVERT ASC I I** '1 -' **TO EBCD I C LD A,'1' ;ASCII '1' CALL ASC2EB ; EBCD I C** '1 -' **OF 1 H ;CONVERT ASCII** 'a' **TO EBCDIC LD A,** -' a -' **; ASC I I** -' a-' **CALL ASC2EB ; EBCD I** C -' a -' **081 H . .JR SC4H END**

---

<!-- page:205 -->
41 

###### **EBCDIC to ASCII Conversion** (EB2ASC) 

Converts an EBCDIC character to its ASCII equivalent. 

_Procedure:_ The program uses a simple table lookup with the data as the index and address ASCII as the base. A printable EBCDIC character with no ASCII equivalent is translated to an ASCII space (2016); a non-printable EBCDIC character with no ASCII equivalent is translated to an ASCII NUL (00 16)' 

Registers Used: AF, DE, HL Execution Time: 48 cycles 

Program Size: 9 bytes, plus 256 bytes for the conversion table 

Data Memory Required: None 

###### Entry Conditions
###### Exit Conditions
EBCDIC character in A 

ASCII equivalent in A 

###### Examples
- I. Data: (A) = 85'6 (EBCDIC e) 2. Data: (A) = 4E'6 (EBCDIC +) Result: (A) = 65'6 (ASCII e) Result: (A) = 2B'6 (ASCII +) 

|Title
Name:|EBCDICtoASCIIconversion
EB2ASC|
|---|---|
|Purpose:|ConvertanEBCDICcharactertoits
correspondingASCIIcharacter|
|Entr'y:|RegisterA
EBCDICcharacter|
|Exit:|RegisterA
ASCIIcharacter|
|Registersused:|AF,DE,H L|

###### 192

---

<!-- page:206 -->
41 EBCDIC TO ASCII CONVERSION (EB2ASC) **193** 

Time: 48 cycles Size: Program 9 bytes Data 256 bytes for the table 

EB2ASC: 

|LD|HL.ASCII|;OETBASEADDRESSOFASCIITABLE|
|---|---|---|
|LD|E.A|;USEEBCDICASINDEX|
|LD|D.O||
|ADD|HL.DE||
|LD
RET|A.(HU|;OETASCIICHARACTER|

,EBCDIC TO ASCII TABLE , A PRINTABLE EBCDIC CHARACTER WITH NO ASCII EQUIVALENT IS , TRANSLATED TO AN ASCII SPACE (020H). A NONPRINTABLE EBCDIC CHARACTER ; WITH NO EQUIVALENT IS TRANSLATED TO AN ASCII NUL (OOOH) ASCII : , NUL SOH STX ETX HT DEL ;EBCDIC 

|,|NUL
SOH
STX
ETX
HT
DEL|;EBCDIC|
|---|---|---|
|DB|OOOH,OOlH,002H,003H.OOOH.009H,OOOH,07FH|;ASCII|
|·|VT
FF
CR
SO
SI|;EBCDIC|
|
DB|OOOH.OOOH,OOOH,OOBH.OOCH,OODH.OOEH,OOFH
 
 
 
 
|,ASCII|
|;|DLE
DCl
DC2
DC3
BS|;EBCDIC|
|DB|010H.OI1H,012H,013H,000H.OOOH.008H,OOOH
 
 
 
 
 
|;ASCII
|
|·
|CAN
EM
IFS
lOS
IRS
IllS
|,EBCDIC|
|
DB|018H.019H,OOOH.OOOH,OlCH.OIDH,OlEH,OlFH
 
 
|;ASCII
|
|;|LF
ETB
ESC|;EBCDIC|
|DB|OOOH,OOOH,OOOH,OOOH,OOOH,OOAH,017H,OlBH
 
 
|;ASCII
|
|·|ENQ
ACK
BEL|;EBCDIC
|
|
DB|OOOH,OOOH.OOOH.OOOH.OOOH.005H.006H,007H
 
|; ASCII
|
|·|SYN
EOT|,EBCDIC|
|
DB|OOOH.OOOH,016H,OOOH.000H,OOOH.OOOH.004H
 
 
|;ASCII
|
|·|DC4
NAK
SUB|;EBCDIC|
|
DB|OOOH,000H,OOOH.OOOH,014H.015H,OOOH.OIAH
|; ASCII
|
|·|SPACE|;EBCDIC|
|
DB|~
~,OOOH.OOOH.OOOH.OOOH.OOOH,OOOH,OOOH
 
|;ASCII
|
|;|•
<
(
+|;EBCDIC
|
|DB|OOOH.OOOH,~~
,~.~,~<~,~(~,~+~,~
~|;ASCII
|
|·|t.
|;EBCDIC|
|
DB|~t.~,OOOH,OOOH.OOOH.OOOH.OOOH,OOOH,OOOH|;ASCII
|
|_, r_
|!
$ ~
)
,
|;EBCDIC
|
|DB|OOOH, OOOH,~!~,~$~•.' ~
~,~).',.';.',~.'|; ASCII
|
|,
|_-_
_I_
|;EBCDIC
|
|DB|~_~,~/~,OOOH,OOOH,OOOH.OOOH,OOOH.OOOH
|, ASCII
|
|,|:
,
'Yo
>?|;EBCDIC|
|DB|**OOOH,OOOH,'I'**
,'~'**,'X','-',')','?'**|;ASCII|
|;||;EBCDIC|
|DB|OOOH,OOOH,OOOH,OOOH.OOOH,OOOH,OOOH,OOOH|;ASCII
|
|,|...
•
#
@"
"
|;EBCDIC|
|DB|**oaOH,'"**
**,':**~**,'#','@'"",'='**
 
 
 
|;ASCII
|
|,
|abc
d
e
f
9|;EBCDIC
|
|DB|OOOH,~a~,~b~,~c",~d~ ,~e" ,~f~ ,~g"|; ASCII
|
||h
i|;EBCDIC|

---

<!-- page:207 -->
###### **194** CODE CONVERSION 

|DB|~h~,~i-',OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|; ASCII|
|---|---|---|
||j
k
1
m
n
0
p
|;EBCDIC|
|DB|OOOH,~j~
,~k~,-'1"**,'"m''',"n'","'0","'p.l'**|; ASCII|
||q
r|;EBCDIC|
|DB|~q~**_,"y-'_**,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|;ASCII|
||s
t
u
v
w
x|;EBCDIC|
|DB|OOOH,~-~**,"'s.l','t',""'u'","'v'"**,**"w",**
~x~|
;ASCII|
||y
z|;EBCDIC|
|DB|~y~**,'z"-** ,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|
; ASCII|
|||
;EBCDIC|
|DB|OOOH,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|
;ASCII|
|;||;EBCDIC|
|DB|OOOH,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|
; ASCII|
||{
A
B
C
D
E
F
G
|
;EBCDIC|
|DB|"{"**,"A'**,**'8"-**
**,"C"**<sup>**,-'Do""**</sup>
**,""E'"**
,~F~**,....0 ...**|
; ASCII|
||H
I|;EBCDIC|
|DB|~H"**,"1"**,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|;ASCII|
||}
J
K
L
M
N
0
P
|;EBCDIC|
|DB|~}~**,'J'", ....K ...**,"L"
,~M"**,-'N'","'0'" ,"'p'"**|;ASCII|
||
Q
R|;EBCDIC|
|DB|~Q'"**,'R'"**,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|
; ASCII|
||\
S
T
U
V
W
X|;EBCDIC|
|DB|~\~,OOOH,~S~,~T~,~U~,~V·',**'W"',**
~X'"|
;ASCII|
||Y
Z|
;EBCDIC|
|DB|~y~,"'Z~,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|
;ASCII|
|;|
0
1
2
3
4
5
6
7|
;EBCDIC|
|DB|~O~,**"1-',-'2 1"-**
**,"'3"-**
**,-'4"-**
**,"'5"-**
**,"6"-**
**,-'7"-**|
; ASCII|
||9|
;EBCDIC|
|DB|~9~,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH,OOOH|
;ASCII|

###### SAMPLE EXECUTION: 

SC4I: 

;CONVERT EBCDIC ~A~ TO ASCII LD A,OC1H ;EBCDIC ~A~ CALL EB2ASC ;ASCII "'A~ = 041H ;CONVERT EBCDIC ~1'" TO ASCII LD A,OF1H ;EBCDIC ~1" CALL EB2ASC ; ASCI I "1" = 031H ;CONVERT EBCDIC ~a" TO ASCII LD A,OS1H ; EBCDIC .' a'" CALL EB2ASC ; ASCII **"'a'" =** 061H JR SC4I END

---

<!-- page:208 -->
5A 

###### **Memory Fill** (MFILL) 

Places a specified value in each byte of a memory area of known size, starting at a given address. 

_Procedure:_ The program stores the specified value in the first byte and then uses a block move to fill the remaining bytes. The block move simply transfers the value a byte ahead during each iteration. 

**Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 21 cycles per byte plus 50 cycles overhead 

**Program Size:** II bytes 

**Data Memory Required:** None 

###### Special Cases:
- I. A size of 000016 is interpreted as 10000 16, It therefore causes the program to fill 65,536 bytes with the specified value. 

2. Filling areas occupied or used by the program itself will cause unpredictable results. Obviously, filling the stack area requires special caution, since the return address is saved there. 

###### Entry Conditions
###### Exit Conditions
Starting address of memory area in **HL** 

Area size (number of bytes) in Be 

Value to be placed in memory in A 

The area from the base address through the number of bytes given by the area size is filled with the specified value. The area thus filled starts at BASE and continues through BASE + SIZE - 1 (BASE is the base address and SIZE is the area size). 

###### Examples
- I. Data: Value = FFI6 2. Data: Value = 00 16 (Z80 operation code for NOP) Area size (in bytes) = 038016 Area size (in bytes) = I C65 16 Base address = IAEO l6 Base address = E34C 16 

- Result: FF16 placed in addresses IAE0 16 through Result: 00 16 placed in addresses E34C16 through IE5F16 FFB0 16 

**195**

---

<!-- page:209 -->
**196** Ar:?RAY MANIPULATION 

||Title
Name:|Memo:;tr-yfill
MFILL|
|---|---|---|
||Purpose:|Fillanareaofmemorywithavalue|
||Entry:|RegisterH=
RegisterL
RegisterB
RegisterC=
RegisterA=
Highbyteofbaseaddress
Lowbyteofbaseaddress
Highbyteofareasize
Lowbyteofareasize
Valuetobeplacedinmemory|
|||Note:Asizeof0isinterpretedas65536|
||Exit:|Areafilledwithvalue|
||Registersused:|AF.BC.DE.HL|
||Time:|Approximately21cyclesperbyteplus
50cyclesoverhead|
||Size:|Program11bytes|
|||Data
None|
|MFILL:|LD
LD
LD
INC
DEC
LD
OR
RET
LDIR
RET
(HU.A
D.H
E.L
DE
BC
A.B
C
Z|:FILLFIRSTBYTEWITHVALUE
:DESTINATIONPTR=SOURCEPTR+1
:ELIMINATE FIRSTBYTEFROMCOUNT
:ARETHEREMOREBYTESTOFILL?
:NO.RETURN- SIZEWAS1
:YES.USEBLOCKMOVETOFILLREST
:BYMOVINGVALUEAHEAD1BYTE|
||SAMPLEEXECUTIO|N:|
|SC5A:|:FILLBF1THROU
LD
HL,BFl
LD
BC,SIZE|GHBF1+15WITH00
:STARTINGADDRESS
I
JNUMBEROFBYTES|

---

<!-- page:210 -->
5A MEMORY FILL (MFILL) **197** 

SIZEl SIZE2 8F1 : 8F2: 

|LD
CALL|A,O
MFILL
;VALUETOFILL
;FILLMEMORY|
|---|---|
|;FILL
LD
LD|
BF2THROUGH
HL,BF2
BC,SIZE2
BF2+l999WITHFF
;STARTINGADDRESS
;NUMBEROFBYTES|
|LD
CALL|A,OFFH
MFILL
;VALUETOFILL
;FILLMEMORY|
|JR|SC5A|
|EQU|16
,SIZEOFBUFFER1
(10HEX)|
|EQU
DS
DS|2000
SIZE1
SIZE2
; SIZEOFBUFFER2
(07DOHEX)|
|END||

---

<!-- page:211 -->
58 

###### **Block Move** (BLKMOV) 

Moves a block of data from a source area to a destination area. 

_Procedure:_ The program determines if the base address of the destination area is within the source area. If it is, then working up from the base address would overwrite some sourcedata. To avoid overwriting, the program works down from the highest address (this is sometimes called a _move right)._ If the base address of the destination area is not within the source area, the program simply moves the data starting from the lowest address (this is sometimes called a _move left)._ An area size (number of bytes to move) of 000016 causes an exit with no memory changed. The program provides automatic address wraparound mod 64K. 

###### Entry Conditions
Base address of source area in **HL** Base address of destination area in DE Number of bytes to move in register BC 

###### **Registers Used:** AF, BC, DE, HL 

**Execution Time:** 21 cycles per byte plus 97 cycles overhead if data can be moved starting from the lowest address (i.e., left) or 134 cycles overhead if data must be moved starting from the highest address (i.e., right) because of overlap. 

**Program Size:** 27 bytes 

**Data Memory Required:** None 

###### Special Cases:
- I. A size (number of bytes to move) of 0 causes an immediate exit with no memory changed. 

2. Moving data to or from areas occupied or used by the program itself or by the stack will have unpredictable results. 

###### Exit Conditions
The block of memory is moved from the source area to the destination area. If the number of bytes to be moved is NBYTES, the base address of the destination area is DEST, and the base address of the source area is SOURCE, then the data in addresses SOURCE through SOURCE + NBYTES - I is moved to addresses DEST through DEST + NBYTES - 1. 

###### Examples
- I. Data: Number of bytes to move = 0200 16 Base address of destination area = 05DI 16 Base address of source area = 035E I6 

Result: The contents of locations 035E I6 through 055D I6 are moved to 05DI 16 through 07DO l6 

2. Data: Number of bytes to move = IB7 AI6 Base address of destination area = C946 16 Base address of source area = C300 16 

Result: The contents of locations C300 16 through DE79 16 are moved to C946 16 through E4BF I6 

###### 198

---

<!-- page:212 -->
5B BLOCK MOVE (BLKMOV) **199** 

Note that Example 2 is a more difficult problem than Example I because the source and destination areas overlap. If, for instance, the program were simply to move data to the destination area starting from the lowest address, it would initially move the contents of C30016 to C94616. 

This would destroy the old contents of C94616, which are needed later in the move. The solution to this problem is to move the data starting from the highest address if the destination area is above the source area but overlaps it. 

|TitIe
Name:|BlockMove
BLKMOV||
|---|---|---|
|Purpose:|Movedatafromsourcetodestination||
|Entry:|Register'H=Highbyteofsourceaddress
||
||RegisterL=Lowbyteofsou,rceaddress
||
||RegisterD=Highbyteofdestinationaddress
RegisterE=Lowbyteofdestinationaddress
RegisterB=Highbyteofnumberofbytestomo
RegisterC=Lowbyteofnumberofbytestomov|,
ve,
e|
|Exit:|Datamoved fromsourcetodestination||
|Registersus|ed:AF,BC,DE,HL||
|Time:|21cyclesperbyteplus97cyclesoverhead
ifnooverlapexists,134cyclesoverhead
ifoverlapoccurs||
|Size:|Program27bytes||

BLKMOV: 

|LD
OR|A,B
C
,ISSIZEOFAREAO?|
|---|---|
|RET|Z
,YES,RETURNWITHNOTHINGMOVED|
|,DETER
, IT(O
,STAR
,(MOD|MINEIFDESTINATIONAREAISABOVESOURCEAREAANDOVERLAPS
VERLAPCANBEMOD64K).
OVERLAPOCCURSIF
TINGDESTINATIONADDRESSMINUSSTARTINGSOURCEADDRESS
64K)ISLESSTHANNUMBEROFBYTESTOMOVE|
|EX|DE,HL
,CALCULATEDESTINATION- SOURCE|
|PUSH|HL
,SAVEDESTINATION|
|AND|A
,CLEARCARRY|

---

<!-- page:213 -->
###### **200** ARRAY MANIPULATION 

||SBC
AND
SBC
POP
EX
JR|HL.DE
A
HL.BC
HL
DE.HL
NC.DOLEFT|~THENSUBTRACTAREASIZE
~RESTOREDESTINATION
~JUMPIFNOPROBLEMWITHOVERLAP|
|---|---|---|---|
||~DESTI
~MOVE 
ADD
DEC
EX
ADD
DEC
EX
LDDR
RET|NATIONAREA
FROMHIGHEST
HL.BC
HL
DE.HL
HL,BC
HL
DE.HL
ISABO
ADDR|VESOURCEAREAANDOVERLAPSIT
ESSTOAVOIDDESTROYINGDATA
~SOURCE=SOURCE+LENGTH- 1
~DEST=DEST+LENGTH- 1
~BLOCKMOVEHIGHTOLOW|
|DOLEFT:|~ORDIN
LDIR
RET|ARYMOVESTARTING|ATLOWESTADDRESS
~BLOCKMOVELOWTOHIGH|

###### SAMPLE EXECUTION: 

|SOURCE
DEST
LEN|EQU
EQU
EQU|2000H
2010H
llH|~BASEADDRESSOFSOURCEAREA
~BASEADDRESSOFDESTINATIONAREA
~NUMBEROFBYTESTOMOVE|
|---|---|---|---|
|SC5B:|~MOVE
LD
LD
LD
CALL|11HEXBYTESFROM
HL.SOURCE
DE.DEST
BC.LEN
BLKMOV|2000-2010HEXTO2010-2020HEX
~MOVEDATAFROMSOURCETODESTINATION|
||JR|SC5B||
||END|||

---

<!-- page:214 -->
###### Two-Dimensional Byte Array
###### **Indexing** (D2BYTE) 

5C 

Calculates the address of an element of a two-dimensional byte-length array, given the base address of the array, the two subscripts of the element, and the size of a row (that is, the number of columns). The array is assumed to be stored in row major order (that is, by rows) and both subscripts are assumed to begin at O. 

_Procedure:_ The program multiplies the row size (number of columns in a row) times the row subscript (since the elements are stored by rows) and adds the product to the column subscript. It then adds the sum to the base address. The program performs the multiplication using a 

**Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 1100 cycles, depending mainly on the amount of time required to perform the multiplication. 

**Program Size:** 44 bytes 

**Data Memory Required:** Four bytes anywhere in memory to hold the return address (two bytes starting at address RETADR) and the column subscript (two bytes starting at address SS2). 

standard shift-and-add algorithm (see Subroutine 6A). 

###### Entry Conditions
###### Exit Conditions
**Order in stack (starting from the top)** 

Less significant byte of return address More significant byte of return address 

Address of element in HL 

Less significant byte of column subscript More significant byte of column subscript 

Less significant byte of the size of a row (in bytes) More significant byte of the size of a row (in bytes) 

Less significant byte of row subscript More significant byte of row subscript 

Less significant byte of base address of array More significant byte of base address of array 

###### Examples
1. Data: Base address = 3COO'6 Column subscript = 0004'6 Size of row (number of columns) = 0018'6 Row subscript = 0003'6 

Result: Element address = 3COO'6 + 0003'6 * 0018'6 + 0004'6 = 3COO'6 + 0048'6 + 0004'6 = 3C4C'6 

That is, the address of ARRAY(3,4) is 3C4C'6 

**201**

---

<!-- page:215 -->
###### **202** ARRAY MANIPULATION 

|Note that all subscripts are hexadecimal|Result:
Element address=6A4A'6 +0002,6*0050,6+|
|---|---|
|
(3516=5310)'|0035'6=6A4A'6 + 00AO'6 + 003516=
6BIF|
|The general formulais|16
Thatis, the addressofARRAY(2,35)is|
|ELEMENT ADDRESS=ARRAY BASE
ADDRESS+ROWSUBSCRIPT*ROWSIZE|6BIF'6|
|+ COLUMN SUBSCRIPT|Notethatwerefer to the_size_ofthe row subscript; the sizeisthenumberofconsecutive
memory addresses for which the subscript has
the same value. Thisisalso the numberofbytes|
|2.
Data:
Base address=6A4A'6
Column subscript=0035'6
Sizeofrow (number of columns)=0050'6
Row subscript=0002'6|from the starting address of an elementtothe
starting address of the element with the same
column subscriptbuta row subscript one larger.|

|Title
Name:|Two-dimensionalbytearrayindexing
D2BYTE|
|---|---|
|Purpose:|Giventhebaseaddressofabytearray,two
subscripts'I~.'J'.andthesizeofthefirst
subscriptinbytes,calculatetheaddressof
A[I.JJ.Thearrayisassumedtobestoredin
rowmajororder(A[O,OJ.A[O,lJ,••••A[K,LJ),
andbothdimensionsareassumedtobeginat
zeroasinthefollowingPascaldeclaration:
A:ARRAY[O••2.0••7JOFBYTE;|
|Entry:|TOPOFSTACK
Lowbyteofreturnaddress.
Highbyteofreturnaddress,
Lowbyteofsecondsubscript(columnelement),;
Highbyteofsecondsubscript(columnelement),;
Lowbyteoffirstsubscriptsize,inbytes,
Highbyteoffirstsubscriptsize,inbytes.
Lowbyteoffirstsubscript(rowelement),
Highbyteoffhostsubscript(rowelement),
Lowbyteofarraybaseaddress,
Highbyteofarraybaseaddress.
NOTE:|
||Thefirstsubscriptsizeislengthofarow
inbytes|

---

<!-- page:216 -->
5C TWO-DIMENSIONAL BYTE ARRAY INDEXING (D2BYTE) **203** 

|Exit:||RegisterH=High
RegisterL=Low|byteofelementaddress
byteofelementaddress|
|---|---|---|---|
|Registers|used:|AF,BC,DE,HL||
|Time:||Approximately110|0cycles|
|Size:||Program44bytes
Data
4bytes||

D2BYTE: 

,SAVE RETURN ADDRESS POP HL LD (RETADR),HL ,GET SECOND SUBSCRIPT POP HL LD (SS2),HL ;GET SIZE OF FIRST SUBSCRIPT (ROW LENGTH), FIRST SUBSCRIPT POP DE ; GET LENGTH OF ROW POP BC ;GET FIRST SUBSCRIPT ;MULTIPLY FIRST SUBSCRIPT * ROW LENGTH USING SHIFT AND ADD ; ALGORITHM. PRODUCT IS IN HL LD HL,O ; PRODUCT = 0 LD A,15 ;COUNT = BIT LENGTH - 1 MLP: SLA E ;SHIFT LOW BYTE OF MULTIPLIER RL D ;ROTATE HIGH BYTE OF MULTIPLIER JR NC,MLPl ; JUMP IF MSB OF MULTIPLIER = 0 ADD HL,BC ;ADD MULTIPLICAND TO PARTIAL PRODUCT MLP1: ADD HL,HL ;SHIFT PARTIAL PRODUCT DEC A JR NZ,MLP ; CONTINUE THROUGH 15 BITS ;DO LAST ADD IF MSB OF MULTIPLIER IS 1 OR D ;SIGN FLAG = MSB OF MULTIPLIER JP P, MLP2 ADD HL, BC ;ADD IN MULTIPLICAND IF SIGN = 1 ;ADD IN SECOND SUBSCRIPT MLP2: LD DE, (SS2) ADD HL,DE ;ADD BASE ADDRESS TO FORM FINAL ADDRESS POP DE ;GET BASE ADDRESS OF ARRAY ADD HL,DE ;ADD BASE TO INDEX ;RETURN TO CALLER LD DE, (RETADR) ;RESTORE RETURN ADDRESS TO STACK PUSH DE RET ; DATA

---

<!-- page:217 -->
**204** ARRAY MANIPULATION 

|RETADR:
SS2:|DS
DS|2
2|,TEMPORARYFORRETURNADDRESS
,TEMPORARYFORSECONDSUBSCRIPT|
|---|---|---|---|
||SAMPLE|EXECUTION:||
|SC5C:|LD
PUSH
LD
PUSH|HL,ARY
HL
HL,(SUBS1)
HL|;PUSHBASEADDRESSOFARRAY
,PUSHFIRSTSUBSCRIPT|
||
LD
PUSH
LD
PUSH
CALL|
HL,(SSUBS1)
HL
HL,(SUBS2)
HL
D2BYTE|,PUSHSIZEOFFIRSTSUBSCRIPT
;PUSHSECONDSUBSCRIPT
,CALCULATEADDRESS
,FORTHEINITIALTESTDATA
;HL=ADDRESSOFARY(2,4)
=ARY+(2*8)+4
,
=ARY+20(CONTENTSARE21)
;NOTEBOTHSUBSCRIPTSSTARTAT0|
||JR|SC5C||
||;DATA|||
|SUBS1 :
|DW|2
|,SUBSCRIPT1
|
|SSUBS1:|DW|8|;SIZEOFSUBSCRIPT1|
|SUBS2:|DW|4|,SUBSCRIPT2|
|,THEAR
ARY:|RAY(3 
DB
DB
DB
END|ROWSOF8COLUM
1,2,3**,4**,5
9,10,11,12,1
17,18,19,20,2|NS)
,6 ,7,8
3,14,15,16
1,22,23,24|

---

<!-- page:218 -->
###### Two-Dimensional Word Array
###### **Indexing** (02WORO) 

50 

Calculates the starting address of an element of a two-dimensional word-length (l6-bit) array, given the base address of the array, the two subscripts of the element, and the size of a row in bytes. The array is assumed to be stored in row major order (that is, by rows) and both subscripts are assumed to begin at O. 

_Procedure:_ The program multiplies the row size (in bytes) times the row subscript (since the elements are stored by row), adds the product to the doubled column subscript (doubled because each element occupies two bytes), and adds the sum to the base address. The program uses a 

**Registers Used:** AF, BC, DE, HL 

- **Execution Time:** Approximately IlOO cycles, depending mainly on how long it takes to multiply row size times row subscript 

**Program Size:** 45 bytes 

**Data Memory Required:** Four bytes anywhere in memory to hold the return address (two bytes starting at address RETADR) and the column subscript (two bytes starting at address SS2) 

standard shift-and-add algorithm (see Subroutine _6A)_ to multiply. 

###### Entry Conditions
###### Exit Conditions
**Order In stack (starting at the top)** 

Less significant byte of return address More significant byte of return address 

Less significant byte of column subscript More significant byte of column subscript 

Starting address of element in **HL** The element occupies the address in **HL** and the next higher address 

Less significant byte of size of rows (in bytes) More significant byte of size of rows (in bytes) 

Less significant byte of row subscript More significant byte of row subscript 

Less significant byte of base address of array More significant byte of base address of array 

###### Examples
- I. Data: Base address = 5El416 Column subscript = 0008 16 Size of a row (in bytes) = 00lC16 (i.e., each row has 001410 or 000E16 word-length elements) 

- Row SUbscript = 0005 16 

Result: Element starting address = 5EI416 + 0005 16 * 00lC 16 + 0008 16 * 2 = 5EI416 + 008Cl6 + 0010 16 = 5EB0 16 That is, the starting address of ARRAY(5,8) is 5EB0 16 and the element occupies 5EB0 16 and 5EBI 16 

**205**

---

<!-- page:219 -->
###### **206** ARRAY MANIPULATION 

2. Data: Base address = BI00 16 Column subscript = 000216 Size of a row (in bytes) = 0008 16 (i.e., each row has four word-length elements) 

Row subscript = 0006 16 

- Result: Element starting address = BlOO16 + 000616 * 0008 16 + 000216 * 2 = BI0016 + 003016 + 000416 = B13416 

- That is, the starting address of ARRAY(6,2) is B13416 and the element occupies B13416 and B135 16 

- The general formula is ELEMENT STARTING ADDRESS = ARRAY BASE ADDRESS + ROW SUBSCRIPT * SIZE OF ROW + COLUMN SUBSCRIPT * 2 

Note that one parameter ofthis routine is the size of a row in bytes. The size for word-length elements is the number of columns per row times 2 (the size of an element in bytes). The reason we chose this parameter rather than the number of columns or the maximum column index is that this parameter can be calculated once (when the array bounds are determined) and used whenever the array is accessed. The alternative parameters (number of columns or maximum column index) would require extra calculations during each indexing operation. 

|Title
Name:|Two-dimensIonalwordarrayindexing
D2WORD|
|---|---|
|Purpose:|Giventhebaseaddressofa wordarray,two
subscripts'I','J',andthesizeofthefirst
subscriptinbytes,calculatetheaddressof
A[I,Jl.Thearrayisassumedtobestoredin
rowmajororder(A[O,Ol,A[O,ll,•••,A[K,Ll),
andbothdimensionsareassumedtobeginat
zeroasinthefollowingPascaldeclaration:
A:ARRAV[O••2,O••7lOFWORD~|
|Entry:|TOPOFSTACK|
||Lowbyteofreturnaddress,
Highbyteofreturnaddress,|
||Lowbyteofsecondsubscript(columnelement)
Highbyteofsecondsubscript(columnelement);
Lowbyteoffirstsubscriptsize,inbytes,
Highbyteoffirstsubscriptsize,inbytes,
Lowbyteoffirstsubscript(rowelement),
Highbyteoffirstsubscript(rowelement),
Lowbyteofarraybaseaddress,
Highbyteofarraybaseaddress,
NOTE:|
||Thefirstsubscriptsizeislengthofa row
inwordsif2|

---

<!-- page:220 -->
5D 1WO~DIMENSIONAL WORD ARRAY INDEXING (D2WORD) **207** 

Exit: Register H = High byte of element address Register L = High byte of element address Registers used: AF.BC.DE.HL Time: Approximately 1100 cycles Size: Program 45 bytes Data 4 bytes 

D2WORD: 

||~SAVE
POP
LD
~GET 
POP
ADD
LD
~GET 
|RETURNADDRESS
HL
(RETADR),HL
SECONDSUBSCRIPT,
HL
HL,HL
(SS2),HL
SIZEOFFIRSTSUB
|MULTIPLYBY2FORWORD-LENGTHELEMENTS
p~2
SCRIPT(ROWLENGTH),FIRSTSUBSCRIPT
|
|---|---|---|---|
||POP|DE|~GETLENGTHOFROW|
||POP|BC|:GETFIRSTSUBSCRIPT|
||:MULT
:ALG
|IPLYFIRSTSUBSCR
ORITHM.PRODUCTI
|IPT*ROWLENGTHUSINGSHIFTAND ADD
SINHL
|
||LD|HL.O|:PRODUCT=0|
|MLP:|LD|A.15|;COUNT=BITLENGTH- 1|
||SLA
|E|:SHIFTLOWBYTEOFMULTIPLIER
|
||RL|D|:ROTATEHIGHBYTEOFMULTIPLIER|
||JR
|NC,MLP1
|:JUMPIFMSBOFMULTIPLIER=0
|
||ADD
|HL,BC
|;ADDMULTIPLICANDTOPARTIALPRODUCT|
|MLP1:|ADD
|HL,HL
|:SHIFTPARTIALPRODUCT|
||DEC|A||
||JR|NZ,MLP|:CONTINUETHROUGH15BITS|
||:ADD
|MULTIPLICANDINL|ASTTIMEIFMSBOFMULTIPLIERIS1|
||OR
JP
ADD
:ADD|o
P,MLP2
HL.BC
INSECONDSUBSCRI
|:SIGNFLAG=MSBOFMULTIPLIER
~ADDINMULTIPLICANDIFSIGN=1
PT|
|MLP2:|LD
ADD|DE,(SS2)
HL,DE||
||:ADD 
|BASEADDRESSTOF
|ORMFINALADDRESS
|
||POP|DE|:GETBASEADDRESSOFARRAY|
||ADD|HL,DE|:ADDBASETOINDEX|
||:RETU
LD
|RNTOCALLER
DE,(RETADR)
|:RESTORERETURNADDRESSTOSTACK|
||PUSH
RET|DE||

---

<!-- page:221 -->
**208** ARRAY MANIPULATION 

,DATA RETADR: DS 2 ~TEMPORARY FOR RETURN ADDRESS SS2: DS 2 ,TEMPORARY FOR SECOND SUBSCRIPT SAMPLE EXECUTION: 

|SC5D:|LD
PUSH
LD
PUSH
LD
PUSH
LD
PUSH|HL.ARY
HL
HL. (SUBS1)
HL
HL. (SSUBS1)
HL
HL.(SUBS2)
HL|~PUSHBASEADDRESSOFARRAY
,PUSH FIRST SUBSCRIPT
,PUSHSIZEOFFIRST SUBSCRIPT
;PUSHSECONDSUBSRIPT|
|---|---|---|---|
||CALL|D2WORD|;CALCULATEADDRESS
;FORTHEINITIALTESTDATA
;HL=ADDRESSOFARY(2.4)
ARY+(2*16)+4*2
•
=ARY+40(CONTENTSARE2100H)
~NOTEBOTHSUBSCRIPTSSTARTAT0|
||JR|SC5D||
||~DATA|||
|SUBS1:
SSUBSl:|DW
DW|2
16|~SUBSCRIPT1
;SIZEOFSUBSCRIPT 1|
|SUBS2:|DW|4|~SUBSCRIPT2|
|;THEAR|RAY(3|ROWSOF8COLUM|NS)|
|ARY:|DW
DW
DW|0100H.0200H.03
0900H,1000H. 11
1700H.1800H.19|00H.0400H.0500H.0600H.0700H.0800H
00H.1200H.1300H,1400H.1500H.1600H
00H.2000H.2100H.2200H.2300H.2400H|

END

---

<!-- page:222 -->
5E 

###### N-Dimensional Array
###### **Indexing** (NDIM) 

Calculates the starting address of an element of an N-dimensional array given the base address and N pairs of sizes and subscripts. The size of a dimension is the number of bytes from the starting address of an element to the starting address of the element with an index one larger in the dimension but the same in all other dimensions. The array is assumed to be stored in row major order (that is, organized so that subscripts to the right change before subscripts to the left). 

Note that the size of the rightmost subscript is simply the size of the elements (in bytes); the size of the next subscript is the size of the elements times the maximum value of the rightmost subscript plus I, and so forth. All subscripts are assumed to begin at O. Otherwise, the user must normalize the subscripts. (See the second example at the end of the listing.) 

_Procedure:_ The program loops on each dimension, calculating the offset in that dimension as the subscript times the size. If the size is an easy 

###### Entry Conditions
**Registers Used:** AF, Be, DE, HL 

**Execution Time:** Approximately 1300 cycles per dimension plus 165 cycles overhead (depending mainly on how much time is required to perform the multiplications) 

**Program Size:** 120 bytes 

**Data Memory Required:** Five bytes anywhere in memory to hold the return address (two bytes starting at address RETADR), the accumulated offset (two bytes starting at address OFFSET), and the number of dimensions (one byte at address NUMDIM) 

**Special Case:** If the number of dimensions is 0, the program returns with the base address in HL. 

case (an integral power of2), the program reduces the multiplication to left shifts. Otherwise, it performs each multiplication using the shiftand-add algorithm of Subroutine 6A. Once the program has calculated the overall offset, it adds that offset to the base address to obtain the starting address of the element. 

###### Exit Conditions
**Order In stack (starting from the top)** 

Less significant byte of return address More significant byte of return address 

Less significant byte of number of dimensions More significant byte of number of dimensions (not used) 

Starting address of element in **HL** 

   - The element occupies memory addresses START through START + SIZE - I, where START is the calculated address and SIZE is the size of an element in bytes. 

- Less significant byte of size of rightmost dimension 

- More significant byte of size of rightmost dimenSIOn 

Less significant byte of rightmost subscript More significant byte of rightmost subscript 

**209**

---

<!-- page:223 -->
###### **210** ARRAV MANIPULATION 

Less significant byte of size of leftmost dimenSlOn 

More significant byte of size of leftmost dimension 

Less significant byte of leftmost subscript 

More significant byte of leftmost subscript 

Less significant byte of base address of array More significant byte of base address of array 

###### Example
1. Data: Base address = 3C00 16 Number of dimensions = 0003 16 Rightmost subscript = 0005 16 Rightmost size = 0003 16 (3-byte entries) Middle subscript = 0003 16 Middle size = 0012 16 (six 3-byte entries) Leftmost subscript = 000416 Leftmost size = 007E16 (seven sets of six 3- byte entries) 

   - Result: Element starting address = 3COO 16 + 0005 16 * 0003 16 + 0003 16 * 0012 16 + 0004 16 * 007E 16 = 3C00 16 + 000F 16 + 0036 16 + 0lF8 16 = 3E3D 16 

      - That is, the element is ARRAY(4,3,5); it occupies addresses 3E3D 16 through 3E3F 16 (the maximum values of the various subscripts are 6 (leftmost) and 5 (middle) with each element occupying three bytes) 

The general formula is STARTING ADDRESS = BASE ADDRESS + _L_ N-I SUBSCRIPT j * SIZE j i=O 

where 

N is the number of dimensions SUBSCRIPT j is the ith subscript SIZE j is the size of the ith dimension 

Note that we use the size of each dimension as a parameter to reduce the number of repetitive multiplications and to generalize the procedure. The sizes can be calculated and saved as soon as the bounds of the array are known. Those sizes can then be used whenever indexing is performed on that array. Obviously, the sizes do not change if the bounds are fixed, and they should not be recalculated as part of each indexing operation. The sizes are also general, since the elements can themselves consist of any number of bytes.

---

<!-- page:224 -->
5E N~DIMENSIONAL ARRAY INDEXING (NDIM) **211** 

|Title
Name:|N-dimensionalarrayindexing
NDIM|
|---|---|
|Purpose:|Calculatetheaddressofanelementinan
N-dimensionalarraygiventhebaseaddress.
Npairsofsizeinbytesandsubscript.andthe
numberofdimensionsofthearray.Thearrayis
assumedtobestoredinrowmajororder
(A[0.0.01.A[0.0.11•••••A[0.1.01.A[0.1.11••••).
Also.itisassumedthatalldimensionsbegin
at0asinthefollowingPascaldeclaration:
A:ARRAY[0••10.0••3.0••51OFSOMETHING
Forarraysthatdonotbeginat0boundaries.
normalizationmustbeperformedbeforecalling
thisroutine.Anexampleisgivenattheend.|
|Entry:|TOPOFSTACK
Lowbyteofreturnaddress.
Highbyteofreturnaddress.
Lowbyteofnumberdimensions.
Highbyteofnumberdimensions(notused).
LowbyteofdimN-lsize
HighbyteofdimN-lsize
LowbyteofdimN-lsubscript
HighbyteofdimN-lsubscript
LowbyteofdimN-2size
Highbyteofdim N-2size
Lowbyteofdim N-2subscript
Highbyteofdim N-2subscript|
||Lowbyteofdim 0size
Highbyteofdim 0size
Lowbyteofdim 0subscript
Highbyteofdim 0subscript
Lowbyteofarraybaseaddress
Highbyteofarraybaseaddress
NOTE:
Allsizesareinbytes|
|Exit:|RegisterH=Highbyteofaddress
RegisterL=Lowbyteofaddress|
|Registersused:|AF.BC.DE.HL|
|Time:|Approximately1300cyclesperdimension
plus165cyclesoverhead|

---

<!-- page:225 -->
**212** ARRAY MANIPULATION 

Size: Program 120 bytes Data 5 bytes 

NDIM: ;POP PARAMETERS POP HL LD (RETADR),HL ;QFFSET := 0 LD HL,O LD (OFFSET),HL ;GET NUMBER OF DIMENSIONS AND TEST FOR 0 POP HL LD A,L LD (NUMDIM),A ;GET NUMBER OF DIMENSIONS OR A ;TEST FOR 0 JR Z,ADBASE ;RETURN WITH BASE ADDRESS IN HL ; IF THERE ARE NO DIMENSIONS 

;LOOP ON EACH DIMENSION ; DOING OFFSET := OFFSET + (SUBSCRIPT * SIZE) LOOP: POP DE ;GET SIZE POP HL ;GET SUBSCRIPT CALL NXTOFF ;OFFSET := OFFSET + (SUBSCRIPT * SIZE) LD HL,NUMDIM DEC (HU ;DECREMENT NUMBER OF DIMENSIONS JR NZ,LOOP ;CONTINUE THROUGH ALL DIMENSIONS ADBASE: ;CALCULATE STARTING ADDRESS OF ELEMENT ;OFFSET = BASE + OFFSET LD HL,(OFFSET) POP DE ; GET BASE ADDRESS ADD HL,DE ;SUM WITH OFFSET ;RESTORE RETURN ADDRESS AND EXIT LD DE,(RETADR) PUSH DE RET 

,-----------------------------;SUBROUTINE NXTOFF ; PURPOSE: OFFSET := OFFSET + (SUBSCRIPT * SIZE); ; ENTRY: OFFSET = CURRENT OFFSET DE = CURRENT SIZE OF THIS DIMEMSION ; HL = CURRENT SUBSCRIPT ;EXIT: OFFSET = OFFSET + (SUBSCRIPT + SIZE); ;REGISTERS USED: AF, BC. DE, HL **J------------------------------**

---

<!-- page:226 -->
5E N-DIMENSIONAL ARRAY INDEXING (NDIM) **213** 

|NXTOFF:|PUSH|HL
;SAVECURRENTSUBSCRIPTINSTACK|
|---|---|---|
||~CHECK|IFSIZEIS
 
POWER
OF2LESSTHAN256|
||LD
|A,D
 
|
||OR|A
;HIGHBYTE=0?|
||JR|NZ,BIGSZ
;JUMPIFSIZEISLARGE|
||LD
|A,E
 
;A=LOWBYTEOFSIZE
|
||LD|HL,EASYAY
;HL=BASEADDRESSOFEASYAY|
||LD
|B,SZEASY
 
 
;B=SIZEOFEASYARRAY|
||LD|C,O
;C=SHIFTCOUNTER|
|EASYLP:|||
||CP|(HU|
||JR|
Z,ISEASY
;JUMPIFSIZEISAPOWEROF2|
||INC
|HL
 
;INCREMENTTONEXTBYTEOFEASYAY
|
||INC
|C
 
;INCREMENTSHIFTCOUNTER
|
||DJNZ|EASYLP
;DECREMENTCOUNT|
||JR|BIGSZ
 
;JUMPIFSIZEISNOTEASY|
|ISEASY:|POP
|HL
 
;GETSUBSCRIPT
|
||LD|A,C
;GETNUMBEROFSHIFTS|
||OR|A
 
;TESTFOR0|
||JR|Z,ADDOFF
;JUMPIFSHIFTFACTOR=0|
||;ELEMEN
|TSIZE*SUBSCRIPTREDUCESTOLEFTSHIFTS
 
|
||LD|B,A
;B=SHIFTCOUNT|
|SHIFT:||
|
||ADD
|HL,HL
 
;MULTIPLYSUBSCRIPTBY2
|
||DJNZ
|SHIFT
 
;CONTINUEUNTILDONE
|
||JR|ADDOFF
~DONESOADDOFFSET+SUBSCRIPT|
|BIGSZ:|||
||;SIZEI
;ELEME
POP|SNOTPOWEROF2,MULTIPLY
NTSIZETIMESSUBSCRIPTTHEHARDWAY
BC
~GETSUBSCRIPT|
||;MULTIP
~ALGOR
;BC= 
  
|LYFIRSTSUBSCRIPT*ROWLENGTHUSINGSHIFTANDADD
ITHM.RESULTISINHL
 SUBSCRIPT(MULTIPLICAND)
|
||~DE
 
|SIZE (MULTIPLIER)
 
 °|
||LD|HLO
;PRODUCT=|
|MLP:|
LD|,
   
A,15
~COUNT=BITLENGTH-
1|
||SLA|E
;SHIFTLOWBYTEOFMULTIPLIER|
||RL|D
 
;ROTATEHIGHBYTEOFMULTIPLIER
°|
||JR|NC,MLP1
; •.JUMPIFMSBOFMULTIPLIER=|
||ADD|
HL,BC
 
~ADDMULTIPLICANDTOPARTIALPRODUCT|
|MLP1:|ADD
|HL,HL
 
;SHIFTPARTIALPRODUCT|
||DEC|A|
||
JR|
NZ,MLP
;CONTINUETHROUGH15 BITS|
||~ADDIN
|
 MULTIPLICAND
 
 
LASTTIMEIFMSBOFMULTIPLIERIS1
|
||OR
**.** JP|D
p,ADDOFF
;SIGNFLAG=MSBOFMULTIPLIER|

---

<!-- page:227 -->
**214** ARRAY MANIPULATION 

||ADD|HL.BC|~ADDINMULTIPLICANDIFSIGN
1|
|---|---|---|---|
|ADDOFF:|;ADDS|UBSCRIPT*SIZE|TOOFFSET|
||EX|DE.HL||
||LD|HL.(OFFSET)|;GETOFFSET
*|
||ADD|HL.DE
|;ADDPRODUCTOFSUBSCRIPT SIZE
|
||LD
RET|(OFFSET).HL|;SAVEOFFSET|
|EASYAY:|||;SHIFTFACTOR
|
||DB|1|;0|
||DB|2|; 1
|
||DB|4|;2|
||DB|8|;3|
||DB|16|;4|
||DB|32|;5|
||DB|64|;6|
||DB|128
|;7|
|SZEASY|EQU|$-EASYAY||
||;DATA|||
|RETADR:|DS|2|;TEMPORARYFORRETURNADDRESS|
|OFFSET:
|DS
|2
|;TEMPORARYFORPARTIALOFFSET
|
|NUMDIM:|DS|1|;NUMBEROFDIMENSIONS|

SAMPLE EXECUTION: SC5E: ;FIND ADDRESS OF AYH1.3.0] SINCE LOWER BOUNDS OF ARRAY 1 ARE ALL ZERO IT IS NOT NECESSARY TO NORMALIZE THEM ;PUSH BASE ADDRESS OF ARRAY 1 LD HL.AYI PUSH HL ; PUSH SUBSCRIPT/SIZE FOR DIMENSION 1 LD HL.l PUSH HL ; SUBSCRIPT LD HL.A1SZ1 PUSH HL ;SIZE ; PUSH SUBSCRIPT/SIZE FOR DIMENSION 2 LD HL.3 PUSH HL ; SUBSCRIPT LD HL.A1SZ2 PUSH HL ; SIZE ,PUSH SUBSCRIPT/SIZE FOR DIMENSION 3 LD HL.O

---

<!-- page:228 -->
5E N-DIMENSIONAL ARRAY INDEXING (NDIM) **215** 

PUSH HL ; SUBSCRIPT LD HL.AISZ3 PUSH HL ;SIZE ;PUSH NUMBER OF DIMENSIONS LD HL.AIDIM PUSH HL CALL NDIM ;CALCULATE ADDRESS ;AY = STARTING ADDRESS OF ARY1(1,3,0) = ARY + (1*126) + (3*21) + (0*3) = ARY + 189 

;CALCULATE ADDRESS OF AY2[-1.6J SINCE LOWER BOUNDS OF AY2 DO NOT START AT O. SUBSCRIPTS MUST BE NORMALIZED ;PUSH BASE ADDRESS OF ARRAY 2 LD HL.AY2 PUSH HL ; PUSH (SUBSCRIPT - LOWER BOUND)/SIZE FOR DIMENSION 1 LD HL.-l LD DE.-A2DIL ;NEGATIVE OF LOWER BOUND ADD HL,DE ;ADD NEGATIVE TO NORMALIZE TO 0 PUSH HL ; SUBSCRIPT LD HL,A2SZ1 PUSH HL ;SIZE 

; PUSH (SUBSCRIPT - LOWER BOUND)/SIZE FOR DIMENSION 2 LD HL,6 LD DE.-A2D2L ;NEGATIVE OF LOWER BOUND ADD HL,DE ; ADD NEGATIVE TO NORMALIZE TO 0 PUSH HL ; SUBSCRIPT LD HL.A2SZ2 PUSH HL ;SIZE 

;PUSH NUMBER OF DIMENSIONS LD HL,A2DIM PUSH HL CALL NDIM ;CALCULATE ADDRESS ;AY=STARTING ADDRESS OF ARY1(-1,6) =ARY+«(-1)-(-S»*18)+«6-2)*2) =ARY + 80 JR SCSE 

|;DATA
;AYl:|
ARRA|Y[AIDI
|L••AIDIH.AID2L
|••AID2H.AID3L•
 
|•AID3Hl3-BYTEELEMENTS
|
|---|---|---|---|---|---|
|;||[0|30|
SO|6]|
|AIDIM|EQU|
3||;NUMB|EROFDIMENSIONS|
|AIDIL|EQU|
0||;LOW|BOUNDOFDIMENSION1|
|AIDIH|EQU|
3||;HIGH|BOUNDOFDIMENSION1|
|AID2L|EQU|
0||;LOW|BOUNDOFD IMENSION2|
|AID2H|EQU|
5||;HIGH|BOUNDOFDIMENSION2|

---

<!-- page:229 -->
###### **216** ARRAY MANIPULATION 

|AID3L|EQU
|0|,LOWB
|OUNDOFDIMENSION3
|
|---|---|---|---|---|
|AID3H|EQU
|6|,HIGH
|BOUNDOFDIMENSION3
|
|AISZ3|EQLI
|3
|,SIZE
|OFELEMENTINDIMENSION3
|
|AISZ2|EQU
|«AID3H-AID3L)+1)*AISZ3|,SIZE|OFELEMENTINDIMENSION2|
|AISZl|EQU|«AID2H-AID2L)+1)*AISZ2|;SIZE|OFELEMENTINDIMENSION1|
|AY1:|DS|«AIDIH-AID1L)+1)*AISZ1|;ARRAY||
|;AY2:|ARRAY[|AIDIL••AIDIH.A1D2L••A1D2HJ
 
|OFWOR|D|
|;|[
|-5••
-1
2..10 J|||
|A2DIM|EQU
|2|;NUMBE|ROFDIMENSIONS|
|A2D1L|EQU
|-5|;LOWB|OUNDOFDIMENSION1|
|A2D1H|EQU
|-1|;HIGH|BOUNDOFDIMENSION1.|
|A2D2L
|EQU
|2
|;LOWB|OUNDOFDIMENSION2|
|A2D2H
|EQU
|10|;HIGH
|BOUNDOFDIMENSION2
|
|A2SZ2|EQU
|2|;SIZE|OFELEMENTINDIMENSION2|
|A2SZ1
|EQU
|«A2D2H-A2D2L)+1)*A2SZ2
|;SIZE
|OFELEMENTINDIMENSION1
|
|AY2:|DS|«A2DIH-A2D1L)+1)*A2SZ1|;ARRAY||

END

---

<!-- page:230 -->
###### **16·Bit Multiplication** (MUL 16) 

6A 

Multiplies two 16-bit operands and returns the less significant (l6-bit) word of the product. _Procedure:_ The program uses an ordinary shift-and-add algorithm, adding the multiplicand to the partial product each time it finds a 1 bit in the multiplier. The partial product and the mUltiplier are shifted left 15 times (the number of bits in the multiplier minus 1) to produce proper alignment. The more significant 16 bits of the product are lost. 

Registers Used: AF. Be, DE, HL Execution Time: Approximately 865 to 965 cycles, depending largely on the number of I bits in the multiplier 

Program Size: 22 bytes 

Data Memory Required: None 

###### Entry Conditions
###### Exit Conditions
Multiplicand in HL Multiplier in DE 

Less significant word of product in HL 

###### Examples
1. Data: Multiplier = 0012 16 Multiplicand = 0301 16 Result: Product = 44B2 16 The more significant word is O. 

Note that MULl6 returns only the less significant word of the product to maintain compati- 

2. Data: Multiplier = 3701 16 Multiplicand = A045 16 Result: Product = AB55 16 This is actually the less significant 16-bit word of the 32-bit product 22FIAB55 16 • 

bility with other 16-bit arithmetic operations. The more significant word of the product is lost. 

|Title|16-bitMultiplication|
|---|---|
|Name:|MUL16|
|Purpose:|Multiply2signedorunsigned16-bitwordsand
returna16-bitsignedorunsignedproduct|

**217**

---

<!-- page:231 -->
**218** ARITHMETIC 

||||Answersneedingmorethan16bits:bitshigher
thanbit15arelost|
|---|---|---|---|
||Entry:||RegisterL=Lowbyteofmultiplicand
RegisterH=Highbyteofmultiplicand
RegisterE=Lowbyteofmul tipliet-
RegisterD=Highbyteofmultiplier|
||Exit:||Product=multiplicand*multiplier
RegisterL=Lowbyteofproduct
RegisterH=Highbyteofproduct|
||Regist|ersused:|AF.BC,DE,HL|
||Time:||Approximately865to965cycles|
||Size:||Program
22bytes|
|MUL16:|: INITIA|LIZEPAR
|TIALPRODUCT.BITCOUNT
|
||LD
LD|C,L
8,H|:BC=MULTIPLIER|
||LD
LD|
HL.O
A.15|:PRODUCT=0
:COUNT=B ITLENGTH-
1|
|HLP:|:SHIFT-
IFM
:
PR
: SHIF|AND-ADD 
SBOFMUL
ODUCT
TPARTIAL|ALGORITHM
TIPLIERIS1rADDMULTIPLICANDTOPARTIAL
PRODUCT.MULTIPLIERLEFT1 BIT|
||SLA
RL|E
0|: SHIFTMULTIPLIERLEFT1 BIT|
|HLP1 :|
JR
ADD|
NC.MLP1
HL.BC|;JUMPIFMS8OFMULTIPLIER=0
,ADDMULTIPLICANDTOPARTIALPRODUCT|
||ADD
DEC|HL.HL
A|,SHIFTPARTIALPRODUCTLEFT|
||JR|NZ.MLP|;CONTINUEUNTILCOUNT=0|
||:ADDM|ULTIPLICAN|DONELASTTIMEIFMSBOFMULTIPLIERIS1|
||OR
RET
ADD
RET|D
P
HL,BC|SIGNFLAG=MSBOFMULTIPLIER
EXITIFMSBOFMULTIPLIERIS0
ADDMULTIPLICANDTOPRODUCT|
||SAMPLE|EXECUTIO|N:|

---

<!-- page:232 -->
6A 16-81T MULTIPLICATION (MUL 16) **219** 

SC6A: 

|LD
LD|HL,-2
DE,1023|;HL=MULTIPLICAND
;DE=MULTIPLIER|
|---|---|---|
|CALL|MUL16|;16-BITMULTIPLY
;RESULTOF1023*-2=-2046=OFS02H
REGISTERL=02H|
|||H=F8H|
|JR|SC6A||
|END|||

---

<!-- page:233 -->
68 

###### **16·Bit Division** (SDIV16, UDIV16) 

Divides two 16-bit operands and returns the quotient and the remainder. There are two entry points: SDIVI6 divides two 16-bit signed operands, whereas UDIVI6 divides two 16-bit unsigned operands. If the divisor is 0, the Carry flag is set to I and both quotient and remainder are set to 0; otherwise, the Carry flag is cleared. 

_Procedure:_ If the operands are signed, the program determines the sign of the quotient and takes the absolute values of any negative operands. It must also retain the sign of the dividend, since that determines the sign of the remainder. The program then performs an unsigned division using a shift-and-subtract algorithm. It shifts the quotient and dividend left, placing a I bit in the quotient each time a trial subtraction is successful. If the operands are signed, the program must negate (that is, subtract from 0) the quotient or remainder if either is negative. The 

Registers Used: AF, BC. DE. HL 

Execution Time: Approximately 1770 to 2340 cycles, depending largely on how many trial subtractions are successful and thus require the replacement of the previous dividend by the remainder 

Program Size: 104 bytes 

Data Memory Required: 3 bytes anywhere in RAM for the sign of the quotient (address SQUaT), the sign of the remainder (address SREM), and a divide loop counter (address COUNT) 

Special Case: If the divisor is 0, the program returns with the Carry set to 1, and both the quotient and the remainder set to O. 

Carry flag is cleared if the division is proper and set if the divisor is O. A 0 divisor also causes a return with the quotient and remainder both sct to O. 

###### Entry Conditions
###### Exit Conditions
Dividend in HL Divisor in DE 

Quotient in HL 

Remainder in DE 

If the divisor is non-zero, Carry = 0 and the result is normal. 

If the divisor is 0, Carry = I and both quotient and remainder are 0000. 

###### Examples
I. Data: Dividend = 03E0 16 Divisor = 00B6 16 

Result: Quotient (from UDIVI6) = 0005 16 Remainder (from UDIV16) = 0052 16 Carry = 0 (no divide-by-O error) 

2. Data: Dividend = D73A 16 Divisor = 02F 1 16 Result: Quotient (from SDIV16) = FFF3 16 Remainder (from SDIV16) = FD77 16 Carry = 0 (no divide-by-O error) 

###### 220

---

<!-- page:234 -->
6B 16-BIT DIVISION (SDIV16, UDIV16) **221** 

The remainder of a signed division may be either positive or negative. In this procedure, the remainder always takes the sign of the dividend. A negative remainder can easily be converted into one that is always positive. Simply subtract 

1 from the quotient and add the divisor to the remainder. The result of Example 2 is then 

Quotient = FFF216 = -14 10 Remainder (always positive) = 0068 16 

|Title
Name:||16-bitDivision
SDIV16,UDIV16|
|---|---|---|
|Purpose:||SDIV16
Divide2signed16-bitwordsandreturna
16-bit*ignedquotientandremainder|
|||UDIV16
Divide2unsigned16-bitwordsandreturna
16-bitunsignedquotientandremainder|
|Entry:||RegisterL
RegisterH
RegisterE
RegisterD
Lowbyteofdividend
Highbyteofdividend
Lowbyteofdivisor
Highbyteofdivisor|
|Exit:||RegisterL
Lowbyteofquotient
RegisterH
Highbyteofquotient
RegisterE
Lowbyteofremainder
RegisterD=Highbyteofremainder|
|||Ifnoerrorsthen
carry:=0
else
divide-by-zeroerror
carry:=1
quotient:=0
remainder:=0|
|Registers|used:|AF,BC,DE,HL|
|Time:||Approximately1770to2340cycles|
|Size:||Program108bytes
Data
3bytes|

---

<!-- page:235 -->
**222** ARITHMETIC 

###### ,SIGNED DIVISION SDIV16: 

JDETERMINE SIGN OF QUOTIENT BY EXCLUSIVE ORING HIGH BYTES J OF DIVIDEND AND DIVISOR. QUOTIENT IS POSITIVE IF SIGNS , ARE THE SAME. NEGATIVE IF SIGNS ARE DIFFERENT , JREMAINDER HAS SAME SIGN AS DIVIDEND LD A.H ,GET HIGH BYTE OF DIVIDEND LD (SREM).A ,SAVE AS SIGN OF REMAINDER XOR 0 ,EXCLUSIVE OR WITH HIGH BYTE OF DIVISOR LD (SQUOT).A ,SAVE SIGN OF QUOTIENT 

,TAKE ABSOLUTE VALUE OF DIVISOR 

LD A.D OR A JP P.CHKDE ,JUMP IF DIVISOR IS POSITIVE SUB A ,SUBTRACT DIVISOR FROM ZERO SUB E LD E,A SBC A.A ,PROPAGATE BORROW (A=FF IF BORROW) SUB o LD 0, A. 

###### ,TAKE ABSOLUTE VALUE OF DIVIDEND 

###### CHKDE: 

###### DODIV: 

###### DOREM: 

|LD|A,H||
|---|---|---|
|OR|A.||
|JP
SUB
|P.DODIV
A.
|,JUMPIFDIVIDENDISPOSITIVE
,SUBTRACTDIVIDENDFROMZERO|
|SUB|L
||
|LD|L,A.||
|SBC|A.A|,PROPAGATEBORROW(A=FFIFBORROW)|
|SUB|H
||
|LD|H,A.||
|,DIVIDE
CALL|ABSOLUTEVALUES
UDIV16|
|
|RET|C|,EXIT IFDIVIDEBYZERO|
|,NEGATE
|QUOTIENTIF IT
|ISNEGATIVE|
|LD|A.(SQUOT)||
|OR|A.||
|JP
|P.DOREM
|,JUMPIFQUOTIENTISPOSITIVE
|
|SUB
SUB|A.
L|,SUBTRACTQUOTIENTFROMZERO|
|LD
|L,A
||
|SBC
|A.A|,PROPAGATEBORROW(A=FFIFBORROW)|
|SUB|H||
|LD|H,A.||
|,NEGATE|REMAINDERIF IT
|ISNEGATIVE|
|LD
OR|A.(SREM)
A.||

---

<!-- page:236 -->
6B 16-BIT DIVISION (SDIV16, UDIV16) **223** 

RET P ;RETURN IF REMAINDER IS POSITIVE SUB A ;SUBTRACT REMAINDER FROM ZERO SUB E LD E,A SBC A,A ;PROPAGATE BORROW (A=FF IF BORROW) SUB D LD D,A RET ;UNSIGNED DIVISION UDIV16: ; CHECK FOR DIVISION BY ZERO LD A,E OR D JR NZ,DIVIDE ; BRANCH IF DIVISOR IS NON-ZERO LD HL,O ;DIVIDE BY 0 ERROR LD D,H LD E,L SCF ;SET CARRY, INVALID RESULT RET DIVIDE: LD C,L ;C = LOW BYTE OF DIVIDEND/QUOTIENT LD A,H ;A = HIGH BYTE OF DIVIDEND/QUOTIENT LD HL,O ;HL = REMAINDER LD B,16 ;16 BITS IN DIVIDEND OR A ;CLEAR CARRY TO START 

DVLOOP: 

;SHIFT NEXT BIT OF QUOTIENT INTO BIT 0 OF DIVIDEND ;SHIFT NEXT MOST SIGNIFICANT BIT OF DIVIDEND INTO ; LEAST SIGNIFICANT BIT OF REMAINDER ;BC HOLDS BOTH DIVIDEND AND QUOTIENT. WHILE WE SHIFT A ; BIT FROM MSB OF DIVIDEND, WE SHIFT NEXT BIT OF QUOTIENT ; IN FROM CARRY ;HL HOLDS REMAINDER , ;DO A 32-BIT LEFT SHIFT, SHIFTING ; CARRY TO C, C TO A, A TO L, L TO H RL C ;CARRY (NEXT BIT OF QUOTIENT) TO BIT 0, RLA ; SHIFT REMAINING BYTES RL L RL H ;CLEARS CARRY SINCE HL WAS 0 ;IF REMAINDER IS GREATER THAN OR EQUAL TO DIVISOR, NEXT ; BIT OF QUOTIENT IS 1. THIS BIT GOES TO CARRY PUSH HL ;SAVE CURRENT REMAINDER SBC HL,DE ;SUBTRACT DIVISOR FROM REMAINDER CCF ,COMPLEMENT BORROW SO 1 INDICATES ; A SUCCESSFUL SUBTRACTION ; (THIS IS NEXT BIT OF QUOTIENT) JR C,DROP ;JUMP IF REMAINDER IS )= DIVIDEND EX (SP),HL ;OTHERWISE RESTORE REMAINDER

---

<!-- page:237 -->
**224** ARITHMETIC 

###### DROP: 

||INC|SP|;DROPREMAINDERFROMTOPOFSTACK|
|---|---|---|---|
||INC
DJNZ|SP
DVLOOP|;CONTINUEUNTILALLBITSDONE|
||;SHIFT
EX
RL
LD
RLA
LD
OR
RET|LASTCARRY
DE,HL
C
L,C
H,A
A
BIT|INTOQUOTIENT
,DE=REMAINDER
,CARRYTOC
,L=LOWBYTEOFQUOTIENT
,H=HIGHBYTEOFQUOTIENT
,CLEARCARRY,VALIDRESULT|
|SQUOT:
SREM:
COUNT:|,DATA
DS
DS
DS|1
1
1|,SIGNOFQUOTIENT
,SIGNOFREMAINDER
,DIVIDELOOPCOUNTER|
||SAMPLE|EXECUTION:||
|SC6B:|LD
LD
CALL|HL,-1023
DE,123
SDIV16|;SIGNEDDIVISION
,HL=DIVIDEND
,DE=DIVISOR
;QUOTIENTOF-1023_I_123=-s
, L=FSH
, H=FFH
;REMAINDEROF-1023_I_123=-39
, E=D9H
, D=FFH|
||LD
LD
CALL|HL,64513
DE,123
UDIV16|,UNSIGNEDDIVISION
,HL=DIVIDEND
,DE=DIVISOR
,QUOTIENTOF64513_I_123=524
, L=OCH
; H=02H
,REMAINDEROF64513_I_123=61
, E=3DH
, D=OOH|
||JR
END|SC6B||

---

<!-- page:238 -->
###### **16·Bit Comparison** (CMP16) 

6C 

Compares two 16-bit operands and sets the flags accordingly. The Zero flag always indicates whether the numbers are equal. If the operands are unsigned, the Carry flag indicates which is larger (Carry = 1 if subtrahend is larger and 0 otherwise). If the operands are signed, the Sign flag indicates which is larger (Sign = 1 if subtrahend is larger and 0 otherwise); two's complement overflow is considered and the Sign flag is inverted if it occurs. 

_Procedure:_ The program subtracts the subtrahend from the minuend. If two's complement overflow occurs (Parity / Overflow flag = 1), the program inverts the Sign flag by EXCLUSIVE ORing the sign bit with 1. This requires an extra right shift to retain the Carry in bit 7 initially, since XOR always clears Carry. The program then sets Carry to ensure a non-zero result and shifts the data back to the left. The extra left 

Registers Used: AF, HL 

Execution Time: 30 cycles if no overflow, 57 cycles if overflow 

Program Size: II bytes 

Data Memory Required: None 

shift uses ADC _A,A_ rather than RLA to set the Sign and Zero flags (RLA would affect only Carry). Bit 0 of the accumulator must be 1 after the shift (because the Carry was set), thus ensuring that the Zero flag is cleared. Obviously, the result cannot be 0 if the subtraction causes two's complement overflow. Note that after an addition or subtraction, PE (Parity/Overflow flag = 1) means "overflow set" while PO (Parity / Overflow flag = 0) means "overflow clear." 

###### Entry Conditions
###### Exit Conditions
Minuend in HL Subtrahend in DE 

Flags set as if subtrahend had been subtracted from minuend, with a correction if two's complement overflow occurred. 

Zero flag = 1 if the subtrahend and minuend are equal; 0 if they are not equal. 

Carry flag = 1 if subtrahend is larger than minuend in the unsigned sense; 0 if it is less than or equal to the minuend. 

Sign flag = 1 if subtrahend is larger than minuend in the signed sense; 0 if it is less than or equal to the minuend. This flag is corrected (inverted) if two's complement overflow occurs. 

**225**

---

<!-- page:239 -->
**226** ARITHMETIC 

###### Examples
1. Data: Minuend (HL) = 03EI 16 3. Data: Minuend (HL) = A45D 16 Subtrahend (DE) = 07E4 16 Subtrahend (DE) = 77EI 16 

Result: Carry = I, indicating subtrahend is larger in Result: Carry= 0, indicating subtrahend is not larger unsigned sense. in unsigned sense. 

Zero = 0, indicating operands are not equal. Zero = 0, indicating operands are not equal. Sign = I, indicating subtrahend is larger in Sign = I, indicating subtrahend is larger in signed sense. signed sense. 

2. Data: Minuend (HL) = C51A 16 Subtrahend (DE) = C51A 16 

Result: Carry = 0, indicating subtrahend is not larger in unsigned sense. 

Zero = I, indicating operands are equal. Sign = 0, indicating subtrahend is not larger in signed sense. 

In Example 3, the minuend is a negative two's complement number, whereas the subtrahend is a positive two's complement number. Subtracting produces a positive result (3C7CI6) with two's complement overflow. 

|Title
Name:|16-bitCompare
CMP16|
|---|---|
|Purpose:|Compare 216-bitsignedorunsignedwordsand
returntheC,Z,Sflagssetorcleared|
|Entry:|RegisterL=
RegisterH=
RegisterE=
RegisterD
Lowbyteofminuend
Highbyteofminuend
Lowbyteofsubtrahend
Highbyteofsubtrahend|
|Exit:|Flagsreturnedbasedonminuend- subtrahend
Ifboththeminuendandsubtrahendare2~s
complementnumbers,thenusetheZandS
flagsJ
ElseusetheZandCflags
IFminuend=subtrahendTHEN
Z=l,S=O,C=O
IFminuend>subtrahendTHEN
Z=O,S=O,C=O
IFminuend<subtrahendTHEN
Z=O,S=l,C=l|
|Registersused:|AF,HL|
|Time:|30cyclesifnooverflow,else57cycles|

---

<!-- page:240 -->
6C 16-81T COMPARISON (CMP16) **227** 

###### Size: Program 11 bytes 

CMP16: 

|OR|A|;CLEARCARRY|
|---|---|---|
|SBC|HL,DE|;SUBTRACTSUBTRAHENDFROMMINUEND|
|RET|PO|;RETURNIFNOOVERFLOW|
|LD|A,H|;OVERFLOW-
INVERTSIGNFLAG|
|RRA||;SAVECARRYINBIT 7|
|XOR|01000000B|;COMPLEMENTBIT 6 (SIGN BIT)|
|SCF||;ENSUREANON-ZERORESULT|
|ADC|A,A|;RESTORECARRY,COMPLEMENTEDSIGN
;ZEROFLAG=0FORSURE|
|RET|||

###### SAMPLE EXECUTION: 

SC6C: ;COMPARE -32768 (8000 HEX) AND 1 ;SINCE -32768 IS THE MOST NEGATIVE 16-BIT NUMBER, THIS COMPARISON WILL SURELY CAUSE OVERFLOW LD HL,-32768 LD DE,1 CALL CMP16 ;CY = 0, _Z_ = 0, S 1 ;COMPARE -4 (FFFC HEX) AND -1 (FFFF HEX) LD HL,-4 LD DE,-l CALL CMP16 ;CY 1, _Z_ = 0, S 1 ; COMPARE -1234 AND -1234 LD HL,-1234 LD DE,-1234 CALL CMP16 ;CY = 0, _Z_ = 1, s = 0 JR SC6C END

---

<!-- page:241 -->
###### Multiple-Precision Binary Addition
(MPBADD) 

6D 

Adds two multi-byte unsigned binary numbers. Both numbers are stored with their least significant bytes at the lowest address. The sum replaces the addend. The length of the numbers (in bytes) is 255 or less. 

_Procedure:_ The program clears the Carry flag initially and adds the operands one byte at a time, starting with the least significant bytes. The final Carry flag reflects the addition of the most significant bytes. A length of 00 causes an immediate exit with no addition. 

Registers Used: AF, B, DE, HL 

- Execution Time: 46 cycles per byte plus 18 cycles overhead 

Program Size: II bytes 

Data Memory Required: None 

Special Case: A length of 0 causes an immediate exit with the addend unchanged. The Carry flag is cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of addend in HL Base address of adder in DE Length of the operands in bytes in B 

Addend replaced by addend plus adder 

###### Example
<!-- Start of picture text -->
I.  Data:  Length of operands (in bytes)  =  6
Addend  =  19D028AI93EA l6
Adder  =  293EABF059C7 16
Result:  Addend  =  430ED491EDBI l6
Carry  =  0
<!-- End of picture text -->

<!-- Start of picture text -->
Tit Ie  Multiple-Precision  Binary  Addition
Name:  MPBADD
Purpose:  Add 2  arrays  of  binary  bytes
Array!  = Array!  +  Array2
<!-- End of picture text -->

<!-- Start of picture text -->
228
<!-- End of picture text -->

---

<!-- page:242 -->
6D MULTIPLE-PRECISION BINARY ADDITION (MPBADD) **229** 

###### MPBADD: 

###### LOOP: 

|Entry:||RegisterpairHL=Baseaddressofarray1
RegisterpairDE=Baseaddressofarray2
RegisterB=Lengthofthearrays|
|---|---|---|
|||Thearraysareunsignedbinarynumberswitha
maximumlengthof255bytes,ARRAY[OJisthe
leastsignificantbyte,andARRAY[LENGTH-IJ
themostsignificantbyte.|
|Exit:||Array1:=Arrayl+Array2|
|Regist|ersused:|AF,B,DE,HL|
|Time:||46cyclesperbyteplus18cyclesoverhead|
|Size:||Program11bytes|
|;CLEAR
LD|CARRY,
A,B
E|XITIFARRAYLENGTHIS0|
|AND
RET|A
Z|;CLEARCARRY,TESTACCUMULATOR
;RETURNIFLENGTH=ZERO|
|LD
ADC|A,(DE)
A,(HU|;GETNEXTBYTE
;ADDBYTES|
|LD|(HU,A|;STORESUM|
|INC|HL|
;INCREMENTARRAY1POINTER|
|INC|DE|;INCREMENTARRAY2POINTER|
|DJNZ
RET|LOOP|;CONTINUEUNTILCOUNTER=0|

###### SAMPLE EXECUTION: 

###### SC6D: 

|LD
|HL,AYI
|;HL=BASEADDRESSOFARRAY1
|
|---|---|---|
|LD
|DE,AY2
|;DE=BASEADDRESSOFARRAY2
|
|LD
|B,SZAYS
|;B=LENGTHOFARRAYSINBYTES
|
|CALL|MPBADD|;ADDTHEARRAYS|
|||AY1+0
56H
 
|
|||AY1+l
13H
 
|
|||AYl+2
CFH
 
|
|||AY1+3
BAH
 
|
|||AY1+4
67H
|
|||AY1+5=45H
|
|||AY1+6=23H
 
|
|||AY1+7
OlH|

---

<!-- page:243 -->
###### **230** ARITHMETIC 

||JR|SC6D||
|---|---|---|---|
|SZAYS
AY1:|EQU|8|~LENGTHOFARRAYSINBYTES|
||DB|OEFH||
||DB|OCDH||
||DB|OABH||
||DB|089H||
||DB|067H||
||DB|045H||
||DB|023H||
||DB|00lH||
|AY2:||||
||DB|067H||
||DB|045H||
||DB|023H||
||DB|00lH||
||OB
|0||
||DB|0||
||DB|0||
||DB|0||
||END|||

---

<!-- page:244 -->
###### Multiple-Precision Binary Subtraction
(MPBSUB) 

6E 

Subtracts two multi-byte unsigned binary numbers. Both numbers are stored with their least significant bytes at the lowest address. The difference replaces the minuend. The length of the numbers (in bytes) is 255 or less. 

_Procedure:_ The program clears the Carry flag initially and subtracts the operands one byte at a time, starting with the least significant bytes. The final Carry flag reflects the subtraction of the most significant bytes. A length of 0 causes an immediate exit with no subtraction. 

- Registers Used: AF, B, DE, HL 

Execution Time: 46 cycles per byte plus 22 cycles overhead 

Program Size: 12 bytes 

Data Memory Required: None 

Special Case: A length of 0 causes an immediate exit with the minuend unchanged (that is, the difference is equal to the minuend). The Carry flag is cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of minuend in HL Base address of subtrahend in DE Length of the operands in bytes in B 

Minuend replaced by minuend minus subtrahend 

###### Example
<!-- Start of picture text -->
1.  Data:  Length of operands (in bytes)  =  4
Minuend  =  2F5BA7C3'6
Subtrahend  =  14DF35B8'6
Result:  Minuend  =  lA7CnOB'6
The Carry flag is set to 0 since no borrow is
necessary.
<!-- End of picture text -->

<!-- Start of picture text -->
Title  Multiple-Precision  Binary  Subtraction
Name:  MPBSUB
<!-- End of picture text -->

**231**

---

<!-- page:245 -->
###### **232** ARITHMETIC 

|Purpose:|Subtract2arraysofbinarybytes
Minuend=minuend - subtrahend|
|---|---|
|Entry:|RegisterpairHL=Baseaddressofminuend
RegisterpairDE=Baseaddressofsubtrahend
RegisterB=Lengthofthearrays|
||Thearraysareunsignedbinarynumberswitha
maximumlengthof255bytes,ARRAY[OJisthe
leastsi9nific~ntbyte,andARRAY[LENGTH-IJ
themostsignificantbyte.|
|Exit:|Minuend:=minuend - subtrahend|
|Registersused:|AF,B,DE,HL|
|Time:|46cyclesperbyteplus22cyclesoverhead|
|Size:|Program12bytes|

###### MPBSUB: 

###### LOOP: 

|;CLEAR
LD|CARRY,
A,B
EXIT|IFARRAYLENGTHIS0
|
|---|---|---|
|AND
RET
EX|A
Z
DE,HL|;CLEARCARRY,TESTACCUMULATOR
;RETURNIFLENGTH=ZERO
;SWITCHARRAYPOINTERS
;SOHLPOINTSTOSUBTRAHEND|
|LD|A,(DE)|;GETNEXTBYTEOFMINUEND
|
|SBC|A,(HU
|;SUBTRACTBYTES|
|LD|(DE),A|;STOREDIFFERENCE
|
|INC|DE|;INCREMENTMINUENDPOINTER|
|INC|HL|;INCREMENTSUBTRAHENDPOINTER|
|DJNZ
RET|LOOP|;CONTINUEUNTILCOUNTER=0|

###### SAMPLE EXECUTION: 

###### SC6E: 

|LD
|HL,AYI
|;HL=BASEADDRESSOFMINUEND
|
|---|---|---|
|LD
LD
|DE,AY2
B,SZAYS
|;DE=BASEADDRESSOFSUBTRAHEND
;B=LENGTHOFARRAYSINBYTES
|
|CALL|MPBSUB|,SUBTRACTTHEARRAYS
AY1+0
SSH
 
|
|||AYl+1
aSH
|
|||AY1+2=aSH|

---

<!-- page:246 -->
6E MULTIPLE-PRECISION BINARY SUBTRACTION (MPBSUB) **233** 

AY1+3 = 88H AY1+4 = 67H AY1+5 = 45H AY1+6 = 23H AY1+7 = 01H 

||JR|SC6E||
|---|---|---|---|
|SZAYS
AY1:|EQU|8|;LENGTHOFARRAYSINBYTES|
||DB|OEFH||
||DB|OCDH||
||DB|OABH||
||DB|089H||
||DB|067H||
||DB|045H||
||DB|023H||
||DB|00lH||
|AY2:|DB|067H||
||DB|045H||
||DB|023H||
||DB|00lH||
||DB|o||
||DB|o||
||DB|o||
||DB|o||
||END|||

###### AY2:

---

<!-- page:247 -->
6F 

###### Multiple-Precision Binary Multiplication
(MPBMUL) 

Multiplies two multi-byte unsigned binary numbers. Both numbers are stored with their least significant byte at the lowest address. The product replaces the multiplicand. The length of the numbers (in bytes) is 255 or less. Only the less significant bytes of the product are returned to retain compatibility with other multipleprecision binary operations. 

_Procedure:_ The program uses an ordinary shift-and-add algorithm, adding the multiplier to the partial product each time it finds a 1 bit in the mUltiplicand. The partial product and the multiplicand are shifted through the bit length plus 1; the extra loop moves the final Carry into the product. The program maintains a full doublelength unsigned partial product in memory locations starting at HIPROD (more significant bytes) and in the multiplicand (less significant bytes). The less significant bytes of the product replace the multiplicand as it is shifted and 

Registers Used: AF, BC, DE, HL 

Execution Time: Depends on the length of the operands and on the number of I bits in the multiplicand (requiring actual additions). If the average number of I bits in the multiplicand is four per byte, the execution time is approximately 728 * LENGTH2 + 883 * LENGTH + 300 cycles where LENGTH is the number of bytes in the operands. Program Size: 104 bytes 

Data Memory Required: 261 bytes anywhere in RAM. This is temporary storage for the more significant bytes of the product (255 bytes starting at address HIPROD), the loop counter (2 bytes starting at address COUNT), the address immediately following the most significant byte of the high product (2 bytes starting at address ENDHP), and the base address of the multiplier (2 bytes starting at address MLIER). 

Special Case: A length of 0 causes an immediate exit with the product equal to the multiplicand. The Carry flag is cleared. 

examined for I bits. A 0 length causes an exit with no multiplication. 

###### Entry Conditions
###### Exit Conditions
Base address of multiplicand in HL Base address of multiplier in DE Length of the operands in bytes in B 

Multiplicand replaced by multiplicand times multiplier 

###### Example
1. Data: Length of operands (in bytes) = 04 Multiplicand = 0005DIF7 16 Multiplier = 00000ABI 16 

Result: Multiplicand = 3E39DIC7 16 

Note that MPBMUL returns only the less significant bytes (that is, the number of bytes in the multiplicand and mUltiplier) of the product 

to maintain compatibility with other multipleprecision arithmetic operations. The more significant bits of the product are available starting with their least significant byte at address HIPROD. The user may need to check those bytes for a possible overflow or extend the operands with additional zeros. 

###### 234

---

<!-- page:248 -->
6F MULTIPLE-PRECISION BINARY MULTIPLICATION (MPBMUL) **235** 

|Title
Name:|Multiple-PrecisionBinaryMultiplication
MPBMUL|
|---|---|
|Purpose:|Multiply2arraysofbinarybytes
*|
||Multiplicand=multiplicand multiplier|
|Entry:|RegisterpairHL=Baseaddressofmultiplicand
|
||RegisterpairDE=Baseaddressofmultiplier|
||RegisterB=Lengthofthearrays|
||Thearraysareunsignedbinarynumberswitha
maximumlengthof255bytes,ARRAY[OJisthe
leastsignificantbyte,andARRAY[LENGTH-IJ
themostsignificantbyte.|
|Exit:|Multiplicand:=multiplicand*multiplier|
|Registersused:|AF,BC,DE,HL|
|Time:|Assumingtheaveragenumberof1bitsinmultiplicandis4*length,thenthetimeisapproxi-;
mately
(728*length <sup>A</sup>2)+(883*length)+300cycles|
|Size:|Program104bytes
|
||Data
261bytes|

I'IPBMUL: 

|;EXIT
|IFLENGTHISZ
|ERO|
|---|---|---|
|LD|A,B||
|AND|A|;ISLENGTHOFARRAYS
 
o?|
|RET|Z|;YES, EXIT|
|;MAKE|POINTERSPOINT
|TOENDOFOPERANDS
|
|LD|C,B|;BC=LENGTH|
|LD|B,O||
|ADD|HL,BC|;END=BASE+L~NGTH|
|EX|DE,HL|;DE POINTSTOENDOFMULTIPLICAND|
|LD|(MLIER) ,HL|;SAVEADDRESSOFMULTIPLIER|
|LD|HL,HIPROD||
|ADD|HL.BC||
|LD|(ENDHP).HL|;SAVEADDRESSATENDOFHIPROD|

;SET COUNT TO NUMBER OF BITS IN ARRAY PLUS 1 ; COUNT := (LENGTH * 8) + 1

---

<!-- page:249 -->
**236** ARITHMETIC 

||LD
LD|L,C
HB|;MOVELENGTHTOHL|
|---|---|---|---|
||
ADD
ADD
|,
HL,HL
HL,HL
|;LENGTH•8,SHIFTLEFT3TIMES|
||ADD
|HL,HL
||
||INC
|HL
|;ADD1
|
||LD|(COUNT>,HL|;SAVENUMBEROFBITSTODO|
|ZEROPD:|;ZERO
|HIGHPRODUCTARR
|AY
|
||LD
LD|B,C
HL,HIPROD|;B=LENGTHINBYTES
;GETADDRESSOFHIPROD|
|ZEROLP:||||
||LD
|(HU,O
|;STORE0|
||INC
|HL
|
|
||DJNZ|ZEROLP|;CONTINUEUNTILHIPRODARRAYIS
ZERO|
||;MULTI
|PLYUSINGSHIFT
|AND ADDALGORITHM
|
|LOOP:|AND|A|;CLEARCARRYFIRSTTIMETHROUGH|
||;SHIFT
; BIT
|CARRYINTOHIPR
OFHIPRODARRAY
|ODARRAYANDLEASTSIGNIFICANT
TOCARRY
|
||LD
|B,C
|,GETLENGTHINBYTES
|
|SRPLP:|LD|HL,(ENDHP)|;GETLASTBYTEOFHIPROD+1|
||DEC
RR
|HL
(HU
|;BACKUPTONEXTBYTE
|
||DJNZ|SRPLP|;CONTINUEUNTILINDEX=0|
||;SHIFT
JSIGN
,THIS
LD
|CARRY(NEXTBIT
IFICANTBITOFM
 ALSOSHIFTSNEX
L,E
|OFLOWERPRODUCT)INTOMOST
ULTIP~ICAND.
TBITOFMULTIPLICANDTOCARRY
,HL=ADDRESSOFENDOFMULTIPLICAND|
||LD
|H,D
||
|SRAILP:|LD|B,C|;B=LENGTHINBYTES|
||DEC
|HL
|,BACKUPTONEXTBYTE|
||RR
DJNZ|(HU
SRAILP|;CONTINUEUNTILDONE|
||;IFNE
J
ADD
|XTBITOFMULTIP
 MULTIPLIERTO 
|LICANDIS1THEN
HIPRODARRAY
|
||JP|NC,DECCNT|,JUMPIFNEXTBIT ISZERO|
||;ADD|MULTIPLIERTO
HIP|ROD|
||PUSH|DE|;SAVEADDRESSOFMULTIPLICAND|
||LD|DE,(MLIER)|;DE=ADDRESSOFMULTIPLIER|
||LD
|HL,HIPROD
|;HL=ADDRESSOFHIPROD
|
||LD
|B,C
|;B=LENGTHINBYTES
|
||AND|A|;CLEARCARRY|
|ADDLP:||||
||LD
|A,(DE)
|;GETNEXTMULTIPLIERBYTE
|
||ADC
|A,(HU
|,ADDTOHIPROD
|
||LD
INC|(HU,A
DE|;STORENEWHIPROD|

---

<!-- page:250 -->
6F MULTIPLE-PRECISION BINARY MULTIPLICATION (MPBMUL) **237** 

||INC
DJNZ
POP|HL
ADDLP
DE|;CONTINUEUNTILDONE
;RESTOREADDRESSOFMULTIPLICAND|
|---|---|---|---|
|DECCNT:|;DECREM
;DOES|ENTBITCOUNTER.
NOTCHANGECARRY!|EXITIFDONE
|
||LD
|A.(COUNT)||
||DEC|A||
||LD|(COUNT),A||
||JP|NZ,LOOP|;BRANCHIFLSBOFCOUNTNOTZERO|
||PUSH|AF|;SAVECARRY|
||LD|A.(COUNT+l.l|;GETHIGHBYTEOFCOUNT|
||AND|A|;ISITZERO?|
||,JP|Z.EXIT|;EXITIFSO|
||DEC|A|;DECREMENTHIGHBYTEOFCOUNT|
||LD|(COUNT+l.l,A||
||POP|AF|;RESTORECARRY|
||JP|LOOP|;CONTINUE|
|EXIT:||||
||POP
RET|AF|;DROPPSWFROMSTACK
;RETURN|
||;DATA|||
|COUNT:|
DS|2|;TEMPORARYFORLOOPCOUNTER|
|ENDHP:|DS|2|
;ADDRESSOFLASTBYTEOFHIPROD+ 1|
|MLIER:|DS|2|;ADDRESSOFMULTIPLIER|
|HIPROD:|DS|255|;HIGHPRODUCTBUFFER|

||SAMPLE|EXECUTION:||||
|---|---|---|---|---|---|
|SC6F:||||||
||LD|HL.AYl|;HL=ADDRE
|SSOFM
|ULTIPLICAND
|
||LD|DE.AY2|;DE=ADDRE|SSOFM|ULTIPLIER|
||LD
CALL|B.SZAYS
MPBMUL|;B=LENGTH
;MULTIPLE-PR
;RESULTOF|OFOPER
ECISION
12345H*|ANDSINBYTES
 BINARYMULTIPLY
 1234H=14B60404H|
||||INMEMORY|AYl
|04H
|
|||||AY1+l|04H|
|||||AY1+2|B6H|
|||||AY1+3
|14H
|
|||||AY1+4
|OOH
|
|||||AY1+5
|OOH
|
|||||AY1+6|OOH|
||JR|SC6F||||
|SZAYS|EQU|7
;LENGTH|OFOPERANDS|INBYT|ES|

---

<!-- page:251 -->
**238** ARITHMETIC 

AVI: 

DB 045H DB 023H DB OOIH DB 0 DB Q DB 0 DB 0 

AV2: 

DB 034H DB 012H DB 0 DB 0 DB 0 DB 0 DB 0 

END

---

<!-- page:252 -->
6G 

###### Multiple-Precision Binary Division
(MPBDIV) 

Divides two multi-byte unsigned binary numbers. Both numbers are stored with their least significant byte at the lowest address. The quotient replaces the dividend; the address of the least significant byte of the remainder is in HL. The length ofthe numbers (in bytes) is 255 or less. The Carry flag is cleared if no errors occur; if a divide by 0 is attempted, the Carry flag is set to I, the dividend is left unchanged, and the remainder is set to O. 

usual shift-and-subtract algorithm, shifting quotient and dividend and placing a 1 bit in the quotient each time a trial subtraction is successful. An extra buffer holds the result of the trial subtraction; that buffer is simply switched with the buffer holding the dividend if the trial subtraction is successful. The program exits immediately, setting the Carry flag, if it finds the divisor to be O. The Carry flag is cleared otherwise. 

_Procedure:_ The program divides with the 

Registers Used: AF, BC, DE, HL 

Execution Time: Depends on the length of the operands and on the number of I bits in the quotient (requiring a buffer switch). If the average number of I bits in the quotient is 4 per byte, the execution time is approximately 1176 * LENGTH2+ 2038 * LENGTH + 515 cycles where LENGTH is the number of bytes in the operands. 

Program Size: 161 bytes 

Data Memory Required: 522 bytes anywhere in RAM. This is temporary storage for the high dividend (255 bytes starting at address HIDE I), the result of the trial subtraction (255 bytes starting at address HIDE2), the base address of the dividend (2 bytes 

starting at address DVEND), the base address ofthe divisor (2 bytes starting at address DVSOR), pointers to the two temporary buffers for the high dividend (2 bytes starting at addresses HDEPTR and ODEPTR, respectively), a loop counter (2 bytes starting at address COUNT), and a subtraction loop counter (1 byte at address SUBCNT). 

Special cases: 

I. A length of 0 causes an immediate exit with the Carry flag cleared, the quotient equal to the original dividend, and the remainder undefined. 

2. A divisor of 0 causes an exit with the Carry flag set to I, the quotient equal to the original dividend, and the remainder equal to O. 

###### Entry Conditions
###### Exit Conditions
Base address of dividend in HL Base address of divisor in DE Length of the operands in bytes in B 

Dividend replaced by dividend divided by divisor If the divisor is non-zero, Carry = 0 and the result is normal. 

- If the divisor is 0, Carry = 1, the dividend is unchanged, and the remainder is O. 

- The remainder is stored starting with its least significant byte at the address in HL. 

**239**

---

<!-- page:253 -->
###### **240** ARITHMETIC 

###### Example
|I.
Data:
Result:|Length of operands (in
Divisor=000F4516
Dividend=35A2F716
Dividend=00038316
Remainder (startinga
0003A816
Carry flagis0toindicate|bytes)=03
taddress in HL)=
no divide-by-O error.|
|---|---|---|
||Title|Multiple-PrecisionBinaryDivision|
|'|Name:|MPBDIV|
|.
 ,|||
||Purpose:|Divide2arraysofbinarybytes|
|||Dividend=dividend_I_divisor
|
||Entry:|RegisterpairHL=Baseaddressofdividend|
|||
RegisterpairDE=Baseaddressofdivisor|
|||
RegisterB=Lengthofoperandsinbytes|
|||Thearraysareunsignedbinarynumberswitha
|
|||maximumlengthof255bytes,ARRAY[O]isthe|
|||leastsignificantbyte,andARRAY[LENGTH-l]|
|||themostsignificantbyte.|
||Exit:|Dividend:=dividend_I_divisor
|
|||RegisterpairHL=Baseaddressofremainder|
|||Ifnoerrorsthen
|
|||carry:=0|
|||ELSE|
|||divide-by-Oerror
|
|||carry:=1|
|||
dividendunchanged|
|||
remainder:=0|
||Registersused:|AF,BC,DE,HL|
||Time:|Assumingtherearelength/21bitsinthe
|
|||quotientthenthetimeisapproximately
 **|
|||(1176 length <sup>A</sup>2)+(2038 length)+515cycles;|
||Size:|Program161bytes|
|||Data
522bytes|

---

<!-- page:254 -->
6G MULTIPLE-PRECISION BINARY DIVISION (MPBDIV) **241** 

||;TESTLENGTHOFOPERA|NDS,INITIALIZEPOINTERS|
|---|---|---|
|MPBDIV:|
||
||LD
AB||
||
OR
,
A|;ISLENGTHOFARRAYS=O?|
||,JP
LD
LD
Z.OKEXIT
(DVEND).HL
(DVSOR).DE|
;EXIT IFSO
;SAVEBASEADDRESSOFDIVIDEND
;SAVEBASEADDRESSOFDIVISOR
|
||LD
C.B|;C=LENGTHOFOPERANDS|
||;SETCOUNTTONUMBER
  *|OFBITSINTHEARRAYS
|
||;COUNT:=(LENGTH|8)+1|
||LD
L.C
 
|;HL=LENGTHINBYTES|
||LD
H.O||
||ADD
HL.HL|;LENGTHIII:2
|
||ADD
HL.HL|;LENGTH*
 
4|
||ADD
HL.HL
 
|
;LENGTH...
8|
||INC
HL
 
|;LENGTH'"
  
8+1
|
||LD
(COUNT>•HL|;SAVEBIT
COUNT|
||;ZERO
 
BOTHHIGHDIVID
|ENDARRAYS
|
||LD
HL.HIDEI|;HL=ADDRESSOFHIDE1|
||LD
DE.HIDE2|
;DE=ADDRESSOFHIDE2|
||LD
B.C|;B=LENGTHINBYTES|
||SUB
A|
;GET0FORFILL|
|ZEROLP:|||
||LD
 
(HU.A
|;ZEROHIDE1
|
||LD
 
(DE).A
|;ANDHIDE2|
||INC
 
HL
||
||INC
DE||
||DJNZ
ZEROLP||
||;SETHIGHDIVIDENDPO
|INTERTOHIDE1|
||LD
HL,HIDE1||
||LD
(HDEPTR).HL||
||;SETOTHERHIGHDIVID
 
|ENDPOINTERTOHIDE2|
||LD
HL.HIDE:2
 
||
||LD
(ODEPTR).HL||
||;CHECKIFDIVISORIS
 
|ZEROBYLOGICALLYORINGALLBYTES
|
||LD
HL.(DVSOR)
 
|;HL=ADDRESSOFDIVISOR
|
||LD
B.C|;B=LENGTHINBYTES|
|CHKOLP:|
 
SUB
A|
;STARTLOGICALORAT0|
||OR
(HU|;ORNEXTBYTE|
||INC
HL|
;INCREMENTTONEXTBYTE|
||DJNZ
CHKOLP|
;CONTINUEUNTILALLBYTESORED|
||OR
A|;SETFLAGSFROMLOGICALOR|
||,JR
Z.EREXIT|;ERROREXITIFDIVISORIS 0|
||;DIVIDEUSINGTRIALS|UBTRACTIONALGORITHM|
||
OR
A|;CLEARCARRYFIRSTTIMETHROUGH|

CHKOLP:

---

<!-- page:255 -->
**242** ARITHMETIC 

|LOOP:|;C=L
;DE= 
;CARRY
;SHIFT
;AND 
|ENGTH
ADDRESSOFDIVISO
 =NEXTBITOFQ
 CARRYINTOLOWER
MOSTSIGNIFICANT
|R
UOTIENT
 DIVIDENDARRAYASNEXTBITOFQUOTIENT
BITOFLOWERDIVIDENDTOCARRY
|
|---|---|---|---|
||LD|B,C|;B=NUMBEROFBYTESTOROTATE|
|SLLP1:|LD|
HL,(DVEND)|
;HL=ADDRESSOFDIVIDEND|
||RL
INC
|(HU
HL
|;ROTATEBYTEOFDIVIDENDLEFT
;NEXTBYTE
|
||D,.JNZ|SLLPl|;CONTINUEUNTILALLBYTESSHIFTED|
||;DECREM
;CARRY|ENTBITCOUNTER
ISNOTCHANGED!|ANDEXITIFDONE|
|DECCNT:||||
||LD|A,(COUNT)||
||DEC|A
||
||LD
|(COUNn,A
||
||....R
|NZ,CONT
|;CONTINUEIFLOWERBYTENOTZERO|
||LD
|A,(COLlNT+l)
||
||DEC|A||
||LD
|(COUNT+1), A
||
||,.JP|M,OKEXIT|;EXITWHENCOUNTBECOMESNEGATIVE|
|CONT:|;SHIFT
|CARRYINTOLSBO
|FUPPERDIVIDEND
|
||LD
|HL,(HDEPTR)
|:HL=CURRENTHIGHDIVIDENDPOINTER
|
|SLLP2:|LD|B,C|;B=LENGTHINBYTES|
||RL
|(HU
|;ROTATEBYTEOFUPPERDIVIDEND
|
||INC
|HL
|;INCREMENTTONEXTBYTE
|
||D,.JNZ|SLLP2|;CONTINUEUNTILALLBYTESSHIFTED|
||;SUBTRA
;OTHE
|CTDIVISORFROM
RHIGHDIVIDENDA
|HIGHDIVIDEND,PLACEDIFFERENCEIN
RRAY
|
||PUSH|BC|;SAVELENGTH|
||LD
|A,C
||
||LD
|(SUBCNT),A
|;SUBCNT=LENGTHINBYTES
|
||LD
|BC,(ODEPTR)
|;BC=OTHERDIVIDEND
|
||LD|DE,(HDEPTR)|;DE=HIGHDIVIDEND|
||LD|HL,(DVSOR)|;HL=DIVISOR|
||OR|A|;CLEARCARRY|
|SUBLP:|LD|A,(DE)|;NEXTBYTEOFHIGHDIVIDEND|
||SBC|A,(HU
|;SUBTRACTDIVISOR
|
||LD|(BC),A|;SAVEINOTHERHIGHDIVIDEND
|
||INC
|HL
|;INCREMENTPOINTERS|
||INC|DE||
||
INC|
BC||
||LD
|A,(SUBCNT)|;DECREMENTCOUNT|
||DEC|A
||
||LD
|(SUBCNn ,A
||
||....R|NZ,SUBLP|;CONTINUEUNTILDIFFERENCECOMPLETE|
||POP|
BC|
;RESTORELENGTH|

###### CONT: 

SLLP2: 

SUBLP:

---

<!-- page:256 -->
6G MULTIPLE-PRECISION BINARY DIVISION (MPBDIV) **243** 

||;IFCAR
;SONE
;NEXT
;WITH
CCF
JR
LD
LD
LD
LD|RYIS1,HIGHDIV
XTBITOFQUOTIEN
BITOFQUOTIENT 
REMAINDERBYSWIT
NC,LOOP
HL,(HDEPTR)
DE,(ODEPTR)
(ODEPTR),HL
(HDEPTR),DE|IDENDISLESSTHANDIVISOR
TISo.IFCARRYIS 0
IS 1ANDWEREPLACEDIVIDEND
CHINGPOINTERS.
;COMPLEMENTBORROWSOI TEQUALS
;NEXTBITOFQUOTIENT
;JUMPIFNEXTBITOFQUOTIENT0
;OTHERWISEEXCHANGEHDEPTRANDODEPTR|
|---|---|---|---|
||;CONTIN
JP|UEWITHNEXTBIT
LOOP|OFQUOTIENT1(CARRY=1)|
|EREXIT:|;SETCA|RRYTOINDICATED|IVIDE-BY-ZEROERROR|
||SCF
JP|EXIT|;SETCARRY,INVALIDRESULT|
|OKEXIT:|;CLEAR
|CARRYTOINDICATE|NOERRORS
|
||OR|A|;CLEARCARRY,VALlDRESULT|
|EXIT:|;ARRAY
;HDEPTR
LD
RET|1 ISQUOTIENT
 CONTAINSADDRESS
HL,(HDEPTR)|OFREMAINDER
;HL=BASEADDRESSOFREMAINDER|
||;DATA|||
|DVEND:|DS|2|;ADDRESSOFDIVIDEND|
|DVSOR:
|DS
|2
|;ADDRESSOFDIVISOR
|
|HDEPTR:
ODEPTR:
COUNT:
SUBCNT:
HIDEI:
HIDE2:|DS
DS
DS
DS
DS
DS|2
2
2
1
255
255|;ADDRESSOFCURRENTHIGHDIVIDENDARRAY
;ADDRESSOFOTHERHIGHDIVIDENDARRAY
;TEMPORARYFORLOOPCOUNTER
;SUBTRACTLOOPCOUNT
;HIGHDIVIDENDBUFFER1
;HIGHDIVIDENDBUFFER2|
||SAMPLE|EXECUTION:||
|SC6G:||||
||LD
LD
LD
CALL|HL,AYI
DE,AY2
B,SZAYS
MPBDIV|;HL=BASEADDRESSOFDIVIDEND
;DE=BASEADDRESSOFDIVISOR
;B=LENGTHOFARRAYSINBYTES
;MULTIPLE-PRECISIONBINARYDIVIDE
;RESULTOF14B60404H / 1234H=12345H
INMEMORYAY1
=45H
 
|
||||AY1+1
23H
AY1+2
=OlH|

---

<!-- page:257 -->
###### **244** ARITHMETIC 

|||||AY1+3
AY1+4
AY1+5
|OOH
=OOH
OOH
|
|---|---|---|---|---|---|
|||||AY1+6|OOH|
||JR|SC6G||||
|SZAYS
AY1:|EQU|7|;LENGTHOFARRAYS|INBYTES||
||DB|004H||||
||DB|004H||||
||DB|OB6H||||
||DB|014H||||
||DB|0||||
||DB|0||||
||DB|0||||
|AY2:||||||
||DB|034H||||
||DB|012H||||
||DB|0||||
||DB|0||||
||DB|0||||
||DB|0||||
||DB|0||||
||END|||||

---

<!-- page:258 -->
###### Multiple-Precision Binary Comparison
(MPBCMP) 

6H 

Compares two multi-byte unsigned binary numbers and sets the Carry and Zero flags appropriately. The Zero flag is set to I if the operands are equal and to 0 if they are not equal. The Carry flag is set to I if the subtrahend is larger than the minuend; the Carry flag is cleared otherwise. Thus, the flags are set as if the subtrahend had been subtracted from the minuend. 

_Procedure:_ The program compares the operands one byte at a time, starting with the most significant bytes and continuing until it finds corresponding bytes that are not equal. If all the bytes are equal, it exits with the Zero flag set to l. Note that the comparison works through the operands starting with the most significant bytes, whereas the subtraction (Subroutine 6E) starts with the least significant bytes. 

**Registers Used:** AF, BC, DE, HL 

**Execution Time:** 44 cycles per byte that must be examined plus approximately 60 cycles overhead. That is, the program continues until it finds corresponding bytes that are not the same; each pair of bytes it must examine requires 44 cycles. 

_Examples:_ 

- I. Comparing two 6-byte numbers that are equal: 44 * 6 + 60 = 324 cycles 

2. Comparing two 8-byte numbers that differ in 

the next to most significant bytes: 44 * 2 + 60 = 148 cycles 

**Program Size:** 19 bytes 

**Data Memory Required:** None 

**Special Case:** A length of 0 causes an immediate exit with the Carry flag cleared and the Zero flag set to 1. 

###### Entry Conditions
###### Exit Conditions
Base address of minuend in **HL** Base address of subtrahend in DE Length of the operands in bytes in B 

- Flags set as if subtrahend had been subtracted from minuend. 

- Zero flag = 1 if subtrahend and minuend are equal, 0 if they are not equal. 

- Carry flag = 1 if subtrahend is larger than minuend in the unsigned sense, 0 if it is less than or equal to the minuend. 

###### Examples
1. Data: Length of operands (in bytes) = 6 Subtrahend = 19D028Al93EA 16 Minuend = 4E67BCl5A266 16 

   - Result: Zero flag = 0 (operands are not equal) Carry flag = 0 (subtrahend is not larger than minuend) 

3. Data: Length of operands (in bytes) = 6 Subtrahend = 19D028Al93EA 16 Minuend = OF37E599lD7C 16 

   - Result: Zero flag = 0 (operands are not equal) Carry flag = I (subtrahend is larger than minuend) 

**245**

---

<!-- page:259 -->
###### **246** ARITHMETIC 

|2.
Data:
Result:|Lengthofoperands (in
Subtrahend=19D028
Minuend=19D028AI
Zero flag=I (operand
Carry flag=0 (subtrah
minuend)|bytes)=6
Al93EAI6
93EAI6
s are equal)
endisnot largerthan|
|---|---|---|
||Title
Name:|Multiple-PrecisionBinaryComparison
MPBCMP|
||Put"pose:|Compare 2arraysofbinarybytesandreturn
theCarryandZeroflagssetorcleared|
||Entry:|RegisterpairHL=Baseaddressofminuend
RegisterpairDE=Baseaddressofsubtrahend
RegisterB=Lengthofoperandsinbytes
Thearraysareunsignedbinarynumber"s witha
maximumlengthof255bytes,ARRAY[O]isthe
leastsignificantbyte,andARRAY[LENGTH-11
themostsignificantbyte.|
||Exit:|IFminuend=subtrahendTHEN
C=0,Z=1
IFminuend<sup>)</sup>subtrahendTHEN
C=O,Z=O
IFminuend<subtrahendTHEN
C=l,Z=O|
||Registersused:|AF,BC,DE,HL|
||Time:|**44**cyclesperbytethatmustbeexaminedplus
60cyclesoverhead|
||Size:|Program19bytes|

###### MPBCMP: 

|JTEST|LENGTHOF|OPERANDS,SETPOINTERSTOMSB'S|
|---|---|---|
|LD|A,B||
|OR|A|ISLENGTHOFARRAYS=O?|
|RET|Z|YES,EXITWITHC=O,Z=l|
|LD|C,B|
BC=LENGTH|

---

<!-- page:260 -->
6H MULTIPLE-PRECISION BINARY COMPARISON (MPBCMP) **247** 

###### LOOP: 

###### SC6H: 

|LD
ADD
EX
ADD
LD
OR
~SUBTR
~EXIT|B,O
HL,BC
DE,HL
HL,BC
B,C
A
ACTBYTES,
WITHFLAGS
~DEPOINTSTOENDOFMINUEND
~HLPOINTSTOENDOFSUBTRAHEND
;B=LENGTH
;CLEARCARRYINITIALLY
STARTINGWITHMOSTSIGNIFICANT
SETIFCORRESPONDINGBYTESNOTEQUAL|
|---|---|
|DEC
DEC
LD
SBC
RET
DJNZ
RET|HL
DE
A,(DE)
A,(HU
NZ
LOOP
;BACKUPTOLESSSIGNIFICANTBYTE
~GETNEXTBYTEOFMINUEND
;SUBTRACTBYTEOFSUBTRAHEND
,RETURNIFNOTEQUALWITHFLAGS
;SET
,CONTINUEUNTILALLBYTESCOMPARED
;EQUAL,RETURNWITHC=O,Z=1|
|SAMPLE
LD
LD
LD
CALL|EXECUTION:
HL,AYI
~HL=BASEADDRESSOFMINUEND
DE,AY2
~DE=BASEADDRESSOFSUBTRAHEND
B,SZAYS
;B=LENGTHOFOPERANDSINBYTES
MPBCMP
~MULTIPLE-PRECISIONBINARYCOMPARISON
~RESULTOFCOMPARE(7654321H, 1234567H)IS
,C=O,Z=O|

||JR|SC6H||
|---|---|---|---|
|SZAYS
AYI:|EQU|7|~LENGTHOFOPERANDSINBYTES|
||DB
|021H
||
||DB|043H||
||DB|065H||
||DB|007H||
||DB|0||
||DB|0||
||DB|0||
|AY2:|DB|067H||
||DB|045H||
||DB|023H||
||DB|001H
||
||DB|0||
||DB|0||
||DB|0||
||END|||

---

<!-- page:261 -->
**Multiple-Precision Decimal Addition** 

61 

(MPDADD) 

Adds two multi-byte unsigned decimal numbers. Both numbers are stored with their least significant digits at the lowest address. The sum replaces the addend. The length of the numbers (in bytes) is 255 or less. 

_Procedure:_ The program first clears the Carry flag and then adds the operands one byte (two digits) at a time, starting with the least significant digits. The sum replaces the addend. A length of 00 causes an immediate exit with no addition. The final Carry flag reflects the addition of the most significant digits. 

**Registers Used:** AF, B, DE, HL 

**Execution Time:** 50 cycles per byte plus 18 cycles overhead 

**Program Size:** 12 bytes 

**Data Memory Required:** None 

**Special Case:** A length of 0 causes an immediate exit with the addend unchanged and the Carry flag cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of addend in **HL** Base address of adder in DE Length of the operands in bytes in register B 

Addend replaced by addend plus adder 

###### Example
<!-- Start of picture text -->
1.  Data:  Length of operands (in bytes) = 6
Addend = 196028819315 16
Adder  =  293471605987 16
<!-- End of picture text -->

Result: Addend = 489500425302 16 Carry = 0 

**Tit Ie Multiple-Precision Decimal Addition Name: MPDADD** 

<!-- Start of picture text -->
248
<!-- End of picture text -->

---

<!-- page:262 -->
61 MULTIPLE-PRECISION DECIMAL ADDITION (MPDADD) **249** 

###### MPDADD: 

###### LOOP: 

SC6I: 

|Purpose:
Add2arraysofBCDbytes
Array1=Array1+Array2|
|---|
|Entry:
RegisterpairHL=Baseaddressofarray1
RegisterpairDE=Baseaddressofarray2
RegisterB=Lengthofarraysinbytes
ThearraysareunsignedBCDnumberswitha
maximumlengthof255bytes,ARRAY[O]isthe
leastsignificantbyte,andARRAY[LENGTH-1]
themostsignificantbyte.|
|Exit:
Array1:=Array1+Array2|
|Registersused:A,B,DE,F,HL|
|Time:
50cyclesperbyteplus18cyclesoverhead|
|Size:
Program12bytes|
|;TESTARRAYLENGTHFORZERO,CLEARCARRY
LD
A,B
OR
A
;TESTLENGTHANDCLEARCARRY
RET
Z
;EXITIFLENGTHIS0
;ADDOPERANDS2 DIGITSATATIME
NOTECARRYIS0 INITIALLY|
|LD
ADC
DAA
A,(DE)
A,(HU
;ADDNEXTBYTES
';CHANGETODECIMAL|
|LD
INC
INC
(HU,A
HL
DE
;STORESUM
;INCREMENTTONEXTBYTE|
|
DJNZ
RET
 
LOOP
SAMPLEEXECUTION:
;CONTINUEUNTILALLBYTESSUMMED|
|LD
HL.AY1
;HL=BASEADDRESSOFARRAY1|
|LD
LD
CALL
DE,AY2
B,SZAYS
MPDADD
 
;DE=BASEADDRESSOFARRAY2
;B=LENGTHOFARRAYSINBYTES
;MULTIPLE-PRECISIONBCDADDITION
;RESULTOF1234567+1234567=2469134
INMEMORYAY1
=34H
AY1+1
=91H
AY1+2
=46H|

---

<!-- page:263 -->
###### **250** ARITHMETIC 

AY1+3 02H AY1+4 OOH AY1+5 OOH AY1+6 = OOH 

||JR|SC6I||
|---|---|---|---|
|SZAYS
AYl:|EQU|7|:LENGTHOFARRAYSINBYTES|
||DB|067H||
||DB|045H||
||DB|023H||
||DB|00lH||
||DB|0||
||DB|0||
||DB|0||
|AY2:||||
||DB|067H||
||DB|045H||
||DB|023H||
||DB|00lH||
||DB|0||
||DB|0||
||DB|0||
||END|||

---

<!-- page:264 -->
###### Multiple-Precision Decimal Subtraction
(MPDSUB) 

6J 

Subtracts two multi-byte unsigned decimal numbers. Both numbers are stored with their least significant digits at the lowest address. The difference replaces the minuend. The length of the numbers (in bytes) is 255 or less. 

_Procedure:_ The program first clears the Carry flag and then subtracts the subtrahend from the minuend one byte (two digits) at a time, starting with the least significant digits. A length of 0 causes an immediate exit with no subtraction. The final Carry flag reflects the subtraction of the most significant digits. 

- **Registers Used:** A, B, DE, F, HL 

**Execution Time:** 50 cycles per byte plus 22 cycles overhead 

**Program Size:** 13 bytes 

**Data Memory Required:** None 

**Special Case:** A length of 0 causes an immediate exit with the minuend unchanged (that is, the difference is equal to the minuend). The Carry flag is cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of minuend in **HL** Base address of subtrahend in DE Length of the operands in bytes in B 

Minuend replaced by minuend minus subtrahend 

###### Example
Data: Length of operands (in bytes) = 6 Minuend = 293471605987 16 Subtrahend = 1960288193151 16 Result: Minuend = 097442786672 16 Carry = 0, since no borrow is necessary 

|**Title**|**Multiple-PrecisionDecimalSubtraction**|
|---|---|
|**Name:**|**MPDSUB**|

**251**

---

<!-- page:265 -->
**252** ARITHMETIC 

|Purpose:|Subtract2arraysofBCDbytes
Minuend=minuend - subtrahend|
|---|---|
|Entry:|RegisterpairHL=Baseaddressofminuend
RegisterpairDE=Baseaddressofsubtrahend
RegisterB=Lengthofarraysinbytes|
||ThearraysareunsignedBCDnumberswitha
maximumlengthof255bytes,ARRAY[O]isthe
leastsignificantbyte,andARRAY[LENGTH-1J
themostsignificantbyte.|
|Exit:|Minuend:=minuend - subtrahend|
|Registersused:|A,B,DE,F,HL|
|Time:|50cyclesperbyteplus22cyclesoverhead|
|Size:|Program13bytes|

###### MPDSUB: 

||:TEST
LD
OR
RET
EX|ARRAYLENGTH
A,B
A
Z
DE,HL|F|OR|ZERO,CLEARCARRY
:TESTARRAYLENGTH,CLEARCARRY
;EXITIFLENGTHIS0
:HL=SUBTRAHEND
:DE=MINUEND|
|---|---|---|---|---|---|
||;SUBTR
;NOTE|ACTOPERANDS
 CARRYISINI|2
T|D
IAL|IGITSATATIME
LY0|
|LOOP:||||||
||LD|A,(DE)|||;GETBYTEOFMINUEND|
||SBC
DAA|A,(HL>|||:SUBTRACTBYTEOFSUBTRAHEND
;CHANGETODECIMAL|
||LD|(DE),A|||;STOREBYTEOFDIFFERENCE|
||INC
INC|HL
DE|||;INCREMENTTONEXTBYTE|
||DJNZ
RET|LOOP|||;CONTINUEUNTILALLBYTESSUBTRACTED|

||SAMPLE|EXECUTION:||
|---|---|---|---|
|SC6J:||||
||LD
|HL,AY1
|;HL=BASEADDRESSOFMINUEND|
||LD
LD|DE,AY2
B,SZAYS|;DE=BASEADDRESSOFSUBTRAHEND
:B=LENGTHOFARRAYSINBYTES|
||CALL|MPDSUB|;MULTIPLE-PRECISIONBCDSUBTRACTION|
||||;RESULTOF2469134-
1234567=1234567|
||||INMEMORYAY1
67H|
||||AY1+1
=45H|

---

<!-- page:266 -->
6J MULTIPLE-PRECISION DECIMAL SUBTRACTION (MPDSUB) **253** 

|||||AY1+2|=23H|
|---|---|---|---|---|---|
|||||AY1+3
|=01H|
|||||AY1+4
|OOH
|
|||||AY1+5
|=OOH|
|||||AY1+6|=OOH|
||,JR|SC6,J||||
|SZAYS
AYl:|EQU|7|;LENGTHOFARRAYS|INBYTES||
||DB|034H||||
||DB|091H||||
||DB|046H||||
||DB|002H||||
||DB|o||||
||DB|o||||
||DB|o||||
|AY2:||||||
||DB
|067H
||||
||DB|045H||||
||DB|023H||||
||DB|001H||||
||DB|o||||
||DB|o||||
||DB|o||||
||END|||||

---

<!-- page:267 -->
**Multiple-Precision Decimal Multiplication** (MPDMU~ 

6K 

Multiplies two multi-byte unsigned decimal numbers. Both numbers are stored with their least significant digits at the lowest address. The product replaces the multiplicand. The length of the numbers (in bytes) is 255 or less. Only the least significant bytes of the prod uct are returned to retain compatibility with other multipleprecision decimal operations. 

_Procedure:_ The program handles each digit of the mUltiplicand separately. It masks the digit off, shifts it (if it is the upper nibble of a byte), and then uses it as a counter to determine how many times to add the multiplier to the partial product. The least significant digit of the partial product is saved as the next digit of the full product and the partial product is shifted right four bits. The program uses a flag to determine whether it is currently working with the upper or lower digit of a byte. A length of 00 causes an exit with no multiplication. 

###### Entry Conditions
Base address of multiplicand in HL Base address of multiplier in DE Length of the operands in bytes in B 

###### Registers Used: AF, BC, DE, HL 

Execution Time: Depends on the length of the operands and on the size of the digits in the multiplicand (since those digits determine how many times the multiplier must be added to the partial product). If the average digit in the mUltiplicand has a value of 5, then the execution time is approximately 694 * LENGTH2 + 1555 * LENGTH + 272 cycles where LENGTH is the number of bytes in the operands. 

Program Size: 167 bytes 

Data Memory Required: 520 bytes anywhere in RAM. This is temporary storage for the high bytes of the partial product (255 bytes starting at address PROD), the mUltiplicand (255 bytes starting at address MCAND), the length ofthe arrays (1 byte at address LEN), a digit counter indicating upper or lower digit (I byte at address DCNT), a loop counter (I byte at address LPCNT), an overflow byte (I byte at address OVRFLW), pointers to the multiplicand and multiplier (2 bytes each starting at addresses MCADR and MPADR, respectively), and the next byte ofthe multiplicand (I byte at address NBYTE). Special Case: A length of 0 causes an immediate exit with the multiplicand unchanged. The more significant bytes of the product (starting at address PROD) are undefined. 

###### Exit Conditions
Multiplicand replaced by multiplicand times mUltiplier 

###### Example
- I. Data: Length of operands (in bytes) = 04 Multiplier = 00003518 16 Multiplicand = 0000629416 

Result: Multiplicand = 22142292 16 

Note that MPDMUL returns only the less significant bytes of the product (that is, the number of bytes in the multiplicand and multiplier) to 

###### 254

---

<!-- page:268 -->
6K MULTIPLE-PRECISION DECIMAL MULTIPLICATION (MPDMUL) **255** 

maintain compatibility with other multiplepreclslOn decimal arithmetic operations. The more significant bytes of the product are available starting with their least significant digits at 

address PROD. The user may need to check those bytes for a possible overflow or extend the operands with zeros. 

|Title
Name:|Multiple-PrecisionDecimal~ultiplication
MPDMUL||
|---|---|---|
|Purpose:|Multiply2arraysofBCDbytes
Multiplicand=multiplicand*multiplier||
|Entry:|RegisterpairHL=Multiplicandbaseaddress||
||RegisterpairDE=Multiplierbaseaddress||
||RegisterB=Lengthofarraysinbytes
ThearraysareunsignedBCDnumberswitha
maximumlengthof255bytes,ARRAY[O]isthe
leastsignificantbyte,andARRAY[LENGTH-1J
themostsignificantbyte.||
|Exit:|Multiplicand:=multiplicand*multiplier||
|Registersused:|AF,BC,DE,HL|,|
|Time:|Assumingtheaveragedigitvalueofmultiplicand
is5,thetimeisapproximately
(694*length <sup>A </sup>2)+(1555*length)+272cycles|;
;
;|
|Size:|Program167bytes||
||Data
520bytes||

###### MPDMUL: 

|;INIT|IALIZECOUNTERS|ANDPOINT|ERS|
|---|---|---|---|
|LD|A,B|;TEST|LENGTHOFOPERANDS|
|OR|A|||
|RET|Z|;EXIT|IFLENGTHIS0|
|LD|(LEN),A|;SAVE|LENGTH|
|LD|(LPCNT),A|;LOOP|COUNTER=LENGTHIN BYTES|
|LD|(MCADR),HL|;SAVE|MULTIPLICANDADDRESS|
|LD|
(MPADR),DE|
;SAVE|MULTIPLIERADDRESS|

---

<!-- page:269 -->
###### **256** ARITHMETIC 

||;SAVE
LD|MULTIPLICANDINTE
DEMCAND|MPORARYBUFFER(MCAND)
;DEPOINTSTOTEMPORARYMULTIPLICAND|
|---|---|---|---|
||
LD|. 
(NBYTE).DE||
||||;HLPOINTSTOMULTIPLICAND|
||LD|C.B|
;BC=LENGTH|
||LD|B.O||
||LDIR
;CLEAR
;
STA
MUL
|PARTIALPRODUCT.
RTINGATPRODAND
 TIPLICAND
|;MOVEMULTIPLICANDTOBUFFER
CONSISTINGOFUPPERBYTES
LOWERBYTESREPLACING|
||LD
|HL.(MCADR)
||
||LD
CALL|A.(LEN)
ZEROBUF|;ZEROMULTIPLICAND|
||;ZERO
LD
CALL|PRODUCT
HL,PROD
ZEROBUF|;ZEROPRODUCTARRAY|
||,
;LOOP|THROUGHALLBYTES|OFMULTIPLICAND|
|LOOP:||||
||LD|A1||
||
LD|.
(DCNT>.A|;STARTWITHLOWERDIGIT|
||;LOOP
;DURI
;DURI|THROUGH2 DIGITSP
NGLOWERDIGITDC
NGUPPERDIGITDC|ERBYTE
NT=1
NT=0|
|DLOOP:||||
||SUB|A|;A=0|
||LD|(OVRFLW),A|
;CLEAROVERFLOWBYTE|
||LD|A.(DCNT>||
||OR
|A
|;TESTFORLOWERDIGIT(Z=O)
|
||LD
|HL,(NBYTE)
|;GETNEXTBYTE|
||LD|A,(HU||
||JR|
NZ.DLOOPl|;JUMPIFLOWERDIGIT
|
|DLOOPl:|RRCA
RRCA
RRCA
RRCA||;SHIFTUPPERDIGITRIGHT4BITS|
||AND|OFH|;KEEPONLYCURRENTDIGIT
|
||JR
|Z.SDIGIT
|;BRANCHIF DIGIT ISZERO
|
||LD|C.A|;C=DIGIT|
||;ADD
|MULTIPLIERTO
PROD|UCTNDIGITTIMES|
|ADDLP:||||
||LD
|HL.(MPADR)
|;HL=MULTIPLIERADDRESS
|
||LD|DE.PROD|;DE=PRODUCTADDRESS|
||LD|A.(LEN)||
||LD|
B.A|;B=LENGTH
|
||OR|A|;CLEARCARRYINITIALLY|
|INNER:||||
||LD|A.(DE)|;GETNEXTBYTEOFPRODUCT|
||ADC|
A.(HU|
JADDNEXTBYTEOFMULTIPLIER|

---

<!-- page:270 -->
6K MULTIPLE-PRECISION DECIMAL MULTIPLICATION (MPDMUL) **257** 

###### DECND: 

###### SDIGIT: 

###### SD1: 

###### SHFTLP: 

|DAA||;DECIMALADJUST|
|---|---|---|
|LD
INC|(DE),A
HL|;STORESUMINPRODUCT|
|INC|DE||
|DJNZ
JR|INNER
NC,DECND
|;CONTINUEUNTILALLBYTESADDED
;JUMPIFNOOVERFLOWFROMADDITION
|
|LD
|HL,OVRFLW
|;ELSEINCREMENTOVERFLOWBYTE|
|INC|(HU||
|DEC|C||
|JR|NZ,ADDLP|;CONTINUEUNTILDIGIT = 0|

|;STORE
;ASNE|LEASTSIGNIFICA
XTDIGITOFMU|NTDIGITOFPRODUCT
LTIPLICAND|
|---|---|---|
|LD
|A,(PROD>
|;GETLOWBYTEOFPRODUCT|
|AND|OFH
||
|LD
|B,A
|;SAVEINB|
|LD
|A.(DCNT>||
|OR|A|;TESTFORLOWERDIGIT(Z=O)|
|LD|A,B
|; A =NEXTDIGIT
|
|JR
|NZ,SDI|;JUMPIFWORKINGONLOWER·DIGIT|
|RRCA||;ELSEMOVEDIGITTOHIGHBITS|
|RRCA
RRCA
RRCA|||
|LD|HL,(MCADR)
|;PLACENEXTDIGITINMULTIPLICAND|
|OR|(HU
||
|LD|(HU.A||
|;SHIFT|PRODUCTRIGHT|1DIGIT(4BITS)|
|LD|A,(LEN)||
|LD|B,A|;B =LENGTH|
|LD|E,A||
|LD|0,0||
|LD|HL,PROD||
|ADD
|HL,DE
|;HLPOINTSBEYONDENDOFPROD
|
|LD|A,(OVRFLW)|;A=OVERFLOWBYTE|
|DEC
|HL|;DECREMENT,POINTTONEXTBYTE
|
|RRD||;ROTATEBYTEOFPRODUCTRIGHT1 DIGIT|
|D.JNZ|SHFTLP|
;CONTINUEUNTILDONE|
|;CHECK|IFDONEWITHB|OTHDIGITSOFTHISBYTE|
|LD|HL,DCNT|;AREWEONLOWERDIGIT?|
|DEC|
(HU||
|JR|
Z,DLOOP|;YES,DOUPPERDIGITOFSAMEBYTE|
|;INCREM|ENTTONEXTBY|TEANDSEEIFDONE|
|LD
|HL,(NBVTE)
|;INCREMENTTONEXTMULTIPLICANDBYTE|
|INC
|HL
||
|LD|(NBYTE),HL||

---

<!-- page:271 -->
###### **258** ARITHMETIC 

||LD
|HL,(MCADR)
|~INCREMENTTONEXTRESULTBYTE|
|---|---|---|---|
||INC
LD
LD
DEC
.JR|HL
(MCADR),HL
HL,LPCNT
(HL>
NZ,LOOP|~DECREMENTLOOPCOUNTER|
|EXIT:|RET|||
||~------
,ROUTIN
~PURPOS
JENTRY~
,
~EXIT:
~REGIST
|----------------
E:ZEROBUF
E:ZEROABUFFER
 HLPOINTSTOFIR
LEN=LENGTHOF
BUFFERZEROED
ERSUSED:AF,BC,D
|-------------------
STBYTEOFBUFFER
BUFFER
E,HL
|
|ZEROBUF|:
**,------**
|**----------------**|**------------------**
|
||LD
|(HL>,0
|,ZEROFIRSTBYTE|
||LD
|A,(LEN)
||
||DEC|A||
||RET|Z
|,RETURNIFONLYONEBYTE|
||LD
|D,H
||
||LD
|E,L
||
||INC
LD|DE
CrA|~DE=SECONDBYTE
,BC=LENGTHOFARRAY|
||LD|B,O||
||LDIR
RET||~CLEARRESTOFBUFFERBY
,PROPAGATINGZEROSFROMONE
|
||||,BYTETOTHENEXT|
||~DATA|||
|LEN:
|DS
|1|~LENGTHOFARRAYS
|
|DCNT:
|DS
|1|~DIGITCOUNTERFORBYTES
|
|LPCNT:
|
DS
|1
|,LOOPCOUNTER
|
|OVRFLW:|
DS|1|~OVERFLOWBYTE|
|MCADR:|DS|2|,NEXTBYTETOSTOREINTO|
|MPADR:|DS|2|~ADDRESSOFMULTIPLIER|
|NBYTE:
|DS
|2
|,NEXTDIGITOFMULTIPLICAND
|
|PROD:
|DS
|255
|~PRODUCTBUFFER
|
|MCAND:|DS|255|,MULTIPLICANDBUFFER|
||SAMPLE|EXECUTION:||
|SC6K:||||
||LD|HL,AY1
|,BASEADDRESSOFMULTIPLICAND|
||LD
LD|DE,AY2
BSZAYS|,BASEADDRESSOFMULTIPLIER
~LENGTHOFARRAYSINBYTES|
||
CALL|,
MPDMUL|
~MULTIPLE-PRECISIONBCDMULTIPLICATION
,RESULTOF1234*1234=1522756|

---

<!-- page:272 -->
6K MULTIPLE-PRECISION DECIMAL MULTIPLICATION (MPDMUL) **259** 

||||INMEMORY|AY1
|=56H
|
|---|---|---|---|---|---|
|||||AY1+1
|=27H
|
|||||AY1+2
|=52H
|
|||||AY1+3
|=01H|
|||||AY1+4
|=OOH
|
|||||AY1+5
|=OOH|
|||||AY1+6|=OOH|
||JR|SC6K||||
|SZAYS
|EQU|7|;LENGTHOFARRAYSIN|BYTES||
|AY1:||||||
||DB
|034H
||||
||DB
|012H||||
||DB
|o||||
||DB
|o||||
||DB|o||||
||DB
|o||||
||DB|o||||

AY2: DB 034H DB 012H DB o DB o DB DB DB o o o END

---

<!-- page:273 -->
6L 

###### Multiple-Precision Decimal Division
(MPDDIV) 

Divides two multi-byte unsigned decimal numbers. Both numbers are stored with their least significant digits at the lowest address. The quotient replaces the dividend; the remainder is not returned, but its base address is in memory locations HDEPTR and HDEPTR+ 1. The length of the numbers (in bytes) is 255 or less. The Carry flag is cleared if no errors occur; if a divide by 0 is attempted, the Carry flag is set to I, the dividend is unchanged, and the remainder is set to O. 

_Procedure:_ The program divides by determining how many times the divisor can be subtracted from the dividend. It saves that number in the quotient, makes the remainder into the new dividend, and rotates the dividend and the quotient left one digit. The program exits immediately, setting the Carry flag, if it finds the divisor to be O. The Carry flag is cleared otherwise. 

**Registers Used:** AF, BC, DE, HL 

**Execution, Time:** Depends on the length of the operands and on the size of the digits in the quotient (determining how many times the divisor must be subtracted from the dividend). If the average digit in the quotient has a value of 5, the execution time is approximately 1054 * LENGTH2 + 2297 * LENGTH + 390 cycles where LENGTH is the number of bytes in the operands. 

**Program Size:** 168 bytes 

**Data Memory Required:** 523 bytes anywhere in RAM. This is storage for the high dividend (255 bytes starting at address HIDEI), the result of the subtraction (255 bytes starting at address HIDE2), the length of the operands (I byte at address 

LENGTH), the next digit in the array (I byte at address NDIGIT), the counter for the subtraction loop (I byte at address CNT), pointers to the dividend, divisor, current high dividend and remainder, and other high dividend (2 bytes each starting at addresses DVADR, DSADR, HDEPTR, and ODEPTR, respectively), and the divide loop counter (2 bytes starting at address COUNT). 

**Special Cases:** 

1. A length of 0 causes an immediate exit with the Carry flag cleared, the quotient equal to the original dividend, and the remainder undefined. 

2. A divisor of 0 causes an exit with the Carry flag set to I, the quotient equal to the original dividend, and the remainder equal to O. 

###### Entry Conditions
###### Exit Conditions
Base address of dividend in **HL** Base address of divisor in DE Length of the operands in bytes in B 

Dividend replaced by dividend divided by divisor If the divisor is non-zero, Carry = 0 and the result is normal. 

- If the divisor is 0, Carry = 1, the dividend is unchanged, and the remainder is O. 

- The base address of the remainder (i.e., the address of its least significant digits) is in HDEPTR and HDEPTR+ 1. 

**260**

---

<!-- page:274 -->
6L MULTIPLE-PRECISION DECIMAL DIVISION (MPDDIV) **261** 

###### Example
1. Data: Length of operands (in bytes) = 04 Dividend = 22142298 16 Divisor = 00006294 16 

   - Result: Dividend = 00003518 16 Remainder (base address in HDEPTR and HDEPTR + 1) = 00000006 16 Carry flag is 0 to indicate no divide-by-O error. 

|TitIe
Name:|Multiple-PrecisionDecimalDivision
MPDDIV|
|---|---|
|Purpose:|Divide2arraysofBCDbytes
Quotient:=dividend/divisor|
|Entry:|RegisterpairHL=Baseaddressofdividend|
||RegisterpairDE=Baseaddressofdivisor|
||RegisterB=Lengthofoperandsinbytes
ThearraysareunsignedBCDnumberswitha|
||maximumlengthof255bytes,ARRAY[O]isthe
leastsignificantbyte,andARRAY[LENOTH-l]
themostsignificantbyte.|
|Exit:|Dividend:=dividend/divisor
Remainder:=baseaddressinHDEPTR|
||Ifnoerrorsthen|
||carry:=0|
||ELSE|
||divide-by-Oe~ror|
||carry:=1|
||
dividendunchanged|
||remainder:=0|
|Registersused:|AF,BC,DE,HL|
|Time:|Assumingtheaveragedigitvalueinthe
quotientis5thenthetimeisapproximately
(1054*length <sup>A</sup>2)+(2297*length)+390cycles;|
|Size:|Program168bytes|
||Data
523bytes|

---

<!-- page:275 -->
**262** ARITHMETIC 

MPDDIV: 

INITLP: 

DVOl : 

; SAVE PARAMETERS AND CHECK FOR ZERO LENGTH LD (DVADR),HL ;SAVE DIVIDEND ADDRESS LD (DSADR),DE ;SAVE DIVISOR ADDRESS LD A,B LD (LENGTH),A ;SAVE LENGTH OR A ;TEST LENGTH JP Z,OKEXIT ;EXIT IF LENGTH 0 ;ZERO BOTH DIVIDEND BUFFERS ; AND SET UP THE DIVIDEND POINTERS LD HL,HIDE1 ;HL = ADDRESS OF HIGH DIVIDEND 1 LD (HDEPTR),HL ;HIGH DIVIDEND PTR = HIDE1 LD DE,HIDE2 ;DE = ADDRESS OF HIGH DIVIDEND 2 LD (ODEPTR),DE ;OTHER DIVIDEND PTR = HIDE2 SUB A ;GET 0 TO USE IN FILLING BUFFERS ;B = LENGTH IN BYTES ;FILL BOTH DIVIDEND BUFFERS WITH ZEROS LD (HU ,A ;ZERO BYTE OF HIDE1 LD <DE), A ;ZERO BYTE OF HIDE2 INC HL INC DE DJNZ INITLP 

;SET COUNT TO NUMBER OF DIGITS PLUS 1 ; COUNT := (LENGTH * 2) + 1; LD A,(LENGTH) ;EXTEND LENGTH TO 16 BITS LD L,A LD H,O ADD HL,HL ;LENGTH * 2 INC HL ;LENGTH * 2 + 1 LD (COUNT),HL ;COUNT = LENGTH * 2 + 1 ;CHECK FOR DIVIDE BY ZERO ; LOGICALLY OR ENTIRE DIVISOR TO SEE IF ALL BYTES ARE 0 LD HL,(DSADR) ;HL = ADDRESS OF DIVISOR LD A,(LENGTH) LD B,A ;B = LENGTH IN BYTES SUB A ;START LOGICAL OR WITH 0 OR (HU ;OR NEXT BYTE OF DIVISOR INC HL DJNZ DVOl OR A ;TEST FOR ZERO DIVISOR ,-IR Z,EREXIT ; ERROR EX IT IF DIVISOR IS 0 SUB A LD (NDIGIT), A ; START NEXT DIGIT AT 0 

;DIVIDE BY DETERMINING HOW MANY TIMES DIVISOR CAN BE SUBTRACTED FROM DIVIDEND FOR EACH DIGIT POSITION

---

<!-- page:276 -->
6L MULTIPLE-PRECISION DECIMAL DIVISION (MPDDIV) **263** 

###### DVLOOP: 

###### SUBLP: 

###### INNER: 

|;ROT
;HIG
;OF
;OF
|ATELEFTLOWERDIVIDENDANDQUOTIENT:
HDIGITOFNDIGITBECOMESLEASTSIGNIFICANTDIGIT
QUOTIENT(DIVIDENDARRAY)ANDMOSTSIGNIFICANTDIGIT
DIVIDENDARRAYGOESTOHIGHDIGITOFNDIGIT
|
|---|---|
|LD|HL,(DVADR)|
|CALL|
RLARY
;ROTATELOWDIVIDEND|
|;IFD
LD|IGITCOUNT=0THENWEAREDONE
HL,(COUNT)
;DECREMENTCOUNTBY1|
|DEC|
 
HL|
|LD|(COUNT),HL|
|LD
|
A,H
;TEST 16-BITCOUNTFOR0|
|OR|L|
|
JR|
Z,OKEXIT
;EXITWHENCOUNT=0|
|,
;ROTA
:OF
LD|TELEFTHIGHDIVIDEND,LEASTSIGNIFICANTDIGIT
HIGHDIVIDENDBECOMESHIGHDIGITOFNDIGIT
HL,(HDEPTR)|
|CALL|RLARY
;ROTATEHIGHDIVIDEND|
|;SEE
;ON
:QU
|HOWMANYTIMESDIVISORGOESINTOHIGHDIVIDEND
EXITFROMTHISLOOP,HIGHDIGITOFNDIGITISNEXT
OTIENTDIGITANDHIGHDIVIDENDISREMAINDER
 
|
|SUB
LD|A
;CLEARNUMBEROFTIMESINITIALLY
(NDIGIT),A|
|LD|HL,<DSADR)
;HLPOINTSTODIVISOR|
|LD|
DE,(HDEPTR)
 
;DEPOINTSTOCURRENTHIGHDIVIDEND|
|LD
|
BC,<ODEPTR.l
  
 
;BCPOINTSTOOTHERHIGHDIVIDEND|
|LD|A,(LENGTH)|
|
LD|
(CNT),A
;LOOPCOUNTER=LENGTH|
|OR|A
;CLEARCARRYINITIALLY|
|LD|A,<DE)
;GETNEXTBYTEOFDIVIDEND|
|SBC|
A,(HU
 
;SUBTRACTDIVISOR|
|DAA|
 
;CHANGETODECIMAL|
|LD|(BC),A
 
;STOREDIFFERENCEINOTHERDIVIDEND|
|INC|
HL
 
;INCREMENTTONEXTBYTE|
|INC|DE|
|
INC|
BC|
|
LD|
A,(CNT.l
;DECREMENTCOUNTER|
|DEC|
A
|
|LD|(CNT)'A|
|
..IR|
NZINNER
;CONTINUETHROUGHALLBYTES|
|JR|,
CDVLOOP
    
;JUMPWHENBORROWOCCURS|
||,
    
:NDIGnISNUMBEROFTIMESDIVISOR
;GOESINTOORIGINALHIGHDIVIDEND|
||
;HIGHDIVIDENDCONTAINSREMAINDER|

---

<!-- page:277 -->
**264** ARITHMETIC 

;DIFFERENCE IS NOT NEGATIVE. SO ADD 1 TO NUMBER OF SUCCESSFUL SUBTRACTIONS • (LOW DIGIT OF NDIGIT) LD HL.NDIGIT :NDIGIT = NDIGIT + 1 INC (HU :EXCHANGE POINTERS. THUS MAKING DIFFERENCE NEW DIVIDEND LD HL.(HDEPTR) LD DE. (ODEPTR) LD (HDEPTR).DE LD (ODEPTR).HL JR SUBLP : CONTI NUE UNTI L 0 I FFERENCE NEG A TI VE :NO ERRORS. CLEAR CARRY OKEXIT: OR A ;CLEAR CARRY. VALID RESULT RET :DIVIDE-BY-ZERO ERROR. SET CARRY EREXIT: SCF ;SET CARRY. INVALID RESULT RET :*********************************** ; SUBROUTINE: RLARY ; PURPOSE: ROTATE LEFT AN ARRAY ONE DIGIT (4 BITS) ; ENTRY: HL = BASE ADDRESS OF ARRAY ; LOW DIGIT OF NDIGIT IS DIGIT TO ROTATE THROUGH ;EXIT: ARRAY ROTATED LEFT THROUGH LOW DIGIT OF NDIGIT ;REGISTERS USED: AF. BC, DE, HL ;********************************** RLARY: :SHIFT NDIGIT INTO LOW DIGIT OF ARRAY AND ; SHIFT ARRAY LEFT LD A.<LENGTH) LD B.A ;B = LENGTH OF ARRAY IN BYTES LD A.(NDIGIT) ;A = NDIGIT SHIFT: RLD ;SHIFT BYTE LEFT 1 DIGIT (4 BITS) INC HL DJNZ SHIFT ;CONTINUE UNTIL ALL BYTES SHIFTED LD (NDIGIT>.A :SAVE NEW NEXT DIGIT RET ; DATA LENGTH: OS 1 ;LENGTH OF ARRAYS IN BYTES NDIGIT: OS 1 :NEXT DIGIT IN ARRAY CNT: OS 1 :COUNTER FOR SUBTRACT LOOP DVADR: OS 2 ;DIVIDEND ADDRESS DSADR: OS 2 ;DIVISOR ADDRESS HDEPTR: OS 2 ;HIGH DIVIDEND POINTER ODEPTR: OS 2 :OTHER DIVIDEND POINTER

---

<!-- page:278 -->
6L MULTIPLE-PRECISION DECIMAL DIVISION (MPDDIV) **265** 

|COUNT:|DS|2|;DIVIDELOOPCOUNTER|
|---|---|---|---|
|HIDE1:|DS|255|;HIGHDIVIDENDBUFFER1|
|HIDE2:|OS|255|;HIGHDIVIDENDBUFFER2|

###### SAMPLE EXECUTION: 

|SC6L:|LD|HL,AY1||;BASEADDRESSOFDIVIDEND|
|---|---|---|---|---|
||LD|DE,AY2||;BASEADDRESSOFDIVISOR|
||LD|B,SZAYS||;LENGTHOFARRAYSINBYTES|
||CALL|MPDDIV||;MULTIPLE-PRECISIONBCDDIVISION
;RESULTOF1522756 / 1234=1234
INMEMORYAYI
=34H|
|||||AY1+1
12H|
|||||AYl+2
OOH|
|||||AY1+3
=OOH|
|||||AYl+4
=OOH|
|||||AYl+5
OOH|
|||||AY1+6
OOH|
||JR|SC6L|||
|SZAYS|EQU|7|;LENGTH|OFARRAYSINBYTES|
||AYl:||||
|||DB|056H||
|||DB|027H||
|||DB|052H||
|||DB|01H||
|||DB|0||
|||DB|0||
|||DB|0||
||AY2:||||
|||DB|034H||
|||DB|012H||
|||DB|0||
|||DB|0||
|||DB|0||
|||DB|0||
|||DB|0||
|||END|||

---

<!-- page:279 -->
6M 

###### Multiple-Precision Decimal Comparison
Compares two multi-byte unsigned decimal (BCD) numbers and sets the Carry and Zero flags appropriately. The Zero flag is set to I ifthe operands are equal and to 0 ifthey are not equal. The Carry flag is set to I if the subtrahend is larger than the minuend; the Carry flag is cleared otherwise. Thus the flags are set as if the 

subtrahend had been subtracted from the minuend. 

_Note:_ This program is exactly the same as Subroutine 6H, the mUltiple-precision binary comparison, since the form of the operands does not matter if they are only being compared. See Subroutine 6H for a listing and other details. 

###### Examples
1. Data: Length of operands (in bytes) = 6 3. Data: Length of operands (in bytes) = 6 Subtrahend = 196528719340,6 Subtrahend = 196528719340'6 Minuend = 456780153266'6 Minuend = 073785991074'6 

Result: Zero flag = 0 (operands are not equal) Result: Zero flag = 0 (operands are not equal) Carry flag = 0 (subtrahend is not larger than Carry flag = I (subtrahend is larger than minuend) minuend) 

2. Data: Length of operands (in bytes) = 6 Subtrahend = 196528719340'6 Minuend = 196528719340'6 

Result: Zero flag = I (operands are equal) Carry flag = 0 (subtrahend is not larger than minuend) 

**266**

---

<!-- page:280 -->
7A 

###### **Bit Field Extraction** (BFE) 

Extracts a field of bits from a byte and returns the field in the least significant bit positions. The width of the field and its lowest bit position are parameters. 

_Procedure:_ The program obtains a mask with the specified number of 1 bits from a table, shifts 

**Registers Used:** AF, Be, DE, HL 

**Execution Time:** 21 * LOWEST BIT POSITION plus 86 cycles overhead. (The lowest bit position determines the number of times the mask must be shifted left and the bit field right.) 

**Program Size:** 32 bytes 

**Data Memory Required:** None **Special cases:** 

I. Requesting a field that would extend beyond the end ofthe byte causes the program to return with only the bits through bit 7. That is, no wraparound is provided. If, for example, the user asks for a 6-bit 

###### Entry Conditions
Starting (lowest) bit position in the field (0 to 7) in A 

the mask left to align it with the specified lowest bit position, and obtains the field by logically ANDing the mask with the data. It then normalizes the bit field by shifting it right so that it starts in bit O. 

field starting at bit 5, the program will return only 3 bits (bits 5 through 7). 

2. Both the lowest bit position and the number of bits in the field are interpreted mod 8. That is, for example, bit position 11 is equivalent to bit position 3 and a field of 10 bits is equivalent to a field of 2 bits. Note, however, that the number of bits in the field is interpreted in the range I to 8. That is, a field of 16 bits is equivalent to a field of 8 bits, not to a field of 0 bits. 

3. Requesting a field of width 0 causes a return with a result of O. 

###### Exit Conditions
Bit field in A (normallzed to bit 0) 

Number of bits in the field (1 to 8) in D Data byte in E 

###### Examples
- I. Data: Data value = F6 16 '= 111101102 Lowest bit position = 4 Number of hits in the field = 3 

   - Result: Bit field = 07 16 = 00000111 2 Three bits, starting at bit 4, have been extracted (that is, bits 4 through 6). 

2. Data: Data value = A216 = 101000102 Lowest bit position = 6 Number of bits in the field = 5 

   - Result: Bit field = 02 16 = 000000102 Two bits, starting at bit 6, have been extracted (that is, bits 6 and 7); that was all that was available, although five bits were requested. 

**267**

---

<!-- page:281 -->
**268** BIT MANIPULATIONS AND SHIFTS 

|Title
Name:|BitFieldExtraction
BFE||
|---|---|---|
|Purpose:|Extractafieldofbitsfrom abyteand
returnthefieldnormalizedtobit0
NOTE:IFTHEREQUESTEDFIELDISTOOLONG,THEN
ONLYTHEB ITSTHROUGHBIT 7WILLBE
RETURNED.FOREXAMPLE,IFA4-BITFIELD
I|,
S;|
||REQUESTEDSTARTINGATBIT7,ONLY1
BIT (BIT7)WILLBERETURNED.||
|Entry:|RegisterD
Numberofbitsinfield(1to8)||
||RegisterE=
Databyte||
||
RegisterA
Starting(lowest)bitpositionin
thefield(0to7)||
|Exit:|RegisterA=Field||
|Registersused:|AF,BC,DE,HL||
|Time:|86cyclesoverheadplus
*||
||
(21 lowestbitposition)cycles||
|Size:|Program32bytes||

###### BFE: 

SHFT: 

###### EXTR: 

|JSHIFT|DATATONORMAL|IZETOBIT 0|
|---|---|---|
|J
NO 
AND
|SHIFTINGNEEDED
00000111B
|IFLOWESTPOSITIONIS0
;ONLYALLOWPOSITIONS 0TO7
|
|JR
|Z,EXTR
|;JUMPIFNOSHIFTINGNEEDED
|
|LD|B,A|;MOVESHIFTCOUNTTOB|
|SRL|E|;SHIFTDATARIGHT
|
|DJNZ|SHFT|;CONTINUEUNTILNORMALIZED|
|;EXTRA|CTFIELDBYMAS|KINGWITHI-'S|
|LD
OR|A,D
A|;TESTNUMBEROFBITSFORZERO|
|RET|Z|;EXITIFNUMBEROFBITS=0
;
FIELDIS0ONEXIT|
|DEC|A|;DECREMENTATONORMALIZETO
    
0|
|AND|00000111B
|;ONLYALLOW0THROUGH7
 
|
|LD|C,A|;BC
INDEXINTOMASKARRAY|
|LD|B,O||
|LD
ADD|HL,MSKARY
HL,BC|;HL=BASEOFMASKARRAY|

---

<!-- page:282 -->
7 A BIT FIELD EXTRACTION (BFE) **269** 

||LD
AND
RET|A,E
(HU|;OETDATA
;MASKOFFUNWANTEDBITS|
|---|---|---|---|
|MSKARY:|;MASK|ARRAYWITH
1
TO|8
ONEBITS|
||DB|00000001B||
||DB|00000011B||
||DB|00000111B||
||DB|00001111B||
||DB|00011111B||
||DB|00111111B||
||DB|01111111B||
||DB|111111118||
||SAMPLE|EXECUTION:||
|SC7A:||||
||LD|E,00011000B|;REOISTER E=DATA
|
||LD|D,3|;REGISTERD=NUMBEROFBITS|
||LD|A,2|;ACCUMULATOR=LOWESTBITPOSIT ION|
||CALL|BFE|;EXTRACT3 BITSSTARTINGWITH#2|
||,-IR|SC7A|RESULT=00000110B|
||END|||

---

<!-- page:283 -->
7B 

**Bit Field Insertion** (BFI) 

Inserts a field of bits into a byte. The width of the field and its starting (lowest) bit position are parameters. 

_Procedure:_ The program obtains a mask with the specified number of 0 bits from a table. It then shifts the mask and the bit field left to align 

**Registers Used:** AF, BC, DE, HL 

**Execution Time:** 25 * LOWEST BIT POSITION plus 133 cycles overhead. (The lowest bit position of the field determines how many times the mask and the field must be shifted left.) 

**Program Size:** 40 bytes 

**Data Memory Required:** None 

###### Special Coses:
1. Attempting to insert a field that would extend beyond the end of the byte causes the program to insert only the bits through bit 7. That is, no wrap- 

###### Entry Conditions
Data in A 

Number of bits in the field (1 to 8) in B Starting (lowest) bit position of field in C Field to insert in E 

them with the specified lowest bit position. It logically ANDs the mask with the original data byte, thus clearing the required bit positions, and then logically ORs the result with the shifted bit field. 

around is provided. If, for example, the user attempts to insert a 6-bit field starting at bit 4, only 4 bits (bits 4 through 7) are actually replaced. 

2. Both the starting bit position and the width of the bit field (number of bits) are interpreted mod 8. That is, for example, bit position 11 is the same as bit position 3 and a 12-bit field is the same as a 4-bit field. Note, however, that the width of the field is mapped into the range I to 8. That is, for example, a 16-bit field is the same as an 8-bit field. 

3. Attempting to insert a field of width 0 causes a return with a result of o. 

###### Exit Conditions
Result in A 

The result is the original data with the bit field inserted, starting at the specified bit position. 

###### Examples
1. Data: Value = F6 16 = 111101102 Lowest bit position = 4 Number of bits in the field = 2 Bit field = 01 16 = 00000001 2 

   - Result: Value with bit field inserted = D616 = 110101102 

      - The 2-bit field has been inserted into the original value starting at bit 4 (into bits 4 and 5). 

2. Data: Value = B8 16 = 101110002 Lowest bit position = I Number of bits in the field = 5 Bit field = 15 16 = 00010101 2 

   - Result: Value with bit field inserted = AA16 = 101010102 The 5-bit field has been inserted into the original value starting at bit I (into bits I through 5), changing 111002 (I C16) to 10101 2 (15 16). 

###### 270

---

<!-- page:284 -->
7B BIT FIELD INSERTION (BFI) **271** 

|TitIe|BitFieldInsertion||
|---|---|---|
|Name:|BFI||
|Purpose:|Insertafieldofbitsintoabyteandreturn
thebyte
||
||NOTE:IFTHEREQUESTEDFIELDISTOOLONG,
ONLYTHEBITSTHROUGHBIT 7WILLBE
INSERTED.FOREXAMPLE,IFA 4-BIT FIELD
TOBEINSERTEDSTARTINGATBIT7THEN
ONLY1 BIT (BIT7)WILLBEINSERTED.|:
IS;|
|Entry:|RegisterA=Byteofdata
||
||
RegisterB=Numberofbitsinthefield<sup>(1</sup>||
||to8)
||
||RegisterC=Starting(lowest)bitpositionin
whichthedatawillbeinserted
||
||(0to7)
||
||RegisterE=Fieldtoinsert||
|Exit:|RegisterA=Dat.a||
|Registersused:|AF,BC,DE,HL||
|Time:|133cyclesoverheadplus
(25*startingbitposition)cycles||
|Size:|Program40bytes||

BFI: 

|PUSH|AF|;SAVEDATABYTE|
|---|---|---|
|;GET|MASKWITHREQUIRED|NUMBEROF0 BITS|
|PUSH|BC|;SAVESTARTINGBITPOSITION|
|LD|HL.MSKARY||
|LD
|A.B|;GETNUMBEROFBITS|
|AND|A|;TESTNUMBEROFBITSFOR0
|
|RET|Z|;RETURNWITH0RESULTIFNUMBER
;OFBITSIS0|
|DEC|A|;NORMALIZETO0•••7|
|AND|00000111B|;ONLYALLOW0•••7|
|LD|C.A
||
|LD|B,O||
|ADD|HL,BC|;INDEXINTOMASKARRAY|
|LD|D,(HU|;D=MASKWITHZEROSFORCLEARING|
|POP|BC|;RESTORESTARTINGBIT|

;TEST IF STARTING BIT IS 0

---

<!-- page:285 -->
**272** BIT MANIPULATIONS AND SHIFTS 

||LD
AND
.JR|A,C
00000111B
Z,INSRT|RESTRICTSTARTINGBITTO0•••7
.JUMPIFSTARtINGBITIS 0
NOALIGNMENTISNECESSARY|
|---|---|---|---|
||JALIGN
LD
|FIELDTOINSERT
B,C
|ANDMASKIFSTARTINGBITNON-ZERO
JB=STARTINGBITNUMBER
|
|SFIELD:|LD|A,D|; A=MASK|
||SLA
RLCA|E|JSHIFTFIELDLEFTTOINSERT
JROTATEMASK|
||D.JNZ
LD|SFIELD
D,A|;CONTINUEUNTILALIGNED|
|INSRT:|;INSER|TFIELD||
||POP
|AF|;GETDATABACK
|
||AND
|D|;ANDOFFMASKAREA|
||OR
RET|E|fORINFIELD|
|MSKARY:|;MASK
|ARRAY- 1TO8
Z|EROBITS|
||DB|11111110B
||
||DB
|11111100B
||
||DB|11111000B||
||DB|11110000B||
||DB|11100000B||
||DB
|11000000B
||
||DB
DB|10000000B
OOOOOOOOB||

###### SAMPLE EXECUTION: 

|SC7B:|LD
LD
LD
|A,11111111B
B,3
C,2
|;REGISTERA=DATA
;REGISTERB=NUMBEROFBITS
;REGISTERC=LOWESTBITPOSITION
|
|---|---|---|---|
||LD
CALL|E,00000101B
BFI|;REGISTERE=FIELDTOINSERT
;INSERT3-BITFIELDSTARTINGAT|
||.JR|SC7B|; BIT2.RESULT=111101118|
||END|||

---

<!-- page:286 -->
**Multiple-Precision Arithmetic Shift Right** (MPASR) 

7C 

Shifts a multi-byte operand right arithmetically by a specified number of bit positions. The length of the operand (in bytes) is 255 or less. The Carry flag is set from the last bit shifted out of the rightmost bit position. The operand is stored with its least significant byte at the lowest address. 

_Procedure:_ The program obtains the sign bit from the most significant byte, saves that bit in the Carry, and then rotates the entire operand right one bit, starting with the most significant byte. It repeats the operation for the specified number of shifts. 

- **Registers Used:** AF, BC, DE, HL 

**ExecutionTime:NUMBER** OF SHIFTS * (46+ 34 * LENGTH OF OPERANDS IN BYTES) + 59 cycles 

**Program Size:** 28 bytes 

**Data Memory Required:** None 

**Special Cases:** 

I. If the length of the operand is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

2. If the number of shifts is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of operand in **HL** Length of the operand in bytes in B Number of shifts (bit positions) in C 

Operand shifted right arithmetically by the specified number of bit positions. The original sign bit is extended to the right. The Carry flag is set from the last bit shifted out of the rightmost bit position. Carry is cleared if either the number of shifts or the length of the operand is O. 

###### Examples
- I. Data: Length of operand (in bytes) = 08 Operand = 85A4C719FE06741EI6 Number of shifts = 04 

   - Result: Shifted operand = F85A4C719FE06741 16 This is the original operand shifted right four bits arithmetically; the four most significant bits all take the value of the original sign bit (I). 

      - Carry = I, since the last bit shifted from the rightmost bit position was I. 

2. Data: Length of operand (in bytes) = 04 Operand = 3F6A42D3 16 Number of shifts = 03 

   - Result: Shifted operand = 07ED485A I6 This is the original operand shifted right three bits arithmetically; the three most significant bits all take the value of the original sign bit (0). 

      - Carry = 0, since the last bit shifted from the rightmost bit position was O. 

**273**

---

<!-- page:287 -->
**274** BIT MANIPULATIONS AND SHIFTS 

|Title
Name:|Multiple-PrecisionArithmeticShiftRight
MPASR|
|---|---|
|Purpose:|Arithmeticshiftrightamulti-byteoperand
Nbits|
|Entry:|RegisterpairHL=Baseaddressofoperand
RegisterB=Lengthofoperandinbytes
RegisterC=Numberofbitstoshift|
||TheoperandisstoredwithARRAY[Olasits
leastsignificantbyteandARRAY[LENGTH-ll
itsmostsignificantbyte,whereARRAY
isitsbaseaddress.|
|Exit:|Operandshiftedrightwiththemostsignificant
bitpropagated.
CARRY:=Lastbitshiftedfromleast
significantposition.|
|Registersused:|AF,BC,DE,HL|
|Time:|59cyclesoverheadplus
«34*length)+46)cyclespershift|
|Size:|Program28bytes|

###### MPASR: 

|;EXIT
;ORCL
|IFNUMBEROFSH
EARSCARRYINEI
|IFTSORLENGTHOFOPERANDIS0
THERCASE|
|---|---|---|
|LD
|A,C||
|OR
|A||
|RET
|Z
|;RETURNIFNUMBEROFSHIFTSIS0|
|LD
|A,B||
|OR|A
||
|RET|Z|;RETURNIFLENGTHOFOPERANDIS0|
|;CALCU
|LATEADDRESSOF
|MOSTSIGNIFICANT (LAST)BYTE
|
|LD
|E, B
|;ADDRESSOFMSB=BASE+LENGTH-l|
|LD
|D,O
||
|ADD|HL,DE||
|DEC|HL|;HL=ADDRESSOFMSB
;C=NUMBEROFSHIFTS
;A=LENGTHOFOPERAND|
|;LOOP
|ONNUMBEROFSH
|IFTSTOPERFORM
|
|;INITI|ALCARRY=MOST|SIGNIFICANT BITOFENTIREOPERAND|

---

<!-- page:288 -->
7C MULTIPLE-PRECISION ARITHMETIC SHIFT RIGHT (MPASR) **275** 

###### LOOP: 

###### ASRLP: 

###### CONT: 

|LD
RL
LD
LD
LD
;ROTATE|B,(HL)
B
B,A
E,L
D,H
BYTESRIGHT|;GETMOSTSIGNIFICANTBYTE
;CARRY=MOSTSIGNIFICANTBIT
;SAVEADDRESSOFMSB
STARTINGWITHMOSTSIGNIFICANT|
|---|---|---|
|RR
DEC
D.JNZ|(HU
HL
ASRLP|;ROTATEABYTERIGHT
;DECREMENTTOLESS SIGNIFICANT
BYTE|
|LD
LD
DEC
JR
RET|L,E
H,D
C
NZ,LOOP|;RESTOREADDRESSOFMSB
;DECREMENTNUMBEROFSHIFTS|

###### SAMPLE EXECUTION: 

SC7C: 

||LD|HL,AY
||;BASEADDRESSOFOPERAND|
|---|---|---|---|---|
||LD
|B,SZAY
||;LENGTHOFOPERANDINBYTES
|
||LD
CALL|C,SHIFTS
MPASR|
;RESULT
|;NUMBEROFSHIFTS
;SHIFT
OFSHIFTING
EDCBA987654321H, 4BITSIS
  
FEDCBA98765432H,C=O
|
||||INM|EMORYAY
 
=
032H
|
|||||AY+l
 
=
054H
|
|||||AY+2
 
=
076H
|
|||||AY+3
 
=
098H
|
|||||AY+4
 
=
OBAH
|
|||||AY+5
 
ODCH|
|||||AY+6
OFEH|
||JR|SC7C|||
||;DATA
|SECTION|||
|SZAY
|EQU
|7
|;LENGTH
|OFOPERANDINBYTES
|
|SHIFTS
|EQU
|4
|;NUMBER
|OFSHIFTS
|
|AY:|DB|21H,43H,|65H,87H,|OA9H,OCBH,OEDH|

END

---

<!-- page:289 -->
###### Multiple-Precision Logical Shift Left
(MPLSL) 

7D 

Shifts a multi-byte operand left logically by a specified number of bit positions. The length of the operand (in bytes) is 255 or less. The Carry flag is set from the last bit shifted out of the leftmost bit position. The operand is stored with its least significant byte at the lowest address. 

_Procedure:_ The program clears the Carry initially (to fill 'Yith a 0 bit) and then shifts the entire operand left one bit, starting with the least significant byte. It repeats the operation for the specified number of shifts. 

**Registers Used:** AF, BC, DE 

**execution Time:** NUMBER OF SHIFTS * (27+34. LENGTH OF OPERAND IN BYTES) + 31 cycles 

**Program Size:** 21 bytes 

**Data Memory Required:** None 

###### Special Cases:
I. If the length of the operand is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

2. If the number of shifts is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of operand in **HL** Length of operand in bytes in B Number of shifts (bit positions) in C 

Operand shifted left logically by the specified number of bit positions (the least significant bit positions are filled with O's). The Carry flag is set from the last bit shifted out of the leftmost bit position. Carry is cleared if either the number of shifts or the length of the operand is o. 

###### Examples
|1.
Data:|Length of operand (in bytes)=08
Operand=85A4C719FE0674IE16
Number of shifts=04|2.
Data:|Lengthofoperand (in bytes)=04
Operand=3F6A42D316
Numberofshifts=03|
|---|---|---|---|
|Result:|Shifted operand=5A4C719FE06741 E016
|Result:|Shifted operand=FB52169816
|
||Thisisthe original operand shifted left four
bits logically; the four least significant bits
are all cleared.
||Thisisthe original operand shifted left three
bits logically; the three least significant bits
are all cleared.
|
||Carry=0,since the last bit shifted from the
leftmost bit position wasO.||Carry=I, since the last bit shifted from the
leftmost bit position was I.|

###### 276

---

<!-- page:290 -->
7D MULTIPLE-PRECISION LOGICAL SHIFT IHT (MPLSL) **277** 

|TitIe
Name:|Multiple-PrecisionLogicalShiftLeft
MPLSL|
|---|---|
|Purpose:|Logicalshiftleftamulti-byteoperand
Nbits|
|Entry:|RegisterpairHL=Baseaddressofoperand
RegisterB=Lengthofoperandinbytes
RegisterC=Numberofbitstoshift|
||TheoperandisstoredwithARRAY[OJasits
leastsignificantbyteandARRAY[LENGTH-1J
itsmostsignificantbyte,whereARRAY
isitsbaseaddress.|
|Exit:|Operandshiftedleftfillingtheleast
significantbitswithzeros
CARRY:=Lastbitshiftedfrom
mostsignificantposition|
|Registersused:|AF,BC,DE|
|Time:|31cyclesoverheadplus
«34*length)+27)cyclespershift|
|Size:|Program21bytes|

MPLSL: 

|;EXIT
;ORC|IFNUMBEROFSHIFTSORLENGTHOFOPERANDIS0
LEARSCARRYINEITHERCASE|
|---|---|
|LD|A,C|
|OR|A|
|RET|Z
;RETURNIFNUMBEROFSHIFTSIS0|
|LD|A,B|
|OR|A|
|RET|Z
;RETURNIFLENGTHOFOPERANDIS0|
|;LOOP|ONNUMBEROFSHIFTSTOPERFORM|
|;A=|LENGTHOFOPERAND|
|;C=|NUMBEROFSHIFTS|
|;HL=|ADDRESSOFLEASTSIGNIFICANT (FIRST)BYTEOFOPERAND|
|;CARR|Y=0INITIALLYFORLOGICALSHIFT|

###### LOOP: 

|LD|E,L|;SAVEADDRESSOFLSB|
|---|---|---|
|LD|D,H||
|LD|B,A|;B=LENGTHOFOPERAND|
|OR|A|;CLEARCARRYFORLOGICALSHIFT|

---

<!-- page:291 -->
**278** BIT MANIPULATIONS AND SHIFTS 

###### ;ROTATE BYTES STARTING WITH LEAST SIGNIFICANT 

|LSLLP:||||
|---|---|---|---|
||RL
INC
DJNZ
|(HU
HL
LSLLP
|;ROTATENEXTBYTELEFT
;INCREMENTTOMORESIGNIFICANTBYTE
|
||LD
|L.E
|;RESTOREADDRESSOFLSB|
||LD
|H.D||
||DEC
|C
|;DECREMENTNUMBEROFSHIFTS|
||JR
RET|NZ.LOOP||

###### SAMPLE EXECUTION: 

|SC7D:|||||
|---|---|---|---|---|
||LD
LD
LD
CALL|HL.AY
B.SZAY
C.SHIFTS
MPLSL|
;RESULT|
;HL=BASEADDRESSOFOPERAND
;B=LENGTHOFOPERANDINBYTES
;C=NUMBEROFSHIFTS
;SHIFT
OFSHIFTING
4 BITSIS
C=O
EDCBA987654321H.
DCBA9876543210H.|
||||INM|EMORYAY
=
010H|
|||||AY+l
032H|
|||||AY+2=054H|
|||||AY+3=076H|
|||||AY+4=098H|
|||||AY+5=OBAH|
|||||AY+6=ODCH|
||JR|SC7D|||
|SZAY|;DATA
EQU|SECTION
7|;LENGTH|OFOPERANDINBYTES|
|SHIFTS|
EQU|4|;NUMBER|OFSHIFTS|
|AY:|
DB|21H.43H.6|
5H.87H.O|A9H.OCBH.OEDH|
||END||||

---

<!-- page:292 -->
7E 

###### Multiple-Precision Logical Shift Right
(MPLSR) 

Shifts a multi-byte operand right logically by a specified number of bit positions. The length of the operand (in bytes) is 255 or less. The Carry flag is set from the last bit shifted out of the rightmost bit position. The operand is stored with its least significant byte at the lowest address. 

_Procedure:_ The program clears the Carry initially (to fill with a 0 bit) and then shifts the entire operand right one bit, starting with the most significant byte. It repeats the operation for the specified number of shifts. 

- **Registers Used:** AF, BC, DE, HL 

- Execution Time: NUMBEROFSHIFTS *(35+34. LENGTH OF OPERAND IN BYTES)+ 59 cycles 

- **Program Size:** 26 bytes 

**Data Memory Required:** None 

###### Special cases:
I. If the length of the operand is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

2. If the number of shifts is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of operand in **HL** Length of operand in bytes in B Number of shifts (bit positions) in C 

Operand shifted right logically by the specified number of bit positions. (The most significant bit positions are filled with O's.) 

- The Carry flag is set from the last bit shifted out of the rightmost bit position. Carry is cleared if either the number of shifts or the length of the operand is O. 

###### Examples
1. Data: Length of the operand (in bytes) = 08 Operand = 85A4C7l9FE0674lE 16 Number of shifts = 04 

   - Result: Shifted operand = 085A4C7l9FE06741 16 This is the original operand shifted right four bits logically; the four most significant bits are all cleared. 

   - Carry = I, since the last bit shifted from the rightmost bit position was I. 

2. Data: Length of operand (in bytes) = 04 Operand = 3F6A42D3 16 Number of shifts = 03 

   - Result: Shifted operand = 07ED485A 16 This is the original operand shifted right three bits logically; the three most significant bits are all cleared. 

      - Carry = 0, since the last bit shifted from the rightmost bit position was O. 

**279**

---

<!-- page:293 -->
**280** BIT MANIPULATIONS AND SHIFTS 

|Title
Name:||Multiple-PrecisionLogicalShiftRight
MPLSR|
|---|---|---|
|Purpose:||Logicalshiftrightamulti-byteoperandNbits|
|Entry:||RegisterpairHL=Baseaddressofoperand
RegisterB=Lengthofoperandinbytes
RegisterC=Numberofbitstoshift|
|||TheoperandisstoredwithARRAY[O]asits
leastsignificantbyteandARRAY[LENGTH-IJ
itsmostsignificantbyte,whereARRAY
isitsbaseaddress.|
|Exit:||Operandshiftedrightfillingthemost
significantbitswithzeros|
|||CARRY:=Lastbitshiftedfromleast
significantposition|
|Registers|used:|AF,BC,DE,HL|
|Time:||59cyclesoverheadplus
«34*lengt.h)+35)cyclespershift|
|Size:||Program26bytes|

MPLSR: 

|;EXIT
;ORCL
|IFNUMBEROF
EARSCARRYIN
|SHIFTSORLENGTHOFOPERANDIS0
 EITHERCASE|
|---|---|---|
|LD
|A,C||
|OR|A||
|RET
|Z
|;RETURNI FNUMBEROFSHIFTSISO|
|LD
|A,B||
|OR|A||
|RET|Z|;RETURNIFLENGTHOFOPERANDIS0|
|;CALCU|LATEADDRESS|OFMOSTSIGNIFICANT (LAST)BYTE
|
|LD|E,B|;ADDRESSOFMSB=BASE+LENGTH-l|
|LD
|D,O||
|ADD|HL,DE||
|DEC|HL|;HL=ADDRESSOFMSB
;C=NUMBEROFSHIFTS
|
|||;A=LENGTHOFOPERAND
|
|;LOOP
|ONNUMBEROF
|SHIFTSTOPERFORM
|
|;START|WITHCARRY|=0FORLOGICALSHIFT|

---

<!-- page:294 -->
7E MULTIPLE~PRECISION LOGICAL SHIFT RIGHT (MPLSR) **281** 

###### LOOP: 

###### LSRLP: 

|OR
LD
LD
LD
;ROTATE|A
B,A
E,L
D,H
BYTESSTARTING|;CLEARCARRYFORLOGICALSHIFT
;B=LENGTHOFOPERAND
;SAVEADDRESSOFMSB
WITHMOSTSIGNIFICANT|
|---|---|---|
|RR
DEC|(HU
HL|;ROTATEABYTERIGHT
;DECREMENTTOLESSSIGNIFICANTBYTE|
|D,JNZ|LSRLP||
|LD|L,E|;RESTOREADDRESSOFMSB|
|LD|H,D||
|DEC
,JR
RET|C
NZ,LOOP|;DECREMENTNUMBEROFSHIFTS|

###### SAMPLE EXECUTION: 

SC7E: 

|LD|HL,AY|;HL=BASE|ADDRESSOFOPERAND||
|---|---|---|---|---|
|LD|B,SZAY|;B=LENGTH|OFOPERANDINBYTES||
|LD|C,SHIFTS|;C=NUMBER|OFSHIFTS||
|CALL|MPLSR|;SHIFT|||
|||;RESULTOFS|HIFTING
EDCBA987654321H,|4 BITS
IS|
||||OEDCBA98765432H,|C=O|
|||INMEMORY|AY
032H||
||||AY+l= 054H||
||||AY+2
076H||
||||AY+3= 098H||
||||AY+4
OBAH||
||||AY+5
ODCH||
||||AY+6=OOEH||

||,JR|SC7E||
|---|---|---|---|
||;DATA|SECTION||
|SZAY|EQU|7|;LENGTHOFOPERANDINBYTES|
|SHIFTS|EQU|4
|;NUMBEROFSHIFTS
|
|AY:|DB|21H,43H|,65H,87H,OA9H,OCBH,OEDH|
||END|||

---

<!-- page:295 -->
7F 

###### **Multiple-Precision Rotate Right** (MPRR) 

Rotates a multi-byte operand right by a specified number of bit positions as if the most significant bit and least significant bit were connected. The length of the operand (in bytes) is 255 or less. The Carry flag is set from the last bit shifted out of the rightmost bit position. The operand is stored with its least significant byte at the lowest address. 

_Procedure:_ The program shifts bit 0 of the least significant byte of the operand to the Carry flag and then rotates the entire operand right one bit, starting with the most significant byte. It repeats the operation for the specified number of rotates. 

**Registers Used:** AF, BC. DE, HL, IX 

**Execution Time:** NUMBER OF ROTATES * (58 + 34 * LENGTH OF OPERAND IN BYTES) + 83 cycles 

**Program Size:** 33 bytes 

**Data Memory Required:** None 

**Special Cases:** 

I. If the length of the operand is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

2. If the number of rotates is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of operand in HL Length of operand in bytes in B Number of rotates (bit positions) in C 

Operand rotated right logically by the specified number of bit positions (the most significant bit positions are filled from the least significant bit positions). The Carry flag is set from the last bit shifted out of the rightmost bit position. Carry is cleared if either the number of rotates or the length of the operand is O. 

###### Examples
- I. Data: Length of operand (in bytes) = 08 2. Data: Length of operand (in bytes) = 04 Operand = 85A4C7l9FE06741E'6 Operand = 3F6A42D3'6 Number of rotates = 04 Number of rotates = 03 

- Result: Rotated operand = E85A4C719FE06741'6 Result: Rotated operand = 67ED485A'6 This is the original operand rotated right four This is the original operand rotated right bits; the four most significant bits are equivthree bits; the three most significant bits are alent to the original four least significant equivalent to the original three least signifbits. icant bits. 

- Carry = I, since the last bit shifted from the Carry = 0, since the last bit shifted from the rightmost bit position was I. rightmost bit position was O. 

###### 282

---

<!-- page:296 -->
7F MULTIPLE-PRECISION ROTATE RIGHT (MPRR) **283** 

|Title
Name:||Multiple-PrecisionRotateRight
MPRR|
|---|---|---|
|Purpose:||Rotaterightamulti-byteoperandNbits|
|Entry:||RegisterpairHL=Baseaddressofoperand
RegisterB=Lengthofoperandinbytes
RegisterC=Numberofbitstorotate|
|||TheoperandisstoredwithARRAY[O]asits
leastsignificantbyteandARRAY[LENGTH-l]
itsmostsignificantbyte,whereARRAY
isitsbaseaddress.|
|Exit:||Operandrotatedright
CARRY:=Lastbitshiftedfromleast
significantposition|
|Registers|used:|AF,BC,DE,HL,IX|
|Time:||83cyclesoverheadplus
«34*length)+58)cyclesperrotate|
|Size:||Program33bytes|

MPRR: 

;EXIT IF NUMBER OF ROTATES OR LENGTH OF OPERAND IS ° ;OR CLEARS CARRY IN EITHER CASE LD A,C OR A RET Z ;RETURN IF NUMBER OF ROTATES IS ° LD A,B OR A RET Z ; RETURN IF LENGTH OF OPERAND IS 0 ;CALCULATE ADDRESS OF MOST SIGNIFICANT (LAST) BYTE PUSH HL POP IX ;IX POINTS TO LSB (FIRST BYTE) LD E,B ; ADDRESS OF MSB = BASE + LENGTH-l LD D,O ADD HL.DE DEC HL ;HL POINTS TO MSB (LAST BYTE) ;C = NUMBER OF ROTATES ;A = LENGTH OF OPERAND ;LOOP ON NUMBER OF ROTATES TO PERFORM ;CARRY = LEAST SIGNIFICANT BIT OF ENTIRE OPERAND

---

<!-- page:297 -->
**284** BIT MANIPULATIONS AND SHIFTS 

LOOP: 

||LD
|B,(IX+O)|;GETLSB
|
|---|---|---|---|
||RR
|B
|;CARRY=BIT0OFLSB
|
||LD
LD
LD
|B,A
E,L
D,H|;B=LENGTHOFOPERANDINBYTES
;SAVEADDRESSOFMSB|
|RRLP:|;ROTATE|BYTESRIGHT|STARTINGWITHMOSTSIGNIFICANT|
||RR|(HU|;ROTATE ABYTERIGHT
I|
||DEC
D.JNZ|HL
RRLP|;DECREMENTTOLESS SIGNIFICANTBYTE|
||LD|L,E
|;RESTOREADDRESSOFMSB|
||LD|H,D||
||DEC|C
|;DECREMENTNUMBEROFROTATES|
||• .JR
RET|NZ,LOOP||

###### SAMPLE EXECUTION: 

###### SC7F: 

|LD|HL,AY||;BASEADDRESSOFOPERAND|
|---|---|---|---|
|LD|B,SZAY||;LENGTHOFOPERANDINBYTES|
|LD|C,ROTAT|S|;NUMBEROFROTATES|
|CALL|MPRR|;ROTATE||
|||;RESULT|OFROTATINGEDCBA987654321H, 4BITSIS
lEDCBA98765432H,c=o|
|||INM|EMORYAY
=032H|
||||AY+l=054H|
||||AY+2
076H|
||||AY+3
098H|
||||AY+4
OBAH|
||||AY+5
ODCH|
||||AY+6
01EH|

..JR SC7F 

|SZAY|;DATA
EQU|SECTION
7|;LENGTH|OFOPERANDINBYTES|
|---|---|---|---|---|
|ROTATS|EQU|4|;NUMBER|OFROTATES|
|AY:|DB|21H,43H,|65H,87H,O|A9H,OCBH,OEDH|
||END||||

---

<!-- page:298 -->
7G 

###### **Multiple-Precision Rotate Left** (MPRL) 

Rotates a multi-byte operand left by a specified number of bit positions as if the most significant bit and least significant bit were connected. The length of the operand (in bytes) is 255 or less. The Carry flag is set from the last bit shifted out of the leftmost bit position. The operand is stored with its least significant byte at the lowest address. 

_Procedure:_ The program shifts bit 7 of the most significant byte of the operand to the Carry flag. It then rotates the entire operand left one bit, starting with the least significant byte. It repeats the operation for the specified number of rotates. 

###### **Registers Used:** AF, BC, DE, HL, IX 

**Execution Time:** NUMBER OF ROTATES * (58 + 34 * LENGTH OF OPERAND IN BYTES) + 104 cycles 

**Program Size:** 35 bytes 

- **Data Memory Required:** None 

**Special cases:** 

I. If the length of the operand is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

2. If the number of rotates is 0, the program exits immediately with the operand unchanged and the Carry flag cleared. 

###### Entry Conditions
###### Exit Conditions
Base address of operand in **HL** Length of operand in bytes in B Number of rotates (bit positions) in C 

Operand rotated left the specified number of bit positions (the least significant bit positions are filled from the most significant bit positions). The Carry flag is set from the last bit shifted out of the leftmost bit position. Carry is cleared if either the number of rotates or the length of the operand is O. 

###### Examples
- I. Data: Length of operand (in bytes) = 08 Operand = 85A4C7I9FE06741E 16 Number of rotates = 04 

   - Result: Rotated operand = 5A4C7I9FE06741E8 16 This is the original operand rotated left four bits; the four least significant bits are equivalent to the original four most significant bits. 

      - Carry = 0, since the last bit shifted from the leftmost bit position was O. 

2. Data: Length of operand (in bytes) = 04 Operand = 3F6A42D3 16 Number of rotates = 03 

   - Result: Rotated operand = FB521699 16 This is the original operand rotated left three bits; the three least significant bits are equivalent to the original three most significant bits. 

      - Carry = I, since the last bit shifted from the leftmost bit position was I. 

**285**

---

<!-- page:299 -->
**286** BIT MANIPULATIONS AND SHIFTS 

|TitIe
Name:|Multiple-PrecisionRotateLeft
MPRL|
|---|---|
|Purpose:|Rotateleftamulti-byteoperandNbits|
|Entry:|RegisterpairHL=Baseaddressofoperand
RegisterB=Lengthofoperandinbytes
RegisterC=Numberofbitstorotate|
||TheoperandisstoredwithARRAY[Olasits
leastsignificantbyteandARRAY[LENGTH-ll
itsmostsignificantbyte,whereARRAY
isitsbaseaddress.|
|Exit:|Operandrotatedleft
CARRY:=Lastbitshiftedfrom most
significantposition|
|Registersused:|AF,BC,DE,HL,IX|
|Time:|104cyclesoverheadplus
«34*length)+58)cyclesperrotate|
|Size:|Program35bytes|

MPRL: 

|,EXIT
;ORC
|IFNUMBEROF
LEARSCARRYIN
|ROTATESORLENGTHOFOPERANDIS0
 EITHERCASE|
|---|---|---|
|LD|A,C||
|OR|A
||
|RET|Z
|,RETURNIFNUMBEROFROTATESIS0|
|LD|A,B||
|OR|A||
|RET|Z|;RETURNIFLENGTHOFOPERANDIS0|
|;CALC|ULATE
ADDRESS|OFMOSTSIGNIFICANT(LAST)BYTE
|
|PUSH|HL|;SAVEADDRESSOFFIRSTBYTE
|
|LD|E,B
|;ADDRESSOFMSB=BASE+LENGTH-l|
|LD|0,0||
|ADD|HL.DE||
|DEC|HL||
|PUSH|HL||
|POP|IX|;IXPOINTSTOMOSTSIGNIFICANTBYTE
|
|POP|HL|;HLPOINTSTOLEASTSIGNIFICANTBYTE|
|||;C=NUMBEROFROTATES|
|||;A=LENGTHOFOPERAND
|
|;LOOP|ONNUMBER
OF|ROTATESTOPERFORM|

---

<!-- page:300 -->
7G MULTIPLE-PRECISION ROTATE LEFT (MPRL) **287** 

###### ;CARRY = MOST SIGNIFICANT BIT OF ENTIRE OPERAND 

###### LOOP: 

###### RLLP: 

|LD
RL
|B,<IX+O)
B
|;GETMOSTSIGNIFICANTBYTE
;CARRY= BIT 7OFMSB
|
|---|---|---|
|LD
LD
LD
|B,A
E,L
D,H
|;B =LENGTHOFOPERANDINBYTES
;SAVEADDRESSOFLSB
|
|;ROTATE|BYTESLEFT|STARTINGWITHLEASTSIGNIFICANT|
|RL
INC
DJNl
|(HU
HL
RLLP
|;ROTATEABYTELEFT
;INCREMENTTOMORESIGNIFICANTBYTE
|
|LD
LD
|L,E
H,D|;RESTOREADDRESSOFLSB
|
|DEC
JR
RET|C
Nl,LOOP|,DECREMENTNUMBEROFROTATES|

###### SAMPLE EXECUTION: 

SC7G: 

||LD
LD
|HL,AY
B,SlAY
||;HL=BASEADDRESSOFOPERAND
;B=LENGTHOFOPERANDINBYTES
|
|---|---|---|---|---|
||LD
CALL|C,ROTA
MPRL|TS
;ROTATE
,RESULT
INM|;C=NUMBEROFROTATES
OFROTATING
EDCBA987654321H, 4 BITSIS
EMORYAY
=
DCBA987654321EH,C=O
01EH
|
|||||AY+l=032H
|
|||||AY+2= 054H
|
|||||AY+3=076H
|
|||||AY+4=0981-4
 
|
|||||AY+5
OBAH
|
|||||AY+6=ODCH|
||JR|SC7G|||
||;DATA
|SECTION|||
|SlAY
|EQU
|7
|;LENGTH
|OFOPERANDINBYTES
|
|ROTATS
AY:|EQU
DB
END|4
21H,43H|;NUMBER
,65H,87H,O|OFROTATES
A9H,OCBH,OEDH|

---

<!-- page:301 -->
8A 

###### **String Compare** (STRCMP) 

Compares two strings and sets the Carry and Zero flags appropriately. The Zero flag is set to I if the strings are identical and to 0 otherwise. The Carry flag is set to 1 if the string with the base address in DE (string 2) is larger than the string with the base address in HL (string 1); the Carry flag is set to 0 otherwise. The strings are a maximum of 255 bytes long and the actual characters are preceded by a byte containing the length. If the two strings are identical through the length of the shorter, the longer string is considered to be larger. 

_Procedure:_ The program first determines which string is shorter from the lengths that precede the actual characters. It then compares the strings one byte at a time through the length of the shorter. The program exits with the flags set if it finds corresponding bytes that differ. If the strings are the same through the length of the 

**Registers Used:** AF, BC, DE, HL **Execution nme:** 

I. If the strings are not identical through the length of the shorter, the time is91 + 60 * NUMBER OF CHARACTERS COMPARED. If; for example, the routine compares five characters before finding a disparity, the execution time is 

91 + 60 * 5= 91 + 300= 391 cycles 

2. If the strings are identical through the length of the shorter, the time is 131 + 60 * LENGTH OF SHORTER STRING. If; for example, the shorter string is eight bytes long, the execution time is 131 + 60 * 8 = 13l + 480 = 611 cycles 

**Program Size:** 32 bytes 

**Data Memory Required:** Two bytes anywhere in RAM for the lengths of the strings (addresses LENSI and LENS2). 

shorter, the program sets the flags by comparing the lengths. 

###### Entry Conditions
###### Exit Conditions
Base address of string 2 in DE Base address of string I in HL 

- Flags set as if string 2 had been subtracted from string 1. If the strings are the same through the length of the shorter, the flags are set as if the length of string 2 had been subtracted from the length of string 1. 

- Zero flag = 1 if strings are identical, 0 ifthey are not. 

- Carry flag = 1 if string 2 is larger than string 1, 0 if they are identical or string 1 is larger. If the strings are the same through the length of the shorter, the longer one is considered to be larger. 

**288**

---

<!-- page:302 -->
8A STRING COMPARE (STRCMP) **289** 

###### Examples
- I. Data: String 1 = OS'PRINT' (05 is the length of the 3. Data: String 1 = OS'PRINT' (05 is the length of the string) string) 

- String 2 = 03'END' (03 is the length of the String 2 = 06'SYSTEM' (06 is the length of string) the string) 

   - Result: Zero flag = 0 (strings are not identical) Carry flag = 0 (string 2 is not larger than string 1) 

      - Result: Zero flag = 0 (strings are not identical) Carry flag = I (string 2 is larger than string I) 

2. Data: String 1 = OS'PRINT' (05 is the length of the string) 

String 2 = 02'PR' (02 is the length of the string) 

   - Result: Zero flag = 0 (strings are not identical) Carry flag = 0 (string 2 is not larger than string 1) 

The longer string (string 1) is considered to be larger. If you want to determine whether string 2 is an abbreviation of string 1, you could use Subroutine 8C (Find the Position of a Substring) and determine whether string 2 was part of string I and started at the first character. We are assuming here that the strings consist 

of ASCII characters. Note that the byte preceding the actual characters contains a hexadecimal number (the length of the string), not a character. We have represented this byte as two hexadecimal digits in front of the string. The string itself is shown surrounded by single quotation marks. These serve only to delimit strings in the examples; they are not actually part of the data. This format is used to display string data in the examples throughout this chapter. 

This routine treats spaces like other characters. If, for example, the strings are ASCII, the routine will find that SPRINGMAID is larger than SPRING MAID, since an ASCII M (4D I6) is larger than an ASCII space (2016)' 

|Title
Name:|Stringcompare
STRCMP|
|---|---|
|Purpose:|Compare2stringsandreturnCandZflagsset
orcleared|
|Entry:|RegisterpairHL
RegisterpairDE=
Baseaddressofstring1
Baseaddressofstring2|
||Astringisa maximumof255byteslongplus
alengthbytewhichprecedesit.|

---

<!-- page:303 -->
###### **290** STRING MANIPULATION 

|Exit:|IFstring1 =string2THEN
Z=l,C=O
IFstring1>string2THEN
Z=O,C=O
IFstring1<string2THEN
Z=O,C=l|
|---|---|
|Registersused:|AF,BC,DE,HL|
|Time:|91cyclesoverheadplus60cyclesperbyteplus
40cyclesifstringsareidentical
throughlengthofshorter|
|Size:|Program32bytes
Data
2bytes|

###### STRCMP: 

|,DETERM
|INEWHICHSTRING
|ISSHORTER
||
|---|---|---|---|
|;LENGTH
|OFSHORTER=NU
|MBEROFBYTES
|TOCOMPARE
|
|LD
|A,(HL)
|,SAVELENGTH|OFSTRING1|
|LD
|(LENS1),A
|||
|LD
|A,(DE)
|,SAVELENGTH|OFSTRING2|
|LD
|(LENS2),A
|||
|CP
|(HU
|;COMPARETOL
|ENGTHOFSTRING1
|
|JR
|C,BEGCMP
|;,JUMPIFSTRI
|NG2 I SSHORTER
|
|LD|A,(HU|,ELSESTRING|1ISSHORTER|

|BEGCMP:|,COMPARE|STRINGSTHR|OUGHLENGTHOFSHORTER
|
|---|---|---|---|
||OR|A
|;TESTLENGTHOFSHORTERSTRING
|
||",IR|Z.CMPLEN|;COMPARELENGTHS
|
||LD|B,A
|•IFLENGTHISZERO
,B=NUMBEROFBYTESTOCOMPARE
|
|CMPLP:|EX|DE,HL|,DE =STRING1
;HL=STRING2|
||INC
INC
|HL
DE
|,INCREMENTTONEXTBYTES|
||LD|A.(DE)
|;GETABYTEOFSTRING1|
||CP
|(HU
|,COMPARETOBYTEOFSTRING2|
||RET|NZ|,RETURNWITHFLAGSSETIFBYTES
,NOTEQUAL|
||DJNZ|CMPLP|;CONTINUETHROUGHALLBYTES|
||,STRINGS
'SO<sup>USE</sup>|SAMETHROUG
<sup>LENGTHSTOS </sup>|HLENGTHOFSHORTER
<sup>ETFLAGS</sup>|
|CMPLEN:|LD
|A.(LENS1)
|;COMPARELENGTHS|
||LD
CP|HL,LENS2
(HU||
||RET||;RETURNWITHFLAGSSETORCLEARED|
||;DATA|||
|LENS1:|DS|1|,LENGTHOFSTRING1|
|LENS2:|DS|1|,LENGTHOFSTRING2|

---

<!-- page:304 -->
8A STRING COMPARE (STRCMP) **291** 

||5AMPLE|EXECUTION:||
|---|---|---|---|
|5C8A:||||
||LD
LD
CALL|HL.51
DE.52
STRCMP|;BASEADDRESSOFSTRING1
,BASEADDRESSOFSTRING2
,COMPARESTRINGS
;COMPARING"STRING1"AND"STRING2"
,RESULTSINSTRING1LESSTHAN
,STRING2.SOZ=O.C=1|
||JR|SC8A|,LOOPFORANOTHERTEST|
|51 :
52:|DB
DB|20H....STRING1
20H....STRING2||
||END|||

---

<!-- page:305 -->
88 

###### **String Concatenation** (CONCAT) 

Combines (concatenates) two strings, placing the second immediately after the first in memory. If the concatenation produces a string longer than a specified maximum, the program concatenates only enough of string 2 to give the combined string its maximum length. The Carry flag is cleared if all of string 2 can be concatenated or set to 1 if part of string 2 must be dropped. Both strings are a maximum of 255 bytes long and the actual characters are preceded by a byte containing the length. 

string 1 to determine where to start adding characters and the length of string 2 to determine how many characters to add. If the sum of the lengths exceeds the maximum, the program indicates an overflow and reduces the number of characters it must add (the number is the maximum length minus the length of string 1). It then moves the appropriate number of characters from string 2 to the end of string 1, updates the length of string 1, and sets the Carry flag to indicate whether any characters were discarded. 

_Procedure:_ The program uses the length of 

**Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 21 * NUMBER OF CHARACTERS CONCATENATED plus 288 cycles overhead. NUMBER OF CHARACTERS CONCATENATED is normally the length of string 2, but it will be the maximum length of string I minus its current length if the combined string would be too long. If, for example, NUMBER OF CHARACTERS CONCATENATED is 14'6 (20 lO), the execution time is 

21 * 20 + 288 = 420 + 288 = 708 cycles 

**Program Size:** 83 bytes 

**Dala Memory Required:** Five bytes anywhere in RA M for the base address of string I (2 bytes starting at address S 1 ADR), the lengths of the strings (addresses SILEN and S2LEN), and a flag that 

indicates whether the combined strings overflowed (address STRGOV). 

**SpeCial Cases:** 

I. If concatenating would make the string longer than its specified maximum length, the program concatenates only enough of string 2 to reach the maximum. If any of string 2 must be truncated, the Carry flag is set to I. 

2. If string 2 has a length of 0, the program exits with the Carry flag cleared (no errors) and string I unchanged. That is, a length of 0 for either string is interpreted as 0, not as 256. 

3. If the original length of string I exceeds the specified maximum, the program exits with the Carry flag set to I (indicating an error) and string I unchanged. 

###### Entry Conditions
###### Exit Conditions
Base address of string 2 in DE Base address of string 1 in **HL** Maximum length of string 1 in B 

String 2 concatenated at the end of string 1 and the length of string 1 increased appropriately. If the resulting string would exceed the maximum length, only the part of string 2 that would give string 1 its maximum length is concatenated. If any part of string 2 must be dropped, the Carry flag is set to 1. Otherwise, the Carry flag is cleared. 

**292**

---

<!-- page:306 -->
8B STRING CONCATENATION (CONCAT) **293** 

###### Examples
- I. Data: Maximum length of string I = OE'6 = 1410 String 1= 07'JOHNSON' (07 is the length of the string) 

      - String 2 = OS',DON' (OS is the length of the string) 

   - Result: String 1= OC'JOHNSON, DON'(OC'6= 1210 is the length of the combined string with string 2 placed after string I) 

      - Carry = 0, since the concatenation did not produce a string exceeding the maximum length. 

2. Data: String I = 07'JOHNSON' (07 is the length of the string) 

String 2= 09',RICHARD'(09 is the length of the string) 

   - Result: String 1= OE'JOHNSON, RICHA' (OE'6 = 1410 is the maximum length allowed, so the last two characters of string 2 have been dropped) 

      - Carry= I, since the concatenation produced a string longer than the maximum length. 

Note that we are representing the initial byte (containing the length of the string) as two hexadecimal digits in both examples. 

|**Title**
**Name:**|**StringConcatenation**
**CONCAT**|
|---|---|
|**Purpose:**|**Concatenate2 stringsintoonestring**|
|**Entry:**|**RegisterpairHL= Baseaddressofstring1 **
**RegisterpairDE= Baseaddressofstring**2
**RegisterB = Maximumlengthofstring1 **|
||**Astringisa maximumof255byteslongplus**
**alengthbytewhichprecedesit.**|
|**Exit:**|**String1 :=string1 concatenatedwithstring**2
**Ifnoerrorsthen**
**CARRY:=**0
**else**
**begin**
**CARRY:=1 **
**iftheconcatenationmakesstring1 too**
**long,concatenateonlyenoughofstring**2
**togivestring1 itsmaximumlength.**
**iflength(stringl)> maximumlengththen**
**noconcatenationisdone**
**end,**|

---

<!-- page:307 -->
**294** STRING MANIPULATION 

Registers used: AF.BC.DE.HL Time: Approximately 21 * (length of string 2) cycles plus 288 cycles overhead Size: Program 83 bytes Data 5 bytes 

###### CONCAT: 

:DETERMINE WHERE TO START CONCATENATING ;CONCATENATION STARTS AT THE END OF STRING 1 ;END OF STRING 1 = BASEl + LENGTHl + 1, WHERE ; THE EXTRA 1 MAKES UP FOR THE LENGTH BYTE ;NEW CHARACTERS COME FROM STRING 2, STARTING AT , BASE2 + 1 (SKIPPING OVER LENGTH BYTE) LD (S1ADR),HL ;SAVE ADDRESS OF STRING 1 PUSH BC ;SAVE MAXIMUM LENGTH OF STRING 1 LD A, (HL) ;SAVE LENGTH OF STRING 1 LD (SlLEN),A LD C,A ;ENDI = BASEl + LENGTHI + 1 LD B,O ADD HL.BC INC HL ;HL = START OF CONCATENATION LD A, (DE) ;SAVE LENGTH OF STRING 2 LD (S2LEN),A INC DE ;DE = FIRST CHARACTER OF STRING 2 POP BC ; RESTORE MAX I MUM LENGTH ;DETERMINE HOW MANY CHARACTERS TO CONCATENATE LD C,A ;ADD LENGTHS OF STRINGS LD A, (SlLEN) ADD A.C .,JR C, TOOLNG ; JUMP IF SUM EXCEEDS 255 CP B ;COMPARE TO MAXIMUM LENGTH JR Z,LENOK ;JUMP IF NEW STRING IS MAX LENGTH JR C,LENOK ; OR LESS 

TOOLNG: 

;COMBINED STRING IS TOO LONG INDICATE A STRING OVERFLOW, STRGOV := OFFH ; NUMBER OF CHARACTERS TO CONCATENATE MAXLEN - SlLEN ; LENGTH OF STRING 1 = MAXIMUM LENGTH LD A,OFFH ; INDICATE STRING OVERFLOW LD (STRGOV),A LD A, (SlLEN.l ;CALCULATE MAXLEN - SlLEN LD C,A LD A,B SUB C RET C :EXIT IF ORIGINAL STRING TOO LONG LD (S2LEN).A ;CHANGE S2LEN TO MAXLEN - SlLEN LD A,B ;LENGTH OF STRING 1 = MAXIMUM LD (SlLEN), A JR DOCAT ;PERFORM CONCATENATION

---

<!-- page:308 -->
86 STRING CONCATENATION (CONCAT) **295** 

|LENOK:|,RESUL
,LENG
,INDI
,NUMB
|TINGLENGTHDOES
THOFSTRING1=
CATENOOVERFLOW.
EROFCHARACTERS
|NOTEXCEEDMAXIMUM
 SILEN+S2LEN
 STRGOV:=0
TOCONCATENATE=LENGTHOFSTRING2
|
|---|---|---|---|
||LD
SUB
LD|(SILEN).A
A
(STRGOV).A|,SAVESUMOFLENGTHS
,INDICATENOOVERFLOW|
||,CONCA
,TOE|TENATESTRINGSBY
NDOFSTRING1|MOVINGCHARACTERSFROMSTRING2|
|DOCAT:||||
||LD
OR
|A.(S2LEN)
A|,GETNUMBEROFCHARACTERS|
||JR
|Z.EXIT
|,EXITIFNOTHINGTOCONCATENATE
|
||LD
LD|C.A
B.O|,BC=NUMBEROFCHARACTERS|
||EX|DE.HL|,DE=DESTINATION
|
||||,HL=SOURCE
|
||LDIR||,MOVECHARACTERS|
|EXIT:||||
||LD
LD
|A.(SILEN)
HL.(SIADR)
|;ESTABLISHNEWLENGTHOFSTRING1|
||LD
LD
RRA
RET|(HU.A
A.(STRGOV)|,CARRY=1 IFOVERFLOW.0 IFNOT|
||,DATA
|||
|SIADR:
|DS
|2|;BASEADDRESSOFSTRING1
|
|SILEN:
|DS
|1
|;LENGTHOFSTRING1
|
|S2LEN:
|DS
|1
|;LENGTHOFSTRING2
|
|STRGOV:|DS|1|,STRINGOVERFLOWFLAG|
||SAMPLE|EXECUTION:||
|SCSB:||||
||LD
|HL.Sl
|,HL=BASEADDRESSOFSI
|
||LD|DE.S2|;DE=BASEADDRESSOFS2|
||LD
CALL|B.20H
CONCAT|;B=MAXIMUMLENGTHOFSTRING1
;CONCATENATESTRINGS|
||JR|SCSB|;RESULTOFCONCATENATING
;"LASTNAME"AND".FIRSTNAME"
JISSI=13H."LASTNAME.FIRSTNAME"|
||;TEST 
|DATA.CHANGEFOR
|OTHERVALUES
|
|S1:|DB|SH|;LENGTHOFSI|
||
DB|
'LASTNAME|
,,32BYTEMAXLENGTH|

---

<!-- page:309 -->
**296** STRING MANIPULATION 

S2: DB OBH ;LENGTH OF S2 DB ". FIRSTNAME .' ; 32 BYTE MAX LENGTH END

---

<!-- page:310 -->
8e 

###### **Find the Position of a Substring** (POS) 

Searches for the first occurrence of a substring within a string. Returns the index at which the substring starts if it is found and 0 if it is not found. The string and the substring are both a maximum of 255 bytes long, and the actual characters are preceded by a byte containing the length. Thus, if the substring is found, its starting index cannot be less than 1 or more than 255. 

_Procedure:_ The program searches the string for the substring until either it finds the substring or the remaining part of the string is shorter than the substring and hence cannot possibly contain it. If the substring is not in the string, the program clears the accumulator; otherwise, the program places the starting index of the substring in the accumulator. 

**Registers Used:** AF, Be, DE, HL 

**Execution Time:** Data-dependent, but the overhead is 157 cycles, each successful match of I character takes 56 cycles, and each unsuccessful match of I character takes 148 cycles. The worst case is when the string and substring always match except for the last character in the substring, such as 

- String = 'AAAAAAAAB' 

- Substring = 'AAB' 

The execution time in that case is 

- (STRING LENGTH - SUBSTRING LENGTH + I) * (56 * (SUBSTRING LENGTH - I) + 148) + 154 

If, for example, STRING LENGTH = 9 and SUBSTRING LENGTH = 3 (as in the case shown), the execution time is 

- (9- 3+ I) * (56* (3- 1)+ 148)+ 154= 7 * 260+ 154 = 1820 + 154 = 1974 cycles 

**Program Size:** 69 bytes 

**Data Memory Required:** Seven bytes anywhere in RAM for the base address of the string (2 bytes 

starting at address STRING), the base address of the substring (2 bytes starting at address SUBSTG), the length of the string (address SLEN), the length ofthe substring (address SUBLEN), and the current starting index in the string (address INDEX). 

###### Special Coses:
I. If either the string or the substring has a length of 0, the program exits with 0 in the accumulator, indicating that it did not find the substring. 

2. If the substring is longer than the string, the program exits with 0 in the accumulator, indicating that it did not find the substring. 

3. If the program returns an index of I, the substring may be regarded as an abbreviation of the string. That is, the substring occurs in the string, starting at the first character. A typical example would be a string PRINT and a substring PRo 

4. If the substring occurs more than once in the string, the program will return only the index to the first occurrence (the occurrence with the lowest starting index). 

###### Entry Conditions
###### Exit Conditions
Base address of substring in DE Base address of string in **HL** 

A contains index at which first occurrence of substring starts if it is found and contains 0 if substring is not found. 

**297**

---

<!-- page:311 -->
###### **298** STRING MANIPULATION 

###### Examples
|I.|Data:|String =lD'ENTERSPEEDINMILES
PERHOUR'(lD16= 2910isthelengthof
the string)
Substring= OS'MILES' (05 isthelengthof
|3.
Data:|String=IO'LETYI =Xl+R7'(1016=1610is
the lengthofthe string)
Substring=02'R4'(02 is the lengthofthe
substring)|
|---|---|---|---|---|
|||the substring)|Result:|A contains 0, since the substring'R4'doesnot|
|2.|Result:
Data:
Result:|A contains1016(1610),theindexatwhichthe
substring'MILES'starts.
String=IB'SALESFIGURESFORJUNE
1981'(IBI6 =2710isthe lengthofthe string)
Substring =04'JUNE'(04 isthelengthofthe
substring)
A contains1316(1910),theindexatwhichthe
substring'JUNE'starts.|4.
Data:
Result:|appearin the stringLETYI =Xl+R7.
String=07'RESTORE'(07 is the lengthof
the string)
Substring=03'RES'(03 is the lengthofthe
substring)
AcontainsI,theindexatwhich the substring
'RES'starts.AnindexofI indicatesthat
the substring could beanabbreviationof
the string. Interactive programs, suchas
BASIC intepretersandword processors,
oftenusesuchabbreviationstosaveon
typingandstorage.|

|**Title**
**Name:**|**Findthepositionofa substringina string**
P~S|
|---|---|
|**Purpose:**|**Searchforthefirstoccurrenceofa substring**
**withina stringandreturnitsstartingindex.**
**Ifthesubstringisnotfounda 0isreturned.**|
|**Entry:**|**RegisterpairHL= Baseaddressofstring**
**RegisterpairDE= Baseaddressofsubstring**|
||**Astringisa maximumof255byteslongplus**
**alengthbytewhichprecedesit.**|
|**Exit:**|**Ifthesubstringisfoundthen**
**RegisterA = itsstartingindex**
**else**
**RegisterA = 0 **|
|**Registersused:**|**AF,BC,DE,HL**|
|**Time:**|**Sincethealgorithmissodata-dependent,**|

---

<!-- page:312 -->
8e FIND THE POSITION OF A SUBSTRING (POS) **299** 

a simple formula is impossible, but the following statements are true. and a worst case is given. 154 cycles overhead Each match of 1 character takes 56 cycles A mismatch takes 148 cycles Worst case timing will be when the string and substring always match except for the last character of the substring. such as string = ~AAAAAAAAAB~ substring = ~AAB' Size: Program 69 bytes Data 7 bytes 

POS: 

,SET UP TEMPORARIES ,EXIT IF STRING OR SUBSTRING HAS ZERO LENGTH LD (STRING).HL ,SAVE STRING ADDRESS EX DE,HL LD A, (HU ,TEST LENGTH OF SUBSTRING OR A JR Z,NOTFND ,EXIT IF LENGTH OF SUBSTRING = 0 INC HL ,MOVE PAST LENGTH BYTE OF SUBSTRING LD (SUBSTG),HL ,SAVE SUBSTRING ADDRESS LD (SUBLEN),A LD C,A ,C = SUBSTRING LENGTH LD A, <DE) ;TEST LENGTH OF STRING OR A JR Z.NOTFND ,EXIT IF LENGTH OF STRING = 0 

,NUMBER OF SEARCHES = STRING LENGTH - SUBSTRING LENGTH , + 1. AFTER THAT. NO USE SEARCHING SINCE THERE AREN'T , ENOUGH CHARACTERS LEFT TO HOLD SUBSTRING 

, ,IF SUBSTRING IS LONGER THAN STRING, EXIT IMMEDIATELY AND , INDICATE SUBSTRING NOT FOUND SUB C ,A = STRING LENGTH - SUBSTRING LENGTH JR C.NOTFND ,EXIT IF STRING SHORTER THAN SUBSTRING INC A ,COUNT = DIFFERENCE IN LENGTHS + 1 LD B,A SUB A ,INITIAL STARTING INDEX = 0 LD (INDEX),A 

SLP1: 

,SEARCH UNTIL REMAINING STRING SHORTER THAN SUBSTRING LD HL,INDEX ,INCREMENT STARTING INDEX INC (HU LD HL.SUBLEN ,C = LENGTH OF SUBSTRING LD C, (HU

---

<!-- page:313 -->
###### **300** STRING MANIPULATION 

||LD
INC
LD
LD|HL,(STRING)
HL
(STRING),HL
DE,(SUBSTG)|;INCREMENTTONEXTBYTEOFSTRING
;HL=NEXTADDRESSINSTRING
;DE=STARTINGADDRESSOFSUBSTRING
;C=CURRENTVALUEOFCOUNT|
|---|---|---|---|
|CMPLP:|;TRYTO
;MATCH
;ONEA|MATCHSUBSTRI
INVOLVESCOMPA
TATIME
|NGSTARTINGATINDEX
RINGCORRESPONDINGCHARACTERS
|
||LD
CP
JR
DEC|A,(DE)
(HU
NZ,SLP2
C|;GETACHARACTEROFSUBSTRING
;COMPARETOCHARACTEROFSTRING
;,JUMPIFNOTSAME|
||
,JR
INC
INC
...IR|
Z,FOUND
HL
DE
CMPLP|;,JUMPIFSUBSTRINGFOUND
;PROCEEDTONEXTCHARACTERS|
||;ARRIVE|HEREIFMATCH|FAILS,SUBSTRINGNOTYETFOUND|
|SLP2:|DJNZ
...IR|SLPl
NOTFND|;TRYNEXTHIGHERINDEXIF
;ENOUGHSTRINGLEFT
;ELSEEXITNOTFOUND|
|FOUND:|;FOUND|SUBSTRING,RET|URNITSSTARTINGINDEX|
||LD
RET|A,<INDEX)|;SUBSTRINGFOUND,A
STARTINGINDEX|
|NOTFND:|;COULD|NOTFINDSUBST|RING,RETURN0ASINDEX|
||SUB
RET|A|;SUBSTRINGNOTFOUND,A
o|
||;OATA|||
|STRING:
SUBSTG:
SLEN:
SUBLEN:
INDEX:|DS
OS
OS
DS
DS|2
2
1
1
1|;BASEADDRESSOFSTRING
;BASEADDRESSOFSUBSTRING
;LENGTHOFSTRING
;LENGTHOFSUBSTRING
;CURRENTINDEXINTOSTRING|
||SAMPLE|EXECUTION:||
|se8C:|LD
LD
CALL|HL,STG
OE,SSTG
POS|;HL=BASEADDRESSOFSTRING
;DE=BASEADDRESSOFSUBSTRING
;FIND POSITIONOFSUBSTRING
;SEARCHING"AAAAAAAAAB"FOR"AAB"
;RESULTSINREGISTERA=8|

---

<!-- page:314 -->
8C FIND THE POSITION OF A SUBSTRING (POS) **301** 

||JR|SCSC|~LOOPFORANOTHERTEST||
|---|---|---|---|---|
||~TEST|DATA,CHANGEFOR|OTHERVALUES||
|STG:|DB|OAH|;LENGTHOFSTRING||
||DB|"AAAAAAAAAB|";32|BYTEMAXLENGTH|
|SSTG:|DB|3H|
;LENGTHOFSUBSTRING||
||DB|"'AAB|...
~32|BYTEMAXLENGTH|

###### END

---

<!-- page:315 -->
8D 

###### Copy a **Substring from a String** (COPY) 

Copies a substring from a string, given a starting index and the number of bytes to copy. The strings are a maximum of 255 bytes long, and the actual characters are preceded by a byte containing the length. If the starting index of the substring is 0 (that is, the substring would start in the length byte) or is beyond the end of the string, the substring is given a length of 0 and the Carry flag is set to 1. If the substring would exceed its maximum length or would extend beyond the end of the string, then only the maximum number or the available number of characters (up to the end of the string) is placed in the substring, and the Carry flag is set to 1. If the substring can be formed as specified, the Carry flag is cleared. 

_Procedure:_ The program exits immediately if the number of bytes to copy, the maximum length of the substring, or the starting index is O. It also exits immediately if the starting index exceeds the length of the string. If none of these conditions holds, the program checks if the number of bytes to copy exceeds either the maximum length of the substring or the number of characters available in the string. If either is exceeded, the program reduces the number of bytes to copy appropriately. It then copies the proper number of bytes from the string to the substring. The program clears the Carry flag if the substring can be formed as specified and sets the Carry flag if it cannot. 

###### **Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 21 * NUMBER OF BYTES COPIED plus 237 cycles overhead. NUMBER OF BYTES COPIED is the number specified if no problems occur, or the number available, or the maximum length of the substring if copying would extend beyond either the string or the substring. If, for example, NUMBER OF BYTES COPIED = 1210 (OC I6), the execution time is 

21 * 12 + 237 = 252 + 237 = 489 cycles 

###### **Program Size:** 73 bytes 

**Data Memory Required:** Two bytes anywhere in RAM for the maximum length of the substring (address MAXLEN) and an error flag (address CPYERR) 

###### Special Cases:
1. Ifthe number of bytes to copy is 0, the program assigns the substring a length of 0 and clears the Carry flag, indicating no errors. 

2. If the maximum length of the substring is 0, the program assigns the substring a length of 0 and sets the Carry flag to I, indicating an error. 

3. If the starting index of the substring is 0, the program assigns the substring a length of 0 and sets the Carry flag to I, indicating an error. 

4. If the source string does not even reach the specified starting index, the program assigns the substring a length of 0 and sets the Carry flag to I, indicating an error. 

5. If the substring would extend beyond the end of the source string, the program places all the available characters in the substring and sets the Carry flag to I, indicating an error. The available characters are the ones from the starting index to the end of the string. 

6. If the substring would exceed its specified maximum length, the program places only the specified maximum number of characters in the substring. It sets the Carry flag to I, indicating an error. 

###### Entry Conditions
Base address of substring in DE Base address of string in **HL** Number of bytes to copy in B 

Starting index to copy from in C Maximum length of substring in A 

###### 302

---

<!-- page:316 -->
8D COPY A SUBSTRING FROM A STRING (COPY) **303** 

###### Exit Conditions
Substring contains characters copied from string. If the starting index is 0, the maximum length of the su bstring is 0, or the starting index is beyond the length of the string, the substring will have a length of ° and the Carry flag will be set to 1. If 

the substring would extend beyond the end of the string or would exceed its specified maximum length, only the available characters from the string (up to the maximum length of the substring) are copied into the substring; the Carry flag is set in this case also. If no problems occur in forming the substring, the Carry flag is cleared. 

###### Examples
- I. Data: String= IO'LET YI = R7 + X4' (10'6 = 1610 is the length of the string) 

- Maximum length of substring = 2 Number of bytes to copy = 2 Starting index = 5 

   - Result: Substring = 02'Y I' (2 is the length of the substring) 

   - Two bytes from the string were copied, starting at character #5 (that is, characters 5 and 6) 

         3. Data: String = 16'9414 HEGENBERGER DRIVE' (16'6 = 2210 is the length of the string) 

         Maximum length of substring = 10'6 = 16 10 Number of bytes to copy = 11'6 = 1710 Starting index = 6 

            - Result: Substring = IO'HEGENBERGER DRIV' (10'6 = 16 10 is the length of the substring) 

            - Carry= I, since the number of bytes to copy exceeded the maximum length of the substring. 

      - Carry = 0, since no problems occurred in forming the substring. 

2. Data: String = OE'8657 POWELL ST' (OE'6 = 1410 is the length of the string) 

Maximum length of substring = 10'6 = 1610 Number of bytes to copy = OD'6 = 1310 Starting index = 6 

   - Result: Substring = 09'POWELL ST' (09 is the length of the substring) 

      - Carry = I, since there were not enough characters available in the string to provide the specified number of bytes to copy. 

<!-- Start of picture text -->
Tit  le  Copy a  substring  from  a  string
Name:  COpy
<!-- End of picture text -->

---

<!-- page:317 -->
###### **304** STRING MANIPULATION 

|Purpose:|Copy asubstringfromastringgivenastarting
indexandthenumberofbytes||
|---|---|---|
|Entry:|RegisterpairHL=Addressofsourcestring
RegisterpairDE=Addressofdestinationstring
RegisterA=Maximumlengthofdestination
string
RegisterB=Numberofbytestocopy
RegisterC
Startingindexintosourcestring
Indexof1isfirstcharacterof
string|~
~|
||Astringisa maximumof255byteslongplus
alengthbytewhichprecedesit.||
|Exit:|Destinationstring:=Thesubstringfromthe||
||string.
||
||ifnoerrorsthen
||
||CARRY:=0
||
||else
||
||begin||
||
thefollowingconditionscausean||
||
errorandtheCARRYflag=1.
if(index=0)or(maxlen=0)or
(index>length(source»then
thedestinationstringwillhaveazero
length.
  
||
||if(index+count-
1)>length(source)
then
END~
thedestinationstringbecomeseverything
fromindextotheendofsourcestring.||
|Registersused:|AF.BC.DE.HL||
|Time:|Approximately(21*count)cyclesplus237
cyclesoverhead.||
|Size:|Program73bytes
 
||
||Data
2bytes||

|COPY:|~SAVE
LD|MAXIMUMLENGTHO
(MAXLEN).A|FDESTINATIONSTRING
,SAVEMAXIMUMLENGTH|
|---|---|---|---|
||~INITI
SUB|ALIZELENGTH
A
OF|DESTINATIONSTRINGANDERRORFLAG|
||LD
|(DE).A
|~LENGTHOFDESTINATIONSTRING=
  
ZERO|
||LD|(CPYERR).A|~ASSUMENOERRORS|
||,IFNU
OR|MBEROFBYTESTO
B|COPYISO.EXITWITHNOERRORS
,TESTNUMBEROFBYTESTOCOPY|

---

<!-- page:318 -->
8D COpy A SUBSTRING FROM A STRING (COPY) **305** 

RET Z ;EXIT WITH NO ERRORS ; CARRY = 0 ;IF MAXIMUM LENGTH IS 0, TAKE ERROR EXIT LD A, (MAXLEN) ;TEST MAXIMUM LENGTH OR A ~R Z,EREXIT ;ERROR EXIT IF MAX LENGTH IS 0 ;IF STARTING INDEX IS ZERO, TAKE ERROR EXIT LD A,C ;TEST STARTING INDEX OR A ~R Z,EREXIT ;ERROR EXIT IF INDEX IS 0 ;IF STARTING INDEX IS GREATER THAN LENGTH OF SOURCE ; STRING, TAKE ERROR EXIT LD A, (HL) ;GET LENGTH OF SOURCE STRING CP C ;COMPARE TO STARTING INDEX RET C ;ERROR EXIT IF LENGTH LESS THAN INDEX ; CARRY = 1 

RECALC: 

###### CNTlOK: 

;CHECK IF COPY AREA FITS IN SOURCE STRING ; OTHERWISE, COPY ONLY TO END OF STRING ;COPY AREA FITS IF STARTING INDEX + NUMBER OF ; CHARACTERS TO COPY - 1 IS LESS THAN OR EQUAL TO ; LENGTH OF SOURCE STRING ;NOTE THAT STRINGS ARE NEVER MORE THAN 255 BYTES LONG LD A,C ;FORM STARTING INDEX + COpy LENGTH ADD A,B ~R C,RECALC ;~UMP IF SUM> 255 DEC A CP (HU ~R C,CNT10K ;~UMP IF MORE THAN ENOUGH TO COPY ~R Z,CNT10K ;~UMP IF EXACTLY ENOUGH ;CALLER ASKED FOR TOO MANY CHARACTERS. RETURN EVERYTHING ; BETWEEN INDEX AND END OF SOURCE STRING. ; SET COUNT := LENGTH(SOURCE) - INDEX + 1; LD A,OFFH ; INDICATE TRUNCATION OF COUNT LD (CPYERR),A LD A, (HU ;COUNT = LENGTH - INDEX + 1 SUB C INC A LD B,A ;CHANGE NUMBER OF BYTES ;CHECK IF COUNT LESS THAN OR EQUAL TO MAXIMUM LENGTH OF DESTINATION STRING. IF NOT, SET COUNT TO MAXIMUM LENGTH IF COUNT > MAXLEN THEN COUNT := MAXLEN LD A, (MAXLEN) ;IS MAX LENGTH LARGE ENOUGH? CP B ~R NC,CNT20K ; ~UMP IF IT IS LD B,A ;ELSE LIMIT COPY TO MAXLEN LD A,OFFH ; INDICATE STRING OVERFLOW

---

<!-- page:319 -->
###### **306** STRING MANIPULATION 

LD (CPYERR),A 

~MOVE SUBSTRING TO DESTINATION STRING 

|CNT20K:||||
|---|---|---|---|
||LD
|A,B
|~TESTNUMBEROFBYTESTOCOPY|
||OR|A||
||
.JR
LD
|
Z,EREXIT
B,O
|~ERROREXITIFNOBYTESTO<sup>COpy</sup>
~STARTCOPYINGATSTARTINGINDEX|
||ADD|HL,BC||
||LD
LD
INC
LDIR|
(DE), A
C,A
DE|~SETLENGTHOFDESTINATIONSTRING
~RESTORENUMBEROFBYTES
~MOVEDESTINATIONADDRESSPAST
~LENGTHBYTE
~COPYSUBSTRING|
||~CHECK
LD|FORCOPYERROR
A,(CPYERR)|~TESTFORERRORS|
|OKEXIT:|OR
RET|A
Z|~RETURNWITHC=o IFNOERRORS|
|EREXIT:|~ERROR
SCF
RET|EXIT|~SETCARRYTOINDICATEANERROR|
|MAXLEN:
CPYERR:|~DATA 
DS
DS|SECTION
1
1|~MAXIMUMLENGTHOFDESTINATIONSTRING
~COPYERRORFLAG|
||SAMPLE|EXECUTION:||
|sceD:||||
||LD|HL,SSTG|~SOURCESTRING|
||LD|
DE,DSTG
|;DESTINATIONSTRING|
||LD|A,(IDX)||
||LD
|C,A
|~STARTINGINDEXFORCOPYING|
||LD|A,(CNT>||
||
LD
|
B,A
|,NUMBEROFBYTESTOCOPY
|
||LD|A,(MXLEN)|~MAXIMUMLENGTHOFSUBSTRING|
||
CALL|
COPY|
~COPYSUBSTRING
~COPYING3CHARACTERSSTARTINGAT
~INDEX4FROM'12.345E+l0'GIVES'345'|
||.JR|sceD|;LOOPFORMORETESTING|
||~DATA|SECTION||
|IDX:|DB|4|;STARTINGINDEXFORCOPYING|
|CNT:|DB|3|
;NUMBEROFCHARACTERSTOCOPY|

---

<!-- page:320 -->
||||8DCOpy ASUBSTRINGFROMASTRING(COPY)**307**|
|---|---|---|---|
|MXLEN:
SSTG:
DSTG:|DB
DB
DB
DB
DB|20H
OAH
"12.345E+l0
o|;MAXIMUMLENGTHOFDESTINATIONSTRING
;LENGTHOFSTRING
";32BYTEMAXLENGTH
;LENGTHOFSUBSTRING
.'; 32BYTEMAXLENGTH|
||END|||

---

<!-- page:321 -->
8E 

###### (DELETE) 

###### Delete a Substring from a String
Deletes a substring from a string, given a starting index and a length. The string is a maximum of 255 bytes long, and the actual characters are preceded by a byte containing the length. The Carry flag is cleared if the deletion can be performed as specified. The Carry flag is set if the starting index is 0 or beyond the length of the string; the string is left unchanged in either case. If the deletion extends beyond the end of the string, the Carry flag is set to I and only the characters from the starting index to the end of the string are deleted. 

_Procedure:_ The program exits immediately if either the starting index or the number of bytes 

to delete is O. It also exits if the starting index is beyond the length of the string. If none of these conditions holds, the program checks to see if the string extends beyond the area to be deleted. If it does not, the program simply truncates the string by setting the new length to the starting index minus 1. If it does, the program compacts the resulting string by moving the bytes above the deleted area down. The program then determines the new string's length and exits with the Carry cleared if the specified number of bytes were deleted or with the Carry set to 1 if any errors occurred. 

###### **Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 21 * NUMBER OF BYTES MOVED DOWN + 224 cycles, where NUMBER OF BYTES MOVED DOWN is zero if the string can be truncated and is STRING LENGTH - STARTING INDEX - NUMBER OF BYTES TO DELETE + I if the string must be compacted. That is, it takes extra time when the deletion creates a "hole"in the string that must be filled by compaction. _Examples_ 

1. STRING LENGTH = 2016 (3210) STARTING INDEX = 19 16 (25 10) NUMBER OF BYTES TO DELETE = 08 

Since there are exactly eight bytes left in the string starting at index 19 16, all the routine must do is truncate (that is, cut off the end of the string). This takes 21 * 0 + 224 = 224 cycles 

2. STRING LENGTH = 40 16 (6410) STARTING INDEX = 19 16 (25 10) NUMBER OF BYTES TO DELETE = 08 

Since there are 20 16 (3210) bytes above the truncated area, the routine must move them down eight positions to fill the "hole." Thus NUMBER OF BYTES MOVED DOWN = 3210 and the execution time is 

21 * 32 + 224 = 672 + 224 = 896 cycles 

**Program Size:** 58 bytes 

**Data Memory Required:** One byte anywhere in RAM for an error flag (address DELERR) 

**SpeCial Cases:** 

1. If the number of bytes to delete is 0, the program exits with the Carry flag cleared (no errors) and the string unchanged. 

2. If the string does not even extend to the specified starting index, the program exits with the Carry flag set to I (indicating an error) and the string unchanged. 

3. If the number of bytes to delete exceeds the number available, the program deletes all bytes from the starting index to the end of the string and exits with the Carry flag set to I (indicating an error). 

###### Entry Conditions
###### Exit Conditions
Base address of string in **HL** Number of bytes to delete in B Starting index to delete from in C 

Substring deleted from string. If no errors occur, the Carry flag is cleared. If the starting index is 0 or beyond the length of the string, the Carry flag 

###### 308

---

<!-- page:322 -->
8E DELETE A SUBSTRING FROM A STRING (DELETE) **309** 

is set and the string is unchanged. If the number of bytes to delete would go beyond the end ofthe string, the Carry flag is set and the characters from the starting index to the end of the string are deleted. 

###### Examples
- I. Data: String = 26'SALES FOR MARCH AND APRIL OF THIS YEAR' (26 16 = 3810 is the length of the string) 

- Number of bytes to delete = OA 16 = 1010 Starting index to delete from = 1016 = 1610 

   - Result: String= I C 'SALES FOR MARCH OF THIS YEAR' (IC I6 = 28 10 is the length of the string with ten bytes deleted starting with the 16th character-the deleted material is 'AND APRIL') 

   - Carry= 0, since no problems occurred in the deletion. 

2. Data: String = 28'THE PRICE IS $3.00 ($2.00 BEFORE JUNE I)' (28 16 = 40 10 is the length of the string) 

Number of bytes to delete = 30 16 = 48 10 Starting index to delete from = 13 16 = 19 10 

   - Result: String = 12'THE PRICE IS $3.00' (12 16 = 18 10 is the length of the string with all remaining bytes deleted) 

      - Carry = I, since there were not as many bytes left in the string as were supposed to be deleted. 

<!-- Start of picture text -->
Title:  Delete  a  substring  from  a  string
Name:  Delete
Purpose:  Delete  a  substring  from  a  string  given  a
starting  index  and  a  length
Entry:  Register  pair  HL  = Base  address  of  string
Register  B  =  Number  of  bytes  to  delete
Register  C  =  Starting  index  into  the  string.
An  index  of  1  is  the  first  character
A  string  is  a maximum  of  255  bytes  long  plus
a  length  byte  which  precedes  it.
Exit :  Substring  deleted.
if  no  errors  then
CARRY  :=  0
else
<!-- End of picture text -->

---

<!-- page:323 -->
###### **310** STRING MANIPULATION 

begin the following conditions cause an error with .CARRY = 1. if (index = 0) or (index> length(string» then do not change string if count is too large then delete only the characters from index to end of string Registers used: AF,BC,DE,HL Time: Approximately 21 * (LENGTH(STRG)-INDEX-COUNT+l) plus 224 cycles overhead Size: Program 58 bytes Data 1 bytes 

###### DELETE: 

,INITIALIZE ERROR INDICATOR (DELERR) TO 0 

SUB A LD (DELERR),A ,ASSUME NO ERRORS ,CHECK IF COUNT AND INDEX ARE BOTH NON-ZERO OR B ,TEST NUMBER OF BYTES TO DELETE RET Z ,RETURN WITH CARRY = 0 (NO ERRORS) IF , 0 BYTES TO DELETE LD A,C ,TEST STARTING INDEX OR A SCF ,CARRY = 1 RET Z ,ERROR EXIT (CARRY = 1) IF , STARTING INDEX = 0 ,CHECK IF STARTING INDEX WITHIN STRING , ERROR EXIT IF NOT LD A, (HU ,GET LENGTH CP C ;IS INDEX WITHIN STRING? RET C JNO, TAKE ERROR EXIT ;BE SURE ENOUGH CHARACTERS ARE AVAILABLE ; IF NOT, DELETE ONLY TO END OF STRING ; IF INDEX + NUMBER OF CHARACTERS - 1 > LENGTH(STRING) THEN J NUMBER OF CHARACTERS := LENGTH(STRING) - INDEX + 1 LD ArC ,GET INDEX ADD A,B JADD NUMBER OF CHARACTERS TO DELETE JR C,TRUNC ,TRUNCATE IF SUM> 255 LD E,A ,SAVE SUM AS STARTING INDEX FOR MOVE DEC A CP (HU ,COMPARE TO LENGTH JR C,CNTOK ,JUMP IF ENOUGH CHARACTERS AVAILABLE JR Z,TRUNC ,TRUNCATE BUT NO ERRORS (EXACTLY ENOUGH ; CHARACTERS) LD A,OFFH ,INDICATE ERROR - NOT ENOUGH CHARACTERS LD (DELERR),A , AVAILABLE FOR DELETION

---

<!-- page:324 -->
BE DELETE A SUBSTRING FROM A STRING (DELETE) **311** 

;TRUNCATE STRING - NO COMPACTING NECESSARY ; STRING LENGTH = INDEX - 1 

TRUNC: 

LD A,C ;STRING LENGTH = INDEX - 1 DEC A LD (HU,A LD A, <DELERR) RRA ;CARRY = 0 IF NO ERRORS RET ;EXIT ;DELETE SUBSTRING BY COMPACTING ; MOVE ALL CHARACTERS ABOVE DELETED AREA DOWN ;NEW LENGTH = OLD LENGTH - NUMBER OF BYTES TO DELETE CNTOK: LD A, (HU LD D,A ;SAVE OLD LENGTH SUB B ;SET NEW LENGTH LD (HU,A ;CALCULATE NUMBER OF CHARACTERS TO MOVE ; NUMBER = STRING LENGTH - (INDEX + NUMBER OF BYTES) + 1 LD A,D ;OET OLD LENGTH SUB E ;SUBTRACT INDEX + NUMBER OF BYTES INC A ;A = NUMBER OF CHARACTERS TO MOVE ;CALCULATE SOURCE AND DESTINATION ADDRESSES FOR MOVE ;SOURCE = BASE + INDEX + NUMBER OF BYTES TO DELETE ;DESTINATION = BASE + INDEX PUSH HL ;SAVE STRING ADDRESS LD B,O ;DESTINATION = BASE + INDEX ADD HL,BC EX (SP),HL ; SOURCE = BASE + INDEX + NUMBER LD D,O OF BYTES TO DELETE ADD HL,DE ;HL = SOURCE (ABOVE DELETED AREA) POP DE ;DE = DESTINATION LD C,A ;BC = NUMBER OF CHARACTERS TO MOVE LDIR ;COMPACT STRING BY MOVING DOWN ; GOOD EXIT OKEXIT: OR A ;CLEAR CARRY, NO ERRORS RET ; DATA DELERR: DS 1 ;DELETE ERROR FLAG SAMPLE EXECUTION: 

CNTOK: 

OKEXIT: 

seSE: LD HL,SSTG ;HL = BASE ADDRESS OF STRING

---

<!-- page:325 -->
**312** STRING MANIPULATION 

LD A,(IDX) LD C,A ,C = STARTING INDEX FOR DELETION LD A, (CNT> LD B,A ,B = NUMBER OF CHARACTERS TO DELETE CALL DELETE ,DELETE CHARACTERS ,DELETING 4 CHARACTERS STARTING AT INDEX 1 , FROM ".JOE HANDOVER" LEAVES "HANDOVER" JR SCSE ,LOOP FOR ANOTHER TEST ,DATA SECTION IDX: DB 1 ,STARTING INDEX FOR DELETION CNT: DB 4 ,NUMBER OF CHARACTERS TO DELETE SSTGI DB 12 ,LENGTH OF STRING DB '.JOE HANDOVER' 

END

---

<!-- page:326 -->
8F 

###### (INSERT) 

###### Insert a Substring into a String
Inserts a substring into a string, given a starting index. The string and substring are both a maximum of 255 bytes long, and the actual characters are preceded by a byte containing the length. The Carry flag is cleared if the insertion can be accomplished with no problems. The Carry flag is set if the starting index is ° or beyond the length of the string. **In** the second case, the substring is concatenated to the end of the string. The Carry flag is also set if the string with the insertion will exceed a specified maximum length. **In** that case, the program inserts only enough of the substring to give the string its maximum length. 

_Procedure:_ The program exits immediately if the starting index or the length of the substring is 0. If neither is 0, the program checks to see if the insertion will produce a string longer than 

the specified maximum length. If this is the case, the program truncates the substring. The program then checks to see if the starting index is within the string. If it is not, the program simply concatenates the substring by moving it to the memory locations immediately after the end of the string. If the starting index is within the string, the program must first make room for the insertion by moving the remaining characters up in memory. This move must start at the highest address to avoid writing over any data. Finally, the program can move the substring into the open area. The program then determines the new string length and exits with the Carry flag set appropriately (to ° if no problems occurred and to 1 if the starting index was 0, if the substring had to be truncated, or if the starting index was beyond the length of the string). 

###### **Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 21 * NUMBER OF BYTES MOVED + 21 * NUMBER OF BYTES INSERTED + 290. NUMBER OF BYTES MOVED is the number of bytes that must be moved to create space for the insertion. If the starting index is beyond the end of the string, NUMBER OF BYTES MOVED is 0 since the substring is simply concatenated to the string. Otherwise, it is STRING LENGTH - STARTING INDEX + I, since the bytes at or above the starting index must be moved. NUMBER OF BYTES INSERTED is the length of the substring if no truncation occurs. It is the maximum length of the string minus its current length if inserting the substring produces a string longer than the maximum. 

_Examples_ 

1. STRING LENGTH = 20'6 (3210) STARTING INDEX = 19'6 (25 10) MAXIMUM LENGTH = 30'6 (48 10) SUBSTRING LENGTH = 06 

We want to insert a substring six bytes long, starting at the 25th character. Since eight bytes must be 

moved up (NUMBER OF BYTES MOVED = 3225 + I) and six bytes must be inserted, the execution time is approximately 

21 * 8+ 21 * 6+ 290= 168+ 126+ 290= 584 cycles 

2. STRING LENGTH = 20'6 (32 10) STARTING INDEX = 19'6 (25 10) MAXIMUM LENGTH = 24'6 (36 10) SUBSTRING LENGTH = 06 

Unlike Example I, here we can insert only four bytes of the substring without exceeding the maximum length of the string. Thus, NUMBER OF BYTES MOVED= 8 and NUMBER OF BYTES INSERTED = 4. The execution time is approximately 21 * 8+ 21 * 4+ 290= 168+ 84+ 290= 542 cycles 

**Program Size:** 90 bytes 

**Data Memory Required:** One byte anywhere in RAM for an error flag (address INS ERR). 

###### Special Cases:
I. If the length ofthe substring (the insertion) is 0, the program exits with the Carry flag cleared (no errors) and the string unchanged. 

**313**

---

<!-- page:327 -->
**314** STRING MANIPULATION 

2. If the starting index for the insertion is 0 (that is, the insertion would start in the length byte), the program exits with the Carry flag set to I (indicating an error) and the string unchanged. 

3. If the string with the substring inserted exceeds the specified maximum length, the program inserts only enough characters to reach the maximum length. The Carry flag is set to I to indicate that the insertion has been truncated. 

4. If the starting index of the insertion is beyond the end of the string, the program concatenates the insertion at the end of the string and indicates an error by setting the Carry flag to I. 

5. If the original length of the string exceeds its specified maximum length, the program exits with the Carry flag set to 1 (indicating an error) and the string unchanged. 

###### Entry Conditions
###### Exit Conditions
Base address of substring in DE Base address of string in **HL** Maximum length of string in B Starting index at which to insert the substring in C 

Substring inserted into string. If no errors occur, the Carry flag is cleared. If the starting index or the length of the substring is 0, the Carry flag is set and the string is not changed. If the starting index is beyond the length of the string, the Carry flag is set and the substring is concatenated to the end of the string. If the string with the substring inserted would exceed the specified maximum length, the Carry flag is set and only those characters from the substring which bring the string to maximum length are inserted. 

###### Examples
|I.
Data:|String = OA'JOHNSMITH'(OA'6 =1010is
the lengthofthe string)
Substring =08'WILLIAM'(08isthe length
of the substring)
Maximum lengthofstring = 14'6 =2010
Starting index = 06|2.
Data:|String = OA'JOHNSMITH'(OA'6 =1010is
the lengthofthe string)
Substring =OC'ROCKEFELLER'(OC'6 =
1210isthe lengthofthe substring)
Maximumlengthofstring = 14'6 =2010
Starting index = 06|
|---|---|---|---|
|Result:|String =12'JOHNWILLIAMSMITH'
(12'6 =1810isthe lengthofthe string
with the substring inserted)
Carry = 0, since no problems occurred in the
insertion.|Result:|String=14'JOHNROCKEFELLESMITH'
(14'6 = 2010isthe lengthofthestring with
asmuchofthesubstring inserted as the
maximum length would allow)
Carry= I, since someofthesubstring could
not be inserted without exceeding the maximumlengthofthe string.|

---

<!-- page:328 -->
SF INSERT A SUBSTRING INTO A STRING (INSERT) **315** 

|TitIe:
Name:|Insertasubstringintoastring
Insert|
|---|---|
|Purpose:|Insertasubstringintoastringgivena
startingindex|
|Entry:|RegisterpairHL
RegisterpairDE
Addressofstring
Addressofsubstringto
RegisterB
RegisterC
insert
Maximumlength
=Startingindex
sl.Jbstring
ofstring
toinsertthe|
||Astringisamaximumof255byteslongplus
alengthbytewhichprecedesit.|
|Exit:|Substringinsertedintostring.
ifnoerrorsthen
CARRY=0
else
begin
thefollowingconditionscausethe
CARRYflagtobeset.
ifindex=0then
donotinsertthesubstring
iflength(strg)>maximumlengththen
donotinsertthesubstring
ifindex>length(strg)then
concatenatesubstgontotheendofthe
sourcestring
iflength(strg)+length(substring)>maxlen
theninsertonlyenoughofthesubstring
toreachmaximumlength
end;|
|Registersused:|AF,BC,DE,HL|
|Time:|Approxi'mately
21*(LENGTH(STRG) -
INDEX+1)+
21*(LENGTH(SUBSTG»
+
290cyclesoverhead|
|Size:|Program90bytes
Data
1byte|

INSERT: 

###### ;INITIALIZE ERROR FLAG

---

<!-- page:329 -->
**316** STRING MANIPULATION 

||SUB|A
  
;ERRORFLAG
o(NOERRORS,J|
|---|---|---|
||LD
;GET 
; IF|<INSERR),A
SUBSTRINGANDSTRINGLENGTHS
LENGTH(SUBSTG)=0THENEXITBUTNOERROR|
||LD
OR|A,<DE)
;TESTLENGTHOFSUBSTRING
A|
||
RET|
Z
;EXITIFSUBSTRINGEMPTY
;CARRY=0(NOERRORS)|
||;IFS|TARTINGINDEXISZERO,TAKEERROREXIT|
|IDXO:|||
||LD
|A.C
 
;TESTSTARTINGINDEX|
||OR|A|
||SCF|;ASSUMEANERROR|
||RET|Z
;RETURNWITHERRORIFINDEX
o|
||;CHEC
;IF
;TRU
;INSE
;EXC
|KWHETHERINSERTIONWILLMAKESTRINGTOOLONG
ITWILL.TRUNCATESUBSTRINGANDSET
NCATIONFLAG.
RTIONTOOLONGIFSTRINGLENGTH+SUBSTRINGLENGTH
EEDSMAXIMUMLENGTH.
REMEMBER.STRINGSCANNOTBE
|
||;MOR|ETHAN255BYTESLONG|
|CHKLEN:|||
||LD
|A.(DE)
;TOTAL=STRING+SUBSTRING|
||ADD|A.(HU|
||•..IR|
C.TRUNC
;TRUNCATESUBSTRINGIFNEWLENGTH>255|
||CP|B
 
;COMPARETOMAXIMUMLENGTHOFSTRING|
||LD|A.(DE)
;A=LENGTHOFSUBSTRING|
||.JR
|C.IDXLEN
;JUMPIFTOTAL<MAXLENGTH
|
||JR|ZIDXLEN
;OREQUAL|
||
;SUBS
;SET
|.
   
TRINGDOESNOTFIT.SOTRUNCATEIT
 ERRORFLAGTOINDICATETRUNCATION
|
||;LEN|GTHTHATFITS=MAXIMUMLENGTH- STRINGLENGTH|
|TRUNC:|||
||LD|A.OFFH
;INDICATESUBSTRINGTRUNCATED|
||LD|<INSERR). A|
||LD
|
A.B
 
;LENGTH=MAX- STRINGLENGTH|
||SUB|(HU|
||RET|C
;RETURNWITHERRORIFSTRINGTOO|
||SCF|
;LONGINITIALLYORALREADYMAX|
||RET|Z
 
;LENGTHSONOROOMFORSUBSTRING|
||;CHEC
|KIFINDEXWITHINSTRING.IFNOT,CONCATENATE
|
||;SUB|STRINGONTOENDOFSTRING|
|IDXLEN:|||
||LD|B.A
;B=LENGTHOFSUBSTRING|
||LD|A(HU
;GETSTRINGLENGTH|
||
CP|. 
C
   
;COMPARETOINDEX|
||
•..IR|
NC.LENOK
  
;JUMPIFSTARTINGINDEXWITHINSTRING|
||;INDE
|
XNOTWITHINSTRING,SOCONCATENATE
|
||;NEW
|LENGTHOFSTRING=OLDLENGTH+SUBSTRINGLENGTH
  
|
||LD|C,A
;SAVECURRENTSTRINGLENGTH|
||ADD|
 
A,B
;ADDLENGTHOFSUBSTRING|

---

<!-- page:330 -->
SF INSERT A SUBSTRING INTO A STRING (INSERT) **317** 

LD (HU,A ;SET NEW LENGTH OF STRING 

;SET ADDRESSES FOR CONCATENATION ; DE = STRING ADDRESS + LENGTH(STRING) + 1 

IDXLl: 

LENOK: 

; HL = SUBSTRING ADDRESS EX DE,HL ;HL SUBSTRING ADDRESS LD A,C ;DE = END OF STRING INC A ADD A,E LD E,A JR NC,IDXLl INC D LD A,OFFH ;INDICATE INSERTION ERROR LD (INSERR), A JR MVESUB ;JUST MOVE, NOTHING TO OPEN UP ;OPEN UP SPACE IN SOURCE STRING FOR SUBSTRING BY MOVING CHARACTERS FROM END OF SOURCE STRING DOWN TO INDEX, UP BY ; SIZE OF SUBSTRING. ; A = LENGTH(STRING) PUSH BC ;SAVE LENGTH OF SUBSTRING PUSH DE ,SAVE ADDRESS OF SUBSTRING ,NEW LENGTH OF STRING = OLD LENGTH + SUBSTRING LENGTH LD E, A ; DE = STRING LENGTH LD D,O ADD A,B LD (HL),A ;STORE NEW LENGTH OF STRING ,CALCULATE NUMBER OF CHARACTERS TO MOVE ; = STRING LENGTH - STARTING INDEX + 1 LD A,E ;GET ORIGINAL LENGTH OF STRING SUB C INC A ;A = NUMBER OF CHARACTERS TO MOVE ;CALCULATE ADDRESS OF LAST CHARACTER IN STRING. THIS IS ; SOURCE ADDRESS = STRING ADDRESS + LENGTH(STRING) ADD HL,DE ;HL POINTS TO LAST CHARACTER IN STRING LD E,L ;DE ALSO LD D,H ;CALCULATE DESTINATION ADDRESS ; = STRING ADDRESS + LENGTH(STRING) + LENGTH OF SUBSTRING ;THIS MOVE MUST START AT HIGHEST ADDRESS AND WORK DOWN ; TO AVOID OVERWRITING PART OF THE STRING LD C,B ;BC = LENGTH OF SUBSTRING LD B,O ADD HL,BC EX DE,HL ;HL = SOURCE ADDRESS ;DE = DESTINATION ADDRESS LD C,A ;BC = NLiMBER OF CHARACTERS TO MOVE

---

<!-- page:331 -->
**318** STRING MANIPULATION 

LDDR ;OPEN UP FOR SUBSTRING ;RESTORE REGISTERS EX DE,HL INC DE ;DE = ADDRESS TO MOVE STRING TO POP HL ;HL = ADDRESS OF SUBSTRING POP BC ;B = LENGTH OF SUBSTRING ;MOVE SUBSTRING INTO OPEN AREA , HL = ADDRESS OF SUBSTRING ; DE = ADDRESS TO MOVE SUBSTRING TO ; C = LENGTH OF SUBSTRING MVESUB: 

INC HL ,INCREMENT PAST LENGTH BYTE OF SUBSTRING LD C,B ;BC = LENGTH OF SUBSTRING TO MOVE LD B,O LDIR ,MOVE SUBSTRING INTO OPEN AREA LD A, (INSERR) ,GET ERROR FLAG RRA ,IF INSERR <> 0 THEN CARRY = 1 , TO INDICATE AN ERROR RET ,DATA SECTION INSERR: OS 1 ;FLAG USED TO INDICATE ERROR 

###### SAMPLE EXECUTION: 

|SC8F:||||
|---|---|---|---|
||LD
LD
LD
|HL,STG
DE,SSTG
A,(IDX)
|,HL=BASEADDRESSOFSTRING
,DE=BASEADDRESSOFSUBSTRING
|
||LD
LD|C,A
A,(MXLE
|,C=STARTINGINDEXFORINSERTION
N)
|
||LD
CALL|B,A
INSERT|,B=MAXIMUMLENGTHOFSTRING
,INSERTSUBSTRING
,RESULTOFINSERTING
~-~INTO
~123456~AT
,INDEX1IS~-123456~|
||JR|SC8F|,LOOPFORANOTHERTEST|
|lOX:
MXLEN:|,DATA
DB
DB|SECTION
1
20H|,STARTINGINDEXFORINSERTION
,MAXIMUMLENGTHOFDESTINATION|
|STG:|DB
DB|06H
"123456|,LENGTHOFSTRING
-';32BYTEMAXLENGTH|
|SSTO:|DB|1|;LENGTHOFSUBSTRING
|
||DB
END|-'-|,;32BYTEMAXLENGTH|

---

<!-- page:332 -->
###### **8-Bit Array Summation** (ASUMS) 

9A 

Adds the elements of an array, producing a 16-bit sum. The array consists of up to 255 bytelength elements. 

_Procedure:_ The program clears the sum initially. It then adds elements one at a time to the less significant byte of the sum, starting at the base address. Whenever an addition produces a carry, the program increments the more significant byte of the sum. 

Registers Used: AF, B, DE, HL 

Execution nme: Approximately 38 cycles per bytelength element plus 49 cycles overhead 

Program Size: 19 bytes 

Data Memory Required: None 

Special Case: An array size of 0 causes an immediate exit with the sum equal to O. 

###### Entry Conditions
###### Exit Conditions
Base address of array in HL Size of array in bytes in B 

Sum in HL 

###### Example
<!-- Start of picture text -->
I.  Data:  Array consists of
F7 16  5A I6
23 16  1616
31 16  CB I6
70  16  El  16
<!-- End of picture text -->

Result: Sum = (HL) = 0307 16 

|Title|8-bitayyaysu.mation|
|---|---|
|Name:|ASUM8|
|Puypose:|Sumtheelementsofanayyay,yieldinga16-blt
yesult.Maximumsizeis255|

**319**

---

<!-- page:333 -->
**320** ARRAY OPERATIONS 

||Enh-y:|
RegisterpairHL=Baseaddressofarray
RegisterB=Sizeofarrayinbytes|
|---|---|---|
||Exit:|RegisterpairHL=Sum|
||Regist|ersused:AF.B.DE.HL|
||Time:|Approximately38cyclesperelementplus
49cyclesoverhead|
||Size:|Program19bytes|
|ASUM8:|;TEST
;EXIT
EX
LD|ARRAYLENGTH
WITHSUM=0
DE.HL
HL.O
IFNOTHINGINARRAY
;SAVEBASEADDRESSOFARRAY
; INITIALIZESUMTO0|
||;CHECK
LD
OR
RET|FORLENGTH
A.B
A
Z
OFZERO
;TESTARRAYLENGTH
;EXITWITHSUM=0IFLENGTH=
0|
|SUMLP:|; INITI
EX
SUB
;ADDB
;INCRE|ALIZEARRAY
DE.HL
A
 
POINTER.SUM
;RESTOREBASEADDRESSOFARRAY
;HIGHBYTEOFSUM=0
;A=LOWBYTEOFSUM=0
;D=HIGHBYTEOFSUM
YTE-LENGTHELEMENTSTOSUMONEATATIME
MENTHIGHBYTEOFSUMWHENEVERACARRYOCCURS|
|
DECCNT:
EXIT:|ADD
JR
INC
INC
D •...INZ|A.(HU
NC.DECCNT
;ADDNEXTBYTE
;JUMPIFNOCARRY
D
;ELSEINCREMENTHIGHBYTEOFSUM
HL
SUMLP|
||LD
LD
RET|L,A
H.D
;HL=SUM|
||SAMPLE|EXECUTION|
|SC9A:|LD
LD|HL,BUF
A,(BUFSZ)
;HL
BASEADDRESSOFBUFFER|

###### EXIT:

---

<!-- page:334 -->
9A S-BIT ARRAY SUMMATION (ASUMS) **321** 

||LD
CALL|
B,A
ASUM8|;B=SIZEOFBUFFERINBYTES
;SUMOFTESTDATAIS07F8HEX,
;HL=07F8H|
|---|---|---|---|
||JR|SC9A||
|;TEST 
|DATA, 
|CHANGEFOROTHER
|VALUES
|
|SIZE
|EQU|010H
|;SIZEOFBUFFERINBYTES
|
|BUFSZ:|DB|SIZE|,SIZEOFBUFFERINBYTES|
|BUF:|DB|OOH|;BUFFER|
||DB
|llH
|;DECIMALELEMENTSARE_0,17,34,51,68_|
||DB
|22H
|_;85,102.119.135,153.170.187.204_
|
||DB
|33H
|,221.238.255|
||DB|44H
||
||DB|55H
||
||DB|66H||
||DB
|77H
||
||DB|88H
||
||DB
|99H
||
||DB|OAAH||
||DB
|OBBH
||
||DB|OCCH||
||DB|ODDH||
||DB|OEEH||
||DB|OFFH|,SUM=07F8_(2040_DECIMAL)|
||END|||

---

<!-- page:335 -->
###### **16-Bit Array Summation** (ASUM16) 

9B 

Adds the elements of an array, producing a 24-bit sum. The array consists of up to 255 wordlength (16-bit) elements. The elements are arranged in the usual Z80 format with the less significant bytes first. 

_Procedure:_ The program clears the sum initially. It then adds elements to the less significant bytes of the sum one at a time, starting at the base address. Whenever an addition produces a carry, the program increments the most significant byte of the sum. 

**Registers Used:** AF, BC, DE, HL 

**Execution nme:** Approximately 68 cycles per 16bit element plus 49 cycles overhead 

**Program Size:** 25 bytes 

**Data Memory Required:** None 

**Special Case:** An array size of 0 causes an immediate exit with the sum equal to O. 

###### Entry Conditions
###### Exit Conditions
Base address of array in HL Size of array in 16-bit words in B 

Most significant byte of sum in E Middle and least significant bytes of sum in HL 

###### Example
<!-- Start of picture text -->
1.  Data:  Array (in 16-bit words) consists of
F7Al 16  5A36 16
239B 16  166C16
310516  CBF5 16
70F2 16  E107 16
<!-- End of picture text -->

Result: Sum= 03DBAl 16 (E) = 03 16 (HL) = DBAl 16 

Title 16-bit array summation Name: ASUM16 

**322**

---

<!-- page:336 -->
98 16-81T ARRAY SUMMATION (ASUM16) **323** 

|Purpose:||Sumtheelementsofanarray.yieldinga24-bit
result.Maximumsizeis25516-bitelements|
|---|---|---|
|Entry:||RegisterpairHL=Baseaddressofarray
RegisterB=Sizeofarrayinwords|
|Exit:||RegisterA
RegisterH
RegisterL
Highbyteofsum
=Middlebyteofsum
Lowbyteofsum|
|Registers|used:|AF,BC,DE,HL|
|Time:||Approximately68cyclesperelementplus
49cyclesoverhead|
|Size:||Program25bytes|

ASUM16: 

###### SUMLP: 

DECCNT: 

EXIT: 

|;TEST
;EXIT|ARRAYLENGTH
WITHSUM=0
 
IFN|OTHINGINARRAY
|
|---|---|---|
|EX
|DE,HL
|;SAVEBASEADDRESSOFARRAY
|
|LD|HL,O|~INITIALIZESUMTO0|
|;CHECK|
FORARRAYLENGTH|OFZERO|
|LD
|A,B|;TESTARRAYLENGTH|
|OR|A||
|RET|Z|;EXITWITHSUM=0IFLENGTH
o|
|; INITI|ALIZEARRAYPOINTE|R,SUM
|
|EX|DE,HL|;BASEADDRESSBACKTOHL
|
|||;LOW,MIDDLEBYTESOFSUM
o|
|LD|C,E|;C=HIGHBYTEOFSUM=0
;D=MIDDLEBYTEOFSUM
;E=LOWBYTEOFSUM|
|;ADDW
;INCRE|ORD-LENGTHELEMENT
MENTHIGHBYTEOF|STOSUMONEATATIME
SUMWHENEVERACARRYOCCURS|
|LD
ADD|A,E
A,(HU
|;ADDLOWBYTESOFELEMENTANDSUM|
|LD|E,A||
|INC|HL
|;ADDHIGHBYTEOFELEMENTTO
|
|LD|A,D
|;MIDDLEBYTEOFSUM|
|ADC
|A,(HL)
||
|LD|D,A||
|,JR|NC,DECCNT|;JUMPIFNOCARRY|
|INC|C|;ELSEINCREMENTHIGHBYTEOFSUM|
|INC|HL||
|DJNZ|SUMLP||
|EX|DE,HL|;HL
MIDDLEANDLOWBYTESOFSUM|

---

<!-- page:337 -->
**324** ARRAY OPERATIONS 

||LD
RET|A,C|;A
HIGHBYTEOFSUM|
|---|---|---|---|
||SAMPLE|EXECUTION||
|SC9B:|LD
LD
LD
CALL|HL,BUF
A,(BUFSZ.l
B,A
ASUM16|;HL=BASEADDRESSOFBUFFER
;B=SIZEOFBUFFERINWORDS
;SUMOFTESTDATAIS31FF8HEX,
; REGISTER PAIRHL=IFF8H
; REGISTER A=3|
||•.JR|SC9B||
|;TEST|DATA,CH|ANGEFOROTHERV|ALUES|
|SIZE|EQU|010H|;SIZEOFBUFFERINWORDS|
|BUFSZ:|
DB|SIZE|;SIZEOFBUFFERINWORDS|
|BUF:|DW|OOOH|; BUFFER|
||DW|111H|;DECIMALELEMENTSARE0,273,546,819,1092|
||DW|222K|;1365,1638,1911,2184,2457,2730,3003,3276
|
||DW|333H|;56797,61166,65535|
||DW|444H||
||DW|555H||
||DW|666H||
||DW|777H||
||DW|888H||
||DW|999H||
||DW|OAAAH||
||OW|OBBSH||
||OW|OCCCH||
||OW|ODDDDH||
||OW|OEEEEH||
||OW|OFFFFH|;SUM
31FF8(204792DECIMAU|
||END|||

---

<!-- page:338 -->
###### **Find Maximum Byte-Length Element** (MAXELM) 

9C 

Finds the maximum element in an array. The array consists of up to 255 unsigned byte-length elements. 

_Procedure:_ The program exits immediatel~7 (setting Carry to 1) if the array has no elements. Otherwise, the program assumes that the element at the base address is the maximum. It then proceeds through the array, comparing the supposed maximum with each element and retaining the larger value and its address. Finally, the program clears Carry to indicate a valid result. 

**Registers Used:** AF, B, DE, HL 

**Execution Time:** Approximately 36 to 58 cycles per element plus 35 cycles overhead. If, on the average, the program must replace the maximum in half of the iterations, the execution time is approximately 94 * ARRAY SIZEj2 + 35 cycles. 

**Program Size:** 19 bytes 

**Data Memory Required:** None **Special Cases:** 

I. An array size of 0 causes an immediate exit with the Carry flag set to I to indicate an invalid result. 

2. If the largest unsigned value occurs more than once, the program returns with the lowest possible address. That is, it returns with the address closest to the base address that contains the maximum value. 

###### Entry Conditions
###### Exit Conditions
Base address of array in **HL** Size of array in bytes in B 

Largest unsigned element in A 

Address of largest unsigned element in **HL** Carry = 0 if result is valid; 1 if size of array is 0 and result is meaningless. 

###### Example
1. Data: Array (in bytes) consists of 

|35,6
A6'6|44'6
59'6|
|---|---|
|D2'6
IB'6|7A'6
CF'6|

Result: The largest unsigned element is element #2 (02'6) (A) = largest element (02'6) (HL) = BASE + 2 (lowest address containing 02,6) Carry flag = 0, indicating that array size is non-zero and the result is valid. 

**325**

---

<!-- page:339 -->
**326** ARRAY OPERATIONS 

|TitIe|Findmaximumbyte-lengthelement|
|---|---|
|Name:|MAXELM|
|Purpose:|Giventhebaseaddressandsizeofanarray.
findthelargestelement|
|Entry:|RegisterpairHL=Baseaddressofarray
RegisterB=Sizeofarrayinbytes|
|Exit:|Ifsizeofarraynotzerothen
Carryflag=0
RegisterA=Largestelement
Re~isterpairHL=Addressofthatelement
ifthereareduplicatevaluesofthelargest
element.registerpairHLhastheaddress
nearesttothebaseaddress
else
Carryflag•1|
|Registersused:|AF.B.DE.HL|
|Time:|Approximately36to58cyclesperelement
plus35cyclesoverhead|
|Size:|Program19bytes|

###### MAXELM: 

,EXIT WITH CARRY SET IF NO ELEMENTS IN ARRAY I-D A.B ,TEST ARRAY SIZE OR A SCF ,SET CARRY TO INDICATE ERROR EXIT RET Z ,RETURN IF NO ELEMENTS ,REPLACE PREVIOUS GUESS AT LARGEST ELEMENT WITH , CURRENT ELEMENT. FIRST TIME THROUGH. TAKE FIRST , ELEMENT AS GUESS AT LARGEST MAXLPI LD A.(HL) ,LARGEST = CURRENT ELEMENT LD E.L ,SAVE ADDRESS OF LARGEST LD D.H 

,COMPARE CURRENT ELEMENT TO LARGEST ,KEEP LOOKING UNLESS CURRENT ELEMENT IS LARGER MAXLPl : DEC B .... R Z.EXIT INC HL

---

<!-- page:340 -->
||||9CFINDMAXIMUMBYTE-LENGTHELEMENT(MAXELM)**327**|
|---|---|---|---|
|EXIT:|CP
•...IR
JR|(HU
NC,MAXLPl
MAXLP|;COMPARECURRENTELEMENT,LARGEST
;CONTINUEUNLESSCURRENTELEMENTLARGER
;ELSECHANGELARGEST|
||OR
EX
RET|A
DE,HL|;CLEARCARRYTOINDICATENOERRORS
;HL=ADDRESSOFLARGESTELEMENT|
||SAMPLE|EXECUTION:||
|SC9C:|LD
LD
CALL|HL,ARY
B,SZARY
MAXELM|;HL=BASEADDRESSOFARRAY
;B=SIZEOFARRAYINBYTES
;RESULTFORTESTDATAIS
; A=FFHEX(MAXIMUM),HL=ADDRESSOF
;FFINARY|
||JR|SC9C|;LOOPFORMORETESTING|
|SZARY
|EQU
|10H|;SIZEOFARRAYINBYTES|
|ARY:|DB|8||
||DB|7||
||DB|6||
||DB|5||
||DB
|4||
||DB|3||
||DB|2||
||DB|1||
||DB
|OFFH
||
||DB|OFEH
||
||DB
|OFDH
||
||DB|OFCH||
||DB|OFBH||
||DB|OFAH||
||DB|OF9H||
||DB|OF8H||
||END|||

SC9C:

---

<!-- page:341 -->
9[) 

###### **Find Minimum Byte-Length Element** (MINELM) 

Finds the minimum element in an array. The array consists of **up** to 255 unsigned byte-length elements. 

_Procedure:_ The program exits immediately (setting Carry to 1) ifthe array has no elements. Otherwise, the program assumes that the element at the base address is the minimum. It then proceeds through the array, comparing the supposed minimum to each element and retaining the smaller value and its address. Finally, the program clears Carry to indicate a valid result. 

###### **Registers Used:** AF, **B,** DE, **HL** 

**execution Time:** Approximately 36 to 65 cycles per element plus 35 cycles overhead. If, on the average, the program must replace the minimum in half of the iterations, the execution time is approximately 101 * ARRAY SIZE/2 +35 cycles. 

**Program Size:** 21 bytes 

###### **Data Memory Required:** None 

###### Special Cases:
1. An array size of 0 causes an immediate exit with the Carry flag set to 1 to indicate an invalid result. 

2. If the smallest unsigned value occurs more than once, the program returns with the lowest possible address. That is, it returns with the address closest to the base address that contains the minimum value. 

###### Entry Conditions
###### Exit Conditions
Base address of array in **HL** Size of array in bytes in B 

Smallest unsigned element in A Address of smallest unsigned element in **HL** Carry = 0 if result is valid; 1 if size of array is 0 and result is meaningless. 

###### Example
- l. Data: Array (in bytes) consists of 

|35'6
A6'6|44'6
59'6|
|---|---|
|02'6|7A'6|
|iB'6|CF'6|

Result: The smallest unsigned element is element #3 (lB'6) 

(A) = smallest element (IB'6) 

> (HL) = BASE + 3 (lowest address containing lB'6) 

Carry flag = 0, indicating that array size is non-zero and the result is valid. 

###### 328

---

<!-- page:342 -->
90 FINO MINIMUM BYTE-LENGTH ELEMENT (MINELM) **329** 

Title Find minimum byte-length element Name: MINELM Purpose: Given the base address and size of an array, find the smallest element Entry: Register pair HL = Base address of array Register B = Size of array in bytes Exit: If size of array not zero then Carry flag = 0 Register A = Smallest element Register pair HL = Address of that element if there are duplicate values of the smallest; element, HL will have the address nearest to the base address else Carry flag = 1 Registers used: AF,B,DE,HL Time: Approximately 36 to 65 cycles per element plus 35 cycles overhead Size: Program 21 bytes 

MINELM: 

;EXIT WITH CARRY SET IF NO ELEMENTS IN ARRAY LD A,B ;TEST ARRAY SIZE OR A SCF ;SET CARRY TO INDICATE AN ERROR EXIT RET Z ;RETURN IF NO ELEMENTS ;REPLACE PREVIOUS GUESS AT SMALLEST ELEMENT WITH ; CURRENT ELEMENT. FIRST TIME THROUGH, TAKE FIRST ; ELEMENT AS GUESS AT SMALLEST MINLP: LD A,(HL) ;SMALLEST = CURRENT ELEMENT LD E,L ;SAVE ADDRESS OF SMALLEST LD D,H 

;COMPARE CURRENT ELEMENT TO SMALLEST ;KEEP LOOKING UNLESS CURRENT ELEMENT IS SMALLER MINLP1 : DEC B ,JR Z, EXIT

---

<!-- page:343 -->
**330** ARRAY OPERATIONS 

|EXIT:|INC
CP
JR
JR
JR|HL
(HU
C,MINLPl
Z,MINLPl
MINLP|;COMPARECURRENTELEMENT,SMALLEST
;CONTINUEIFCURRENTELEMENTLARGER
;ORSAME
;ELSECHANGESMALLEST|
|---|---|---|---|
||OR
EX
RET|A
DE,HL|;CLEARCARRYTOINDICATENOERRORS
;HL=ADDRESSOFSMALLESTELEMENT|
||SAMPLE|EXECUTION:||
|SC9D:||||
||LD
LD
CALL|HL,ARY
B,SZARY
MINELM|;HL=BASEADDRESSOFARRAY
;B=SIZEOFARRAYINBYTES
;RESULTFORTESTDATAIS
; A=1HEX(MINIMUM),HL=ADDRESSOF
; 1INARY|
||JR|SC9D|;LOOPFORMORETESTING|
|SZARY
ARY:|EQU
DB
|10H
S|;SIZEOFARRAYINBYTES|
||DB|7||
||DB|6||
||DB|5||
||DB|4||
||DB|3||
||DB|2||
||DB|1||
||DB|OFFH||
||DB|OFEH||
||DB|OFDH||
||DB|OFCH||
||DB|OFBH||
||DB|OFAH||
||DB|OF9H||
||DB|OF8H||
||END|||

---

<!-- page:344 -->
9E 

###### **Binary Search** (BINSCH) 

Searches an array of unsigned byte-length elements for a particular value. The elements are assumed to be arranged in increasing order. Clears Carry if it finds the value and sets Carry to I if it does not. Returns the address of the value if found. The size of the array is specified and is a maximum of 255 bytes. 

_Procedure:_ The program performs a binary search, repeatedly comparing the value with the middle remaining element. After each comparison, the program discards the part of the array that cannot contain the value (because of the ordering). The program retains upper and lower bounds for the remaining part. If the value is larger than the middle element, the program discards the middle and everything below it. The new lower bound is the address of the middle element plus 1. If the value is smaller than the middle element, the program discards the middle and everything above it. The new upper bound is the address of the middle element minus I. The program exits if it finds a match or if there is nothing left to search. 

For example, assume that the array is 

0116,0216,0516,0716,0916,0916, OD I6, 1016, 

- 2E16, 37 16, 5D16, 7E16, A1 16, B416, D7 16, E0 16 

and the value to be found is ODI6. The procedure works as follows. 

In the first iteration, the lower bound is the base address and the upper bound is the address of the last element. So the result is 

LOWER BOUND = BASE 

UPPER BOUND= BASE+ SIZE- 1= BASE+ OF16 GUESS = (UPPER BOUND + LOWER BOUND)/2 (the result is truncated) = BASE + 7 

(GUESS) = ARRAY(7) = 1016 = 16 10 

Since the value (ODI6) is less than ARRAY(7), the elements beyond #6 can be discarded. So the result is 

###### **Registers Used:** AF, BC, DE, HL 

- **ExecuHon Time:** Approximately 114 cycles per iteration plus 53 cycles overhead. A binary search requires on the order oflog2N iterations, where N is the number of elements in the array. 

- **Program Size:** 37 bytes 

- **Data Memory Required:** None 

**Special Case:** A size of 0 causes an immediate exit with the Carry flag set to I. That is, the array contains no elements and the value surely cannot be found. 

LOWER BOUND = BASE 

- UPPER BOUND = GUESS - I = BASE + 6 

- GUESS = (UPPER BOUND + LOWER BOUND)/2 

- = BASE + 3 

- (GUESS) = ARRAY(3) = 07 

Since the value (ODI6) is greater than ARRAY(3), the elements below #4 can be discarded. So the result is 

- LOWER BOUND = GUESS + I = BASE + 4 

- UPPER BOUND = BASE + 6 

- GUESS = (UPPER BOUND + LOWER BOUND)/2 = BASE + 5 

- (GUESS) = ARRAY(5) = 09 

Since the value (ODI6) is greater than ARRAY(5), the elements below #6 can be discarded. So the result is 

- LOWER BOUND = GUESS + I = BASE + 6 

- UPPER BOUND = BASE + 6 

- GUESS = (UPPER BOUND + LOWER BOUND)/2 =06 

- (GUESS) = ARRAY(6) = OD16 

Since the value (ODI6) is equal to ARRAY(6), the element has been found. If, on the other hand, the value were OEI6, the new lower bound would be BASE + 7 and there would be nothing left to search. 

**331**

---

<!-- page:345 -->
**332** ARRAY OPERATIONS 

###### Entry Conditions
###### Exit Conditions
Value to find in A 

Size of the array in bytes in C 

Base address of array (address of smallest 

Carry = 0 if the value is found; 1 if it is not found. 

If the value is found, (HL) = its address. 

unsigned element) in **HL** 

###### Examples
Length of array = 10'6 2. Data: Value to find = 9B'6 Elements of array are 01'6,02'6,05'6,07'6,09'6.09'6' OD'6' 10,6, 2E'6' 37,6, 5D'6' 7E'6' AI'6' B4'6' D7'6' EO'6 Result: Carry = I, indicating value not found 

|I.
Data:|Value to find=OD'6||
|---|---|---|
|Result:|Carry=0, indicating
(HL)=BASE+6(ad|value found
dress containing OD'6)|
||**Title**
**Name:**|**Binarysearch**
**BINSCH**|
||**Purpose:**|**Searchanorderedarrayofunsignedbytes**
**witha maximumsizeof255elements**|
||**Entry:**|**RegisterpairHL= Baseaddressofarray**
**Register**C=**Sizeofarray**
|
|||**RegisterA = Bytetofind**|
||**Exit:**|**Ifthevalueisfoundthen**
|
|||**Carryflag**=0
**RegisterpairHL= Addressofvalue**
**ELSE**|
|||**Carryflag= 1 **|
||**Registersused:**|**AF,BC,DE,HL**|

---

<!-- page:346 -->
9E BINARY SEARCH (BINSCH) **333** 

|Time:|Approximately114cyclesforeachiterationof
thesearchloopplus53cyclesoverhead|
|---|---|
||Abinarysearchtakesontheorderoflog
base2ofNsearches.where Nisthenumberof
elementsinthearray.|
|Size:|Program 37bytes|

BINSCH: 

|,EXIT|WITHCARRY
SET|IFNOELEMENTSINARRAY|
|---|---|---|
|INC|C|:TESTARRAYSIZE|
|DEC|C||
|SCF||:SETCARRYINCASESIZEIS0|
|RET|Z|,RETURNINDICATINGVALUE"NOTFOUND
|
|||, IF SIZE IS0|

LOOP: 

: INITIALIZE LOWER BOUND. UPPER BOUND OF SEARCH AREA ,LOWER BOUND (DE) = BASE ADDRESS ;UPPER BOUND (HL) = ADDRESS OF LAST ELEMENT ; = BASE ADDRESS + SIZE - 1 LD E.L :LOWER BOUND = BASE ADDRESS LD D.H LD B.O ,EXTEND SIZE TO 16 BITS ADD HL.BC ,UPPER BOUND = BASE + SIZE - 1 DEC HL ,SAVE VALUE BEING SOUGHT LD C. A ,SAVE VALUE ,ITERATION OF BINARY SEARCH :1) COMPARE VALUE TO MIDDLE ELEMENT :2) IF THEY ARE NOT EQUAL. DISCARD HALF THAT • CANNOT POSSIBLY CONTAIN VALUE (BECAUSE OF ORDERING) :3) CONTINUE IF THERE IS ANYTHING LEFT TO SEARCH ;HL = UPPER BOUND ;DE = LOWER BOUND ;C = VALUE TO FIND ,FIND MIDDLE ELEMENT ,MIDDLE = (UPPER BOUND + LOWER BOUND) / 2 PUSH HL :SAVE UPPER BOUND ON STACK ADD HL.DE :ADD UPPER BOUND AND LOWER BOUND RR H ,DIVIDE 17-BIT SUM BY 2 RR L LD A. (HU ;GET MIDDLE ELEMENT ,COMPARE MIDDLE ELEMENT AND VALUE CP C ,COMPARE MIDDLE ELEMENT AND VALUE ~R NC.TOOLRG :~UMP IF VALUE SAME OR LARGER ,MIDDLE ELEMENT LESS THAN VALUE

---

<!-- page:347 -->
###### **334** ARRAY OPERATIONS 

, 50 CHANGE LOWER BOUND TO MIDDLE + 1 , SINCE EVERYTHING BELOW MIDDLE IS EVEN SMALLER EX DE.HL ,LOWER BOUND = MIDDLE + 1 INC DE POP HL ,RESTORE UPPER BOUND JR CONT 

,MIDDLE ELEMENT GREATER THAN OR EQUAL TO VALUE , SO CHANGE UPPER BOUND TO MIDDLE - 1 , SINCE EVERYTHING ABOVE MIDDLE IS EVEN LARGER ,EXIT WITH CARRY CLEAR IF VALUE FOUND 

###### TOOLRG: 

INC SP ,DISCARD OLD UPPER BOUND FROM STACK INC SP RET Z ,IF MIDDLE ELEMENT SAME AS VALUE , RETURN WITH CARRY CLEAR , AND HL = ADDRESS CONTAINING VALUE DEC HL ,UPPER BOUND = MIDDLE - 1 

,CONTINUE IF THERE IS ANYTHING LEFT TO BE SEARCHED ,NOTHING LEFT WHEN LOWER BOUND ABOVE UPPER BOUND 

CONTI 

LD A.L ,FORM UPPER BOUND - LOWER BOUND CP E , MUST SAVE BOTH. SO USE 8-BIT SUBTRACT LD A.H SBC A.D JR NC.LOOP ,CONTINUE IF ANYTHING LEFT TO SEARCH ,NOTHING LEFT TO SEARCH SO COULD NOT FIND VALUE ,RETURN WITH CARRY SET (MUST BE OR JR NC WOULD HAVE BRANCHED) RET 

###### SAMPLE EXECUTION 

5C9E: 

|,SEARCH|FORAVALUE|THATISINTHE|ARRAY|
|---|---|---|---|
|LD
LD|HL.BF
A.(BFSZ)|,HL•BASE
|ADDRESSOFARRAY
|
|LD|C.A
|,C=ARRAY
|SIZEINBYTES
|
|LD|A.7|,A=VALUE|TOFIND|
|CALL|BINSCH|,SEARCH
,CARRYFLAG
JHL •BF+|=0(VALUEFOUND)
4(ADDRESSOF7INARRAY)|
|,SEARCH|FORAVALUE|THATISNOTIN|THEARRAY|
|LD
|HL.BF
|JHL •BASE|ADDRESSOFARRAY|
|LD
|A.(BFSZ)
|||
|LD
|C.A
|,C=ARRAY
|SIZEINBYTES
|
|LD|A.O|,A=VALUE|TOFIND|
|CALL|BINSCH|,SEARCH
||
|||,CARRYFLAG|=1(VALUENOTFOUND)|

---

<!-- page:348 -->
9E BINARY SEARCH (BINSCH) **335** 

||JR|SC9E|.LOOPFORMORETESTS|
|---|---|---|---|
||•DATA
|||
|SIZE
|EQU
|010H
|,SIZEOFARRAYINBYTES
|
|BFSZI
|DB
|SIZE
|,SIZEOFARRAYINBYTES
|
|BF:|DB
|1
|,BUFFER|
||DB
|2||
||DB
|4
||
||DB
|5||
||DB
|7
||
||DB
|9
||
||DB
|10
||
||DB
|11
||
||DB
|23
||
||DB
|50
||
||DB
|81
||
||DB
|123
||
||DB
|191
||
||DB
|199
||
||DB
|250
||
||DB|255||

END

---

<!-- page:349 -->
**Quicksort** (QSORT) 

9F 

Arranges an array of unsigned word-length elements into ascending order using a quicksort algorithm. Each iteration selects an element and divides the array into two parts, one consisting of elements larger than the selected element and the other consisting of elements smaller than the selected element. Elements equal to the selected element may end up in either part. The parts are then sorted recursively in the same way. The algorithm continues until all parts contain either no elements or only one element. An alternative is to stop recursion when a part contains few enough elements (say, less than 20) to make a bubble sort practical. 

The parameters are the array's base address, the address of its last element, and the lowest available stack address. The array can thus occupy all available memory, as long as there is room for the stack. Since the procedures that obtain the selected element, compare elements, move forward and backward in the array, and swap elements are all subroutines, they could be changed readily to handle other types of elements. 

Ideally, quicksort should divide the array in half during each iteration. How closely the procedure approaches this ideal depends on how well the selected element is chosen. Since this element serves as a midpoint or pivot, the best choice would be the ~entral value (or median). Of course, the true median is unknown. A simple but reasonable approximation is to select the median of the first, middle, and last elements. 

_Procedure:_ The program first deals with the entire array. It selects the median of the current first, last, and middle elements to use in dividing the array. It moves that element to the first position and divides the array into two parts or partitions. It then operates recursively on the 

###### **Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately N * log2N loops through PARTLP plus 2 * N + I overhead calls to SORT. Each iteration of PARTLP takes approximately 200 cycles and each overhead call to SORT takes approximately 300 cycles. Thus, the total execution time is on the order of 200 * N * log2N + 300 * (2 * N + I). 

**Program Size:** 206 bytes 

**Data Memory Required:** 8 bytes anywhere in RAM for pointers to the first and last elements of a partition (2 bytes starting at addresses FIRST and LAST, respectively), a pointer to the bottom of the stack (2 bytes starting at address STKBTM), and the original value of the stack pointer (2 bytes starting at address OLDSP). 

**Special case:** If the stack overflows (i.e., comes too close to its boundary), the program exits with the Carry flag set to I. 

parts, dividing them further into parts and stopping when a part contains no elements or only one element. Since each recursion places six bytes on the stack, the program must guard against stack overflow by checking whether the stack has grown to within a small buffer of its lowest available address. 

Note that the selected element always ends up in the correct position after an iteration. Therefore, it need not be included in either partition. 

The rules for choosing the middle element are as follows, assuming that the first element is #1: 

1. If the array has an odd number of elements, take the one in the center. For example, if the array has 11 elements, take #6. 

2. If the array has an even number of elements and its base address is even, take the element on the lower (base address) side of the center. For example, if the array starts in 030016 and has 12 elements, take #6. 

###### 336

---

<!-- page:350 -->
9F QUICKSORT (QSORT) **337** 

3. If the array has an even number of elements and its base address is odd, take the element on the upper side of the center. For example, if the array starts in 030116 and has 12 elements, take #7. 

###### Entry Conditions
Base address of array in **HL** Address of last word of array in DE Lowest available stack address in BC 

###### Exit Conditions
Array sorted into ascending order, considering the elements as unsigned words. Thus, the smallest unsigned word ends up stored starting at the base address. Carry = 0 if the stack did not overflow and the result is proper. Carry = 1 if the stack overflowed and the final array is not sorted. 

###### Example
I. Data: Length (size) of array = OC 16 Elements = 2B 16• 57 16, ID I6, 26 16 , 22 16 , 2E 16 , OC I6, 44 16 , 17 16 , 4B 16 , 37 16 , 27 16 

Result: The result of the first iteration is: 

Selected element = median of the first (#1 = 2B I6), middle (#6 = 2E I6), and last (#12 = 27 16) elements. The selected element is therefore # I (2B I6), and no swapping is necessary since it is already in the first position. 

At the end of the iteration, the array is 

27 16,17 16, ID I6 , 26 16 , 22 16 , OC I6, 2B 16 , 44 16 , 

2E 16 , 4B 16, 37 16 , 57 16 , 

The first partition, consisting of elements less than 2B 16 , is 27 16,17 16 , ID I6, 26 16, 22 16 , and OCI6. 

The second partition, consisting of elements greater than 2B 16 , is 44 16, 2E 16 , 4B 16 , 37 16 , and 57 16 , 

Note that the selected element (2B I6) is 

now in the correct position and need not be included in either partition. 

The first partition may now be sorted recursively in the same way: 

> Selected element = 'median of the first (#1 = 27 16), middle (#3 = I D I6), and last (#7 = OC I6) elements. Here, #4 is the median and must be exchanged initially with #1. 

The final order of the elements in the first partition is 

The first partition of the first partition (consisting of elements less than ID I6) is OC I6, 17 16 , This will be referred to as the (I, I) partition. 

The second partition of the first partitior. (consisting of elements greater than I D 16) is 26 16, 22 16 , and 27 16 , 

As in the first iteration, the selected element (I D 16) is in the correct position and need not be considered further.

---

<!-- page:351 -->
**338** ARRAY OPERATIONS 

The (1,1) partition may now be sorted recursively as follows: 

Selected element = median of the first (#1 = OC I6), middle (#1 = OCI6), and last (#2 = 1716) elements. Thus the selected element is the first element (#1 = OCI6) and no initial swap is necessary. 

The final order is obviously the same as the initial order, and the two resulting partitions contain 0 and I elements, respectively. Thus the next iteration concludes the recursion, and the other partitions are sorted by the 

same method. Obviously, quicksort's overhead is large when the number of elements is small. This is why one might use a bubble sort once quicksort has created small enough partitions. 

Note that the example array does not contain any identical elements. During an iteration, elements that are the same as the selected element are never moved. Thus they may end up in either partition. Strictly speaking, then, the two partitions consist of elements "less than or possibly equal to the selected element" and elements "greater than or possibly equal to the selected element." 

###### REFERENCES
Augenstein, M.J., and Tenenbaum, A.M. _Data Structures and PLj I Programming._ Englewood Cliffs, N.J.: Prentice-Hall, 1979, pp. 460-71. There is also a Pascal version of this book entitled _Data Structures Using Pascal_ (Englewood Cliffs, N.J.: PrenticeHall, 1982). 

Bowles, K.L. _Microcomputer Problem Solving Using Pascal._ New York: Springer-Verlag, 1977, Chapter 15. 

Knuth, D.E. _The Art o/Computer Programming, Volume_ 3: _Searching and Sorting._ Reading, Mass.: Addison-Wesley, 1973, pp. 114-23. 

|**TiUe**
**Name:**|**Quicksort**
**QSORT**|
|---|---|
|**Purpose:**|**Arrange anarrayofunsignedwordsinto**
**.scendingorderusingquicksort,witha **
**maximumsizeof32,767words**|
|**Entry:**|**RegisterpairHL= Addressoffirstwordinthe**
**array**|

---

<!-- page:352 -->
9F QUICKSORT (QSORT) **339** 

###### Register pair DE = Address of last word in the array Register pair BC = Lowest available stack address 

EKit: If the stack did not overflow then array is sorted into ascending order. Carry flag = 0 Else Carry flag = 1 

###### Registers used: AF.BC.DE.HL 

Time: The timing is highly data-dependent but the quicksort algorithm takes approximately N * log (N) loops through PARTLP. There will be 2 * N+1 calls to Sort. The number of recursions will probably be a fraction of N but if all data is the same. the recursion could be up to N. Therefore the amount of stack space should be maximized. NOTE: Each recursion level takes 6 bytes of stack space. 

In the above discussion N is the number of array elements. For example. sorting a 16.3S4-word array took about 27 seconds and 1200 bytes of stack space on a 6 MHz ISO. Size: Program 206 bytes Data S bytes 

QSORT: 

,WATCH FOR STACK OVERFLOW ;CALCULATE A THRESHOLD TO WARN OF OVERFLOW ; (10 BYTES FROM THE END OF THE STACK) ;SAVE THIS THRESHOLD FOR LATER COMPARISONS ;ALSO SAVE THE POSITION OF THIS ROUTINE;S RETURN ADDRESS ; IN THE EVENT WE MUST ABORT BECAUSE OF STACK OVERFLOW PUSH HL ;SAVE BASE ADDRESS OF ARRAY LD HL.I0 ;ADD SMALL BUFFER (10 BYTES) TO ADD HL,BC ; LOWEST STACK ADDRESS LD (STKBTM).HL ;SAVE SUM AS BOTTOM OF STACK ; FOR FIGURING WHEN TO ABORT LD HL,2 ;SAVE POINTER TO RETURN ADDRESS ADD HL.SP ; IN CASE OF ABORT LD (OLDSP).HL POP HL ;RESTORE BASE ADDRESS ;WORK RECURSIVELY THROUGH THE QUICKSORT ALGORITHM AS ; FOLLOWS:

---

<!-- page:353 -->
**340** ARRAY OPERATIONS 

1. CHECK IF THE PARTITION CONTAINS 0 OR 1 ELEMENT. MOVE UP A RECURSION LEVEL IF IT DOES. 2. USE MEDIAN TO OBTAIN A REASONABLE CENTRAL VALUE FOR DIVIDING THE CURRENT PARTITION INTO TWO PARTS. 3. MOVE THROUGH ARRAY SWAPPING ELEMENTS THAT ARE OUT OF ORDER UNTIL ALL ELEMENTS BELOW THE CENTRAL VALUE ARE AHEAD OF ALL ELEMENTS ABOVE THE CENTRAL VALUE. SUBROUTINE COMPARE COMPARES ELEMENTS, SWAP EXCHANGES ELEMENTS, PREV MOVES UPPER BOUNDARY DOWN ONE ELEMENT, AND NEXT MOVES LOWER BOUNDARY UP ONE ELEMENT. 4. CHECK IF THE STACK IS ABOUT TO OVERFLOW. IF. IT IS, ABORT AND EXIT. S. ESTABLISH THE BOUNDARIES FOR THE FIRST PARTITION (CONSISTING OF ELEMENTS LESS THAN THE CENTRAL VALUE) AND SORT IT RECURSIVELY. 6. ESTABLISH THE BOUNDARIES FOR THE SECOND PARTITION (CONSISTING OF ELEMENTS GREATER THAN THE CENTRAL VALUE) AND SORT IT RECURSIVELY. 

SORT I ,SAVE BASE ADDRESS AND FINAL ADDRESS IN LOCAL STORAGE LD (FIRST),HL ,SAVE FIRST IN LOCAL AREA EX DE, HL LD (LAST),HL ,SAVE LAST IN LOCAL AREA ,CHECK IF PARTITION CONTAINS 0 OR 1 ELEMENTS , IT DOES IF FIRST IS EITHER LARGER THAN (0) , OR EQUAL TO (1) LAST. 

###### PARTION: 

,STOP WHEN FIRST >= LAST ,DE = ADDRESS OF FIRST ;HL = ADDRESS OF LAST LD A,E ,CALCULATE FIRST - LAST SUB L , MUST KEEP BOTH, SO USE 8-BIT SUBTRACT LD A,D SBC A,H RET NC ;IF DIFFERENCE POSITIVE, RETURN ; THIS PART IS SORTED ,USE MEDIAN TO FIND A REASONABLE CENTRAL (PIVOT) ELEMENT ,MOVE CENTRAL ELEMENT TO FIRST POSITION CALL MEDIAN ,SELECT CENTRAL ELEMENT, MOVE IT ; TO FIRST POSITION LD C,O ;BIT 0 OF REGISTER C = DIRECTION ; IF IT~S 0 THEN DIRECTION IS UP ; ELSE DIRECTION IS DOWN 

;REORDER ARRAY BY COMPARING OTHER ELEMENTS WITH CENTRAL ELEMENT. START BY COMPARING THAT ELEMENT WITH LAST ELEMENT. EACH TIME WE FIND AN ELEMENT THAT BELONGS IN THE FIRST PART (THAT IS, IT IS LESS THAN THE CENTRAL ELEMENT), SWAP IT INTO THE FIRST PART IF IT

---

<!-- page:354 -->
9F QUICKSORT (QSORT) **341** 

IS NOT ALREADY THERE AND MOVE THE BOUNDARY OF THE FIRST PART DOWN ONE ELEMENT. SIMILARLY, EACH TIME WE FIND AN ELEMENT THAT BELONGS IN THE SECOND PART (THAT IS, IT IS GREATER THAN THE CENTRAL ELEMENT), SWAP IT INTO THE SECOND PART IF IT IS NOT ALREADY THERE AND MOVE 

; THE BOUNDARY OF THE SECOND PART UP ONE ELEMENT. ; ULTIMATELY, THE BOUNDARIES COME TOGETHER ; AND THE DIVISION OF THE ARRAY IS THEN COMPLETE ;NOTE THAT ELEMENTS EQUAL TO THE CENTRAL ELEMENT ARE NEVER ; SWAPPED AND SO MAY END UP IN EITHER PART 

PARTLP: 

; LOOP SORTI NG UNEXAMINED PART OF THE PARTITION , UNTIL THERE IS NOTHING LEFT IN IT LD A,E ;LOWER BOUNDARY - UPPER BOUNDARY SUB L ; MUST KEEP BOTH, SO USE 8-BIT SUBTRACT LD A,D SBC A, H .JR NC,DONE ;EXIT WHEN EVERYTHING EXAMINED 

;COMPARE NEXT 2 ELEMENTS. IF OUT OF ORDER, SWAP THEM ;AND CHANGE DIRECTION OF SEARCH ; IF FIRST > LAST THEN SWAP CALL COMPARE ;COMPARE ELEMENTS .JR C,OK ;.JUMP IF ALREADY IN ORDER .JR Z,OK ; OF IF ELEMENTS EQUAL ,ELEMENTS OUT OF ORDER. SWAP THEM CALL SWAP ;SWAP ELEMENTS INC C ;CHANGE DIRECTION 

;REDUCE SIZE OF UNEXAMINED AREA ,IF NEW ELEMENT LESS THAN CENTRAL ELEMENT, MOVE ; TOP BOUNDARY DOWN ,IF NEW ELEMENT GREATER THAN CENTRAL ELEMENT, MOVE ; BOTTOM BOUNDARY UP 

;IF ELEMENTS EQUAL, CONTINUE IN LATEST DIRECTION 

OK: 

###### UP: 

BIT O,C ;BIT 0 OF C TELLS WHICH WAY TO GO .JR Z,UP ;.JUMP IF MOVING UP EX DE,HL CALL NEXT ; ELSE MOVE TOP BOUNDARY DOWN BY EX DE,HL ; ONE ELEMENT .JR PARTLP CALL PREV ; MOVE BOTTOM BOUNDARY UP BY ; ONE ELEMENT 

.JR PARTLP 

- ;THIS PARTITION HAS NOW BEEN SUBDIVIDED INTO TWO PARTITIONS. ONE STARTS AT THE TOP AND ENDS .JUST ABOVE THE CENTRAL ELEMENT. THE OTHER STARTS .JUST BELOW THE CENTRAL ELEMENT AND CONTINUES TO THE BOTTOM. THE CENTRAL ELEMENT IS NOW IN ITS PROPER SORTED POSITION AND NEED NOT BE 

INCLUDED IN EITHER PARTITION

---

<!-- page:355 -->
**342** ARRAY OPERATIONS 

DONE: 

;FIRST CHECK WHETHER STACK MIGHT OVERFLOW ;IF IT IS GETTING TOO CLOSE TO THE BOTTOM, ABORT ; THE PROGRAM AND EXIT LD HL,(STKBTM) ;CALCULATE STKBTM - SP OR A ; CLEAR CARRY SBC HL,SP JR NC,ABORT ;EXIT IF STACK TOO LARGE ;ESTABLISH BOUNDARIES FOR FIRST (LOWER) PARTITION ;LOWER BOUNDARY IS SAME AS BEFORE ,UPPER BOUNDARY IS ELEMENT JUST BELOW CENTRAL ELEMENT ;THEN RECURSIVELY QUICKSORT FIRST PARTITION PUSH DE ;SAVE ADDRESS OF CENTRAL ELEMENT LD HL,(LAST) PUSH HL ;SAVE ADDRESS OF LAST EX DE,HL CALL PRE V ;CALCULATE LAST FOR FIRST PART EX DE,HL LD HL,(FIRST) ;FIRST IS SAME AS BEFORE CALL SORT ;QUICKSORT FIRST PART ;ESTABLISH BOUNDARIES FOR SECOND (LIPPER) PARTITION ;UPPER BOUNDARY IS SAME AS BEFORE ;LOWER BOUNDARY IS ELEMENT JUST ABOVE CENTRAL ELEMENT ,THEN RECURSIVELY QUICKSORT SECOND PARTITION POP DE ; LAST I S SAME AS BEFORE POP HL ;CALCULATE FIRST FOR SECOND PART CALL NEXT CALL SORT ; QUICKSORT SECOND PART OR A ; CARRY = 0 FOR NO ERRORS RET ;ERROR EXIT - SET CARRY ABORT: LD SP,(OLDSP) ;TOP OF STACK IS ORIGINAL ; RETURN ADDRESS SCF ; INDICATE ERROR IN SORT RET ,RETURN TO ORIGINAL CALLER ;****************************** ; ROUTINE: MEDIAN ; PURPOSE: DETERMINE WHICH VALUE IN A PARTITION ; SHOULD BE USED AS THE CENTRAL ELEMENT OR PIVOT ; ENTRY: DE = ADDRESS OF FIRST VALUE ; HL = ADDRESS OF LAST VALUE ;EXIT: DE IS ADDRESS OF CENTRAL ELEMENT ;REGISTERS USED: AF,BC,DE ;******************************* MEDIAN: ;DETERMINE ADDRESS OF MIDDLE ELEMENT ; MIDDLE := ALIGNED (FIRST + LAST) DIV 2 LD A,L ADD ADDRESSES OF FIRST, LAST ADD A,E MUST KEEP BOTH, SO USE a-BIT LD C,A ADD INSTEAD OF 16-BIT

---

<!-- page:356 -->
9F QUICKSORT (QSORT) **343** 

LD A,H ADC A,D LD B,A RR B ,DIVIDE SUM BY 2, BYTE AT A TIME RR C RES O,C ;CLEAR BIT 0 FOR ALIGNMENT BIT O,E ;ALIGN MIDDLE TO BOUNDARY OF FIRST .JR Z,MEDl , JUMP IF BIT 0 OF FIRST IS 0 INC C ; ELSE MAKE BIT 0 OF MIDDLE 1 

;DETERMINE WHICH OF FIRST, MIDDLE, LAST IS ; MEDIAN (CENTRAL VALUE) ;COMPARE FIRST AND MIDDLE 

MEDll 

MIDDl: 

PUSH HL ,SAVE LAST LD L,C LD H,B CALL COMPARE ;COMPARE FIRST AND MIDDLE POP HL ;RESTORE LAST JR NC,MIDDI ;JUMP IF FIRST >= MIDDLE ;WE KNOW (MIDDLE> FIRST) J SO COMPARE MIDDLE AND LAST PUSH DE ;SAVE FIRST LD E,C LD D,B CALL COMPARE ;COMPARE MIDDLE AND LAST POP DE ;RESTORE LAST JR C,SWAPMF ;JUMP IF LAST >= MIDDLE JR Z,SWAPMF ; MIDDLE IS MEDIAN ,WE KNOW (MIDDLE> FIRST) AND (MIDDLE> LAST) ; SO COMPARE FIRST AND LAST CALL COMPARE ;COMPARE FIRST AND LAST RET NC ;RETURN IF LAST >= FIRST , FIRST IS MEDIAN JR SWAPLF ;ELSE LAST IS MEDIAN ,WE KNOW (FIRST >= MIDDLE) ; SO COMPARE FIRST AND LAST CALL COMPARE ;COMPARE LAST AND FIRST RET C ;RETURN IF LAST >= FIRST RET Z ; FIRST IS MEDIAN ,WE KNOW (FIRST >= MIDDLE) AND (FIRST > LAST) , SO COMPARE MIDDLE AND LAST PUSH DE ;SAVE FIRST LD E,C ,DE = MIDDLE LD D,B CALL COMPARE ;COMPARE MIDDLE AND LAST POP DE ;RESTORE FIRST JR C,SWAPLF ;JUMP IF LAST> MIDDLE J LAST IS MEDIAN

---

<!-- page:357 -->
344 ARRAY OPERATIONS 

,MIDDLE IS MEDIAN, SWAP IT WITH FIRST SWAPMF: PUSH HL ;SAVE LAST LD L.C ;HL = ADDRESS OF MIDDLE LD H,B CALL SWAP ;SWAP MIDDLE, FIRST POP HL ;RESTORE LAST RET ;LAST IS MEDIAN, SWAP IT WITH FIRST SWAPLF: CALL SWAP ;SWAP FIRST AND LAST RET ;******************************* ; ROUTINE: NEXT ; PURPOSE: MAKE HL POINT TO NEXT ELEMENT ; ENTRY: HL = ADDRESS OF CURRENT ELEMENT ,EXIT: HL = ADDRESS OF NEXT ELEMENT ;REGISTERS USED: HL ;******************************* NEXT: INC HL ;INCREMENT TO NEXT ELEMENT INC HL RET ;******************************* ; ROUTI NE: PREV ,PURPOSE: MAKE HL POINT TO PREVIOUS ELEMENT ,ENTRY: HL = ADDRESS OF CURRENT ELEMENT ,EXITI HL = ADDRESS OF PREVIOUS ELEMENT ,REGISTERS USED: HL '******************************* PREV: DEC HL ;DECREMENT TO PREVIOUS ELEMENT DEC HL RET '******************************* ,ROUTINE: COMPARE ,PURPOSE: COMPARE DATA ITEMS POINTED TO BY DE AND HL ,ENTRY: DE = ADDRESS OF DATA ELEMENT 1 ; HL = ADDRESS OF DATA ELEMENT 2 ,EXIT: IF ELEMENT 1 > ELEMENT 2 THEN C = 0 Z = 0 IF ELEMENT 1 < ELEMENT 2 THEN C = 1 Z = 0 IF ELEMENT 1 = ELEMENT 2 THEN C = 0 ; Z = 1 ;REGISTERS USED: AF ;********************************

---

<!-- page:358 -->
9F QUICKSORT (QSORT) **345** 

###### COMPARE: 

INC HL ;POINT TO HIGH BYTES INC DE LD A.<DE) CP (HL> ;COMPARE HIGH BYTES DEC DE ;POINT TO LOW BYTES DEC HL RET NZ ;RETURN IF HIGH BYTES NOT EQUAL LD A.<DE) ; OTHERWISE. COMPARE LOW BYTES CP (HL> RET 

||;*****
;ROUTI
;PURPO
;ENTRY|******************
 NE:SWAP
SE:SWAPELEMENTS
:DE=ADDRESSOF
|*********
POINTEDTOBYDE.HL
ELEMENT1
|
|---|---|---|---|
||;|HL=ADDRESSOF
|ELEMENT2
|
||;EXIT:|
ELEMENTSSWAPPED||
||;REGIS|TERSUSED:AF.B||
|SWAP:|;*****|******************|**********|
||;SWAP|LOWBYTES||
||LD|B.(HL>|;GETELEMENT2|
||LD|A.<DE)|;GETELEMENT1|
||LD|(HL>. A|;STORENEWELEMENT2|
||LD|A.B||
||LD
|<DE). A|;STORENEWELEMENT1|
||INC|HL||
||INC|DE||
||;SWAP|HIGHBYTES||
||LD|B.(HL>|;GETELEMENT2|
||LD|A.<DE)|;GETELEMENT1|
||LD|
(HL>. A|;STORENEWELEMENT2|
||LD|A.B||
||LD|(DE).A|;STORENEWELEMENT1|
||DEC|HL||
||DEC
RET|DE||
||;DATA|SECTION||
|FIRST:|
DS|2|;POINTERTOFIRSTELEMENTOFPART|
|LAST:|DS|2|;POINTERTOLASTELEMENTOFPART|
|STKBTM:|DS|2|;THRESHOLDFORSTACKOVERFLOW|
|OLDSP:|DS|2|;POINTERTOORIGINALRETURNADDRESS|

###### SWAP: 

SAMPLE EXECUTION:

---

<!-- page:359 -->
###### **346** ARRAY OPERATIONS 

SC9F: 

;SORT AN ARRAY BETWEEN BEOBUF (FIRST ELEMENT) ; AND ENDBUF (LAST ELEMENT) ;START STACK AT 5000 HEX AND ALLOW IT TO EXPAND ; AS FAR AS 4FOO HEX LD SP,5000H ;SET UP A STACK AREA LD BC,4FOOH ;BC = LOWEST AVAILABLE STACK ADDRESS LD HL,BEOBUF ;HL = ADDRESS OF FIRST ELEMENT OF ARRAY LD DE, ENDBUF ;DE = ADDRESS OF LAST ELEMENT OF ARRAY CALL QSORT ; SORT ;RESULT FOR TEST DATA IS ; 0,1,2,3, ... ,14,15 JR SC9F ;LOOP FOR MORE TESTS ; DATA SECTION BEOBUF: DW 15 DW 14 DW 13 DW 12 DW 11 DW 10 DW 9 DW 8 DW 7 DW 6 DW 5 DW 4 DW 3 DW 2 DW 1 ENDBUF: DW 0 END

---

<!-- page:360 -->
9G 

###### **RAM Test** (RAMTST) 

Tests a RAM area specified by a base address and a length in bytes. Writes the values 0, FF 16, AA 16 (101010102), and 5516 (010101012) into each byte and checks whether they can be read back correctly. Places I in each bit position of each byte and checks whether it can be read back correctly with all other bits cleared. Clears the Carry flag if all tests run properly. If it finds an error, it exits immediately, setting the Carry flag and returning the test value and the address at which the error occurred. 

_Procedure:_ The program performs the single value checks (with 0, FF I6, AA I6, and 5516) by first filling the memory area and then comparing each byte with the specified value. Filling the entire area first should provide enough delay between writing and reading to detect a failure to retain data (perhaps caused by improperly designed refresh circuitry). The program then performs the walking bit test, starting with bit 7; 

###### Entry Conditions
Base address of test area in HL Size of test area in bytes in DE 

###### **Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 633 cycles per byte tested plus 663 cycles overhead 

**Program Size:** 82 bytes 

**Data Memory Required:** None 

###### Special Cases:
I. An area size of 0000'6 causes an immediate exit with no memory tested. The Carry flag is cleared to indicate no errors. 

2. Since the routine changes all bytes in the tested area, using it to test an area that includes itself will have unpredictable results. 

Note that Case I means this routine cannot be asked to test the entire memory. Such a request would be meaningless anyway since it would require the routine to test itself. 

3. Testing a ROM causes a return with an error indication after the first occasion on which the test value differs from the memory's contents. 

here it writes the data into memory and attempts to read it back immediately for a comparison. 

###### Exit Conditions
If an error is found: 

Carry = I Address containing error in HL Test value in A 

If no error is found: Carry = 0 All bytes in test area contain 0 

###### Example
- I. Data: Base address = 0380'6 Length (size) of area = 0200'6 

Result: Area tested is the 0200'6 bytes starting at address 0380,6, that is, addresses 0380'6 through 057F '6' The order of the tests is 

**347**

---

<!-- page:361 -->
###### **348** A.RRAY OPERATIONS 

1. Write and read 0 

2. Write and read FF'6 

3. Write and read AA'6 (101010102) 

4. Write and read 55'6 (01010101 2) 

|5.Walking bit test,st
bit7.Thatis,start
(80'6)andmove th
rightforeach subs
byte.|artingwith I in
 with 100000002
eloneposition
equent testofa|
|---|---|
|TitIe
Name:|RAMtest
RAMTST|
|Purpose:|TestaRAM
1)Write
2)Write
3)Write
4)Write
5)Shift
whiIe
(read/writememory)area
alloandtest
allFFhexandtest
allAAhexandtest
all55hexandtest
asingle1througheachbit,
clearingallotherbits|
||Iftheprogramfindsanerror,itexits
immediatelywiththeCarryflagsetand
indicateswheretheerroroccurredand
whatvalueitusedinthetest.|
|Entry:|RegisterpairHL=Baseaddressoftestarea
RegisterpairDE=Sizeofareainbytes|
|Exit:|Iftherearenoerrorsthen
Carryflag=0
testareacontains0inallbytes
else
Carryflag=1
RegisterpairHL=Addressoferror
RegisterA=Expectedvalue|
|Registersused:|AF,BC,DE.HL|
|Time:|Approximately633cyclesperbyteplus
663cyclesoverhead|
|Size:|Program82bytes|

---

<!-- page:362 -->
9G RAM TEST (RAMTST) **349** 

RAMTST: ~EXIT WITH NO ERRORS IF AREA SIZE IS 0 LD A.D ~TEST AREA SIZE OR E RET Z ~EXIT WITH NO ERRORS IF SIZE IS ZERO LD B.D ~BC = AREA SIZE LD C.E ~FILL MEMORY WITH 0 AND TEST SUB A CALL FILCMP RET C ~EXIT IF ERROR FOUND ;FILL MEMORY WITH FF HEX (ALL I~S) AND TEST LD A.OFFH CALL FILCMP RET C ~EXIT IF ERROR FOUND ~FILL MEMORY WITH AA HEX (ALTERNATING I~S AND O~S) AND TEST LD A.OAAH CALL FILCMP RET C ~EXIT IF ERROR FOUND ~FILL MEMORY WITH 55 HEX (ALTERNATING O~S AND I~S) AND TEST LD A.55H CALL FILCMP RET C ~EXIT IF ERROR FOUND ~PERFORM WALKING BIT TEST. PLACE A 1 IN BIT 7 AND ~ SEE IF IT CAN BE READ BACK. THEN MOVE THE 1 TO ~ BITS 6. 5. 4. 3. 2. 1. AND 0 AND SEE IF IT CAN ~ BE READ BACK WLKLP: LD A.l0000000B ~MAKE BIT 7 1. ALL OTHER BITS 0 WLKLP1: LD (HU.A ;STORE TEST PATTERN IN MEMORY CP (HU ~TRY TO READ IT BACK SCF ~SET CARRY IN CASE OF ERROR RET NZ ~RETURN IF ERROR RRCA ~ROTATE PATTERN TO MOVE 1 RIGHT CP 10000000B JR NZ.WLKLPI ~CONTINUE UNTIL 1 IS BACK IN BIT 7 LD (HU.O ~CLEAR BYTE JUST CHECKED INC HL DEC BC ~DECREMENT AND TEST 16-BIT COUNTER LD A.B OR C JR NZ.WLKLP ~CONTINUE UNTIL MEMORY TESTED RET ~NO ERRORS (NOTE OR C CLEARS CARRY) 

WLKLP: 

WLKLP1: 

~*********************************** ,ROUTINE; FILCMP ~PURPOSE: FILL MEMORY WITH A VALUE AND TEST THAT IT CAN BE READ BACK

---

<!-- page:363 -->
###### **350** ARRAY OPERATIONS 

; ENTRY: A = TEST VALUE HL = BASE ADDRESS , BC = SIZE OF AREA IN BYTES ;EXIT: IF NO ERRORS THEN CARRY FLAG IS 0 ELSE CARRY FLAG IS 1 HL = ADDRESS OF ERROR DE = BASE ADDRESS BC = SIZE OF AREA IN BYTES ; A = TEST VALUE ;REGISTERS USED: AF,BC,DE.HL ;************************************ FILCMP: PUSH HL ;SAVE BASE ADDRESS PUSH BC ;SAVE SIZE OF AREA LD E,A ;SAVE TEST VALUE LD (HL> ,A ;STORE TEST VALUE IN FIRST BYTE DEC BC ;REMAINING AREA = SIZE - 1 LD A.B ;CHECK IF ANYTHING IN REMAINING AREA OR C LD A,E ;RESTORE TEST VALUE JR Z,COMPARE ;BRANCH IF AREA WAS ONLY 1 BYTE 

;FILL REST OF AREA USING BLOCK MOVE ; EACH ITERATION MOVES TEST VALUE TO NEXT HIGHER ADDRESS LD D,H ;DESTINATION IS ALWAYS SOURCE + 1 LD E,L INC DE LDIR ; FILL MEMORY ;NOW THAT MEMORY HAS BEEN FILLED, TEST TO SEE IF ; EACH BYTE CAN BE READ BACK CORRECTLY COMPARE: POP BC ;RESTORE SIZE OF AREA POP HL ;RESTORE BASE ADDRESS PUSH HL ;SAVE BASE ADDRESS PUSH BC ;SAVE SIZE OF VALUE ;COMPARE MEMORY AND TEST VALUE CMPLP: CPI JR NZ,CMPER ;JUMP IF NOT EQUAL JP PE,CMPLP ;CONTINUE THROUGH ENTIRE AREA ; NOTE CPI CLEARS P/V FLAG IF IT ; DECREMENTS BC TO 0 ,NO ERRORS FOUND, SO CLEAR CARRY POP BC ;BC = SIZE OF AREA . POP HL ;HL = BASE ADDRESS OR A ;CLEAR CARRY, INDICATING NO ERRORS RET ;ERROR EXIT, SET CARRY ;HL = ADDRESS OF ERROR ;A = TEST VALUE

---

<!-- page:364 -->
9G RAM TEST (RAMTST) **351** 

###### CMPER: 

POP BC ;DE = SIZE OF AREA POP DE ;BC = BASE ADDRESS SCF ,SET CARRY, INDICATING AN ERROR RET 

###### SAMPLE EXECUTION 

###### SC9G: 

|;TESTRAMFROM2000HEX
|THROUGH300FHEX
|
|---|---|
|,
SIZEOFAREA=1010
 
|HEXBYTES
|
|LD
HL,2000H
 
|;HL=BASEADDRESS
|
|LD
DE,lOlOH
 
|;DE=NUMBEROFBYTES
|
|CALL
RAMTST|;TESTMEMORY
|
||;CARRYFLAGSHOULDBE0|
|JR
SC9G|;LOOPFORMORETESTING|

END

---

<!-- page:365 -->
9H 

###### **Jump Table** (JTAB) 

Transfers control to an address selected from a table according to an index. The addresses are stored in the usual Z80 format (less significant byte first), starting at address JMPTAB. The size of the table (number of addresses) is a constant, LENSUB, which must be less than or equal to 128. If the index is greater than or equal to LENSUB, the program returns control immediately with the Carry flag set to 1. 

_Procedure:_ The program first checks if the index is greater than or equal to the size of the table (LEN SUB). If it is, the program returns control with the Carry flag set. If it is not, the program obtains the starting address of the appropriate subroutine from the table and jumps to it. 

###### Entry Conditions
Index in A 

###### Registers Used: AF
**Execution Time:** 117 cycles overhead, besides the time required to execute the actual subroutine 

**Program Size:** 21 bytes plus 2 • LEN SUB bytes for the table of starting addresses, where LENSUB is the number of subroutines 

**Data Memory Required:** None 

**Special Case:** Entry with an index greater than or equal to LEN SUB causes an immediate exit with the Carry flag set to I. 

###### Exit Conditions
If (A) is greater than LENSUB, an immediate return with Carry = 1. Otherwise, control is transferred to the appropriate subroutine as if an indexed call had been performed. The return address remains at the top of the stack. 

###### Example
- I. Data: LENSUB (size of subroutine table) = 03 Table consists of addresses SUBO, SUB I, and SUB2. 

- Index = (A) = 02 

   - Result: Control transferred to address SUB2 (PC= SUB2) 

**352**

---

<!-- page:366 -->
9H JUMP TABLE (JTAB) **353** 

|Title
Name:|Jumptable
JTAB|
|---|---|
|Purpose:|Givenanindex,jumptothesubroutinewith
thatindexinatable.|
|Entry:|RegisterAisthesubroutinenumber(0to
LENSUB-l,thenumberofsubroutines)
LENSUBmust belessthanorequalto
128.|
|Exit:|Iftheroutinenumberisvalidthen
executetheroutine
else
Carryflag=1|
|Registersused:|AF|
|Time:|117cyclesplusexecutiontimeofsubroutine|
|Size:|Program21bytesplussizeoftable(2*LENSUB)|

;EXIT WITH CARRY SET IF ROUTINE NUMBER IS INVALID ; THAT IS, IF IT IS TOO LARGE FOR TABLE OLENSUB - 1) 

JTAB: 

|CP
CCF
RET|LENSUB
C|;COMPAREROUTINENUMBER,TABLESIZE
;COMPLEMENTCARRYFORERRORINDICATOR
;RETURNIFROUTINENUMBERTOOLARGE
;WITHCARRYSET|
|---|---|---|
|;INDEX
;LEAVE
FOR
PUSH
|INTOTABLEOF 
REGISTERPAIRS
PASSINGPARAME
HL
|WORD-LENGTHADDRESSES
UNCHANGEDSOTHEYCANBEUSED
TERS
;SAVEHL
|
|ADD
LD
|A,A
HL,JMPTAB
|;DOUBLEINDEXFORWORD-LENGTHENTRIES
;INDEXINTOTABLEUSING8-BIT
|
|ADD
|A,L
|;ADDITIONTOAVOIDDISTURBING
|
|LD
LD
|L,A
A,O
|;ANOTHERREGISTERPAIR|
|ADC
|A,H
||
|LD|H,A|;ACCESSROUTINEADDRESS|

;OBTAIN ROUTINE ADDRESS FROM TABLE AND TRANSFER CONTROL TO IT, LEAVING ALL REGISTER PAIRS UNCHANGED

---

<!-- page:367 -->
**354** ARRAY OPERATIONS 

||LD
INC|A,(HU
HL|;MOVEROUTINEADDRESSTOHL|
|---|---|---|---|
||LD|H,(HU||
||LD
EX|L,A
(SP),HL|;RESTOREOLDHL,PUSHROUTINEADDRESS|
||RET||;JUMPTOROUTINE|
|LENSUB|EQU|3|;NUMBEROFSUBROUTINESINTABLE|
|JMPTAB:|||;JUMPTABLE|
||DW|SUBO|;ROUTINE(J|
||DW|SUB1|
;ROUTINE1|
||DW|SUB2|;ROUTINE2|
||;THREE|TESTSUBROUTINES|FORJUMPTABLE|
|SUBO:||||
||LD
RET|A,1|;TESTROUTINE0SETS(A)
1|
|SUB1 :|LD
RET|A,2|;TESTROUTINE1SETS(A)=2|
|SUB2:||||
||LD
RET|A,3|;TESTROUTINE2SETS(A)
3|
||SAMPLE|EXECUTION:||
|SC9H:|SUB|A|;EXECUTEROUTINE0|
||CALL|JTAB|;AFTEREXECUTION,(A)=1|

---

<!-- page:368 -->
9H JUMP TABLE (JTAB) **355** 

|LD|A,1|;EXECUTEROUTINE1||
|---|---|---|---|
|CALL|JTAB|;AFTEREXECUTION,(A)=|2|
|LD|A,2|,EXECUTEROUTINE2||
|CALL
LD|JTAB
A,3|;AFTEREXECUTION,(A)
;EXECUTEROUTINE3|3|
|CALL|JTAB|;AFTEREXECUTION,CARRY|1|
|JR|SC9H|;LOOPFORMORETESTS||
|END||||

---

<!-- page:369 -->
10A 

###### **Read a Une from a Terminal** (RDLlNE) 

Reads a line of ASCII characters ending with a carriage return and saves them in a buffer. Defines the control characters Control H (08 hex), which deletes the latest character, and Control X (18 hex), which deletes the entire line. Sends a bell character (07 hex) to the terminal if the buffer overflows. Echoes each character placed in the buffer. Echoes non-printable characters as an up arrow or caret (A) followed by the printable equivalent (see Table 10-1). Sends a new line sequence (typically carriage return, line feed) to the terminal before exiting. 

RDLINE assumes the following system-dependent subroutines: 

1. RDCHAR reads a character from the terminal and puts it in the accumulator. 

2. WRCHAR sends the character in the accumulator to the terminal. 

3. WRNEWL sends a new line sequence to the terminal. 

These subroutines are assumed to change all user registers. 

RDLINE is an example of a terminal input handler. The control characters and _110_ subroutines in a real system will, of course, be computerdependent. A specific example in the listing is for a computer running the CP _I_ M operating system with a standard Basic Disk Operating System (BDOS) accessed by calling memory address 0005 16 , Table 10-2 lists commonly used CP _1M_ BDOS functions. For more information on CP / M, see _Osborne CP/M User Guide,_ Second Edition by Thorn Hogan (Berkeley: Osborne _I_ McGraw-Hill, 1982). 

_Procedure:_ The program starts the loop by reading a character. If the character is a carriage 

###### **Registers Used:** AF, BC, DE, HL 

**Execution Time:** Approximately 162 cycles to place an ordinary character in the buffer, not including the execution time of RDCHAR or WRCHAR 

**Program Size:** 148 bytes 

###### **Data Memory Required:** None 

###### Special cases:
I. Typing Control H (delete one character) or Control X (delete the entire line) when the buffer is empty has no effect. 

2. The program discards an ordinary character received when the buffer is full, and sends a bell character to the terminal (ringing the bell). 

return, the program sends a new line sequence to the terminal and exits. Otherwise, it checks for the special characters Control H and Control X. If the buffer is not empty, Control H makes the program decrement the buffer pointer and character count by 1 and send a backspace string (cursor left, space, cursor left) to the terminal. Control X makes the program delete characters until it empties the buffer. 

If the character is not special, the program determines whether the buffer is full. If it is, the program sends a bell character to the terminal. If not, the program stores the character in the buffer, echoes it to the terminal, and increments the character count and buffer pointer. 

Before echoing a character or deleting one from the display, the program must determine whether the character is printable. If it is not (that is, it is a non-printable ASCII control character), the program must display or delete two characters, the control indicator (up arrow or caret) and the printable equivalent (see Table 10-1). Note, however, that the character is stored in its non-printable form. 

**356**

---

<!-- page:370 -->
10A READ A LINE FROM A TERMINAL (RDLlNE) **357** 

**Table 10-1:** ASCII Control Characters and Printable Equivalents 

|**Name**|**HexValue**|**Printable**
**Equivalent**|**Name**|**HexValue**|**Printable**
**Equivalent**|
|---|---|---|---|---|---|
|NUL|00|Control@|DLE|10|Control P|
|SOH|**01**|Control A|DCI|II|Control Q|
|STX|02|Control B|DC2|12|Control R|
|ETX|03|Control C|DC3|I3|Control S|
|EOT|04|Control D|DC4|14|Control T|
|ENQ|05|Control E|NAK|15|Control U|
|ACK|06|Control F|SYN|16|Control V|
|BEL|07|Control G|ETB|17|Control W|
|BS|08|Control H|CAN|18|Control X|
|HT|09|Control I|EM|19|Control Y|
|LF|OA|Control J|SUB|**IA**|Control Z|
|VT|OB|Control K|ESC|**IB**|Control [|
|FF|OC|Control L|FS|lC|Control..-|
|CR|OD|Control M|GS|1D|Control]|
|SO|OE|Control N|RS|IE|ControlA|
|SI|OF|Control0|VS|IF|Control-|

**Table 10-2:** BDOS Functions for CP / M 2.0 

|**Function**
**Number**
**(Decimal in**
**RegisterC)**|**Function**
**Name**|**Input**
**Parameters**|**Output**
**Parameters**|
|---|---|---|---|
|0|System Reset|None|None|
|I|Console Input|None|A = ASCII character|
|2|Console Output|E=ASCII character|None|
|3|Reader Input|None|A = ASCII character|
|4|Punch Output|E = ASCII character|None|
|5|List Output|E = ASCII character|None|
|6|Direct Console Input|E = FFl6|A = ASCII characteror00
if no characterisavailable|
|6|Direct ConsoleOutput|E = ASCII character|None|
|7|GetI/OByte|None|A=IOBYTE|
|8|SetI/OByte|E=IOBYTE|None|
|9|Print String|DE= String Address|None|
|10|Read Console Buffer|DE= Buffer Address|(Datain buffer)|
|II|Get Console Status|None|A =00(no character)orA =
FFl6 (character ready)|

---

<!-- page:371 -->
**358** INPUT/OUTPUT 

###### Entry Conditions
Base address of buffer in HL Length (size) of buffer in bytes in A 

###### Exit Conditions
Number of characters in the buffer in A 

###### Examples
1. Data: Line from keyboard is 'ENTERcr' Result: Character count = 5 (line length) Buffer contains 'ENTER' 

   - 'ENTER' is sent to terminal, followed by a new line sequence (typically either carriage return, line feed or just carriage return). 

   - Note that the 'cr' (carriage return) character does not appear in the buffer. 

2. Data: Line from keyboard is 'DMcontrolHNcontrol XENTETcontrolHRcr' 

Result: Character count = 5 (length of final line) Buffer contains 'ENTER' 

   - 'D MBackspaceStringNBackspaceStringBackspaceStringENTETBackspaceStringR' is sent to terminal, followed by a new line sequence. The Backspace String deletes a character from the screen and moves the cursor left one space. 

What has happened is 

a. The operator types 'D', 'M'. 

b. The operator sees that 'M' is wrong (it should be 'N'), types Control H to delete it, and types 'N'. 

c. The operator then sees that the initial 'D' is also wrong (it should be 'E'). Since the error is not in the latest character, the operator types Control X to delete the entire line, and then types 'ENTET'. 

d. The operator sees that the second 'T' is wrong (it should be 'R'), types Control H to delete it, and types 'R'. 

e. The operator types a carriage return to end the line. 

- The sequence of operations is as follows: 

|Character
Typed|Initial
Buffer|Final
Buffer|Sentto
Terminal|
|---|---|---|---|
|D|Empty|'D'|D|
|M|'D'|'DM'|M|
|Control H|'DM'|'D'|Backspace string|
|N|'D'|'DN'|N|
|Control X|'DN'|Empty|2 Backspace strings|
|E|Empty|'E'|E|
|N|'E'|'EN'|N|
|T|'EN'|'ENT'|T|
|E|'ENT'|'ENTE'|E|
|T|'ENTE'|'ENTET'|T|
|Control H|'ENTET'|'ENTE'|Backspace string|
|R|'ENTE'|'ENTER'|R|
|cr|'ENTER'|'ENTER'|New line string|

---

<!-- page:372 -->
10A READ A LINE FROM A TERMINAL (RDLlNE) **359** 

|Title|Readline|
|---|---|
|Name:|RDLINE|
|Purpose:|ReadcharactersfromCPIMBDOSCON:device
untilcarriagereturnencountered.Allcontrol
|
||charactersbutthefollowingareplacedinthe
bufferanddisplayedastheequivalentprintable;
ASCIIcharacterprecededby acaret.
|
||ControlH:deletelastcharacter
|
||ControlX:deleteentireline|
|Entry:|RegisterpairHL=Baseaddressofbuffer
|
||RegisterA=Lengthofbufferinbytes|
|Exit:|RegisterA=Numberofcharactersinbuffer|
|Registersused:|AF.BC.DE.HL|
|Time:
Size:|Notapplicable
Program148bytes|

||~EQUA
|TES
||
|---|---|---|---|
|BELL
BSKEY
|EQU
EQU
|07H
08H
|:BELLCHARACTER(RINGSBELLONTERMINAL)
;BACKSPACEKEYBOARDCHARACTER
|
|CR
|EQU
|ODH·
|;CARRIAGERETURNFORCONSOLE
|
|CRKEY
|EQU
|ODH
|;CARRIAGERETURNKEYBOARDCHARACTER
|
|CSRLFT
|EQU
|08H
|;MOVECURSORLEFTFORCONSOLE
|
|DELKEY
|EQU
|18H
|;DELETELINEKEYBOARDCHARACTER
|
|LF
|EQU
|OAH
|;LINEFEEDFORCONSOLE
|
|SPACE
|EQU
|20H
|;SPACECHARACTER
|
|UPARRW|EQU|5EH|:UP·ARROWORCARETUSEDASCONTROLINDICATOR|
|SDOS
|EQU
|0005H|:BDOSENTRYPOINT
|
|DIRIO
|EQU
|6|:BDOSDIRECT_1/0_FUNCTION
|
|PSTRG
|EQU
|9|:BDOSPRINTSTRINGFUNCTION
|
|STERM|EQU|~$"|;CP/M'STRINGTERMINATOR|
|RDLINE:||||
||LD|C.A|:C=BUFFERLENGTH
:HL=BUFFERPOINTER|

;INITIALIZE CHARACTER COUNT TO ZERO 

|INIT:||||
|---|---|---|---|
||LD|B.O|;CHARACTERCOUNT=0|
||:READ|CHARACTERSUNTIL|ACARRIAGERETURNISTYPED|

---

<!-- page:373 -->
###### **360** INPUT/OUTPUT 

|RDLOOP:|CALL|RDCHAR
:READCHARACTERFROMKEYBOARD-
NOECHO|
|---|---|---|
||:CHECK
CP
JR|FORCARRIAGERETURN.EXITIFFOUND
CRKEY
Z.EXITRD
:ENDOFLINEIFCARRIAGERETURN|
||;CHECK
CP|FORBACKSPACEANDDELETECHARACTERIFFOUND
BSKEY|
||.JR
CALL
**.** JR|NZ.RDLPl
BACKSP
RDLOOP
;BRANCHIFNOTBACKSPACE
;IFBACKSPACE,DELETEONECHARACTER
;THENSTARTREADLOOPAGAIN|
|RDLPl:|;CHECK|FORDELETELINECHARACTERANDEMPTYBUFFERIFFOUND|
|
DELl|CP
JR|DELKEY
NZ.RDLP2
;BRANCHIFNOTDELETELINE|
|:|CALL|BACKSP
;DELETEACHARACTER|
||.JR
•..JR|NZ,DEll
RDLOOP
;CONTINUEUNTILBUFFEREMPTY
:THISACTUALLYBACKSUPOVEREACH
CHARACTERRATHERTHANJUSTMOVING
UPALINE|
||;NOTA
CHECK
: IFF
;IFN|SPECIALCHARACTER
 IFBUFFERISFULL
ULL,RINGBELLANDCONTINUE
OTFULL.,STORECHARACTERANDECHO|
|RDLP2:|||
||LD|E,A
;SAVECHARACTER|
||LD|A,B
;ISBUFFERFULL?|
||CP|C
;COMPARECOUNTANDBUFFERLENGTH|
||JR
|C,STRCH
;JUMPIFBUFFERNOTFULL|
||LD
|A.BELL.
 
;FULL,RINGTHETERMINAL~SBELL|
||CALL|WRCHAR|
||JR|RDLOOP
:THENCONTINUETHEREADLOOP|
||;BUFFER|NOTFULL.STORECHARACTER|
|STRCH:|||
||LD|A.E
;GETCHARACTERBACK|
||LD|(HU,A
 
;STORECHARACTERINBUFFER|
||INC|HL
:INCREMENTBUFFERPOINTER|
||INC|B
;INCREMENTCHARACTERCOUNT|
||:IFCH
;UPA
|ARACTERISCONTROL,THENOUTPUT
RROWFOLLOWEDBYPRINTABLEEQUIVALENT
 
|
||CP
|SPACE
;CONTROLIFLESSTHANSPACE(20HEX)
 
|
||JR|NCPRCH
;JUMPIF APRINTABLECHARACTER|
||
PUSH|,
    
AF
;SAVECHARACTER|
||
LD|
A,UPARRW
;WRITEUPARROWORCARET|
||CALL|
 
WRCHAR|
||POP
|AF
;RECOVERCHARACTER
 
|
||ADD|A.40H
;CHANGETOPRINTABLEFORM|
|PRCH:|CAl.L|
WRCHAR
;ECHOCHARACTERTOTERMINAL|
||JR|
RDL.OOP
;THENCONTINUEREADLOOP|

---

<!-- page:374 -->
10A READ A LINE FROM A TERMINAL (RDLlNE) **361** 

|EXITRD:|:EXIT
;SEND
:GETL|NEWLINESEGlUENCE(USUALLYCR.LF)TOTERMINAL
ENGTHOFLINE|
|---|---|---|
||CALL
LD
RET|WRNEWL
A.B
;SENDNEWLINESEQUENC.E
;LINELENGTH=CHARACTERCOUNT|
|RDCHAR:|~*.*~
;ROUTI
:PURP
;ENTR
;EXIT:
;REGIS
;*****
|.***~.*****.*****w*******~***************
NE:RDCHAR
OSE:READCHARACTERBUTDONOTECHOTOCONSOLE
Y:NONE
 
REGISTERA=CHARACTER
TERSUSED:ALLEXCEPTBe:,HL
***********************************
 
|
||PUSH
PUSH|HL
Be
:SAVEBC.HL|
|RDWAIT:|;WAIT|FORCHARACTERFROMCONSOLE|
||LD
LD|c:.DIRIO
E,OFFH
;DIRECTCONSOLEI/O
;INDICATEINPUT|
||CALL|BDOS
;READCHARACTERFROMCONSOLE|
||OR
**.** ..IR|A
Z.RDWAIT
;LOOPIFNOCHARACfER(A=0)|
||POP
POP|DE
HL
;RESTOREBC,HL|
||RET|:RETURNWITHCHARACTERINREGISTERA|
|WRCHAR:|;*****
;ROUTI
:PURPO
:ENTRY
;EXIT:
;REGIS
;*****|************************************
NE:WRCHAR
SE:WRITECHARACTERTOCONSOLE
:REGISTERA=CHARACTER
 
NONE
TERSUSED:ALLEXCEPTBC.HL
*********************************.**|
||PUSH
PUSH|HL
BC.
;SAVEBC,HL|
||;WRITE|
ACHARACTER|
||LD|C,DIRIO
;DIRECTCONSOLE1/0|
||LD
CALL|E.A
BDOS
:INDICATEOUTPUT-
CHARACTERINE
;WRITECHARACTERONCONSOLE|
||POP
|Be
 
:RESTOREBC.HL|
||POP
RET|HL|

:****************************************** ; ROUT! NE: WRNEWL ; PURPOSE: ISSUE NEW LINE SEQUENCE TO CONSOLE

---

<!-- page:375 -->
**362** INPUT/OUTPUT 

NORMALLY, THIS IS A CARRIAGE RETURN AND LI NE FEED, BUT SOME COMPUTERS REtlU I RE ONLY A CARRIAGE RETURN. :ENTRY: NONE : EXIT: NONE ;REGISTERS USED: ALL EXCEPT BC,HL :~~~~****~~~~~~~~**~~*~~~*~~~~~~~~~~~~~~*-*~* WRNEWL: PUSH HL ;SAVE BC,HL PUSH Be ; SEND NEW LINE STRING TO CONSOLE LD DE,NLSTRG :POINT TO NEW LINE STRING CALL WRSTRG ;SEND STRING TO CONSOLE POP BC POP HL RET NLSTRG: DB CR.LF,STERM ;NEW LINE STRING : NOTE: STERM ($) IS CPIM TERMINATOR :~*-*-*-*-*-~~*-*-*-~~~ •• ~.~~~ ••••••••• ~~.~~ ••• ~. ;ROUTINE: BACKSP ; PURPOSE: PERFORM A DESTRUCTIVE BACKSPACE :ENTRY: B = NUMBER OF CHARACTERS IN BUFFER HL = NEXT AVAILABLE BUFFER ADDRESS :EXIT: IF NO CHARACTERS IN BUFFER Z = 1 ELSE Z = 0 ; CHARACTER REMOVED FROM BUFFER ;REGISTERS USED: ALL EXCEPT C, HL :.~ ••••••••••••••• *-•••• *-*-.*-•• *-*-*-~*-*-•• *-.* BACKSP: :CHECK FOR EMPTY BUFFER LD A,B ; TEST NUMBER OF CHARACTER:::. OR A RET Z :EXIT IF BUFFER EMPTY ;OUTPUT BACKSPACE STRING : TO REMOVE CHARACTER FROM DISPLAY DEC HL :DECREMENT BUFFER POINTER PUSH HL ;SAVE BC, HL PUSH Be LD A. (HL) : GET CHARACTER CP 20H :IS IT A CONTROL? .,JR NC, BS 1 : NO, BRANCH, DELETE ONLY ONE CHARACTER LD DE, B!3!:HRG : YES, DELETE 2 CHARACTERS (UP ARF<OW AND PR I NT ABLE EQU I VALENT) CALL WRSTRG :WRITE BACKSPACE STRING 8S1: L.D DE,BSSTRG CALL WRSTRG ;WRITE BACKSPACE STRING POP BC :RESTORE Be, HL. POP HL

---

<!-- page:376 -->
10A READ A LINE FROM A TERMINAL (RDLlNE) **363** ;DECREMENT CHARACTER COUNT BY 1 DEC B ; ONE LESS CHARACTER IN BUFFER RET ;DESTRUCTIVE BACKSPACE STRING FOR CONSOLE ;MOVES CURSOR LEFT. PRINTS SPACE OVER CHARACTER. MOVES ; CURSOR LEFT ;NOTE: STERM ($) IS CP/M STRING TERMINATOR BSSTRG: DB CSRLFT,SPACE,CSRLFT,STERM :********************************* ;ROUTINE: WRSTRG : PURPOSE: OUTPUT STRING TO CONSOLE ; ENTRY: HL = BASE ADDRESS OF STRING ;EXIT: NONE ;REGISTERS USED: ALL EXCEPT Be :********************************* 

###### WRSTRG: 

||PUSH
LD
CALL
POP
RET|BC
C,PSTRG
BDOS
BC|;SAVEBC
;FUNCTIONISPRINTSTRING
;OUTPUTSTRINGTERMINATEDWITH$ ;RESTOREBC|
|---|---|---|---|
||SAMPLE
;EQUAT
|EXECUTION:
ES
||
|PROMPT|EQU|."'?"|:OPERATORPROMPT=QUESTIONMARK|
|SC10A:|;READ|LINEFROMCONSOLE||
||LD
CALL|A,PROMPT
WRCHAR|;OUTPUTPROMPT(?)|
||LD|HL,INBUFF|;HL=INPUTBUFFERADDRESS|
||LD
CALL|A,LINBUF
RDLINE|;A=BUFFERLENGTH
;READALINE
|
||OR|A
|;TESTLINELENGTH
|
||.JR|Z,SC10A|;NEXTLINEIFLENGTHIS0|
||;ECHO
|LINETOCONSOLE
||
||LD|BrA|;SAVENUMBEROFCHARACTERSINBUFFER
|
|TLOOP:|LD|HL,INBUFF|;POINTTOSTARTOFBUFFER|
||LD
CALL|A.(HU
WRCHAR|;OUTPUTNEXTCHARACTER|
||INC|HL|;INCREMENTBUFFERPOINTER|
||D.JNZ|TLOOP|;DECREMENTCHARACTERCOUNT|
||||:CONTINUEUNTILALLCHARACTERSSENT|
||CALL|WRNEWL|;THENENDWITHCR,LF|
||.JR|SC10A||

TLOOP:

---

<!-- page:377 -->
**364** INPUT/OUTPUT 

: DATA SECTION LINBUF EQU 16 ,LENGTH OF INPUT BUFFER INBUFF: DS LINBUF : INPUT BUFFER 

END

---

<!-- page:378 -->
###### **Write a Une to an Output Device** (WRLlNE) 

10B 

W rites characters until it empties a buffer with given length and base address. Assumes the system-dependent subroutine WRCHAR, which sends the character in the accumulator to the output device. 

WRLlNE is an example of an output driver. The actual I/O subroutines will, of course, be computer-dependent. A specific example in the listing is for a CP/M-based computer with a standard Basic Disk Operating System (BDOS) accessed by calling address 0005 16, 

_Procedure:_ The program exits immediately if the buffer is empty. Otherwise, it sends characters 

**Registers Used:** AF, BC, DE, HL 

**Execution nme:** 18 cycles overhead plus 43 cycles per byte besides the execution time of subroutine WRCHAR 

**Program Size:** 22 bytes 

**Data Memory Required:** None 

**Special case:** An empty buffer causes an immediate exit with nothing sent to the output device. 

to the output device one at a time until it empties the buffer. The program saves all temporary data in memory rather than in registers to avoid dependence on WRCHAR. 

###### Entry Conditions
###### Exit Conditions
Base address of buffer in HL 

None 

Number of characters in the buffer in A 

###### Example
I. Data: N umber of characters = 5 Buffer contains 'ENTER' Result: 'ENTER' sent to the output device 

Tit Ie Write line Name: WRLlNE 

**365**

---

<!-- page:379 -->
###### **366** INPUT/OUTPUT 

|Purpose:||Writecharacters|toCPIMBOOSCON:device|
|---|---|---|---|
|Entry:||RegisterpairHL
RegisterA=Num|=Baseaddressofbuffer
berofcharactersinbuffer|
|Exit:||None||
|Registers|used:|All||
|Time:||Notapplicable||
|Size:||Program 22bytes||

|BOOS
DIRIO|;EQUA
EQU
EQU|TES
0005H
6|;BDOSENTRYPOINT
;BDOSDIRECT_1/0_FUNCTION|
|---|---|---|---|
|WRLINE:|;EXIT
OR
RET
LO|IMMEDIATELY
A
Z
B,A|IF
BUFFERISEMPTY
;TESTNUMBEROFCHARACTERS
;RETURNIFBUFFEREMPTY
;B=COUNTER
;HL=BASEADDRESSOFBUFFER|
|WRLLP:|;LOOP
LD
CALL
INC
D.JNZ
RET|SENDINGCHA
A,(HU
WRCHAR
HL
WRLLP|RACTERSTOOUTPUTDEVICE
;GETNEXTCHARACTER
;SENDCHARACTERTOOUTPUTDEVICE
;INCREMENTBUFFERPOINTER
;DECREMENTCOUNTER
;CONTINUEUNTILALLCHARACTERSSENT|

;***************************************** ; ROUTINE: WRCHAR ; PURPOSE: WRITE CHARACTER TO OUTPUT DEVICE ; ENTRY: REGlSTER A = CHARACTER ;EXIT: NONE ;REGISTERS USED: AF,DE ;***************************************** 

###### WRCHAR: 

|PUSH
PUSH|HL
Be|;SAVEBC,HL|
|---|---|---|
|LD|C,DIRIO|; D IRECl'1_10_FUNCTION|
|LD
CALL|E,A
BDOS|;CHARACTERINREGISTER
;OUTPUTCHARACTER
E|
|POP
POP
RET|BC
HL|:RESTOREBC,HL|

---

<!-- page:380 -->
10B WRITE A LINE TO AN OUTPUT DEVICE (WRLlNE'l **367** 

||SAMPLE|EXECUTION:||
|---|---|---|---|
|RCBUF|EQU
;BDOS
THE
B
B
B|10
READCONSOLEBUFF
FOLLOWINGBUFFER 
YTE0
:BUFFER 
YTE1:NUMBER 
YTE2ON:ACTUAL|;BDOSREADCONSOLEBUFFERFUNCTION
ERFUNCTIONUSES
FORMAT:
LENGTH(MAXIMUMNUMBEROFCHARACTERS)
OFCHARACTERSREAD(LINELENGTH)
CHARACTERS|
||;CHARA
|CTEREQUATES
||
|CR
LF
|EQU
EQU
|ODH
OAH|;CARRIAOERETURNFORCONSOLE
;LINEFEEDFORCONSOLE
|
|PROMPT|EQU|~?~|;OPERATORPROMPT=QUESTIONMARK|
|SCIOB:|;READ|LINEFROMCONSOLE||
||LD
CALL
|A,PROMPT
WRCHAR
|;OUTPUTPROMPT(?)
|
||LD
LD
CALL
LD
CALL|DE,INBUFF
C.RCBUF
BDOS
A,LF
WRCHAR|;POINTTOINPUTBUFFER
;BDOSREADLINEFUNCTION
;READLINEFROMCONSOLE
;OUTPUTLINEFEED|
||;WRITE
|LINETOCONSOLE
||
||LD
LD
INC
CALL
LD
LD
CALL|HL,INBUFF+l
A,M
HL
WRLINE
HL,CRLF
A.2
WRLINE|;POINTATLENGTHBYTERETURNEDBYCP/M
;GETLENGTHOFLINE
;POINTTOFIRSTDATABYTEOFINBUFF
;WRITELINE
;OUTPUTCARRIAGERETURN,LINEFEED
;LENGTHOFCRLFSTRING
;WRITECRLFSTRING|
||JR|SClOe|;CONTINUE|
||;DATA|SECTION||
|CRLF:
LINBUF
INBUFF:|
DB
EQU
DB
DS
END|CR,LF
10H
LINBUF
LINBUF|;CARRIAGERETURN.LINEFEED
;LENGTHOFINPUTBUFFER
;LENGTHOFINPUTBUFFER
;DATABUFFER|

---

<!-- page:381 -->
###### CRC-16 Checking and Generation
(ICRC:16,CRC:16,GCRC:16 ) 

10C 

Generates a 16-bit cyclic redundancy check (CRC) based on the IBM Binary Synchronous Communications protocol (BSC or Bisync). Uses the polynomial XI6 + XIS + X2 + 1. Entry. point ICRCl6 initializes the CRC to 0 and the polynomial to the appropriate bit pattern. Entry point CRCI6 combines the previous CRC with the CRC generated from the current data byte. Entry point GCRCI6 returns the CRe. 

_Procedure:_ Subroutine ICRCl6 initializes the CRC to 0 and the polynomial to a I in each bit position corresponding to a power of X present in the formula. Subroutine CRCI6 updates the CRC for a data byte. It shifts both the data and the CRC left eight times; after each shift, it EXCLUSIVE-ORs the CRC with the polynomial if the EXCLUSIVE-OR of the data bit and the CRC's most significant bit is 1. Subroutine CRCI6 leaves the CRC in memory locations CRC (less significant byte) and CRC+ I (more 

###### Registers Used:
- I. ICRCI6: HL 

2. CRCI6: None 

3. GCRCI6: HL 

###### Execution Time:
- I. ICRCI6: 62 cycles 

2. CRCI6: 148 cycles overhead plus an average of 584 cycles per data byte, assuming that the previous CRC and the polynomial must be EXCLUSIVE-ORed in half of the iterations 

3. GCRCI6: 26 cycles 

###### Program Size:
- I. ICRCI6: 13 bytes 

2. CRCI6: 39 bytes 

3. GCRCI6: 4 bytes 

- **Data Memory Required:** 4 bytes anywhere in RAM for the CRC (2 bytes starting at address CRC) and the polynomial (2 bytes starting at address PLY) 

significant byte). Subroutine GCRCI610ads the CRC into HL. 

###### Entry Conditions
###### Exit Conditions
1. ICRCI6: none 

2. CRCI6: data byte in A, previous CRC in memory locations CRC (less significant byte) and CRC + I (more significant byte), CRC polynomial in memory locations PLY (less significant byte) and PLY + I (more significant byte) 

3. GCRCI6: CRC in memory locations CRC (less significant byte) and CRC + I (more significant byte) 

I. ICRCI6: 0 (initial CRC value) in memory locations CRC (less significant byte) and CRC+ I (more significant byte), CRC polynomial in memory locations PLY (less significant byte) and PLY + I (more significant byte) 

2. CRCI6: CRC with current data byte included in memory locations CRC (less significant byte) and CRC+I (more significant byte) 

3. GCRCI6: CRC in HL 

**368**

---

<!-- page:382 -->
10C CRC-16 CHECKING AND GENERATION (1CRC16, CRC16, GCRC16) **369** 

###### Examples
- I. Generating a CRC 

- a. Call ICRC16 for initialization and to start the CRC at O. 

- b. Call CRC16 repeatedly to update the CRC for each data byte. 

- c. Call GCRC16 to obtain the final CRe. 

2. Checking a CRC 

- a. Call ICRC16 for initialization and to start the CRC at O. 

- b. Call CRC 16 repeatedly to update the CRC for each data byte (including the stored CRC) for checking. 

- c. Call GCRC16 to obtain the final CRC; it will be 0 if there were no errors. 

Note that only ICRCl6 depends on the particular CRC polynomial used. To change the polynomial, simply change the data ICRC16 loads into 

memory locations PLY (less significant byte) and PLY+ 1 (more significant byte). 

###### REFERENCE
J.E.McNamara. _Technical Aspects of Data Communications,_ 2nd ed. Billerica, Mass.: Digital Press, 1982. This book contains explanations of CRC and communications protocols. 

|Title
Name:|Generat
CRC16|eCRC-16|
|---|---|---|
|Put"pose:|Generat
Synchro
basedo
toin|ea16-bitCRCbasedonIBM'sBinary
nousCommunicationsprotocol.TheCRCis
nthepolynomial:
dicates"tothepower")
X"16+X"15+X"2+1|
||Togene
1)
2)|ratea CRC:
CallICRC16toinitializetheCRC
polynomialandcleartheCRe.
CallCRC16foreachdatabyte.|
||3)|CallGCRC16toobtaintheeRe.
Itshouldthenbeappendedtothedata,
highbytefirst.|

---

<!-- page:383 -->
**370** INPUT/OUTPUT 

||TocheckaCRC:||
|---|---|---|
||1)
CallICRC16toinitializetheCRC.
||
||2)
CallCRC16foreachdatabyteand
the2bytesofCRCpreviouslygenerated
3)
CallGCRC16toobtaintheCRC.Itwill
bezeroifnoerrorsoccurred.|;
.;|
|Entry:|ICRC16 -
None||
||CRC16
- RegisterA=Databyte||
||
GCRC16- None||
|Exit:|ICRC16 - CRC,PLYinitialized
CRC16
-
CRCupdated||
||GCRC16-
HL=CRe||
|Registersused:|None||
|Time:|148cyclesoverheadplusanaverageof584
cyclesperbyte,assumingthathalfthe
||
||iterationsrequireEXCLUSIVE-ORingtheCRC
andthepolynomial.||
|Size:|Program56bytes
||
||Data
4bytes||

CRC16: 

|,SAVEREGISTERS|
|---|
|PUSH
AF
|
|PUSH
Be|
|PUSH
DE|
|PUSH
HL|

||,LOOP|
THROUGHEACHBIT|
GENERATINOTHECRe|
|---|---|---|---|
||LD
|B,8
|;8BITSPERBYTE
|
||LD
|DE,(PLY)
|;GETPOLYNOMIAL
|
|CRCLP:|LD
|HL,(CRC)
|;GETCURRENTCRCVALUE
|
||LD
|C,A
|,SAVEDATAC
|
||AND
|10000000B|;GETBIT7OFDATA
     
|
||XOR
LD
|H
H,A
|;EXCLUSIVE·-"ORBIT7WITHBIT 15OF
   
CRG|
||ADD
|HL,HL
|;SHIFTCReLEFT
|
||JR|NC,CRCLP1|;JUMPIFBIT7OFEXCLUSIVE-ORWAS
0|
||;BIT
 
|7WAS1,
 
SOEXCLU|SIVE-ORCRCWITHPOLYNOMIAL
|
||LD
|A,E|,GETLOWBYTEOFPOLYNOMIAL|
||XOR
LD
|L
L,A
|,EXCLUSIVE-ORWITHLOWBYTEOFeRG
|
||LD
|A,D|;GETHIGHBYTEOFPOLYNOMIAL|
||XOR
LD|H
H,A|,EXCLUSIVE-ORWITHHIGHBYTEOFCRG|

---

<!-- page:384 -->
10C CRC-16 CHECKING AND GENERATION (1CRC16, CRC16, GCRC16) **371** 

CRCLP1 : 

LD A,C ;RESTORE DATA RLA ;SHIFT NEXT DATA BIT TO BIT 7 D.JNZ CRCLP ;DECREMENT BIT COUNTER . ; . JUMP IF NOT THROUGH 8 BITS LD (CRC),HL ;SAVE UPDATED CRC ;RESTORE REGISTERS AND EXIT POP HL POP DE POP BC POP AF RET 

ICRC16: 

GCRe16: 

CRC: PLY: 

;***************************************** : ROUTINE: ICRC1c. ; PURPOSE: INITIALIZE CRC AND PLY ; ENTRY: NONE ;EXIT: CRC AND POLYNOMIAL INITIALIZED ;REGISTERS USED: HL ;****************************************** LD HL,O ;eRe = ° LD (CRC),HL LD HL,0800SH ;PLY = 800SH LD (PLY).HL ;800SH IS FOR XA16+XA1S+XA2+1 ;A 1 IS IN EACH BIT POSITION ; FOR WHICH A POWER APPEARS IN ; THE FORMULA (BITS 0, 2, AND 1S) RET ;******************************************* ; ROUTINE: GCRC16 ; PURPOSE: GET CRC VALUE ; ENTRY: NONE ;EXIT: REGISTER PAIR HL = CRe VALUE ;REGISTERS USED: HL ;******************************************~ LD HL,(CRC) ;HL = CRe RET ;DATA OS 2 ;CRC VALUE OS 2 ; POLYNOMIAL VALUE 

SAMPLE EXECUTION: ;GENERATE A CRC FOR THE NUMBER 1 AND CHECK IT 

se10c:

---

<!-- page:385 -->
###### **372** INPUT/OUTPUT 

||CALL|ICRC16
,INITIALIZECRC.POLYNOMIAL|
|---|---|---|
||LD
|A.1
 
 
,GENERATECRCFOR1|
||CALL|CRC16|
||CALL|GCRC16|
||EX
CALL
|DE.HL
ICRC16
 
;SAVECRCINDE
,INITIALIZEAGAIN|
||LD
|A.l
 
|
||CALL
|CRC16
 
,CHECKCRCBYGENERATINGITFORDATA|
||LD
|A.D
 
|
||CALL|CRC16
;ANDSTOREDCRCALSO|
||LD|A.E|
||CALL|CRC16|
||CALL|GCRC16
,CRCSHOULDBEZEROINHL|
||;GENER
CALL
|ATECRCFORTHESEQUENCE0.1.2•••••255ANDCHECKIT
ICRC16
,INITIALIZECRC.POLYNOMIAL
 
|
||LD|B.O
;STARTDATABYTESAT0|
|GENLP:|||
||LD|A,B
,GETDATABYTE
|
||CALL
|CRC16
,UPDATECRC
|
||INC|B
;ADD1TOPRODUCENEXTDATABYTE|
||JR|NZ.GENLP
,BRANCHIFNOTDONE|
||CALL
|GCRC16
,GETRESULTINGCRC
 
|
||EX|DE.HL
,ANDSAVEITINDE|
||,CHECK
|CRCBYGENERATINGITAGAIN
 
|
||CALL|ICRC16
,INITIALIZECRC.POLYNOMIAL|
||LD|
B.O
,STARTDATABYTESAT0|
|CHKLP:|||
||LD
|A.B
 
,GETDATABYTE
|
||CALL
|CRC16
,UPDATECRC
|
||INC
JR|B
NZ,CHKLP
;ADD1TOPRODUCENEXTDATABYTE|
||,ALSO
|INCLUDESTOREDCRCINCHECK|
||LD
CALL|A,D
,UPDATEFORHIGHBYTEOFSTOREDCRC
CRC16|
||LD
CALL|A.E
CRC16
,UPDATEFORLOWBYTEOFSTOREDCRC|
||CALL|GCRC16
,GETRESULTINGCRC
; ITSHOULDBE0|
||JR
END|SC10C|

---

<!-- page:386 -->
###### **I/O Device Table Handler** (IOHDLR) 

10D 

Performs input and output in a deviceindependent manner using _110_ control blocks and an _110_ device table. The _110_ device table is a linked list; each entry contains a link to the next entry, the device number, and starting addresses for routines that initialize the device, determine its input status, read data from it, determine its output status, and write data to it. An _110_ control block is an array containing the device number, operation number, device status, and the base address and length of the device's buffer. The user must provide IOHDLR with the base address of an _110_ control block and the data if only one byte is to be written. IOHDLR returns the status byte and the data (if only one byte is read). 

This subroutine is an example of handling input and output in a device-independent manner. The _110_ device table must be constructed using subroutines INITDL, which initializes the device list to empty, and ADDDL, which adds a device to the list. 

An applications program will perform input or output by obtaining or constructing an _1/0_ control block and then calling IOHDLR. IOHDLR uses the I _10_ device table to determine how to transfer control to the _110_ driver. 

_Procedure:_ The program first initializes the status byte to 0, indicating no errors. It then searches the device table, trying to match the device number in the _110_ control block. If it does not find a match, it exits with an error number in the status byte. If it finds a match, it 

###### Registers Used:
- I. IOHDLR: AF,BC,DE,HL,IX 

2. INITDL: HL 

3. ADDDL: DE 

###### Execution Time:
1. IOHDLR: 270 cycles overhead plus 90 cycles for each unsuccessful match of a device number 

2. INITDL: 36 cycles 

3. ADDDL: 72 cycles 

###### Program Size:
1. IOHDLR: 70 bytes 

2. INITDL: 7 bytes 

3. ADDDL: 12 bytes 

**Data Memory Required:** 3 bytes anywhere in RAM for the device list header (2 bytes starting at address DVLST) and temporary storage for data to be written without a buffer (I byte at address BDATA) 

checks for a valid operation and transfers control to the appropriate routine from the device table entry. That routine must end by transferring control back to the original caller. If the operation is invalid (the operation number is too large or the starting address for the routine is 0), the program returns with an error number in the status byte. 

Subroutine INITDL initializes the device list, setting the initial link to O. 

Subroutine ADDDL adds an entry to the device list, making its base address the head of the list and setting its link field to the old head of the list. 

###### Entry Conditions
###### Exit Conditions
1. IOHDLR: Base address of input _I_ output control block in IX 

1. IOHDLR: _110_ control block status byte in A if an error is found; 

**373**

---

<!-- page:387 -->
###### **374** INPUT/OUTPUT 

Data byte (if the operation is otherwise, the routine exits to write one byte) in A to the appropriate _110_ driver. 2. INITDL: None Data byte in A if the operation is to read one byte 3. ADDDL: Base address of a device table 2. INITDL: Device list header (addresses entry in HL DVLST and DVLST+I) cleared to indicate empty list 3. ADDDL: Device table entry added to list 

2. INITDL: None 

###### Example
I. The example in the listing uses the following structure: 

|The exam|ple in the listing uses the following structure:
Input/OutputOperations|2|M are significant byte oflink field (base address
ofnext entry)
Device number|
|---|---|---|---|
|Operation||3|Less significant byte of starting addressof|
|Number|Operation||device initialization routine|
|o|Initialize device|4|Moresignificant byteofstarting addressof
|
|I|Determine input status||device initialization routine
|
|2|
Read I byte from input device|5|Less significant byteofstarting addressof
|
|3|
Read N bytes (normally I line) from input
device|6|input status determination routine
More significant byteofstarting addressof
|
|4|Determineoutputstatus||input status determination routine|
|5|
Write I bytetooutputdevice|7|Less significant byteofstarting addressof
|
|6|Write N bytes (normally I line) tooutput
device|8|input driver (read I byte only)
M ore significant byteofstarting addressof
input driver (read I byte only)|
|||9|Less significant byteofstarting addressof|
||Input/OutputControl Block|10|input driver (N bytesorI line)
Moresignificant byteofstarting addressof|
|Index|Contents|11|input driver (N bytesorI line)
Less significant byte of starting address of|
|o|Device number||output status determination routine|
|I|Operation number|12|Maresignificant byteofstarting addressof|
|2|Status||output status determination routine|
|3|Less significant byteofbase addressof
buffer|13|Less significant byteofstarting addressof
output driver (write I byte only)|
|4|M ore significant byteofbase address of
buffer|14|M ore significant byteofstarting addressof
outputdriver (write I byte only)|
|5|Less significant byteofbuffer length|15|Less significant byteofstarting addressof|
|6|M ore significant byteofbuffer length
Device Table Entry|16|outputdriver (N bytesorI line)
M are significant byteofstarting address of
outputdriver (N bytesorI tine)|

If an operation is irrelevant or undefined (such as output status determination for a keyboard or input driver for a printer), the corresponding starting address in the device table is O. 

Index Contents 

o Less significant byte oflink field (base address of next entry)

---

<!-- page:388 -->
10D I/O DEVICE TABLE HANDLER (IOHDLR) **375** 

###### Status Values 

Value Description o No errors I Bad device number (no such device) 2 Bad operation number (no such operation or invalid operation) 3 Input data available or output device ready 254 Buffer too small for use by CP _1M_ BDOS function 10 (Read Console Buffer). This function requires 2 bytes for the buffer length and character count. Title I/O Device Table Handler Name: IOHDLR Purpose: Perform I/O in a device-independent manner. This can be done only by accessing all devices in the same way using an I/O Control Block (10CB) and a device table. The routines here allow the following operations: Operation number Description o Initialize device 1 Determine input status 2 Read 1 byte 3 Read N bytes 4 Determine output status 5 Write 1 byte 6 Write N bytes Other operations that could be included are Open, Close, Delete, Rename, and Append, which would support devices such as floppy disks. A 10CB is an array of the following form: 10CB + 0 = Device number 10CB + 1 = Operation number 10CB + 2 Status IOCB + 3 = Low byte of buffer address 10CB + 4 = High byte of buffer address 10CB + 5 = Low byte of buffer length 10CB + 6 High byte of buffer length

---

<!-- page:389 -->
###### **376** INPUT/OUTPUT 

||Thedevicetableisimplementedasalinked
list.Tworoutinesmaintainthelist:INITDL,
whichinitializesthedevicelisttoempty,and
ADDDL,whichaddsadevicetothelist.
Adevicetableentryhasthefollowingform:|
|---|---|
||DVTBL+0 =Lowbyteoflinkfield
DVTBL+1 =Highbyteoflinkfield
DVTBL+2 =Devicenumbet"
DVTBL+3 =Lowbyteofdeviceinitialization
DVTBL+4 =Highbyteofdeviceinitialization
DVTBL+5 =Lowbyteofinputstatusroutine
DVTBL+6 =Highbyteofinputstatusroutine
DVTBL+7
Low_byte_ofinput1_byte_routine
DVTBL+8=Highbyteofinput1byteroutine
DVTBL+9=Low_byte_ofinputNbytesroutine
DVTBL+10=HighbyteofinputNbytesroutine
DVTBL+11=Low_byte_ofoutputstatusroutine
DVTBL+12=Highbyteofoutputstatusrc.utine
DVTBL+13=Low_byte_ofoutput1byteroutine
DVTBL+14=High_byte_ofoutput1bytet"outine
DVTBL+15=Low_byte_ofoutputNbytesroutine
DVTBL+16=High_byte_ofoutputNbytesroutine|
|Entry:|RegisterIX=BaseaddressofIOCB
RegisterA=Forwrite1_byte,_containsthe
data(nobufferisused)|
|Exit:|RegisterA=COpyoftheIOCBstatus_byte_
Exceptcontainsthedatafor
read1byte(nobufferisused)
Status_byte_ofIOCBis0iftheoperationwas
completedsuccessfully;otherwise,itcontains
theerrornumber.|
||Statusvalue
Description
|
||o
Noerrors
|
||1
Baddevicenumber
|
||2
Badoperationnumber|
||3
Inputdataavailableoroutput
deviceready|
||254
 
BuffertoosmallforCP/MBDOS
function10(ReadConsole
Buffer)|
|Registersused:|AF,BC,DE.HL,IX|
|Time:|270cyclesminimumplus90cyclesforeach
deviceinthelistwhichisnottherequested
device|
|Size:|Program89bytes|
||Data
3bytes|

---

<!-- page:390 -->
10D I/O DEVICE TABLE HANDLER (IOHDLR) **377** 

||JIOCBA|NDDEVIC|ETABLEEQUATES|
|---|---|---|---|
|IOCBDN
|EQU
|0
|;IOCBDEVICENUMBER
|
|IOCBOP
|EQU
|1
|;IOCBOPERATIONNUMBER
|
|IOCBST|EQU
|2|;IOCBSTATUS
|
|IOCBBA
|EQU
|3
|;IOCBBUFFERADDRESS
|
|IOCBBL
|EQU
|5|;IOCBBUFFERLENGTH
|
|DTLNK
|EQU
|0|;DEVICETABLELINKFIELD
|
|DTDN
|EQU
|2|;DEVICETABLEDEVICENUMBER
|
|DTSR|EQU|3|;BEGINNINGOFDEVICETABLESUBROUTINES|
||;OPERAT
|IONNUMB|ERS
|
|NUMOP
|EQU
|7|;NUMBEROFOPERATIONS
|
|INIT|EQU
|0|; INITIALIZATION
|
|ISTAT
|EQU
|1|JINPUTSTATUS
|
|R1BYTE|EQU
|2|;READ1BYTE
|
|RNBYTE
|EQU
|3|JREADNBYTES
|
|OSTAT|EQU
|4|;OUTPUTSTATUS
|
|W1BYTE
|EQU
|5|;WRITE1BYTE
|
|WNBYTE|EQU|6|;WRITENBYTES|
||;STATUS|VALUES||
|NOERR|EQU
|0
|;NOERRORS|
|DEVERR|EQU|1|;BADDEVICENUMBER|
|OPERR|EQU
|2|;BADOPERATIONNUMBER
|
|DEVRDY
|EQU
|3|;INPUTDATAAVAILABLEOROUTPUTDEVICEREADY|
|BUFERR|EQU|254|;BUFFERTOOSMALLFORBDOSREADCONSOLEBUFFER|

###### IOHDLR: 

###### SRCHLP: 

LD (BDATA),A ;SAVE DATA BYTE FOR WRITE 1 BYTE ; INITIALIZE STATUS BYTE TO ZERO (NO ERRORS) LD (lX+IOCBST> , NOERR ;STATUS = NO ERRORS ; CHECK THAT OPERATION IS VALID LD A, (lX+IOCBOP) ;GET OPERATION NUMBER FROM IOCB LD B,A ;SAVE OPERATION NUMBER CP NUMOP ;IS OPERATION NUMBER WITHIN LIMIT? JR NC,BADOP ;JUMP IF OPERATION NUMBER TOO LARGE ;SEARCH DEVICE LIST FOR THIS DEVICE JC = IOCB DEVICE NUMBER ;DE = POINTER TO DEVICE LIST LD C, (lX+IOCBDN) ;C = IOCB DEVICE NUMBER LD DE, (DVLST) ;DE = FIRST ENTRY IN DEVICE LIST JOE = POINTER TO DEVICE LIST JB = OPERATION NUMBER ;C = REQUESTED DEVICE NUMBER ; CHECK IF AT END OF DEVICE LIST (LINK FIELD = 0000) LD A,D ;TEST LINK FIELD OR E JR Z,BADDN ;BRANCH IF NO MORE DEVICE ENTRIES

---

<!-- page:391 -->
###### **378** INPUT/OUTPUT 

; CHECK IF CURRENT ENTRY IS DEVICE IN IOCB LD HL,DTDN ;POINT TO DEVICE NUMBER IN ENTRY ADD HL,DE LD A, (HU CP C ;COMPARE TO REQUESTED DEVICE JR Z,FOUND ;BRANCH IF DEVICE FOUND ;DEVICE NOT FOUND, SO ADVANCE TO NEXT DEVICE , TABLE ENTRY THROUGH LINK FIELD , MAKE CURRENT DEVICE = LINK EX DE,HL ,POINT TO LINK FIELD (FIRST WORD) LD E,(HL) ;GET LOW BYTE OF LINK INC HL LD D,(HL) ,GET HIGH BYTE OF LINK JR SRCHLP ~CHECK NEXT ENTRY IN DEVICE TABLE ,FOUND DEVICE, SO VECTOR TO APPROPRIATE ROUTINE IF ANY ;DE = ADDRESS OF DEVICE TABLE ENTRY ;B = OPERATION NUMBER 

|FOUND:|;GET
LD
LD
|ROUTINEADDRESS
L,B
H,O
|(ZEROINDICATESINVALIDOPERATION)
JHL=16-BITOPERATIONNUMBER
|
|---|---|---|---|
||ADD
LD
|HL,HL
BC,DTSR
|;MULTIPLYBY2FORADDRESSENTRIES
|
||ADD
|HL,BC
|;HL=OFFSETTOSUBROUTINEIN
;
DEVICETABLEENTRY
|
||ADD
|HL,DE|;HL=ADDRESSOFSUBROUTINE
|
||LD
INC
|A,(HU
HL|;GETSLiBROUTINE"SSTARTINGADDRESS|
||LD
|H,(HU
||
||LD
OR
|L,A
H
|;ISSTARTINGADDRESSZERO?
|
||JR
|Z,BADOP
|;YES,JUMP(OPERATIONINVALID)
|
||LD
JP|A,(BDATA)
(HU|;GETDATABYTEFORWRITE1BYTE
;GOTOSUBROUTINE|
|BADDN:|LD
JR|A,DEVERR
EREXIT|;ERRORCODE-- NOSUCHDEVICE|
|BADOP:|LD|A,OPERR|;ERRORCODE-- NOSUCHOPERATION|
|EREXIT:|LD
RET|(IX+IOCBST),A|
;SETSTATUSBYTEINIOCB|

;**************************************** ; ROUTINE: INITDL ,PURPOSE: INITIALIZE DEVICE LIST TO EMPTY ; ENTRY: NONE ;EXIT: DEVICE LIST SET TO NO ITEMS ,REGISTERS USED: HL J*****************************************

---

<!-- page:392 -->
10D I/O DEVICE TABLE HANDLER (IOHDLR) **379** 

|INIHIL:
ADDDl:|
:INITI
LD
LD
RET
:*****
;ROUTI
;PURF'O
;ENTRY
; EXIT:
;REGIS
|ALIZEDEVICELIST
HL.(I
(DVLSTl,Hl
******************
NE:ADDDL
SE:ADDDEVICETO
:REGISTERHl=A
 
DEVICEADDEDTO
TERSUSED:DE
|HEADERTO0TOINDICATENODEVICES
;HEADER=0(EMPTYLISn
********************
DEVICELIST
DDRESSOFDEVICETABLEENTRY
DEVICELIST|
|---|---|---|---|
||LD
LD
INC
LD
|DE,mVlSn
(HL). E
HL
(HU • D
|:GETCURRENTHEADOFDEVICELIST
;STORECURRENTHEADOFDEVICELIST
:INTOLINKFIELDOFNEWDEVICE|
||DEC|Hl||
||
LD
RET|
mVlST.\ ,HL|;MAKEDVlSTPOINTATNEWDEVICE|
|DVLST:
BDATA:|;DATA
D!:;
DS|SECTION
2
1:|;DEVICELISTHEADER
:DATABYTEFORWRITE1BYTE|
||SAMPLE|EXECUTION:||
||This
devi
|testroutinesets
ce1andtheCP/M
|UPtheCP/Mconsoleas
printerasdevice2.
|
||The|routinethenreads|alinefromtheconsoleand|
||echo|esittotheconso|leandtheprinter.|
||;CHARA|CTEREG!UATE!:,||
|CR|
EQU|
ODH|;CARRIAGERETURNCHARACTER|
|IF|EOU|OAH|: LINEFEEDCHARACTER|
||:CP/M|EQUATES||
|BDOS|
EQU|
0005H|:ADDRESSOFCP/MBDOSENTRYPOINT|
|CINP|EQU|1|;BDOSCONSOLEINPUTFUNCTION|
|COllTP|
EQU|2|
:BDOSCONSOLEOUTPUTFUNCTION|
|LOUTP|EOU|5|;BDOSLISTOUTPUTFUNCTION|
|RCBUF|EQU|10|:BDOSREADCONSOLEBUFFERFUNCTION|
|CSTAT|EQU|11|:BDOSCONSOLESTATUSFUNCTION|
|SCI0D:|:INITI|AlIZEDEVICELIST,|POINTTOIOCB|
||CALL
LD|
INITDL
IX,IOCB|
:INITIALIZEDEVICELIST
:POINTTOIOCB|

SCI0D: 

;SET UP CONSOLE AS DEVICE 1 AND INITIALIZE IT

---

<!-- page:393 -->
**380** INPUT/OUTPUT 

||LD
|HL,CONDV
;POINTTOCONSOLEDEVICEENTRY
 
|
|---|---|---|
||CALL
LD
LD
CALL|ADDDL
;ADDCON::;OLETODEVICELIST
(IX+IOCBOP),INIT ;INITIALIZEOPERATION
(lX+IOCBDN),l
;DEVICENUMBER=1
IOHDLR
;INITIALIZECONSOLE|
||;SETUP
LD
CALL
LD
LD
CALL|PRINTERASDEVICE2ANDINITIALIZEIT
HL,PRTDV
;POINTTOPRINTERDEVICEENTRY
ADDDL
;ADDPRINTERTODEVICELIST
(IX+IOCBOP),INIT ;INITIALIZEOPERATION
(IX+IOCBDN),2
;DEVICENUMBER=2
IOHDLR
;INITIALIZEPRINTER|
|TSTLP:|;LOOPRE
;CONSOL|ADINGLINESFROMCONSOLE,ANDECHOINGTHEMTO
EANDPRINTERUNTILABLANKLINEISENTERED|
||LD
LD
|(IX+IOCBDN),l
;DEVICENUMBER=1(CONSOLE)
(IX+IOCBOP),RNBYTE;OPERATIONISREADNBYTES
|
||LD|HLLENBUF|
||
LD
CALL.|,
(IOCB+IOCBBL),HL ;SETBUFFERLENGTHTOLENBUF
IOHDLR
;READALINE|
||;OUTPUT
LD
|LINEFEEDTOCONSOLE
(IX+IOCBOP),WIBYTE;OPERATIONISWRITE1BYTE
  
 
|
||LD
CAll...|LINEFEED
A,LF
;CHARACTERIS
IOHDLR
;WRITE1BYTE(LINEFEED)|
||;ECHO
 
LI|NETODEVICE
AND2
|
||LD|A,1|
||CALL
|ECHO
;ECHOLINETODEVICE
 
1|
||LD|A,2|
||CALL|ECHO
;ECHOLINETODEVICE
2|
||;STOP
 
IF|LINELENGTHIS0
|
||LD|HL,(IOCB+IOCBBL);GETLINELENGTH|
||LD
|
A,H
;TESTLINELENGTH
|
||OR|L
 
|
||JR|NZ,TSTLP
;CONTINUEIFLENGTHNOTZERO|
||•...IR|SC10D
;AGAIN|
|ECHO:|||
||;OUTPUT|LINE|
||
LD|(IX+IOC8DN),A
;SETDEVICENUMBERIN10CB
;NOTETHATECHOWILLSENDALINE
   
|
|||;TOANYDEVICE.
THEDEVICENUMBER
|
|||; ISINTHEACCUMULATOR|
||LD
CALL|
(lX+IOCBOP),WNBYTE;SETOPERATIONTOWRITENBYTES
IOHDLR
;WRITENBYTES|
||;OUTPUT|CARRIAGERETURN/LINEFEED|
||
LD|<.IX + IOCBOP), W1BYTE;SETOPERATIONTOWRITE1BYTE|
||LD
|A,CR
;CHARACTERISCARRIAGERETURN
 
|
||CALL
|IOHDLR
;WRITE1BYTE
  
|
||LD|A,LF
;CHARACTERISLINEFEED|
||CALL|
 
IOHDLR
;WRITE1BYTE|

---

<!-- page:394 -->
10D I/O DEVICE TABLE HANDLER (IOHDLR) **381** 

###### RET 

||,IOCB
F|ORPERFORMING_1_|_/0_|
|---|---|---|---|
|10CB:|DS
|1|,DEVICENUMBER
|
||DS
|1
|;OPERATIONNUMBER
|
||DS
|1
|;STATUS
|
||DW
|BUFFER|,BUFFERADDRESS
|
||DS|2|;BUFFERLENGTH|
||;BUFFER
|||
|LENBUF|EQU|127||
|BUFFER:|DS|LENBUF||
||;DEVICE|TABLEENTRIES||
|CONDV:|DW
|0
|,LINKFIELD
|
||DB
|1
|;DEVICE 1
|
||DW|CINIT|,CONSOLEINITIALIZE|
||DW|CISTAT|;CONSOLEINPUTSTATUS|
||DW
|CIN
|;CONSOLEINPUT1BYTE
|
||DW
|CINN
|;CONSOLEINPUTNBYTES
|
||DW|COSTAT|;CONSOLEOUTPUTSTATUS|
||DW|COUT|;CONSOLEOUTPUT1BYTE|
||DW|COUTN|,CONSOLEOUTPUTNBYTES|
|PRTDV:|DW|0|;LINKFIELD
|
||DB
|2
|,DEVICE 2
|
||DW
|PIN IT|,PRINTER INITIALIZE
|
||DW|0|,NOPRINTERINPUTS~ATUS|
||DW|0|;NOPRINTERINPUT1BYTE|
||DW|0|;NOPRINTERINPUTNBYTES|
||DW
|POSTAT
|;PRINTEROUTPUTSTATUS
|
||DW
|POUT
|;PRINTEROUTPUT1BYTE
|
||DW|POUTN|;PRINTEROUTPUTNBYTES|

;*********************************** ;CONSOLE 1/0 ROUTINES ;*********************************** 

|CINIT:|;CONSO|LEINITIALIZE||
|---|---|---|---|
||SUB
RET|A|;STATUS=NOERRORS
;NOINITIALIZATIONNECESSARY|
|CISTAT:|;CONSO|LEINPUTSTATUS||
||PUSH|IX|;SAVEloeBADDRESS|
||LD
CALL|C,CSTAT
BOOS|;BDOSCONSOLESTATUSFUNCTION
;GETCONSOLESTATUS|
||POP|IX|;RESTOREIOCBADDRESS|
||OR|A||
||JR|Z,CIS1|;JUMPIFNOTREADY|
||LD|A,DEVRDY|;INDICATECHARACTERREADY|
|CIS1 :|LD
RET|(lX+IOCBST.l,A|;STORESTATUSANDLEAVEITINREGISTERA|

---

<!-- page:395 -->
**382** INPUT/OUTPUT 

;CONSOLE READ 1 BYTE CIN: 

PUSH IX ;SAVE IX LD C,CINP ;BDOS CONSOLE INPUT FUNCTION CALL BDOS ;READ 1 BYTE FROM CONSOLE POP IX ;RESTORE IX RET 

;CONSOLE READ N BYTES CINN: 

||;READL
;BDOSR
BY
BY
BY
|INEUSINGBDOSRE
EADCONSOLEBUFFE
TE0:BUFFERLENG
TE1:NUMBEROF 
TES2ON:ACTUAL|ADCONSOLEBUFFERFUNCTION
RFUNCTIONUSESTHEFOLLOWINGBUFFERFORMAT:
TH(MAXIMUMNUMBEROFCHARACTERS)
CHARACTERSREAD(LINELENGTH)
CHARACTERS
|
|---|---|---|---|
||PUSH
LD
SUB
JR
LD
RET|IX
A,(IX+IOCBBL)
3
NC,CINNl
(IX+IOCBST),BUFE|;SAVEBASEADDRESSOFIOCB
,GETBUFFERLENGTH
;BUFFERMUSTBEATLEAST3CHARACTERS
;TOALLOWFORMAXIMUMLENGTHANDCOUNT
;USEDBYBDOSREADCONSOLEBUFFER
;JUMPIFBUFFERLONGENOUGH
RR ;SETERRORSTATUS- BUFFERTOOSMALL|
|CINN1:|INC
LD
LD
|A
E,(lX + IOCBBA)
D,(IX+IOCBBA+1)|;ADDONEBACKTODETERMINEHOWMUCH
;SPACEISAVAILABLEINBUFFERFORDATA
;GETBUFFERADDRESSFROMIOCB|
||PUSH
LD
LD
CALL|DE
(DE), A
C,RCBUF
BDOS|;SAVEBUFFERADDRESS
;SETMAXIMUMLENGTHINBUFFER
;BDOSREADCONSOLEBUFFERFUNCTION
,READBUFFER|
||;RETURN|NUMBEROFCHARA|CTERSREADINTHEIOCB|
||POP|HL|;RESTOREBUFFERADDRESS|
||POP|IX|;RESTOREBASEADDRESSOFIOCB|
||INC|HL|
;POINTTONUMBEROFCHARACTERSREAD|
||LD|A,(HU
|;GETNUMBEROFCHARACTERSREAD|
||LD
|( I X + IOCBBU, A
|;SETBUFFERLENGTHINIOCB
|
||LD|<IX+IOCBBL+1),O|;WITHUPPERBYTE=0|

|;MOVE
|DATATOFIRST
|BYTEOFBUFFER
|
|---|---|---|
|;DROP
|PINGOVERHEAD
|(BUFFERLENGTH,LINELENGTH)
|
|;RETU
|RNEDBYCP/M.
|LINELENGTHISNOWINTHEIOCB
|
|OR|A|;TESTLINELENGTH|
|RET|Z|;RETURNIFLENGTHWAS0|
|LD|C,A|;BC=NUMBEROFBYTES|
|LD|13,0||
|LD|D,H|;POINTTOSTARTOFBUFFER+ 1|
|LD|E,L||
|INC|HL|;HL=SOURCE=FIRSTBYTEOFDATA
; 2BYTESBEYONDSTART|
|DEC|DE|,DE=DESTINATION(FIRSTBYTEOFBUFFER)|
|LDIR||
,MOVEDATADOWN2BYTESINBUFFER|
|SUB|A|;STATUS=NOERRORS|

---

<!-- page:396 -->
10D I/O DEVICE TABLE HANDLER (IOHDLR) **383** 

###### RET 

|COSTAT:|;CONSOLE
LD
RET|OUTPUTSTATUS
A,DEVRDY|;STATUS=ALWAYSREADYTOOUTPUT|
|---|---|---|---|
|COUT:|;CONSOLE
|
OUTPUT
 
1BYTE||
||PUSH|IX|;SAVEIX|
||LD|C,COUTP
|;BDOSCONSOLEOUTPUTOPERATION|
||LD
CALL
POP|E,A
BOOS
IX|;E=CHARACTER
;OUTPUT1BYTE
;RESTOREIX
|
||SUB
RET|A|;RETURN,NOERRORS|
|COUTN:|;CONSOLE
LD
CALL
SUB
RET|OUTPUT
HL,COUT
OUTN
A
NBYTES|;HLPOINTSTOOUTPUTCHARACTERROUTINE
;CALLOUTPUTNCHARACTERS
;STATUS=NOERRORS|

|;***************************************|
|---|
|
;PRINTERROUTINES
|
|;***************************************|

|PINIT:|;PRINT
|ER|INITIALIZE||
|---|---|---|---|---|
||SUB
RET||A|;NOTHINGTODO,RETURNNOERRORS|
|POSTAT:|;PRINT
|ER|OUTPUTSTATUS
||
||LD
RET||A,DEVRDY|;STATUS=ALWAYSREADYTOOUTPUT|
|POUT:|;PRINT
|ER|
OUTPUT
 
1BYTE||
||PUSH||IX|;SAVEIX|
||LD
||C,LOUTP
|;BOOSLISTOUTPUTFUNCTION
|
||LD
||E,A
|;E=CHARACTER
|
||CALL
||BOOS|;OUTPUTTOPRINTER
|
||POP
||IX
|;RESTOREIX|
||SUB
RET||A|;STATUS=NOERRORS|
|POUTN:|;PRINT
|ER|OUTPUT
 
NBYTES||
||LD
CALL
||HL,POUT
OUTN|HL=ADDRESSOFOUTPUTROUTINE
OUTPUTNCHARACTERS
|
||SUB
RET||A|NOERRORS|

---

<!-- page:397 -->
###### **384** INPUT/OUTPUT 

|OUTN:|;******
;RounN
;PURPOS
;ENTRY:
;
;EXIT:
;REGIST
;******|***********************************
E:OUTN
E:OUTPUTNCHARACTERS
REGISTERHL=CHARACTEROUTPUTSUBROUTINEADDRESS
REGISTERIX=BASEADDRESSOFANIOCB
DATAOUTPUT
ERSUSED:AF.BC.HL
************************************|
|---|---|---|
||;STORE 
LD|ADDRESSOFCHARACTEROUTPUTSUBROUTINE
(COSR).•HL
;SAVEADDRESS|
||;GETNU
;BC= 
LD|MBEROFBYTES.EXITIFLENGTHIS 0
NUMBEROFBYTES
C,(lX+IOCBBU
;BC=BUFFERLENGTH
|
||LD|B.(IX+IOCBBL+1)|
||LD
OR|A.B
;TESTBUFFERLENGTH
C|
||RET|Z
;EXIT IFBUFFEREMPTY|
||;GETOU
;HL=·B
|TPUTBUFFERADDRESSFROMIOCB
UFFERADDRESS
 
|
||LD
LD|L.(IX+IOCBBA)
;HL=BUFFERADDRESS
H,(IX+IOCBBA+l)|
|OUTLP:|LD
PUSH
PUSH|A,(HU
HL
;SAVEBUFFERPOINTER,COUNT
BC|
||CALL|DOSUB
;OUTPUTCHARACTER|
||POP
|BC
;RESTORECOUNT,BUFFERPOINTER
|
||POP|HL
|
||INC|HL
;POINTTONEXTCHARACTER|
||DEC
LD
|BC
;DECREMENTANDTESTCOUNT
A,B
|
||OR|C|
||**.** JR
RET|NZ,OUTLP
;CONTINUEUNTILCOUNT=0|
|DOSUB:|LD|HL,(COSR)|
||JP|
(HU
;GOTOROUTINE|
|COSR:|DW
END|0
;ADDRESSOFCHARACTEROUTPUTSUBROUTINE|

---

<!-- page:398 -->
10E 

###### **Initialize I/O Ports** (IPORTS) 

Initializes a set of _II_ a ports from an array of port device addresses and data values. Examples are given of initializing the common Z80 programmable _II_ a devices: CTC, PIa, and SIa. 

This subroutine is a generalized method for initializing _II_ a sections. The initialization may involve data ports, data direction registers that determine whether bits are inputs or outputs, control or command registers that determine the operating modes of programmable devices, counters (in timers), priority registers, and other external registers or storage locations. 

Tasks the user may perform with this routine include: 

1. Assigning bidirectional I _I_ a lines as inputs or outputs 

2. Initializing output ports 

3. Enabling or disabling interrupts from peripheral chips 

4. Determining operating modes, such as whether inputs are latched, whether strobes are produced, how priorities are assigned, whether timers operate continuously or only on demand, etc. 

5. Loading starting values into timers and counters 

6. Selecting bit rates for communications 

7. Clearing or resetting devices that are not tied to the overall system reset line 

8. Initializing priority registers or assigning 

- **Registers Used:** AF, Be, DE, HL 

- **ExecuHon Time:** 22 cycles overhead plus 46 + 21 * N cycles for each port, where N is the number of bytes sent. 

**Program Size:** II bytes plus the size of the table (at least 3 bytes per port plus I byte for a terminator) **Data Memory Required:** None 

initial priorities to interrupts or other operations 

9. Initializing vectors used in servicing interrupts, DMA requests, and other inputs. 

_Procedure:_ For each port, the program obtains the number of bytes to be sent and the device address. It then sends the data values to the port using a repeated block output instruction. This approach does not depend on the number or type of devices in the _II_ a section. The user may add or delete devices or change the initialization by changing the array rather than the program. Each entry in the array consists of a series of byte-length elements in the following order: 

1. Number of bytes to be sent to the port 

2. 8-bit device address for the port 

3. Data bytes in sequential order. 

The array ends with a terminator that has 0 in its first byte. 

Note that an entry may consist of an arbitrary number of bytes. The first element determines how many bytes are sent to the device address in the second element. The subsequent elements contain the data values. The terminator need consist only of a single 0 byte. 

###### Entry Conditions
###### Exit Conditions
Base address of initialization array in HL 

All data values sent to appropriate ports 

**385**

---

<!-- page:399 -->
**386** INPUT/OUTPUT 

###### Example
|1.
Data:|Array elements are
|
Result:
Three values sent to port I's device addr
|ess
|
|---|---|---|---|
||3 (numberofbytes for p
PortI device address
value, third value
2 (numberofbytes for p
Port2 device address
value
4 (number of bytes for p
Port3 device address
value, third value, fou
o(terminator)|ort I)
Two values sent toport2's device addres
Four values sent to port 3's device add
, first value, second
ort2)
, first value, second
ort3)
, first value, second
rth value|s
ress|
||Title|Initialize_1/0_Ports||
||Name:|IPORT8.||
|||Initialize_1/0_portsfromanarrayofport
addressesandvalues||
||Enh'y:|RegisterpairHL=BaseaddressofarraY||
|||Thearrayconsistsofbyte-lengthelements
inthefollowingorder:numberofbytesto
besenttotheport.portdeviceaddressidata
valuesfortheport.Thissequenceisrepeated
foranynumberofports.Thearrayisterminated
byanentrywith0inthe
numberofbytes.
array+O=Numberofbytesforthisport
|;
;|
|||array+1=Portdeviceaddress||
|||array+2=Firstvalueforthisport||
|||array+2+(N-l)
Lastvalueforthisport||
||Exit:|None||
||Registersused:|AF.BC,DE,HL||
||Time:|22cyclesoverheadplus46+ (N*21)cyclesfor|:|
|||
eachport,whereNisthenumberofbytessent||

---

<!-- page:400 -->
10E INITIALIZE I/O PORTS (IPORTS) **387** 

||Size:|Program11bytes|
|---|---|---|
|IPORTS:|;GETNU
;EXIT I
LD
OR
RET
LD
INC|MBEROFDATABYTESTOSENDTOCURRENTPORT
FNUMBEROFBYTESISO.INDICATINGTERMINATOR
A,(HL)
;GETNUMBEROFBYTES
A
;TESTFORZERO(TERMINATOR)
Z
;RETURNIFNUMBEROFBYTES=0
B.A
'
HL
;POINTTOPORTADDRESS(NEXTBYTE)|
||;C=PO
;HL=A
LD
INC|RTADDRESS
DDRESSOFDATATOOUTPUT
C.(HU
;GETPORTADDRESS
HL
;POINTTOFIRSTDATAVALUE(NEXTBYTE)|
||;OUTPUT
OTIR|DATAANDCONTINUETONEXTPORT
;SENDDATAVALUESTOPORT|
||JR|IPORTS
;CONl'INUETONEXTPORTENTRY|
||SAMPLE|EXECUTION:|
||; INITIA|LIZE|
||Z80|CTC(PROGRAMMABLETIMER/COUNTER)|
||Z80
|SIO(PROGRAMMABLESERIALINTERFACE)
|
||Z80|PIO(PROGRAMMABLEPARALLELINTERFACE)|
||;ARBITR
;
CTC
|ARYPORTADDRESSES
PORTASSIGNMENTS
 
|
|CTCO
|EQU
|70H
;CTCCHANNEL0
 
|
|CTC1|EQU|71H
;CTCCHANNEL1|
|CTC2
|
EQU
|72H
;CTCCHANNEL2
 
|
|CTC3|EQU|73H
;CTCCHANNEL3|
||;
SIO
|PORTASSIGNMENTS
 
|
|SIOCAD|EQU|80H
;SIOCHANNELADATA|
|SIOCBD|EQU
|
81H
;SIOCHANNELBDATA|
|SIOCAS|EQU|82H
;SIOCHANNELACOMMANDS/STATUS|
|SIOCBS|EQU|83H
;SIOCHANNELBCOMMANDS/STATUS|
||;
PIO|PORTASSIGNMENTS|
|PIOAD|
 
EQU|
OFOH
;PIOPORTADATA|
|PIOBD|
EQU|
OF1H
;PIOPORTBDATA|
|PIOAC|EQU|
OF2H
;PIOPORTACONTROL|
|PIOBC|
EQU|OF3H
;PIOPORTBCONTROL|
||INTE|RRUPTVECTORS|
|SIOIV|EQU|OCOH
;SIOINTERRUPTVECTOR|

---

<!-- page:401 -->
**388** INPUT/OUTPUT 

|PIOIVA
PIOIVB|EQU
EQU|ODOH
OD2H||;PIOPORTAINTERRUPTVECTOR
;PIOPORTBINTERRUPTVECTOR|
|---|---|---|---|---|
|SC10E:|LD
CALL|HL,PINIT
IPORTS||;POINTTOINITIALIZATIONARRAY
;INITIALIZEPORTS|
||.JR|SClOE|||
|PINIT:|;INIT|IALIZEzeo
RESETCHANN
OPERATECHA
AFTEREACH
SETINITIAL
NOTE:CTCR
AUTOMATICA|CTC 
EL
NNEL
 POS
 TIM
ELOA
LLY|CHANNEL0
 IN';::OUNTERMODE,DECREMENTINGDOWNCOUNTER
ITIVE (RISING)EDGEONCLOCKINPUT.
ECONSTANTTO26CLOCKCYCLES.
DSTIMECONSTANTREGISTERINTODOWNCOUNTER
AFTEREACHCOUNTDOWNTOO.|
|||THIS INITIA
TRANSMISSI
ITASSUMES
_4,000,000_
(16*9600)|LIZAT
ON.
4MH
_1_(16
 HZ|IONPRODUCESANSIOCLOCKFOR9600BAUD
ZCLOCKINPUTTOPIN23,SOACOUNTOF
*9600)
=26WILLLGENERATEA153,600
SQUAREWAVEONPIN7FORSIO PINS 13AND14.|
|DB
DB
DB|SIOIS
2
CTCO
01010|
OPERATING
111B|IND
;OUT
;DES
; BIT
; BIT
; BIT
; BIT
; BIT
;
; BIT
;BIT
; BIT|IVIDEBY16MODE.
PUTTWOBYTES
TINATIONISCHANNELCONTROLREGISTER
0=1(WRITECHANNELCONTROLWORD)
1
1(RESETCHANNEL)
2
1(TIMECONSTANTFOLLOWS)
3
0(NOTUSEDINCOUNTERMODE)
4
1(DECREMENTCOUNTERON
POSITIVECLOCKEDGE)
5=0(NOTUSEDINCOUNTERMODE)
 6
1(COUNTERMODE)
7
0(NOINTERRUPT)|
|DB|**26**||;TIME|RCOUNTDOWNVALUEFOR9600BAUD|

;INITIALIZE Z80 SIa CHANNEL A FOR ASYNCHRONOUS SERIAL 1/0. SET INTERRUPT VECTOR (ALWAYS IN CHANNEL B) TO SIOIV NO PARITY, 2 STOP BITS, 16 TIMES CLOCK. RECEIVE AND TRANSMIT 8 BITSICHAR, NO SPECIAL CONTF:OLS. ENABLE TRANSMIT INTERRUPT, RECEIVE INTERRUPTS ON ALL CHARS; PARITY OR STATUS DOES NOT AFFECT INTERRUPT VECTOR::;. ; SET INTERRUPT VECTOR DB 2 ;OUTPUT TWO BYTES DB SIOCBS ; DESTINATION IS COMMAND REGISTER B DB 00000010B ;SELECT WRITE REGISTER 2 DB SIOIV ;8ET INTERRUPT VECTOR FOR SIO INITIALIZE CHANNEL A DB 9 ; OUTPUT NINE BYTES DB S I OCAS ; DEST! NA T! ON I S COMMAND REG I STER A

---

<!-- page:402 -->
WE INITIALIZE I/O POI<TS (IPORTS) **389** 

||RESETTHE|CHANNEL|
|---|---|---|
|DB|00011000B|;SELECTWRITEREGISTER0
;BITS2,1,0=0(WRITEREGISTER0)
;BITS5,4,3=011(CHANNELRESET)
;BITS7,6=0(DONOTCARE)|
|;
DB|INITIALIZE
NOPARITY,
00000100B|BAUDRATECONTROL
2STOPBITS, 16TIMESCLOCK
;SELECTWRITEREGISTER4|
|DB|01001100B|;BIT0=0(NOPARITY)
;BIT1=0 (DON'TCARE)
; BITS3,2
11(2STOPBITS)
;BITS5,4=00(DON'TCARE)
;BITS7,6=01(16TIMESCLOCK)|
||INITIALIZE|RECEIVECONTROL|
|,
DB|8BITSPER
00000011B|CHARACTER,ENABLERECEIVER,NOAUTOENABLE
;SELECTWRITEREGISTER3|
|DB|11100001B|; BIT 0=1(RECEIVEENABLE)
;BITS4,3,2,1=0(DON'TCARE)
;BIT5=0(NOAUTOENABLE)
;BIT7,6=11(RECEIVE8BITS/CHAR)|
||INITIALIZE
8BITSPER|TRANSMITCONTROL
CHARACTER.ENABLETRANSMIT.NOBREAKORCRC|
|DB
DB|00000101B
11101010B|;SELECTWRITEREGISTER5
;BIT0
0(NOCRCONTRANSMIT)
lBIT1
1(REQUESTTOSEND)|
|||;BIT2=0(OON""TCARE)
:BIT3=1(TRANSMITENABLE)
;BIT4=0(DONOTSENDBREAK)
;SITS6.5=11(TRANSMIT8BITS/CHAR)
;BIT7=1(DATATERMINALREADY)|

|;INITI|ALIZEINTERRUPTC
RESETINTERRUPT
ENABLETRANSMIT
NEITHERSTATUS
  
|ONTROL
SFIRST
 INTERRUPT,RECEIVEINTERRUPTSONALLCHARS
NORPARITYERRORSAFFECTINTERRUPTVECTOR
|
|---|---|---|
||DONOT
CONTRC~|THEWAIT/READYOUTPUTLINE|
|DB|00010001B|;SELECTWRITEREGISTER1AND
;RESETEXTERNAL/STATUSINTERRUPTS|
|DB|00011010B|; BIT 0
0(NOEXTERNALINTERRUPTS)
;BIT1=1(ENABLETRANSMITINTERRUPT)
;BIT2=0(STATUSDOESNOTAFFECT
VECTOR)
;BITS4,3=11(RECEIVEINTERRUPTSON
ALLCHARS.PARITYDOESNOT
,
AFFECTVECTOR)
;BITS7,6.5=000(NOWAIT/READY
FUNCTION)|
|.
DB|TRANSMITANULL
1|
BYTETOSTARTINTERRUPTPROCESSING
;OUTPUT1BYTE|
|DB|SIOCAD|;DESTINATIONI SCHANNELAOATA
|
|DB|(I|;NULLCHARACTER(00HEX)|

---

<!-- page:403 -->
**390** INPUT/OUTPUT 

|;INITI|ALIZE Z80PIa
PORTA -
INPUT
PORTB -
CONTRO
GENERATEDIF|PORTWITHINTERRUPTENABLED
LPORTWITHINTERRUPTENABLED.
ANINTERRUPTIS
ANYOFBITS0,4,OR7BECOME1|
|---|---|---|
|,
DB
DB
DB
DB|INITIALIZEPIa
:3
PIOAC
PIOIVA
10001111B|PORTA
;OUTPUT3BYTES
;DESTINATIONISPORTACONTROL
;SETINTERRUPTVECTORFORPORTA
;BITS3,2,1,0= 1111(MODESELECT)
; BITS5,4=00(DOWTCARE)
|
|DB|10000111B|;BITS7,6=01(INPUTMODE)
;BITS3,2,1,0= 0111(INTERRUPTCONTROL)
;BITS6,5,4= 000(DON'TCARE)
;BITS7
1(ENABLEINTERRUPTS)|
|;|INITIALIZE PIO|PORTB|
|DB
DB
DB
DB
DB|4
PIOBC
PIOIVB
11001111B
10110111B|;OUTPUT4BYTES
;DESTINATIONISPORTBCONTROL
;SETINTERRUPTVECTORFORPORTB
;BITS3.2,1,0=1111(MODESELECT)
;BITS5.4=00(DON'TCARE)
;BITS7,6=11(CONTROLMODE)
;BITS3,2.1,0= 0111(INTERRUPTCONTROL)
; BIT4= 1(MASKFOLLOWS)
;BIT5= 1(ACTIVESTATEONMONITORED
;INPUTLINESIS1FORANINTERRUPT)
;BIT6= 0(INTERRUPTIFANYOFTHE
;MONITOREDINPUTLINESISACTIVE)
; BIT7=1(ENABLEINTERRUPTS)|
|DB|10010001B|;MONITORINPUTBITS0,4,AND7
;FORINTERRUPTS|
|,
DB
END|ENDOFPORTINI
o|TIALIZATIONDATA
;TERMINATOR|

---

<!-- page:404 -->
###### **Delay Milliseconds** (OELA V) 

10F 

Provides a delay of between I and 256 milliseconds, depending on the parameter supplied. A parameter value of 0 is interpreted as 256. The user must calculate the value CPMS (cycles per millisecond) to fit a particular computer. Typical values are 2000 for a 2 MHz clock, 4000 for a 4 MHz clock, and 6000 for a 6 MHz clock. 

_Procedure:_ The program simply counts down register B for the appropriate amount of time as determined by the user-supplied constant. Extra 

<!-- Start of picture text -->
Registers Used:  AF
ExecuHon Time:  I  ms  *  (A)
Program Size:  51  bytes
Data Memory Required:  None
Special case:  (A)  =  0 causes a delay of 256  ms
<!-- End of picture text -->

instructions account for the CALL instruction, RET instruction, and routine overhead without changing anything. 

###### Entry Conditions
###### Exit Conditions
Number of milliseconds to delay (l to 256) in A 

Returns after the specified delay with (A) = 0 

###### Example
|I.
Data:
Result:|(A)=numbero
Software delay
properCPM|fmilliseconds= 2A16 (4210)
 of2A16milliseconds, with
Ssupplied by user|
|---|---|---|
||Title
Name:|Delaymilliseconds
Delay|
||Purpose:|Delayfrom1to256milliseconds|
||Entry:|RegisterA
Numberofmillisecondstodelay
A 0equals256milliseconds|
||Exit:|Returnstocallingroutineafterthe
specifieddelay|

**391**

---

<!-- page:405 -->
**392** INPUT/OUTPUT 

Registers used: AF Time: 1 millisecond * Register A, Size: Program 51 bytes 

,EQUATES ;CYCLES PER MILLISECOND - USER-SUPPLIED CPMS EQU 4000 ; 2000 = 2 MHZ CLOCK ;4000 = 4 MHZ CLOCK ,6000 = 6 MHZ CLOCK 

; METHOD: 

DELAY: 

THE ROUTINE IS DIVIDED INTO 2 PARTS. THE CALL TO THE "DLY" ROUTINE DELAYS EXACTLY 1 LESS THAN THE REQUIRED NUMBER OF MILLISECONDS. THE LAST ITERATION TAKES INTO ACCOUNT THE OVERHEAD TO CALL "DELAY" AND "DLY". THIS OVERHEAD IS: ' 17 CYCLES ==> CALL DELAY 11 CYCLES ==> PUSH BC 17 CYCLES ==> CALL DLY 4 CYCLES ==) DEC A 11 CYCLES ==> RET Z 7 CYCLES ==> LD B,(CPMS/100)-1 10 CYCLES ==> POP BC 13 CYCLES T=> LD A, (DELAY) 10 CYCLES ==> RET 100 CYCLES OVERHEAD ;DO ALL BUT THE LAST MILLISECOND ;17 CYCLES FOR THE USER~S CALL PUSH BC ;11 CYCLES CALL DLY ,32 CYCLES TO RETURN FROM DLY ;DO 2 LESS THAN 1 MILLISECOND FOR OVERHEAD LD B,+(CPMS/50)-2,7 CYCLES , ;67 CYCLES 

LDLP: 

JP LDLYl ;10 CYCLES LDLY1: JP LDLY2 ;10 CYCLES LDLY2: JP LDLY3 ; 10 CYCLES LDLY3: ADD A,O ;7 CYCLES DJNZ LDLP ;13 CYCLES **;---** ;50 CYCLES ;EXIT IN 33 CYCLES POP BC ;10 CYCLES LD A,c'DELAY) ; 13 CYCLES

---

<!-- page:406 -->
10F DELAY MILLISECONDS (DELAY) **393** 

RET 

10 CYCLES 

33 CYCLES 

;**************************** ; ROUTI NE: DL Y ,PURPOSE: DELAY ALL BUT LAST MILLISECOND ; ENTRY: REOISTER A = TOTAL NUMBER OF MILLISECONDS ;EXIT: DELAY ALL BUT LAST MILLISECOND ;REOISTERS USED: AF,BC,HL 

DlY: 

###### DlP: 

DlY1 DlY2 DLY3 

DLY4: DlY5: 

,**************************** 

|DEC|A|;4CYCLES|
|---|---|---|
|RET
LD|Z
B,+(CPMS/50)-1|;5CYCLES(RETURNWHENDONE11CYCLES)
;7CYCLES
,
;16CYCLES|
|JP|DlYl|;10CYCLES|
|JP|DLY2
|;10CYCLES
|
|JP
|DlY3
|;10CYCLES
|
|ADD|A,O|,7CYCLES|
|DJNZ|DlP|;13CYCLES
,
;50CYCLES|
|;EXIT
|IN34CYCLES
||
|JP
|DlY4
|; 10CYCLES
|
|JP
NOP
|DLY5|,10CYCLES
;4CYCLES|
|**.** ..IP|DLY|;10CYCLES
**;---**
;34CYCLES|

###### SAMPLE EXECUTION: 

SC10F: 

QTRSCD: 

|;DELAY
CAll
lD|10SECONDS
 DELAY40TIMES
B,40|AT250MILLISECONDSEACH
; 40TIMES(28HEX)|
|---|---|---|
|LD
CALL|A,250
DELAY|;250MILLISECONDS(FAHEX)|
|DJNZ|QTRSCD|;CONTINUEUNTILDONE|
|JR|SC10F||
|END|||

---

<!-- page:407 -->
**Unbuffered Input/Output Using an SIO** (SINTIO) 

11A 

Performs interrupt-driven input and output using an SIO and single-character input and output buffers. Consists of the following subroutines: 

###### Registers Used:
1. INCH: AF 

2. INST: AF 

3. OUTCH: AF 

I. INCH reads a character from the input buffer. 

2. INST determines whether the input buffer is empty. 

3. OUTCH writes a character into the output buffer. 

4. OUTST determines whether the output buffer is full. 

5. INIT initializes the SIO, the interrupt vectors, and the software flags. The flags are used to manage data transfers between the main program and the interrupt service routines. 

The actual service routines are 

I. RDHDLR responds to the input interrupt by reading a character from the SIO into the input buffer. 

2. WRHDLR responds to the output interrupt by writing a character from the output buffer into the SIO. 

_Procedures_ 

1. INCH waits for a character to become available, clears the Data Ready flag (RECDF), and loads the character into the accumulator. 

2. INST sets Carry from the Data Ready flag (RECDF). 

3. OUTCH waits for the output buffer to empty, stores the character in the buffer, and sets the Character Available flag (TRNDF). If no output interrupt is expected (i.e., the interrupt 

4. OUTST: AF 

5. INIT: AF, BC, HL, I 

###### Execution nme:
- I: INCH: 72 cycles if a character is available 

2. INST: 27 cycles 

3. OUTCH: 150 cycles if the output buffer is not full and an output interrupt is expected; 75 additional cycles to send the data to the SIO if no output interrupt is expected. 

4. OUTST: 27 cycles 

5. IN IT: 618 cycles 

6. RDHDLR: 82 cycles 

7. WRHDLR: 160 cycles 

**Program Size:** 202 bytes 

**Data Memory Required:** 5 bytes anywhere in RAM for the received data (address RECDAT), Receive Data flag (address RECDF), transmit data (address TRNDAT), Transmit Data flag (address TRNDF), and Output Interrupt Expected flag address OlE) 

has been reset because it occurred when no data was available), OUTCH sends the data to the SIO immediately. 

4. OUTST sets Carry from the Character Available flag (TRNDF). 

5. IN IT clears the software flags, sets up the interrupt vectors, and initializes the SIO by placing the appropriate values in its control registers. See Subroutine WE for more details about initializing SIOs. 

6. RDHDLR reads the data, saves it in the input buffer, and sets the Data Ready flag (RECDF). 

**394**

---

<!-- page:408 -->
11A UNBUFFERED INPUT/OUTPUT USING AN SIO (SINTIO) **395** 

7. WRHDLR determines whether data is available. If not, it simply resets the output interrupt. If data is available, the program sends it to the SIO and clears the Character Available flag (TRNDF). 

The special problem here is that an output interrupt may occur when no data is available. It cannot be ignored or it will assert itself indefinitely, causing an endless loop. The solution is simply to reset the SIO's transmit interrupt without sending any data. 

But now a new problem arises when output data becomes available. That is, since the interrupt has been reset, it obviously cannot inform the system that the SIO is ready to transmit. The solution is to have a flag that indicates (with a 0 value) that the output interrupt has occurred without being serviced. This flag is called OlE (Output Interrupt Expected). 

The initialization routine clears OlE (since the SIO surely starts out ready to transmit). The output service routine clears it when an output interrupt occurs that cannot be serviced (no data is available) and sets it after sending data to the SIO (in case it might have been cleared). Now the output routine OUTCH can check OlE to determine whether an output interrupt is expected. If not, OUTCH simply sends the data immediately. 

Note that an SIO interrupt can be reset without actually sending any data. This is not possible with a PIO (see Subroutine 11 B), so the procedure there is slightly different. 

Unserviceable interrupts occur only with output devices, since input devices always have data ready to transfer when they request service. Thus, output devices cause more initialization and sequencing problems in interrupt-driven systems than do input devices. 

###### Entry Conditions
###### Exit Conditions
1. INCH: none 

2. INST: none 

3. OUTCH: character to transmit in A 

4. OUTST: none 

5. IN IT: none 

- I. INCH: character in A 

2. INST: Carry = 0 if input buffer empty, I if full 

3. OUTCH: none 

4. OUTST: Carry = 0 if output buffer empty, I if full 

5. INIT: none 

Title Simple interrupt input and output using an SIO and single character buffers Name: SINTIO

---

<!-- page:409 -->
###### **396** INTERRUPTS 

|Purpose:|Thisprogramconsistsof5subroutineswhich|
|---|---|
||perform-interruptdriveninputandoutputusing
anSIO.|
||INCH
Read acharacter
INST
Determineinputstatus(whetherinput
bufferisempty)
OUTCH
Writeacharacter
OUTST
Determineoutputstatus(whetheroutput
bufferisfull)
INIT
InitializeSIO andinterruptsystem|
|Entry:|INCH
Noparameters
INST
Noparameters
OUTCH
RegisterA=charactertotransmit
OUTST
Noparameters
INIT
Noparameters|
|Exit:|INCH
RegisterA=character
INST
Carry=0ifinputbufferisempty,
1ifcharacterisavailable
OUTCH
Noparameters
OUTST
Carry=0ifoutputbufferisnot
full,1ifitisfull
INIT
Noparameters|
|Registersused:|INCH-
AF
INST-
AF
OUTCH-
AF
OUTST-
AF
INIT - AF,BC,HL,I|
|Time:|INCH
72cyclesifacharacterisavailable
INST
27cycles|

---

<!-- page:410 -->
11A UNBUFFERED INPUT/OUTPUT USING AN SIO (SINTIO) **397** 

SIOCAD SIOCBD SIOCAS SIOCBS SIOIV SIOWV SIOEV SIORV SIOSV 

||OUTCH
150cyclesifoutputbufferisnotfull
andoutputinterruptisexpected
OUTST
27cycles
INIT
618cycles
RDHDLR
82cycles
WRHDLR
160cycles|
|---|---|
|Size:|Program 202bytes
Data
5bytes|
|,SIOE
|QUATES
|
|SIO 
ASY
16
8-B
,
11
,ARBITR
|ISPROGRAMMEDFOR:
NCHRONOUSOPERATION
XBAUDRATE
ITCHARACTERS
/2STOPBITS
ARYSIOPORTADDRESSES
 
|
|EQU
|1CH
,SIOCHANNELADATA
 
|
|EQU
|1EH
,SIOCHANNELBDATA
 
|
|EQU
|1DH
,SIOCHANNELACOMMANDS/STATUS
 
|
|EQU
|1FH
,SIOCHANNELBCOMMANDS/STATUS
 
|
|EQU|8000H
,INTERRUPTVECTOR|
|EQU|SIOIV+8
,SIOCHANNELAWRITEINTERRUPTVECTOR|
|
EQU
|SIOIV+10
,SIOCHANNELA.EXTERNAL/STATUSINTERRUPT
,VECTOR
 
|
|EQU
|SIOIV+12
,SIOCHANNELAREADINTERRUPTVECTOR
 
|
|EQU|SIOIV+14
,SIOCHANNELASPECIALRECEIVEINTERRUPT
,VECTOR|

###### ,READ CHARACTER 

###### INCH: 

INST: 

|CALL
.JR
DI
SUB|INST
NC,INCH
A|,GETINPUTSTATUS
,WAITIFNOCHARACTERAVAILABLE
,DISABLEINTERRUPTS|
|---|---|---|
|LD|(RECDF).A|,INDICATEINPUTBUFFEREMPTY|
|LD
EI
RET|A,(RECDAT>|,GETCHARACTERFROMINPUTBUFFER
,ENABLEINTERRUPTS|
|,RETURN|INPUTSTATUS|(CARRY=1 IFINPUTDATAISAVAILABLE)|
|LD
RRA
RET
,WRITE|A,(RECDF)
CHARACTER|GETDATAREADYFLAG
SETCARRYFROMDATAREADYFLAG
IFCARRY=1,CHARACTERISAVAILABLE|

---

<!-- page:411 -->
**398** INTERRUPTS 

|OUTCH:|PUSH|AF|;SAVECHARACTERTOWRITE|
|---|---|---|---|
||;WAIT|FORCHARACTERB|UFFERTOEMPTY,THENSTORENEXTCHARACTER|
|WAITDC:||||
||CALL
JR
DI
|DUTST
C,WAITOC
|;GETOUTPUTSTATUS
:WAITIFOUTPUTBUFFERISFULL
,DISABLEINTERRUPTSWHILELOOKINGAT
:SOFTWAREFLAGS
|
||POP
LD
LD|AF
<TRNDAT>,A
A,OFFH|:GETCHARACTER
;STORECHARACTERINOUTPUTBUFFER
:INDICATEOUTPUTBUFFERFULL|
||LD|<TRNDF),A||
||LD
OR|A,(OlE)
A|:TESTOUTPUTINTERRUPTEXPECTEDFLAG|
||
CALL
EI
RET|
Z,OUTDAT|,OUTPUTCHARACTERIMMEDIATELYIF
,NOOUTPUTINTERRUPTEXPECTED
;ENABLEINTERRUPTS|
|OUTST:|,OUTPU|TSTATUS(CARRY|=1IFOUTPUTBUFFERISFULL)|
||LD
RRA
RET|A,<TRNDF)|,GETTRANSMITFLAG
;SETCARRYFROMTRANSMITFLAG
;CARRY=1IFBUFFERFULL|
||;INITI|ALIZEINTERRUPT|SYSTEMANDSIO|
|**INIT:**||||
||DI||DISABLEINTERRUPTSFORINITIALIZATION|
||: INITI
SUB
|ALIZESOFTWARE 
A
|,   
FLAGS
|
||LD
|(RECDF),A
|;NOINPUTDATAAVAILABLE
|
||LD
|(TRNDF),A
|;OUTPUTBUFFEREMPTY|
||LD|(OIE),A|:NOOUTPUTINTERRUPTEXPECTED|
||||: SIOISREADYTOTRANSMITINITIALLY|
||:INITI
|ALIZEINTERRUPT
|
 
VECTORS
GETINTERRUPTPAGENUMBER|
||LD|A,SIOIVSHRa|
;|
||LD|I,A|;SETINTERRUPTVECTORINzao|
||1M|2|,INTERRUPTMODE2 -
VECTORSINTABLE
|
||||;ONINTERRUPTPAGE|
||LD
|HL,RDHDLR
|
;STOREREADVECTOR(INPUTINTERRUPT)|
||LD|(SIORV),HL||
||LD
|HL,WRHDLR
|;STOREWRITEVECTOR(OUTPUTINTERRUPT)|
||LD|(SIOWV),HL||
||LD
|HL,EXHDLR
|:STOREEXTERNAL/STATUSVECTOR|
||LD|(SIOEV),HL||
||LD
|
HL,REHDLR
|;STORERECEIVEERRORVECTOR|
||LD|(SIOSV),HL||
||; INITI|ALIZE SIO||
||
LD|
HL,SIOINT|:GETBASEOFINITIALIZATIONARRAY
|
||CALL
|IPORTS|; INITIALIZE SIO
|
||EI
RET||:ENABLEINTERRUPTS|

---

<!-- page:412 -->
11A UNBUFFERED INPUT/OUTPUT USING AN SIO (SINTIO) **399** 

||;INPUT|(READ)INTERRUPT|HANDLER|
|---|---|---|---|
|RDHDLR:||||
||PUSH|AF|:SAVEAF|
|RD1:|IN|A,(SIOCAD)
|;READDATAFROMSIO
|
||LD
LD|(RECDAT),A
A,OFFH|:SAVEDATAININPUTBUFFER|
||LD
POP
EI
RETI|(RECDF),A
AF|;INDICATEINPUTDATAAVAILABLE
;RESTOREAF
:REENABLEINTERRUPTS|
|WRHDLR:|:OUTPUT|(WRITE)INTERRU|PTHANDLER|
||PUSH|AF||
||LD
RRA|A.<TRNDF)|;GETDATAAVAILABLEFLAG|
||,..IR
CALL
JR|NC.NODATA
OUTDAT
WRDONE|,JUMPIFNODATATOTRANSMIT
:OUTPUTDATATOSIO|

- :IF AN OUTPUT INTERRUPT OCCURS WHEN NO DATA IS AVAILABLE. WE MUST RESET IT TO AVOID AN ENDLESS LOOP. LATER. WHEN A CHARACTER BECOMES AVAILABLE, WE NEED TO KNOW THAT AN OUTPUT INTERRUPT HAS OCCURRED WITHOUT BEING SERVICED. THE KEY HERE 

- ; IS THE OUTPUT INTERRUPT EXPECTED FLAG OlE. THIS FLAG IS CLEARED WHEN AN OUTPUT INTERRUPT HAS OCCURRED BUT HAS NOT 

- BEEN SERVICED. IT IS ALSO CLEARED INITIALLY SINCE THE SIO STARTS OUT READY. OlE IS SET WHENEVER DATA IS ACTUALLY SENT TO THE SIO. THUS THE OUTPUT ROUTINE OUTCH CAN CHECK OlE TO DETERMINE WHETHER TO SEND THE DATA IMMEDIATELY 

- : OR WAIT FOR AN OUTPUT INTERRUPT. 

;THE PROBLEM IS THAT AN.OUTPUT DEVICE MAY REQUEST SERVICE BEFORE THE COMPUTER HAS ANYTHING TO SEND (UNLIKE AN INPUT DEVICE THAT HAS DATA WHEN IT REQUESTS SERVICE). THE OlE FLAG SOLVES THE PROBLEM OF AN UNSERVICED OUTPUT INTERRUPT ASSERTING ITSELF REPEATEDLY. WHILE STILL ENSURING THE RECOGNITION OF OUTPUT INTERRUPTS. 

###### NODATA: 

||SUB|A||
|---|---|---|---|
||LD
|(OIE).A
|;DONOTEXPECTANINTERRUPT
|
||OUT
LD
OUT|(SIOCAS),A
A,00101000B
(SIOCAS),A|;SELECTREGISTER0
;RESETSIOTRANSMITTERINTERRUPT|
|WRDONE:|POP
EI
RETI|AF|;RESTOREAF|
|EXHDLR:|;EXTER|NAL/STATUSCHAN|GEDINTERRUPTHANDLER|
||PUSH|AF||
||LD
OUT|A.00010000B
(SIOCAS).A|;RESETSTATUSINTERRUPT
|
||EI||;DCDORCTSCHANGEDSTATE,ORABREAK|

WRDONE:

---

<!-- page:413 -->
###### **400** INTERRUPTS 

POP AF , WAS DETECTED RETI ,SERVICE HERE IF NECESSARY ,SPECIAL RECEIVE ERROR INTERRUPT REHDLR: PUSH AF LD A.OOll0000B ,RESET RECEIVE ERROR INTERRUPT OUT (SIOCAS).A EI ;FRAMING ERROR OR OVERRUN ERROR POP AF , OCCURRED RETI ,SERVICE HERE IF NECESSARY 

,************************************* ; ROUTINE: OUTDAT ,PURPOSE: SEND CHARACTER TO SIO ,ENTRY: TRNDAT = CHARACTER ,EXIT: NONE ,REGISTERS USED: AF 

OUTDAT: 

,*************************************** 

LD A. <TRNDAT> ,GET DATA FROM OUTPUT BUFFER OUT (SIOCAD).A 1SEND DATA TO SIO SUB A ,INDICATE OUTPUT BUFFER EMPTY LD <TRNDF) .A DEC A : INDICATE OUTPUT INTERRUPT EXPECTED LD (OlE) .A , OlE = FF HEX RET 

,************************************** ,ROUTINE: IPORTS ,PURPOSE: INITIALIZE 1/0 PORTS ,ENTRY: HL = BASE ADDRESS OF INITIALIZATION ARRAY ;EXIT: DATA OUTPUT TO PORTS ,REGISTERS USED: AF.BC.HL 

,************************************ IPORTS: ,GET NUMBER OF DATA BYTES TO SEND TO CURRENT PORT ,EXIT IF NUMBER OF BYTES IS O. INDICATING TERMINATOR LD A.(HL) ,GET NUMBER OF BYTES OR A ,TEST FOR ZERO (TERMINATOR) RET Z ,RETURN IF NUMBER OF BYTES = 0 LD B.A INC HL ,POINT TO PORT ADDRESS (NEXT BYTE) IC = PORT ADDRESS ,HL = BASE ADDRESS OF OUTPUT DATA LD C.(HL) ,GET PORT ADDRESS INC HL ,POINT TO FIRST DATA VALUE (NEXT BYTE) ,OUTPUT DATA AND CONTINUE TO NEXT PORT OTI R ,SEND DATA VALUES TO PORT JR I PORTS ,CONTINUE TO NEXT PORT ENTRY 

,SIO INITIALIZATION DATA

---

<!-- page:414 -->
11A UNBUFFERED INPUT/OUTPUT USING AN SIO (SINTIO) **401** 

SIOINT: 

###### ;RESET CHANNEL A 

|DB
|1
|:OUTPUT1BYTE
|
|---|---|---|
|DB
|SIOCAS
|;DESTINATIONISCHANNELACOMMAND/STATUS
|
|DB|00011000B|;SELECTWRITEREGISTER0
|
|||;BITS2,1,0=0(WRITEREGISTER0)
|
|||;BITS5.4.3=011(CHANNELRESET)
|
|||;BITS7,6=0(DONOTCARE)|

|;SET
|INTERRUPTVECTOR 
|ANDALLOWSTATUSTOAFFECTIT
|
|---|---|---|
|DB|4|:OUTPUT2BYTES|
|DB
|SIOCBS
|;DESTINATIONISCOMMANDREGISTERB
|
|DB
|00000010B
|
ISELECTWRITEREGISTER2
|
|DB
DB
|SIOIVANDOFFH
00000001B
|
;SETINTERRUPTVECTORFORSIO
:SELECTWRITEREGISTER1
|
|DB|00000100B|;ALLOWSTATUSTOAFFECTVECTOR|
|; INIT
DB
DB|IALIZECHANNELA
8
SIOCAS|:OUTPUT8BYTES
;DESTINATIONISCOMMANDREGISTERA|
|; INIT
DB
DB|IALIZEBAUDRATE
00010100B
01001000B
|CONTROL
:SELECTWRITEREGISTER4
:RESETEXTERNAL/STATUSINTERRUPT
;BIT 0=0(NOPARITY)
;BIT 1=0(DON'TCARE)
:BITS3.2=10 (11/2STOPBITS)
;BITS5,4=00<nOWTCARE)
;BITS7,6=01(16TIMESCLOCK)|
|;INIT
DB
DB|IALIZERECEIVECO
00000011B
11000001B|NTROL
;SELECTWRITEREGISTER3
:BIT 0=1(RECEIVEENABLE)
: BITS4,3,2,1=0(DON"TCARE)
;BIT 5=0(NOAUTOENABLE)
;BIT7,6=11(RECEIVE8BITS/CHAR)|
|; INIT
|IALIZETRANSMIT
 
C|ONTROL
|
|DB
DB|00000101B
11101010B|;SELECTWRITEREGISTER5
;BIT 0=0(NOCRCONTRANSMIT)
;BIT 1=1(REQUESTTOSEND)
;BIT 2=0(DON'TCARE)
;BIT 3=1(TRANSMITENABLE)
;BIT 4=0(DONOTSENDBREAK)
;BITS6,5=11(TRANSMIT8BITS/CHAR)
;BIT 7=1(DATATERMINALREADY)|
|DB
DB|00000001B
00011011B|
;SELECTWRITEREGISTER1
:BIT 0=1(EXTERNALINTERRUPTS)
;BIT 1=1(ENABLETRANSMITINTERRUPT)
IBIT 2=0(DONOTCARE)
;BITS4,3=11(RECEIVEINTERRUPTSON
;ALLCHARS,PARITYDOESNOTAFFECT
:VECTOR)
;BITS7,6,5=000(NOWAIT/READY
:FUNCTION)|

---

<!-- page:415 -->
**402** INTERRUPTS 

||DB|0
;TERMINATORFORINITIALIZATIONARRAY|
|---|---|---|
||;DATASE|CTION|
|RECDAT:|
DS|1
;RECEIVEDATA|
|RECDF:|DS|1
;RECEIVEDATAFLAG
|
|TRNDAT:
TRNDF:|DS
DS|1
1
;(0=NODATA.FF=DATAAVAILABLE)
;TRANSMITDATA
;TRANSMITDATAFLAG
;(0=BUFFEREMPTY.FF=BUFFERFULL)|
|OlE:|DS|1
   
;OUTPUTINTERRUPTEXPECTED
;(0=NOINTERRUPTEXPECTED,
;FF=INTERRUPTEXPECTED)|
||SAMPLE|EXECUTION:|
||;CHARAC
|TEREQUATES
|
|ESCAPE
TESTCH|EQU
EQU|lBH
;ASCIIESCAPECHARACTER
;TESTCHARACTER=A
.'A·'|
|SCllA:|||
||CALL|INIT
; INITIALIZE SIO.INTERRUPTSYSTEM|
||;SIMPLE
:UNTIL|EXAMPLE- READANDECHOCHARACTERS
ANESCISRECEIVED|
|LOOP:|||
||CALL
|INCH
;READCHARACTER
|
||PUSH|AF|
||
CALL
|OUTCH
;ECHOCHARACTER
|
||POP|AF|
||CP
JR|ESCAPE
;ISCHARACTERANESCAPE?
NZ.LOOP
;STAYINLOOPIFNOT|
||;ANASY
;OUTPU
;INPUT|NCHRONOUSEXAMPLE
T"AnTOCONSOLECONTINUOUSLY.BUTALSOLOOKAT
SIDE.READINGANDECHOINGANYINPUTCHARACTERS|
|ASYNLP:|||
||,OUTPUT
CALL
JR|AN"A"IF
OUTST
C.ASYNLP
OUTPUTISNOTBUSY
,ISOUTPUTBUSY?
:JUMPIF ITIS|
||LD|A.TESTCH|
||CALL|OUTCH
;OUTPUTTESTCHARACTER|
||,CHECK 
,ECHOC
,EXITO|INPUTPORT
HARACTERIFONEISAVAILABLE
NESCAPECHARACTER|
||
CALL|INST
; ISINPUTDATAAVAILABLE?|
||JR
|NC.ASYNLP
;JUMPIFNOT(SENDANOTHER"A")
 
|
||CALL
|INCH
;GETCHARACTER
 
|
||CP|ESCAPE
;ISITANESCAPE?|
||JR|
Z.DONE
;BRANCHIFITIS|

---

<!-- page:416 -->
11A UNBUFFERED INPUT/OUTPUT USING AN SIO (SINTIO) **403** 

**DONE:** 

**CALL OUTCH ,ELSE ECHO CHARACTER JP ASVNLP ;AND CONTINUE JP LOOP END**

---

<!-- page:417 -->
**Unbuffered Input/Output Using a PIO** (PINTIO) 

11 B 

Performs interrupt-driven input and output using a PIO and single-character input and output buffers. It consists of the following subroutines: 

###### Registers Used:
- I. INCH: AF 

2. INST: AF 

3. OUTCH: AF 

1. INCH reads a character from the input buffer. 

2. INST determines whether the input buffer is empty. 

4. OUTST: AF 

5. IN IT: AF, BC, HL, I 

###### Execution Time:
- I. INCH: 72 cycles if a character is available 

2. INST: 27 cycles 

3. OUTCH writes a character into the output buffer. 

4. OUTST determines whether the output buffer is full. 

5. INIT initializes the PI~, the interrupt vectors, and the software flags. The flags are used to manage data transfers between the main program and the interrupt service routines. 

The actual service routines are 

1. RDHDLR responds to the input interrupt by reading a character from the PIO into the input buffer. 

2. WRHDLR responds to the output interrupt by writing a character from the output buffer into the PI~. 

_Procedures_ 

1. INCH waits for a character to become available, clears the Data Ready flag (RECDF), and loads the character into the accumulator. 

2. INST sets Carry from the Data Ready flag (RECDF). 

3. OUTCH waits for the output buffer to empty, stores the character in the buffer, and sets the Character Available flag (TRNDF). If no output interrupt is expected (i.e., the interrupt 

3. OUTCH: 150 cycles if the output buffer is not full and an output interrupt is expected; 93 additional cycles to send the data to the PIO if no output interrupt is expected. 

4. OUTST: 27 cycles 

5. IN IT: 377 cycles 

6. RDHDLR: 82 cycles 

7. WRHDLR: 178 cycles 

**Program Size:** 166 bytes 

**Data Memory Required:** 5 bytes anywhere in RAM for the received data (address RECDAT). Receive Data flag (address RECDF), transmit data (address TRNDAT), Transmit Data flag (address TRNDF), and Output Interrupt Expected flag (address OlE) 

has been disabled because it occurred when no data was available), OUTCH sends the data to the PIO immediately. 

4. OUTST sets Carry from the Character Available flag (TRNDF). 

5. INIT clears the software flags, sets up the interrupt vectors, and initializes the PIO by loading its control registers and interrupt vector. See Chapter 1 and Subroutine WE for more details about initializing PI~s. 

6. RDHDLR reads the data, saves it in the input buffer, and sets the Data Ready flag (RECDF). 

###### 404

---

<!-- page:418 -->
11B UNBUFFERED INPUT/OUTPUT USING A PIO (PINTIO) **405** 

7. WRHDLR determines whether data is available. If not, it simply disables the output (PIa port B) interrupt. If data is available, WRHDLR sends it to the PIa and clears the Character Available flag (TRNDF). 

The special problem here is that an output interrupt may occur when no data is available. It cannot simply be ignored or it will assert itself indefinitely, causing an endless loop. The solution is simply to disable the output interrupt from PIa port B. 

But now a new problem arises when output data becomes available. That is, since the interrupt has been disabled, it obviously cannot inform the system that the output device is ready for data. The solution is to have a flag that indicates (with a 0 value) that the output interrupt has occurred without being serviced. This flag is called OlE (Output Interrupt Expected). 

The initialization routine clears OlE (since the output device surely starts out ready for data). The output service routine clears it when an output interrupt occurs that cannot be serviced (no data is available) and sets it after sending data to the PIa (in case it might have been cleared). Now the output routine OUTCH can check OlE to determine whether an output interrupt is expected. If not, OUTCH simply sends the data immediately. 

Note that a PIa interrupt cannot be cleared without actually sending any data. This is possible with an SIO (see Subroutine llA), so the procedure there is slightly different. 

Unserviceable interrupts occur only with output devices, since input devices always have data ready to transfer when they request service. Thus, output devices cause more initialization and sequencing problems in interrupt-driven systems than do input devices. 

###### Entry Conditions
###### Exit Conditions
1. INCH: none 

2. INST: none 

3. OUTCH: character to transmit in A 

4. OUTST: none 

5. INIT: none 

1. INCH: character in A 

2. INST: Carry = 0 if input buffer empty, 1 if full 

3. OUTCR: none 

4. OUTST: Carry = 0 if output buffer empty, 1 if full 

5. INIT: none 

Title Simple interrupt input and output usinQ a zao PIa and single character buffers Name: PINTIO

---

<!-- page:419 -->
**406** INTERRUPTS 

|Purpose:|Thisprogramconsistsof5subroutineswhich
performinterruptdriveninputandoutputusing
a_Z80_PIO.|
|---|---|
||INCH
Read acharacter
INST
Determineinputstatus(whetherinput
bufferisempty)
OUTCH
Writeacharacter
OUTST
Determineoutputstatus(whetheroutput
bufferisfull)
INIT
InitializePIOandinterruptsystem|
|Entry:|INCH
Noparameters
INST
Noparameters
OUTCH
RegisterA=charactertotransmit
OUTST
Noparameters
INIT
Noparameters|
|Exit:|INCH
RegisterA=character
INST
Carry=0ifinputbufferisempty,
1ifcharacterisavailable
OUTCH
Noparameters
OUTST
Carry=0ifoutputbufferisnot
full,1ifitisfull
INIT
Noparameters|
|Registersused:|INCH
A.F
INST
A,F
OUTCH
A,F
OUTST
A,F
INIT
A,F,eC,HL,I|

###### Exit : 

Registers used: INCH

---

<!-- page:420 -->
11B UNBUFFERED INPUT/OUTPUT USING A PIO (PINTIO) **407** 

||Time:||INCH
|
|---|---|---|---|
||||72cyclesifacharacterisavailable
INST
27cycles
OUTCH
150cyclesifoutputbufferisnotfull
andoutputinterruptisexpected
OUTST
27cycles
INIT
377cycles
RDHDLR
82cycles
WRHDLR
178cycles|
||Size:||Program166bytes
 
|
||||Data
5bytes|
||;PIOE
; PIO
POR
POR
;ARBITR
|Q
IS
T
T
A|UATES
 PROGRAMMED
AINPUT
BOUTPUT
RYPIOPORT
FOR:
ADDRESSES
 
|
|PIOAD
|EQU
||90H
 
;PORTADATA
|
|PIOAC
|EQU
||91H
 
;PORTACONTROL
|
|PIOBD|EQU||92H
;PORTBDATA|
|
PIOBC|
EQU||93H
 
:PORTBCONTROL|
|
INTRPV|
EQU||
8000H
;BASEOFINTERRUPTVECTORS|
|PIOIVA|EQU||INTRPV
;INTERRUPTVECTORFORPORTA|
|PI0IVB|EQU||INTRPV+2
;INTERRUPTVECTORFORPORTB|
||:READ|C|HARACTER|
|INCH:||||
||CALL||INST
~GETINPUTSTATUS|
||JR
||NC,INCH
;WAITIFNOCHARACTERAVAILABLE
|
||Dl
||
;DISABLEINTERRUPTS|
||SUB||A|
||LD
LD
El
RET||(RECDF),A
A.(RECDAT)
;INDICATEINPUTBUFFEREMPTY
:OETCHARACTERFROMINPUTBUFFER
;REENABLEINTERRUPTS|
||~RETUR|N|INPUTSTATUS(CARRY=1 IFINPUTDATAISAVAILABLE)|
|INST:||||
||LD||A,(RECDF)
;GETDATAREADYFLAG|
||RRA||
 
;SETCARRYFROMDATAREADYFLAG|
||RET||
: IFCARRY=1,CHARACTERISAVAILABLE|
||;WRITE||CHARACTER|
|OUTCH:||||
||PUSH||AF
:SAVECHARACTERTOWRITE|

---

<!-- page:421 -->
**408** INTERRUPTS 

|WAITOC:|;WAITF|ORCHARACTERBU|FFERTOEMPTY,THENSTORENEXTCHARACTER|
|---|---|---|---|
||CALL|OUTST|;GETOUTPUTSTATUS|
||JR
01
POP
LD
LD
LD|C,WAITOC
AF
<TRNDAT>.A
A.OFFH
<TRNDF)'A|
;WAITIFOUTPUTBUFFERISFULL
:DISABLEINTERRUPTSWHILELOOKINGAT
~SOFTWAREFLAGS
:GETCHARACTER
:STORECHARACTERINOUTPUTBUFFER
:INDICATEOUTPUTBUFFERFULL|
||
LD
OR|
A,(OIE)
A|:TESTOUTPUTINTERRUPTEXPECTEDFLAG|
||
CALL
EI
RET|
Z.OUTDAT|:OUTPUTCHARACTERIMMEDIATELYIF
:NOOUTPUTINTERRUPTEXPECTED
:ENABLEINTERRUPTS|
|OUTST:|,OUTPUT|STATUS(CARRY|=1 IFOUTPUTBUFFERISFULL)|
||LD
RRA
RET|A.<TRNDF)|;GETTRANSMITFLAG
~SETCARRYFROMTRANSMITFLAG
;CARRY=1IFOUTPUTBUFFERFULL|
|INIT:|: INITIAL|IZE PIOANDIN|TERRUPTSYSTEM|
||DI||:DISABLEINTERRUPTS|
||
;INITIAL
SUB|IZESOFTWARE
A
F|
LAGS
|
||LD
|(RECDF>.A
|;NOINPUTDATAAVAILABLE
|
||LD
|(TRNDF>.A
|:OUTPUTBUFFEREMPTY
|
||LD|(OIE>.A|:NOOUTPUTINTERRUPTEXPECTED
|
||||:DEVICEISREADYINITIALLY|
||~INITIA
LD|LIZEINTERRUPT
A.INTRPVSHR8
|
VECTORS
 
:GETHIGHBYTEOFINTERRUPTPAGE
|
||LD
|I.A
|;SETINTERRUPTVECTORINzao
   
|
||1M|2|;INTERRUPTMODE2 -
VECTORSINTABLE
~ONINTERRUPTPAGE|
||LD
|HL.RDHDLR
|,STOREREADVECTOR(INPUTINTERRUPT)|
||LD
|(PIOIVA).HL
||
||LD|HLWRHDLR|STOREWRITEVECTOR(OUTPUTINTERRUPT)|
||
LD|.
(PIOIVB).HL|,|
||,INITIAL|IZE PIO||
||LD
CALL|HL.PIOINT
IPORTS|:BASEADDRESSOFINITIALIZATIONARRAY
; INITIALIZE PIO|
||
EI
RET||
,ENABLEINTERRUPTS|
||;INPUT|(READ)INTERRUP|THANDLER|
|RDHDLR:||||
||PUSH|AF||
||IN|A.(PIOAD)|:READDATAFROMPIO|
||LD|
(RECDAT>.A|,SAVEDATAININPUTBUFFER|

---

<!-- page:422 -->
11B UNBUFFERED INPUT/OUTPUT USING A PIO (PINTIO) **409** 

LD A,OFFH ;INDICATE INPUT DATA AVAILABLE LD (RECDF),A POP AF EI ;REENABLE INTERRUPTS RETI 

WRHDLR: 

;OUTPUT (WRITE) INTERRUPT HANDLER PUSH AF LD A, <TRNDF) ;GET DATA AVAILABLE FLAG RRA JR NC,NODATA ;JUMP IF NO DATA TO TRANSMIT CALL OUTDAT ;OUTPUT DATA TO PIO JR WRDONE 

;IF AN OUTPUT INTERRUPT OCCURS WHEN NO DATA IS AVAILABLE, WE MUST DISABLE IT TO AVOID AN ENDLESS LOOP. LATER, WHEN A CHARACTER BECOMES AVAILABLE. WE NEED TO KNOW THAT AN OUTPUT INTERRUPT HAS OCCURRED WITHOUT BEING SERVICED. THE KEY HERE ; IS THE OUTPUT INTERRUPT EXPECTED FLAG OlE. THIS FLAG IS CLEARED WHEN AN OUTPUT INTERRUPT HAS OCCURRED BUT HAS NOT BEEN SERVICED. IT IS ALSO CLEARED INITIALLY SINCE THE OUTPUT DEVICE IS ASSUMED TO START OUT READY. OlE IS SET , WHENEVER DATA IS ACTUALLY SENT TO THE PIO. THUS THE OUTPUT ROUTINE OUTCH CAN CHECK OlE TO DETERMINE WHETHER TO SEND THE DATA ; IMMEDIATELY OR WAIT FOR AN OUTPUT INTERRUPT. ;THE PROBLEM IS THAT AN OUTPUT DEVICE MAY REQUEST SERVICE BEFORE THE COMPUTER HAS ANYTHING TO SEND (UNLIKE AN INPUT DEVICE THAT HAS DATA WHEN IT REQUESTS SERVICE). THE OlE FLAG SOLVES , THE PROBLEM OF AN UNSERVICED OUTPUT INTERRUPT ASSERTING ITSELF REPEATEDLY, WHILE STILL ENSURING THE RECOGNITION OF OUTPUT INTERRUPTS. 

NODATA: 

SUB A LD (OlE) .A ; INDICATE NO OUTPUT INTERRUPT EXPECTED LD A.OOOOOOllB ,DISABLE OUTPUT INTERRUPTS OUT (PIOBC).A 

WRDONE: 

POP AF ;RESTORE REGISTERS EI RETI 

'************************************* ; ROUTINE: OUTDAT ; PURPOSE: SEND CHARACTER TO PIO PORT B ; ENTRY: TRNDAT = CHARACTER ,EXIT: NONE ;REGISTERS USED: AF ;*************************************** OUTDAT: LD A. <TRNDAT> ;GET DATA FROM OUTPUT BUFFER OUT (PIOBD).A ,SEND DATA TO PIO SUB A ; INDICATE OUTPUT BUFFER EMPTY

---

<!-- page:423 -->
**410** INTERRUPTS 

LD (TRNDF),A DEC A ;INDICATE OUTPUT INTERRUPT EXPECTED LD (OIE),A ; OlE = FF HEX LD A,10000011B ;ENABLE OUTPUT INTERRUPTS OUT (PIOBC).A RET 

;************************************** ; ROUTINE: IPORTS ; PURPOSE: INITIALIZE I/O PORTS ; ENTRY: HL = BASE ADDRESS OF INITIALIZATION ARRAY :EXIT: DATA OUTPUT TO PORTS ;REGISTERS USED: AF,BC,HL ;************************************ IPORTS: ;GET NUMBER OF DATA BYTES TO SEND TO CURRENT PORT ;EXIT IF NUMBER OF BYTES IS O. INDICATING TERMINATOR LD A, (HU ; GET NUMBER OF BYTES OR A ;TEST FOR ZERO (TERMINATOR) RET Z :RETURN IF NUMBER OF BYTES = 0 LD B,A INC HL ;POINT TO PORT ADDRESS (NEXT BYTE) :C = PORT ADDRESS ;HL = BASE ADDRESS OF OUTPUT DATA LD C.(HL) :GET PORT ADDRESS INC HL ;POINT TO FIRST DATA VALUE (NEXT BYTE) ;OUTPUT DATA AND CONTINUE TO NEXT PORT OTIR ;SEND DATA VALUES TO PORT JR IPORTS tCONTINUE TO NEXT PORT ENTRY ;PIO INITIALIZATION DATA t PORT A = INPUT ; PORT B = OUTPUT PIOINT: DB 3 ;OUTPUT 3 BYTES DB PIOAC tDESTINATION IS PORT A CONTROL DB PIOIVA AND OFFH ;SET INTERRUPT VECTOR FOR PORT A DB 10001111B ;BITS 3,2,1,0 = 1111 (MODE SELECT) ; BITS 5,4 = 00 (DON"T CARE) ;BITS 7,6 = 01 (INPUT MODE) DB 10000111B ;BITS 3.2.1.0 = 0111 (INTERRUPT CONTROL) :BITS 6.5.4 = 000 (DON'T CARE) ;BITS 7 = 1 (ENABLE INTERRUPTS) DB 3 :OUTPUT 3 BYTES DB PIOBC tDESTINATION IS PORT B CONTROL DB PIOIVB AND OFFH ;SET INTERRUPT VECTOR FOR PORT B DB 11001111B ;BITS 3,2,1,0 = 1111 (MODE SELECT) ;BITS 5,4 = 00 (DON'T CARE) ;BITS 7.6 = 00 (CONTROL MODE) DB 00000111B :BITS 3.2.1.0 = 0111 (INTERRUPT CONTROL) :BIT 4,5,6 = 000 (DON'T CARE) ;BITS 7 = 0 (DISABLE INTERRUPTS) 

PIOINT:

---

<!-- page:424 -->
11 B UNBUFFERED INPUT/OUTPUT USING A PIO (PINTIO) **411** 

DB 0 ;TERMINATOR FOR INITIALIZATION ARRAY ; DATA SECTION RECDAT: DS 1 ;RECEIVE DATA RECDF: DS 1 ;RECEIVE DATA FLAG ; (0 = NO DATA. FF = DATA) TRNDAT: DS 1 ;TRANSMIT DATA TRNDF: DS 1 ;TRANSMIT DATA FLAG ; (0 = BUFFER EMPTY. FF = BUFFER FULL) OlE: DS 1 ;OUTPUT INTERRUPT EXPECTED ; (0 = NO INTERRUPT EXPECTED, ; FF = INTERRUPT EXPECTED) SAMPLE EXECUTION: ;CHARACTER EQUATES ESCAPE EQU 1BH ; ASCI I ESCAPE CHARACTER TESTCH EQU ~A~ ;TEST CHARACTER = A SCllB: CALL INIT ; INITIALIZE PIO, INTERRUPT SYSTEM ;SIMPLE EXAMPLE - READ AND ECHO CHARACTERS : UNTIL AN ESC IS RECEIVED LOOP: CALL INCH ;READ CHARACTER PUSH AF CALL OUTCH ;ECHO CHARACTER POP AF CP ESCAPE ;IS CHARACTER AN ESCAPE? • .JR NZ,LOOP ;STAY IN LOOP IF NOT ;AN ASYNCHRONOUS EXAMPLE ; OUTPUT "A" TO CONSOLE CONTINUOUSLY. BUT ALSO LOOK AT ; INPUT SIDE, READING AND ECHOING ANY INPUT CHARACTERS 

###### LOOP: 

ASYNLP: ;OUTPUT AN "A" IF OUTPUT IS NOT BUSY CALL OUTST ;IS OUTPUT BUSY? JR C,ASYNLP ;JUMP IF IT IS LD A,TESTCH CALL OUTCH ;OUTPUT TEST CHARACTER ;CHECK INPUT PORT ;ECHO CHARACTER IF ONE IS AVAILABLE ,EXIT ON ESCAPE CHARACTER CALL INST ;IS INPUT DATA AVAILABLE? JR NC.ASYNLP ;JUMP IF NOT (SEND ANOTHER "A") CALL INCH ;GET THE CHARACTER CP ESCAPE ;IS IT AN ESCAPE CHARACTER?

---

<!-- page:425 -->
**412** INTERRUPTS 

JR Z.ASDONE I JUMP IF IT IS CALL OUTCH ;ELSE ECHO CHARACTER JP ASVNLP ;AND CONTINUE ASDONE: JP LOOP END

---

<!-- page:426 -->
11C 

###### **Buffered Input/Output Using an SIO** (SINTB) 

Performs interrupt-driven input and output using an SIO and multiple-character buffers. Consists of the following subroutines: 

1. INCH reads a character from the input buffer. 

###### Registers Used:
- I. INCH: AF, C, DE, HL 

2. INST: AF 

3. OUTCH: AF, DE, HL 

4. OUTST: AF 

5. INIT: AF, BC, HL, I 

2. INST determines whether the input buffer is empty. 

3. OUTCH writes a character into the output buffer. 

4. OUTST determines whether the output buffer is full. 

5. INIT initializes the buffers, the interrupt system, and the SIO. 

The actual service routines are 

1. RDHDLR responds to the input interrupt by reading a character from the SIO into the input buffer. 

2. WRHDLR responds to the output interrupt by writing a character from the output buffer into the SIO. 

###### _Procedures_ 

1. INCH waits for a character to become available, gets the character from the head of the input buffer, moves the head up one position, and decreases the input buffer counter by 1. 

2. INST clears Carry if the input buffer counter is 0 and sets it otherwise. 

3. OUTCH waits until there is space in the output buffer (that is, until the output buffer is not full), stores the character at the tail of the buffer, moves the tail up one position, and increases the output buffer counter by 1. 

###### Execution TIme:
- I. INCH: 197 cycles if a character is available 

2. INST: 39 cycles 

3. OUTCH: 240 cycles if the output buffer is not full and an output interrupt is expected; 160 additional cycles to send the data to the SIO if no output interrupt is expected. 

4. OUTST: 34 cycles 

5. INIT: 732 cycles 

6. RDHDLR: 249 cycles 

7. WRHDLR: 308 cycles 

**Program Size:** 299 bytes 

**Data Memory Required:** 11 bytes anywhere in RAM for the heads and tails of the input and output buffers (2 bytes starting at addresses IHEAD, ITAIL, OHEAD, and OTAIL, respectively), the numbers of characters in the buffers (2 bytes at addresses ICNT and OCNT), and the Output Interrupt Expected flag (address OlE). This does not include the actual input and output buffers. 

4. OUTST sets Carry if the output buffer counter is equal to the buffer's length (i.e., if the output buffer is full) and clears Carry otherwise. 

5. INIT clears the buffer counters, sets both the heads and the tails of the buffers to their base addresses, sets up the interrupt vectors, and initializes the S 10 by storing the appropriate values in its control registers. See Subroutine WE for more details about initializing SIOs. IN IT also clears the Output Interrupt Expected flag, indicating that the SIO is initially ready to transmit data. 

**413**

---

<!-- page:427 -->
###### **414** INTERRUPTS 

6. RDHDLR reads a character from the SIO. If there is room in the input buffer, it stores the character at the tail of the buffer, moves the tail up one position, and increases the input buffer counter by 1. If the buffer is full, RDHDLR simply discards the character. 

7. WRHDLR determines whether output data is available. If not, it simply resets the output interrupt. If data is available, WRHDLR obtains a character from the head of the output buffer, moves the head up one position, and decreases the output buffer counter by 1. 

The new problem with multiple-character buffers is the management of queues. The main program must read the data in the order in which the input interrupt service routine receives it. Similarly, the output interrupt service routine must send the data in the order in which the main program stores it. Thus, there are the following requirements for handling input: 

1. The main program must know whether the input buffer is empty. 

2. If the input buffer is not empty, the main program must know where the oldest character is (that is, the one that was received first). 

3. The input interrupt service routine must know whether the input buffer is full. 

4. If the input buffer is not full, the interrupt service routine must know where the next empty place is (that is, where it should store the new character). 

The output interrupt service routine and the main program have similar requirements for the output buffer, although the roles of sender and receiver are reversed. 

Requirements 1 and 3 are met by maintaining a counter leNT. INIT initializes leNT to 0, the interrupt service routine adds 1 to it whenever it 

receives a character (assuming the buffer is not full), and the main program subtracts 1 from it whenever it removes a character from the buffer. Thus, the main program can determine whether the input buffer is empty by checking if leNT is O. Similarly, the interrupt service routine can determine whether the input buffer is full by checking if leNT is equal to the size of the buffer. 

Requirements 2 and 4 are met by maintaining two pointers, IHEAD and ITAIL, defined as follows: 

1. ITAIL contains the address of the next empty location in the input buffer. 

2. IHEAD contains the address of the oldest character in the input buffer. 

INIT initializes IHEAD and ITAIL to the base address of the input buffer. Whenever the interrupt service routine receives a character, it places it in the buffer at !TAIL and moves !TAIL up one position (assuming that the buffer is not full). Whenever the main program reads a character, it removes it from the buffer at IHEAD and moves IHEAD up one position. Thus, IHEAD "chases" !TAIL across the buffer with the service routine entering characters at one end (the tail) while the main program removes them from the other end (the head). 

The occupied part of the buffer could thus start and end anywhere. If either IHEAD or !TAIL goes beyond the end of the buffer, the program simply sets it back to the buffer's base address, thus providing wraparound. That is, the occupied part of the buffer could start near the end (say, at byte #195 of a 200-byte buffer) and continue back past the beginning (say, to byte #10). Then IHEAD would be BASE+ 194, ITAIL would be BASE+9, and the buffer would contain 15 characters occupying addresses BASE+ 194 through BASE+ 199 and BASE through BASE+8.

---

<!-- page:428 -->
11 C BUFFERED INPUT/OUTPUT USING AN SIO (SINTB) **415** 

###### Entry Conditions
###### Exit Conditions
1. INCH: none 

2. INST: none 

3. OUTCR: character to transmit in A 

4. OUTST: none 

5. INIT: none 

1. INCH: character in A 

2. INST: Carry = 0 if input buffer empty, 1 if otherwise 

3. OUTCR: none 

4. OUTST: Carry = 0 if output buffer not full, 1 if full 

5. INIT: none 

|**Title**|**Interruptinputandoutputusinga ZSOSIO and**
**multiple-characterbuffers**|
|---|---|
|**Name:**|**SINTB**|
|**Purpose:**|**Thisprogramconsistsof5 subroutineswhich**
**performinterruptdriveninputandoutputusing**
**aZSOSIO.**|
||**INCH**
**Read acharacter**
**INST**
**Determineinputstatus(whetherinput**
**bufferisempty)**
**OUTCH**
**Writea character**
**OUTST**
**Determineoutputstatus(whetheroutput**
**bufferisfull)**
**INIT**
**InitializeSIO andinterruptsystem**|
|**Entry:**|**INCH**
**Noparameters**
**INST**
**Nopat'ameters**
**OUTCH**
**RegisterA = charactertotransmit**
**OUTST**
**Noparameters**
**INIT**
**Noparameters**|

---

<!-- page:429 -->
###### **416** INTERRUPTS 

|Exit:|INCH
RegisterA=character
INST
Carry=0ifinputbufferisempty,
1ifcharacterisavailable
OUTCH
Noparameters
OUT5T
Carry=0ifoutputbufferisnot
full.1ifitisfull
INIT
Noparameters|
|---|---|
|Reqistersused:|INCH
AF,C,DE,HL
INST
AF
OUTCH
AF,DE,HL
OUTST
AF
INIT
AF,BC,HL,I|
|Time:|INCH
Approximately197cyclesifacharacteris
available
INST
39cycles
OUTCH
Approximately240cyclesifoutputbuffer
isnotfullandoutputinterruptisexpected
OUTST
34cycles
INIT
732cycles
RDHDLR
Approximately249cycles
WRHDLR
Approximately308cycles|
|Size:|Program299bytes
Data
11bytesplussizeofbuffers|

:SIO EQUATES SIO IS PROGRAMMED FOR: ASYNCHRONOUS OPERATION 16 X BAUD RATE 8-BIT CHARACTERS ; 1 _1/2_ STOP BITS :ARBITRARY SIO PORT ADDRESSES SIaCAD EQU 1CH ;S10 CHANNEL A DATA

---

<!-- page:430 -->
11C BUFFERED INPUT/OUTPUT USING AN SIO (SINTB) **417** 

|SIOCBD
|EQU
|lEH
|~SIOCHANNELBDATA
|
|---|---|---|---|
|SIOCAS
SIOCBS
SIOIV
SIOWV
SIOEV|EQU
EQU
EQU
EQU
EQU|IDH
IFH
8000H
SIOIV+8
SIOIV+IO|;SIOCHANNELACOMMANDS/STATUS
;SIOCHANNELBCOMMANDS/STATUS
;INTERRUPTVECTOR
;SIOCHANNELAWRITEINTERRUPTVECTOR
;SIOCHANNELAEXTERNAL/STATUS
;INTERRUPTVECTOR|
|SIORV
SIOSV|EQU
EQU|SIOIV+12
SIOIV+14|
~SIOCHANNELAREADINTERRUPTVECTOR
;SIOCHANNELASPECIALRECEIVE
;INTERRUPTVECTOR|
|INCH:|~READ|CHARACTER||
||CALL
JR
DI|INST
NC,INCH|~GETINPUTSTATUS
;WAITIFNOCHARACTERAVAILABLE
;DISABLEINTERRUPTS|
||LD
DEC|HL,ICNT
(HU|~REDUCEINPUTBUFFERCOUNTBY1|
||
LD
LD
CALL
LD
LD
EI
RET|
HL,(IHEAD)
C,(HU
INCIPTR
<IHEAD),HL
A.C|~GETCHARACTERFROMHEADOFINPUTBUFFER
;MOVEHEADPOINTERUP1
;REENABLEINTERRUPTS|
|INST:|;RETUR|NINPUTSTATUS(CA|RRY=1 IFINPUTDATAISAVAILABLE)|
||LD
OR
RET
SCF
RET|A,(ICNT)
A
Z|;TESTINPUTBUFFERCOUNT
;CLEARCARRYALWAYS
;RETURN,CARRY=0IFNODATA
;SETCARRY
;RETURN.CARRY=1 IFDATAAVAILABLE|
||;WRITE|CHARACTER||
|OUTCH:||||
||PUSH|AF|;SAVECHARACTERTOOUTPUT|
|WAITOC:|;WAIT|FOROUTPUTBUFFER|NOTFULL,
THENSTORENEXTCHARACTER|
||CALL
JR
DI|OUTST
C.WAITOC|~GETOUTPUTSTATUS
;WAITIFOUTPUTBUFFERISFULL
;DISABLEINTERRUPTSWHILELOOKINGAT
;BUFFER,INTERRUPTSTATUS|
||LD
INC|HL.OCNT
(HU|
~INCREASEOUTPUTBUFFERCOUNTBY1|
||
LD
POP
LD
CALL
LD|
HL,<OTAIU
AF
(HU,A
INCOPTR
<OTAIUHL|;POINTTONEXTEMPTYBYTEINBUFFER
;GETCHARACTER
;STORECHARACTERATTAILOFBUFFER
;MOVETAILPOINTERUP1|
||
LD
OR|.
A,(OlE)
A|;TESTOUTPUTINTERRUPTEXPECTEDFLAG|
||CALL|
Z,OUTDAT|;OUTPUTCHARACTERIMMEDIATELYIF
;OUTPUTINTERRUPTNOTEXPECTED|

---

<!-- page:431 -->
**418** INTERRUPTS 

||EI
||;REENABLEINTERRUPTS|
|---|---|---|---|
||RET|||
|OUTST:|;OUTPUT
|STATUS(CARRY 
|=1IFBUFFERISFULL)
|
||LD
CP
CCF
RET|A,(OCNT)
SiOBUF|;GETCURRENTOUTPUTBUFFERCOUNT
;COMPARETOMAXIMUM
;COMPLEMENTCARRY
;CARRY=1IFBUFFERFULL,0IFNOT|
||; INITIA|LIZE SIO,INTER|RUPTSYSTEM|
|INIT:||||
||DI||;DISABLEINTERRUPTS|
||; INITIA
SUB
|LIZEBUFFERCOU
A
|NTERSANDPOINTERS.INTERRUPTFLAG
|
||LD
LD
LD|(OIE),A
(ICNT),A
OCTA|;INDICATENOOUTPUTINTERRUPTS
;BUFFERCOUNTERS=0|
|||(N).||
||LD
|HL,IBUF
|;ALLBUFFERPOINTERS=BASEADDRESS|
||LD
LD
|(IHEAD),HL
(ITAIL),HL
||
||LD
|HL.OBUF
||
||LD
LD|(OHEAD),HL
(OTAIL).HL||
||;INITIAL
|IZEINTERRUPT 
|VECTORS
|
||LD|A,SIOIVSHRa|;GETHIGHBYTEOFINTERRUPTPAGE|
||LD|
I.A|
;SETINTERRUPTVECTORINzao|
||1M
|2
|;INTERRUPTMODE2 -
VECTORSINTABLE
|
||LD
|HL.RDHDLR
|;ONINTERRUPTPAGE
|
||LD
|(SIORV),HL
|,STOREREADVECTOR|
||LD
|HL.WRHDLR
||
||LD
|(SIOWV),HL
|;STOREWRITEVECTOR|
||LD
|HL.EXHDLR
||
||LD
|(SIOEV),HL
|;STOREEXTERNAL/STATUSVECTOR|
||LD
|HL,REHDLR
||
||LD|(SIOSV).HL|,STORESPECIALRECEIVEVECTOR|
||;INITIAL
|IZEI/OPORTS
||
||LD
|HL,SIOINT
|,BASEADDRESSOFINITIALIZATIONARRAY
|
||CALL
|IPORTS|; INITIALIZE SIO
|
||EI
RET||;ENABLEINTERRUPTS|
||,INPUT|(READ)INTERRUP|THANDLER|
|RDHDLR:||||
||PUSH|AF|,SAVEREGISTERS|
||
PUSH|
BC||
||PUSH|DE||
||PUSH|HL||
|RDl:||||
||IN
|A.(SIOCAD)
|READDATAFROMSIO
|
||LD|C.A|SAVEDATAINREGISTERC|
||LD|HL,ICNT|ANYROOMININPUTBUFFER?|

---

<!-- page:432 -->
11C BUFFERED INPUT/OUTPUT USING AN SIO (SINTB) **419** 

###### XITRH: 

WRHDLR: 

###### NODATA: 

WRDONE: 

EXHDLR: 

|LD|A,(HU||
|---|---|---|
|
CP|
SZIBUF||
|JR
INC|NC.XITRH
(HL>|:JUMPIFNOROOM
;INCREMENTINPUTBUFFERCOUNTER|
|LD
LD|HL,(ITAIL>
(HL>,C|;STORECHARACTERATTAILOFINPUT
BUFFER|
|CALL|
INCIPTR|;INCREMENTTAILPOINTER|
|LD|(ITAIL> ,HL||
|POP|HL|:RESTOREREGISTERS|
|POP|DE||
|POP
POP|BC
AF||
|EI
RETI||;REENABLEINTERRUPTS|
|;OUTPUT|(WRITE)INTER|RUPTHANDLER|
|PUSH|AF|;SAVEREGISTERS|
|PUSH
PUSH
PUSH|BC
DE
HL||
|LD|A,(OCNT.)|:GETOUTPUTBUFFERCOUNTER|
|OR|
A|;TESTFOREMPTYBUFFER|
|•.JR
CALL|Z,NODATA
OUTDAT|
;JUMPIFNODATATOTRANSMIT
:ELSEOUTPUTDATA|
|JR|WRDONE||

;IF AN OUTPUT INTERRUPT OCCURS WHEN NO DATA IS AVAILABLE. WE MUST DISABLE OUTPUT INTERRUPTS TO AVOID AN ENDLESS LOOP. WHEN THE NEXT CHARACTER IS READY, IT MUST BE SENT IMMEDIATELY SINCE NO INTERRUPT WILL OCCUR. THIS STATE IN WHICH AN OUTPUT INTERRUPT HAS OCCURRED BUT HAS NOT BEEN SERVICED IS INDICATED BY CLEARING OlE (OUTPUT INTERRUPT EXPECTED FLAG). SUB A LD (OIE),A ;00 NOT EXPECT AN INTERRUPT OUT (SIOCAS).A :SELECT REGISTER 0 LD A,00101000B ;RESET TRANSMITTER INTERRUPT OUT (SIOCAS),A POP HL :RESTORE REGISTERS POP DE POP BC POP AF EI RETI ;EXTERNAL/STATUS CHANGED INTERRUPT HANDLER PUSH AF LD A,00010000B ;RESET STATUS INTERRUPT

---

<!-- page:433 -->
**420** INTERRUPTS 

OUT (SIOCAS).A POP AF EI :DCD OR CTS LINE CHANGED STATE. OR A RETI ; BREAK WAS DETECTED ;SERVICE HERE IF NECESSARY 

;SPECIAL RECEIVE ERROR INTERRUPT REHDLR: 

OUTDAT: 

PUSH AF LD A.00110000B ;RESET RECEIVE ERROR INTERRUPT OUT (SIOCAS).A POP AF EI ;FRAMING ERROR OR OVERRUN ERROR OCCURRED RETI : SERVICE HERE IF NECESSARY ;************************************* ; ROUTINE: OUTDAT ; PURPOSE: SEND CHARACTER TO SIO ; ENTRY: NONE ;EXIT: NONE ;REGISTERS USED: AF.DE.HL ;*************************************** LD HL.(OHEAD) LD A. (HU ;GET DATA FROM HEAD OF OUTPUT BUFFER OUT (SIOCAD).A :OUTPUT DATA CALL I NCOPTR ; INCREMENT HEAD POINTER LD (OHEAD).HL LD HL.OCNT ;DECREMENT OUTPUT BUFFER COUNT DEC (HU LD A.OFFH LD (OIE).A ;EXPECT AN OUTPUT INTERRUPT RET 

;************************************* ; ROUTINE: INCIPTR ; PURPOSE: INCREMENT POINTER INTO INPUT BUFFER WITH WRAPAROUND ; ENTRY: HL = POINTER ;EXIT: HL = POINTER INCREMENTED WITH WRAPAROUND ;REGISTERS USED: AF.DE.HL 

:*************************************** INCIPTR: INC HL : INCREMENT POINTER LD DE.EIBLIF ;COMPARE POINTER. END OF BUFFER LD A.L CP E RET NZ LD A,H CP D RET NZ :RETURN IF NOT EQUAL LD HL.IBUF ;IF POINTER AT END OF BUFFER. RET ; SET IT BACK TO BASE ADDRESS

---

<!-- page:434 -->
11C BUFFERED INPUT/OUTPUT USING AN SIO (SINTB) **421** 

;************************************* ; ROUTINE: INCOPTR ; PURPOSE: INCREMENT POINTER INTO OUTPUT BUFFER WITH WRAPAROUND ; ENTRY: HL = POINTER ;EXIT: HL = POINTER INCREMENTED WITH WRAPAROUND ;REGISTERS USED: AF.DE.HL :*************************************** INC HL ; INCREMENT POINTER LD DE. EOBUF ;COMPARE POINTER. END OF BUFFER LD A.L CP E RET NZ LD A.H CP D RET NZ LD HL.OBUF ;IF POINTER AT END OF BUFFER. RET : SET IT BACK TO BASE ADDRESS ;************************************** : ROUTINE: IPORTS ; PURPOSE: INITIALIZE I/O PORTS ; ENTRY: HL = BASE ADDRESS OF INITIALIZATION ARRAY ;EXIT: DATA OUTPUT TO PORTS :REGISTERS USED: AF.BC.HL ;************************************ ;GET NUMBER OF DATA BYTES TO SEND TO CURRENT PORT ;EXIT IF NUMBER OF BYTES IS O. INDICATING TERMINATOR LD A,(HL) ;GET NUMBER OF BYTES OR A ;TEST FOR ZERO (TERMINATOR) RET Z ;RETURN IF NUMBER OF BYTES = 0 LD B,A INC HL :POINT TO PORT ADDRESS (NEXT BYTE) ;C = PORT ADDRESS :HL BASE ADDRESS OF OUTPUT DATA LD C,(HL) ;GET PORT ADDRESS INC HL ;POINT TO FIRST DATA VALUE (NEXT BYTE) ;OUTPUT DATA AND CONTINUE TO NEXT PORT OTIR ;SEND DATA VALUES TO PORT JR IPORTS :CONTINUE TO NEXT PORT ENTRY ;SIO INITIALIZATION DATA ; RESET CHANNEL A DB 1 :OUTPUT 1 BYTE DB SIOCAS ;TO CHANNEL A COMMAND/STATUS DB 00011000B :SELECT WRITE REGISTER 0 ;BITS 2.1.0 0 (WRITE REGISTER 0) ;BITS 5,4,3 = 011 (CHANNEL RESET) ;BITS 7,6 = 0 (DO NOT CARE) 

INCOPTR: 

IPORTS: 

SIOINT:

---

<!-- page:435 -->
**422** INTERRUPTS 

||;SETI
DB|NTERRUPTVECTOR
4
|ANDALLOWSTATUSTOAFFECTIT
;OUTPUT2BYTES|
|---|---|---|---|
||
DB
DB
DB
DB
DB|
SIOCBS
00000010B
SIOIVANDOFFH
00000001B
00000100B|
   
;DESTINATIONISCOMMANDREGISTERB
;SELECTWRITEREGISTER2
;SETINTERRUPTVECTORFORSIO
:SELECTWRITEREGISTER1
;TURNONSTATUSAFFECTSVECTOR|
||; INITI
DB
DB|ALIZECHANNELA
8
SIOCAS|:OUTPUT8BYTES
;DESTINATIONISCOMMANDREGISTERA|
||;INITI
DB
DB|ALIZEBAUDRATE
00010100B
01001000B
|CONTROL
;SELECTWRITEREGISTER4
;RESETEXTERNAL/STATUSINTERRUPT
:BIT0=0(NOPARITY)
;BIT1=0(DON'TCARE)
;BITS3,2=10(11/2STOPBITS)
; BITS5.4=00(DON-'TCARE)
;BITS7.6=01(16TIMESCLOCK)|
||; INITI
DB
DB|ALIZERECEIVECO
00000011B
11000001B|NTROL
:SELECTWRITEREGISTER3
;BIT 0=1(RECEIVEENABLE)
; BITS4,3,2,1=0(DON-'TCARE)
:BIT5=0(NOAUTOENABLE)
;BIT7.6=11(RECEIVE8 BITS/CHAR)|
||;INITI
DB
DB
DB
DB|ALIZETRANSMITC
00000101B
11101010B
00000001B
00011011B|ONTROL
:SELECTWRITEREGISTER5
;BIT0=0(NOCRCONTRANSMIT)
;BIT1=1(REQUESTTOSEND)
:BIT2=0(DON'TCARE)
;BIT3=1(TRANSMITENABLE)
;BIT4=0(DONOTSENDBREAK)
;BITS6.5=11(TRANSMIT8 BITS/CHAR)
;BIT7=1(DATATERMINALREADY)
;SELECTWRITEREGISTER1
:BIT0=1(EXTERNALINTERRUPTS)
;BIT1=1(ENABLETRANSMITINTERRUPT)
;BIT2=0(DONOTCARE)
: BITS4.3=11(RECEIVEINTERRUPTSON
:ALLCHARS.PARITYDOESNOTAFFECT
;VECTOR)
:BITS7.6.5=000(NOWAIT/READY
:FUNCTION)|
||DB|0|
;ENDOFTABLE|
|IHEAD:|;DATA
DS|SECTION
2|;ADDRESSOFOLDESTCHARACTERININPUT
:BUFFER|
|ITAIL:|DS|2|;ADDRESSOFNEWESTCHARACTERININPUT
;BUFFER|
|ICNT:|DS|1|
;NUMBEROFCHARACTERSININPUTBUFFER|
|OHEAD:|DS|2|
;ADDRESSOFOLDESTCHARACTERINOUTPUT
;BUFFER|

---

<!-- page:436 -->
11C BUFFERED INPUT/OUTPUT USING AN SIO (SINTB) **423** 

|OTAIL:|DS|2|:ADDRESSOFNEWESTCHARACTERINOUTPUT
;BUFFER|
|---|---|---|---|
|OCNT:
OlE:
|DS
DS
|1
1|
,NUMBEROFCHARACTERSINOUTPUTBUFFER
;OUTPUTINTERRUPTEXPECTED
;(0=NOINTERRUPTEXPECTED.
,FF=INTERRUPTEXPECTED)
|
|SZIBUF
IBUF:
EIBUF
SZOBUF
OBUF:
EOBUF|EQU
DS
EQU
EQU
DS
EQU|1
SZIBUF
•
255
SZOBUF
•|,SIZEOFINPUTBUFFER
,INPUTBUFFER
:ENDOFINPUTBUFFER
,SIZEOFOUTPUTBUFFER
,OUTPUTBUFFER
,ENDOFOUTPUTBUFFER|
||SAMPLE|EXECUTION:||
||,CHARAC
|TEREQUATES
||
|ESCAPE
TESTCH|EQU
EQU|lBH
~A~|;ASCIIESCAPECHARACTER
,TESTCHARACTER=A|
|SCllC:|CALL|INIT|,INITIALIZE SIO.INTERRUPTSYSTEM|
|LOOP:|:SIMPLE
,UNTIL|EXAMPLE- REA
ANESCIS~EC|DANDECHOCHARACTER
EIVED|
||CALL
PUSH|INCH
AF|,READCHARACTER|
||CALL
|OUTCH
|,ECHOCHARACTER|
||POP|AF||
||CP
..JR|ESCAPE
NZ.LOOP|,ISCHARACTERANESCAPE?
:STAYINLOOPIFNOT|
|ASYNLP:|,ANASY
;OUTPU
:INPUT|NCHRONOUSEXAM
T"A"TOCONSO
SIDE.READING|PLE
LECONTINUOUSLYBUTALSOLOOKAT
 ANDECHOINGANYINPUTCHARACTERS|
||,OUTPUT
|AN"A"IFOUT
|PUTISNOTBUSY
|
||CALL
|OUTST
|:ISOUTPUTBUSY?
|
||JR
|C.ASYNLP
|;JUMPIFITIS|
||LD|A.TESTCH||
||CALL|OUTCH|,OUTPUTCHARACTER|
||:CHECK 
,ECHOC
:EXITO|INPUTPORT
HARACTERIFON
NESCAPECHARA|EISAVAILABLE
CTER|
||
CALL|
INST|
;ISINPUTDATAAVAILABLE?|
||JR
|NC.ASYNLP
|
,JUMPI FNOT(SENDANOTHER..A")
|
||CALL
|INCH
|:GETCHARACTER
|
||CP|ESCAPE|ISITANESCAPECHARACTER?|
||
..JR|
Z.DONE|,    
,BRANCHIFITIS|

---

<!-- page:437 -->
###### **424** INTERRUPTS 

||CALL|OUTCH|;ELSEECHOCHARACTER|
|---|---|---|---|
||JP|ASVNLP|;ANDCONTINUE|
|DONE:||||
||JP|LOOP||
||END|||

---

<!-- page:438 -->
11 D 

###### **Real-Time Clock and Calendar** (CLOCK) 

Maintains a time-of-day 24-hour clock and a calendar based on a real-time clock interrupt generated from a Z80 CTC. Consists of the following subroutines: 

1. CLOCK returns the base address of the clock variables. 

2. ICLK initializes the clock interrupt and the clock variables. 

3. CLKINT updates the clock after each interrupt (assumed to be spaced one tick apart). 

**Registers Used:** 

- I. CLOCK: HL 

2. ICLK: AF,HL,I 

3. CLKINT: None 

**ExecuHon Time:** 

1. CLOCK: 20 cycles 

2. ICLK: 251 cycles 

3. CLKINT: 93 cycles if only TICK must be decremented; 498 cycles maximum if changing to a new year. 

**Program Size:** 171 bytes **Data Memory Required:** 8 bytes for the clock variables starting at address CLKVAR 

_Procedures_ 

1. CLOCK loads the base address of the clock variables into register pair HL. The clock variables are stored in the following order (lowest address first): ticks, seconds, minutes, hours, days, months, less significant byte of year, more significant byte of year. 

2. ICLK initializes the CTC, the interrupt system, and the clock variables. The arbitrary starting time is 00:00:00, January 1, 1980. A real application would clearly require some kind of outside intervention to load or change the clock. 

3. CLKINT decrements the remaining tick count by 1 and updates the rest of the clock if necessary. Of course, the number of seconds and minutes must be less than 60 and the 

number of hours must be less than 24. The day of the month must be less than or equal to the last day for the current month; an array of the last days of each month begins at address LASTDY. If the month is February (#2), the program checks if the current year is a leap year. This involves determining whether the two least significant bits of memory location YEAR arc both Os. If the current year is a leap year, the last day of February is the 29th, not the 28th. The month number may not exceed 12 (December) or a carry to the year number is necessary. The program must reinitialize the variables properly when carries occur; that is, TICK to DTICK; seconds, minutes, and hours to 0; day and month to 1 (meaning the first day and January, respectively). 

###### Entry Conditions
###### Exit Conditions
1. CLOCK: none 

2. ICLK: none 

3. CLKINT: none 

1. CLOCK: base address of clock variables in HL 

2. ICLK: none 

3. CLKINT: none 

**425**

---

<!-- page:439 -->
**426** INTERRUPTS 

###### Examples
These examples assume that the tick rate is DnCK Hz (less than 256 Hz - typical values would be 60 Hz or 100 Hz) and that the clock and calendar are saved in memory locations: 

Result: 

March 8, 1982, 12:00.00 A.M. and DTICK ticks (TICK) = DTICK (SEC) = 0 (DAY) = 08 (MIN) = 0 (MONTH) = 03 (HOUR) = 0 (YEAR) = 1982 

|TICK
SEC
MIN
HOUR
DAY|ticks before a carry, counted down
from DTICK
seconds (0 to59)
minutes (0 to59)
hourofday (0to23)
dayofmonth(Ito28, 29, 30,or31)|2.
Data:
Dec.31, 1982, 11:59.59P.M. 
(TICK)=I
(SEC)=59
(MIN)=59
(HOUR)=23|and I tick left
(DAY)=31
(MONTH)=12
(YEAR)=1982|
|---|---|---|---|
|MONTH|monthofyear(Ithrough12)|||
|YEAR and
YEAR+I|current year|Result:
||

Jan. I, 1983,12:00.00 A.M./and DTICK ticks (TICK) = DTICK (SEC) = 0 (DA Y) = 1 1. Data: (MIN) = 0 (MONTH) = 1 March 7, 1982, 11 :59.59 P.M. and I tick left (HOUR) = 0 (YEAR) = I (TICK) = I (SEC) = 59 (DAY) = 07 (MIN) = 59 (MONTH) = 03 (HOUR) = 23 (YEAR) = 1982 

|Title
Name:|Real-timeclockandcalendar
CLOCK|
|---|---|
|Put"pose:|Thisprogrammaintainsatime-of-day24-hour
clockandacalendarbasedon areal-timeclock
interruptfromaZSOCTC.|
||CLOCK
Returnsbaseaddressofclockvariables
ICLK
InitializesCTCandclockinterrupt
CLKINT
Updatesclockvariablesforeachtick|
|Entry:|CLOCK
None
ICLK
None|
|Exit:|CLOCK|

---

<!-- page:440 -->
110 REAL-TIME CLOCK AND CALENDAR (CLOCK) **427** 

Register HL = Base address of time variables ICLI( None 

Registers used: CLOCK HL ICLI<.: AF,HL,I CLKINT None Time: CLOCK 20 cycles ICLK 251 cycles CLKINT 93 cycles normally if decrementing tick 498 cycles maximum if changing to a new year Size: Program 171 bytes Data 8 bytes 

:ARBITRARV PORT ADDRESSES FOR ZSO CTC CTCCHO EQU 80H ;CTC CHANNEL 0 PORT CTCITRP EQU 08000H ;CTC INTERRUPT ADDRESS CTCCMD EQU 10100111B :BIT 7 = 1 INTERRUPTS ENABLED ;BIT 6 = o TIMER MODE ;BIT 5 = 1 256 COUNT PRESCALER :BIT 4 = 0 NEGATIVE EDGE TRIGGER ;BIT 3 = o START TIMER AFTER TIME CONST ,BIT 2 = 1 TIME CONSTANT FOLLOWS :BIT 1 = 1 RESET CHANNEL ;BIT 0 = 1 CONTROL WORD CTCTC EQU 250 ; TIME CONSTANT ;CALCULATION FOR TICK ASSUME A 4 MHZ CLOCK FOR CTC WITH PRESCALER = 256 AND COUNT = 250 = (4 * 10<sup>4</sup> 6) _I_ (256 * 250) IS ABOUT 62 TICKS PER SECOND DFLTS: DTICK EQU 62 ; DEFAULT TICK :RETURN BASE ADDRESS OF CLOCK VARIABLES CLOCK: LD HL.CLKVAR :GET BASE ADDRESS OF CLOCK VARIABLES RET ;INITIALIZE CTC CHANNEL 0 AS A REAL-TIME CLOCK INTERRUPT ICLK: DI ;DISABLE INTERRUPTS LD A,CTCITRP SHR 8 LD IrA ;SET UP INTERRUPT VECTOR 1M 2 ;SET INTERRUPT MODE 2 - VECTORS IN ; TABLE ON INTERRUPT pAGE

---

<!-- page:441 -->
**428** iNTEI<r~UPTS 

LD HL,CLKINT LD (CTCITRP) .HL ;SET INTERRUPT ADDRESS LD A.l OUT (CTCCHO).A ;DISABLE CHANNEL 0 LD A.CTCITRP AND OFFH :LOW BYTE OF CTC INTERRUPT OUT (CTCCHO>,A ,VECTOR TO CTC LD A.CTCCMD OUT (CTCCHO),A ,OUTPUT CTC COMMAND LD A.CTCTC OUT (CTCCHO>,A ;OUTPUT TIME CONSTANT ;INITIALIZE CLOCK VARIABLES TO ARBITRARY VALUE : JANUARY 1. 1980 00: 00. 00 ;A REAL CLOCK WOULD NEED OUTSIDE INTERVENTION : TO SET OR CHANGE VALUES LD HL. TICK LD (HL).DTICK :INITIALIZE TICKS INC HL SUB A LD (HL),A ; SECOND 0 INC HL LD (HU. A : MINUTE 0 INC HL LD (HU.A :HOUR = 0 INC A ; A = 1 INC HL LD (HU, A ; DAY = 1 (FIRST> INC HL LD ( HL) , A ,MONTH = 1 ( .,JANUARY ) LD HL. 1980 LD (YEAR),HL ;YEAR = 1980 EI RET : HANDLE HANDLE CLOCK INTERRUPT PUSH AF :SAVE AF.HL PUSH HL LD HL, TICK DEC (HU ;DECREMENT TICK COUNT JR NZ,EXITl ;JUMP IF TICK NOT ZERO LD (HU, DTICK ;SET TICK COUNT BACK TO DEFAULT PUSH BC :SAVE BC.DE PUSH DE LD B,O ;0 = DEFAULT FOR SECONDS, MINUTES, HOURS ; INCREMENT SECONDS INC HL ;POINT AT SECONDS INC (HU : INCREMENT TO NEXT SECOND LD A, (HU CP 60 :SECONDS = 60? ,..IR C,EXITO ;EXIT IF LESS THAN 60 SECONDS 

: HANDLE HANDLE CLOCK INTERRUPT CLKINT:

---

<!-- page:442 -->
11 D REAL-TIME CLOCK AND CALENDAR (CLOCK) **429** 

INCMTH: 

|LD|(HL>.B|;ELSESECONDS=0|
|---|---|---|
|;INCRE
INC
|MENTMINUTES
HL
|;POINTATMINUTES|
|INC
|(HL>
|;INCREMENTTONEXTMINUTE|
|LD|A(HU||
|CP|, 
60|;MINUTES=60?|
|JR|C,EXITO|;EXIT IFLESSTHAN60MINUTES|
|LD|(HL>.B|:ELSEMINUTES=0|
|; INCR|EMENTHOUR||
|
INC|HL|:POINTATHOUR|
|INC
|(HL>|;INCREMENTTONEXTHOUR|
|LD
|A,(HU
||
|CP
|24
|;HOURS=24?
|
|JR|C,EXITO|,EXITIFLESSTHAN24HOURS|
|LD|(HL>.B|:ELSEHOUR=0|
|;INCRE
|
MENTDAY
||
|EX|DE.HL|:SAVEADDRESSOFHOUR|
|LD|HL,LASTDY-l||
|LD
|A.(MONTH)
|:GETCURRENTMONTH
|
|LD
|C,A
|,REGISTERC=MONTH|
|LD|B.O||
|ADD|HL,BC|;POINTATLASTDAYOFMONTH|
|EX
|DE,HL
|,RESTOREADDRESSOFHOUR
|
|INC
|HL
|:POINTATDAY
|
|LD|A,(HL>|,GETCURRENTDAY|
|INC|
(HL>|
:INCREMENTTONEXTDAY|
|EX|DE,HL|,DE=ADDRESSOFDAY|
|LD
|B,A
|
,REGISTERB=DAY|
|CP
|(HL>
|:ISCURRENTDAYENDOFMONTH?
|
|EX
|DE,HL
|,HL=ADDRESSOFDAY
|
|JR|C,EXITO|,EXITIFNOTATENDOFMONTH|
|:DETER
|
MINEIFTHISIS
|
 ENDOFFEBRUARYINALEAP
|
|,YEA
|R(YEARDIVISIBL
|EBY4)
|
|LD|A,C|;GETMONTH|
|CP|
2|
;ISTHI SFEBRUARY?|
|JR
|NZ,INCMTH
|
:JUMPIFNOT.INCREMENTMONTH
|
|LD|A(YEAR)|;ISIT ALEAPYEAR?|
|
AND|, 
00000011B||
|JR|NZ,INCMTH|,JUMPIFNOT|
|;FEBRU|ARYOFALEAPY|EARHAS29DAYS.NOT28DAYS|
|
LD|
A,B|,GETDAY|
|CP|
29||
|JR|C,EXITO|,EXITIFNOT1STOFMARCH|
|LD|B,l|,DEFAULTIS1FORDAYANDMONTH|
|LD|
(HL>.B|
:DAY=1|
|INC
|HL
||
|INC
|(HL>
|:INCREMENTMONTH
|
|LD|A,C|,GETOLDMONTH|

---

<!-- page:443 -->
###### **430** INTERRUPTS 

||CP
|12
|;WASOLDMONTHDECEMBER?
|
|---|---|---|---|
||,JR
|He.EXITO
|;EXIT IFNOT
|
||LD|(HL).~|;ELSE
|
||||;CHANGEMONTHTO1(,JANUARY)|
||tINCREM
|ENTYEAR
||
||LD
|HL.(YEAR)
||
||INC
|HL
||
||LD|(YEAR).HL||
|EXITO:||||
||;RESTOR
|EREGISTERS
||
||POP
|DE
|tRESTOREBC.DE|
||POP|BC||
|EXIT1:||||
||POP
|HL
|tRESTOREHL.AF|
||POP|AF||
||EI
||tREENABLEINTERRUPTS
|
||RETI||;RETURN|
||tARRAY|OFLAST
DAYSOF|EACHMONTH|
|LASTDY:||||
||DB|31
|t,JANUARY
|
||DB
|28
|,FEBRUARY(EXCEPTLEAPYEARS)
|
||DB
|31
|tMARCH
|
||DB
|30
|,APRIL
|
||DB
|31
|tMAY
|
||DB
|30
|,,JUNE
|
||DB
|31
|t,JULY
|
||DB
|31
|;AUGUST
|
||DB
|30
|tSEPTEMBER
|
||DB
|31
|,OCTOBER
|
||DB
|30
|tNOVEMBER
|
||DB|31|;DECEMBER|
||tCLOCK|VARIABLES||
|CLKVAR:
||||
|TICK:|DS|1|;TICKSLEFTINCURRENTSECOND
|
|SECt
|DS
|1
|;SECONDS(0TO59)
|
|MINt|DS|1|,MINUTES(0TO59)
|
|HOUR:|DS|1|,HOURS(0TO23)|
|DAY:
|DS
|1
|
tDAY(1TONUMBEROFDAYSINAMONTH)
|
|MONTH:
|DS
|1|,MONTH1=,JANUARY••12=DECEMBER
|
|YEAR:|DS|2|,YEAR|

||SAMPLE|EXECUTION||
|---|---|---|---|
|TCKIDX|,CLOCK
EQU|VARIABLEINDEXES
0|,INDEXTOTICK|

---

<!-- page:444 -->
110 REAL-TIME CLOCK AND CALENDAR (CLOCK) **431** 

SECIDX EQU 1 ,INDEX TO SECOND MINIDX EQU 2 ,INDEX TO MINUTE HRIDX EQU 3 ,INDEX TO HOUR DAYIDX EQU 4 ;INDEX TO DAY MTHIDX EQU 5 ,INDEX TO MONTH YRIDX EQU 6 ;INDEX TO YEAR SCllD: CALL ICLK ; INITIALIZE CLOCK ,INITIALIZE CLOCK TO _2/7/83_ 14100:00 (2 PM. FEB. 7. 1983) CALL CLOCK ;HL = BASE ADDRESS OF CLOCK VARIABLES DI PUSH HL POP IX ,IX = ADDRESS OF TICKS LD (IX+SECIDX),O ,SECONDS = 0 LD (I X+MINIDX), 0 ,MINUTES = 0 LD (IX+HRIDX),14 ,HOUR = 14 (2 PM) LD (IX+DAYIDX).7 ,DAY = 7 LD (IX+MTHIDX).2 ;MONTH = 2 (FEBRUARY) LD HL.1983 LD (IX+YRIDX>. L ,YEAR = 1983 LD (IX+YRIDX+1). H EI ;WAIT FOR CLOCK TO BE _2/7/83_ 14101120 (2101.20 PM. FEB.7. 1983) ,IX = BASE ADDRESS OF CLOCK VARIABLES ,NOTE: MUST BE CAREFUL TO EXIT IF CLOCK IS ACCIDENTALLY , SET AHEAD. IF WE CHECK ONLY FOR EQUALITY. WE MIGHT NEVER ; FIND IT. THUS WE HAVE >= IN TESTS BELOW, NOT JUST =. ,WAIT FOR YEAR >= 1983 LD DE. 1983 WAITYR: DI ;DISABLE INTERRUPTS TO LOAD 2-BYTE YEAR LD H.(IX+YRIDX+1) :GET YEAR LD L,(IX+YRIDX) EI OR A ,CLEAR CARRY SBC HL.DE ;COMPARE YEAR. 1983 JR C.WAITYR :JUMP IF NOT 1983 ;WAIT FOR MONTH >= 2 PUSH IX POP HL ;HL = BASE ADDRESS OF CLOCK VARIABLES LD DE.MTHIDX ADD HL.DE ;POINT AT MONTH LD B.2 CALL WAIT ;WAIT FOR FEBRUARY OR LATER ,WAIT FOR DAY >= 7 DEC HL ;POINT AT DAY LD B.7 CALL WAIT :WAIT FOR 7TH OR LATER ;WAIT FOR HOUR >= 14 DEC HL ,POINT AT HOUR

---

<!-- page:445 -->
**432** INTERRUPTS 

LD B,14 CALL WAIT ,WAIT FOR 2 PM OR LATER ,WAIT FOR MINUTE >= 1 DEC HL ;POINT AT MINUTE LD B.1 CALL WAIT ,WAIT FOR 2:01 OR LATER ; WAIT FOR SECOND >= 20 DEC HL ;POINT AT SECOND LD B,20 CALL WAIT ;WAIT FOR 2:01.20 OR LATER ; DONE HERE: .JP HERE ,IT IS NOW TIME OR LATER JMMM****M************************ ; ROUTINE: WA IT ; PURPOSE. WAIT FOR VALUE POINTED TO BY HL , TO BECOME GREATER THAN OR EQUAL TO VALUE IN B JENTRY: HL = ADDRESS OF VARIABLE TO WATCH ; B = VALUE TO WAIT FOR JEXIT: WHEN B >= (HL) ; USED: AF 

;******************************* WAIT: 

LD A, (HU ;GET PART OF CLOCK TIME CP B ;COMPARE TO TARGET .JR C,WAIT ;WAIT IF TARGET NOT REACHED RET END

---

<!-- page:446 -->
# Appendix A zao Instruction Set Summary
<!-- Start of picture text -->
MAIN REG  SET  ALTERNATE  REG SET
/  1\  1\
ACCUMULATOR  FLAGS  ACCUMULATOR  FLAGS
A  F  A'  F'
B  C  B'  C'
0  0'  E'  PURPOSE
} ... REGISTERS ,,"
H  H'  L'
INTERRUPT  I  MEMORY
VECTOR  REFRESH
I  R
INDEX REGISTER  IX
SPECIAL
PURPOSE
INDEX REGISTER  IV  REGiSTERS
STACK POINTER  SP
PROGRAM COUNTER  PC  " f-
:t:  o
02
~
<!-- End of picture text -->

~ ____________________________________________________________________________ ~8 

**Figure A-1. Z80 internal register organization** 

**433**

---

<!-- page:447 -->
434 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

u ~ r5 :3 N ~ ::: ~ @ f- ;: " :I: "- >- 

|76|54|32
0|
|---|---|---|
|iJHERE:|||
|C|CARR|YFLAG|
|N|ADD/|SUBTRACTFLAG|
|p/v|PARI|TY/OVERFLO~FLAG|
|H|HALF|-CARRYFLAG|
|z|ZERO|FLAG|
|S|SIGN|FLAG|
|X
___________________________|NOT
_______|USED
____________________________________|

**Figure A-2. Organization of the Z80 flag register**

---

<!-- page:448 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **435** 

MASKABLE (INTI 

MODE 0 

PLACE INSTRUCTION ONTO DATA BUS DURING INTACK = Mi· lORa LIKE 8080A 

###### MODE 1 

**RESTART TO 38101 OR 56 10 ('RST 56')** 

MODE 2 

|USEDBYZ80PERIPHERALS
INTERRUPT
SERVICE
ROUTINE
STARTING
ADDRESS
TABLE
~
l·
LOW ORDER
HIGH ORDER
NON MASKABLE (NMI)
**RESTARTTO66H OR10210**
INTERRUPT ENABLE_I_DISABLE FLIP·FLOPS|I REGIS
CONTE|TER
NTS
8·BIT VECTOR
**FROM PERIPHERAL**||
|---|---|---|---|
|ACTION|**IFF,**
**IFF2**|||
|CPURESET|0
0|||
|01|0
0|||
|EI|1
1|||
|LDA. I|·|IFF,- PARITY FLAG||
|LDA. R
ACCEPT NMI|·
0
·
·|IFF,- PARITY FLAG|u
~g
..J
N|
|RETN
ACCEPTiNT
RETI
________________________|**IFF2**
0
·
·
0
" ••• INDICATES NO
___________|**IFf2-IFF,**
CHANGE
___________________________|
~
'"'
~
@
I-:x:o
iii
~
o
______~U|

<!-- Start of picture text -->
NON MASKABLE (NMI)
RESTART  TO  66 H  OR  10210
<!-- End of picture text -->

INTERRUPT ENABLE _I_ DISABLE FLIP·FLOPS 

~ __________________________________________________________________________________ " ••• INDICATES NO CHANGE ~U 

**Rgure A-3.** Z80 interrupt structure

---

<!-- page:449 -->
**436** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table A-1.** Z80 Instructions in Alphabetical Order 

|ADC HL,ss|Add with Carry Reg. pairsstoHL|CPL|Complement Acc.(1's comp)||
|---|---|---|---|---|
|ADCA,s|Add with carry operand stoAcc.|DAA|Decimal adjust Acc.||
|ADDA,n|Add value ntoAcc.|DECm|Decrement operand m||
|ADDA,r|Add Reg. rtoAcc.|DECIX|Decrement I X||
|ADDA,(HL)|Add location (HL)toAce.|DECIY|Decrement I Y||
|ADDA,/lX+d)|Add location /lX+d)toAcc.|DECss|Decrement Reg. pairss||
|ADDA,/lV+d)|Add location (lV+d)toAce.|01|Disable interrupts||
|ADD HL,ss|Add Reg. pairsstoHL|DJNZ e|Decrement B andJump
ltiifBO||
|ADDIX, pp|Add Reg. pair pptoIX||reave j||
|ADD IV. rr|Add Reg. pair rrtoIV|EI|Enable interrupts||
|AND s|Logical 'AND'ofoperand s and Ace.|EX(SP),HL|Exchangethelocation(SP)and H L||
|||EX(SP),IX|Exchangethelocation(SP)and I X||
|BITb,(HL)|Test BIT boflocation (HL)|EX(SP),IV|Exchangethelocation(SP)and I V||
|BITb,/lX+d)|Test BIT boflocation /lX+d)|EXAF,AF'|ExchangethecontentsofAF||
|BITb,/lY+d)|Test BIT boflocation /lV+d)||andAF'||
|BIT b, r|Test BIT bofReg. r|EXDE,HL|ExchangethecontentsofDE
andHL||
|CALL cc, nn|Call subroutineatlocation nn if
conditioncciftrue|EXX|ExchangethecontentsofBC,DE,
HLwithcontentsofBC', DE', HL'
||
|CALLnn|Unconditional call subroutineat||respectively||
||location nn|HALT|HALT (wait for interruptorresed||
|CCF|Complement carry flag|IMO|Setinterrupt mode 0||
|CPs|Compare operand s with Acc.|1M1|
Setinterrupt mode1||
|CPO|Compare location (HL)andAcc.
decrementHLandBC|1M2|
Setinterrupt mode 2||
|CPDR|Compare location (HL) and Acc.
decrement HL and BC, repeat
|INA,(n)|Loadthe-Acc. with input from
device n|U
~
c:i
0|
||until BC;O|INr,(C)|LoadtheReg. r with input from|
..J
N
|
|CPI|Compare location (HL)andAcc.||device(C)|>-
'"|
||increment H LanddecrementBC|INC(HL)|Increment location (HL)|
:::::
~|
|CPIR|Compare location (HL) and Acc.
increment HL, decrementBC|INCIX|IncrementIX|..
I-
::c:
0
02|
||repeat until BC;O|INC/lX+d)|Increment location /lX+d)|
>-
0-0
U|

---

<!-- page:450 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **437** 

**Table A·i.** (Continued) 

|INCIV|IncrementI V|LDA, (nn)|Load Acc.withlocation nn||
|---|---|---|---|---|
|INC(lV+d)|Incrementlocation(IV +d)|LDA, R|Load Acc.withReg. R||
|INC r|IncrementReg. r|LD(BC), A|Load location (BC)withAcc.||
|INC55|IncrementReg. pair55|LD(DE), A|Loadlocation(DE)withAcc.||
|IND|Load location(HL)withinput|LD(HL), n|Load location(HL)withvalue n||
||fromport(C),decrementHL
andB|LDdd,nn|Load Reg. pairddwithvaluenn||
|INDR|Load location(HL)with input
fromport(C),decrementHLand
decrementBrepeatuntilB=O|LDHL, (nn)
LD(HL), r|Load HLwithlocation(nn)
Load location (HL)withReg. r||
||,|LDI,A|Load IwithAcc.||
|INI|Load location (HL) withinput
fromport(C);andincrementHL|LF IX, nn|Load IXwithvaluenn||
||anddecrementB|LDIX, (nn)|LoadIXwithlocation(nn)||
|INIR|Loadlocation(HL)withinput
fromport(C),incrementHL
anddecrementB,repeatuntil
B=O|LD(lX+d) , n
LD(lX+d) , r|Load location (lX+d)withvalue n
Load location(IX +d)withReg. r||
|||LDIV,nn|LoadIVwithvaluenn||
|JP(HL)|UnconditionalJumpto(HL)|LDIV, (nn)|LoadIVwithlocation(nn)||
|JP(IX)|UnconditionalJumpto(IX)|LD(lV+d),n|Loadlocation(lV+d)withvalue n||
|JP (IV)|UnconditonalJumpto(IV)|LD(lV+d),r|Loadlocation(lV+d)withReg. r||
|JPcc, nn|Jumptolocationnnif
conditioncci5true|LD(nn),A|
Loadlocation(nn)withAcc.||
|JPnn|Unconditionaljumptolocation|LD(nn),dd|Loadlocation(nn)withReg. pairdd||
||nn|LD(nn),HL|Loadlocation(nn)withHL||
|JPC, e|JumprelativetoPC+e ifcarry=l|LD(nn), IX|Loadlocation(nn)withIX||
|JRe|UnconditionalJumprelative
toPC+e|LD(nn),IV|Loadlocation(nn)withIV||
|JPNC, e|JumprelativetoPC+e if carry=O|LDR,A|Load RwithAcc,|rj|
|JRNZ, e|JumprelativetoPC+e ifnon
zero(Z=O)|LDr, (HL)
LDr, (lX+d)|Load Reg, rwithlocation(HL)
Load Reg. rwithlocation(lX+d)|
1S
_c:5_
0
..J
N|
|JRZ, e|JumprelativetoPC+e ifzero(Z=l)|LDr,(lV+d)|Load Reg. rwithlocation(lV+d)|
>-
'"
<-|
|LDA, (BC)|LoadAcc.withlocation(BC)|LDr, n|Load Reg. rwithvaluen|<-
'"
@
|
|LDA, (DE)|Load Ace.withlocation(DE)|LDr,r'|LoadReg. rwithReg.r'|f-
;r.
u
|
|LDA, I|LoadAcc.withI|LDSP, HL|Load SPwithH L|02
>-"-0u|

---

<!-- page:451 -->
**438** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table A·i.** (Continued) 

|LDSP,IX|Load SP with I X|RESb,m|Reset Bit bofoperand m||
|---|---|---|---|---|
|lOSP,IV|Load SP withIV|RET|Return from subroutine||
|LDD|Load location (DE) with location
(HL), decrement DE,HLandBC|RET cc|Return from subroutineifcondition
ccistrue||
|LDDR|Load location (DE) with location
(HL) decrement DEHLandBC|RETI|Return from interrupt||
||,  ,  ;
repeat until Be=O|RETN|Return from non maskableinterrupt||
|lOl|Load location (DE) with location|RLm|Rotate left through carry operand m||
||(HL), increment DE, HL,
decrementBC|RLA|Rotateleft Ace. through carry||
|LDIR|Load location (DE) with location
(HL), increment DE, HL,|RLC (HL)
RLe(lX+d)|Rotatelocation (HL) left circular
Rotatelocation (lX+d) left circular||
||decrementBCand repeat until
Be=o|RLe(lV+d)|Rotatelocation (lV+d) left circular||
|NEG|Negate Ace. (2's complement)|RLC r|Rotate Reg. r left circular||
|Nap|Nooperation|RLCA|Rotate left circular Ace.||
|OR s|Logical'OR'oroperand s and Ace.|RLD|Rotate digit left and right between
Ace.andlocation(HL)||
|OTDR|Loadoutputport(C)with location
(HL) decrementHLandB,repeat|RRm|
Rotateright through carry operand m||
||untilB=O|RRA|Rotateright Ace. through carry||
|OTIR|Loadoutputport(C)with location
(HL), increment HL, decrementB,|RRCm|Rotateoperand m right circular||
||repeat untilB=O|RRCA|Rotate right circular Ace.||
|OUT(e),r|Loadoutputport(e)with Reg. r|RRD|Rotate digit right and left between||
|OUT (n), A|Loadoutputport(n)with Ace.||Ace.andlocation (HL)||
|OUTD|Loadoutputport(e)with location
(HL), decrementHLandB|RST p|Restarttolocation p||
|OUTI|Loadoutputport(e)with location
(HL), incrementHLanddecrement|SBCA, s|Subtractoperand s from Ace. with
carry||
||B|SBCHL,ss|SubtractReg. pairssfrom H L with|0|
|POPIX|LoadIXwithtopofstack||carry|
1:
"|
|POPIV|LoadIVwithtopofstack|SCF|Setcarry flag (C=l)|
0
..J
N|
|POP qq|Load Reg. pair qq withtopofstack|SET b, (HL)|SetBit boflocation (HL)|
>-
'"
"-|
|PUSHIX|Load I Xontostack|SET b, (lX+d)|SetBit boflocation(IX +d)|"-
'"
@
|
|PUSHIV|LoadIVontostack|SETb,(IV+d)|SetBit boflocation (lV+d)|f-
;I:
'"
02|
|PUSH qq|Load Reg. pairqqontostack|SETb,r|SetBit bofReg. r|
 
>-"-
0u|

---

<!-- page:452 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARV **439** 

**Table A·i. (Continued)** 

<!-- Start of picture text -->
o
r-----------------------------------------------------------------------------------,~
<.:i
o
..J
N
SLA  m  Sh ift operand m left arithmetic  SUB  s  Subtract operand s from Ace.  ;..
SRAm  Shift operand m right arithmetic  XOR  s  Exclusive  'OR' operand s and Ace.  '" 2:  ~ ~
SRL  m  Shift operand m right logical  " f--
" :t:  02
;..
~ __________________________________________________________________________________ ~u  "-o
<!-- End of picture text -->

**Table A·2. Z80 Operation Codes in Numerical Order** 

|**OBJECT CODE**|**INST**|**RUCTION**|**OBJECT CODE**|**INST**|**RUCTION**|
|---|---|---|---|---|---|
|00|NOP||19|ADD|HL,DE|
|**01VYYY**|LD|**Bc'data16**|IA|LD|A.lDEI|
|02|LD|(BCIA|IB|DEC|DE|
|03|INC|BC|IC|INC|E|
|04|INC|B|ID|DEC|E|
|05|DEC|B|IEyy|LD|**E.data**|
|06 yy|LD|**B,data**|IF|RRA||
|07|RLCA||**20 dlsp-2**|JR|**NZ,dlsp**|
|08|EX|AFAF'|21yyyy|LD|**HL.data16**|
|09|ADD|HL,BC|22ppqq|LD|laddrl.HL|
|OA|LD|A,(BCI|23|INC|HL|
|OB|DEC|BC|24|INC|H|
|OC|INC|C|25|DEC|H|
|OD|DEC|C|26 yy|LD|**H,data**|
|OEyy|LD|**C,data**|27|DAA||
|OF|RRCA||**28 dlsp-2**|JR|**Z,disp**|
|**10dlsp-2**|DJNZ|**dtsp**|29|ADD|
HL,HL|
|IIyyyy|LD|**DE,data16**|2Appqq|LD|HL,laddrl|
|12|LD|(DEI.A|2B|DEC|HL|
|13|INC|DE|2C|INC|L|
|14|INC|D|2D|DEC|L|
|15|DEC|D|2E|LD|**L,data**|
|16yy|LD|**D.data**|2F|CPL||
|17|RLA||30dlsp-2|JR|**NC,dlsp**|
|**18dtsp-2**|JR|**dlsp**|31yyyy|LD|**SP,data16**|

---

<!-- page:453 -->
**440** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

###### **Table A·2.** (Continued) 

|OBJECTCODE|INSTR|UCTION|OBJECTCODE|INS|TRUCTION|
|---|---|---|---|---|---|
|32ppqq|LD|laddriA|CB0Orn|RLC|reg|
|33|INC|SP|CB06|RLC|IHLI|
|34|INC|IHLI|CB01m|RRC|reg|
|35|DEC|IHLI|CBOE|RRC|IHLI|
|36 yy|LD|IHUdata|CB1Orrr|RL|reg|
|37|SCF||CB16|RL|IHLI|
|38|JR|C,drsp|CB1lrrr|RR|reg|
|39|ADD|HLSP|CBIE|RR|IHLI|
|3Appqq|LD|AJaddrl|CB2Om|SLA|reg|
|3B
3C|DEC
INC|SP
A|CB26
CB 2lrrr|SLA
SRA|IHLI
reg|
|3D|DEC|A|CB2E|SRA|
IHLI|
|3Eyy|LD|Adata|CB3 lrrr|SRL|reg|
|3F|CCF||CB3E|SRL|IHLI|
|40sss|LD|B,reg|CB01bbbrrr|BIT|b,reg|
|46|LD|B,IHLI|CB01bbbll0|BIT|b,IHLI|
|4lsss|LD|C,reg|CBlObbbrrr|RES|b.reg|
|4E|LD|CIHLI|CB10bbb 110|RES|b,IHLI|
|50sss|LD|D,reg|CBl1bbbrrr|SET|b,reg|
|56|LD|D,IHLI|CBllbbbllO|SET|b,IHLI|
|5lsss|LD|E,reg|CCppqq|CALL|Z,addr|
|5E|LD|E,IHLI|CDppqq|CALL|addr|
|60sss|LD|H,reg|CEyy|ADC|A,data|
|66|LD|H,IHLI|CF|RST|08H|
|6lsss|LD|L,reg|DO|RET|NC|
|6E|LD|UHLI|01|POP|DE|
|70sss|LD|IHLI,reg|02ppqq|JP|NC,addr|
|76|HALT||03yy|OUT|IportlA|
|7lsss|LD|A,reg|04ppqq|CALL|NC,addr|
|7E|LD|A,IHLI|05|PUSH|DE|
|80rrr|ADD|Areg|06yy|SUB|data|
|86|ADD|A,IHLI|07|RST|lOH|
|8lrrr|ADC|A,reg|08|RET|C|
|8E|ADC|A,IHLI|D9|EXX||
|gOm|SUB|reg|DAppqq|JP|C,addr|
|96|SUB|IHLI|DByy|IN|A,lportl|
|91m|SBC|A,reg|DCppqq|CALL|C,addr|
|9E|SBC|AIHLI|DOOOxx9|ADD|IX,pp|
|AOrrr|AND|reg|DO21yyyy|LD|IX-data16|
|A6|AND|IHLI|DO22ppqq|LD|laddrl.tX|
|Alrrr|XOR|reg|DO23|INC|IX|
|AE|XOR|IHLI|DO2Appqq|LD|IX,laddrl|
|BOm|OR|reg|DO2B|DEC|IX|
|B6|OR|IHLI|DO34dlsp|INC|OX+dlsp)|
|B1m|CP|reg|DO35 rjlSP|DEC|IIX +dlspl|
|BE|CP|IHLI|DO31:dlspYV
|LD|OX+dlspl.data
|
|CO|RET|NZ|DO01dddllOdlsp|LD|reg,OX+dlsp)|
|Cl|POP|BC|DO7Osssdlsp|LD|(IX+dlsp).reg|
|C2ppqq|JP|NZ,addr|DO86dlsp|ADD|A,IIX +dlspl|
|
C3ppqq|JP|
addr|
DO8Edlsp|ADC|
A,IIX +dlspl|
|C4ppqq|CALL|NZ,addr|DO96dlsp|SUB|(IX+dtsp)|
|C5|PUSH|BC|DO9Edlsp|SBC|AIIX+dlspl|
|C6 yy|ADD|A.data|DOA6dlsp|Ar-lD|IIX+dlspl|
|C7|RST|OOH|DOAEdlsp|XOR|IIX+dlspl|
|C8|RET|Z|DOB6dlsp|OR|IIX+dlspl|
|C9|RET||DOBEdlsp|CP|(IX+dlSp)|
|CAppqq|JP|Z,addr|DOCBdlsp06|RLC|IIX +dlspl|

---

<!-- page:454 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **441** 

**Table** A·2. (Continued) 

|OBJECTCODE|INS|TRUCTION|OBJECTCODE|INS|TRUCTION|
|---|---|---|---|---|---|
|DO CBdlspDE|RRC|IIX+dlsp)|EDBS|LDDR||
|DO CBdlsp16|RL|(IX+dlspl|EDB9|CPDR||
|DOCBdisPlE|RR|(IX+dlsp)|EDBA|IN DR||
|DOCBdlsp 26|SLA|(IX +dlsp)|EDBB|OTDR||
|DO CBdlsp2E|SRA|(IX+dlsp)|EEyy|XOR|data|
|DO CBdlsp3E|SRL|(IX+dlspl|EF|RST|2SH|
|DO CBdlsp01bbb110|BIT|b.IIX+dlsp)|FO|RET|P|
|DO CBdlsplObbb110|RES|b,(1X +dlsp)|F1|POP|AF|
|DO CBdlsp11bbb110|SET|b.OX+dlsp)|F2PPQQ|jp|P.addr|
|DOE1|PDP|IX|F3|01||
|DO E3|EX|(SP).IX|F4PPQQ|CALL|P,addr|
|DOE5|PUSH|IX|F5|PUSH|AF|
|DDE9|jp|IIX)|F6YV|OR|data|
|DDF9|LD|SP.IX|F7|RST|30H|
|DEyy|SBC|A.data|FS|RET|M|
|DF|RST|1SH|F9|LD|SP.HL|
|EO|RET|PO|FAPPQQ|jp|M.addr|
|E1|POP|HL|FB|EI||
|E2PPQQ|jp|PO,addr|FCPPQQ|CALL|M,addr|
|E3|EX|(SP).HL|FDOOxx9|ADD|IY,n|
|E4PPQQ|CALL|PO.addr|FD21yyyy|LD|IY,data16|
|E5|PUSH|HL|FD22PPQQ|LD|(addrl.IY|
|E6yy|AND|data|FD23|INC|IY|
|E7|RST|20H|FD2AppqQ|LD|IY.laddri|
|ES|RET|PE|FD2B|DEC|IY|
|E9|jp
|(HLI
|FO34dlsp
|INC|(ly+ dlsp)|
|EAPPQQ|jp|PE,addr|FO35 dlsp|DEC|(IV +dlsp)|
|EB|EX|DE.HL|FD36dlspYY|LD|(ly+dlsp),data|
|ECPPQQ|CALL|PE,addr|FD01ddd110dlsp|LD|reg.OY+dlsp)|
|ED01dddOOO|IN|reg.(C)|FD7Osssdlsp|LD|(ly+ dlsp},reg|
|ED01555001|OUT|(Cl.reg|FO86 dlsp|ADD|A.OY +dlsp)|
|EDOlxx 2|SBC|HL,rp|FDBEdlsp|ADC|A,(lY+dlsp)|
|EDOlxx 3ppqQ|LD|(addrl,rp|FD96 dlsp|SUB|(IV+dlsp)|
|ED44|NEG||FD9Edlsp|SBC|A.IIY+dlsp)|
|ED45|RETN||
FDA6 dlsp|AND|
(IV+dlsp)|
|ED01Onn110|1M|m|FDAEdlsp|XOR|(lY+dlsp)|
|ED47|LD|I.A|FDB6 dlsp|OR|(lY + dlSp)|
|ED01xx-ll|ADC|HL,rp|
FaBEdlsp|CP|IIY+dlsp)|
|ED01xxBppqq|LD|rp,(addr)|FD CB dlSP06|RLC|(IY+dlsp)|
|ED4D|RETI||FDCBdlspOE|RRC|(ly+dlsp)|
|ED4F|LD|R.A|FDCBdlsp16|RL|(lY+dlsp)|
|ED57|LD|A.I|FDCBdlsp1E|RR|IIY+dlsp)|
|ED5F|LD|A.R|FD CB dlSP 26|SLA|(lY+dtsp)|
|ED67|RRD||FDCBdlsp2E|SRA|(lY+dtspl|
|ED6F|RLD||FDCB dlsp3E|SRL|(lY+dlsp)|
|EDAO|LDI||FD CBdtsp01bbb110|BIT|b,OY+dlsp)|
|EDA1|CPI||
FDCBdlsplObbb110|RES|
b.IIY+dlsp)|
|EDA2|INI||FDCBdlsp 11bbb11O|SET|b,(lY+dtsp)|
|EDA3|OUTI||FDE1|POP|IY|
|
EDAS|
LDD||
FDE3|
EX|
(SP).IY|
|EDA9|CPD||FDE5|PUSH|
IY|
|EDAA|IND||FDE9|jp|(ly)|
|
EDAB|
OUTD||
FDF9|
LD|
SP.IY|
|ED80|
LDIR||
FEvv|
CP|
data|
|ED81|CPIR||FF|RST|3SH|
|EDB2|INIR|||||
|EDB3|OTIR|||||

---

<!-- page:455 -->
**442** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table A-3.** Z80 8-Bit Load Instructions 

||**Symbolic**|||Fla|g|s|||OP-C|ode|No.
of|No.
orM|No.
ofT|||
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|**Mnemonic**|
**Operation**|C|Z|_P/V_||s|NH|76|543|210|
Byte,|
Cycles|
Cycles|**Comm**|**ents**|
|LDr,r'|**r+--c'**|·|·|·||·|· ·|
01|r|r'|I|I|4|r,r'|Reg.|
|**LDI,n **|r~n|
·|
 ·|
·|
|
·|
· ·|
 
00|
r|110|2|2|7|000|B|
|||||||||
~|n|~||||001|C|
|LDr,(HL)|r~(HL)|·|·|·||•|· ·|
01|r|110|I|2|7|010|D|
|LDr, (lX+d)|r~(IX+d)|
·|
 ·|
·|
|
 ·|
 
~•|
 II|Oil|101|3|5|19|Oil|E|
|||||||||01|r|1I0||||100|H|
|||||||||~|d|~||||101|L|
|LDr, (IY+d)|r~(IY+d)|·|·|·||·|· ·|
II
01|III
r|101
110|3|5|19|III|A|
|LD(HL),r|(HL)~r|·|·|·||·|· ·|~
 
01|d
110|-
r|I|2|7|||
|LD(IX+d),r|(lX+d)~r|
·|
·|
 ·|
|
 ·|
· ·|
 
II
01|Oil
110|101
r|3|5|19|||
|||||||||~|d|~||||||
|LD(IY+d), r|(IY+d)~r|·|·|·||·|• •|II
01
|III
110
|101
r|3|5|19|||
|||||||||~|d|~||||||
|LD(HL), n|(HL)~n|·|·|·||·|· ·|
00
~|110
 n|110
~|2|3|10|||
|LD(IX+d), n|(IX+d)~n|·|·|·||·|· ·|
I I
00
~|
01I
110
 d|101
110
~|4|5|19|||
|||||||||~|n|~||||||
|LD(IY+d), n|(IY+d)~n|·|·|·||·|··|
11
00
~|111
110
 d|101
110
~|4|5|19|||
|||||||||~|n|~||||||
|LDA,(BC)|A~(BC)|·|·|·||·|· ·|
00|001|010|1|2|7|||
|LDA,(DE)|A~(DE)|
·|
 ·|
·|
|
·|
 •·|
 
00|Oil|**CID**|1|2|7|||
|LDA,(nn)|A~(nn)|
·|
 ·|
 ·|
|
·|
· ·|
 
00
~|III
 n|010
~|3|4|13|||
|||||||||~|n|~||||||
|LD(BC), A|(BC)~A|·|·|·||·|· ·|
00|000|010|1|2|7|||
|LD(DE), A|(DE)~-A|
·|
·|
·|
|
·|
· ·|
 
00|010|010|1|2|7|||
|LD(nn), A|**(nn)+- A **|
·|
·|
·|
|
·|
· ·|
 
00
~|110
 n|010
~|3|4|13|||
|||||||||~|n|~||||||
|LDA,I|A~I|·|
tI|FF
|
I|t
|0 0|
11
01|101
010|101
 111|2|2|9|||
|LDA,R|A~R|·|
t|
IF|
F|
 I|0 0|Il
01|101
Oil|101
 III|2|2|9|||
|LDI,A|I~A|·|·|·||·|· ·|
Il
01|101
000|101
111|2|2|9|||
|LDR,A|R~A
I|·|·|·||·|· ·|
II
01|101
 001|101
111|2|2|9|||

**Notes: r, r' means any of the registers A, B, C, D, E, H, L** 

**IFF the content of the interrupt enable flip-flop (IFF) is copied into the P/V flag** 

I- :I: " **2** :>- **_b_** 

**Flag Notation: • = flag not affected. 0 = flag reset, 1 = flag set, X = flag is unknown,** " **2** L-______________________________________________________________________________________ t = **flag is affected according to the result of the operation.** ~u :>- **_b_**

---

<!-- page:456 -->
###### APPENDIX A ZSO INSTRUCTION SET SUMMARV **443** 

Table A-4. Z80 16-Bit Load Instructions 

|Mnemonic|Symbolic
Operation|FI.,.
Op-Code
  
C Z
N H16543110|No.
of
Bytes|No.
ofM
Cycles|No.
ofT
States|Comments||
|---|---|---|---|---|---|---|---|
|LOdd,nn
lOIX,nn|dd_nn
IX-nn|'"S
·
00ddO001
···· · ·
II011101
00100001|||10
14|dd
Pair
00
BC
01
DE
10
HL
11
SP||
|lOIY,nn
LOHt,(nn)|IV-nn
H-(oo+l)
L.....(nn)|· · ·· ··
IIIII101
00100 001
· · · · ··
00101010|||14
16|||
|LOdd,(nn)|ddH_(nn+!)
ddL- (nn)|· · · · · ·
11101 101
01ddt011|||10|||
|LOIX,(nn)
LDIY,(nn)
LD(nn),HL|IXH....(00+\)
(XL<- (nn)
IYH<- {nn+l)
(YL .- (nn)
(on+1)..· H
(nn)......L|·· · · · ·
11011101
00101010
· · · · · ·
II111 101
00101010
· · ····
00tOO010|||20
10
16|||
|LO(nn),dd|(on+1)+-ddH
(nn)+- ddL|·· ··· ·
11101101
01ddO01\|||10|||
|LO(nn),IX|~nn+l).....IXH
(nn).....tXt|·· · · · ·
11011101
00 100010|||20|||
|LO(nn),IV|(nn+l)-IYH
(nn)-IYL|· · ··· ·
IIIII101
00100010|||20|||
|LDSP, HL
LDSP,IX|SP-HL
SP-IX|11111001
II011101
|||10|||
|LD SP,IY
PUSHqq
PU8HIX
PUSHIY
POPqq
popIX
POl'IY|SP-IV
(5P-2).....qqL
(8P-1)+-qqH
(8P-2) +-IXL
(SP-I)~IXH
(8P-2)+-IYL
(SP-I).·IYH
qqH -
(SP+l)
qqL~(SP)
IXH+- (8P+l)
IXL+- (SP)
IYH+- (8P+l)
IYL~(SP)|11III001
· · · · · ·
IIIII101
IIIII001
IIqqO101
· · · · · ·
11011 101
 
11100 101
11111iOl
11100 101
11qqO001
l
·
IIOIl101
11100 001
· .
11111 101
11100001|||10
II
15
15
10
14
14|qq
Pair
00
BC
01
DE
10
HL
11
AF|u
1':
63
N
;..
co
~|
|Notes:
ddI
qqI
(PA
FIa8Notation
|Sanyoftheregist
S8nyoftheregist
IR)H' (PAIR)L re
E
:
• =:flagnotaff
tflagisaffecte
|er pairs BC, DE, HL, SP
er pairs AF,BC,DE,HL
fer to highorderandlowordereight
.g.BCL=:C, AFH=A
ected, 0=:flag reset, 1=flag set, X= 
d according totheresultoftheopera
|bitsofthe
flagisunk
tion.
|register pa
nown,
|ir respect
|Ively.
|
:e:
@
f-:r:"
c:2
;..
"-
|

FIa8 Notation: • =: flag not affected, 0 =: flag reset, 1 = flag set, X = flag is unknown, t flag flag is affected according to the result of the operation. affected according to the result of the operation. the result of the operation. result of the operation. of the operation. the operation. operation. 

L-__________________________________________________________________________________ t flag flag is affected according to the result of the operation. affected according to the result of the operation. the result of the operation. result of the operation. of the operation. the operation. operation. ~8 "-

---

<!-- page:457 -->
0 1: 0 " .J N >- '" <--<-~ @ f- " :I: 02 >- 0.. 0 U 

###### 444 Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Table A·5. Z80 Exchange, Block Transfer, and Block Search Instructions 

|Mnemonic|Symbolic
Operation|Flags
"'
_C_Z VSNH|Op-Code
76543210|No.
01
Bytes|No.
olM
Cycles|No.
ofT
States|Comments|
|---|---|---|---|---|---|---|---|
|EXDE, HL
EXAF,AF'
EXX|DE··Hl
AF··AF'
(~*~)
H
L'|
.|11101011
 00001000
11011001|1|1||,Registerbankand
auxiliaryregister
bankexchange|
|EX(SP),ilL|H-(SP+l)
1- (SP)||11100011|||19||
|EX (SP),IX|IXH-(SP+I)
IXL....(SPI||II011101
11100011|||23||
|l:X (SP), IV|
IVH"'(SP+I)
IV L....(SP)|· · .·. .
CD|11<sup>111 101</sup>
11100011|||23||
|_WI_|(DE)......(HLJ
DE-OE+1
ilL<- UL+I
Be...He-I|
· ·
1·
0
0|11101 101
10100000|||16|Load(HL)mto
(DE), Incrementthe
pointersand
decrementthebyte
counter(BC)|
|LDiR|(DEI...../IIL)
DE+- D[+I
liL<- HL+I
_Be_<- HC·I
Rl'peatuntil
lW=O|··
0·
0
0
CD|11101 101
10110000|||21
16|1fDC¢0
1rSC=0|
|LOO|(01:.)+-- (Ill)
1>1·,....OF-J
HL.....HL-!
IK-- BC-I|
· ·
f·
U0|11
_WI_101
10 101000|||16||
|LDOI{|(OL)+- (!-Ill
DE--- m',-I
III.......HL-l
Be- _8C-1_
Repealuntil
HC'"0|··
0·
I)
0
|11101 101
10111000|||21
16|IfBC."0
IfDe=0|
|('PI|A - (HL)
HL--HL+!
_BC..._8C-1|<%JCD
·
1!
I
1!
|11
101101
10100 001|||16||
|CPIR|A - (111.)
HL-HL+I
S('<- BC-I
Rep.'at until
A-"(IILIor
HC= 0|<%JCD
·
1
f
1
1
f
|11101 101
10110001|||21
16|IfBe'*0and A¢(HL)
IfBC:::0orA=(HL)|
|CPO|A - {HLJ
HL~-HL-I
_Be_- BC-I|<%J<sup>1</sup>
·
I
!
!
1
!
 
|11101 101
10101001|||16||
|('PDR|A - (HI.)
HL......HL-1
BC+--BC-J
Repeal until
A=IHL)or
BC=0|\1
1
·
!
!
I
1I|11101 101
10III001|||21
16|IfDe¢ 0andA..(HL)
!fBC=OorA=(HL)|

Notes: CD PIV flag i~ 0 if the result of RC-l "" 0, otherwise P/V = I (l) Z flag 1\ I if A = (HU, otherWIse Z:. D. 

Hag Notation: • = nag not affected, 0 = flag reset. 1 = nag set. X = flag IS unknown. _1_ =. nag I~ affecll!d accordmg to the re'rult of the operatJon.

---

<!-- page:458 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **445** 

**Table A-6.** Z80 8-Bit Arithmetic and Logical Instructions 

|**Mnemonic**|Symbolic
Operation|C||Z|F
~
V|la
 
|gs
S|N||H|Op-Co
76543|de
210|No.
of
Bytes|No.
ofM
Cycles|No.
ofT
States|**Comme**|**nts**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|ADDA,r
ADDA,n
ADDA,(HL)
ADDA,(IX+d)
I|**A-A+r**
A~A+n
A~A+(HLJ
A~A+(IX+d)
|;
;
;
!|
 
 
|I
;
I
I|V
V
 
V|
 
V
|;
 
;
 
;
 
;
|0
0
0
0|
 
|;
!
I
!|10IQQQ]
IIIQQQ]
~
n
10 IQQQ
II011
10 [QQQ
~
d|r
 110
-
IIIO
101
I11O
-|I
2
I
3|I
2
2
5|4
7
7
19|r
000
001
010
011
100
101
III|Reg.
B
C
0
E
H
L
A|
|
ADDA,(IY+d)|
 
A~A+(IY+dJ|!||I|V||;
|0||;|II111
10 [QQQ|101
IIIO|3|5|19|||
|ADCA,s
SUB s
SBeA,s
ANDs|A~A +S+ CY
A~A-s
A~A-s-CY
A~AA s|I
;
I
0|
 
 
|;
;
I
I|V
V
V
l>|
 
 
|I
 
;
 
I
I|0
I
I
<sup>0</sup>|
|I
;
I
1|~
d
[@]
[QIQ]
IQI.I]
 
[j]QJ|-
 
 
 
||||S**ISany**
(HL),(
(lY+d)
**ADDin**|**ofr,n,**
IX+dJ.
asshownfor
**struction**|
|ORs
XORs
CP s|A~AV s
A~A..s
A-s|0
0
I|
 
|I
I
I|P
P
|
 
V|;
 
!
 
I|0
0
I|
 
|0
0
I|[Q]]
Will
[ill]
|
 
 
||||Themd
replace
the AD|icatedbits
 the000In
Dsetabove.|
|INC r|r.- r+1|•||<sup>I</sup>|V||;
|0||;|00
ri|llill|I|I|4|||
|INC (HL)|(BLJ~(HLJ+ I|·||
I|V||I
|0||I|00110I|T.:QQ]|I|3|II|||
|INC(IX+d)|(IX+d)~
(IX+d)+1|
·|
|
 
;|V||I
|0||I|II011
001I0[
.
d|101
j]Q]
.|3|6|23|||
|INC(IY+dl
DECm|(IY+d)-
(lY+d)+ I
m+-m-I|•
•|
|<sup>I</sup>
<sup>t</sup>|
|V
V|!
 
I|0
I|
|I
;|IIIII
00'110 
-
d
|101
[J]Q]
0Jill|3|6|23|m isan
(IX+d).
shown 
**Samef **
'tatesa
Replac
10lmO|yofr,(HL),
 (IY+d)as
for INC
**orm.lt,mu**
s INC.
e100with
Pcode.|

Notes: The V symbol in till' P/V flag column indicate, that the P!V flag contains the overflow of the Ie,"1t of the **operatioc, Similarly the P symbol indicates panty. V;; I mc;,ms overtlow, V = 0 means not ovcrt1ow. p;:** I **means parity of the result is even, P** = 0 mcan~ **panty of thl' re'mlt iii odd.** Flag Notation: • = flag not affected, 0 = nag Ie<;ct, I = nag "'1. X = nag IS lInknown. t **= flag is affected according to the re!'lult of the opt!ratlon.** 

@ I- :t: ;: " ~ 

~ ______________________________________________________________________________________ ~8

---

<!-- page:459 -->
**446** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

.. !i; \!) 02 t 

**Tabl •• 7.** Z80 General-Purpose Arithmetic and CPU Control 

|Mnemonic|S)'IIIboJic
Operation|C|Z|Fl
~
 V|a
 
|p
S N H|
Op-Code
76 543 210|No.
of
Bytes|No.
arM
Cycles|No.
ofT
States|Comments|
|---|---|---|---|---|---|---|---|---|---|---|---|
|DAA|Converts acc.
content into
packedBCD
following add
or subtract
with packed
BCDoperands|t|*|
P||*•*|
00 100 111|1|1|4|Decimal adjust
accumulator|
|CPL|A+-A|•|•|•||•<sup>1 1</sup>|
00101111|1|1|4|Complement
**accumulator**
(one's complemen
t)|
|NEG|A+-O-A|t|t|<sup>V</sup>||t1t|11101101
01000 100|2|2|8|Negate acc. (two's
complement)|
|CCF|CY+-CY|t|•|•||•0X|
00111111|1|1|4|Complement car
flag|
|SCF|CY+-1|1|•|•||•0 0|
00 110111|1|1|4|Set carryflag|
|NOP|Nooperation|•|•|•||•• •|
00 000 000|1|1|4||
|HALT|CPUhalted|•|•|•||• • •|
01110 110|1|1|4||
|DI|IFF+-0|•|•|•||• • •|
11110011|I|1|4||
|EI|IFF +-1|•|•|•||• ••|
11111011|1|1|4||
|IMO|Set interrupt
mode 0|•|•|•||• ••|
11101101
01000 110|2|2|8||
|1M1|Set interrupt
mode 1|•|•|•||•••|
11101 101
01010 110|2|2|8||
|1M2|Set interrupt
mode 2|•|•|•||•• •|
11101101
01011 110|2|2|8||

Notes: IFF indicates the interrupt enable flip-flop CY indicates the carry flip· flop. 

Flag Notation: • = flag not affected, 0 = flag reset, 1 = flag set, X = flag is unknown, t = flag is affected according to the result of the operation. 

L-____________________________________________________________________________

---

<!-- page:460 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **447** 

u 25 3 _c:5_ N >- <Xl :::: ~ .. " !i: Oii "- >- 

**Table A-I.** Z80 16-Bit Arithmetic Instructions 

|**Mnemonic**|Symbolic
Operation|F
C ZIP~|lag
 S|s
N|H|O
 76|p-Co
543|de
210|No.
of
Bytes|No.
ofM
Cycles|No.
ofT
States|Comm|ents|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|ADDHL,ss
ADCHL,IS
SBC HL,IS|HL - HL+ss
HL-HL+ss+CY
HL-HL-ss-CY|*<sup>• •</sup>
 * *
V
* *
V|<sup>•</sup>
  
|<sup>0</sup>
*
0
*
I|<sup>X</sup>
X
X|<sup>00</sup>
 11
01
 1\
01|<sup>ssl</sup>
101
ssi
101
ssO|<sup>001</sup>
101
010
101
010|I
2
2|3
4
4|1\
15
15|as
00
01
10
11|Reg.
DC
DE
HL
SP|
|ADDIX,pp|IX-IX+pp|*• •|•|0|X|11
00|Oil
ppl|101
001|2|4|15|pp
00
01
10
11|Reg.
DC
DE
IX
SP|
|ADDIY,rr|IY-IY+rr|*<sup>••</sup>|<sup>•</sup>|<sup>0</sup>|<sup>X</sup>|<sup>11</sup>
00|<sup>III</sup>
rrl|<sup>101</sup>
001|2|4|15|rr
00
01
10
II|Reg.
He
DE
IV
SP|
|INCIS|**55-ss+1**|• • •|•|•|•|<sup>00</sup>|<sup>ssO</sup>|<sup>011</sup>|I|I|6|||
|INC IX|IX-IX+I|•••||• •|•|<sup>11</sup>
00|<sup>01\</sup>
100|<sup>101</sup>
 Oil|2|2|10|||
|INCIY|IY-IV+ I|• • •||• •|•|<sup>II</sup>
00|<sup>III</sup>
100|<sup>101</sup>
011|2|2|10|||
|DECss|**55-55-1**|•••||• •|•|<sup>00</sup>|<sup>551</sup>|<sup>011</sup>|I|I|6|||
|DEC IX|IX-lX-I|• • •||• •|•|<sup>11</sup>
00|<sup>011</sup>
101|<sup>101</sup>
011|2|2|10|||
|DECIY|IY-IY-I|• • •||• •|•|<sup>11</sup>
00|<sup>111</sup>
101|<sup>101</sup>
Oil|2|2|10|||

Notes: 55 is any of Ihe register pairs BC, DE, HI., SP pp is any of the register pairs BC, DE, IX, SP 

rr is any of the register pain BC, DE, IY. SP. 

Flag Notation: • = Ilag not affected, 0 = nag reset, I = Ilag set. X = nag IS unknown. t = flag is affected according to the result of the operdtion. 

L-______________________________________________________________________________________ ~8

---

<!-- page:461 -->
**448** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Table M. Z80 Rotate and Shift Instructions 

|Mnemonic|Symbolic
Operation|C||Z|
|F
_'t_
V|l
 
|ags
 S|
|N H|Op-Code
76 543 210|No.
or
Bytes|No.
'ofM
Cycles|No.
ofT
States|Comments|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|RLCA|~7~O~||*|<sup>•</sup>||<sup>•</sup>||<sup>•</sup>||<sup>0 0</sup>|<sup>00 000 111</sup>|1|I|4|Rotate left circular
accumulator|
|RLA|~
.|
|
*|
 <sup>•</sup>|
|
<sup>•</sup>|
|
<sup>•</sup>|
|
<sup>0 0</sup>|<sup>00 010111</sup>|I|I|4|Rotate left
accumulator|
|RRCA|Y7~O~|*||<sup>•</sup>||<sup>•</sup>||<sup>•</sup>|<sup>0</sup>|<sup>0</sup>|<sup>00 001III</sup>|I|I|4|Rotate right circular
accumulator|
|RRA|~|
|
*|
 <sup>•</sup>|
|
<sup>•</sup>|
|
<sup>•</sup>|
 <sup>0</sup>|
<sup>0</sup>|<sup>00 011111</sup>|1|1|4|Rotate right
accumulator|
|RLCr||_t_||*||
P||_t_|0|0|11001 011
OO[QQQ]r|2|2|8|Rotate left circular
register r|
|RLC(HL)||*
|
|*
|
|
p
|
|*
|
0
|0
|11001 011
1l|2|4|IS|r
~.
000
B|
|RLC(IX+d)
RLC(IY+d)|~
r,(HL),UX+dI.(IY+dl
|
*
*
|
 
 
|
 
_t_
*
|
 
 
|
P
 
p
|
 
 
|
 
*
*
|
 
 
0
 
0
|
0
0
|00(QQQ]0
 11011 101
II001 011
- <sup>d</sup>-
00[QQQ]1J0
 11111101
11001011
~d-
00[iiiiQ]110|4
4|6
6|23
23|
 
001
C
010
0
011
E
100
H
101
L
111
A|
|RLm
RRCm|~
III"r.(HLUIX+dI.(IYtdj
~
m "-r.(HL).(IX+d).(lV+d)|
_t_
 
*|
 
 
|
*
 
 
_t_|
 
 
|
 
P
 
P|
 
 
|
*
 
*|
 
0
 
0|
0
0|
[Q!Q]
 
~||||Instruction format and
states are as shown
for RLC,rn. To form
new OP-code replace
fiiQQJofRLC,m with
shown code|
|RRm|t::cij:8J
m-'r,(HL),(lX+dl.(IY+d1|*||*||
p||*|
0|0|
(]IT]|||||
|SLAm|~o
m-,;r.IHLI.nX+dl.ClYtd)|
_t_|
|
*|
|
P||*|
0|0|
rnQ]|||||
|SRAm|~
mEr.IHLI,(lX+dl,(lY+d)|
_t_|
|
*|
|
 
P|
|
;|0|0|
[ill]|||||
|SRLm|~
m~r(HL),{IX+dl.(IY+d)|
_t_|
|
_t_|
|
<sup>P</sup>|
|
*|
0|0|
[ill]|||||
|RLD|'~tHLo|•||_t_||P||;|0|0|II101101
01101111|2|5|18|Rotate digit left and
right between the
accumulator|
|RRD|A~tHLo|.||
_t_||p||*|
0|0|11101101
01100III|2|5|18|and location (HL).
The contentofthe
upper halfofthe
accumulator is
unaffected|

> Flag'Notation: • = lIag not affected, 0 = flag reset, I = flag set, X = flag is unknown, _t_ = flag is affected according to the result of the operation.

---

<!-- page:462 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **449** 

**Table A-10.** Z80 Bit Manipulation Instructions 

|Mnemonic|Symbolic
Operation|C Z|F
~
V|la
 
|g
|s
S|
N|H|Op-Co
76543|de
 210|/110.
or
Bytes|No.
ofM
Cycles|No.
ofT
States|Comm|ents|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|BITb.,
BIT b, (HL)
BITb,(IX+d)
BITb.(lY +d)
SETb,,
SETb,(HL)
SETb,(lX+d)
SET b, (IY+d)|Z+-'b
z+-'('HIib
Z+-(lX+d)b
Z+-(lY+d)b
'b+-1
(HL)b-I
(IX+d)b+- 1
(IY+d)b'"1|•*
•*
•*
•*
• •
• •
•·
••|
X
 
X
 
X
 
X
•
 •
 •
 •|
 
 
 
 
 
  
|
 
 
 
 
 
 
|X
X
X
X
•
•
•
•|0
0
0
0
•
•
•
•|1
1
1
1
•
•
•
•|11oot
01
b
11001
01
b
11011
11001
+-
d
01
b
11lit
11001
+-
d
01
b
 <sup>11001</sup>
ITIlb
 <sup>11001</sup>
[j]b
 <sup>11011</sup>
11001
- <sup>d</sup>
[j]b
 <sup>11111</sup>
11001
...
d
OIl<sup>b</sup>|011
<sup>,</sup>
011
110
101
011
....
110
 101
011
....
110
<sup>011</sup>
r
<sup>011</sup>
110
<sup>101</sup>
011
....
1\0
 <sup>101</sup>
011
....
110|2
2
4
4
2
2
4
4|2
3
_5_
_5_
2
4
6
6|8
12
20
20
8
IS
23
23|,
000
001
010
011
100
101
III
b
000
001
010
011
100
101
110
111|Reg.
B
C
D
E
H
L
A
Bit Tested
0
I
2
3
4
_5_
6
7|
|RESb,m|~+-O
m="(HL),
(IX+d),
(lY+d)||||||||[iQ]|||||Tofor
codere
ofSET
[Q).Fl
states f
instruc|mnewoP·
place[TI)
 b,mwith
agsandtime
orSET
tion|
|Notes:
Then
FlagNotstion:|otation~indic
•=flagnotaff
*=flagi. affec|atesbit
ected,
ted ac|b (
0=
cord|0
 f
i|t
la
n|o
g
g|7)0
,ese
 toth|'l
t,
e|ocations
I~flag s
resultof|.
et. X= 
the ope|flag is unk
ration.|nown,||||

@ f- :I: <.:) 0:: >- o 0- 

~ __________________________________________________________________________ ~U

---

<!-- page:463 -->
**450** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table A·11.** Z80 Jump Instructions 

|**Mnemonic**|Symbolic
Operation|C|Z|Fl
~
V|a
 
|gs
S N H|
76|Op-Code
 543 210|No.
of
Hytes|No.
ofM
Cycles|No.
ofT
States|**Comments**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|IP nn|**PC-nn**|•|•|•||•••|<sup>II</sup>
-
-|<sup>000 011</sup>

n
.~

n
~|3|3|10|cc
Condition|
|IPcc, nn|Ifcondition cc
**istruePC-nn,**
**otherwise**
**continue**|•
|•|•||• • •|II
+.
-|cc
010
n
~
n
~|J|3|10|000
NZnon zero
001
Z**zero**
010
NCnon carry
Oil
C**carry**
100
POpari ty odd
101
PEpari ty even
 
Piii|
|lRe|PC+-PC+e|•|•|•||•••|<sup>00</sup>
-|<sup>OIl000</sup>
 <sup>e-2</sup>
~|2|3|12|110
 sgnpostve
III
Msignnegative|
|lRC, e|IfC=0,
**continue**|•|•|•||•• •|<sup>00</sup>
-|
 <sup>III000</sup>
 <sup>e-2</sup>
~|2|2|7|**Ifcondition not met**|
||IfC=I,
PC-PC+e||||||||2|3|12|If condition_is_met|
|lRNC,e|IfC=I,
**continue**|•|•|·||•••|<sup>00</sup>
-|<sup>110 000</sup>
 <sup>e-2</sup>
~|2|2|7|If condition not met|
||IfC=0,
PC-PC+e||||||||2|3|12|**IfconditionISmet**|
|lRZ, e|IfZ=0
**continue**|•|•|•||• • •|<sup>00</sup>
-|<sup>101000</sup>
 <sup>e-2</sup>
~|2|2|7|**Ifl.:onditionnotmet**|
||IfZ=I,
PC-PCte||||||||2|3|12|**IfconditionISmet**|
|lRNZ, e|IfZ=I,
**continue**|•|•|•||•• •|<sup>00</sup>
-|<sup>100 000</sup>
 <sup>e-2</sup>
~|2|2|7|**Ifcondition notrnt'**|
||IfZ=0,
l'C-PC+e||||||||2|3|12|**Ifcondition met**|
|IP (HL)|PC-HL|•|•|•||•• •|<sup>1;</sup>|<sup>101001</sup>|1|1|4||
|IP (IX)|PC-IX|•|•|•||•·•|<sup>11</sup>
II|<sup>011101</sup>
 101001|2|2|8||
|IP (lY)|PC-IV|•|•|•||• • •|<sup>II</sup>
11|<sup>III101</sup>
 101DOl|2|2|8||
|DJNZ,e|B - B-1
IfB=0,
**continue**|•|•|•||•••|<sup>00</sup>
-|<sup>010 000</sup>
 <sup>e-2</sup>
~|2|2|8|IfB=0|
||IfB*0,
PC-PC+e||||||||2|3|13|IF B*0|

Notes: e represents the extension in the relative addressing mode. 

e is a signed two's complement number in the range <-126,129> 

e-2 in the op-code provides an effective address of pc +e as PC is incremented by 2 prior to the addition of e . 

Flag Notation: • = flag not affected, 0 = flag reset, I = flag set, X = flag is unknown, t = flag is affected according to the result of the operation.

---

<!-- page:464 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **451** 

o ~ g N i:; ..... ~ " f-o :I: C t 02 

**Table A·12.** Z80 Call and Return Instructions 

|Mnemonic|Symbolic
Operation|F
~
C ZV|lags
 
 S|
||N|H|1|O!K:ode
6543210|No.
of
Bytes|No.
ofM
Cycles|No.
ofT
States|Com|ments||
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|CALL nn|(SP-I)....PCH
(SP-2)....PCL
**PC-nn**|• ••|•|||•|•|<sup>I</sup>
...
....|<sup>I001 101</sup>
.
n
....
 
n
....|3|_S_|11||||
|CALL cc, nn|Ifcondition
cc is false
**continue,**
otherwise
**sameas**
CALLnn|• •|••|||•|•|<sup>I</sup>
....
...|<sup>Icc</sup>
100
 
n
....
.
n
....|3
3|3
_S_|10
17|Ifcc
**Ifcc**|is false
**is true**||
|RET|PCL <-(SP)
PCH<-(SP+I)|•••|•|||•|•|<sup>I</sup>|<sup>I001 001</sup>|I|3|10||||
|RETcc|Ifcondition
ccisfalse
**continue,**
**otherwise**
**sameas**|•••|•|||•|•|<sup>I</sup>|<sup>Icc000</sup>|1
1|I
3|_S_
II|Ifcc
Ifcc 
cc|is false
 is true
Cond|ition|
||RET||||||||||||000
001
|NZ
Z
|**non zero**
zero|
|RETI|Return from
interrupt|•••|•|||•|•|<sup>I</sup>
0|<sup>I101101</sup>
1 001 101|2|4|14|010
011
100
|NC
C
PO
|noncarry
carry
parityodd
|
|RETN
RSTp|Returnfrom
non maskable
interrupt
(SP-I)....PCH
(SP-2)+-PCL
PCH....O
PCL....P|• • 
• • •|• •
•|
|
|•
•|•
•|1
 
0
 <sup>I</sup>|1 101 101
1000101
<sup>I</sup>
t
III|2
1|4
3|14
11|101
110
III
t
000
001
010
011
100
101
110
III|PE
P
M
P
ooH
08H
10H
18H
20H
28H
30H
38H|parityeven
sign positive
signnegative|

Flag Notation: • * = = flag flag is not affected according affected, 0 = flag reset, I to the result = flag set, X of the operation. = flag is unknown 

L-____________________________________________________________________________ ~8

---

<!-- page:465 -->
###### **452** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

**Table A·13.** Z80 I/O Instructions 

|**Mnemonic**|Symbolic
Operation|C||Z|Fl
~
V|ag
|s
S|
N'H|Op-Code
76543210|No.
of
8ytes|No.
ofM
Cycles|No.
ofT
States|Comment.|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|IN A,(n)|A-(n)|•||•|•||•|• •|<sup>11011 011</sup>
-
n-|2|3|11|ntoAO- A7
AcctoAS-AI5|
|IN,,(C)|,-(C)
if'=110only
the flagswill
beaffected|·
 
|
I"
|
_t_
i'
"|<sup>P</sup>
 
||_t_|0
I|11101 101
01<sup>,</sup>000|2|3|12|
CtoAO-A7
8toAS - AIS|
|INI|(HL)-(C)
8-8·1
HL-HL+I|
X|I
|
_t_|
X||X|I
X|II101 101
10100010|2|4|16|CtoAO- A7
8toAS- AI5|
|[NIR|(HL)-(C)
8-8·1
HL-HL+I
Repeat until
8=0|X
||I
"|X
||X|I
X|11101 101
10 110010|2
2|5
([f8"0)
4
(If B =0)|21
16|CtoAO- ~
8toAS- AIS|
|||
|:
|,
|
|||||||||
|IND|(HL)-(C)
8~8-1
HL-HL-I|X||~|X||X|I
X|II101101
10101010|2|4|16|CtoAO-A7
8toAS- AI5|
|INDR|(HL)-(C)
B-8-1
HL~HL-I
**Repeat until**
B=O|X||I|X||X|I
X|11101101
10III010|2
2|5
(IfB..0)
4
(If B =0)|21
16|CtoAO- A7
BtoAS- AI5|
|OUT(n),A|(n)-A|·||·|·||<sup>•</sup>|·<sup>•</sup>|<sup>II010Oil</sup>
+- n-->|2|3|II|ntoAO- A7
Ace toAS- AI5|
|OUT(C)"|(C)~,|·|
Q|·
)|·
|||· ·|
11101101
01<sup>,</sup>001|2|3|12|CtoAO- A7
BtoAB-AI5|
|OUT!|(C)~(HL)
B~B-I
HL-HL+I|X||
t|
X||X|I
X|11101101
**10**100OIl|2|4|16|CtoAO- A7
BtoAS- AI5|
|OTIR|(C)~(HL)
B-B-I
HL-HL+I
**Repeat until**
B=O|X
||I
|X
||X|1X|11101101
10 110OIl|2
2|5
(If B..0)
4
(If B = 0)|21
16|('toAU- A7
BtoAg- AI5|
||||I|,||||||||||
|OUTD|(C)~(HL)
B~B-I
HL~HL-I|
X|I|""
I|
X||X|I
X|II101101
10101Oil|2|4|16|('toAO- A7
BtoAS- AI5|
|OTDR|(C)~(HL)
B-B-I
HL~HL-I
**Repeat until**
B=O|X||I|X||X|I
X|II101101
10III011|2
2|5
(If B..0)
4
(lfB=0)|21
16|C toAO- A7
BtoAg-A15|

> **Notes:** Q) **If the result of B-1 is zero the Z flag is set, otherwise it is reset·** 

Flag Notation: • = **flag not affected, 0 = flag reset, 1 = flag set, X = flag is unknown,** t **= flag is affected according to the result of the operation.**

---

<!-- page:466 -->
###### APPENDIX A: Z80 INSTRUCTION SET SUMMARY **453** 

###### **Table A·14.** Summary of Z80 Flag Operations 

|**IDstruction**|c
|z 
|**\**
|
|
|**N**
|**H**
|Comments
|
|---|---|---|---|---|---|---|---|---|
|ADDA,.;ADCA,s|*
|*
|<sup>v</sup>
|
|
|<sup>o</sup>
|<sup>*</sup>
|
8·bit add or add with carry
|
|SUBs;SBCA,s,CPs,NEG|
*
|
*
|
 <sup>v</sup>
|
|
|<sup>I</sup>
|<sup>*</sup>|
8·bit subtract, subtract with carry, compare and
negate accumulator|
|ANOs
|0
|*
|P
|
|
|
 
0|I|Logjcal operations|
|ORs;XORs|0
|*
|P
|
|
|
 
0
|0
|And set's different flags|
|INCs|e
|
*
*|
 V
|
  
|
 
|
 
 
0|f|8-bit increment|
|DECm|e
|
|<sup>V</sup>
|
|
|

I|*|
8·bit decrement|
|ADDDD,ss|
*
|
 e
|
<sup>e</sup>
|
|<sup>e</sup>
|
 

0
|
X
|
 
16·bit add|
|ADCHL,ss
|*
|*
|<sup>v</sup>
|
|
|
0 
|x|
16·bit add with carry|
|SBCHL,ss|
*|
|
v|
|
|
 
I|X|16·bit subtract with carry|
|RLA;RLCA,RRA,RRCA|
f
*|
<sup>e</sup>
|
<sup>e</sup>|
|
<sup>e</sup>|
 
o|0|Rotate accumulator|
|RLm;RLCm;RRm;RRCm
SLAm;SRAm;SRLm||f|p|||o|0|Rotate and shift location m|
|RLO,RRD|e
|f
|P
|
|f
|0
|0
|Rotate digit left and right|
|DAA|f|f|<sup>P</sup>||f|<sup>e</sup>|f|Decimal adjust accumulator|
|CPL|e|e|e||e||I|Complement accumulator|
|SCF||e|e||e|o|0|Set carry|
|CCF||e
|e
||e|0|X|Complement carry|
|IN r,(C)|e|f|P|||o|0|Input register indirect|
|INI; IND; OUTI; OUTO|e|f|X|||I|X|Block input andoutput|
|INIR; INDR; OTlR; OTOR|•|I|X|||I|X|Z=0ifB..0 otherwise Z=I|
|LDI,LOO|
**·**|
**x**|
t||X|0|0|Block transfer instructions|
|LDIR,LODR|**e**|**X**|o||X|0|0|P/V=IifBC..0,otherwise P/V=0|
|CPI, CPIR, CPO, CPDR|•|f|<sup>t</sup>||<sup>t</sup>|<sup>l </sup>|<sup>X</sup>|Block search instructions
Z=IifA=(HL), otherwiseZ=0
P/V=IifBC..0,otherwise P/V=0|
|LDA,I;LDA,R|•|f|_F_
|_F_
|_f_
|0
|0|The contentofthe interrupt enable f1ip·flop(IFF)
iscopied into the P/V flag|
|BITb,s|•
|f
|x
|i
|x
|0
|I
|The stateofbit boflocation siscopied into theZflag|
|NEG|
t|
t|V||t|I|t|Nega te accum ulator|

The following notation is used in this table: 

Symbol Operation c **Carry/link flag. C= 1 if the operation produced a carry from the MSB of the operand or result.** z **Zero flag. Z= 1 if the result of the operation is zero.** s **Sign flag. S=1 if the MSB of the result is one.** PfV **Parity or overflow flag. Parity (P) and overflow (V) share the same flag. Logical operations affect this flag with the parity of the result while arithmetic operations affect this flag with the overflow of the result. If** **_P/V_ holds parity.** **_PN=l_ if the result of the operation is even, PfV=O if result is odd. If P/V holds overflow, P/V=1** if the **result of the operation produced an overflow.** H **Half-carry flag. H=1** if the **add or subtract operation produced a carry into or borrow from into bit 4 of the accumulator.** N **Add/Subtract flag. N=l if the previous operation was a subtract. H and N flags are used in conjunction with the decimal adjust instruction (DAA) to properly correct the re· sult into packed nCD format following addition or subtraction using operands with packed BCD format. U** . ~: **g:: ::** ::~~~~,!:dboy~neg ~~e~~ti~~~UIt **of the operation.** ~ o **The flag is reset by the operation. 6** X I **The flag The flag is a "don't care." is set by the operation. q -** V **P/V flag affected according to the overflow result of the operation. N q** P **P/V flag affected according to the parity result of the operation.** ~ r **Anyone of the CPU registers A, B, C, D, E, H, L. ::::** S **Any 8-bit location for all the addressing modes allowed for the particular instruction. .** ~ 51 **Any 16-bit location for all the addressing modes allowed for that instruction.** @ il ~e~~e~~~:r.two **index registers IX or IY.** ~ R n 8-bit value in range <1), 255> t:> nn H,.bit value in range _<D._ 65535> i2 L-______________________________________________________________________________________ **m Any 8-bit location for all the addressing modes allowed for the particular instruction.** -J8 **t** 

**U** ~ **6 N q -** ~ **::::** ~ @ ~ t:> i2 **t**

---

<!-- page:467 -->
**454** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

(j ~ <.:i 0 ...J N >- co '" '" ~ @ f- '" C!l 0;: u "->- 0 

**Table A-15.** Summary of Z80 Restart Instructions 

<!-- Start of picture text -->
,--
OP
CODE
OOOOH  C7  'RST  0'
OOOSH  CF  'RST  S'
i----- f----
C  OOlOH  07  'RST  16'
A
l  r---
l
A  0018H  OF  'RST  24'
0
D
E H  0020H  E7  'RST  32'
S
S
002SH  EF  'RST 40'
0030H  F7  'RST 48'
003SH  FF  'RST 56'
"-"--- -~-  -
<!-- End of picture text -->

---

<!-- page:468 -->
APPENDIX A Z80 INSTRUCTION SET SUMMARY **455** 

###### Table A-16. Summary of the Z80 Assembler 

###### ASSEMBLER FIELD STRUCTURE 

The assembly language instructions have the standard field structure (see Table 

2-1). The required delimiters are: 

- 1) A colon after a label. except for the pseudo-operations EQU. DEFL. and MACRO. which require a space. 

- 2) A space after the operation code. 

- 3) A comma between operands in the operand field. (Remember this oneil 

- 4) A semicolon before a comment. 

- 5) Parentheses around memory references. 

###### LABELS 

The assembler allows six characters in labels; the first character must be a letter. while subsequent characters must be letters. numbers. ? • or the underbar character (_). We will use only capital letters or numbers. although some versions of the assembler allow lower-case letters and other symbols. 

###### RESERVED NAMES 

Some names are reserved as keywords and should not be used by the programmer. These are the register names (A. B. C. D. E. H. L. I. R). the double register names (IX. IV. SPI. the register names (AF. BC. DE. HL. AF·. BC·. DE'. HL·). and the states of the four testable flags IC. NC. Z. NZ. M. P. PE. PO). 

###### PSEUDO-OPERATIONS 

The assembler has the following basic pseudo-operations: 

DEFB or DB DEFINE BVTE DEFL DEFINE LABEL DEFM DEFINE STRING DEFS orDS - DEFINE STORAGE DEFWorDW - DEFINE WORD END END EQU EQUATE ORG ORIGIN 

###### ADDRESSES 

The Zilog zao assembler allows entries In the address field In any of the following forms: 

- 1) Decimal (the default case) 

   - Example: 1247 

- 2) Hexadecimal (must start With a digit and end With an H) Examples· 142CH. OE7H 

- 3) Octal (must end With 0 or O. but 0 IS far less confUSing) Example: 12470 or 12470 

- 4) Binary (must end with B) Example: 1001001000111 B 

- 5) ASCII (enclosed in single quotation marks) Example: 'HERE' 

- 6) As an offset from the Program Counter ($) Example: $+237H

---

<!-- page:469 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:470 -->
# Appendix B **Programming Reference for the zao PIO Device** 

<!-- Start of picture text -->
D2  I  40  D3
07  2  39  D4
D6  3  38  D5
CE  4  37  MI
C(5SEL  5  36  IORQ
B/ASEL  6  35  RD
A7  7  34  B7
A6  8  33  B6
A5  9  ~  85
A4  10  Z80  31  B4
GND  II  PIO  30  B3
A3  12  29  B2
A2  13  28  BI
Al  14  27  BO
AO  15  26  +5V
ASTB  16  25  ct>
ifS"fB  17  24  lEI
ARDY  18  23  iNf
DO  19  22  lEO
DI  20  21  BRDY
Pin Name  Description  Type
DO-07  Data Bus  Tristate, Bidirectional
CE  Device Enable  Input
B/ASEL  Select  Port A or Port B  Input
C/DSEL  Select Control or Data  Input
MI  Instruction fetch machine  Input
cycle signal from  CPU
IORQ  Input/ Output request from CPU  Input
RD  Read cycle status from CPU  Input
AO-A7  Port A Bus  Tristate, Bidirectional
ARDY  Register A Ready  Output
ASTB  Port A strobe pulse  Input
BO-B7  Port B Bus  Tristate, Bidirectional
BRDY  Register BReady  Output
BSTB  Port B strobe pulse  Input
lEI  Interrupt enable in  Input
lEO  Interrupt enable out  Output
INT  Interrupt request  Output, Open-drain
ct>,+5V,GND  Clock, Power, and Ground
<!-- End of picture text -->

**Figure B-1.** PIO pin assignments 

**457**

---

<!-- page:471 -->
**458** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

<!-- Start of picture text -->
+5VGND<I>
t t t
Data or
Control
} Handshake
CPU {  Peripheral
Interface  Interface
Data or
Control
} Handshake
Interrupt Control Lines
<!-- End of picture text -->

**Figure B-2.** Block diagram of the PIO 

<!-- Start of picture text -->
Data
Output
Reg
Internal Bus  (8  Bits)
8-Bit Peripheral
Data or Control Bus
Mask  Data
Control  Mask  Input
Reg
Reg  Reg
(2  Bits)  (8  Bits)  (8  Bits)
Input Data
Interrupt  Handshake
Requests  Lines
<!-- End of picture text -->

**Figure B-3.** Block diagram of PIO port _1/0_

---

<!-- page:472 -->
APPENDIX B PROGRAMMING REFERENCE FOR THE Z80 PIO DEVICE **459** 

<!-- Start of picture text -->
Register Selection
Select Lines
Register Selected
C/D  B/A
A Data
B Data
A Control
B Control
Mode Control Word  Interrupt Control Word
ID,ID,ID,ID.I'  I' I'  1'1  ID,IDdD,ID.1  0  I' 1'1'1
-.,-'-.-~  ~
t  t  ~'denllfle, mnde control wmd  ~Identlfies interrupt
I  L.._  -------Doo't care  control word
'----------Mode select  '-------D.  ~  0  No mask word follows
Mode 0  Output  D4  =  I  Mask word follows
Mode 1  Input  L--------D,  ~  0  Active level is low
Mode 2  Bidirectional  Ds  =  I  Active level is high
Mode 3  Bit Control  '---------g<  6  ~  Interrupt Interrupt on on OR AN D function function
'----------D,  ~  0  Interrupt disabled
D7  = I  Interrupt enabled·
*Note: The Port IS  not enabled until the interrupt enable
is followed by an active  M  t.
Interrupt Vector Word  Mask Control Word
LDJDoI~I~ID,I~ID11°1  I~I~I~I~I~I~I~I~I
~ vector ldentifiesinterrUPt  f '------M Bo-M B7  mask bits.  A
User-supplied interrupt  bit  is  mOnitored for an
vector  Interrupt if it  is  defined
as an input and the mask
bit is  set to O.
1/0  Register Control Word  Interrupt Disable Word
I~I~I~I~I~I~I~I~I  ID,ID61~1~lolol 'I II
"
+ L.._ ------0  sets  bit  to output  ----I  --Cldentifies interrupt
I sets bit  to mput  disable word
'--------Oon'1 care
'----------07  =  0  Interrupt disable
07  =  I  Interrupt enable
<!-- End of picture text -->

Figure 1-4. Programming summary for the PIO

---

<!-- page:473 -->
**460** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

<!-- Start of picture text -->
Ml  MO  Mode
0  0  Output  When selecting Mode 3, the next byte must
0  I  Input  set the I/O Register:
I  0  Bidirectional
I  I  Bit Control
1/0= I Sets bit to input
1/0= 0 Sets bit to output
<!-- End of picture text -->

<!-- Start of picture text -->
PIO  Mode  Meaning  Control Word
(Binary) (Hex)
0  Output  00001111  OF
I  Input  01001111  4F
2  Bidirectional  10001111  8F
3  Control  11001111  CF
Note that bits  -4  and 5 are not used and
could have any values.
<!-- End of picture text -->

**Figure 1-5.** Mode control for the **PIO** 

<!-- Start of picture text -->
7  6  5  4  3  2  o -4---  Bit no.
r-...,......,r-..,..-r-T""...,.-TI-O ... ~Command byte
IL]
1  .. ---Interrupt vector specified
t
'----------Output these eight bits when
an interrupt request is acknowledged
<!-- End of picture text -->

**Figure 1-6.** Interrupt vector loading format for the **PIO**

---

<!-- page:474 -->
APPENDIX B PROGRAMMING l<tFERENCE FOR THE Z80 PIO DEVICE **461** 

<!-- Start of picture text -->
7  6  5  4  3  2  o  ......--Bitno.
r-1--r"'1--r"'1 x--r"'1 x--r"'I-1 "'1-) "'1--r"'1-1  ~Control code
Mode select code
TT'+'  Don't care
00 Output, mode 0
01  Input, mode I
10  Bidirectional, mode 2
II Control, mode 3
<!-- End of picture text -->

**Figure B-7.** Mode selection format for the PIO 

<!-- Start of picture text -->
7  6  5  4  3  2  I  0....- Bit no.
t  Ixlxlxlolollil  Control code
---.-'  -----
t  +L..-____ Interrupt enable control
L-----------Don't care
1...------_______ 0 Disable interrupts
1 Enable interrupts
<!-- End of picture text -->

**Rgure 1-8.** Interrupt enable/disable format for the PIO

---

<!-- page:475 -->
###### **462** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

<!-- Start of picture text -->
7  654  3  2  o ~Bitno.
Control code
I I I I  I  0  I  I  I  I  I  I
~
•
t  Interrupt control word
I if interrupt select mask follows
o  otherwise
I high input on selected pins is active
o low input on selected pins is active
I AND selected pins for interrupt
o OR selected pins for interrupt
I Enable interrupts
o Disable interrupts
<!-- End of picture text -->

**Figure 1-,.** Interrupt condition-setting format for the PIO (mode 3 only) 

**Table 1-1.** PIO Select Logic 

||Signal||Selected Location|
|---|---|---|---|
|CE|B/ASEL|C/DSEL||
|0|0|0|. Port A data buffer|
|0|0|I|Port A control buffer|
|0|I|0|Port B data buffer|
|0|I|I|Port B control buffer|
|I|X|X|Device not selected|

**Table 1-2.** Addressing of PIO Control Registers 

|Register|Addressing|
|---|---|
|Mode control|D3=D2= Dl =Do= I|
|Input/ Output control|Next byte after mode control
sets mode3|
|Mask control register|D3=0,D2= Dl =Do= I|
|Interrupt mask register|Next byte after mask control
register accessed with D4= I|
|Interrupt enable|D3=D2= 0, Dl =Do= I|
|Interrupt vector|Do=I|

---

<!-- page:476 -->
### Appendix C **ASCII Character Set** 

|
LSD|~|
0
**000**|
1
**001**|2
**010**|3
**011**|4
**100**|5
**101**|6
**110**|7
**111**|
|---|---|---|---|---|---|---|---|---|---|
|0|0000|NUL|DLE|SP|0|@|P|.|P|
|I|0001|SOH|DCI|!|I|A|Q|a|q|
|2|0010|STX|DC2|"|2|B|R|b|r|
|3|0011|ETX|DC3|#|3|C|S|c|s|
|4|0100|EOT|DC4|$|4|D|T|d|t|
|5|0101|ENQ|NAK|%|5|E|U|e|u|
|6|0110|ACK|SYN|&|6|F|V|f|v|
|7|0111|BEL|ETB|,|7|G|W|g|w|
|8|1000|BS|CAN|(|8|H|X|h|x|
|9|1001|HT|EM|)|9|I|Y|i|y|
|A|1010|LF|SUB|*||J|Z|j|z|
|B|1011|VT|ESC|+|,|K|[|k|}|
|C|1100|FF|FS||<|L|\|I|I|
|D|1101|CR|GS|-|=|M|]|m|f|
|E|1110|SO|RS|•|>|N|_1\_|n|-|
|F|1111|SI|US|_I_|?|0|-|0|DEL|

**463**

---

<!-- page:477 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:478 -->
##### Glossary
###### A 

- _Absolute address._ An address that identifies a storage location or an I/O device without the use of a base, offset, or other factor. _See also_ Effective address, Relative offset. 

- _Absolute addressing._ An addressing mode in which the instruction contains the actual address required for its execution, as opposed to modes in which the instruction contains a relative offset or identifies a base register. 

- _Accumulator._ A register that is the implied source of one operand and the destination of the result in most arithmetic and logical operations. 

- _Active transition._ The edge on a strobe line that sets an indicator. The alternatives are a negative edge (l to 0 transition) or a positive edge (0 to 1 transition). 

- _Address._ The identification code that distinguishes one memory location or I/O port from another and that can be used to select a specific one. 

- _Addressing mode._ The method for specifying the addresses to be used in executing an instruction. Common addressing modes are direct, immediate, indexed, indirect, and relative. 

- _Address register._ A register that contains a memory address. 

_Address space._ The total range of addresses to which a particular computer may refer. 

_ALU. See_ Arithmetic-logic unit. 

- _Arithmetic-logic unit_ (ALU). A device that can perform a variety of arithmetic and logical functions; function inputs select which one the device performs during a particular cycle. 

**465**

---

<!-- page:479 -->
**466** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- _Arithmetic shift._ A shift operation that keeps the sign (most significant) bit the same. In a right shift, this results in copies of the sign bit moving right (called _sign extension)._ 

_Arm._ Usually refers specifically to interrupts. _See_ Enable. 

- _Array._ A collection of related data items, usually stored in consecutive memory addresses. 

- _ASCII_ (American Standard Code for Information Interchange). A 7-bit character code widely used in computers and communications. 

- _Assembler._ A computer program that converts assembly language programs into a form (machine language) that the computer can execute directly. The assembler translates mnemonic operation codes and names into their numerical equivalents and assigns locations in memory to data and instructions. 

- _Assembly language._ A computer language in which the programmer can use mnemonic operation codes, labels, and names to refer to their numerical equivalents. 

- _Asynchronous._ Operating without reference to an overall timing source, that is, at irregular intervals. 

- _Autodecrementing._ The automatic decrementing of an address register as part of the execution of an instruction that uses it. 

- _Autoincrementing._ The automatic incrementing of an address register as part of the execution of an instruction that uses it. 

- _Automatic mode_ (of a peripheral chip). An operating mode in which the peripheral chip produces control signals automatically without specific program intervention. 

###### B 

- _Base address._ The address in memory at which an array or table starts. Also called _starting address_ or _base._ 

- _Baud._ A measure of the rate at which serial data is transmitted; bits per second, including both data bits and bits used for synchronization, error checking, and other purposes. Common baud rates are no, 300, 1200, 2400, 4800, 9600, and 19,200. 

- _Baud rate generator._ A device that generates the proper time intervals between bits for serial data transmission. 

- _BCD_ (Binary-Coded Decimal). A representation of decimal numbers in which each decimal digit is coded separately into a binary number. 

- _Bidirectional._ Capable of transporting signals in.either direction.

---

<!-- page:480 -->
GLOSSARY **467** 

###### _Binary-coded decimal. See_ BCD. 

- _Binary search._ A search method that divides the set of items to be searched into two equal (or nearly equal) parts in each iteration. The part containing the item being sought is determined and then used as the set in the next iteration. Each iteration of a binary search thus halves the size of the set being searched. This method obviously assumes an ordered set of items. 

- _BIOS_ (Basic _Input/Output_ System). The part of CP _I_ M that allows the operating system to use the _110_ devices for a particular computer. The computer manufacturer or dealer typically supplies the BIOS; Digital Research, the originator of CP _1M,_ provides only a sample BIOS with comments. 

- _Bit test._ An operation that determines whether a bit is 0 or I. Usually refers to a logical AND operation with an appropriate mask. 

- _Block._ An entire group or section, such as a set of registers or a section of memory. 

- _Block comparison_ (or _block compare)._ A search that extends through a block of memory until either the item being sought is found or the entire block is examined. 

- _Block move._ Moving an entire set of data from one area of memory to another. 

- _Block search. See_ Block comparison. 

- _Boolean variable._ A variable that has only two possible values, which may be represented as true and false or as I and O. _See also_ Flag. 

- _Borrow._ A bit that is set to I if a subtraction produces a negative result and to 0 if it produces a positive or zero result. The borrow is commonly used to subtract numbers that are too long to be handled in a single operation. 

- _Bounce._ Move back and forth between states before reaching a final state. Usually refers to mechanical switches that do not open or close cleanly, but rather move back and forth between positions for a while before settling down. 

- _Branch instruction. See_ Jump instruction. 

- _Breakpoint._ A condition specified by the user under which program execution is to end temporarily, used as an aid in debugging programs. The specification of the conditions under which execution will end is referred to as _setting breakpoints,_ and the deactivation of those conditions is referred to as _clearing breakpoints._ 

- _BSC_ (Binary Synchronous Communications or Bisync). An older line protocol often used by IBM computers and terminals. 

- _Bubble sort._ A sorting technique that works through the elements of an array consecutively, exchanging an element with its successor if they are out of order.

---

<!-- page:481 -->
- **468** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- _Buffer._ Temporary storage area generally used to hold data before they are transferred to their final destinations. 

- _Buffer empty._ A signal that is active when all data entered into a buffer or register have been transferred to their final destinations. 

- _Buffer full._ A signal that is active when a buffer or register is completely occupied with data that have not been transferred to their final destinations. 

- _Buffer index._ The index of the next available address in a buffer. 

- _Buffer pointer._ A storage location that contains the next available address in a buffer. 

- _Bug._ An error or flaw in a program. 

- _Byte._ A unit of eight bits. May be described as consisting of a high nibble or digit (the four most significant bits) and a low nibble or digit (the four least significant bits). 

- _Byte-length._ A length of eight bits per item. 

###### c 

- _Call_ (a subroutine). Transfer control to a subroutine while retaining the information required to resume the current program. A call differs from ajump or branch in that a call remembers the previous position in the program, whereas a jump or branch does not. 

- _Carry._ A bit that is I if an addition overflows into the succeeding digit position. 

- _Carry flag._ A flag that is I if the last operation generated a carry from the most significant bit and 0 if it did not. 

- _CASE statement._ A statement in a high-level computer language that directs the computer to perform one of several subprograms, depending on the value of a variable. That is, the computer performs the first subprogram if the variable has the first value specified, and so on. The computed GO TO statement serves a similar function in FORTRAN. 

- _Central processing unit_ (CPU). The control section of the computer; the part that controls its operations, fetches and executes instructions, and performs arithmetic and logical functions. 

- _Checksum._ A logical sum that is included in a block of data to guard against recording or transmission errors. Also referred to as _longitudinal parity_ or _longitudinal redundancy check_ (LRC). 

- _Circular shift. See_ Rotate.

---

<!-- page:482 -->
GLOSSARY **469** 

- _Cleaning the stack._ Removing unwanted items from the stack, usually by adjusting the stack pointer. 

_Clear._ Set to zero. 

- _Clock._ A regular timing signal that governs transitions in a system. 

- _Close_ (a file). To make a file inactive. The final contents of the file are the last information the user stored in it. The user must generally close a file after working with it. 

- _Coding._ Writing instructions in a computer language. 

- _Combo chip. See_ Multifunction device. 

- _Command register. See_ Control register. 

- _Comment._ A section of a program that has no function other than documentation. Comments are neither translated nor executed, but are simply copied into the program listing. 

- _Complement._ Invert; _see also_ One's complement, Two's complement. 

- _Concatenation._ Linking together, chaining, or uniting in a series. **In** string operations, concatenation refers to the placing of one string after another. 

- _Condition code. See_ Flag. 

- _Control_ (or _command) register._ A register whose contents determine the state of a transfer or the operating mode of a device. 

- _CP/M_ (Control Programl Microcomputer). A widely used disk operating system for Z80-based computers developed by Digital Research (Pacific Grove, CA). 

- _CTC_ (Clock/Timer Circuit). A programmable timer chip in the Z80 family. A CTC contains four 8-bit timers, range controls (prescalers), and other circuits. 

- _Cyclic redundancy check_ (CRC). An error-detecting code generated from a polynomial that can be added to a block of data or a storage area. 

###### D 

- _Data accepted._ A signal that is active when the most recent data have been transferred successfully. 

- _Data direction register._ A register that determines whether bidirectional _110_ lines are being used as inputs or outputs. 

- _Data-link control._ Conventions governing the format and timing of data exchange between communicating systems. Also called a _protocol._

---

<!-- page:483 -->
**470** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- _Data-link controller._ A chip that performs all or most of the functions required by a data-link control. The SIO is a data-link controller in the Z80 family. 

- _Data ready._ A signal that is active when new data are available to the receiver. Same as _valid data._ 

- _DDCMP_ (Digital Data Communications Message Protocol). A protocol that supports any method of physical data transfer (synchronous or asynchronous, serial or parallel). 

- _Debounce._ Convert the output from a contact with bounce into a single clean transition between states. Debouncing is most commonly applied to outputs from mechanical keys or switches that bounce back and forth before settling into their final positions. 

- _Debounce time._ The amount of time required to debounce a change of state. 

- _Debugger._ A systems program that helps users locate and correct errors in their programs. Some versions are referred to as dynamic debugging tools, or DDTs after the famous insecticide. Popular CP _1M_ debuggers are SID (Symbolic Instruction Debugger) and ZSID (Z80 Symbolic Instruction Debugger) from Digital Research. 

- _Debugging._ Locating and correcting errors in a program. 

- _Device address._ The address of a port associated with an _110_ device. 

- _Diagnostic._ A program that checks the operation of a device and reports its findings. 

- _Digit shift._ A shift of one BCD digit position or four bit positions. 

- _Direct addressing._ An addressing mode in which the instruction contains the address required for its execution. Note that the standard Z80 assembler requires parentheses around an address that is to be used directly. 

- _Disable_ (or _disarm)._ Prevent an activity from proceeding or a signal (such as an interrupt) from being recognized. 

- _Disarm._ Usually refers specifically to interrupts. _See_ Disable. 

- _Double word._ When dealing with microprocessors, a unit of 32 bits. 

_Driver. See 110_ driver. 

- _Dump._ A facility that displays the contents of an entire section of memory or group of registers on an output device. 

- _Dynamic allocation_ (of memory). The allocation of memory for a subprogram from whatever is available when the subprogram is called. An alternative is _static allocation_ of a fixed area of storage to each subprogram. Dynamic allocation often

---

<!-- page:484 -->
GLOSSARY **471** 

reduces overall memory usage because subprograms can share areas; it does, however, generally require additional execution time and overhead spent in memory management. 

###### E 

- _EBCDIC_ (Expanded Binary-Coded Decimal Interchange Code). An 8-bit character code often used in large computers. 

- _Echo._ Reflect transmitted information back to the transmitter; send back to a terminal the information received from it. 

- _Editor._ A program that manipulates text material and allows the user to make corrections, additions, deletions, and other changes. A popular CP / M editor is ED from Digital Research. 

_Effective address._ The actual address used by an instruction to fetch or store data. 

_EIA RS-232. See_ RS-232. 

- _Enable_ (or _arm)._ Allow an activity to proceed or a signal (such as an interrupt) to be recognized. 

- _Endless loop orjump-to-se/finstruction._ An instruction that transfers control to itself, thus executing indefinitely (or until a hardware signal interrupts it). 

- _Error-correcting code._ A code that the receiver can use to correct errors in messages; the code itself does not contain any additional message. 

- _Error-detecting code._ A code that the receiver can use to detect errors in messages; the code itself does not contain any additional message. 

- _Even parity._ A I-bit error-detecting code that makes the total number of 1 bits in a unit of data (including the parity bit) even. 

- _EXCLUSIVE OR function._ A logical function that is true if either, but not both, of its inputs is true. It is thus true if its inputs are not equal (that is, if one of them is a logic I and the other is a logic 0). 

- _Extend_ (a number). Add digits to a number to conform to a format without changing its value. For example, one may extend an 8-bit unsigned result with zeros to fill a 16-bit word. 

- _External reference._ The use in a program of a name that is defined in another program. 

###### F 

- _F register. See_ Flag register.

---

<!-- page:485 -->
**472** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- _Field._ A set of one or more positions within a larger unit, such as a byte, word, or record. 

- _File._ A collection of related information that is treated as a unit for purposes of storage or retrieval. 

- _Fill._ Placing values in storage areas not previously in use, initializing memory or storage. 

- _Flag_ (or _condition code_ or _status bit)._ A single bit that indicates a condition within the computer, often used to choose between alternative instruction sequences. 

- _Flag_ (software). An indicator that is either on or off and can be used to select between two alternative courses of action. _Boolean variable_ and _semaphore_ are other terms with the same meaning. 

- _Flag register._ A Z80 register that holds all the flags. Also called the _(processor) status register._ 

- _Free-running mode._ An operating mode for a timer in which it indicates the end of a time interval and then starts another of the same length. Also called a _continuous mode._ 

- _Function key._ A key that causes a system to execute a procedure or perform a function (such as clearing the screen of a video terminal). 

###### G 

- _Global variable._ A variable that is used in more than one section of a computer program rather than only locally. 

###### H 

- _Handshake._ An asynchronous transfer in which sender and receiver exchange signals to establish synchronization and to indicate the status of the data transfer. Typically, the sender indicates that new data are available and the receiver reads the data and indicates that it is ready for more. 

- _Hardware stack._ A stack that the computer manages automatically when executing instructions that use it. 

- _Head_ (of a queue). The location of the item most recently entered into a queue. 

- _Header, queue. See_ Queue header. 

- _Hexadecimal_ (or _hex)._ Number system with base 16. The digits are the decimal numbers 0 through 9, followed by the letters A through F (representing 10 through 15 decimal).

---

<!-- page:486 -->
GLOSSARY **473** 

_Hex code. See_ Object code. 

- _High-level language._ A programming language that is aimed toward the solution of problems, rather than being designed for convenient conversion into computer instructions. A compiler or interpreter translates a program written in a high-level language into a form that the computer can execute. Common high-level languages include Ada, BASIC, C, COBOL, FORTRAN, and Pascal. 

- _Immediate addressing._ An addressing mode in which the data required by an instruction are part of the instruction. The data immediately follow the operation code in memory. 

- _Index._ A data item used to identify a particular element of an array or table. 

- _Indexed addressing._ An addressing mode in which the address is modified by the contents of an index register to determine the effective address (the actual address used). 

- _Indexed indirect addressing. See_ Preindexing. 

- _Index register._ A register that can be used to modify memory addresses. 

- _Indirect addressing._ An addressing mode in which the effective address is the contents of the address included in the instruction, rather than the address itself. 

- _Indirect indexed addressing. See_ Postindexing. 

- _Indirect jump._ A jump instruction that transfers control to the address stored in a register or memory location rather than to a fixed address. 

- _Input_ / _output control block_ (lOCB). A group of storage locations that contains the information required to control the operation of an I/O device. Typically included in the information are the addresses of routines that perform operations such as transferring a single unit of data or determining device status. 

- _Input_ / _output control system_ (IOCS). A set of computer routines that controls the performance of I/O operations. 

- _Instruction._ A group of bits that defines a computer operation and is part of the instruction set. 

- _Instruction cycle._ The process of fetching, decoding, and executing an instruction. 

- _Instruction execution time._ The time required to fetch, decode, and execute an instruction.

---

<!-- page:487 -->
- **474** Z80 ASSEMBLV LANGUAGE SUBROUTINES 

- _InstructionJetch._ The process of addressing memory and reading an instruction into the CPU for decoding and execution. 

- _Instruction length._ The amount of memory needed to store a complete instruction. 

- _Instruction set._ The set of general-purpose instructions available on a given computer; the set of inputs to which the CPU will produce a known response when they are fetched, decoded, and executed. 

- _Interpolation._ Estimating values of a function at points between those at which the values are already known. 

- _Interrupt._ A signal that temporarily suspends the computer's normal sequence of operations and transfers control to a special routine. 

- _Interrupt-driven._ Dependent on interrupts for its operation; may idle until it receives an interrupt. 

- _Interrupt flag._ A bit in the input/ output section that is set when an event occurs that requires servicing by the CPU. Typical events include an active transition on a control line and the exhaustion of a count by a timer. 

- _Interrupt mask_ (or _interrupt enable)._ A bit that determines whether interrupts will be recognized. A mask or disable bit must be cleared to allow interrupts, whereas an enable bit must be set. 

- _Interrupt request._ A signal that is active when a peripheral is requesting service, often used to cause a CPU interrupt. _See also_ Interrupt flag. 

- _Interrupt service routine._ A program that performs the actions required to respond to an interrupt. 

- _Interrupt vector._ An address to which an interrupt directs the computer, usulllly the starting address of a service routine. 

- _Inverted borrow._ A bit that is set to 0 if a subtraction produces a negative result and to 1 if it produces a positive or 0 result. An inverted borrow can be used like a true borrow, except that the complement of its value (i.e., 1 minus its value) must be used in the extension to longer numbers. 

- _IOCB. See_ Input/ output control block. 

- _laCs. See_ Input/ output control system. 

- _1/_ a _device table._ A table that establishes the correspondence between the logical devices to which programs refer and the physical devices that are actually used in data transfers. An I/O device table must be placed in memory in order to run a

---

<!-- page:488 -->
GLOSSARV **475** 

program that refers to logical devices on a computer with a particular set of actual (physical) devices. The _110_ device table may, for example, contain the starting addresses of the _110_ drivers that handle the various devices. 

- _110 driver._ A computer program that transfers data to or from an _110_ device, also called a _driver_ or _110 utility._ The driver must perform initialization functions and handle status and control, as well as physically transfer the actual data. 

- _Isolated input I output._ An addressing method for _110_ ports that uses a decoding system distinct from that used by the memory section. I _10_ ports thus do not occupy memory addresses. 

###### J 

- _Jump instruction_ (or _branch instruction)._ An instruction that places a new value in the program counter, thus departing from the normal one-step incrementing. Jump instructions may be conditional; that is, the new value may be placed in the program counter only if a condition holds. 

- _Jump table._ A table consisting of the starting addresses of executable routines, used to transfer control to one of them. 

###### L 

- _Label._ A name attached to an instruction or statement in a program that identifies the location in memory of the machine language code or assignment produced from that instruction or statement. 

- _Latch._ A device that retains its contents until new data are specifically entered into it. 

- _Leading edge_ (of a binary pulse). The edge that marks the beginning of a pulse. 

- _Least significant bit._ The rightmost bit in a group of bits, that is, bit 0 of a byte or a l6-bit word. 

- _Library program._ A program that is part of a collection of programs and is written and documented according to a standard format. 

- _LIFO (last-in,first-out) memory._ A memory that is organized according to the order in which elements are entered and from which elements can be retrieved only in the order opposite of that in which they were entered. _See also_ Stack. 

- _Linearization._ The mathematical approximation of a function by a straight line between two points at which its values are known. 

- _Linked list._ A list in which each item contains a pointer (or _link)_ to the next item. Also called a _chain_ or _chained list._

---

<!-- page:489 -->
**476** Z80 ASSEMBLY LAI\JGUAGE SUBROUTI\JES 

_List._ An ordered set of items. 

- _Logical device._ The input or output device to which a program refers. The actual or physical device is determined by looking up the logical device in an _110_ device table -a table containing actual I _10_ addresses (or starting addresses for _110_ drivers) corresponding to the logical device numbers. 

- _Logical shift._ A shift operation that moves zeros in at either end as the original data are shifted. 

- _Logical sum._ A binary sum with no carries between bit positions. _See also_ Checksum, EXCLUSIVE OR function. 

- _Longitudinal parity. See_ Checksum. 

- _Longitudinal redundancy check_ (LRC). _See_ Checksum. 

- _Lookup table._ An array of data organized so that the answer to a problem may be determined merely by selecting the correct entry (without any calculations). 

- _Low-level language._ A computer language in which each statement is translated directly into a single machine language instruction. 

###### M 

- _Machine language._ The programming language that the computer can execute directly with no translation other than numeric conversions. 

- _Maintenance_ ( of programs). Updating and correcting computer programs that are in use. 

- _Majority logic._ A combinational logic function that is true when more than half the inputs are true. 

- _Mark._ The 1 state on a serial data communications line. 

- _Mask._ A bit pattern that isolates one or more bits from a group of bits. 

- _Maskable interrupt._ An interrupt that the system can disable. 

- _Memory capacity._ The total number of different memory addresses (usually specified in bytes) that can be attached to a particular computer. 

- _Memory-mapped 1/_ O. An addressing method for I _10_ ports that uses the same decoding system used by the memory section. The _110_ ports thus occupy memory addresses. 

- _Microcomputer._ A computer that has a microprocessor as its central processing unit.

---

<!-- page:490 -->
###### GLOSSARY 477 

- _Microprocessor._ A complete central processing unit for a computer constructed from one or a few integrated circuits. 

- _Mnemonic._ A memory jogger, a name that suggests the actual meaning or purpose of the object to which it refers. 

- _Modem_ (Modulator/demodulator). A device that adds or removes a carrier frequency, thereby allowing data to be transmitted on a high-frequency channel or received from such a channel. 

- _Modular programming._ A programming method whereby the overall program is divided into logically separate sections or _modules._ 

- _Module._ A part or section of a program. 

- _Monitor._ A program that allows the computer user to enter programs and data, run programs, examine the contents of the computer's memory and registers, and utilize the computer's peripherals. _See also_ Operating system . • 

- _Most significant bit._ The leftmost bit in a group of bits, that is, bit 7 of a byte or bit 15 of a 16-bit word. 

- _Multifunction device._ A device that performs more than one function in a computer system; the term commonly refers to devices containing memory, input/ output ports, timers, and so forth. 

- _Multitasking._ Executing many tasks during a single period of time, usually by working on each one for a specified part of the period and suspending tasks that must wait for input, output, the completion of other tasks, or external events. 

- _Murphy's Law._ The famous maxim that "whatever can go wrong, will." 

###### N 

- _Negate._ Find the two's complement (negative) of a number. 

- _Negative edge_ (of a binary pulse). A I-to-O transition. 

- _Negative flag. See_ Sign flag. 

- _Negative logic._ Circuitry in which a logic zero is the active or ON state. 

- _Nesting._ Constructing programs in a hierarchical manner with one level contained within another. The nesting level is the number of transfers of control required to reach a particular part of a program without ever returning to a higher level. 

- _Nibble._ A unit of four bits. A byte (eight bits) may be described as consisting ofa high nibble (four most significant bits) and a low nibble (four least significant bits).

---

<!-- page:491 -->
**478** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- _Nine_ ~ _complement._ The result of subtracting a decimal number from a number having nines in all digit positions. 

- _Non-maskable interrupt._ An interrupt that cannot be disabled within the CPU. 

_Non-volatile memory._ A memory that retains its contents when power is removed. 

- _Nop_ (or _no operation)._ An instruction that does nothing except increment the program counter. 

- _Normalization_ (of numbers). Adjusting a number into a regular or standard format. A typical example is the scaling of a binary fraction to make its most significant bit 1. 

###### o 

- _Object code_ (or _object program)._ The program that is the output of a translator program, such as an assembler-usually a machine language program reaay for execution. 

- _Odd parity._ A I-bit error-detecting code that makes the total number of 1 bits in a unit of data (including the parity bit) odd. 

- _One_ ~ _complement._ A bit-by-bit logical complement of a number, obtained by replacing each 0 bit with a 1 and each 1 bit with a o. 

- _One-shot._ A device that produces a pulse output of known duration in response to a pulse input. A timer operates in a _one-shot mode_ when it indicates the end of a single interval of known duration. 

- _Open_ (a file). Make a file ready for use. The user generally must open a file before working with it. 

- _Operating system_ (OS). A computer program that controls the overall operations of a computer and performs such functions as assigning places in memory to programs and data, scheduling the execution of programs, processing interrupts, and controlling the overall input/ output system. Also known as a _monitor, executive,_ or _master-control program,_ although the term _monitor_ is usually reserved for a simple operating system with limited functions. 

- _Operation code (op code)._ The part of an instruction that specifies the operation to beperformed. 

_OS. See_ Operating system. 

- _Overflow_ (of a stack). Exceeding the amount of memory allocated to a stack. 

- _Overflow,_ two~ _complement. See_ Two's complement overflow.

---

<!-- page:492 -->
GLOSSARY **479** 

###### p 

- _Packed decimal._ A binary-coded decimal format in which each byte contains two decimal digits. 

- _Page._ A subdivision of the memory. In byte-oriented computers, a page is generally a 256-byte section of memory in which all addresses have the same eight most significant bits (or _page number)._ For example, page C6 would consist of memory addresses C600 through C6FF. 

- _Paged address._ The identifier that characterizes a particular memory address on a known page. In byte-oriented computers, this is usually the eight least significant bits of a memory address. 

- _Page number._ The identifier that characterizes a particular page of memory. In byte-oriented computers, this is usually the eight most significant bits of a memory address. 

- _Parallel interface._ An interface between a CPU and input or output devices that handle data in parallel (more than one bit at a time). The PIa is a parallel interface in the Z80 family. 

- _Parameter._ An item that must be provided to a subroutine or program for it to be executed. 

- _Parity._ A I-bit error-detecting code that makes the total number of I bits in a unit of data, including the parity bit, odd (odd parity) or even (even parity). Also called _vertical parity_ or _vertical redundancy check_ (VRC). 

- _Passing parameters._ Making the required parameters available to a subroutine. 

- _Peripheral ready._ A signal that is active when a peripheral can accept more data. 

- _Physical device._ An actual input or output device, as opposed to a logical device. 

- PIO(Parallel Input( Output Device}. A parallel interface chip in the Z80 family. A PIa contains two 8-bit I( a ports, four control lines, and other circuitry. 

- _Pointer._ A storage place that contains the address of a data item rather than the item itself. A pointer tells where the item is located. 

- _Polling._ Determining which I( a devices are ready by examining the status of one device at a time. 

- _Polling interrupt system._ An interrupt system in which a program determines the source of a particular interrupt by examining the status of potential sources one at a time. 

- _Pop._ Remove an operand from a stack.

---

<!-- page:493 -->
**480** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

_Port._ The basic addressable unit of the computer's input/ output section. 

_Positive edge_ (of a binary pulse). A O-to-l transition. 

- _Postdecrementing._ Decrementing an address register after using it. 

- _Postincrementing._ Incrementing an address register after using it. 

- _Postindexing._ An addressing mode in which the effective address is determined by first obtaining the base address indirectly and then indexing from that base address. The "post" refers to the fact that the indexing is performed after the indirection. 

- _Power fail interrupt._ An interrupt that informs the CPU of an impending loss of power. 

- _Predecrementing._ Decrementing an address register before using it. 

- _Preincrementing._ Incrementing an address register before using it. 

- _Preindexing._ An addressing mode in which the effective address is determined by indexing from the base address and then using the indexed address indirectly. The "pre" refers to the fact that the indexing is performed before the indirection. Of course, the array starting at the given base address must consist of addresses that can be used indirectly. 

- _Priority interrupt system._ An interrupt system in which some interrupts have precedence over others; that is, they will be serviced first or can interrupt the others' service routines. 

- _Program counter (PC register)._ A register that contains the address of the next instruction to be fetched from memory. 

- _Programmable I/O device._ An I/O device that can have its mode of operation determined by loading registers under program control. 

- _Programmable peripheral chip_ (or _programmable peripheral interface)._ A chip that. can operate in a variety of modes; its current operating mode is determined by loading control registers under program control. 

- _Programmable timer._ A device that can handle a variety of timing tasks, including the generation of delays, under program control. The CTC is a programmable timer in the Z80 family. 

- _Programmed input/output._ Input or output performed under program control without using interrupts or other special hardware techniques. 

- _Program relative addressing._ A form of relative addressing in which the base address is the program counter. Use of this form of addressing makes it easy to move programs from one place in memory to another. 

_Protocol. See_ Data-link control.

---

<!-- page:494 -->
GLOSSARY **481** 

_Pseudo-operation_ (or _pseudo-op_ or _pseudo-instruction)._ An assembly language operation code that directs the assembler to perform some action but does not result in the generation of a machine language instruction. 

_Pull._ Remove an operand from a stack; same as _pop._ 

_Push._ Store an operand in a stack. 

###### Q 

- _Queue._ A set of tasks, storage addresses, or other items that are used in a first-in, first-out manner; that is, the first item entered into the queue is the first to be used or removed. 

- _Queue header._ A set of storage locations describing the current location and status of a queue. 

###### R 

_RAM. See_ Random-access memory. 

- _Random-access (read/write) memory_ (RAM). A memory that can be both read and altered (written) in normal operation. 

- _Read-only memory_ (ROM). A memory that can be read but not altered in normal operation. 

- _Ready for data._ A signal that is active when the receiver can accept more data. 

_Real-time._ In synchronization with the actual occurrence of events. 

_Real-time clock._ A device that interrupts a CPU at regular time intervals. 

- _Real-time operating system._ An operating system that can act as a supervisor for programs that have real-time requirements. May also be referred to as a _real-time executive_ or _real-time monitor._ 

- _Reentrant._ A program or routine that can be executed concurrently while the same routine is being interrupted or otherwise held in abeyance. 

- _Refresh._ Rewriting data into a memory before its contents are lost. Dynamic RAM must be refreshed periodically (typically every few milliseconds) or it will lose its contents spontaneously. 

_Register._ A storage location inside the CPU. 

- _Register pair._ In Z80 terminology, two 8-bit registers that can be referenced as a 16-bit unit.

---

<!-- page:495 -->
**482** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- _Relative addressing._ An addressing mode in which the address specified in the instruction is the offset from a base address. 

- _Relative offset._ The difference between the actual address to be used in an instruction and the current value of the program counter. 

- _Relocatable._ Can be placed anywhere in memory without changes; that is, a program that can occupy any set of consecutive memory addresses. 

- _Return_ (from a subroutine). Transfer control back to the program that originally called the subroutine and resume its execution. 

- _ROM. See_ Read-only memory. 

- _Rotate._ A shift operation that treats the data as if they were arranged in a circle; that is, as if the most significant and least significant bits were connected either directly or through a Carry bit. 

- _Row major order._ Storing elements of a multidimensional array in memory by changing the indexes starting with the rightmost first. For example, if a typical element is A(I,J,K) and the elements begin with A(O,O,O), the order is A(O,O,O), A(O,O, l), ... ,A(O, I ,0), A(O, 1,1 ), .... The opposite technique (changing the leftmost index first) is called _column major order._ 

- _RS-232_ (or _EIA RS-232)._ A standard interface for the transmission of digital data, sponsored by the Electronic Industries Association of Washington, D.C. It has been partially superseded by RS-449. 

s 

- _Scheduler._ A program that determines when other programs should be started and terminated. 

- _Scratch pad._ An area of memory that is generally easy and quick to use for storing variable data or intermediate results. 

- _SDLC._ (Synchronous Data Link Control). The successor protocol to BSC for IBM computers and terminals. 

_Semaphore. See_ Flag. 

_Serial._ One bit at a time. 

- _Serial interface._ An interface between a CPU and input or output devices that handle data serially. The SIO is a popular serial interface chip in the Z80 family. _See also_ UART. 

- _Set point._ The value of a variable that a controller is expected to maintain.

---

<!-- page:496 -->
GLOSSARY **483** 

- _Shift instruction._ An instruction that moves all the bits of the data by a certain number of bit positions, just as in a shift register. 

- _Signed number._ A number in which one or more bits represent whether the number is positive or negative. A common format is for the most significant bit to represent the sign (0 = positive, 1 = negative). 

- _Sign extension._ The process of copying the sign (most significant) bit to the right as in an arithmetic shift. Sign extension preserves the sign when two's complement numbers are being divided or normalized. 

- _SignJlag._ A flag that contains the most significant bit of the result of the previous operation. It is sometimes called a _negative Jlag,_ since a value of 1 indicates a negative signed number. 

- _Signfunction._ A function that is 0 if its parameter is positive and 1 if its parameter is negative. 

- _SID_ (Serial Input/ Output Device). A serial interface chip in the Z80 family. An SIO can be used as an asynchronous or synchronous serial interface (i.e., as a UART or USRT) or as a data-link controller. 

- _Size_ (of an array dimension). The distance in memory between elements that are ordered consecutively in a particular dimension; the number of bytes between the starting address of an element and the starting address of the element with an index one larger in a particular dimension but the same in all other dimensions. 

- _Software delay._ A program that has no function other than to waste time. 

- _Software interrupt. See_ Trap. 

- _Software stack._ A stack that is managed by means of specific instructions, as opposed to a hardware stack which the computer manages automatically. 

- _Source code_ (or _source program)._ A computer program written in assembly language or in a high-level language. 

- _Space._ The zero state on a serial data communications line. 

- _Stack._ A section of memory that can be accessed only in a last-in, first-out manner. That is, data can be added to or removed from the stack only through its top; new data are placed above the old data and the removal of a data item makes the item below it the new top. 

- _Stack pointer._ A register that contains the address of the top of a stack. 

- _Standard_ (or 8,4,2, 1) _BCD._ A BCD representation in which the bit positions have the same weight as in ordinary binary numbers.

---

<!-- page:497 -->
- **484** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

- _Standard teletypewriter._ A teletypewriter that operates asynchronously at a rate of ten characters per second. 

- _Start bit._ A I-bit signal that indicates the start of data transmission by an asynchronous device. 

- _Static allocation_ (of memory). Assignment of fixed storage areas for data and programs; an alternative is _dynamic allocation,_ in which storage areas are assigned when they are needed. 

- _Status register._ A register whose contents indicate the current state or operating mode of a device. 

- _Status signal._ A signal that describes the current state of a transfer or the operating mode of a device. 

- _Stop bit._ A I-bit signal that indicates the end of data transmission by an asynchronous device. 

- _String._ An array (set of data) consisting of characters. 

- _String functions._ Procedures that allow the programmer to operate on data consisting of characters rather than numbers. Typical functions are insertion, deletion, concatenation, search, and replacement. 

- _Strobe._ A signal that identifies or describes another set of signals and can be used to control a buffer, latch, or register. 

- _Subroutine._ A subprogram that can be executed (called) from more than one place in a main program. 

- _Subroutine call._ The process whereby a computer transfers control from its current program to a subroutine while retaining the information required to resume the current program. 

- _Subroutine linkage._ The mechanism whereby a computer retains the information required to resume its current program after it completes the execution of a subroutine. 

- _Suspend_ (a task). Halt execution and preserve the status of a task until some future time. 

- _Synchronization_ (or _sync) character._ A character that is used only to syncllf"on~ethe transmitter and the receiver. 

- _Synchronous._ Operating according to an overall timing source or clock, that is, at regular intervals.

---

<!-- page:498 -->
GLOSSARY **485** 

- _Systems software._ Programs that perform administrative functions or aid in the development of other programs but do not actually perform any of the computer's workload. 

###### T 

- _Tail_ (of a queue). The location of the oldest item in the queue, that is, the earliest entry. 

- _Task._ A self-contained program that can serve as part of an overall system under the control of a supervisor. 

- _Task status._ The set of parameters that specifies the current state of a task. A task can be suspended and resumed as long as its status is saved and restored. 

- _Teletypewriter._ A device containing a keyboard and a serial printer that is often used in communications and with computers. Also referred to as a Teletype (a registered trademark of Teletype Corporation of Skokie, Illinois) or TTY. 

- _Ten s complement._ The result of subtracting a decimal number from zero (ignoring the minus sign); the nine's complement plus one. 

- _Terminator._ A data item that has no function other than to signify the end of an array. 

- _Threaded code._ A program consisting of subroutines, each of which automatically transfers control to the next one upon its completion. 

- _Timeout._ A period during which no activity is allowed to proceed; an inactive period. 

- _Top of the stack._ The address containing the item most recently entered into the stack. 

- _Trace._ A debugging aid that provides information about a program while the program is being executed. The trace usually prints all or some of the intermediate results. 

- _Trailing edge_ (of a binary pulse). The edge that marks the end of a pulse. 

- _Translate instruction._ An instruction that converts its operand into the corresponding entry in a table. 

- _Transparent routine._ A routine that operates without interfering with the operations of other routines. 

- _Trap_ (or _software interrupt)._ An instruction that forces a jump to a specific (CPVdependent) address, often used to produce breakpoints or to indicate hardware or software errors. 

- _True borrow. See_ Borrow.

---

<!-- page:499 -->
**486** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

_True comparison._ A comparison that finds the two operands to be equal. 

- _Two's complement._ A binary number that, when added to the original number in a binary adder, produces a zero result. The two's complement of a number may be obtained by subtracting the number from zero or by adding I to the one's complement. 

- _Two_ ~ _complement overflow._ A situation in which a signed arithmetic operation produces a result that cannot be represented correctly; that is, the magnitude overflows into the sign bit. 

###### u 

- _UART(Universal_ Asynchronous Receiver/Transmitter). An LSI device that acts as an interface between systems that handle data in parallel and devices that handle data in asynchronous serial form. 

- _Underflow_ (of a stack). Attempting to remove more data from a stack than has been entered into it. 

- _Unsigned number._ A number in which all the bits are used to represent magnitude. 

- _USART_ (Universal Synchronous/ Asynchronous Receiver/Transmitter). An LSI device (such as the SIO) that can serve as either a UART or a USRT. 

- _USRT_ (Universal Synchronous Receiver/Transmitter). An LSI device that acts as an interface between systems that handle data in parallel and devices that handle data in synchronous serial form. 

- _Utility._ A general-purpose program, usually supplied by the computer manufacturer or part of an operating system, that executes a standard or common operation such as sorting, converting data from one format to another, or copying a file. 

###### v 

- _Valid data._ A signal that is active when new data are available to the receiver. 

- _Vectored interrupt._ An interrupt that produces an identification code (or _vector)_ that the CPU can use to transfer control to the appropriate service routine. The process whereby control is transferred to the service routine is called _vectoring._ 

- _Volatile memory._ A memory that loses its contents when power is removed. 

###### w 

- _Walking bit test._ A procedure whereby a single I bit is moved through each bit position in an area of memory and a check is made as to whether it can be read back correctly.

---

<!-- page:500 -->
GLOSSARY **487** 

- _Word._ The basic grouping of bits that a computer can process at one time. When dealing with microprocessors, the term often refers to a 16-bit unit of data. 

- _Word boundary._ A boundary between 16-bit storage units containing two bytes of information. If information is being stored in word-length units, only pairs of bytes conforming to (aligned with) word boundaries contain valid information. Misaligned pairs of bytes contain one byte from one word and one byte from another. 

- _Word-length._ A length of 16 bits per item. 

- _Wraparound._ Organization in a circular manner as if the ends were connected. A storage area exhibits wraparound if operations on it act as if the boundary locations were contiguous. 

- _Write-only register._ A register that the CPU can change but cannot read. If a program must determine the contents of such a register, it must save a copy of the data placed there. 

###### z 

- _Zero flag._ A flag that is 1 if the last operation produced a result of zero and 0 if it did not. 

- _Zoned decimal._ A binary-coded decimal format in which each byte contains a single decimal digit.

---

<!-- page:501 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:502 -->
#### Index
A 

A register. _See_ Accumulator Abbreviations, recognition of, 289, 297, 298 Absolute branches, 3-4 Absolute value, 82-83, 84-85, 186, 222-23 Accumulator (register A), 5, 6, 7, 8, 9 clearing, 15 decimal operations, 73, 74, 124 decision sequences, 31 functions, 5, 6, 7 instructions, 7 special features, 2, 8 testing, 92 Accumulator rotates, 3, 20, 23 ADC, 42, 73-74 decimal version, 73 result, 42 rotate (ADC A,A), 91 ADC, 42, 73-74 logical shifts (A, HL, xy), 23, 35, 89 Addition BCD, 72, 73, 248-50 binary, 16,41-42,72-74,228-30 decimal, 72, 73, 248-50 8-bit, 16, 72, 73 multiple-precision, 41-42, 228-30 248-50 16-bit, 72-73, 74 ' Addition instructions with Carry, 42, 73-74 without Carry, 16, 72-73 Address addition, 3, 4, 33, 34 Address arrays, 35, 39 Address format in memory (upside-down) 5 11 Addressing modes, 10, 13 ' , arithmetic and logical instructions 2 autoindexing, 129-34 ' default (immediate), 17, 149 direct, 10-11, 13,94,95,96,97 immediate, 11, 95 indexed, 3, 12, 14, 103, 127-29 !ndirect, 2, 3, 11-12, 13,94-95,96-97, 126-27 Jump and call instructions, 148 postindexed, 136-37 preindexed, 134-36 register, 2 register indirect, 2 Add/ subtract (N) flag, ix, 74 Adjust instructions, 124 AF register pair, 12 Aligning bit fields, 272 Alternate (primed) registers, 4, 96, 97 

AND,85-86 clearing bits, 18, 19, 85 masking, 268, 271 testing bits, 18, 19 Apostrophe indicating ASCII character x Arithmetic ' BCD, 72-78, 248-66 binary, 16-18,72-80,217-47 decimal, 72-78, 248-66 8-bit, 16-18,72-80 mUltiple-precision, 41-42, 228-66 16-bit, 73-80, 217-27 Arithmetic expressions, evaluation of, 132 Arithmetic instructions, 72-84 addressing modes, 2 8-bit, 445, 446 mUltiple operands, 16 16-bit, 143,447 Arithmetic shift, 80, 89, 273-75 Arrays, 33-38, 128-37, 319-55 addresses, 39, 129-30, 131,352-55 initialization, 195-97 manipulation, 33-38 ASCII, 150, 463 assembler notations, x control characters, 357 conversions, 172-94 table, 463 ASCII to EBCDIC conversion, 189-91 Assembler defaults, x, 149, 155, 455 error recognition, 155-56 format, x, 455 pseudo-operations, x, 455 summary, 455 Autoindexing, 129-34 Autopostdecrementing, 133-34 Autopostincrementing, 130-31 Autopredecrementing, 131-32 Autopreincrementing, 129-30 Auxiliary carry (Ad flag, ix. _See also_ Half-carry 

B 

B (indicating binary number), x B register, special features of, 5, 6, 9, 30, 32, 54 Backspace, destructive, 362-63 Base a~dress of an array or table, 33-35, 38-39 BC regIster pair, 5, 9, 12, 36 BCD (decimal) arithmetic, 72-78, 248-66 BCD representation, 150 BCD to binary conversion, 170-71 

**489**

---

<!-- page:503 -->
**490** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

BOOS calls (in CP _1M),_ 359-63, 366-67, 379-84 table, 357 Bidirectional mode of PIO, 62 Bidirectional ports, 61-62, 63-64, 158 Binary search, 331-35 Binary to BCD conversion, 167-69 BIT, 18, 19, 93-94, 341 Bit field extraction, 267-69 Bit field insertion, 270-72 Bit manipulation, 18-20,85-87,88,93-94, 101, 102,267-72 instructions, 449 Block compare, 35-38, 288-91,444 flags, 37 registers, 36, 37 Block inputl output instructions, 54-55, 452 initialization, 385, 387 limitations, 54 registers, 54 Block move, 35-38, 99, 198-200 Block search, 444. _See also_ Block compare Boolean algebra, 18-20 Borrow, 27, 76 Branch instructions, 24-31, 102-18, 450 absolute branches, 3-4 conditional branches, 104-18 decision sequences, 31 relative branches, 3-4, 32 signed branches, 112-13 unconditional branches, 102-04 unsigned branches, 113-18 Buffered interrupts, 413-24 Byte shift, 181 C C register, special use of, 6, 9, 54 Calendar, 425-32 Call instructions, 118-20,451 Carry (C) flag, 453 adding to accumulator, 72 arithmetic applications, 41-42 borrow, 142 branches, 27-28 clearing, 101 comparison instructions, 27-28, 142, 144 decimal arithmetic, 72, 74 decrement instructions (no effect), 4 extending across accumulator, 84 increment instructions (no effect), 4 instructions affecting, 3, 453 inverted borrow, 76, 142 logical instructions, 3 mUltiple-precision arithmetic, 41-42 position in F register, ix, 434 SBC,42 

Carry (C) flag _(continued)_ shifts, 3, 20 subtracting from accumulator, 76 subtraction, 42, 76 Case statements, 39 Character manipulation, 39-40. _See also_ String manipUlation Checksum, 87. _See also_ Parity Circular shift (rotation), 20-22, 91-92, 282-87 Cleaning the stack, 49-51 Clear instructions, 100-01 Clearing accumulator, 100 Clearing an array, 196-97, 258, 262 Clearing bits, 18, 19, 85, 101 Clearing flags, 86 Clearing memory, 258, 262 Clearing peripheral status, 61-62, 157, 158, 159, 389,399 Clock interrupt, 425-32 Code conversion, 40-41, 167-94 Colon (delimiter after label), x Command register. _See_ Control register Commands, execution of, 134 Comment, x Common programming errors, 139-59 interrupt service routines, 158-59 _110_ drivers, 156-58 Communications between main program and interrupt service routines, 159, 394-95, 413-14 Communications reference, 369 Compacting a string, 311 Comparison instructions, 81-82 bit-by-bit (logical EXCLUSIVE OR), 81 Carry flag, 27, 144 decimal, 266 multiple-precision, 245-47 operation, 26 16-bit, 81-82, 225-27 string, 288-91 Zero flag, 26 Complementing (inverting) bits, 18, 19, 20, 88 Complementing the accumulator, 87-88 Complement (logical NOn instructions, 87-89 Concatenation of strings, 292-96 Condition code. _See_ Flags; Status register Conditional call instructions, 120 Conditional jump instructions, 104-18 execution time (variable), 450 Conditional return instructions, 120 Control characters (ASCII), 357 deletion, 362-63 printing, 360 Control register, 59-64, 157-58 Control signal, 57-58

---

<!-- page:504 -->
###### INDEX **491** 

Copying a substring, 302-07 Conventions, 5 CP, 26-29, 142, 144 CPD,36 CPDR,36 CPI, 36, 40, 350 CPIR, 36, 37, 40, 153 CP / M operating system, 356-67, 379-84 BDOS functions, 357 buffer format, 367, 382 string terminator, 359, 363 CRC (cyclic redundancy check), 368-72 CTC (clock/timer circuit), 388, 427-28 

Direct addressing, 10-11, 13 arithmetic and logical instructions, lack of, 2 parentheses around addresses, x, 149, 155 Direction of stack growth, 46 Disassembly of numerical operation codes, 439-41 Division, 80 by 2, 80, 333 by 4, 80 by 10, 168 by 100, 168 decimal, 260-65 mUltiple-precision binary, 239-44 remainder, sign of, 221 simple cases, 43, 80 16-bit, 220-24 DJNZ, 30, 32 Documentation of programs, 60 of programs, 60 programs, 60 Double operands in arithmetic instructions, 16 Doubling an index, 35, 39 an index, 35, 39 index, 35, 39 Drivers (I/O routines), 57, (I/O routines), 57, routines), 57, 57, 373-74 Dynamic allocation of memory, 49, 66, of memory, 49, 66, memory, 49, 66, 125-26 

D 

DAA,151 Documentation of programs, 60 of programs, 60 programs, 60 Data direction (I/O control) register, 60 Double operands in arithmetic instructions, 16 Data structures, 44-46, 148-49,414 Doubling an index, 35, 39 an index, 35, 39 index, 35, 39 Data transfer instructions, 94-102, 142 Drivers (I/O routines), 57, (I/O routines), 57, routines), 57, 57, 373-74 DB pseudo-operation, x Dynamic allocation of memory, 49, 66, of memory, 49, 66, memory, 49, 66, 125-26 DE register pair, special features of, 2, 5, 6, 9 Debugging, 139-59 E interrupt service routines, 158-59 I/O drivers, 156-58 EBCDIC to ASCII conversion, 192-94 DEC, 4, 32 EI, 65,124 differences between 8- and 16-bit versions, 4 position in return sequence, 121 flags, 4 8080 additions, 4, 22, 29, 74, 124 Decimal (BCD) arithmetic, 151,248-66 incompatibility (Parity flag), 29 addition, 248-50 Enabling and disabling interrupts, 124-25 binary conversions, 167-71 accepting an interrupt, 64 comparison, 266 DI,I24 decrement by 1,78, 124 EI,65,124 division, 260-65 interrupt status, saving and restoring, 124-25 8-bit, 72-78 interrupt status, testing, 105, 107, 124-25 increment by I, 77, 124 unserviced output interrupt, 405 multibyte, 248-66 when required, 158-59 multiplication, 254-59 END pseudo-operation, x subtraction, 231-33 Endless loop (wait) instruction, 123 validity check, 124 EQU pseudo-operation, x Decimal default in assembler, 149, 150 Equal values, comparison of, 26-27, 142 Decision sequences, 31 Error-correcting codes. _See_ CRC Decrement instructions, 77-78 Error-detecting codes. _See_ Parity , decimal, 78, 124 Error handling, 162-63 setting Carry, 78 Errors in programs, 139-59 Defaults in assembler, x, 149, 155, 455 Even parity (parity / overflow) flag, 29 DEFB pseudo-operation, x, 48 EX, 64, 96, 97, 99, 121,444 DEFS pseudo-operation, x EXDE,HL,IO DEFW pseudo-operation, x, 48 EX (SP), 12, 67, 119, 121 Delay program, 391-93 Exchange instructions, 99-100 Deletion of a substring, 308-12 Exchanging elements, 34 Device numbers, 56-57, 373-84 Exchanging pointers, 100 Digit (4-bit) shift, 90, 152-53,256,257, 264 EXCLUSIVE OR function, 18, 19 Digit swap, 90 EXCLUSIVE OR instructions, 87

---

<!-- page:505 -->
**492** ZSO ASSEMBLY LANGUAGE SUBROUTINES 

Execution time, reducing, 67-68 Execution times for instructions, 442-52 Extend instructions, 84 EXX,64 

F 

F (flag) register, ix, 86-87, 95, 97, 434 FIFO buffer (queue), 45-46, 414 Fill memory, 99, 195-97 Flag register, ix, 86-87, 95, 97, 434 Flags, 434, 453 instructions, effects of, 3, 453 loading, 95 organization in flag register, ix, 434 storing, 97 summary, 453 use, 31 Format errors, 149-51 Format for storing 16-bit addresses, 5, 11 

H 

H (half-carry) flag, 434 H (indicating hexadecimal number), x, 150 Handshake, 61-62 Head of a queue, 45, 414 Hexadecimal ASCII to bihary conversion, 175-77 Hexadecimal to ASCII conversion, 172-74 Hexadecimal numbers, zero in front, 149 HL register pair, special features, 2, 8-9 use, 3, 5 

IFFI (interrupt flip-flop 1),435 IFF2 (interrupt flip-flop 2), 105, 107, 123, 124-25, 435 Immediate addressing, 11, 17 assembler notation, 17, 148 default, 17, 148 use of, 11 Implicit effects of instructions, 152-53 INC, 3,4 differences between 8- and 16-bit versions, 4 flags, 3,4 Increment instructions, 76-77 decimal, 77, 124 setting Carry, 76 IND,54 Indexed addressing, 33-35, 38-39, 127-29 data structures, 5, 377-78, 384 generalized form, 3 limitations, 3 loading, 12 parameter retrieval, 47-48 storing, 14 Indexed call, 119-20, 352-55 leaving register pairs unchanged, 353-54 

Indexed jump, 39, 103, 119 Indexing of arrays, 33-35, 201-16 byte arrays, 42-43, 201-04 multidimensional arrays, 209-16 two-dimensional byte array, 42-43, 201-04 two-dimensional word array, 205-08 word arrays, 205-08 Index registers, 3 backup to HL, 9 features, 9 instructions, 6 secondary status, 4 uses, 5 Indirect addressing, 3, 11-12, 13, 126-27 indexed addressing with zero offset, 12 jump instructions, 102-03 multilevel versions, 127 subroutine calls, 119-20 Indirect call, 119-20, 352-55 Indirect jump, 102-03 INDR,54 INI, 54, 55 INIR, 54, 55 Initialization arrays, 195-97 CTC,388 indirect addresses, 15 interrupt service routines, 64-66 interrupt vectors, 398,408,418 I/O devices, 63-64, 385-90 PIO, 63-64, 390,410-11 RAM, 15-16, 195-97 SIO, 388-89, 400-02, 421-22 Initialization errors, 154 Input/ Output (I/O) block I/O instructions, 54-55 control block (lOCB), 373-84 device-independent, 56-57 device table, 56-57, 373-84 differences between input and output, 157, 395 errors, 156-58 indirect addressing, 51-52, 58 initialization, 63-64, 385-90 instructions, 51-55, 452 interrupt-driven, 64-66, 394-424 logical devices, 56-57 output, generalized, 365-67 peripheral chips, 58 physical devices, 56-57 read-only ports, 53, 158 status and control, 57-58 terminal handler, 356-64 write-only ports, 53-54, 57-58, 62, 65-66, 157 Inserting a character, 181 Insertion into a string, 313-18 Instruction execution times, 442-52

---

<!-- page:506 -->
###### INDEX **493** 

Instruction set, 433-55 alphabetical list, 436-39 asymmetry, 5 numerical list, 439-41 Interrupt enable flip-flops (IFFI and IFF2),4, 105, 107, 123, 124-25,435 Interrupt latency, 65 Interrupt response, 64, 435 Interrupts. _See also_ Enabling and disabling interrupts buffered, 413-24 elapsed time, 425-32 handshake, 394-424 initialization, 158, 398, 408, 418, 427-28 instructions, 446 latency, 65 modes, 64, 158, 398, 435 order in stack, 65 PIO, 60, 404-12, 459, 460, 461 programming guidelines, 64-66, 158-59 real-time clock, 425-32 reenabling, 64, 123, 159,410 response, 64, 435 service routines, 394-432 structure, 435 Interrupt service routines, 394-432 CTC, 425-32 errors, 158-59 examples, 394-432 main program, communicating with, 159, 394-95,413-14 PIO, 404-12 programming guidelines, 64-66, 158-59 real-time clock, 425-32 SID, 394-403, 413-24 terminating instructions, 66 Interrupt status, 5, 105, 107, 124-25 Interrupt vector register, 95, 97, 398, 435 Inverted borrow in subtraction, 75, 76, 142 Inverting bits, 18-20, 88 Inverting decision logic, 140, 142 I/O control block (IOCB), 373-84 example, 381 format, 374 I/O device table, 56-57, 373-84 I/O instructions, 452 

###### J 

JP,24-31 addressing terminology, 148 block move or block compare, 37 overflow branches, 28-30, 112-13 JR, 25-29, 68 comparison with absolute branches, 3-4 flag limitations, 3-4 Jump and link, 103-04 

Jump instructions, 450 Jump table, 39, 103, 119, 149, 352-55 L 

LO, 10-12, 13, 14-16 8080 instruction set, additions. 38 order of operands, 10, 141 LOO, 36, 37 LOOR, 36, 37,181,200,318 LDI, 36, 37 LDIR, 36, 37, 99, 196, 200. 295, 306, 311, 318 Limit checking, 27-30 Linked list, 45-46, 373, 374, 377-79 List processing, 45-46, 377-79 Load instructions, 10-16,94-96 8-bit,442 flags, 3, 142 order of operands, 10, 141 16-bit,443 Logical I/O devices, 56-57, 373-84 Logical instructions, 85-94, 445 addressing modes, 2 Carry, clearing of, 3, 143 limitations, 2 Logical shift, 20, 22, 23, 89-90, 276-81 Logical sum, 87. _See also_ Parity Long instructions, 4 Lookup tables, 38-39, 41, 68, 69, 125, 189-94 Loops, 30, 32-33 reorganizing to save time, 67 Lower-case ASCII letters, 187-88 

M 

Masking bits, 18, 268, 271 Maximum, 325-27 Median (of 3 elements), 342-44 Memory fill, 99, 195-97 Memory-mapped I/O, 51-53 Memory test, 347-51 Memory usage, reduction of, 68-69 Millisecond delay program, 391-93 Minimum, 328-30 Missing addressing modes, 126-37 Missing instructions, 3, 71-126 Move instructions, 97-99 Move left (bottom-up), 198, 199-200 Move mUltiple, 99 Move right (top-down), 198, 199-200 Multi bit shifts, 23, 273-87 Multibyte entries in arrays or tables, 34-35, 38-39, 125, 205-16 Multidimensional arrays, 209-16 Multilevel indirect addressing, 127 Multiple names for registers, 2 Multiple-precision arithmetic, 41-42, 228-66 Multiple-precision shifts, 273-87

---

<!-- page:507 -->
**494** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

Multiple-precision shifts _(continued)_ arithmetic right, 273-75 digit (4-bit) left, 264 logical left, 276-78 logical right, 279-81 rotate left, 285-87 rotate right, 282-84 Multiplexing displays, 62 Multiplication, 42-43, 78-79 by a small integer, 42-43 by 10, 171, 185 by 2,35 decimal, 254-59 multiple-precision, 234-38, 254-59 16-bit,217-19 Multiway branches (jump table), 39, 103, 119,352-55 

N 

N (add _I_ subtract) flag, 74,434 Negative, calculation of, 82-83, 222-23 Nega\ive logic, 89, 157 Nested loops, 32-33 New line string, 356, 361-62 Nibble (4 bits), 171, 173 Nine's complement, 83 Non-maskable interrupt, 65, 66, 123 NOP, filling with, 195 Normalization, 90-91 Normalizing array bounds, 215-16 NOT instructions, 87-89, 268 Numerical comparisons, 26-31 

o 

One-dimensional arrays, 33-38 One's complement, 87-89 Operation (op) codes alphabetical order, 436-39 numerical order, 439-41 OR, 18, 86-87, 268, 272 Ordering elements, 34 ORG pseudo-operation, x OTDR,54 OTIR, 54, 387 OUTD,54 OUTI, 54, 55, 153 Output interrupts, unserviced, 395, 405 Output line routine, 365-67 Overflow (P _I_ V) flag, 3, 28 branches (PE, PO), 28, 29, 112 Overflow of a stack, 46, 108, 109 Overflow, two's complement, 28-30, 112-13 Overlapping memory areas, 198-200 

###### p 

P _I_ V (parity _I_ overflow) flag, 434. _See also_ Parity _I_ overflow flag Parameters, passing, 46-51, 161 

Parentheses around addresses (indicating "contents of"), x, 149, 155 Parity _I_ overflow flag, 3, 35-36, 434 block moves and compares, 35-36, 37 interrupt enable flag, 4, 124-25 overflow indicator, 28, 112, 225, 227 reversed polarity in block move and compare, 37 Passing parameters, 46-51, 161 memory, 47-48 registers, 46-47 stack, 49-51 subroutine convention, 161 PC register. _See_ Program counter Physical _110_ device, 56-57 PIO (parallel input _I_ output device), 58-64,457-62 addressing, 59-60 control lines, 61-62 initialization, 63-64, 390, 410-11 interrupt-driven _1/0, 404-12_ operating modes, 61-62 reference, 457-62 registers, 59-60 Pointer exchanging, 99-100, 243, 265 loading, 96 Polling, 57-58 POP, 12 Pop instructions, 122-23 Position of a substring, 297-301 Postdecrement, 133-34 Postincrement, 12, 130-31 Postindexing, 136-37 Predecrement, 12, 131-32 Preincrement, 129-30 Preindexing, 134-36 Primed (alternate) registers, 4, 96, 97 Processor status (flag) register, 434 Program counter CALL, 118-20 RET, 120-21 Programmable I _10_ devices, 58 advantages, 58 CTC, 388, 427-28 initialization, 385-90 operating modes, 58 PIO, 58-64, 404-12, 457-62 SIO, 388-89, 394-403, 413-24 Programming model of microprocessor, 433 Pseudo-operations, x, 455 PUSH, 14, 141 Push instructions, 122 

###### Q 

Queue, 45-46, 414 Quicksort, 336-46 Quotation marks around ASCII string, x

---

<!-- page:508 -->
###### INDEX **495** 

R 

RAM,481 

filling, 99, 195-97 initialization, 15-16, 154 saving data, 13-14 testing, 347-51 Read-only memory, 48 Read-only ports, 53, 158 Ready flag (for use with interrupts), 394-95 Real-time clock, 425-32 Recursive program (quicksort), 336-46 Reenabling interrupts, 65, 124-25 Reentrancy, 47 Refresh (R) register, 95, 97 Register pairs, ix, 2, 433 instructions, 6, 8 loading, II Registers, 5-15 functions, 5 instructions, 6-8 length, ix names, 2 order in stack, 65 passing parameters, 46-47 primed, 4, 96, 97 programming model, 433 saving and restoring, 65, 121 secondary, 4 special features, 8-9 transfers, 10 Register transfers, 10 Relative branches, 3-4, 32 RES, 18, 19, 53-54 Reset CTC, 388 PIO, 61, 63 S10,389 Restart instructions, 64, 65, 451, 454 RETI,66 RETN,66 Return address, changing of, 120-21 Return instructions, 120-21 Return from interrupt instructions, 121 Return with skip instructions, 120-21 RL, 20, 53 RLC, 20 RLD,264 ROM (read-only memory), 48 Rotation (circular shift), 20-22, 24, 91-92, 282-87 Row major order (for storing arrays), 205, 209 RR, 20,80 RRC, 20 RRD, 152-53, 257 RST, 64, 65, 451, 454 

s 

Saving and restoring interrupt status, 5, 105, 107, 124-25 Saving and restoring registers, 12, 14, 64-66, 121 SBC A,A (extend Carry across A), 84 Searching, 35-38, 331-35 Secondary instructions, 4, 38 Secondary registers, 4 Semicolon indicating comment, x Serial input/ output, 394-403, 413-24 SET, 18-20, 53 Set instructions, 102 Set Origin (ORG) pseUdo-operation, x Setting bits to I, 18-20, 102 Setting directions initialization, 158 PIO (control mode), 60, 63-64, 459 Setting flags, 86-87 Shift instructions, 20-24, 89-92, 448 byte, 181 diagrams, 21-23 digit, 152-53 multibit, 23, 273-87 muItibyte, 273-87 32-bit left shift, 223 24-bit left shift, 180 Sign byte, 184-85 Sign extension, 20, 23-24, 273-75 Sign flag, 28-30, 142-43 Sign function, 84 Signed division, 220-24 Signed branches, 28-30, 112-13 Signed numbers, 28-30 Signs, comparison of, 29, 222 SIO (Serial Input/Output Device), 388-89, 394- 403, 413-24 16-bit address format, 5 16-bit operations, 217-27 absolute value, 83 addition, 72-73, 74 average, 333 comparison, 81-82, 225-27 counter, 32-33, 35 division, 220-24 flags, effect on, 3 indexing, 128 instructions, 443, 447 multiplication, 217-19 pop, 12 push,14 registers, ix shifts, 89-92 subtraction, 27, 74-76 test for zero, 93

---

<!-- page:509 -->
**496** Z80 ASSEMBLY LANGUAGE SUBROUTINES 

6800 microprocessor, differences from, 5 6809 microprocessor, differences from, 5 Skip instructions, 118, 120-21 SLA,20 Slow instructions, 4, 38 Software delay, 391-93 Software stack, 46 Sorting, 336-46 references, 338 SP register. _See_ Stack pointer Special cases, 162-63 Special features of processor, 2-5 SRA, 20, 23, 80 SRL, 20, 80 Stack, 12, 14, 49-51 cleaning, 49, 50 data transfers, 12, 14 diagrams, 50, 51 downward growth, 5, 12 overflow, 46 passing parameters, 49-51 pointer, 6, 7, 12, 49-51 POP, 12 PUSH, 14 saving registers, 65 software, 46 underflow, 46 Stack pointer automatic change when used, 12 comparison, 82 contents, 5, 12 decrementing, 12 definition, 12 dynamic allocation of memory, 49, 66, 125-26 features, 9 incrementing, 14 moving to HL, 49 transfers, 98 Stack transfers, 12, 14, 46 Status bit. _See_ Flags; Flag register Status signals, 57-58 Status values in I/O, 375 Store instructions, effect on flags (none), 3 String operations, 39-40, 288-318 abbreviations, recognition of, 289, 297, 298 compacting, 311 comparison, 288-91 concatenation, 292-96 copying a substring, 302-07 deletion, 308-12 insertion, 313-18 matching a substring, 300 position of substring, 297-301 search, 39-40 

Strobe, 61-62 SUB, single operand in, 16 Subroutine call, 49, 118-20 saving memory, 68-69 variable addresses, 118-20 Subroutine linkage, 49, 103-04, 161 Subscript, size of, 206, 209, 210 Subtraction, 74-76 BCD, 74-76, 231-33 binary, 74-76, 231-33 Carry flag, 27, 76 decimal, 74-76, 231-33 8-bit, 74-76 inverted borrow, 75, 76, 142 multiple-precision, 231-33 reverse, 75 16-bit, 27, 74-76 Subtraction instructions, 74-76 in reverse, 75 with borrow, 76 without borrow, 74-75 Summation, 33 binary, 33 8-bit, 33, 319-21 16-bit, 322-24 Systems programs, conflict with, 140 T Table, 38-39, 41, 68, 69, 125, 189-94 Table lookup, 38-39, 41, 125 Tail of a queue, 414 Ten's complement, 82-83 Terminal I/O, 356-67 Testing, 92-94 array, 241, 262 bits, 18, 19,25-26, 85 bytes, 92-93 multiple-precision number, 241, 262 16-bit number, 93 32-bit left shift, 223 Threaded code, 44 Threshold checking, 27-31 Timeout, 391-93 Timing for instructions, 442-52 Top of stack, 12 Transfer instructions, effect on flags, 3 Translate instructions, 125 Trivial cases, 162 True comparison, 35, 38 24-bit left shift, 180 Two-byte entries, 34-35, 38-39, 125 Two-dimensional arrays, 42-43, 201-08 Two's complement, 82-83 Two's complement overflow, 28-30, 112-13

---

<!-- page:510 -->
###### INDEX **497** 

###### u 

z 

Unconditional jump instructions, 102-04 Zero flag, 142 Underflow of stack, 46 block compares, 37 Upside-down addresses, 5, II block 1(0, 54 

branches, 142 

###### v 

comparisons, 26 

Validity check for BCD number, 124 

inversion in masking, 19,25 

load instructions, 3 

###### w 

masking, 19, 93 position in flag register, ix, 434 434 transfer instructions, 3 

Wait instructions, 123 position in flag register, ix, 434 434 Walking bit test, 347-49 transfer instructions, 3 Wraparound of buffer, 414 uses, 25-27, 31 Write-only ports, 53-54, 57-58, 62, 65-66, 157 Zero in front of hexadecimal numbers, 149

---

<!-- page:511 -->
###### Other Osbome/McGraw-HIII PubllcaHons
An Introduction to Microcomputers: Volume 0- The Beginner's Book, 3rd Edition An Introduction to Microcomputers: Volume 1-Basic Concepts, 2nd Edition Osborne 4 & 8-Bit Microprocessor Handbook Osborne l6-Bit Microprocessor Handbook 8089 I/O Processor Handbook CRT Controller Handbook 68000 Microprocessor Handbook 8080A/8085 Assembly Language Programming 6800 Assembly Language Programming Z80® Assembly Language Programming 6502 Assembly Language Programming Z8000® Assembly Language Programming 6809 Assembly Language Programming Running Wild - The Next Industrial Revolution The 8086 Book PET®/CBM'M and the IEEE 488 Bus (GP1B) PET® Personal Computer Guide CBM'" Professional Computer Guide Business System Buyer's Guide Osborne CP/M® User Guide, 2nd Edition Apple II® User's Guide Microprocessors for Measurement and Control Some Common BASIC Programs Some Common BASIC Programs - Atari® Edition Some Common BASIC Programs- TRS-80™ Level II Edition Some Common BASIC Programs-Apple II® Edition Some Common BASIC Programs-IBM® Personal Computer Edition Some Common Pascal Programs Practical BASIC Programs Practical BASIC Programs - TRS-80™ Level II Edition Practical BASIC Programs-Apple II® Edition Practical BASIC Programs-IBM® Personal Computer Edition Practical Pascal Programs Payroll with Cost Accounting Accounts Payable and Accounts Receivable Accounts Payable and Accounts Receivable CBASICTM General Ledger CBASIC" User Guide Science and Engineering Programs-Apple II® Edition Interfacing to S-IOO/IEEE 696 Microcomputers A User Guide to the UNIX'M System PET® Fun and Games Trade Secrets: How to Protect Your Ideas and Assets Assembly Language Programming for the Apple II® VisiCalC®: Home and Office Companion Discover FORTH 6502 Assembly Language Subroutines 8080/8085 Assembly Language Subroutines Your ATARr" Computer The HP-IL System Wordstar® Made Easy, 2nd Edition Armchair BASIC Data Base Management Systems The _HHC"_ User Guide VIC 20™ User Guide Your IBM® PC: A Guide to the IBM® Personal Computer

---

<!-- page:512 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---
