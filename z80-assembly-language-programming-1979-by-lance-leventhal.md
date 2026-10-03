<!-- TVC PDF -> Markdown | Forras: z80-assembly-language-programming-1979-by-lance-leventhal.pdf | Oldalak: 1-642 -->
<!-- Keszult: 2026-10-01 17:59:57 (Beagyazott OCR szovegbol kinyerve) -->

<!-- page:1 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:2 -->
<!-- Start of picture text -->
Z80
<!-- End of picture text -->

ASSEmBLY lAnGUAGE PROGRAmminG

---

<!-- page:3 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:4 -->
## Z80 ASSEmBLY LAnGUAGE PROGRAmminG
**Lance A. Leventhal** 

Osborne/McGraw-Hili Berkeley, California

---

<!-- page:5 -->
Published by OSBORNE/McGraw-Hili 630 Bancroft Way Berkeley, California 94710 U.S.A 

For information on translations and book distributors outside of the U. S. A. , please contact the publisher at the above address. 

5 6 7 8 9 DODO 8 7 6 5 4 3 2 

ISBN 0-931 988-21- 7 

Copyright © 1979 by McGraw-HilL Inc. 

All rights reserved. Printed in the United States of America. No part of this publication may be reproduced. stored in any retrieval system, or transmitted in any form or by any means, electronic, mechanical, photocopying, recording or otherwise, without the prior written permission of the publishers. 

Cover design by K. L. T. van Genderen.

---

<!-- page:6 -->
This book is dedicated to my colleagues at the Society for Computer Simulation - Romeo Favreau. Natalie Fowler. Alexander McKenna. John McLeod. Stanley Rogers. and Chip Stockton. 

###### ACKNOWLEDGMENTS
The author would like to acknowledge the following people: 

Mr. Curt Ingraham, Ms. Mary Borchers, and Ms. Janice Enger of Osborne/ McGraw-Hili, who made many corrections and suggestions; Mr. Winthrop Saville of Sorrento Valley Associates, who provided assistance and examples; Mr. Tom Littlefield of Littlefield/Smith Associates, who provided reference material; Ms. Marielle Carter of Sorrento Valley Associates, who typed some of the material; Mr. Stanley Rogers of the Society for Computer Simulation, who has continued to suggest improvements in the author's writing style; and his wife Donna. for her patience and understanding throughout the writing of this book. 

Others who provided assistance and suggestions were Mr. Colin Walsh, Mr. Gary Hankins, Mr. Romeo Favreau, Mr. David Bulman, Ms. Kati Bulman. Mr. Robert Turner, Mr. Irv Stafford, Mr. John Burgar, Mr. Ferenc Montvai-Lako, and Mr. Warren McKenna. Other students and colleagues also helped to keep the author on the right track. 

The author, of course, bears responsibility for any remaining errors, misconceptions, and misinterpretations. 

_v_

---

<!-- page:7 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:8 -->
###### Contents
|**Chapter**||**Page**|
|---|---|---|
||Introduction to Assembly Language Programming|1-1|
||How This Book Has Been Printed|1-1|
||The Meaning of Instructions|1-1|
||A Computer Program|1-1|
||The Programming Problem|1-2|
||USing Octal or Hexadecimal|1-3|
||Instruction Code Mnemonics|1-4|
||The Assembler Program|1-5|
||Additional Features of Assemblers|1-6|
||Disadvantages of Assembly Language|1-6|
||High-level Languages|1-7|
||Advantages of High-level Languages|1-7|
||Disadvantages of High-level Languages|1-8|
||High-level Languages for Microprocessors|1-9|
||Which Level Should You Use7|1-10|
||How About the Future?|1-11|
||Why This Book?|1-11|
||References|1-12|
|2|Assemblers|2-1|
||Features of Assemblers|2-1|
||Assembler Instructions|2-1|
||Labels|2-2|
||Assembler Operation Codes (Mnemonics)|2-4|
||Pseudo-operations|2-4|
||The Data Pseudo-operation|2-5|
||The Equate (or Define) Pseudo-operation|2-6|
||The Origin Pseudo-operation|2-7|
||The Reserve Pseudo-operation|2-7|
||linking Pseudo-operations|2-8|
||Housekeeping Pseudo-operations|2-8|
||Labels with Pseudo-operations|2-9|
||Addresses and the Operand Field|2-9|
||Conditional Assembly|2-11|
||Macros|2-11|
||Comments|2-13|
||Types of Assemblers|2-14|
||Errors|2-14|
||Loaders|2-15|
||References|2-15|

**_vii_**

---

<!-- page:9 -->
###### Contents (Continued)
|**Chapter**||**Page**|
|---|---|---|
|3|The Z80 Assembly Language Instruction Set|3-1|
||CPU Registers and Status Flags|3-2|
||Z80 Memorv Addressing Modes|3-4|
||Implied|3-5|
||Implied Block Transfer with Auto-Jncrement/Decrement|3-7|
||Implied Stack|3-8|
||Indexed|3-10|
||Direct|3-11|
||Program Relative|3-12|
||Base Page|3-13|
||Register Direct|3-14|
||Immediate|3-15|
||Abbreviations|3-18|
||Instruction Mnemonics|3-21|
||Instruction Object Codes|3-21|
||Instruction Execution Times|3-21|
||Status|3-21|
||Instruction Descriptions|3-43|
||_8080A/Z80_ Compatibility|3-164|
||Zilog Z80 Assembler Conventions|3-170|
||Assembler Field Structure|3-170|
||Labels|3-170|
||Reserved Names|3-170|
||Pseudo-operations|3-170|
||Examples|3-171|
||Labels with Pseudo-operations|3-172|
||Addresses|3-172|
||Conditional Assembly|3-174|
||Macros|3-174|

---

<!-- page:10 -->
###### Contents (Continued)
###### Chapter
|**Chapter**||**Page**|
|---|---|---|
|4|Simple Programs|4-1|
||General Format of Examples|4-1|
||GUidelines for Problems
|4-2
|
||Program Examples|4-3|
||Ones Complement|4-3|
||8-Bit Add iliOn
|4-4
|
||Shift Left One Bit|4-6|
||Mask Off Most Significant Four Bits|4-6|
||Clear a Memory Location|4-7|
||Word Disassembly|4-7|
||Find Larger of Two Numbers|4-9|
||16-Bit .Addition|4-11|
||Table of Squares|4-12|
||16-Bit Ones Complement|4-14|
||Problems|4-15|
||Twos Complement|4-15|
||8-Bit Subtractlon|4-15|
||Shift Left Two Bits|4-16|
||Mask Off Least Significant Four Bits|4-16|
||Set a Memory Location to All Ones|4-16
|
||Word Assembly|4-16|
||Find Smaller of Two Numbers|4-16|
||24-Bit .Addition
|4-16
|
||Sum of Squares|4-17|
||16-Bit Twos Complement|4-18|
|5|Simple Program Loops|5-1|
||Examples|5-3|
||Sum of Data|5-3|
||16-Bit Sum of Data|5-6|
||Number of _Negative_ Elements|5-9|
||Find Maximum|5-11
|
||Justify a Binary Fraction|5-14|
||Problems|5-17|
||Checksum of Data|5-17|
||Sum of 16-Bit Data|5-17|
||Number of Zero. Positive. and||
||Negative Numbers|5-18
|
||Find Minimum|5-18|
||Count 1 Bits|5-18|

**_IX_**

---

<!-- page:11 -->
###### Contents (Continued)
|**Chapter**||**Page**|
|---|---|---|
|6|Character-coded Data|6-1|
||Examples|6-2|
||Length of a String of Characters|6-2|
||Find First Non-blank Character|6-8|
||Replace Leading Zeros with Blanks|6-11|
||Add Even Parity to ASCII Characters|6-13
|
||Pattern Match|6-16|
||Problems|6-19|
||Length of a TeletypeWriter Message|6-19|
||Find Last Non-blank Character|6-19|
||Truncate Decimal String to Integer Form|6-20|
||Check Even Parity In ASCII Characters|6-20|
||String Comparison|6-21|
|7|Code Conversion|7-1|
||Examples|7-1|
||Hex to ASCII|7-1|
||Decimal to Seven-Segment|7-3|
||ASCII to Decimal|7-8|
||BCD to Binary|7-10|
||Convert Binary Number to ASCII String|7-11|
||Problems|7-13|
||ASCII to Hex|7-13|
||Seven-Segment to Decimal|7-13|
||Decimal to ASCII|7-14|
||Binary to BCD|7-14|
||ASCII String to Binary Number|7-14|
||References|7-15|
|8|Arithmetic Problems|8-1|
||Examples|8-1|
||MUltiple-Precision Addition|8-1|
||Block Move|8-4|
||Decimal Addition|8-5|
||8-Bit Binary Multiplication|8-8|
||8-Bit Binary Division|8-12|
||Self-Checking Numbers Double and||
||Double MOD 10|8-17|
||Problems|8-25|
||Multiple-PrecIsion Subtraction|8-25|
||Decimal Subtraction|8-25|
||8-Bit by 16-Bit Binary MultiplicatIOn|8-26|
||Signed Binary Division|8-26|
||Self-Checking Numbers Aligned 1,3,7 MOD 10|8-27|
||References|8-28|

_x_

---

<!-- page:12 -->
###### Contents (Continued)
|**Chapter**||**Page**|
|---|---|---|
|9|Tables and Lists|9-1|
||Examples|9-1|
||Add Entry to List|9-1|
||Check an Ordered List
|9-5|
||Remove Element from Queue|9-8|
||8-Bit Sort|9-10|
||USing an Ordered Jump Table|9-14|
||Problems|9-16|
||Remove an Entry from a List|9-16|
||Add an Entry to an Ordered List|9-17|
||Add an Element to a Queue|9-17|
||16-Bit Sort|9-18|
||USing a Jump Table with a Key|9-18|
||References|9-19|
|**10**|Subroutines|10-1|
||Subroutine Documentation|10-2|
||Examples|10-2|
||Hex to ASCII|10-3|
||Length of a String of Characters|10-6|
||Add Even Panty to ASCII Characters|10-9|
||Pattern Match|10-12|
||Multiple-PrecIsion Addition|10-16|
||Problems|10-19|
||ASCII to Hex|10-19|
||Length of an ASCII Message|10-19|
||Check Even Panty In ASCII Characters|10-19|
||Stnng Companson|10-20|
||Decimal Subtraction|10-20|
||References|10-22|
|**11**|Input/Output|11-1|
||Timing Intervals (Delays)|11-8|
||Delay Routines|11-8|
||Example|11-9|
||Delay Program USing Accumulators|11-9|
||Simple I/O Devices|11-11|
||The Z80 Parallel Input/Output CirCUit (PIO)|11-11|
||PIO Mode Control|11-15|
||Configunng the PIO|11-17|
||Z80 Input/Output InstructIOns|11-18|
||Examples|11-22|
||A Pushbutton SWitch|11-22|
||A Toggle SWitch|11-28|
||A Multiple-Position (Rotary. Selector. or||
||Thumbwheel) SWitch|11-33|
||A Single LED|11-40|
||Seven-Segment LED Display|11-43|

**_xi_**

---

<!-- page:13 -->
###### Contents (Continued)
|**Chapter**||**Page**|
|---|---|---|
|**11 (Cont.)**|Problems|11-55|
||An on-off Pushbutton|11-55|
||Debouncing a Switch In Software|11-55|
||Control for a Rotary Switch|11-55|
||Record Switch Positions on lights|11-56|
||Count on a Seven-Segment Display|11-56|
||More Complex I/O Devices|11-57
|
||Examples|11-60|
||An Unencoded Kevboard|11-60|
||An Encoded Keyboard|11-69|
||A Digital-to-Analog Converter|11-72|
||Analog-to-Digital Converter|11-76|
||A Teletypewriter (TIY)|11-Sl|
||The ZSO Serial Input/Output Device (SIO)|11-S9|
||Examples|11-9S|
||Teletypewriter I/O via a USART|11-9S|
||Standard Interfaces|11-103|
||Problems|11-103|
||Separating Closures from an Unencoded||
||Keyboard|11-103|
||Read a Sentence from an Encoded Keyboard|11-103|
||A Variable Amplitude Square Wave Generator|11-104|
||Averaging Analog Readings
|11-104
|
||A 30 Character-per-Second Terminal|11-104|
||References|11-105|
|**12**|Interrupts|12-1|
||ZSO Interrupt Svstem|12-2|
||Non-Maskable Interrupt|12-3|
||ZSO Interrupt Modes|12-4|
||ZSO/SOSO Interrupt Compatibility|12-5|
||PIO Interrupts|12-6|
||Examples|12-S|
||SIO Interrupts|12-10|
||Interrupt Examples|12-12|
||A Startup Interrupt|12-12|
||A Keyboard Interrupt|12-14|
||A Printer Interrupt|12-17|
||A Real-Time Clock Interrupt|12-20|
||A TeletypeWriter Interrupt|12-26|
||More General Service Routines|12-30|
||Problems|12-31|
||A Test Interrupt|12-31|
||A Keyboard Interrupt|12-31|
||A Printer Interrupt|12-31|
||A Real-Time Clock Interrupt|12-31|
||A TeletypeWriter Interrupt|12-31|
||References|12-32|

**_xii_**

---

<!-- page:14 -->
###### Contents (Continued)
|**Chapter**||**Page**|
|---|---|---|
|**13**|Problem Definition and Program Design|13-1|
||The Tasks of Software Development
|13-1|
||Definition of the Stages|13-3|
||Problem Definition
|13-3|
||Defining the Inputs|13-4|
||Defining the Outputs|13-4|
||Processing Section|13-5|
||Error Handling|13-5|
||Human Factors|13-6|
||Examples|13-6|
||Response to a SWitch|13-6|
||A SWitch-Based Memorv Loader|13-8|
||A Verification Terminal|13-11|
||Review of Problem Definition|13-15|
||Program Design
|13-16|
||Flowcharting|13-17|
||Examples|13-19|
||Response to a Switch|13-19|
||The Switch-Based Memory Loader|13-20|
||The Credit-Verification Terminal|13-22|
||Modular Programming|13-26|
||Examples|13-28|
||Response to a Switch|13-28|
||The Switch-Based Memory Loader|13-28|
||The Verification Terminal|13-28|
||Review of Modular Programming|13-30|
||Structured Programming|13-30|
||Examples|13-36|
||Response to a Switch|13-36|
||The Switch-Based Memorv Loader|13-36|
||The Credit-Verification Terminal|13-38|
||Review of Structured Programming|13-43|
||Top-Down Design|13-44|
||Examples|13-45|
||Response to a SWitch|13-45|
||The SWitch-Based Memorv Loader|13-46|
||The Transaction Terminal|13-47|
||Review of Top-Down Design|13-49|
||Review of Problem Definition and Program Design|13-49|
||References|13-50|

**_xiii_**

---

<!-- page:15 -->
###### Contents (Continued)
|**Chapter**||**Page**|
|---|---|---|
|**14**|Debugging and Testing|14-1|
||Simple Debugging Tools|14-1
|
||More Advanced Debugging Tools|14-8
|
||Debugging with Checklists|14-10
|
||Looking for Errors|14-11|
||Debugging Example 1 Decimal to Seven-Segment||
||Conversion|14-16|
||Debugging Example 2: Sort Into Decreasing||
||Order|14-21|
||Introduction to Testing|14-27|
||Selecting Test Data|14-28|
||Testing Example 1
Sort Program|14-29|
||Testing Example 2: Self-Checking Numbers|14-29|
||Testing Precautions|14-29|
||Conclusions|14-30|
||References|14-31|
|**15**|Documentation and Redesign|15-1|
||Self-Documenting Programs|15-1|
||Comments
|15-2|
||Commenting Example 1 Multiple-Precision||
||Addition|15-4|
||Commenting Example 2: Teletypewriter Output|15-5|
||Flowcharts as Documentation|15-7|
||Structured Programming Languages as||
||Documentation|15-7|
||Memory Maps|15-7|
||Parameter and Definition Lists|15-8|
||Library Routines|15-10|
||Library Examples
|15-10|
||Library Example 1
**Sum** of Data
|15-10|
||Librarv Example 2: Declmal-to-Seven-Segment||
||Conversion|15-11|
||Librarv Example 3: Decimal Sum|15-12|
||Total Documentation|15-13|
||Redesign|15-14|
||Reorganizing to Use Less Memory|15-15|
||Major Reorganizations|15-16|
||References|15-18|
|**16**|Sample Projects|16-1|
||Project :#:1: A Digital Stopwatch|16-1|
||Project :#:2: A Digital Thermometer|16-15|
||References|16-29|
|**Index of I**|**nstruction Descriptions**|xv|
|**Index**||xvii|

**_xiv_**

---

<!-- page:16 -->
##### **Chapter** 1 **INTRODUCTION TO ASSEMBLY LANGUAGE PROGRAMMING** 

**This book describes assembly language programming. It assumes that you are familiar with An Introduction To** Microcom~uters: **Volume 1 - Basic** Conce~ts **(particularly Chapters 6 and 71. This book does not discuss the general features of computers, microcomputers, addressing methods, or instruction sets; you should refer to An Introduction To Microcomputers: Volume 1 for that information.** 

###### HOW THIS BOOK HAS BEEN PRINTED
**Notice that text in this book has been printed in boldface type and lightface type. This has been done to help you skip those parts of the book that cover subject matter with which you are familiar. You can be sure that lightface type only expands on information presented in the previous boldface type.** Therefore, only read boldface type until you reach a subject about which you want to know more, at which POint start reading the lightface type. 

###### THE MEANING Of INSTRUCTIONS
**The instruction set of a microprocessor is the set of binary inputs which produce defined actions during an instruction cycle.** An instruction set is to a microprocessor what a function table is to a logiC device such as a gate, adder. or shift register. Of course, the actions that the microprocessor performs In response to the Instruction inputs are far more complex than the actions that combinatorial logic devices perform In response to their Inputs. 

**An instruction is simply a binary bit pattern - it must be BINARY available at the data inputs to the microprocessor at the INSTRUCTIONS proper time in order to be interpreted as an instruction.** For example. when the Z80 microprocessor receives the 8-bit binary pattern 10000000 as the input dUring an instruction fetch operation, the pattern means: 

"Add the contents of Register B to the contents of the Accumulator" 

Similarly, the pattern 00111110 means: 

"Load the Accumulator With the contents of the next word of program memory" The microprocessor (like any other computer) recognizes only binary patterns as instructions or data; it does not recognize words or octal. deCimal. or hexadeCimal numbers. 

###### A COMPUTER PROGRAM
**A program is a series of instructions that cause a computer to perform a particular task.** 

Actually, a computer program Includes more than instructions; It also contains the data and memory addresses that the microprocessor needs to accomplish the task defined by the in- 

1-1

---

<!-- page:17 -->
structions. Clearly. if the microprocessor is to perform an addition. it must have two numbers to add and a destination for the result. The computer program must determine the sources of the data and the destination of the result as well as specifYing the operation to be performed. 

All microprocessors execute instructions sequentially unless one of the instructions changes the execution sequence or halts the computer (Le.. the processor gets the next instruction from the next consecutive memory address unless the current instruction specifically directs It to do otherwise). 

**Ultimately every program becomes translated into a set of binary numbers. For example. this is the zao program that adds the contents of memory locations 6016 and 6116 and places the result in memory location 6216:** 

00111010 01100000 00000000 01000111 00111010 01100001 00000000 10000000 00110010 01100010 00000000 

**This is a machine language. or object. program.** If this program were entered into the memory of a ZBO-based microcomputer. the microcomputer would be able to execute it directly. 

###### THE PROGRAMMING PROBLEM
**There are many difficulties associated with creating programs as object. or binary machine language. programs. These are some of the problems:** 

**OBJECT PROGRAM MACHINE LANGUAGE PROGRAM** 

- 1) The programs are difficult to understand or debug (binary numbers all look the same. particularly after YOU have looked at them for a few hours). 

- 2) The programs are slow to enter since you must enter each bit indiVidually. 

- 3) The programs do not describe the task which YOU want the computer to perform in anything resembling a human readable format. 

- 4) The programs are long and tiresome to write. 

- 6) The programmer often makes careless errors that are very difficult to find. 

For example. the **following version of the addition object program contains a single bit error. Try to find it:** 

00111010 01100000 00000000 01000111 01110010 01100001 00000000 10000000 00110010 01100010 00000000 

**1-2**

---

<!-- page:18 -->
Although the computer handles binary numbers with ease. people do not. People find binary programs long. tiresome. confusing. and meaningless. Eventually. a programmer may start remembering some of the binary codes. but such effort should be spent more productively. 

###### USING OCTAL OR HEXADECIMAL
**OCTAL OR HEXADECIMAL** 

**We can improve the situation somewhat by writing instrucOCTAL OR tions using octal or hexadecimal. rather than binary. numbers. HEXADECIMAL** We will use hexadecimal numbers In this book because they are shorter. and because they are the standard for the microprocessor Industry. Table 1-1 defines the hexadecimal digits and their binary eqUivalents. **The zao program to add two numbers now becomes:** 

3A 60 00 47 3A 61 00 80 32 62 00 

At the very least. the hexadeCimal version IS shorter to write and not qUite so tiring to examine. 

**Errors are somewhat easier to find in a sequence of hexadecimal digits. The erroneous version of the addition program. in hexadecimal form. becomes:** 

3A 60 00 47 72 61 00 80 32 62 00 

**The mistake is easier to spot.** 

**What do we do with this hexadecimal program? The microprocessor understands only binary instruction codes.** The answer is that we must convert the hexadeCimal numbers to binary numbers. ThiS conversion is a repetitive. tiresome task. People who attempt It make all sorts of petty mistakes. such as looking at the wrong line. dropping a bit. or transposing a bit or a digit. 

This repetitive. grueling task is. however, a perfect Job for a com- **HEXADECIMAL** puter. The computer never gets tired or bored and never makes **LOADER** silly mistakes. **The idea then is to write a program which takes** 

**hexadecimal numbers and converts them into binary numbers. This is a standard program provided with many microprocessors; it is called a** "hexadecimal loader." 

Is a hexadecimal loader worth having? If you are willing to write a program uSing binary numbers, and you are prepared to enter the program In ItS binary form into the computer. then you will not need the hexadeCimal loader. 

**1-3**

---

<!-- page:19 -->
If you choose the hexadecimal loader. you will _have_ to pay a price for It. The hexadeclmalloader is itself a program which you must load Into memory. Furthermore. the hexadecimal loader will occupy memory - memory that you may want to use in some other way. 

The basIc tradeoff. therefore. IS the cost and memory requirements of the hexadecimal loader versus the savings In programmer time. 

A hexadeCimal loader is well worth its small cost. 

A hexadecimal loader certainly does not solve _every_ programmIng problem. The hexadecimal version of the program IS still difficult to read or understand; for example. it does not distinguish Instructions from data or addresses. nor does the program listing provide any suggestion as to what the program does. What does 32 or 47 or 3A mean? Memorizing a card full of codes is hardly an appetizing proposition. Furthermore. the codes will be entirely different for a different microprocessor. and the program will reqUire a large amount of documentation. 

Table 1-1. Hexadecimal Conversion Table 

|Hexadecimal
Digit|Binary
Equivalent|Decimal
Equivalent|
|---|---|---|
|0|0000|0|
|1|0001|1|
|2|0010|2|
|3|0011|3|
|4|0100|4|
|5|0101|5|
|6|0110|6|
|7|0111|7|
|8|1000|8|
|9|1001|9|
|A|1010|10|
|B|1011|11|
|C|1100|12|
|0|1101|13|
|E|1110|14|
|F|1111|15|

###### INSTRUCTION CODE MNEMONICS
**An obvious programming improvement is to assign a name to each instruction code. The instruction code name is called a "mnemonic", or memory jogger. The instruction mnemonic should describe in some way what the instruction does.** 

In fact. _every_ microprocessor manufacturer (they can't remember hexadeCimal codes either) provides a set of mnemonics for the microprocessor instruction set. **You do not have to abide by the manufacturer's mnemonics;** there is nothing sacred about them. 

**PROBLEM WITH MNEMONICS** 

However. they are standard for a given microprocessor and therefore understood by all users. These are the instruction names that you will find In manuals. cards. books. articles. and programs. The problem with selecting instruction mnemonics is that not all instructions _have_ "obvious" names. Some instructions do _have_ obvious names (e.g.. ADD. AND. OR), others _have_ obvious contractions (e.g.. SUB for subtraction. XOR for exclUSive OR), while still others _have_ neither. The result is such mnemonics as WMP. PCHL. and _even_ SOB (try and guess what that means!). Most manufacturers come up with mostly reasonable names and a few hopeless ones. _However._ users who devise their own mnemonics rarely seem to do much better than the manufacturer. 

**1-4**

---

<!-- page:20 -->
Along with the instruction mnemonics. the manufacturer will usually assign names to the CPU registers. As with the instruction names. some register names are obvious (e.g.. A for Accumulator) while others may _have_ only historical significance. Again. we will 

|use the manufacturer's suggestions simply|to promote standardizatio|n.**r----**|
|---|---|---|
|**If we use standard zao instruction and re**
**defined by Zilog. our zao addition progr**
LD|**gister mnemonics. as**
**am becomes:**
A.(60H)|**ASSEMBLY**
**LANGUAGE**
**PROGRAM**
**..,**|
|LD|B.A||
|LD|A.(61H)||
|ADD|A.B||
|LD|(62Hl.A||

The program is still far from obvIous. but at least some parts are comprehensible. ADD A.B is a considerable Improvement _over_ 80: LD does suggest loading data into a register or memory location. **Such a program is an assembly language program.** 

###### THE ASSEMBLER PROGRAM
How do we get the assembly language program into the computer? We _have_ to translate It. either into hexadecimal or into binary numbers. **You can translate an assembly language program by hand.** instruction by instruction. This IS called hand assembly. 

Hand assembly of the addition program's instruction codes may be illustrated as follows: 

|Instruction|Name|Hexadecimal Equivalent|
|---|---|---|
|LD|A.(NNl|3A|
|LD|B.A|47|
|ADD|A.B
|80|
|LD|(NNl.A
I|32|

As in the case of hexadecimal to binary conversion. hand assembly IS a rote task which is uninteresting. repetitive. and sublect to numerous minor errors. Picking the wrong line. transposing digits. omitting instructions. and misreading the codes are only a few of the mistakes that you may make. Most microprocessors complicate the task _even_ further by haVing instructions With different word lengths. Some instructions are one word long while others are two or three words long. Some instructions require data in the second and third words: others require memory addresses. register numbers. or who knows what? 

**Assembly is another rote task that we can assign to the ASSEMBLER microcomputer. The microcomputer never makes any SOURCE mistakes when translating codes; it always knows how many PROGRAM words and what format each instruction requires. The program that does this job is called an "assembler". The assembler OBJECT program translates a user program. or "source" program writPROGRAM ten with mnemonics. into a machine language program, or "object" program. which the microcomputer can execute. The assembler's input is a source program and its output is an object program.** 

**ASSEMBLER SOURCE PROGRAM OBJECT PROGRAM** 

**The tradeoffs we discussed in connection with the hexadecimal loader are magnified in the case of the assembler.** Assemblers are more expensive. occupy more memory. and require more peripherals and execution time than do hexadecimal loaders. While users may (and often dol write their own loaders. few care to write their own assemblers. 

**1-5**

---

<!-- page:21 -->
**Assemblers have their own rules that you must learn to abide by.** These include the use of certain markers (such as spaces. commas. semicolons. or colons) In appropriate places. correct spelling. the proper control information. and perhaps even the correct placement of names and numbers. These rules typically are a minor hindrance that can be quickly overcome. 

###### ADDITIONAL FEATURES OF ASSEMBLERS
Earlv assembler programs did little more than translate the mnemonic names of instructions and registers Into their binary equivalents. However. most assemblers now provide such additional features as: 

- 1) AllOWing the user to assign names to memory locations. Input and output deVices. and even sequences of Instructions. 

- 2) Converting data or addresses from various number systems (e.g.. decimal or hexadecimal) to binary and converting characters into their ASCII or EBCDIC binary codes. 

- 3) Performing some arithmetic as part.of the assembly process. 

- 4) Telling the loader program where in memory parts of the program or data should be placed. 

- 5) Allowing the user to assign areas of memory as temporary data storage and to place fixed data in areas of program memOry. 

- 6) Providing the Information reqUired to include standard programs from program libraries. or programs written at some other time. in the current program. 

- 7) Allowing the user to control the format of the program listing and the Input and output devices employed. 

All of these features. of course. Involve additional cost and memory. Microcomputers generally have much Simpler assemblers than do larger computers. but the tendency always is for the size of assemblers to increase. You will often have a choice of assemblers. 

**CHOOSING AN ASSEMBLER** 

The Important criterion IS not how many offbeat features the assembler has. but rather how convenient it is to work With In normal practice. 

###### DISADVANTAGES OF ASSEMBLY LANGUAGE
**The assembler. like the hexadecimal loader. does not solve all the problems of programming. One problem is the tremendous gap between the microcomputer instruction set and the tasks which the microcomputer is to perform.** Computer instructions tend to do things like add the contents of two registers. shift the contents of the Accumulator one bit. or place a new value Into the Program Counter. On the other hand. a user generally wants a microcomputer to do something like check if an analog reading has exceeded a threshold. look for and react to a particular command from a teletypeWriter. or activate a relay at the proper time. An assembly language programmer must translate such tasks Into a sequence of Simple computer instructions. The translation can be a difficult. time-consuming job. 

Fu rthermore. **if you are programming in assembly language. you must have detailed knowledge of the particular microcomputer that you are using.** You must know what registers and instructions the microcomputer has. preciselv how the instructions affect the various registers. what addreSSing methods the computer uses. and a myriad of other information. None of this information IS relevant to the task which the microcomputer must ultimately perform. 

**IPORTABILITY I** 

**In addition. assembly language programs are not portable.** Each microcomputer has its own assembly language. which reflects ItS own architecture. An assembly language program written for the zao will 

**1-6**

---

<!-- page:22 -->
not run on the Motorola 6800. the Fairchild F8. or the National Semiconductor PACE. For example. the addition program written for the Motorola 6800 would be: 

|LDAA
$60
ADDA
$61|
|---|
|STAA
$62|

The lack of portability not only means that you won't be able to use your assembly language program on another microcomputer. but It also means that you won't be able to use any programs that weren't specifically written for the microcomputer you are uSing. This is a particular drawback for microcomputers. since these devices are new and few assembly language programs exist for them. The result. too frequently. is that you are on your own. If you need a program to perform a particular task. you are not likely to find it In the small program libraries that most manufacturers provide. Nor are you likely to find it in an archive. journal article. or someone's old program file. You will probably have to write It yourself. 

###### HIGH-LEVEL LANGUAGES
**J COMPILER I** 

**The solution to many of the difficulties associated with assembly language programs is to use, instead, "high-level" or "procedure-oriented" languages. Such languages allow you to describe tasks in forms that are problem oriented rather than computer oriented. Each statement in a high-level language performs a recognizable function; it will generally correspond to many assembly language instructions. A program called a compiler translates the** high-level language **source program into object code or machine language instructions.** 

**, FORTRAN I** 

Many different high-level languages eXist for different types of tasks. If. for example. you can express what you want the computer to do In algebraic notation. you can write your program In FORTRAN (Formula Translation Language). the oldest and one of the most widely used of the high-level languages. Now. if you want to add two numbers. you just tell the computer: 

SUM = NUMB1+NUMB2 

That is a lot simpler (and a lot shorted than either the equivalent machine language program or the equivalent assembly language program. Other high-level languages include COBOL (for bUSiness applications). PASCAL (another algebraic language). PL!l (a combination. of FORTRAN. ALGOL. and COBOL). and APL and BASIC (languages that are popular for time-sharing systems). 

###### ADVANTAGES OF HIGH-LEVEL LANGUAGES
**Clearly,** high-level languages **make programs easier and faster to write. A common estimate is that a programmer can write a program about ten times as fast in a** high-level language **as compared to assembly language.** That IS just writing the program: it does not include problem definition. program deSign. debugging. testing. or documentation. all of which become simpler and faster. The high-level language program IS. for instance. partly self-documenting. Even if you do not know FORTRAN. you probably could tell what the statement illustrated above does. 

**High-level languages solve many other problems associMACHINE ated with assembly language programming.** The high-level **INDEPENDENCE** language has its own syntax (usually defined by a national or **OF HIGH-LEVEL** International standard). The language does not mention the in- **LANGUAGES** struction set. registers. or other features of a particular computer. The compiler takes care of all such details. Programmers can concentrate on their own tasks: they do not need a detailed understanding of the underlYing CPU architecture - for that matter. they do not need to know anything about the computer they are programming. 

**1-7**

---

<!-- page:23 -->
**Programs written in a high-level language are portableat least. in theory.** They will run on any computer or microcomputer that has a standard compiler for that language. 

**PORTABILITY OF HIGH-LEVEL LANGUAGES** 

At the same time. all previous programs written in a high-level 

language for prior computers are available to you when programming a new computer. ThiS can mean thousands of programs In the case of a common language like FORTRAN or BASIC. 

###### DISADVANTAGES OF HIGH-LEVEL LANGUAGES
**Well. if all the good things we have said about** high-level languages **are true. if you can write programs faster and make them portable besides. why bother with assembly languages? Who wants to worry about registers. instruction codes. mnemonics. and all that** garbageI **As usual. there are disadvantages that balance the advantages.** 

One obvious problem IS that **you have to learn the "rules" or SYNTAX OF "syntax" of any high-level language** you want to use. A hlgh- **HIGH-LEVEL** level language has a fairly complicated set of rules. You will find **LANGUAGES** that it takes a lot of time lust to get a program that is syntactically correct (and even then It probably will not do what you want). A high-level computer language is like a foreign language. If you have a little talent. you will get used to the rules and be able to turn out programs that the compiler will accept. Still. learning the rules and trying to get the program accepted by the compiler doesn't contribute directly to dOing your lob. 

Here. for example. are some FORTRAN rules: 

- Labels must be numbers placed In the first five card columns 

- Statements must start In column seven 

- Integer variables must start with the letters I. J. K. L. M. or N 

Another obVIOUS problem IS that **you need a compiler to translate programs written in a high-level language.** Compilers are expensive and use a large amount of memory. While most assemblers occupy 2K to 16K bytes of memory (1 K = 1024), compilers occupy 4K to 64K bytes. So the amount of overhead Involved in uSing the compiler is rather large. 

Furthermore. **only some compilers will make the implementation of your task simpler.** FORTRAN. for example. IS well-SUited to problems that can be expressed as algebraic formulas. If. 

however. your problem IS controlling a printer. editing a string of characters. or monitorIng an alarm system. your problem cannot be easily expressed In algebraic notation. In fact. formulating the solution In algebraiC notation may be more awkward and more difficult than formulating It in assembly language. One answer IS to use a more sUitable high-level language. Some such languages eXIst. but they are far less Widely used and standardized than FORTRAN. You will not get many of the advantages of high-level languages if you use these so-called system Implementation languages. 

**,..;;..----High-level languages do not produce very efficient INEFFICIENCY machine language programs.** The baSIC reason for this is that **OF HIGH-LEVEL** compilation IS an automatiC process which IS riddled with com- **LANGUAGES** promises to allow for many ranges of possibilities. The compiler works much like a computerized language translator - sometimes the words are right but the sounds and sentence structures are awkward. A Simple compiler cannot know when a variable IS no longer being used and can be discarded. or when a register should be used rather than a memory location. or when variables have Simple relationships. The experienced programmer can take advantage of shortcuts to shorten execu- 

**1-8**

---

<!-- page:24 -->
tlon time or reduce memory usage. A few compilers (known as optimizing compilers) can also do this. but such compilers are much larger and slower than regular compilers. 

The general advantages and disadvantages of high-level languages are: 

**Advantages:** 

- More convenient descriptions of tasks 

- More efficient program coding 

- Easier documentation 

- Standard syntax 

**ADVANTAGES OF HIGH-LEVEL LANGUAGES** 

- Independence of the structure of a particular computer 

- Portability 

- Availability of library and other programs 

**Disadvantages:** 

- Special rules 

- Extensive hardware and software support required 

- Orientation of common languages to algebraic or business problems 

**DISADVANTAGES OF HIGH-LEVEL LANGUAGES** 

- Inefficient programs 

- Difficulty of optimizing code to meet time and memory requirements 

- Inability to use special features of a computer conveniently 

###### HIGH-LEVEL LANGUAGES FOR MICROPROCESSORS
**Microprocessor users will encounter several special difficulties when using high-** level languages. **Among these are:** 

- Few high-level languages eXist for microprocessors 

- No standard languages are Widely available 

- Few compilers actually run on microcomputers. Those that do often require very large amounts of memory. 

- Most microprocessor applications are not well-suited to high-level languages. 

- Memory costs are often critical in microprocessor applications. 

The lack of high-level languages is partly a result of the fact that microprocessors are quite new and are the products of semiconductor manufacturers rather than computer manufacturers. 

Very few high-level languages' eXist for microprocessors. The most common are the PL!1 type languages (such as Intel's PL!M. Motorola's MPL. and Signetlcs' PL/.LSl. BASIC. and PASCAL. 

Even the few high-level languages that exist do not conform to recognized standards. so the microprocessor user cannot expect to gain much program portability. access to program libraries. or use of previous experience or programs. The main advantages remaining are the reduction In programming effort and the smaller amount of detailed understanding of the computer architecture that is necessary. 

The overhead involved In using a high-level language with **OVERHEAD** microprocessors is considerable. Microprocessors themselves are **FOR** better suited to control and slow interactive applications than they **HIGH-LEVEL** are to the character manipulation and language analysIs involved **LANGUAGES** In compilation. Therefore. most compilers for microprocessors will not run on a microprocessor-based system. Instead. they require a much larger computer. I.e.. they are cross-compilers rather than self-compilers. A user must nof only 

**1-9**

---

<!-- page:25 -->
bear the expense of the larger computer but must also physically transfer the program from the larger computer to the micro. 

A few self-compilers are available. These compilers run on the microcomputer for which they produce object code. Unfortunately, they require large amounts of memory (16K or more). plus special supporting hardware and software. 

High-level languages also are not generally well-suited to microprocessor applications. Most of the common languages were devised either to help solve scientific problems or to handle large-scale business data processing. Few microprocessor 

**UNSUITABILITY OF HIGH-LEVEL LANGUAGES** 

applications fall in either of these areas. Most microprocessor applications Involve sending data and control information to output deVices and receiving data and status information from Input deVices. Often the control and status information consists of a few binary digits with very precise hardware-related meanings. If you try to write a tYPical control program In a high-level language, you often feel like someone who is trying to eat soup with chopsticks. For tasks in such areas as test equipment. terminals. navigation systems, signal processing, and bUSiness equipment. the high-level languages work much better than they do In instrumentation, commUniCations, peripherals, and automotive applications. 

Applications better suited to high-level languages are those which require large memories. If. as In a valve controller, electronic game, appliance controller. or small Instrument. the cost of a single memory chip IS important. then the Inefficiency of high-level languages IS Intolerable. If. on the other hand, as In a terminal or 

**APPLICATION AREAS FOR LANGUAGE LEVELS** 

test equipment, the system has many thousands of bytes of memory anyway. the inefficiency of high-level languages IS not as important. Clearly the size of the program and the volume of the product are important factors as well. A large program will greatly increase the advantages of high-level languages. On the other hand, a high-volume application will mean that fixed software development costs are not as important as memory costs that are part of each system. 

###### WHICH LEVEL SHOULD YOU USE?
**That depends on your particular application. Let us briefly note some of the factors which may favor particular levels:** 

###### Machine Language:
- **Virtually no one programs in machine language. Its use cannot be justified considering the low cost of an assembler and the increase in programming speed an assembler provides.** 

**APPLICATIONS FOR MACHINE LANGUAGE** 

###### Assembly Language:
- **Short to moderate sized programs** 

- **Applications where memory cost is a factor** 

**APPLICATIONS FOR ASSEMBLY LANGUAGE** 

- **Real-time control applications** 

- **Limited data processing** 

- **High-volume applications** 

- **More input/output or control than computation** 

###### High-Level Languages:
- **Long programs** 

- **Low-volume applications requiring long programs** 

- **Applications requiring large memories** 

**APPLICATIONS FOR HIGH-LEVEL LANGUAGE** 

**1-10**

---

<!-- page:26 -->
**· More computation than input/output or control** 

- **Compatibility with similar applications using larger computers** 

- **Availability of specific programs in a** high-level language **which can be used in the application** 

Many other factors are also important. such as the availability of a larger computer for use in development. experience with particular languages. and compatibility with other applications. 

If hardware will ultimately be the largest cost in your application. or if speed IS critical you should favor assembly language. But be prepared to spend extra time In software development In exchange for lower memory costs and higher execution speeds. If software will be the largest cost in your application. you should favor a high-level language. But be prepared to spend the extra money required for the supporting hardware and software. 

Of course. no one except some theorists will object if you use both assembly and hlghlevel languages. You can write the program originally in a high-level language and then patch some sections In assembly language. However. most users prefer not to do this because of the havoc It creates In debugging. testing. and documentation. 

###### HOW ABOUT THE FUTURE?
**We expect that the future will tend to favor high-level languages** for the following reasons: 

- Programs always seem to add extra features and grow larger 

- Hardware and memory are becoming less expensive 

- Software and programmers are becoming more expensive 

|**FUTURE TRENDS**|
|---|
|**IN LANGUAGE**
**LEVELS**|

- Memory chips are becoming available In larger sizes. at lower 

- "per bit" cost. so actual savings in chips are less likely 

- More compilers are becoming available 

- More SUitable and more efficient high-level languages are being developed 

- More standardization of high-level languages will occur 

Assembly language programming of microprocessors will not be a dYing art any more than it IS now for large computers. But longer programs. cheaper memory. and more expensive programmers will make software costs a larger part of most applications. The edge in many applications will therefore go to high-level languages. 

###### WHY THIS BOOK?
**If the future would seem to favor high-level languages. why have a book on assembly language programming? The reasons are:** 

- 1) Most current microcomputer users program in assembly language (almost twothirds. according to one recent survey). 

- 2) Many microcomputer users will continue to program in assembly language since they need the detailed control that It provides. 

- 3) No suitable high-level language has yet become widely available or standardized. 

- 4) Many applications require the efficiency of assembly language. 

- 5) An understanding of assembly language can help In evaluating high-level languages. 

The rest of this book will deal exclusively with assemblers and assembly language programming. However. we do want readers to know that assembly language is not the only alternative. You should watch for new developments that may significantly reduce programming costs if such costs are a major factor in your application. 

**1-11**

---

<!-- page:27 -->
**REfERENCES** 

Some _overall_ comparisons of the time required to write various types of programs at different language levels are in M.H. Halstead. Elements of Software SCience. American Elsevier. New York. 1977 and In V. Schneider. "Prediction of Software Effort and Project Duration - Four New Formulas" SIGPLAN Notices. June 1978. pp. 49-55. 

**1-12**

---

<!-- page:28 -->
###### Chapter 2 ASSEMBLERS
This chapter discusses the functions performed by assemblers, beginning with features common to most assemblers, and proceeding through more elaborate capabilities such as macros and conditional assemblY, You may wish to skim this chapter for the present and return to it when you feel more comfortable With the material. 

###### FEATURES OF ASSEMBLERS
**As we mentioned previously, today's assemblers do much more than translate assembly language mnemonics into binary codes. But we will first describe how an assembler handles the translation of mnemonics before describing additional assembler features. Finally, we will explain how assemblers are used.** 

###### ASSEMBLER INSTRUCTIONS
|**ASSEMBLY**|
|---|
|**LANGUAGE**
**FIELDS**|

**Assembly language instructions (or "statements") are divided into a number of fields, as shown in Table 2-1.** 

**The operation code field is the only field which can never be empty; it always contains either an instruction mnemonic or a directive to the assembler, called a pseudo-instruction, pseudo-operation, or pseudo-op.** 

**The address field may contain an address or data, or it may be blank.** 

Table 2-1. The Fields of an Assembly Language Instruction 

|**Label**
**Field**|**Operation**
**Code or**
**Mnemonic**
**Field**|**Operand**
**or**
**Address**
**Field**|**Comment Field**|
|---|---|---|---|
|START
NEXT|LD
LD
LD
ADD
LD
?|A,(VALll
B,A
A,(VAL2l
A,B
(SUM),A
?|:LOAD FIRST NUMBER INTO A
:SAVE IN B
:LOAD SECOND NUMBER INTO A
:ADD FIRST NUMBER TO A
:STORE SUM
:NEXT INSTRUCTION|
|VALl'
VAL2:|DEFS
DEFS|1
1||
|SUM:|DEFS|1||

**The comment and label fields are optional. A programmer will assign a label to a statement or add a comment as a personal convenience, e.g., to make the program easier to code and read.** 

**2-1**

---

<!-- page:29 -->
**Of course, the assembler must have some way of telling IFORMAT I where one field ends and another begins.** Assemblers that use 

punched card Input often require that each field start in a specific card column. This is a fixed format. However. fixed formats may be inconvenient when the input medium IS paper tape: fixed formats are also a nuisance to programmers. The alternative is a free format.the where the fieldsusemaytheappearpositionanywhereIn maytheappearpositionanywhereIn appearpositionanywhereIn anywhereIn ontothetellline.the thetellline.the line.the 

Ifformat.the assembler cannotwhere the fieldsusemaytheappearpositionanywhereIn the lineontothetellline.the fields **IDELIMITERS I** apart. **it** must use something else. **Most assemblers use a special symbol or delimiter at the beginning or end of each field.** The most obVIOUS delimiter IS the space character. Commas. periods. semicolons. colons. slashes. question marks and other characters that would not otherwise be used In assembly language programs also may serve as delimiters. Table 2-2 lists standard Zilog zao assembler delimiters. 

Table 2-2. Standard zao Assembler Delimiters 

after a label **'space'** between operation code and address between operands in the address field before a comment 

**You will have to exercise a little care with delimiters. Some assemblers are fussy about extra spaces or the appearance of delimiters in comments or labels. A wellwritten assembler will handle these minor problems, but many assemblers are not well-written. Our recommendation is simple: avoid potential problems if you can. The following rules will help:** 

- 1) Do not use extra spaces. particularly after commas that separate operands. 

- 2) Do not use delimiter characters in names or labels. 

- 3) Include standard delimiters even if your assembler does not reqUire them. Your programs will then be assembled by any assembler. 

###### LABELS
**The label field is the first field in an assembly language in-** 

**struction:** It may be blank. If a label IS present. the assembler assigns to the label the value of the address for the memory location Into which the first object program byte for that instruction IS loaded. You may subsequently use the label as data or as an address in another instruction's operand field. The assembler will replace the label With the assigned value When creating an oblect program. 

**Labels are most frequently used in Jump, Call or Branch inLABELS structions.** These instructions place a new value In the Program **IN JUMP** Counter and so alter the normal sequential execution of instruc- **INSTRUCTIONS** tions. JUMP 15016 means "place the value 15016 into the Program Counter" The next instruction to be executed will be the one in memory location 15016· The instruction JUMP START means "place the value assigned to 'the label START Into the Program Counter" The next Instruction to be executed will be the one In the memory location to which the label START has been assigned. Table 2-3 contains an example. 

**2-2**

---

<!-- page:30 -->
Table 2-3. Assigning and Using a Label 

|ASSE|MBLY LANGUAGE PROGRAM|
|---|---|
|START|LOAD ACCUMULATOR 100|
||• (MAIN PROGRAM)|
||JUMP START|

When the machine language version of this program is executed. the instruction JUMP START causes the address of the instruction labeled START to be placed Into the Program Counter. The instruction with the label START will be executed next. 

**Why use a label? Here are some reasons:** 

- 1) A label makes a program location easier to find and remember. 

- 2) The label can be moved to change or correct a program. You do not have to change any subsequent Instructions that use the label; the assembler will make all the necessary changes. 

- 3) The assembler or loader can relocate the whole program by **RELOCATION** adding a constant (a relocation constant) to each address in **CONSTANT** which a label was used. Thus w~ove the program to allow for the insertion of other programs or simply to rearrange memory. 

- 4) The program is easier to use as a library program. i.e.. It IS easier for someone else to take your program and add it to some totally different program. 

- 5) You do not have to figure out memory addresses. Figuring out memory addresses is particularly difficult with microprocessors which have Instructions that vary In length. 

It makes sense to assign a label to any instruction that you might want to use as a destination or otherwise identify. 

**The next question is what label to use. The assembler often places some restrictions** on the number of characters (usuallv 5 or 6). the leading character (often must be a letter). and the trailing characters (often must be letters. numbers. or one of a few special characters). Beyond these restrictions. the choice is up to you. 

Our own preference is to **use labels that suggest their purpose.** I.e.. mnemonic labels. Typical examples are ADDW in a routine that adds one word Into a sum. SRETX in a routine that searches for the ASCII character ETX. or NKEYS for a location In data memory that contains the number of key entries. Meaningful labels are easier to remember and contribute to program documentation. Some programmers prefer to use a standard format for labels. such as starting with LOOOO. These labels are self-sequencing (you can skip a few numbers to permit Insertions). but they do not help document the program. 

**Some label selection rules will keep you out of trouble. We** 

**recommend the following:** 

- 1) Do not use labels that are the same as operation codes or other mnemonics. Most assemblers will not allow this usage; others will. but it IS very confusing. 

**2-3**

---

<!-- page:31 -->
- 2) Do not use labels that are longer than the assembler permits. Assemblers have various truncation rules. 

- 3) Avoid special characters (non-alphabetic and non-numeric) and lower-case letters. Some assemblers will not permit them: others allow only certain ones. The simplest practice IS to stick to capital letters and numbers. 

- 4) Start each label with a letter. Such labels are always acceptable. 

- 5) Do not use labels that could be confused with each other. Avoid the letters 1.0 and Z and the numbers O. 1 and 2. Also avoid things like XXXX and XXXXX. There's no sense tempting fate and Murphy's laws. 

- 6) When you are not sure if a label IS legal. do not use It. You will not get any real benefit from discovering exactly what the assembler will accept. 

These are recommendations. not rules. You do not have to follow them. but don't blame us if you waste time on silly problems. 

###### ASSEMBLER OPERATION CODES (MNEMONICS)
**The main task of the assembler is the translation of mnemonic operation codes into their binary equivalents.** The assembler performs thiS task using a fixed table much as you would if you were doing the assembly by hand. 

**The assembler** must. however. do more than lust translate the operation codes. It **must also somehow determine how many operands the instruction requires and what type they are.** This may be rather complex - some instructions (ljke a Halt) have no operands. others (like an Addition or a Jump Instruction) have one. while still others (like a transfer between registers or a multiple-bit shift) require two. Some Instructions may even allow alternatives. e.g.. some computers have Instructions (like Shift or Clearl that can apply either to the Accumulator or to a memory location. We will not discuss how the assembler makes these distinctions: we will lust note that it must do so. 

###### PSEUDO-OPERATIONS
**Some a,ssembly language instructions are not directly translated into machine language instructions. These instructions are directives to the assembler;** they assign the program to certain areas In memory. define symbols. designate areas of RAM for temporary data storage. place tables or other fixed data in memory. allow references to other programs. and perform minor housekeeping fu nctions. 

**PSEUDOOPERATIONS ASSEMBLER DIRECTIVE** 

To use these assembler directives. or pseudo-operations. a programmer places the pseudo-operation's mnemonic in the operation code field and. if the specified pseudooperation requires It. an address or data in the address field. 

The most common pseudo-operations are: 

DATA EQUATE or DEFINE ORIGIN RESERVE 

Linking pseudo-operations are: 

ENTRY EXTERNAL 

**2-4**

---

<!-- page:32 -->
Different assemblers use different names for these operations. but the purposes are the same. Housekeepmg pseudo-operations mclude: 

|END
LIST|
|---|
|NAME|
|PAGE
SPACE|
|TITLE|

We will discuss these pseudo-operations bnefly. although their functions are usually obvious. 

###### THE DATA PSEUDO-OPERATION
**The DATA pseudo-operation allows the programmer to enter fixed data into memory.** This data may mclude: 

- Lookup tables 

- Code conversion tables 

- Messages 

- Synchronization patterns 

- Thresholds 

- Names 

- Coefficients for equations 

- Commands 

- Conversion factors 

- Weighting factors 

- Characteristic times or frequencies 

- Subroutme addresses 

- Key Identifications 

- Test patterns 

- Character generation patterns 

- Identification patterns 

- Tax tables 

- Standard forms 

- Masking patterns 

- State transition tables 

The DATA pseudo-operation treats the data as a permanent part of the program. 

**The format of a DATA pseudo-operation is usually quite simple. An instruction like:** 

**DzeON DATA 12** 

**will place the number 12 in the next available memory location and assign that location the name DZeON.** Usually every DATA pseudo-operation has a label. unless It IS one of a series of DATA pseudo-operations. The data and label may take any form that the assembler permits. 

Most assemblers allow more elaborate DATA instructions that handle a large amount of data at one time. e.g.. 

EMESS DATA 'ERROR' SQRS DATA 1,4.9.16.25 

**2-5**

---

<!-- page:33 -->
A single Instruction may fill many words of program memory. limited only by the length of a line. Note that if you cannot get all the data on one line. you can always follow one DATA instruction with another. e.g.. 

|MESSG|DATA|'NOW IS THE'|
|---|---|---|
||DATA|'TIME FOR ALL'|
||DATA|'GOOD MEN'|
||DATA|'TO COME TO THE'|
||DATA|'AID OF THEIR'|
||DATA|'COUNTRY'|

**Microprocessor assemblers typically have some variations of standard DATA pseudo-operations.** DEFINE BYTE or FORM CONSTANT BYTE handles 8-blt numbers; DEFINE WORD or FORM CONSTANT WORD handles 16-blt numbers or addresses. Other special pseudo-operations may handle character-coded data. 

###### THE EQUATE (or DEFINE) PSEUDO-OPERATION
**The EQUATE pseudo-operation allows the programmer to equate labels and names with addresses or data. This pseudooperation is almost always given the mnemonic EQU.** The 

names may refer to device addresses. numeric data. starting addresses. fixed addresses. etc. 

**The EQUATE pseudo-operation assigns the numeric value in its operand field to the label in its label field.** Here are two examples: 

|TTY
LAST|EQU
EQU|5
5000|
|---|---|---|
|Most assemblers will allow you|to define|one label In terms of another. e.g..|
|LAST|EQU|FINAL|
|ST1|EQU|START+l|

The label in the operand field must. of course, have been previously defined. Often. the operand field may contain more complex expressions, as we shall see later. Double name assignments (two names for the same data or address) may be useful In patching together programs which use different names for the same variable (or different spellIngs of what was supposed to be the same name). 

**Note that an EQU pseudo-operation does not cause the assembler to place anything into memory. The assembler simply enters an additional name into a table (called a symbol table)** 

**which the assembler maintains.** This table. unlike the mnemonic table, must be In RAM since It vanes with each program. The assembler program will always need some RAM to hold the symbol table; the more RAM it has. the more symbols it can accept. This RAM is In addition to any which the assembler needs as temporary storage. 

When do you use a name? The answer IS: whenever you have a parameter that has some meaning besides ItS ordinary numenc value. or the numeric value of the parameter might be changed. 

We typically assign names to time constants. device addresses. masking patterns. conversion factors, and the like. A name like DELAY. TTY, KBD. NROW. or OPEN not only makes the parameter easier to change, but It also adds to program documentation. We also assign names to memory locations that have special purposes; they may hold data. mark the start of the program. or be available for intermediate storage. 

**What name do you use? The best rules are much the same as** 

**in the case of labels,** except that here meaningful names really count. Why not call the teletypewnter TTY instead of X15. a bit time delay BTIME or BTDLY rather than WW. the number of the 

**CHOICE OF NAMES** 

**2-6**

---

<!-- page:34 -->
"GO" key on a keyboard GOKEY rather than HORSE? This advice seems straightforward. but a surprising number of programmers do not follow It. 

**Where do you place the EQUATE pseudo-operations? The best place is at the start of the program,** under appropriate comment headings such as I/O ADDRESSES. TEMPORARY STORAGE, TIME CONSTANTS. or PROGRAM LOCATIONS. This 

**PLACEMENT OF DEFINITIONS** 

makes the definitions easy to find if you want to change them. Furthermore. another user will be able to look up all the definitions In one centralized place. Clearly this practice improves documentation and makes the program easier to use. 

Definitions used only in a specific subroutine should appear at the start of the subroutine. 

###### THE ORIGIN PSEUDO-OPERATION
**The ORIGIN pseudo-operation (almost always abbreviated ORG) allows the programmer to locate programs, subroutines, or data anywhere in memory.** Programs and data may be located In different areas of memory depending on the memory configuration. Startup routines. interrupt service routines. and other required programs may be scattered around memory at fixed or convenient addresses. 

**The assembler maintains a Location Counter (comparable to the computer's Program Counter) which contains the location in memory at which the next byte of object code generated by** 

**the assembler will reside when the program is loaded.** An ORG pseudo-operation causes the assembler to place a new value Into the Location Counter. much as a Jump Instruction causes the CPU to place a new value Into the Program Counter. The output from the assembler must not only contain instructions and data. but must also Indicate to the loader program where In memory it should place the instructions and data. 

Microprocessor programs often contain several ORIGIN statements for the following purposes: 

|Reset (startup) address|Main program|
|---|---|
|Interrupt service addresses|Subroutines|
|Trap addresses|Memory addresses for|
|RAM storage|Input/output deVices|
|Memory stack|or speCial functions|

Still other ORIGIN statements may allow room for later Insertions. place tables or data in memory. or assign vacant RAM space for data buffers. Program and data memory In microcomputers may occupy widely scattered addresses to simplify the hardware. 

###### Typical ORIGIN statements are:
|ORG
RESET
ORG
1000|
|---|
|ORG
INT3|

Some assemblers assume an Origin of zero if the programmer does not put an ORG statement at the start of the program. The convenience is slight: we recommend the inclUSion of an ORG statement to avoid confusion. 

###### THE RESERVE PSEUDO-OPERATION
**The RESERVE pseudo-operation allows the programmer to ALLOCATING allocate RAM for various purposes such as data tables, temRAM porary storage, indirect addresses, a Stack, etc.** 

**2-7**

---

<!-- page:35 -->
**Using the RESERVE pseudo-operation, you assign a name to the memory area and declare the number of locations to be assigned.** Here are some examples: 

|NOKEY|RESERVE|1|
|---|---|---|
|TEMP|RESERVE|50|
|VOLTG|RESERVE|80|
|BUFR|RESERVE|100|

You can use the RESERVE pseudo-operation to reserve memory locations in program memory or in data memory: however the nature of the RESERVE pseudo-operation is more meaningful when applied to data memory. 

In reality, all the RESERVE pseudo-operation does is Increase the assembler's Location Counter by the amount declared In the operand field. The assembler does not actually produce any oblect code. 

###### Note the following features of RESERVE:
- 1) The label of the RESERVE pseudo-operation IS assigned the value of the first address reserved. For example, the sequence: 

||ORG|3000|
|---|---|---|
|BUFl|RESERVE|100|
|BUF2|RESERVE|50|
|VOLTS|RESERVE|5|

assigns to the label BUFl the value 3000, to BUF2 3100, and to VOLTS 3150. 

- 2) You must specify the number of locations to be reserved. There IS no default case. 

- 3) No data IS placed into the reserved locations. Any data that by chance, may be In these locations will be left there. 

**Some assemblers allow the programmer to place initial** 

**values in RAM. We strongly recommend that you do not use this feature** - it assumes that the program (along with 

|**INITIALIZING**
**RAM**|
|---|

the initial values) will be loaded from an external deVice (e.g., paper tape or floppy disk) each time it IS run. Most microprocessor programs, on the other hand, reSide In nonvolatile ROM and start when power comes on. The RAM In such situations does not retain its contents, nor IS It reloaded. Always include instructions to Initialize the RAM In your program. 

###### LINKING PSEUDO-OPERATIONS
**We often want statements in one program or subroutine to EXTERNAL use names that are defined elsewhere. Such names are called REFERENCES external references;** a special linker program IS necessary to actually fill in the external values and determine if any names are undefined or doubly defined. 

**The pseudo-operation EXTERNAL, usually abbreviated EXT, signifies that the name is defined elsewhere.** 

**The pseudo-operation ENTRY, usually abbreviated ENT, signifies that the name is available for use elsewhere,** I.e., It is defined In thiS program. 

The precise way in which linking pseudo-operations are Implemented vanes greatly from assembler to assembler. We will not refer to such **pseudo-operations** again, but they **are very useful in actual applications.** 

###### HOUSEKEEPING PSEUDO-OPERATIONS
**There are various housekeeping pseudo-operations, which affect the operation of** 

**2-8**

---

<!-- page:36 -->
**the assembler and its program listing rather than the output program itself. Common housekeeping pseudo-operations include:** 

- 1) END. which marks the end of the assembly language source program. 

- 2) LIST. which tells the assembler to print the source program. Some assemblers allow such variations as NO LIST or LIST SYMBOL TABLE to avoid long. repetitive listIngs. 

- 3) NAME or TITLE. which prints a name at the top of each page of the listing. 

- 4) P.AGE or SPACE. which skips to the next page or next line. respectively. and Improves the appearance of the listing. making It easier to read. 

- 5) PUNCH. which transfers subsequent object code to the paper tape punch. This pseudo-operation may In some cases be the default option and therefore unnecessary. 

###### LABelS WITH PSEUDO-OPERATIONS
**Users often wonder if or when they can assign a label to a pseudo-operation. These are our recommendations:** 

- 1) All EQUATE pseudo-operations must have labels: they do not make any sense otherwise. since their purpose IS to define the meaning of the labels. 

- 2) DATA and RESERVE pseudo-operations usually have labels. The label identifies the first memory location used or assigned. 

- 3) Other pseudo-operations should not have labels. Some assemblers allow other pseudo-operations to have labels. but the meaning of the labels vanes. We recommend that you aVOid thiS practice. 

###### ADDRESSES AND THE OPERAND FIELD
**Most assemblers allow the programmer a lot of freedom in describing the contents of the Operand Address field. But remember, the assembler has built-in names for registers and instructions and may have other built-in** ... na,;;m~e_s;..' **__.....** 

**Some common options for the operand field are:** 

###### 1) Decimal numbers
**DECIMAL DATA OR ADDRESSES** 

Most assemblers assume all numbers to be deCimal unless they are marked otherwise. So: 

ADD 100 

means "add the contents of memory location 100 deCimal to the contents of the Accumulator" 

**2) Other number systems OTHER NUMBER** Most assemblers will also accept binary. octal. or hexadeCimal en- **SYSTEMS** 

Most assemblers will also accept binary. octal. or hexadeCimal entries. But you must identify these number systems In some way. e.g.. by preceding or follOWing the number with an Identifying character or letter. Here are some common Identifiers: 

- B or % for binary 

- O. Q. C or @ for octal (we aVOid 0 because of the confusion with zero). H or $ for hexadeCimal 

o for decimal. D may be omitted: it is the default case. 

**2-9**

---

<!-- page:37 -->
Assemblers generally require hexadecimal numbers to start with a decimal digit (e.g.. OA36 Instead of A36) In order to distinguish between numbers and names or labels. It is good practice to enter numbers in the base in which their meaning is the clearestI.e.. decimal constants in deCimal: addresses and BCD numbers In hexadecimal: maskIng patterns or bit outputs In binary if they are short and in hexadecimal if they are long. 

###### 3) Symbolic names
Names can appear in the operand field: they will be treated as the data that they represent. But remember. **there is a difference between data and addresses.** The sequence: 

FIVE EQU 5 ADD FIVE 

will add the contents of memory location 5 (not necessarily the number 5) to the contents of the Accumulator. 

###### 4) The current value of the location counter (usually referred to as • or $).
This IS useful mainly In Jump instructions: for example: 

JUMP $+6 

causes a Jump to the memory localion six words beyond the word that contains the first byte of the JUMP instruction: 

<!-- Start of picture text -->
Memory
$ + 6 code stored here
t----il} JUMP
6 locations
Jump here
<!-- End of picture text -->

Most microprocessors have many two and three-word Instructions. Thus. you will have difficulty determining exactly how far apart two assembly language statements are. Therefore. using offsets from the Location Counter frequently results in errors that you can avoid if you use labels. 

###### 5) Character codes
Most assemblers allow text to be entered as .ASCII strings, Such strings may be surrounded either With Single or double quotation marks: strings may also use a beginning or ending symbol such as A or C, A few assemblers also permit EBCDIC strings, 

**ASCII CHARACTERS** 

We recommend that you use character strings for all text. It Improves the clarity and readability of the program. 

###### 6) Combinations of 1) through 5) with arithmetic, logical, or special operators.
Almost all assemblers allow simple arithmetic combinations such as START+l, Some assemblers also permit multiplication. divlsion. logical functions. shifts. etc, These are referred to as expressions, Note that the assembler evaluates expressions at assembly 

**ARITHMETIC AND LOGICAL EXPRESSIONS** 

time. Even though an expression In the operand field may Involve multiplication. you 

**2-10**

---

<!-- page:38 -->
may not be able to use multiplication In the logic of your own program - unless YOU write a subroutine for that specific purpose. 

Assemblers vary In what expressions they accept and how they Interpret them. Complex expressions make a program difficult to read and understand. 

We have made some recommendations dUring this section but will repeat them and add others here. In general, **the user should emphasize clarity and simplicity.** There IS no payoff for being an expert in the intricacies of assemblers or in having the most complex expression on the block. **We suggest the following approach:** 

- 1) Use the clearest number system or character code for data. Masks and BCD numbers in decimal. ASCII characters in octal. or ordinary numerical constants In hexadecimal serve no purpose and therefore should not be used. 

- 2) Remember to distinguish data and addresses. 

- 3) Don't use offsets from the Location Counter. 

- 4) Keep expressions simple and obvious. Don't rely on obscure features of the assembler. 

###### CONDITIONAL ASSEMBLY
**Some assemblers allow you to include or exclude parts of the source program. depending on conditions existing at assembly time. This is called conditional assembly;** It gives the assembler some of the flexibility of a compiler. **Most microcomputer assemblers have limited capabilities for conditional assembly. A usual form is:** 

IF COND 

.CONDITIONAL PROGRAM 

ENDIF 

If the expression COND IS true at assembly time, the instructions between IF and ENDIF (two pseudo-operations) are Included in the program. 

**Typical uses of conditional assembly are:** 

- 1) To include or exclude extra variables. 

- 2) To place diagnostics or special conditions in test runs. 

- 3) To allow data of various bit lengths. 

- 4) To create specialized versions of a common program. 

Unfortunately, conditional assembly tends to clutter programs and make them difficult to read. Use conditional assembly only if It is necessary. 

###### MACROS
**DEFINING A SEQUENCE OF INSTRUCTIONS** 

You will often find that particular sequences of instructions oc- **DEFINING A** cur many times in a source program. Repeated instruction se- **SEQUENCE OF** quences may reflect the needs of your program logic, or they **INSTRUCTIONS** may be compensating for deficiencies in your microprocessor's instruction set. You can avoid repeatedly writing out the same instruction sequence by uSing a macro. 

**Macros allow you to assign a name to an instruction sequence. You then use the macro name in your source program instead of the repeated instruction sequence.** 

**2-11**

---

<!-- page:39 -->
**The assembler will replace the macro name with** the, appropriate **sequence of instructions.** This may be illustrated as follows: 

<!-- Start of picture text -->
Source Program Object Program
MAC' MACRO (macro definitloni
instruction M 1 }
instruction M2 ---------------.
instruction M3
ENDM (end of macro definition!
instructIon P1 (ma,n programl } -+ ... instruction Pl
instructIon P2 Instruction P2
Instruction P3 { Instruction P3
Instruction M1
MAC' ------------------t'''----" - Instruction M2
I instruction M3
instruction P4 } instruction P4
tnstrucliOn P5 instruction P5
instruction P6 --------------+---t~ Instruction P6
instruction P7 { instruction P7
Instruction M1
MAC'  -----------------f""---t.... instruction M2
{ Instruction M3
instruction PB instruction pa
instruction P9 - { Instruction P9
Instruction M1
.. instruction M2
MAC1 ------------------'......--1_
{ instruction M3
instruction P10 l ... instruction P10
instruction P11 i ... { instruction  Pl1
• •• • •
<!-- End of picture text -->

Macros are not the same as subroutines. A subroutine occurs once in a program. and program execution branches to the subroutine. A macro is expanded to an actual instruction sequence each time the macro occurs: thus a macro does not cause any branching. 

###### Macros have the following advantages:
|**ADVANTAGES**
**OF MACROS**|
|---|

- 1) Shorter source programs. 2) Better program documentation. 3) Use of debugged instruction sequences - once the macro has been debugged. you are sure of an error-free Instruction sequence every time you use the macro. 

- 4) EaSier changes. Change the macro definition and the assembler makes the change for you every time the macro is used. 

- 5) InclUSion of commands. keywords. or other computer instructions In the basic instruction set. You use the macro as an extension of your Instruction set. 

The disadvantages of macros are: 

- **DISADVANTAGES** 

- 1) Repetition of the same instruction sequences since the **OF MACROS** macro IS expanded every time It IS used. 

2-12

---

<!-- page:40 -->
- 2) A single macro may create a lot of instructions. 

- 3) Lack of standardization that may make the program difficult to read and understand. 

- 4) 

One problem IS that variables used In a macro are known only within it (i.e.. they are local rather than globall. This can often create a great deal of confusion without any gain In return. You should be aware of this problem when using macros. 

**LOCAL OR GLOBAL VARIABLES** 

###### COMMENTS
**All assemblers allow you to place comments in a source program. Comments have no effect on the object code. but they help you to read. understand. and document the program. Good commenting is an essential part of writing assembly language programs; without comments. programs are very difficult to understand.** 

- **We will discuss commenting along with documentation in a COMMENTING later chapter. but here are some guidelines: TECHNIQUES** 

- 1) Use comments to tell what the program IS doing, not what instructions do, Comments should say things like "IS TEMPERATURE ABOVE L1MIT?", "LINE FEED TO TTY". or "EXAMINE LOAD SWITCH" 

   - Comments should not say things like "ADD 1 TO ACCUMULATOR" "JUMP TO START", or "LOOK AT CARRY" You should describe how the program IS affecting the system: internal effects on the CPU are seldom of any Interest. 

- 2) Keep comments brief and to the POint. Details should be available elsewhere in the documentation, 

- 3) Comment all key POints. 

- 4) Do not comment standard instructions or sequences that change counters and pointers: pay special attention to Instructions that may not have an obvious meanIng, 

- 5) Do not use obscure abbreviations. 

- 6) Make the comments neat and readable. 

- 7) Comment all definitions, describing their purposes. Also mark all tables and data storage areas. 

- 8) Comment sections of the program as well as individual instructions. 

- 9) Be consistent in your terminology, You can (should) be repetitive: you do not need to consult a thesaurus, 

- 10) Leave yourself notes at points which you find confusing, e.g.. "REMEMBER CARRY WAS SET BY LAST INSTRUCTION" You may drop these In the final documentation. 

A well-commented program is easy to work with. You will recover the time spent In commenting many times over. We will try to show good commenting style In the programming examples, although we often over-comment for instructional purposes. 

**2-13**

---

<!-- page:41 -->
###### TYPES Of ASSEMBLERS 

Although all assemblers perform the same tasks, their implementations vary greatly. We will not try to describe all the existing types of assemblers; we will merely define the terms and indicate some of the choices. 

A cross-assembler is an assembler that runs on a computer 

other than the one for which it assembles object programs. 

The computer on which the cross-assembler runs IS typically a large computer with extensive software support and fast peripherals - such as an IBM 360 or 370. a Univac 1108. or a Burroughs 6700. The computer for which the cross-assembler assembles programs is typically a microcomputer like the Z80 or MC6800. Most cross-assemblers are written in FORTRAN so that they are portarb..;le;... ., 

A self-assembler or resident assembler is an assembler that runs on the computer for which It assembles programs. The self-assembler will require some memory and peripherals. and it may run qUite slowly. 

A macroassembler is an assembler that allows you to define sequences of instructions as macros. 

A microassembler is an assembler used to write the microprograms that define the instruction set of a computer. Microprogramming has nothing specifically to do with microcomputers. 

MACROASSEMBLER MICROASSEMBLER 

A meta-assembler is an assembler that can handle many different instruction sets. The user must define the particular instruction set being used. 

A one-pass assembler is an assembler that goes through the assembly language program only once. Such an assembler must have some way of resolving forward references. e.g.. Jump instructions which use labels that appear later In the source program. I.e.. that have not yet been defi ned. 

A two-pass assembler is an assembler that goes through the assembly language source program twice. The first time the assembler simply collects and defines all the symbols; the 

TWO-PASS ASSEMBLER 

second time it replaces the references with the actual definitions. A two-pass assembler solves most of the forward reference problems. However, macro expansion and conditional assembly can cause problems. On some large machines seven or more passes are needed to insure that all forward references are resolvable. A two-pass assembler may be quite slow if no backup storage !like a floppy diskl is available; then the assembler must physically read the program twice from a slow input medium !like a teletypewriter paper tape readerl. Most microprocessorbased assemblers require two passes. 

###### ERRORS 

Assemblers normally provide error messages, often consisting of a single coded letter. Some typical errors are: 

- 1) Undefined name (often a misspelling or an omitted definition!. 

- 2) Illegal character (e.g .. a 2 in a binary number!. 

2-14

---

<!-- page:42 -->
- 3) Illegal format (wrong delimiter or Incorrect operands), 

- 4) Invalid expression (e.g .. two operators in a row!. 

- 5) Illegal value (usually too large). 

- 6) Missing operand. 

- 7) Double definition (Le.. two different values assigned to one name!. 

- 8) Illegal label (e.g.. a label on a pseudo-operation that cannot have one!. 

- 9) Missing label. 

- 10) Undefined operation code. 

In interpreting assembler errors. you must remember that the assembler may get off on the wrong track if It finds a stray letter. an extra space. or Incorrect punctuation. Many assemblers will then proceed to misinterpret the succeeding instructions and produce meaningless error messages. Always look at the first error very carefully: subsequent ones may depend on it. Caution and consistent adherence to standard formats will eliminate many annoying mistakes. 

###### LOADERS
The loader IS the program which actually takes the output (oblect codel from the assembler and places it in memory. Loaders range from the very Simple to the very complex. We will describe a few different types. 

**A bootstrap loader is a program that uses its own first few inBOOTSTRAP structions to load the rest of itself or another loader program LOADER** 

**into memory.** The bootstrap loader may be In ROM. or you may 

have to enter it into the computer memory using front panel switches. The assembler may place a bootstrap loader at the start of the obJect program that It produces. 

**A relocating loader can load programs anywhere in** memory. It **RELOCATING** typically loads each program into the memory space Immediately **LOADER** following that used by the prevIous program. The programs. 

however. must themselves be capable of being moved around In thiS way. I.e.. they must be relocatable. An absolute loader. in contrast. will always place the programs in the same area of memory. 

**A linking loader loads programs and subroutines that have** 

**been separately assembled; it resolves external references -** 

that is. an instruction In one module that refers to a label In 

another module. Object programs loaded by a linking loader must be created by an assembler that permits and marks external references. 

An alternative approach IS to separate the linking and loading 

functions and have the linking performed by a program called a link editor. 

**2-15**

---

<!-- page:43 -->
###### REFERENCES
A complete monograph on macros IS M. Campbell-Kelly. An Introduction to Macros. American Elsevier. New York. 1973. 

Microprogramming IS described conceptually in An Introduction to Microcomputers: Volume 1 - Basic Concepts. Chapter 4. A more technical description IS in A.K. Agrawala and T.G. Rauscher. Foundations of Microprogramming. AcademiC Press. New York. 1976. 

You can find more detailed desCriptions of assemblers and loaders In D.W. Barron. "Assemblers and Loaders". American Elsevier. New York. 1972 and In C.W. Gear. Computer Organization and Programming. McGraw-HilI. New York. 1974. 

**2-16**

---

<!-- page:44 -->
#### Chapter 3 THE zao ASSEMBLY LANGUAGE INSTRUCTION SET
**We are now ready to start writing assembly language programs. We begin in this chapter by defining the individual instructions of the zao assembly language instruction set, plus the syntax rules of the Zilog assembler.** 

**We do not discuss any aspects of microcomputer hardware,** signals. interfaces. or CPU architecture in this book. This information IS described in detail In An Introduction to Microcomputers: Volume 2 -Some Real Microprocessors and Volume 3 -Some Real Support Devices. while zao Programming for Logic Design discusses assembly language as an extension of digital logic. In this book. **we look at programming techniques from the assembly language programmer's viewpoint, where pins and signals are irrelevant and there are no important differences between a minicomputer and a microcomputer.** 

Interrupts. direct memory access. and the Stack architecture for the zao will be described In later chapters of this book. In conjunction With assembly language programming discussions of the same subjects. 

This chapter contains a detailed definition of each assemblv language instruction. These definitions are Identical to those found In Chapter 6 of zao Programming for Logic Design. 

The detailed description of individual instructions IS preceded by a general discussion of the zao instruction set that divides instructions Into those which are commonly used. Infrequently used. and rarely used. If you are an experienced assembly language programmer. this categorization is not particularly Important - and. depending on your own programming prejudices. It may not even be accurate. If you are a novice assembly language programmer. we recommend that you begin by writing programs using only instructions in the "commonly used" category. Once you have mastered the concepts of assembly language programming. you may examine other instructions and use them where appropriate. 

**3-'**

---

<!-- page:45 -->
###### CPU REGISTERS AND STATUS FLAGS
**The CPU registers and status flags for the** **_l80_ may be illustrated as follows:** 

<!-- Start of picture text -->
S ign
Zero
Auxiliary Carry
,...--- Panty I  Overflow
- Subtract
Carry
I
II r
s  I  z , lAd IPlol N  I c Flags
A Accumulator
B C
} Secondarv Data Counters
secondarv{ 0 E
Accumulators
H L Primary Data Counter
s', Z', lAd IP/o,1 N' , C' Alternate Flags
A' Alternate Accumulator
B' C' Alternate Secondary
Secondary Alternate { 0' E' } Data Counters
Accumulators . H' L' Alternate Primary Data Counter
SP Stack Pointer
PC Program Counter
IX I ndex Register
IY I ndex Register
I I I nterrupt Vector Register
I R Refresh Register
<!-- End of picture text -->

**The Accumulator is the primary source and destination for one-operand and twooperand instructions.** For example, the shortest and fastest data transfers between the CPU and I/O devices are performed through the Accumulator, In addition, more Memory Reference instructions _move_ data between the Accumulator and memory than between any other register and memory, All 8-blt arithmetic and Boolean instructions take one of the operands from the Accumulator and return the result to the Accumulator. An instruction must therefore **load the Accumulator before the** **_l80_ can perform any 8- bit arithmetic or Boolean operations.** 

**The B. C. D. E. H. and L registers are all secondary registers.** Data stored in _anv_ of these SIX registers may be accessed with equal ease; such data can be _moved_ to any other register or can be used as the second operand In two-operand instructions, 

There are, however, some important differences In the functions of Registers B, C, D, E, H, and L. 

**Registers Hand L are the primary Data Pointer for the** **_l80._** That IS to say, you will normally use these two registers to hold the 16-blt memory address of data being accessed, Data may be transferred between any registers and the memory location addressed by Hand L. Since HL IS the pnmary Data Pointer, it often takes fewer bytes of oblect code and less instruction cycles to perform operations with it. The Z80 programmer should try to address data memory _via_ Registers Hand L whenever possible, 

**Within your program logic. always reserve Registers Hand L to hold a data memoryaddress.** 

**3-2**

---

<!-- page:46 -->
**Registers B, C, 0, and E provide secondary data storage;** frequently. the second operand for two-operand instructions is stored In one of these four registers. (The first operand is stored in the Accumulator. which IS also the destination for the result.) 

There are **a limited number of instructions** that **treat Registers Band C, or 0 and E, as 16-bit Data Pointers.** But these Instructions move data between memory and the Accumulator only. 

**In your program logic you should normally use Registers B, C, 0, and E as temporary storage for data or addresses.** 

**Registers IX and IV are index registers.** They proyide a limited Indexing capability of the type described in An Introduction to Microcomputers: Volume 1 for short instructions. 

**The alternate registers f', A', B', C', 0', E', H', and L' provide a duplicate set of general purpose registers. Just two single-byte Exchange instructions select and deselect all alternate registers;** one Instruction exchanges AF and the alternate AF' as a register pair. and one instruction exchanges BC. DE. and HL With the alternate BC', DE'. and HL' Once selected. all subsequent register operations are performed on the active set until the next exchange selects the inactive set. **The alternate registers can be reserved for use when a fast interrupt response is required.** Or. they may be used in any desired way by the programmer. 

**There are a number of instructions that handle 16 bits of data at a time. These instructions refer to pairs of CPU registers as follows:** 

|F|and|A|
|---|---|---|
|B|and|C|
|D|and|E|
|H|and|L|
|F'|and|A'|
|B'|and|C'|
|D'|and|E'|
|H'
|and|L'
|
|'-v-'||'-v-'|
|High-||Low-|
|order||order|
|byte||byte|

The combination of the Accumulator and flags. treated as a 16-blt unit. is used only for Stack operations and alternate register switches. ArithmetiC operations access Band C. D and E. or Hand L as 16-bit data units. 

**The Carry status flag holds carries out of the most significant bit in any arithmetic operation.** The Carry flag IS also Included in Shift instructions: It IS reset by Boolean instructions. 

**The Subtract flag is designed for internal use** during deCimal adjust operations. This flag is set to 1 for all Subtract instructions and reset to 0 for all Add Instructions. 

**The Parity/Overflow flag is a multiple use flag, depending on the operation being performed. for arithmetic operations, it is an overflow flag. for input, rotate, and Boolean operations, it is a parity flag, with 1 = even parity and 0 = odd parity.** During block transfer and search operations. It remains set until the byte counter decrements to zero: then it is reset to zero. It IS also set to the current state of the Interrupt enable flip-flop (JFF2) when a LD A.l or LD A.R instruction IS executed. 

**The Zero flag is set to 1 when any arithmetic or Boolean operation generates a zero result. The Zero status is set to 0 when such an operation generates a nonzero result.** 

**3-3**

---

<!-- page:47 -->
**The Sign status flag acquires the value of the most significant bit of the result following the execution of any arithmetic or Boolean instruction.** 

**The Auxiliary Carry status flag holds any carry from bit 3 to 4 resulting from the execution of an arithmetic instruction.** The purpose of this status flag IS to simplify Binary-Coded-Decimal (BCD) operations; this IS the standard use of an Auxiliary Carry status flag as described In An Introduction to Microcomputers; Volume 1. Chapter 3. 

All of the above status flags keep their current value until an instruction that modifies them IS executed. Merely changing the value of the Accumulator will not necessarily change the value of the status flags. For example, if the Zero flag IS set. and a load Immediate to the Accumulator is executed, that causes the Accumulator to acquire a nonzero value; the value of the Zero flag remains unchanged. 

**The 16-bit Stack Pointer allows you to implement a Stack anywhere in addressable memory.** The size of the Stack IS limited only by the amount of addressable memory present. In reality you will rarely use more than 256 bytes of memory for your Stack. You should use the Stack for accessing subroutines and processing interrupts. Do not use the Stack to pass parameters to subroutines. This IS not very efficient Within the limitations of the zao instruction set. The zao Stack IS started at ItS highest address. A Push decrements the Stack POinter contents; a Pop Increments the Stack POinter contents. 

**The Interrupt Vector register and the Refresh register are special-purpose registers not normally used by the programmer.** 

The Interrupt Vector register IS used to store the page address of an Interrupt response routine; the location on the page IS prOVided by the Interrupting device. This scheme allows the address of the Interrupt response routine to be changed while still providing a very fast response time for the interrupting device. 

The Refresh register contains a memory refresh counter In the low-order seven bits. This counter IS Incremented automatically after each Instruction fetch and prOVides the next refresh address for dynamic memories. The high-order bit of the Refresh register will remain set or reset. depending on how it was loaded at the last LD R,A instruction. 

###### ZSO MEMORY ADDRESSING MODES
**The zao provides extensive addressing modes. These include:** 

- Implied 

- **Implied Block Transfer with Auto-Increment/Decrement** 

- **Implied Stack** 

- **Indexed** 

- **Direct** 

- **Program Relative** 

- **Base Page** 

- **Register Indirect** 

- **Immediate** 

**3-4**

---

<!-- page:48 -->
###### Implied
**In implied memory addressing. the Hand L registers hold the address of the memory location being accessed.** Data may be moved between the Identified memory location and anyone of the seven CPU registers A. B. C. D, E. H, or L. For example, the instruction 

LD C,(HL) 

loads the C register with the contents of the memory location currently pOinted to by HL. This IS illustrated as follows: 

<!-- Start of picture text -->
S ZACP/ON c Data
FD I I I Cl Memory
A r yy q
B.C
D,E
H.L PP qq P t
SP
,.
PC mmmm ~mmmm+' Program
IX ....... Memory
IY
I I 4E m mmm
R I mmmm+l
mmmm+2
mmmm+3
LD C. (HLI ~
~
76543210
~
Load Implied Via HL
L[T
C RegIster
<!-- End of picture text -->

3-5

---

<!-- page:49 -->
**A limited number of instructions use Registers Band C or D and E as the Data Pointer.** These instructions move data between the Accumulator and the memory location addressed by Registers Band C or Registers D and E. The Instruction 

LD (BCl.A 

stores the contents of A Into the memory location currently addressed by Register Pair Be. This is illustrated as follows: 

<!-- Start of picture text -->
SZACPONC Data
I I ! I I f I Memory
A yy ppqq
D.E S.C pp qql II
H.L
SP ...  .r - 1
PC mmmm ~mmmm+l Program
IX Memory
IY
I I 02 mmmm
A I mmmm+l
mmmm+2
mmmm+3
~
LD (BCIA
~
A ..._ ...._ ...
r., 6 54 3 2 1 0-----
" ~
T -./ store Implied from A via Be
<!-- End of picture text -->

**3-6**

---

<!-- page:50 -->
###### Implied Block Transfer With Auto-Increment/Decrement 

Block Transfer and Search instructions operate on a block of data whose size is set by the programmer as the contents of the BC register pair. In this form of addressing. a byte of data is moved from the memory location addressed by HL to the memory location addressed by DE; then HL and DE are incremented and BC is decremented. Data transfer continues until BC reaches zero. at which point the instruction is terminated. Variations include allowing other instructions to follow each data transfer. with the programmer supplying the loopback; auto-decrementing HL and DE instead of auto-incrementing; and a complementary set of Block Search instructions that compare the memory byte addressed by HL with the contents of the A register. setting a flag if a match is found. 

The Load. Increment. and Repeat instruction 

LDIR 

IS illustrated as follows: 

<!-- Start of picture text -->
Set if BC- 1."& 0 .eset otherwise
S Z AcPYON C
FO:m{(]IJ
A
B.C tt uu
O.E rr ss
.L pp qq
SP
PC mmmm Program
IX mory
IV
I ED mmmm
R 80 mmmm+ 1
mmmm+2
mmmrri+3
~
<!-- End of picture text -->

<!-- Start of picture text -->
t-++-+'""i~1-"'"+-0+:~}Load. Increment. and Repeat instruction
<!-- End of picture text -->

A similar group of Input/Output instructions is provided. allowing a block of data to be input or output between memory and an I/O device. The I/O port number IS taken as the contents of the C register. with the single B register used as the byte counter. Memory is addressed by HL. 

3-7

---

<!-- page:51 -->
###### Implied Stack 

Since the Stack is part of ReadlWrite memory, we must consider Stack Instructions as Memory Reference Instructions. Push and Pop instructions move two bytes of data between a register pair and the addressed Stack Pointer location, i.e.. current topof-stack. The ZSO Stack address IS decremented with each Push and Incremented with each Pop. The instruction 

<!-- Start of picture text -->
PUSH DE
<!-- End of picture text -->

is illustrated as follows: 

<!-- Start of picture text -->
S ZAcP/ON C Data
F Memory
no ! D
C qq ssss - 2
A - pp ssss - 1
B.C ssss
D.E pp qq U ssss-2 :)
H.L
SP SSSS
PC mmmm f#~ ---:I  ... -, . ..,:mmm + 0 1 Program
IX Memory
IV
I • 05 mmmm
R I mmmm+l
. mmmm+2
mmmm+3
PUSH DE ~
LZ_
76543210
~~I'IOlqOlqOI1_! __
- PUSH Instruction
Register Pair DE
<!-- End of picture text -->

3-8

---

<!-- page:52 -->
**The zao also has instructions that exchange the two top-of-stack bytes with a 16-bit register** - HL or one of the two Index registers. The instruction 

EX (SPl.HL 

IS illustrated as follows: 

<!-- Start of picture text -->
S Z AC Pia N C
Data
FI ! I ! ! I I Memory
A qq ssss
B.C pp ssss  + 1
D.E K II' ssss  +  2
H.L xx yy
SP ssss
PC mmmm __ -~mmm+:V Program
IX Memory
IY
I I E3 mmmm
R mmmm+ 1
mmmm+2
mmmm+3
~
<!-- End of picture text -->

**3-9**

---

<!-- page:53 -->
###### Indexed
**The zao has two 16-bit index registers, called IX and IV.** They may be used Interchangeably. All memory reference operations for which (HL) can be specified can alternatively be specified as an indexed operation. The difference between implied addressing uSing HL and indexed addressing uSing IX and IY is that **the index operand includes a displacement value that is added to the index** address. In the instruction 

ADD A.(IX+40H) 

the memory address IS the sum of the contents of the IX register and 4016' This may be illustrated as follows: 

<!-- Start of picture text -->
S ZAc;P/ON C Data
F~
ppqq
A xx ~ -, xx+yy t:=:=:J•
B.C •• •
D.E ... VY 40
H.L ippqqi
SP
PC mmmm ~mmm+.D Program
IX ppqq '- -- - Memory
IY
I • 00 mmm m
R I 8~ mmmm+l
~pqq+~ 40 mmmm+2
.J- mmmm+3
ADO A.UX + 40)
':T__.._
r ~,
16543210
1 0 1 1 0 1 } Add to A Indexed by IX Instruction
0000110
o 0 1 0 1 0 0 0 Displacement
<!-- End of picture text -->

3-10

---

<!-- page:54 -->
###### Direct
**Direct addressing can be used to load the Accumulator with any 8-bit value from** memory. load **Be. DE. HL. SP.IX. or IV** with any **16-bitmemory value.** and jump **or call subroutines direct at any memory location.** The 16-blt direct address is stored in the last two bytes of the instruction, In low-byte high-byte order (this IS the reverse of the standard high-low scheme), 

The instruction 

LD A,(NETX) 

loads the A register with the contents of the memory location addressed by the label NETX, The instruction 

LD HL.(1 FFH) 

loads the L register With the contents of memory location 01FF 16 and the H register with the contents of memory location 020016, ThiS may be illustrated as follows: 

<!-- Start of picture text -->
S Z AcP/ON C Data
F L I i I I I I Memory
A yy 01FF
S,C xx 0200
D,E • ,
H,L xx yy
SP -
PC mmmm " --~mmm+~ Program
IX Memory
IV
I I 2A mmmm
R I j FF mmmm+ 1
1 01 mmmm+2
1-"";';"---1 mmmm + 3
LD HL,(1FFH)
7 6 543 2 1 0
0 0 1 0 1 0 1 0 Load HL Direct Instruction
1 1 1 1 1 1 1 1 Direct address - low byte
0 0 0 0 0 0 0 1 Direct address - High byte
<!-- End of picture text -->

**The direct Jump instructions provide jumps and jumps-to-subroutines. both unconditional and conditional.** These are all 3-byte instructions, with the direct address stored in the second and third bytes of the Instruction, as shown above for Load Direct. 

There are three additional addreSSing modes used by Z80 8ranch instructions: program relative, base page, and register Indirect. In general, they are shorter and/or faster than direct Jumps but may have more limited addreSSing capabilities. 

3-11

---

<!-- page:55 -->
###### Program Relative
**Jump Relative instructions provide program relative addressing in the range -126, +129 bytes** from the first byte of the Program Relative instruction. These instructions are all 2-byte instructions, with the signed displacement value stored In the second byte of the instruction. **There are unconditional and conditional relative jumps, as well as a Decrement and Jump If Not Zero instruction (DJNZ) that facilitates loop control.** 

Given the instruction 

###### JR SRCH 

assume that SRCH is a label addressing a location 5A16 bytes up In memory from the JR op-code byte. The operation may be illustrated as follows: 

<!-- Start of picture text -->
S ZACP/ON c
Data
FI I ! ! I I I
A
s.c
D,E
H.l ~
SP ~mmmm+
PC mmmm :::;;;a: 5A Program
IX Memory
IY
I I 18 mmmm
1
R I 5A mmmm+l
mmmm+2
mmmm+3
-'-
JR SRCH
~++~-+~t-~+~ Jump Relative instruction
1I-.l-..I.....l....I._I-.l--'-O.... Displacement
<!-- End of picture text -->

3-12

---

<!-- page:56 -->
###### Base Page
The Z80 has a **modified base page addressing** mode for the Restart instruction. This IS a special Call instruction that **allows a single-byte instruction to jump to one of eight subroutines located at specific points in lower core.** The effective address IS calculated from a 3-bit code stored in the instruction. as follows: 

|Lower Core Address|3-Bit Code|
|---|---|
|OOH
|000
|
|08H|001|
|10H
|010
|
|18H|011|
|20H|100
|
|28H|101
|
|30H|110
|
|38H|111|

The decoded address value is loaded into the low-order bvte of the Program Counter; the high-order byte of the Program Counter IS set to zero. For example. the instruction 

RST OOH 

IS illustrated as follows: 

<!-- Start of picture text -->
Data
I I I I Memory
• mm+1 ssss-2
A It-_m_m_.... 5555 - 1
S.C D.E -+ --I .>.. r ::::_ 2) t-----I ssSS
H.l SP ~~-----_Il"'c5555 __~~-/:. . . . .. ....., _ ~
pcl------~m".:m:;;;m~m~-----r~mmm +y- Program
~ I Memory
'r : l.( :: ~r.....---'......-...:C;.;.7--t  ::::  + 1
t----I mmmm + 2
t----I mmmm + 3
RST OOH
~
76543210
~
Restart instruction
4T Address code
<!-- End of picture text -->

3-13

---

<!-- page:57 -->
###### Register Indirect 

In standard indirect addressing. a memory location contains the effective address. and the instruction specifies the address of the memory location containing the effective address. In register indirect addressing. a register contains the effective address. and the instruction specifies which of the registers contains the effective address. Note that for a Load. for Instance. this IS Just another way of describing Implied addressing. However. the ZSO has Jump instructions that allow a jump to the memory location whose address is contained in the specified register. This is a form of indirect addressing. and is described separately because. while most microcomputers have Implied addressing. very few have register Indirect jumps. 

The instruction 

JP (HL) 

directs that a jump IS to be taken to the memory location whose address IS contained In HL. This may be illustrated as follows: 

<!-- Start of picture text -->
S Z ACP/0 N C Data
F c:r::::o::I:D
A
B.C
D.E
H.l pp qq
~
SP
PC mmmm P Program
IX mory
IY
I I E9 mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
JP IHLl
"":;('"'"
r.";-S-l4L.-IIS - 4 "'3""--111 2 -.,......;;--
~JUmpVlaHL
<!-- End of picture text -->

3-14

---

<!-- page:58 -->
###### Immediate
Some texts Identify Immediate instructions as Memory Reference instructions. An Immediate instruction IS a 2-. 3-, or 4-byte instruction In which the last one or two bytes hold fixed data that is loaded Into a register or memory location. **The Z80 provides Immediate instructions to:** 

- **load 8-bit data into any of the 8-bit registers,** 

- **load 16-bit data into any of the register pairs or 16-bit registers,** 

- **store 8-bit data into any memory location using implied or indexed addressing, perform arithmetic and logical operations using the Accumulator and 8-bit immediate data.** 

The Instruction 

LD BC.OBCH 

loads the immediate data value BC16 Into Register Pair BC. This may be illustrated as follows: 

<!-- Start of picture text -->
S ZAcP/ON C
Data
F' I I I I I
A
B.C ~
D.E
H.L SP , - ~
PC mmmm ::;;0::-::1 mmmm + 3 Program
IX Memorv
IY
I I 01 mmmm
R I BC mmmm+l
...... 00 mmmm+2
mmmm+3
<!-- End of picture text -->

<!-- Start of picture text -->
LD BC.OBCH
76543210
~
4I~.~_"..,..,.,
'--------Regls'er Pair BC
76543210
1 0 1 Immediate data - low-order byte
o 0 Immediate data - high-order byte
<!-- End of picture text -->

**3-15**

---

<!-- page:59 -->
Table 3-1. Frequently Used InstructIOns of the zao 

|**Instruct**|**ion Code**|**Meaning**|
|---|---|---|
|ADC|A|Add with Carry to Accumulator|
|ADD||Add|
|AND||Logical AND|
|CALL|addr|Call Subroutine|
|CALL|cond,addr|Call Conditional|
|CP||Compare|
|DEC||Decrement|
|DJNZ||Decrement and Jump If Not Zero|
|IN||Input|
|INC||Increment|
|JR||Jump Relative|
|JR|cond,addr|Jump Relative Conditional|
|LD|reg,(HL)|Load Register|
|LD|A,(addr)|Load Accumulator Direct|
|LD|data|Load Immediate|
|LD|(HL),reg|Store Register|
|LD|(addrl.A|Store Accumulator Direct|
|LD|dst.src|Move Register-to-Register|
|OUT||Output|
|POP||Pop from Stack|
|PUSH||Push to Stack|
|RET||Return from Subroutine|
|RET|cond|Return Conditional|
|RLA||Rotate Accumulator Left Through Carry|
|RRA||Rotate Accumulator Right Through Carry|
|SLA||Shift Left Arithmetic|
|SRL
SUB||Shift Right Logical
Subtract|

**3·16**

---

<!-- page:60 -->
Table 3-2. Occasionally Used Instructions of the zao 

|**Instructi**|**on Code**|**Meaning**|
|---|---|---|
|BIT||Test Bit|
|CPD.CPDR||Compare. Decrement. (Repeat)|
|CPI. CPIR||Compare, Increment. (Repeat)|
|CPL||Complement Accumulator|
|DAA||Decimal Adjust Accumulator|
|01||Disable Interrupts|
|EI||Enable Interrupts|
|EX||Exchange|
|HALT||Halt|
|IND,INDR||Input. Decrement. (Repeat)|
|INI. INIR||Input. Increment. (Repeat)|
|JP|addr|Jump|
|JP|cond,addr|Jump Conditional|
|LD|A,(BC) or (DE)|Load Accumulator Secondary|
|LD|HL,(addr)|Load HL Direct|
|LD|reg.(xy+disp)|Load Register Indexed|
|LD|rp,(addr)|Load Register Pair Direct|
|LD|xy.(addr)|Load Index Register Direct|
|LD|(BC) or (DEl.A|Store Accumulator Secondary|
|LD|(addr).HL|Store HL Direct|
|LD|(xy+displ.reg|Store Register Indexed|
|LD|(addrl.rp|Store Register Pair Direct|
|LD|(addrl.xy|Store Index Register Direct|
|LD|(HU,data|Store Immediate to Memory|
|LD|(xy+displ.data|Store Immediate to Memory Indexed|
|LDD, LDDR||Load, Decrement. (Repeat)|
|LDI. LDIR||Load, Increment. (Repeat)|
|NEG||Negate (Twos Complement) Accumulator|
|NOP||No Operation|
|OR||Logical OR|
|OUTD.OTDR||Output. Decrement. (Repeat)|
|OUTI. OTIR||Output. Increment. (Repeat)|
|RES||Reset Bit|
|RETI||Return from Interrupt|
|RL||Rotate Left Through Carry|
|RLC||Rotate Left Circular|
|RLCA||Rotate Accumulator Left Circular|
|RR||Rotate Right Through Carry|
|RRC||Rotate Right Circular|
|RRCA||Rotate Accumulator Right Circular|
|SET||Set Bit|
|SRA||Shift Right Arithmetic
|
|XOR||I
Logical Exclusive OR|

**3-17**

---

<!-- page:61 -->
Table 3-3. Seldom Used Instructions of the Z80 

|**Instruct**|**ion Code**|**Meaning**|
|---|---|---|
|ADC|HL.rp|Add Register Pair with Carry to HL|
|CCF||Complement Carry Flag|
|EXX||Exchange Register Pairs and Alternatives|
|1M|n|Set Interrupt Mode|
|RETN||Return from Non-Maskable Interrupt|
|RLD||Rotate Accumulator and Memory Left Decimal|
|RRD
||Rotate Accumulator and Memory Right Decimal|
|RST||Restart|
|SBC||Subtract with Carry (Borrow)|
|SCF||Set Carry Flag|
|LD|A.I|Load Accumulator from Interrupt Vector Register|
|LD|A.R|Load Accumulator from Refresh Register|
|LD|I.A|Store Accumulator to Interrupt Vector Register|
|LD|R.A|Store Accumulator to Refresh Register|
|LD|SP.HL|Move HL to Stack Pointer|
|LD|SP.xy|Move Index Register to Stack Pointer|

###### ABBREVIATIONS
**These are the abbreviations used in this chapter:** 

A.F.B.C.D.E.H.L The 8-bit registers. A is the Accumulator and F is the Flag Word. AF'.BC'.DE'.HL' The alternate register pairs addr A 16-bit memory address x(b) Bit b of 8-blt register or memory location x cond Condition for program branching. Conditions are: NZ - Non-Zero (Z = 0) Z - Zero (Z = 1) NC - Non-carry (C = 0) C - Carry (C = 1) PO - Parity Odd (p = 0) PE - Panty Even (p = 1) P - Positive Sign (S = 0) M - NegatIVe Sign (S = 1) data An 8-blt bmary data unit data16 A 16-bit binary data unit disp An 8-blt signed binary address displacement xx(HU The high-order 8 bits of a 16-bit quantity xx I Interrupt Vector register (8 bits) IX IY The Index registers (16 bits each) label A 16-blt Instruction memory address xx(LO) The low-order 8 bits of a 16-blt quantity xx LSB Least Significant Bit (Bit 0) MSB Most Significant Bit (Bit 7) PC Program Cou nter port An 8-blt I/O port address **3-18**

---

<!-- page:62 -->
pr 

Any of the following register pairs: BC DE HL AF 

R The Refresh register (B bits) reg Any of the following registers: A B C D E H L rp Any of the following register pairs: BC DE HL SP SP Stack POinter (16 bits) xy Either one of the Index registers (IX or IY) Object Code bbb Bit number 000 (LSB) to 111 (MSB) ccc Condition Code 000 = non-zero 001 = zero 010 = no carry all = carry 100 = panty odd 101 = parity even 110 = positive sign 111 = negative sign 

ddd Destination register - same coding as rrr ppqq A 16-bit memory address rrr Register 111 = A 000 = B 001 =C 010 = D 011 = E 100 =H 101 = L sss Source register - same coding as rrr x Index register 0 = IX 1 = IY xx Register pair 00 = BC 01 = DE 10 = HL 11 = SP (rp) or AF (prl xxx Restart code (000 to 111) yy An 8-blt binary data unit YYYY A 16-blt binary data unit 

**3-19**

---

<!-- page:63 -->
Statuses 

The zao has the following status flags: C - Carry status Z - Zero status S - Sign status _PIO_ - Parity/Overflow status AC - Auxiliary Carry status N - Subtract status The following symbols are used In the status columns: X - flag IS affected by operation (blank) - flag IS not affected by operation 1 - flag is set by operation o - flag IS reset by operation U - flag IS unknown after operation P - flag shows parity status o - flag shows overflow status I - flag shows Interrupt enabled/disabled status 

[[J] Memory addressing: 1) the contents of the memory location whose address IS contained In the designated register, 2) an I/O port whose address IS contained In the designated register, 

[J 

The contents of a register or memory location, 

For example: 

[[HL]] - [[HL]] + 1 

Indicates that the contents of the memory location addressed by the contents of **HL** are incremented, whereas: 

[HL] - [HL] + 1 

Indicates that the contents of the HL register itself are incremented, 

A Logical AND 

V 

Logical OR 

-¥Logical ExclUSive-OR 

Data IS transferred In the direction' of the arrow 

Data IS exchanged between the two locations deSignated on either side of the arrows, 

**3-20**

---

<!-- page:64 -->
###### INSTRUCTiON MNEMONICS 

Table 3-4 summarizes the zao instruction set. The MNEMONIC column shows the instruction mnemonic liN, OUT, LD). The OPERAND column shows the operands, if any, used with the instruction mnemonic. 

The fixed part of an assembly language instruction is shown in UPPER CASE. The variable part !immediate data, I/O device number, register name, label or address) is shown in lower case. 

For closely related operands. each type is listed separately without repeating the mnemonic. For instance. examples of the format entry LD rp.(addrl xy,(addr) are: LD BC,(DAT21 LD IX,(MEM) 

###### INSTRUCTION OBJECT CODES 

The object code al1d instruction length in bytes are shown in Table 3-4 for each instruction variation. Table 3-5 lists the object codes in numerical order. 

For instruction bytes without variations, object codes are represented as two hexadecimal digits (e.g., 3F). 

For instruction bytes with variations in one of the two digits, the object code is shown as one 4-bit binary digit and one hexadecimal digit (e.g., 11 x 1 D) in Table 3-5. For other instruction bytes with variations, the object code is shown as eight binary digits (e.g., 01 sss001). 

###### INSTRUCTION EXECUTION TIMES 

Table 3-4 lists the instruction execution times in clock periods. Real time can be obtained by dividing the given number of clock penods by the clock frequency. For example, for an instruction that requires 7 clock penods, a 4 MHz clock will result In a 1.75 microsecond execution time. 

When two possible execution times are shown !i.e., 5/11), it indicates that the number of clock periods depends on condition flags. The first time is for "condition not met," whereas the second is for "condition met," 

###### STATUS 

The SIX status flags are stored in the Flag register (FI as follows: 

<!-- Start of picture text -->
'--t-....-if-+-t--- These bits are not used
Carry status (carry out of bit 7)
'------ Subtract status
(1 after subtract operation, 0 otherwise)
'-----__ Panty/Overflow
(for logical operations. 1 for even, 0 for odd panty.
For arithmetic. 1 for overflow)
'---------- Auxiliary Carry status (carry out of bit 3)
'------------- Zero status (l for zero, 0 for nonzero)
'-------------- Sign status (value of bit 7)
<!-- End of picture text -->

3-21

---

<!-- page:65 -->
**In the individual instruction descriptions. the effect of instruction execution on status is illustrated as follows:** 

<!-- Start of picture text -->
S Z AC Pia N C
1--+_+- Modified to reflect results of execution
.....----- Unconditionally reset to 0
1- Unconditionally set to 1
1- Unchanged
L.... Unknown
<!-- End of picture text -->

An X Identifies a status that IS set or reset. A 0 Identifies a status that IS always cleared. A 1 Identifies a status that IS always set. A blank means the status does not change. A question mark (7) means the status IS not known. 

**STATUS CHANGES WITH INSTRUCTION EXECUTION** 

**3-22**

---

<!-- page:66 -->
•• Address Bus: AD-A7: [Cl AB-A15: [B] Taole 3-4 A Summary of the zao Instruction Set 

to) I _N_ to) 

|Type|**Mnemonic**|**Operand**|Object Code|Bytes|Clock
Cycle.|C
Z|**S**
5|**tatu**

|**s**
_PI_|_O_
AC
|N|**Operation Performed:**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|g|IN
IN
INIR
INOR
INI|A,(portl
reg.(CI|DB yy
EO 01dddOOO
ED B2
ED BA
ED A2|2
2
2
2
2|10
11
_20/15"_
_20/15"_
15|X
1
1
X|X
?
?
?||P
?
?
?|X

?
,
?|0
1
1
1|IA)-Iport)
**Input to Accumulator from directly addressed I/O port**
Address Bus: AO-A 7: port
AB-A15: I A)
Ireg)-[[CII
**Input to register from** **_1/0_ port addressed by the contents of C ..**
If second byte is 7016 only the flags will be affected
Repeat until I B) = 0:
[[ HLII
[[CII
IB]-IB] -1
I HL) -
I HL) + 1
**Transfer a block of data from I/O port addressed by contents of C**
**to memory location addressed by contents of HL. going from low**
**addresses to high Contents of B serve as a count of bytes remain-**
**ing tobe transferred.··**
Repeat until [B) = 0:
[[HLII-[[CII
IB)-IB] -1
[HLJ -
I HL) - 1
**Transfer a block of data from** **_110_ port addressed by contents of C**
**to memory location addressed by contents of HL, going from high**
**addresses to low Contents of B serve-as a count of bytes remaining**
**to be transferred··**
[[ HLI -
I[CII
IB)-IB].l
I HLJ -
[ HLI + 1
**Transfer a byte of data from I/O port addressed by contents of C to**
**memory location addressed by contents of HL**
**Decrement byte**
**count and increment destination address··**|

---

<!-- page:67 -->
(.0) ~ 

**••** Address Bus: AO-A7: [C] AS-AIS: [B] 

Table 3-4. A Summary of the Z80 Instruction Set (Continued) 

|Type|**Mnemonic**|Operand|Object Code|Bytes|Clock
Cycles|C
Z|**S**
5|**ta**|**tus**
_PI_|_O_
AC|N|**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|'il
<I>
"
**"S**
c
0g
g|INO
OUT
OUT
OliR
OTDR|(portl,A
(C),reg|ED AA
03 yy
ED
01sssOOl
ED B3
ED BB|2
2
2
2
2|15
11
12
_20/15··_
_20/15··_|X
1
1|?
?
?||?
7
?|?
7
7|1
1
1|[[HLl!-[[Cl!
IBI-IBI -1
[ HLI -
I HLI - 1
Transfer a byteof data from _1/0_portaddressed by contents of C to
**memory location addressed by contents of HL**
**Decrement both**
**byte count and destination address ,.**
Iport]-[Al
**Output from Accumulator to directly addressed** **_110_ port**
Address Bus: AO-A7: port
AS-A1S: IAI
[[CIl-lreg]
**Output from register to I/O port addressed by the contents of C"**
Repeat until I Bl =0:
[[Cl!-[[HLl!
IBI-IBI -1
I HL] -
[HLI + 1
**Transfer a block of data from memory location addressed by** con~
tents of HL to _110_ port addressed by contents of C, going from low
**memory to high Contents of B serve as a count of bytes remaining**
**to be transferred.••**
Repeat until I BI =0:
[[Cl!-[[HLl!
IBI-IBI-l
[ HLI -
[HLI - 1
**Transfer a block of data from memory location addressed by** con~
tentsof HL to _110_ port addressed bycontentsof C. going from high
**memory to low, Contents of B serve as a count of bytes remaining**
**to be transferred,****|

---

<!-- page:68 -->
eN I N <.71 

··Address Bus: AO-A7: [CJ Table 3-4 A Summary of the zao Instruction Set (Continued) 

|Type|A8-A15: [
**Mnemonic**|BJ
**Operand**|Object Code|Bytes|**Clocl(**
**Cycles**|C|Z|**St**
S|**at**
|**us**
_Pi_|_a_
AC
N|**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|'ij
"
~
**-g**
c
0
2
g|OUTI
aUTO||ED A3
ED AB|2
2|15
15||X
X|?
,||?
,|~~,~~
1
,

1|[[ C))
[[ HLI)
IB) -[B) - 1
[HL)
I HLI + 1
**Transfer a byte of data from memory location addressed by eon-**
**tents of HL to JlO port addressed by contents of C Decrement byte**
**count and increment source address ••**
[[ CIl -
[[ HLI)
I B)
[B)
1
[HL) -
[ HLI - 1
**Transfer a byte of data from memory location addressed by con-**
**tents of HL to 110 port addressed by contents of C Decrement both**
**byte count and source address··**|
|"
uc
f
~
"|LD
LD
LD|A.laddrl
HLladdri
rp.[addr)
xy.laddrl|3A ppqq
2A ppqq
ED 01xxl011 ppqq
l1xll101 2A ppqq|3
3
4
4|13
16
20
20|||||||[A)
[ addrl
**Load Accumulator from directly addressed memory location**
[ H) -
[ addr + 11. [LI -
[addr)
Load HL from directly addressed memory
[ rplHl1l
[addr + 1J. [rpILOI] -
[ addrl or
[xyIHII] -
[addr + 1J. [xylLOI) -
[ addrl
**Load register pair or Index register from directly addressed memo-**
ry|
|<sup>a:</sup>
~
0
|LD|[addrl.A|32 ppqq|3|13|||||||[addrl-[AI
**Store Accumulator contents in directly addressed memory location**|
|E
":;|LD|laddrl.HL|22 ppqq|3|16|||||||[ addr + 11 -
[ HI. I addrJ -
[L)
**Store contents of HL to directly addressed memory location**|
|>-
I;;
.5
a:|LD|laddrl.rp
laddrl.xy|ED 01xx0011 ppqq
l1xl1101 22 ppqq|4
4|20
20|||||||[ addr + 1] -
[rpIHIIJ. [addrJ -
I rplLO)] or
I addr + 1) -
[ xylHIIJ. I addr] -
[xyILO)]
**Store contents of register pair or Index register to directly ad-**
**dressed memory**|
||LD|A,IBCI|OA|1|7|||||||[A] -
J[ BC]] or I AI -
J[ DE]]|
|||A.IDEI|lA|1|7|||||||**Load Accumulator from memory locati9n addressed by the con-**
**tents of the specified register pair**|

---

<!-- page:69 -->
Table 3-4 A Summary of the zao Instruction Set (Continued) 

CAl N Ol 

|Type|**Mnemonic**|Operand|Object Code|Bytes|Clock
Cycles|C|Z|S
S|tatu

_P_|s
_IO_|AC
N|**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|"
"
cE
.:!,,_
"'..,
~ .~
E
~
"
c
::!;g
<:-
..
5
Ii:|LD
LD
LD
LD
LD|reg,(HLI
(BCIA
(DEI.A
(HLI.reg
reg.(xy+displ 
(xy+disp),re9|01ddd110
02
12
01110sss
 11x11101 01ddd110
dlsp
 11x1110101110sss
disp|1
1
1
1
3
3|7
7
7
7
19
19|||||||I reg] -
IIHL]]
**Load register from memory location addressed by contents of Hl**
II BC]] -
I A] or II DEll -
I A]
**Store Accumulator to memory location addressed by the contents**
**of the specified register pair**
II HL]]-Ireg]
**Store register contents to memory location addressed by the** con~
tents of HL
I reg] -
II xy] + disp]
**Load register from memory location using base relative addressing**
II xy] + dlsp] -
I reg]
**Store register to memory location addressed relative to contents of**
**Index register**|
|J:
":E
"'"
..,
c
..
~
c
~
....
"<sup>a</sup>
iii|LDIR
LDDR||ED BO
ED B8|2
2|_20/16""_
_20/16""_|||||0
0|0
0
0
0|Repeat until I BC]=0:
((DE]] -((HLII
IDE] -
IDE] + 1
I HL] -
I HL] + 1
I BC] -
IBC] - 1
**Transfer a block of data from the memory location addressed by**
**the contents of Hl to the memory location addressed by the** con~
**tents of DE, going from low addresses to high Contents of Be**
**serve as a count of bytes to be transferred**
Repeat until I 8C]=0:
((DEli -((HLlI
IDE]-I DE] - 1
I HL] -
IHLI
~ 1
18C]-IBC] - 1
**Transfer a block of data from the memory location addressed by**
**the contents of HL to the memory location addressed by the** con~
**tents of DE. going from high addresses to low Contents of Be**
**serve as a count of bytes to be transferred**|

---

<!-- page:70 -->
Table 3-4. A Summary of the zao Instruction Set (Continued) 

Co) ~ -.,j 

|Type|**Mnemonic**|Operand|Object Code|Bytes|Clock
Cycles|C
Z|**St**
S|**at**
|**us**
_Pi_|_a_
AC|N|**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|'i:i
..:l
~
c
0
g
'"
~..
..
Ul
"
c
..
.!
"
c
~
""
"
0
iii|LDI
LDD
CPIR
CPDR||ED AO
ED A8
ED Bl
ED 69|2
2
2
2|16
16
_20/16"_
_20/16"_|X
X|X
X||X
X
X
X|0

0

X

X|0
0
1
1|I[DEll-If HLlJ
[DEI-[DE] + 1
IHLI - IHLI + 1
[BC] -
[Bcl - 1
**Transfer onB byte of data from the memory location addressed by**
**the contents of HL to the memory location addressed by the con-**
**tents of DE Increment source and destination addresses and decre-**
**ment byte count**
I[DEll-I[HLIl
[ DE] -
[DEI - 1
[HL] - IHL] - 1
[BC] -
[BC] - 1
**Transfer onB byte of data from the memory location addressed by**
**ttie contents of HL to the memory location addressed by the 000-**
**tents of DE, Decrement source and destination addresses and byte**
**count**
Repeat until [ A] = IIHLlJ or [BC] = 0:
IA] - I[HLIl (only flags are affected)
[HLI -
[HLl + 1
(BCI -
[BC] - 1
**Compare contents of Accumulator with those of memory block ad-**
dressed by contents of HL, going from low addresses to high.. Stop
**when a match is found or when the byte count becomes zero**
Repeat until [A] = [[ HLJI or [BCI = 0:
[ AI • [[ HLJI (only flags are affected)
[HLI -
[HLI - 1
[ Bel -
[BCI - 1
**Compare contents of Accumulator with those of memory block** ad~
dressed by contents of HL, going from high addresses to low Stop
**when a match is found or when the byte count becomes zero**|

---

<!-- page:71 -->
Table 3-4 A Summary of the zao Instruction Set (Continued) 

Co) I N co 

||||||Clock|||**S**|**tatu**|**s**||||
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|Type|**Mnemonic**|**Operand**|Object Code|Bytes|Cycles|C|Z|S|_P_|_/O_|AC|N|**Operation Performed**|
||CPI||ED A1|2|16||X|X||X|X|1|[AI - [I HLJI (only flags are affected)
[ HLl -
[HLl + 1|
|**"g"i5**
=1:
"
C
.! ':;::;
o
C
C
0
**E.2**
...
J:
::<.
u
u
"
o =
- =
lQ
(J)|CPO||ED A9|2|16||X|X||X|X|1|[BCI -
[ BCl - 1
**Compare contents of Accumulator with those of memory location**
**addressed by contents of HL**
**Increment address and decrement**
**byte count**
[AI - [I HLIJ (only flags are affectedI
[ HLI -
[ HLl - 1
[ BCI -
[ BCl - 1
**Compare contents of Accumulator with those of memory location**
**addressed by contents of HL.. Decrement address and byte count**|
|=
u
C|ADD
ADC|A,(HLl
A.(xy +disp)
A,(HU
A.(xy+displ|86
11x11101 86 disp
8E
11x111018Edisp|1
3
1
3|7
19
7
19|X
X|X
X|X
X||0
0|X
X|0
0|[AJ -
[AJ + [I HLIJ or [AI -
[AI + [I xyJ + displ
**Add to Accumulator using implied addressing or base relative ad-**
**dressing**
[AJ -
[AI + [I HLIJ + C or [ AJ -
[Al + [I xyl + dispJ + C
**Add with Carry using implied addressing or base relative address-**
**iog**|
|..
.!..
a::
|SUB|(HLI
(xy + displ|96
11x1110196disp|1
3|7
19|X|X|X||0|X|1|[AI -
[AJ - [I HLIJ or [AI -
[ AI - [I xyl + displ
**Subtract from Accumulator using implied addressing or base rela-**
**tive addressing**|
|>l;
E
..::;|S8C|A.(HU
A.(xy + disp)|9E
11x111019Edisp|1
3|7
19|X|X|X||0|X|1|[Al -
[AI - [[ HLJI - C or [AJ -
[AI - [[ xyl + displ - C
**Subtract with Carry using implied addressing or base relative ad-**
**dressing**|
|1::
.."
C
0u
|AND|(HLI
(xy + disp)|A6
11x11101 A6disp|1
3|7
19|0|X|X||P|1|0|[AI -
[Al A [[ HLII or [AJ -
[AI A [[ xyl + dispJ
**AND with Accumulator using implied addressing or base relative**
**addressing**|
|=
(J)|OR|(fill
(xy + disp)|B6
11x11101 B6 disp|1
3|7
19|0|X|X||~|1|0|[AI -
[AI V [[ HLII or [AJ -
[ AI V [[ xyl + displ
**OR with Accumulator using implied addressing or base relative ad-**
**dressing**|

---

<!-- page:72 -->
Table 3-4. A Summary of the _Z80_ Instruction Set (Continued) 

W I N CD 

|Type|**Mnemonic**|Oparand|Object Code|Bytes|Clock
Cycles|C||Z|S
S|t
|at
|us
_PIO_|AC|N|Operation Performed|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|~'i
o
"
E .:
:E g
>g
,; g
8;
..-
Ul8!.|XOR
CP
INC
DEC|(HU
_Ixv_ + disp)
(HU
_(XV_ + displ
IHU
Ixv + disp)
(HU
_(XV_ + displ|AE
l1xlll0l AE disp
BE
llxlll0l BE disp
34
l1xl1101 34 disp
35
l1xlll0l 35 disp
~~-~~|1
3
1
3
1
3
1
3|7
19
7
19
11
23
11
23|0
|X|X
X
X
X|X

X
X|X

||P
0
0
0|1
X
X
X|0
1
0
1|[A] -
[A].lJ.[[ HLJJ or [A] -
[A].lJ.[[ xy] + disp]
Exc'usive~OR**with Accumulator using implied addressing or base**
**relative addressing**
[AI - [[ HLJJ or [A] - [[ xvi + disp]
**Compare with Accumulator using implied addressing or base rela-**
tive addrassin9. _Onlv_ tha flags ara affected
[[ HLJJ -
[[ HLJJ ... 1 or [[ _XV]_ + disp] -
[[ _XV]_ + disp] + 1
**Increment using implied addressing or base relative addressing**
[[ HLJJ -
[[ HLJJ - 1 or [[_xvi_ +disp] -
[[_xvI_ + disp] - 1
**Decrement using implied addressing or base relative addressing**|
|i
a:
"|RLC
RL|(HU
_Ixv_ + disp)
IHU|CB 06
l1xlll0l CB disp
06
CB 16|2
4
2|15
23
15||X
X|X
X|X
X|||P
P|0
0|0
0|&y7~OtJ
[[ HLJJ or [[_xvI_ + disp]
**Rotate contents of memory location (implied or base relative address-**
ing) laft with branch Carry
~7**~~.-oiJ~~**|
|<sup>c</sup>
'"
:::c
Ul
||_(XV_ + disp)|l1xlll0l CBdisp
16|4|23||||||||||[[ HLJJ or [[ xvI + disp]
**Rotate contents of memory location left through Carry**
|
|~
0
E
..
:E|RRC|(HU
_Ixv_ + disp)|CB OE
l1xl1101 CBdisp
OE|2
4|15
23|X||X|X|||P|0|0|l{7 ~0J=LEJ
[[ HLJJ or [[ _XV]_ + displ
**Rotate contents of memory location right with branch Carry**|

---

<!-- page:73 -->
Table 3-4. A Summary of the Z80 Instruction Set (Continued) 

W I o W 

|Type|**Mnemonic**|**Operand**|Object Code|**Bytes**|Clock
Cycles|C|Z|**Statu**
5
_P_|**s**
_ia_|AC
|N|**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
||RR|IHLI
Ixy + disp)|CB IE
llxlll0l CBdisp
IE|2
4|15
23|X|X|X|P|0
|a|~7--'O~
II HLJJ or [[ xy] + disp]
**Rotate contents of memory location right through Carry**|
|'ii"
"
**'S**
c0
g
!0
a:
."
c
'"::
:E
f/l
>
:;
E
'"::<|SLA
SRA
SRL|IHLI
Ixy +disp)
IHLI
Ixy + disp)
IHLI
(xy + disp)|CB 26
llxlll0l CBdisp
26
CB 2E
llxlll0l CB disp
2E
CB 3E
llxlll0l CB disp
3E|2
4
2
4
2
4|15
23
15
23
15
23|X
X
X|X
X
X|X
X
X|P
P
P|a
a

0
|a
0
a|EJ.--17
<OIIliI
a**r--**
0
[[ HLJJ or [[ xy] + disp]
**Shift contents of memory location left and clear lSB (Arithmetic**
Shift)
7 ~~--'0~~
C
[[ HLJJ or [[ _XV]_ + disp]
j**Shift**
**contents**
**of**
**memory**
**location**
**right**
**and**
**preserve**
**MSB**
' (Arithmetic ShiftJ
0-..j7---"'0r---E]
[[ HLJJ or [[ xy] + disp]
**Shift contents of memory location right and clear MSB (logical Shift)**|

---

<!-- page:74 -->
Table 3-4. A Summary of the Z80 Instruction Set (Continued) 

c..>I c..> 

|||Od|ObtCd|Btes|Clock|||**Status**||**OperationPerformed**|
|---|---|---|---|---|---|---|---|---|---|---|
|Type|**Mnemonic**|peran|jec oe|y|Cycles|C|Z|S
_P/O_|AC
N||
|..
.!!
..,
..
E
E-|LD
LD
LD|reg,data
rpdata16
xV.data16
(HLI.data
_(xv'+_ disp).
**data**|00ddd110 _vv_
OOxxOOO1_vvvv_
11x11101 21 _vvvv_
_36 VV_
l1xl110136disPVY|2
3
4
2
4|7
10
14
10
19|||||[reg] -data
**Load immediate into register**
[rpl -
data16 or 1xyl -
data16
**Load 16 bits of immediate data into register pair or Index register**
[[ HLiI -
data or [[ xvi + dispi -
data
**Load immediate into memory location using implied or base relative**
**addressing**|
|"-
E
:>
..,|JP
JR|label
**disp**|C3 ppqq
18 (disp-2)|3
2|10
12|||||[PCI -label
**Jump to instruction at** ~ddress**represented by label**
[PCI-IPCI + 2 + (disp-Z)
**Jump relative to present contents of Program Counter**|
||JP|(HLI
(XV)|E9
11x11101 E9|1
2|4
8|||||[ PCI -
1HLI or 1PCI -
[ xvi
**Jump to address contained in HL or Index register**|
|c
_1i_
..
a::..,
c..
'iii
(,).,
:S
:>e
.c:>
(/J|CALL
CALL
RET
RET|label
cond.label
**cond**|CD ppqq
11ccc100 ppqq
C9
11cccOOO|3
3
1
1|17
10117
10
_5/11_|||||[[ SP] - 1I -
1PC[HII]
[[ SPI - 21 -
[ PC(LO))
1SPI -
1SPI - 2
[PCI -label
**Jump to subroutine starting at address represented by label**
**Jump to subroutine if condition is satisfied; otherwise. continue in**
**sequence**
1PC(LO)) -
[[ SPJI
[PC(HIII -
[[ SPI + 11
1SPI -
1SPI + 2
**Return from subroutine**
**Return from subroutine if condition is satisfied; otherwise. continue**
**in sequence**|

---

<!-- page:75 -->
Table 3-4 A Summary of the Z80 Instruction Set (Continued) 

w (., N 

||||||Clock|||**Sta**|**tus**||||
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|Type|**Mnemonic**|**Operand**|Object Code|Bytes|Cycles|C|Z|S|_PIO_|AC|N|**Operation Performed**|
||ADD
ADC|Adata
A.data|C6 _yv_
CE_vv_|2
2|7
7|X
X|X
X|X
X|0
0|X
X|0
0|I Al -
1Al + data
**Add immediate to Accumulator**
1Al -
1Al + data + C
**Add immediate with Carry**|
|~|SUB|data|_06 vv_|2|7|X|X|X|0|X|1|1Al -
1Al - data
**Subtract immediate from Accumulator**|
|..
Co
0|SBC|A.data|DE_vv_|2|7|X|X|X|0|X|1|[Al -
[ Al - data - C
**Subtract immediate with Carry**|
|....
'6
..|AND|data|E6 _vv_|2|7|0|X|X|P|1|0|1Al-I Al to. data
**AND immediate with Accumulator**|
|E
E-|OR|data|F6 _vv_|2|7|0|X|X|P|1|0|[Al -
[ Al V data
**OR immediate with Accumulator**|
||XOR|**data**|EE_vv_|2|7|0|X|X|P|1|0|[AI-[AI-\l-data
**Exclusive-OR immediate with Accumulator**|
||CP|data|FE _vv_|2|7|X|X|X|0|X|1|IAl - data
**Compare immediate data with Accumulator contents; only the**
flags are affected|
|c
|JP
JR|cond.label
C.disp|11cccOl 0 ppqq
38 (disp-21|3
2|10
7/12|||||||If condo then 1PCl -
label
**Jump to instruction at address represented by label if the condition**
**is true**
**If** C=1. then 1PCI-IPCI + 2 + (disp -
2)
**Jump relative to contents of Program Counter if Carry flag is set**|
|~'6
c
0|JR|NC.disp|30 (disp-2)|2|7/12|||||||If C=O. then [ PCl -
[PCl + 2 + (disp -21
**Jump relative to contents of Program Counter if Carry flag is reset**|
|()
c0
|JR|Z,disp|28 (disp-2)|2|7/12|||||||If Z=1. then 1PCl -
[PCl + 2 + (disp -21
**Jump relative to contents of Program Counter if Zero flag is set**|
|Co
E
::l..,|JR|NZ.disp|20 (disp-21|2|7/12|||||||If Z=O. Ihen [ PCl-IPC] + 2 + (disp -21
**Jump relative to contents of Program Counter if Zero flag is reset**|
||DJNZ|disp|10 (disp-2)|2|8/13|||||||181-181-1
If [81 _,pO._ then 1PCl + 2 + (disp ~'2)
**Decrement contents of B and Jump relative to contents of Program**
**Counter if result is not O.**|

---

<!-- page:76 -->
Table 3-4. A Summary of the _l80_ Instruction Set (Continued) 

_www_ , 

|Type|**Mnemonic**|**Oerand**|ObjectCode|**Btes**|Clock||**Status**|||**OperationPerformed**|
|---|---|---|---|---|---|---|---|---|---|---|
|||**p**||**y**|Cycles|C
Z|~~s~~
_PIa_|A|c
N||
||LD|**dst.src**|01dddsss|1|4|||||Idstl -
[ src!
**Move contents of source register to destination register Register**
**designations src and dst may each be A, B. C, D, E, H or L**|
||LD|A,I|ED 57|2|9|X|X
I|0|0|IA!-Ill
**Move contents of Interrupt Vector register to Accumulator**|
||LD|A,R|ED 5F|2|9|X|X
I|0|0|[A!-[R)
**Move contents of Refresh register to Accumulator**|
||LD|I,A|ED 47|2|9|||||[II-[A!
**Load Interrupt Vector register from Accumulator**|
||LD|RA|ED 4F|2|9|||||[R!-[A!
**Load Refresh register from Accumulator**|
|'"
>0|LD|SP,HL|F9|1|6|||||[SP!-[HLI
**Move contents of HL to Stack Pointer**|
|::;;
~|LD|SP,xy|11x11101 F9|2|10|||||[SP)-[ xy)
**Move contents of Index register to Stack Pointer**|
|"til
'"
'|EX|DE,HL|EB|1|4|||||[DE)-- [HL)
**Exchange contents of DE and HL**|
|Z
~
'|EX|AF,AF'|OB|1|4|||||IAFI-- IAF')
**Exchange program status and alternate program status**|
|c,
'"
a:|EXX||09|1|4|||||_CBC)_
CBC')
[DE! --
IDE'!
[HL)
[HL')
**Exchange register pairs and alternate register pairs**|

---

<!-- page:77 -->
Table 3-4 A Summary of the Z80 Instruction Set (Continued) 

W w 

.j>. 

||||||Clock||||**S**|**ta**|**t**|**us**||||
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|Type|**Mnemonic**|Operand|Object Code|**Bytes**|Cycles|C|Z||S|||_P/O_
|AC|N|**Operation Performed**|
||ADD|A,reg|10000",|1|4|X|X||X|||0|X|0|I AI -
[AI + [regl
**Add contents of register to Accumulator**|
||ADC|**A,reg**|10001",|1|4|X|X||X|||0|X|0|[ AI -
[AI + [regl + C
**Add contents of register and Carry to Accumulator**|
||SUB|reg|10010",|1|4|X|X||X|||0|X|1|[ AI -
[ AI - I regl
**Subtract contents of register from Accumulator**|
||SBC|**A,reg**|10011",|1|4|X|X|||X||0|X|1|[ AI -
[AI - [regl - C
**Subtract contents of register and Carry from Accumulator**|
||AND|reg|10000",|1|4|0|X|||X||P|1|0|I AI -
I AI A [regl
**AND contents of register with contents of Accumulator**|
||OR|reg|10110",|1|4|0|X|||X||P|1|0|[ AI -
[ AI V [ regl
**OR contents of register with contents of Accumulator**|
|!
e
"
a|XOR|reg|10101rrr|1|4|0|X||X|||P|1|0|[Aj-[AI>J.[ regl
**Exclusive-OR contents of register with contents of Accumulator**|
|.
0
;
';'
|CP|reg|10111",|1|4|X|X|||X||0|X|1|IAI -Iregl
**Compare contents of register with contents of Accumulator Only**
the flags are affected|
|"
~
~|ADD|Hl,rp|00••1001|1|11|X|||||||7|0|[Hli -
[fill + [rpl
**16-bit add register pair contents to contents of HL**|
|'63
"
0:|ADC|Hl,rp|ED 01••1010|2|15|X|X||X|||0|7|0|[ HLI -
[Hli + [rpl + C
**16-bit add with Carry register pair contents to contents of Hl**|
||SBC
ADD|Hl,rp
IX,pp|ED 01••0010
DO 00••1001|2
2|15
15|X
X||X|X|||0|7
7|1
0|[Hli -
[ HLI - [rpl - C
**l6-bit subtract with Carry register pair contents from contents of**
Hl
[ IXI -
[ IXI + [ppl
**l6-bit add register pair contents to contents of Index register IX**
Ipp = BC, DE, IX, SP)|
||ADD|**IY,rr**|FD 00••1001|2|15|X|||||||7|0|[IYI-[IYI + [rrl
**l6-bit add register pair contents to contents of Index register IV**
Irr = BC, DE, IY, SPI|

---

<!-- page:78 -->
Table 3-4. A Summary of the zao Instruction Set (Continued) 

W I W <.n 

|Type|**Mnemonic**|**Operand**|Object Code|Bytes|Clock
Cycles|C|Z|Sta
S|tus
_P/_|_O_
AC|N|**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|~
..
c-
O
~
.s,
..
a::|DAA
CPL
NEG
INC
INC
DEC
DEC|reg
rp
XV
reg
rp
xv|27
2F
ED 44
00rrrl00
00xx0011
l1xl1101
23
00",101
00xxl0ll
l1xl110128|1
1
2
1
1
2
1
1
2|4
4
8
4
6
10
4
6
10|X
X|X
X
X
X|X
X
X
X|P
0
0
0|X
1
X
X
X|1
1
0
1|**Decimal adjust Accumulator, assuming that Accumulator contents are**
**the sum or difference of BCD operands**
[AI-[AI
**Complement Accumulator (ones complement)**
[AI-IAI + 1
**Negate Accumulator (twos complement)**
I reg] -
[regl + 1
**Increment register contents**
Irpl-[rpl + 1 or _[XV]_ -
_[xV]_ + 1
**Increment contents of register or Index register**
[ reg] -
[ reg] - 1
**Decrement register contents**
[rp] -
[rpl - 1 or _[XV]_ -
[xvi - 1
**Decrement contents of register pair or Index register**
|
|i
a::
..,
c
..
.:::
:<:
rJ)
~
's,
..
a::|RLCA
RLA
RRCA||07
17
OF|1
1
1|4
4
4|X
X
X||||0
0
0|0
0
0|~7
of:l
lIIII
[A]
**Rotate Accumulator left with branch Carry**
~7.-of:l
[AI
**Rotate Accumulator left through Carry**
li7---'0lJ.8
[A]
**Rotate Accumulator right with branch Carry**|

---

<!-- page:79 -->
Table 3-4 A Summary of the Z80 Instruction Set (Continued) 

|Typel|**Mnemonic**|I
Operand I|Object Code|I
Byte.|Clock
 I Cycle.||||||||||**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
||RRA
RLC|I
I
reg|1F
CB OODODm|I
1
2|I
4

8|I|X 
X|I
X|I|X|I|I
P|O
0|lD 
0|L:f7---'0~
 I
(A!
**Rotate Accumulator right through Carry**
~7~OP|
|;;
.."
c;;
c
0

g
!
..
a
IX:
'"
c..::
:E
til
~
0>
..
IX:
I|Rl
I
RRC

RR
SLA
|reg
reg
reg
I
reg I|CB 00010rrr
C80DODlm
CB 00011rrr

CB 00100m|2
2
2
 I
2|8
8
8
I
8|I|X
X
X
X|X
X
X
IX||X
X
X
IX|I|P
P
P
p|0
0
0
ID|D
D
D
I0|( regl
Rotate contents of register left with branch Carry
~7~DP

( reg!
**Rotate contents of register left through Carry**

( regl
**Rotate contents of register right with branch Carry**
L:f7
~~---.~~ 0
( regl
**Rotate contents of register right through Carry**
I
&--i7~0~0
[ regl
**Shift contents of register left and clear LSB (Arithmetic Shift)**|

_W_ 0)to) I

---

<!-- page:80 -->
Table 3-4. A Summary of the zao Instruction Set (Continued) 

CAl I CAl ..... 

|Type|**Mnemonic**|Operand|Object Code|Bytes|Clock
Cycles|C|Z|**S**
S|**tatu**

_'P_|**s**
_/O_|AC|N|**Operation P**|**erformed**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|'i!i
"
"<sup>c</sup>
~a
~
!
";;
II:
'tl
C"
:::c
'"i
a:|SRA
SRL
RLD
RRD|reg
reg|CB 00101rrr
CB00111m
ED 6F
ED 61|2
2
2
2|B
B
18
18|X
X|X
X
X
X|X
X
X
X||P
P
P
P|0
0
0
0|0
0
0
0|6~
I reg]
**Shift contents of register right and p**
o -...J 1 ~
I regl
Shift contents of register right and c
I
11
4 I 3
01
[AI ~~4~~
**Rotate one BCD digit left between the**
tion (implied addressing) Contents of
tor are not affected
~~r~~
11
4 ~~I~~ 3
o1
[AI ~~4~~
**Rotate one BCD digit right between**
location (implied addressing) Conten
**cumulator are not affected.**|0~
**reserve MSB (Arithmetic Shift)**
O~
lear MSB (Logical Shift)
~~•~~
~~1~~<sup>1</sup>
4 ~~I~~ 3
oI
I ~
 **Accumulator and memory loca-**
the upperhalfofthe Accumulat Il
1<sup>1</sup>
4 ~~I~~ 3
o1
[[HLJI ~~I~~
 **the Accumulator and memory**
ts of the upper half of the Ac-|

---

<!-- page:81 -->
Table 3-4.. A Summary of the Z80 Instruction Set (Continued) 

CAlI CAl co 

|Type|**Mnemonic**|Oerend|ObjectCode|Bt|Clock|||S|ta|tus|||**OtiPfd**|
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|||p||yes|Cycles|C|Z|S||_P/O_|AC|N|**peraon erorme**|
|r:
0
~"|BIT
BIT
SET|b,reg
b,lHLI
b,(xy-l displ
b,reg|CB 01bbbrrr
CB 01bbb110
11x11101 CB disp
01bbb110
CB 11bbbrrr|2
2
4
2|8
12
20
8||X
X|?
?||?
?|1
1|0
0|Z -reglbl
**Zero flag contains complement of the selected register bit**
Z -
[[ HLJI(b) or Z -
[[ xyl + dispJ(b)
**Zero flag contains complement of selected bit of the memory laea-**
**tion (implied addressing or base relative addressing)**
reg(bl-1
**Set indicated register bit**|
|0.
C
..
:;;
iii|SET
RES
RES|b,lHLI
b,!xV+displ
b,reg
b,lHLI
b.(XV + displ|CB 11bbb110
l1x11101 CB disp
11bbb110
CB 10bbbrrr
C810bbb110
11x11101 CBdisp
10bbb110|2
4
2
2
4|15
23
8
15
23||||||||I[ HLIJ(bl -
1 or [[ xyl + dispJ(bl -
1
**Set indicated bit of memory location (implied addressing or**
**base relative addressing,**
reg(b)-0
**Reset indicated register bit**
[[ HL]J(b) -
0 or [[ xvI + dispJ(bl -
0
**Reset indicated bit in memory location (implied addressing or base**
**relative addressing)**|
|'"
"~|PUSH
POP
EX|pr
xy
pr
XV
ISPI,HL
(SPl,xv|11xx0101
11x11101 E5
11xxOO01
11x11101 E1
E3
11x11101 E3|1
2
1
2
1
2|11
15
10
14
19
23||||||||[[ SPI-11 -
[pr(HI}]
[[ SPI-2] -
[pr(LOI]
I SP] -
[ SPI-2
**Put contents of register pair or Index register on top of Stack and**
**decrement Stack Pointer**
[ pr(LO}] -
[[ SPJI
Ipr(HII]-[[SP! + 11
I SPI -
[SPI + 2
**Put contents of top of Stack in register pair or Index register and**
**increment Stack Pointer**
[H]--[[SPI+1!
[LJ-- [[SPIJ
**Exchange contents of HL or Index register and top of Stack**|

---

<!-- page:82 -->
> Co) _w_ co 

Table 3-4 A Summary of the Z80 Instruction Set (Continued) 

|Type|**Mnemonic**|Operand|Object Code|Bytes|Clock
Cycles|C|Z|**Status**
S
_PI_|_a_
AC|N|**Operation Performed**|
|---|---|---|---|---|---|---|---|---|---|---|---|
|11
E
!
S|01
EI
RST
RETI
RETN
1M|n
0
1
2|F3
FB
llxxxl11
ED 40
ED 45
ED 46
ED 56
ED 5E|1
1
1
2
2
2
2
2|4
4
11
14
14
8
8
8||||||**Disable interrupts**
**Enable interrupts**
1ISPI-1 I -
[PCIHIII
1ISPI-21 -
[ PCllO)]
[SPI -
[ SPI-2
[PCI -18.n)16
**Restart at designated location**
**Return from interrupt**
**Return from nonmaskable interrupt**
**Set interrupt mode** 0,. **1. or 2**|
|..
a
l!!
f/)|SCF
CCF||37
3F|1
1|4
4|1
X|||0
?|0
0|C-l
Set Carry flag
C-C
Complement Carry flag|
||Nap
HALT||00
76|1
1|4
4||||||**No operation -**
**volatile memories are refreshed**
**CPU halts. executes NOPs to refresh volatile memories**|

**··Execution time shown is for one iteration**

---

<!-- page:83 -->
Table 3-5. Instruction Object Codes in Numencal Order 

|OBJECT CODE|INSTR|UCTION|OBJECT CODE|INST|RUCTION|
|---|---|---|---|---|---|
|00|Nap||39|ADD|HL,SP|
|01 yyyy|LD|BC,data16|3A ppqq|LD|A,laddrl|
|02|LD|IBCl.A|3B|DEC|SP|
|03|INC
|BC
|3C
|INC
|A
|
|04|INC|B|3D|DEC|A|
|05|DEC|B|3E yy|LD|**Adeta**|
|06 yy|LD|B.data|3F
|CCF||
|07|RLCA||**40sss**|LD|**B.reg**|
|08|EX|AF.AF|46|LD|B.lHL)|
|09|ADD|HL,BC|**4 lsss**|LD|C,rag|
|OA|LD|A,IBCl|4E|LD|C.IHLl|
|OB|DEC|BC|**50sss**|LD|**D.reg**|
|OC|INC|C|56|LD|D,IHU|
|00|DEC|C|**5 lsss**|LD|**E,reg**|
|OE yy|LD|C,data|5E|LD|E,IHL)|
|OF|RRCA||6 Osss|LD|H.reg|
|10 disp-2|DJNZ|**disp**|66|LD|H.IHU|
|11 yyyy|LD|DE.data16|**6 lsss**|LD|**L.reg**|
|12|LD|IDElA|6E|LD|L,IHLl|
|13|INC|DE|**10sss**|LD|IHLl.reg|
|14|INC|0|76|HALT||
|15|DEC|0|**7 1555**|LD|A,reg|
|16 yy|LD|D.data|7E|LD|A.lHU|
|17|RLA||_80m_|ADD|A.reg|
|18 disp-2|JR|disp|86|ADD|A,IHL)|
|19|ADD|HL.DE|_81m_|ADC|A,reg|
|lA|LD|A,IDE)|8E|ADC|A,IHU|
|lB|DEC|DE|_90m_|SUB|reg|
|lC|INC|E|96|SUB|IHL)|
|10|DEC
|E
|_91m_
|SBC|A,reg|
|IE yy|LD|E,data|9E|SBC|A.IHU|
|IF|RRA||AOrrr|AND|reg|
|20 disp-2|JR|NZ,disp|A6|AND|IHU|
|21 yyyy|LD|HL,datalf|Alm|XOR|reg|
|22 ppqq|LD|laddrl.HL|AE|XOR|IHL)|
|23|INC|HL|BOrn|OR|reg|
|24|INC|H|B6|OR|IHLI|
|25|DEC|H|B 1m|CP|reg|
|26 yy|LD|**H.data**|BE|CP|IHU|
|27|DAA||CO|RET|NZ|
|28 disp-2|JR|Z.disp|Cl|POP|BC|
|29|ADD
|HL,HL
|C2 ppqq|JP|NZ.addr|
|2A ppqq|LD
|HL,(addrl
|C3 ppqq
|JP
|addr
|
|2B|DEC|HL|C4 ppqq|CALL|NZ,addr|
|2C|INC|L|C5|PUSH|BC|
|20
|DEC
|L
|C6 yy
|ADD
|**A,data**
|
|2E|LD|**L,data**|C7|RST|OOH|
|2F|CPL||C8|RET|Z|
|30 disp-2|JR|NC,disp|C9|RET||
|31 yyyy|LD|SP.data16|CA ppqq|JP|**Z,addr**|
|32 ppqq|LD|laddrl.A|CBOOm|RLC|reg|
|33|INC|SP|CB 06|RLC|IHL)|
|34|INC|IHLl|CBO 1m|RRC|reg|
|35|DEC|IHU|CB OE|RRC|IHU|
|36 yy|LD|IHL),data|CB 1Om|RL|reg|
|37|SCF
||CB 16
|RL|IHL)|
|38|JR|C.disp|CB _11m_|RR|reg|

**3-40**

---

<!-- page:84 -->
Table 3-5. Instruction Object Codes In Numencal Order (Continued) 

|OBJECT COOE|**INS**|**TRUCTION**|**OBJECT CODE**|**INST**|**RUCTION**|
|---|---|---|---|---|---|
|CB IE|RR|IHLI|DO CB disp 10bbbl1O|RES|b,(lX+displ|
|CB 2Orrr|SLA|reg|DO CB disp l1bbbl10|SET|b,(lX+disp)|
|CB 26|SLA|IHLI|DO El|POP|IX|
|CB 2 lrrr|SRA|reg|DO E3|EX|ISPI.IX|
|CB 2E|SRA|IHL)|DO E5|PUSH|IX|
|CB 3 lrrr|SRL|reg|DO E9|JP|(IX)|
|CB 3E|I
SRL|IHLI|DO F9|LD|SP,IX|
|CB 01bbbrrr|BIT|**b,reg**|DE yy|SBC|A,data|
|CB 01bbbll0|BIT|b.IHL)|OF|RST|18H|
|CB 10bbbrrr
|RES|**b,reg**|EO|RET|PO|
|CB 10bbbll0|RES|b.IHLI|El|POP|HL|
|CB llbbbrrr|SET|**b,reg**|E2 ppqq|JP|PO,addr|
|CB llbbbll0|SET|b.IHLI|E3|EX|ISP),HL|
|CC ppqq|CALL|Z.addr|E4 ppqq|CALL|PO,addr|
|CD ppqq|CALL|addr|E5|PUSH|HL|
|CE yy|ADC|A.data|E6 yy|AND|**data**|
|CF
|RST
|OBH
|E7
|RST
|20H|
|DO|RET|NC|E8|RET|PE|
|01|POP|DE|E9|JP|(HL)|
|02 ppqq
|JP|NC.addr|EA ppqq|JP|PE.addr|
|03 yy|OUT|IportlA|EB|EX|DE,HL|
|04 ppqq|CALL|NC.addr|EC ppqq|CALL|PE,addr|
|05|PUSH|DE|ED 01dddOOO|IN|reg.lCI|
|06 yy|SUB|**data**|ED 01sss001|OUT|ICl.reg|
|07|RST|10H|ED 01xx 2|SBC|HL,rp|
|DB|RET|C|EO 01xx 3 ppqq|LO|laddrl.rp|
|09|EXX||ED 44|NEG||
|DA ppqq|JP|C.addr|ED 45|RETN||
|DB yy|IN|A.lpert)|ED 010nnl1O|1M|m|
|DC ppqq|CALL|C.addr|ED 47|LO|I.A|
|DO OOxx 9|ADD|IX.pp|ED 01xx A|AOC|HL,rp|
|DO 21 yyyy|LD|IX.data16|ED 01xx B ppqq|LD|rp,laddri|
|DO 22 ppqq|LD|laddrl.IX|ED 40|RETI||
|DO 23|INC|IX|ED 4F|LD|RA|
|DO 2A ppqq|LD|IX.laddri|ED 57|LD|A,I|
|DO 2B|DEC|IX|ED 5F|LD|A,R|
|DO 34 disp|INC|(IX + displ|ED 67|RRD||
|DO 35 disp|DEC|(IX + displ|ED 6F|RLO||
|DO 36 disp yy|LD|(IX + displ.data|ED AO|LDI||
|DO 01dddll0 diso|LD|reg.(lX + disp)|ED Al|CPI||
|**DO**
**-' 0555 disc**|LD|(IX + dispI,reg|ED A2|INI||
|DO 86 disp|ADD|A,(lX+disp)|ED A3|oun||
|DO 8E disp|ADC|A,(lX+disp)|ED A8|LOO||
|DO 96 disp|SUB|(IX + displ|ED A9|CPO||
|DO 9E disp|SBC|A,lIX + disp)|ED AA|iNO||
|DO A6 disp|AND|(lX+displ|ED AB|OUTO||
|DO AE disp|XOR|(lX+displ|ED 80|LOIR||
|DO B6 disp|OR|(IX + displ|ED Bl|CPIR||
|DO BE disp|CP|(IX + displ|ED B2|INIR||
|DO CB disp 06|RLC|
(IX +diSPI|ED B3|OTIR||
|DO CB disp OE|RRC|(IX + displ|ED B8|LOOR||
|DOCBdisp16|RL|(lX+displ|EDB9|**CPDR**||
|
DO CB disp IE|RR|(IX+dispi|
ED BA|INOR||
|DO CB disp 26|SLA|(lX+dispi|ED BB|OTOR||
|DO CB disp 2E|SRA|(IX + displ|EE yy|XOR|**data**|
|DOCBdisp3E|SRL|(lX+displ|EF|RST|28H|
|
DO CB disp 01bbbl10|BIT|b,(lX+displ||||

**3-41**

---

<!-- page:85 -->
Table 3-5. Instruction Object Codes in Numerical Order (Continued) 

|**OBJECT CODE**|**INS**|**TRUCTION**|OBJECT CODE|**INST**|**RUCTION**|
|---|---|---|---|---|---|
|FO|RET|P|FD 8E disp|ADC|A,liY+disp)|
|Fl|pop|AF|FD 96 disp|SUB|liY+disp)|
|F2 ppqq|JP|P.addr|FD 9E disp|SBC|A,lIY+disp)|
|F3|01||FD A6 disp|AND|lIY+disp)|
|F4 ppqq|CALL|P.addr|FD AE disp|XOR|lIY+displ|
|F5|PUSH|AF|FD B6 disp|OR|liY+displ|
|F6 yv|OR|**data**|FD BE disp|CP|lIY+displ|
|F7|RST|30H|FD CB disp 06|RLC|liY+displ|
|F8|RET|M|FD CB disp OE|RRC|lIY+disp)|
|F9|LD|SP.HL|FD CB disp 16|RL|liY+dispJ|
|FA ppqq|JP|M.addr|FD CB disp lE|RR|IIY+disp)|
|Fa|EI||FD CB disp 26|SLA|lIY+disp)|
|Fe ppqq|CALL|M.addr|FD CB disp 2E|SRA|IIY+displ|
|FD ooxx 9|ADD|IY.IT|FD CB disp 3E|SRL|lIY+dispi|
|FD 21 yvyv|LD|IY.data16|FD CB disp 01bbbll0|BIT|b,liY+dispi|
|FD 22 ppqq|LD|laddrJ.IY|FD CB disp lObbbl10|RES|b,liY+disp)|
|FD 23|INC|IY|FD CB disp llbbbll0|SET|b,liY+disp)|
|FD 2A ppqq|LD|IY,(addr)|FD El|POP|IY|
|FD 2B|DEC|IY|FD E3|EX|(SPI,IV|
|FD 34 disp|INC|lIY+displ|FD E5|PUSH|IY|
|FD 35 disp|DEC|lIY+displ|FD E9|JP|lIY)|
|FD 36 disp yv|LD|lIY + dispi,data|FD F9|LD|SP.lY|
|FD 01ddd 110 disp|LD|rag.lIY + displ|FE yv|CP|**data**|
|FD 7 Osss disp|LD|lIY + dispi,reg|FF|RST|38H|
|FD 86 disp|ADD|A,lIY+disp)||||

**3-42**

---

<!-- page:86 -->
###### ADC A,data-ADD IMMEDIATE WITH CARRY TO ACCUMULATOR
<!-- Start of picture text -->
S ZACP/ON l Data
mxlxlxlolx'
A xx ~c+xx+~
B.C -
D.E
H.L ~
SP
PC mmmm ~-:i""'mmmm+D Program
IX Memory
IV
I I CE mmmm
R I yy mmmm+ 1
mmmm+2
mmmm+3
ADC A. data
-- -.-
CE vv
<!-- End of picture text -->

Add the contents of the next program memory byte and the Carry status to the Accumulator. 

Suppose xx=3A16. VV=7C16. and Carry=O. After the Instruction 

<!-- Start of picture text -->
ADC A.7CH
<!-- End of picture text -->

has executed. the Accumulator will contain B616: 

<!-- Start of picture text -->
3A 0011 1010
7C 01 11 1 100
Carry 0
1011 0110
1  ~"Sto 1 LNoo-"ro ""'t ~t Z to 0
fJ
-
No carry. set C to 0 Carry. set AC tb 1
0...,.1 =1. set PIO to 1 Addition instructIOn. set N to 0
<!-- End of picture text -->

The ADC Instruction is frequentlv used in multibyte addition for the second and subsequent bytes. 

**3-43**

---

<!-- page:87 -->
**ADC A,reg - ADD REGISTER WITH CARRY TO ACCUMULATOR** 

<!-- Start of picture text -->
i
S ZACP/ON! ,. Data
xx+yy+C
" -
tillIillI2IEl r,
A xx
O.E B.C } -..A,B,C,D,E,H ".10'
H.L orLisyy ~
SP
PC mmmm __---::I mmmm +  ~ Program
IX Memory
IY
I i 10001xxx mmmm
R I t-__ -i\mmmm  +  1
1-__--1mmmm  + 2
1-__--1mmmm  +  3
ADCA reg
'-v-'
10001 xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Add the contents of Register A, B, C. D. E. H or L and the Carry status to the Accumulator. 

Suppose xx=E316. Register E contains A016' and Carry= 1. After the instruction 

<!-- Start of picture text -->
ADC A.E
executed. the Accumulator will contain 8416:
E3 1 1 10 001 1
AO 1010 0000
Carry 1
1000 0100
1 sets S to 1 fU LN~-"" ~'"It '" z 10 0
Carry, set C to 1 ' No carry, set AC to 0
1 "'1-1 =0, set P/O to 0 Addition instruction. set N to 0
<!-- End of picture text -->

has executed. the Accumulator will contain 8416: 

The ADC instruction is most frequently used in multibyte addition for the second and subsequent bytes. 

**3-44**

---

<!-- page:88 -->
###### ADC A,(HL) -ADD MEMORY AND CARRY TO ADC A,(lX+disp) ACCUMULATOR ADC A, (ly+disp)
<!-- Start of picture text -->
S ZACP!ON C Data
F IXIXIX XIO XI Memorv
....l..
A ~x ~ '::x.+yy+~ yy q
B.C
D.E ppq ,
H. L PP qq
S P
PC mmmm ~ ..l~mmm+V Program
IX Memory
IY
I I BE mmmm
R I mmm m+1
mmmm+2
mmmm+3
~
<!-- End of picture text -->

The illustration shows execution of ADC A(HL): 

<!-- Start of picture text -->
ADC A.(HL)
---.-
8E
<!-- End of picture text -->

Add the contents of memory location (specified by the contents of the HL register pair) and the Carry status to the Accumulator. 

Suppose xx=E316. yy=A016. and Carry=l. After the instruction 

<!-- Start of picture text -->
ADC A.(HL)
<!-- End of picture text -->

has executed. the Accumulator will contain 8416: 

<!-- Start of picture text -->
E3 1 1 1 0 001 1
AO 1010 0000
Carry 1
1000 0100
, 00" S 10 , fJ L N,"_""  ,,,"Ie '" Z 10 0
Carry. set C to 1 No carry. set AC to 0
1>f 1=0, set Pia to 0 Addition Instruction. set N to 0
ADC A.(IX+disp)
--..-- -.-
DD 8E d
<!-- End of picture text -->

Add the contents of memory location (specified by the sum of the contents of the IX register and the displacement digit dl and the Carry to the Accumulator. 

ADC A(lY+disp) --..-- -.- 

This instruction is Identical to ADC A.(IX+displ. except that It uses the IY register instead of the IX register. 

The ADC instruction is most frequently used In multibyte addition for the second and su bseq uent bytes. 

**3-45**

---

<!-- page:89 -->
###### ADC Hl,rp - ADD REGISTER PAIR WITH CARRY TO HAND l
<!-- Start of picture text -->
S ZACP/ON C Data
FWX  (xlx(o Ix.
A Be. DE. HL or SP
B.C '" contain yyyy
D.EH.L xx xx ~xxx+yyyy
...... +c
SP -
PC IX IY mmmm ~~mmm+2 - Memorv Program
I • - ED mmmm
R I 01xxl0l0 mmmm + 1
mmmm+2
t---...... mmmm + 3
l2t
ED 01 X X 1010
-.-00 for rp IS register pair Be
01 for rp is register pair DE
10 for rp is register pair HL
11 for rp IS Stack Pointer
<!-- End of picture text -->

Add the 16-blt value from either the BC. DE. HL register pair or the Stack POinter. and the Carry status. to the HL register pair. 

Suppose HL contains A53616. BC contains 104416. and Carry=l. After execution of 

ADC HL.BC 

the HL register pair will coptaln: 

<!-- Start of picture text -->
A536 1010010100110110
1044 0001000001000100
Carry 1
1011010101111011
1 "" 510 1 V t Noo - rero re,,1t '" Zto  a
No carry. set C to 0"'( No carry. set AC to 0
0"'"0=0. set P/O to 0 Addition instruction. set N to 0
<!-- End of picture text -->

The ADC Instruction is most frequently used In multibyte addition for the second and subsequent bytes. 

**3-46**

---

<!-- page:90 -->
<!-- Start of picture text -->
ADD A,data - ADD IMMEDIATE TO ACCUMULATOR
:mmrm s Z AcP/o N m C xx I ~~" Data I
=--:'"~>-
B.C
D.E
H.L
SP -
PC mmmm .;&~mmm+!) Program
IX - Memory
IY
I I C6 mmmm
R I yy mmmm+l
mmmm+2
mmmm+3
ADD A. data
--...-. -.-
C6 yy
<!-- End of picture text -->

Add the contents of the next program memory byte to the Accumulator. 

Suppose xx=3A 16. yy= 7C 16. and Carry=O. After the instruction 

ADD A.7CH 

has executed. the Accumulator will contain 8616: 

<!-- Start of picture text -->
3A 001 1 1010
7C = 0 1 1 1 1 1 0 0
101 1 01 10
1 "" S to 1 r LNoo."rn re'"It. '"  Z to 0
-
No carry. set C to 0 Carry. set AC to 1
Oolf 1=1. set P/O to 1 Addition instructIOn. set N to 0
<!-- End of picture text -->

This is a routine data manipulation instruction. 

**3-47**

---

<!-- page:91 -->
**ADD A,reg - ADD CONTENTS OF REGISTER TO ACCUMULATOR** 

<!-- Start of picture text -->
S Z Ac P/O N C Data
FI x  I x I x I x I  0  Ixl
f. '" x::- yy )
A xx
B.C ~Io'
D,E } --'A.B.C.D,E.
HorL,syy
H,L SP - ~
PC mmmm - ---:;;'mmm +v Program
IX Memory
IV
I I 10000xxx mmmm
R I mmmm+1
1---""'""1  mmmm + 2
t-----t mmmm + 3
ADD reg
-..--' -.-
10000 xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Add the contents of Register A, B. C. D, E, H or L to the Accumulator, Suppose xx=E316, Register E contains A016' After execution of 

ADD A.E 

the Accumulator will contain 8316: 

<!-- Start of picture text -->
E3 1 1 10 001 1
AO = 1 0 1 0 0 0 0 0
1000 0011
1 "" S '0 1 r LNoo."m '''""_ '" Z 10  a
-
Carry, set C to 1 No carry. set AC to 0
1 ¥ 1=0. set P/O to 0 Addition Instruction. set N to 0
<!-- End of picture text -->

This IS a routine data manipulation instruction 

**3-48**

---

<!-- page:92 -->
**ADD A,(HL)-ADD MEMORY TO ACCUMULATOR ADD A, (IX+disp) ADD A,(lY+disp)** 

<!-- Start of picture text -->
S Z AC  Pia N C Data
F~x X X X a X Memory
A xx ~ _/ ...... xx+yy r- YY ppqq + d
B.C -
o.E
H.L
SP t
PC mmmm L-."'""':I'mmmm + D Program
IX ppqq ~ ...... Memorv
IY
I I 00 mmm m
R I 86 mmm m+ 1
L.0pqq + d)"= d mmm m+2
mmm m+3
<!-- End of picture text -->

The illustration shows execution of ADD A.(lX+disp). 

Add the contents of memory location (specified by the sum of the contents of the IX register and the displacement digit d) to the contents of the Accumulator. 

Suppose ppqq=400016. xx= 1A16, and memory location 400F16 contains 5016. After the instruction 

ADD A.(lX+OFH) 

has executed, the Accumulator will contain 6A16. 

<!-- Start of picture text -->
lA 0001 1010
50 = 0 1 0 1 0 0 0 0
01 10 1010
0"" S ,,0 fJ LNOO~";O  "w".  ,," ,,0
No carry. set C to 0 . No carry, set AC to 0
0"9"0=0; set PIO to 0 Addition instructiOn. set N to 0
~+~
FD 86 d
<!-- End of picture text -->

This Instruction IS Identical to ADD A. (lX+displ. except that It uses the IY register In stead of the IX register. 

This version of the instruction adds the contents of memory location. specified by the contents of the HL register pair. to the Accumulator. 

The ADD Instruction IS a routine data manipulation instruction. 

**3-49**

---

<!-- page:93 -->
###### ADD HL,rp - ADD REGISTER PAIR TO HAND L
<!-- Start of picture text -->
S Z ACP/D N C Data
FI ! Ix I 10  Ix I
A BC. DE. HL  or SP
contain VYVY
B.C
D.E
H.L xx xx ....---:l. " , xxxx  + YVYV
SP ......
PC mmmm .... Program
IX ~mmm+1 Memory
IVI l - 00xx1001 mmmm
R I. mmmm 1
1----; mmmm 2
....---1 mmmm 3
<!-- End of picture text -->

<!-- Start of picture text -->
1)t
00 xx 1001
OOfor rp IS register pair BC
01 for rp is register pair DE
10 for rp is register pair HL
11 for rp IS Stack POinter
<!-- End of picture text -->

Add the 16-blt value from either the BC. DE. HL register pair or the Stack Pointer to the HL register pair. 

Suppose HL contains 034A16 and BC contains 214C16. After the Instruction 

ADD HL.BC 

<!-- Start of picture text -->
has executed. the HL register pair will contain 249616.
034A 0000001101001010
214C = 0010000101001100
0010010010010110
No carry. set C to 0.J tJ.... "'lI,..- NO carry. set AC to 0
<!-- End of picture text -->

Addition instruction. set N to 0 

The ADD HL.HL instructIOn IS equivalent to a 16-bit left shift. 

**3-50**

---

<!-- page:94 -->
###### ADD xy,rp-ADD REGISTER PAIR TO INDEX REGISTER
<!-- Start of picture text -->
S Z AC PIO N C Data
FI \ Ixl \o\xl
A
S.C
D.E rr 55
H.l
SP
PC mmmm Program
~  :...·;;,mmm  +')
IX ppqq ......... ........ Memorv
IY " ...... -
I ~pqq+rr5~ l1vlll0l mmmm
R I - OOxxl00l mmmm  + 1
t-__ -Immmm  + 2
I-__ -Immmm  + 3
The illustration shows execution of ADD IX. DE.
/R
11..4- 11 01 00J¥- 1001
~ ---J ,
o  for Index register=IX 00 for rp IS register pair BC
1 for Index reglster=IY 01 for rp is register pair DE
10 for rp IS specified Index register
11 for rp is Stack POinter
<!-- End of picture text -->

The illustration shows execution of ADD IX. DE. 

Add the contents of the specified register pair to the contents of the specified Index register. 

Suppose IY contains 4FF016 and BC contains 000F16· After the instruction ADD IY.BC 

has executed. Index Register IY will contain 4FFF16· 

**3-51**

---

<!-- page:95 -->
**AND data-AND IMMEDIATE WITH ACCUMULATOR** 

<!-- Start of picture text -->
S Z AC PIO N C Data
F'xlxl lJxlo 10'
A xx I-. z  XX.VY.r
B,C
D,E
H,L
SP -
PC mmmm _-~mmm+v Program
IX I Memorv
IY
I I E6 mmmm
R I yy mmmm+ 1
mmmm+2
I------i mmmm + 3
AND data
-.- -.-
E6 yy
<!-- End of picture text -->

AND the contents of the next program memory byte to the Accumulator. 

Suppose xx=3A 16. After the Instruction 

AND 7CH 

has executed, the Accumulator will contain 3816. 

LNon-zero result. set Z to 0 

This IS a routine logical instructIOn: It IS often used to turn bits "off" For example, the Instruction 

AND 7FH 

will unconditionally set the high order Accumulator bit to O. 

**3-52**

---

<!-- page:96 -->
###### AND reg-AND REGISTER WITH ACCUMULATOR
<!-- Start of picture text -->
S Z ACP/O N C - Data
xx·yy
0 x l 1 J X lOIoi r, - "-
A xx
B.C ,~Io'
} --liIooA,B,C,D.E,
D.E
H.L HorLlsyy
PC SP mmmm :;;&-::1. ~ mmmm - + 1 ~ Program
IX ...... Memorv
IY
I I 10100xxx mmmm
R I I-__ ~mmmm +  1
I-__ -Immmm  +  2
I-__ -Immmm  +  3
AND reg
-..-
10100 xxx
000 for reg=B
001 for reg=C
010 forreg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

AND the Accumulator with the contents of ReglsterA. B, C. D. E. H or L. Save the resu It in the Accumulator. 

Suppose xx=E316' and Register E contains A016. After the instruction 

AND E 

has executed. the Accumulator will contain A016. 

AND is a frequently used logical instruction. 

**3-53**

---

<!-- page:97 -->
**AND (HL) -AND MEMORY WITH ACCUMULATOR AND (lX+disp) AND (IV +disp)** 

<!-- Start of picture text -->
S Z AC PIC N C Data
F 'XIXI11xloioi Memory
A xx __--f xx ·vv )....- VV ppqq +d
B,C 1\
D,E
H,L
SP / -
PC mmmm ~::J.mmmm+3 Program
IX ppqq - Memory
IY -
I I ppqq+dJ- FD mmmm
R I - A6 mmm m+l
d mmmm+2
t----'==------f mmmm  +  3
<!-- End of picture text -->

The illustration shows execution of AND (IY+disp), 

AND the contents of memory location (specified by the sum of the contents of the IY register and.the displacement digit d) with the Accumulator. 

Suppose xx=E316, ppqq=400016, and memory locatIOn 400F16 contains A016' After the Instruction 

AND (IY+OFH) 

has executed, the Accumulator will contain A016' 

<!-- Start of picture text -->
E3 1 1 10 01 1 1
AO = _~...:.~_~...:~_-,--~..:..~_~_~
1 sets S to  1~ LTWO 1 bitS, set PIO to 1
LNon-zero result. set Z to 0
<!-- End of picture text -->

AND (IX+disp) ~-.DO A6 d 

This instruction IS Identical to AND (IY+disp), except that It uses the IX register Instead of the IY register, 

AND the contents of the memory location (specified by the contents of the HL register pair) with the Accumulator. 

AND is a frequently used logical Instruction, 

**3-54**

---

<!-- page:98 -->
**BIT b,reg - TEST BIT b IN REGISTER reg** 

<!-- Start of picture text -->
+
s Z ACP/O N C ~ Data
"
F
lulblllulol I b )
I
A I
B.C yyy'Dyyyy
D.E
H.L
SP -
PC mmmm __ ~:::l --m mmm+2 Program
IX ...... - Memory
IY
I I CB mmmm
R I 01bbbxxx mmmm + 1
mmmm+2
t----I mmmm +  3
BIT b. reg
-.-
CB 01 ~ ~
Bit Tested Register
--Ba 000 000
1 001 001 C
2 010 010 0
3 011 011 E
4 100 100 H
5 101 101 L
6 110 111 A
7 111
<!-- End of picture text -->

Place complement of Indicated register's specified bit in Z flag of F register. 

Suppose Register C contains 1110 1111. The instruction BIT 4.C will then set the Z flag to 1. while bit 4 In Register Cremains O. Bit a IS the least significant bit. 

**3-55**

---

<!-- page:99 -->
**BIT b,(HL) - TEST BIT b OF INDICATED MEMORY POSITION BIT b,UX+disp) BIT b,(lY+disp)** 

<!-- Start of picture text -->
5 ZACP/ON c Data
Flu!SlllulOI I Memory
A
B.C ~ - b ../ yyy'Dyyyy p. q
D.E pp
H.L qq
SP
PC mmmm I- ~:I-,. mmmm + )  2 Program
IX Memory
IY
I • CB mmmm
R I 01bbb110 mmmm+1
mmmm+2
11----1  mmmm  + 3
<!-- End of picture text -->

The illustration shows execution of BIT 4.(HL). Bit 0 IS the least significant bit. 

|BIT
-.-|b,|(HL)|
|---|---|---|
|CB 01|bbb
-.-|110|
|Bit Tested|bbb||
|0|000||
|1|001||
|2|010||
|3|011||
|4|100||
|5|101||
|6|110||
|7|111||

Test Indicated bit within memory position specified by the contents of Register HL. and place bit's complement in Z flag of the F register. 

Suppose HL contains 4000H and bit 3 In memory location 4000H contains 1. The instruction 

will then set the Z flag to 0, while bit 3 In memory location 4000H remains 1. 

Examine specified bit within memory location Indicated by the sum of Index Register IX and disp. Place the complement In the Z flag of the F register. 

**3-56**

---

<!-- page:100 -->
Suppose Index Reglste( IX contains 4000H and bit 4 of memory location 4004H IS 0, The instruction 

BIT 4, (IX +4H) 

will then set the Z flag to 1, while bit 4 of memory location 4004H remains 0, 

<!-- Start of picture text -->
JK
FD CB d 01 bbb 110
<!-- End of picture text -->

bbb IS the same as In BIT b, (HL) 

This instruction is identical to BIT b,(lX+displ. except that It uses the IY register instead of the IX register, 

<!-- Start of picture text -->
CAll label - CAll THE SUBROUTINE IDENTIFIED IN THE
OPERAND
<!-- End of picture text -->

<!-- Start of picture text -->
S Z AC Pia N C Data
I ! ! ! I I I Memorv
A - mm+3 xxxx-Z
B,C mm xxxx-1
D,E ..I::xxxx-Z xxxx
H,L ../y
SP xxxx rAI" -
PC mmmm b-~mmm+D- Program
IX - Memorv
IY
Ii I CO mmmm
R I pp mmmm+ 1
{ qq mmmm+Z
t--'-'--I mmmm  +  3
CALL label
"-v-' "-v-'
CD ppqq
<!-- End of picture text -->

Store the address of the instruction following the CALL on the top of the stack: the top of the stack is a data memory byte addressed by the Stack POinter, Then subtract 2 from the Stack POinter in order to address the new top of stack, Move the 16-bit address contained in the second and third CALL instruction object program bytes to the Program Counter. The second byte of the CALL instruction IS the low-order half of the address, and the third byte is the high-order byte, 

ConSider the Instruction sequence: 

###### SUBR 

After the instruction has executed, the address of the AND instruction is saved at the top of the stack. The Stack POinter IS decremented by 2, The instruction labeled SUBR will be executed next. 

**3-57**

---

<!-- page:101 -->
**CALL** condition.label **CALL THE SUBROUTINE IDENTIFIED IN THE OPERAND IF CONDITION IS SATISFIED** 

<!-- Start of picture text -->
CALL condition. label
T~I
11 xxx 100 pp qq
T ---000 NZConditionNon-Zero RelevantZ Flag
001 Z Zero Z
010 NC Non-Carry C
011 C Carry C
100 PO Panty Odd P/O
101 PE Parity Even P/O
110 P Sign Positive S
111 M Sign Negative S
<!-- End of picture text -->

This instruction IS identical to the CALL instructIOn. except that the Identified subroutine will be called onlv if the condition is satisfied: otherwise. the Instruction sequentially following the CALL condition instruction will be executed. 

Consider the instruction sequence: 

<!-- Start of picture text -->
CALL : COND.SUBR
_------1 condition not satisfied
AND 7CH
condition
satisfied
SUBR
<!-- End of picture text -->

If the condition IS not satisfied. the AND instruction will be executed after the CALL COND.SUBR instruction has executed. If the condition IS satisfied. the address of the AND instruction is saved at the top of the stack. and the Stack POinter IS decremented by 2. The instruction labeled SUBR will be executed next. 

**3-58**

---

<!-- page:102 -->
###### CCF - COMPLEMENT CARRY FLAG
<!-- Start of picture text -->
S ZACP/ON C
F [I::Ii:::II::I::J::J12X~!t:;; .. ii=======~"'~~ Data
A
B.C
D,E
H.L ~
SP
PC mmmrn _--l. -/ mmmm+ :v 1 Program
IX emorv
IY
I 3F' mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
CCF
3F
<!-- End of picture text -->

Complement the Carry flag. No other status or register contents are affected, 

**3-59**

---

<!-- page:103 -->
**CP data-COMPARE IMMEDIATE DATA WITH ACCUMULATOR** 

<!-- Start of picture text -->
i
S Z AC P/Q N C Data
(XW]JxDW
A xx
r---< xx-yv:r-
S,C
D,E
H,L ~
SP
PC mmmm ___ ~mmm+.D Program
IX Memorv
IY
I FE mmmm
R I vy mmmm+l
mmmm+2
mmmm+3
CP data
FE yy
<!-- End of picture text -->

Subtract the contents of the second oblect code byte from the contents of the Accumulator. treating both numbers as simple binary data. Discard the result i.e.. leave the Accumulator alone, but modify the status flags to reflect the result of the subtraction. 

Suppose xx=E316 and the second byte of the CP Instruction object code contains AO 16. After the Instruction 

###### CP OAOH 

has executed, the Accumulator will still contain E316, but statuses will be modified as follows: 

<!-- Start of picture text -->
E3 1 1 10 001 1
AO 1010 0000
0100 0011
o sets S to 0 LN,o'M' rewlt. re' Z" 0
fJ
No borrow. set C to 0 '-------No borrow, set AC to 0
1"+ 1=0, set P/O to 0 Subtract instruction. set N to 1
<!-- End of picture text -->

Notice that the resulting carry IS complemented, 

**3-60**

---

<!-- page:104 -->
###### CP reg-COMPARE REGISTER WITH ACCUMULATOR
<!-- Start of picture text -->
i ~
s Z AC P/O N C "- ,,- Data
XX-YY ")
F IxlxlxlxlJixl
1
A xx ..
B,C }-...- A,B,C,D,E,Heoo.m,,'
D,E
or Lis yy
H,l ~
SP
PC mmmm ~ --::I mmmm + 1 Program
IX ...... Memory
IY , I 10111xxx mmmm
R I ..-----1 mmmm + 1
1-__--1 mmmm +  2
..-__--1 mmmm +  3
CP reg
-.- -.-
10111 xxx
(j'Q'Q for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Subtract the contents of Register A, B, C, D, E, H or L from the contents of the Accumulator. treating both numbers as simple binary data, Discard the result: i.e" leave the Accumulator alone, but modify status flags to reflect the result of the subtraction, 

Suppose xx=E316 and Register B contains A016' After the Instruction 

CP B 

has executed, the Accumulator will still contain E316, but statuses will be modified as follows: 

<!-- Start of picture text -->
E3 = 1 1 1 0 0 0 1 1
AO = 1 0 1 0 0 0 0 0
101 00 001 1
0"" S 10 0
fJ L Noo .""  """'t. '" Z 10 0
No borrow, set C to 0 - No borrow. set AC to 0
1 ¥ 1=0, set P/O to 0 Subtract instruction, set N to 1
<!-- End of picture text -->

Notice that the resulting carry IS complemented, 

**3-61**

---

<!-- page:105 -->
**CP (Hl) - COMPARE MEMORY WITH ACCUMULATOR CP (lX+disp) CP (lY +disp)** 

<!-- Start of picture text -->
, ,
~ Data
Ixlxlxlxlllx' Memory
- "-
A xx yy qq
---< XX-yy.r-
B.C
D.E
H.L PP qq P t
SP -
PC mmmm ~mmm+~ Program
IX - Memory
IY
I BE m mmm
R I mmmm+l
mmmm+2
mmmm+3
~
<!-- End of picture text -->

The illustration shows execution of CP (HL!: 

<!-- Start of picture text -->
CP (HL!
~
BE
<!-- End of picture text -->

Subtract the contents of memory location (specified by the contents of the HL register pair) from the contents of the Accumulator. treating both numbers as simple binary data. Discard the result: I.e.. _leave_ the Accumulator alone. but modify status flags to reflect the result of the subtraction. 

Suppose xx=E316 and yy=A016. After executIOn of 

CP (HU 

the Accumulator will still contain E316. but statuses will be modified as follows: 

<!-- Start of picture text -->
E3 1 1 10 001 1
AO = 0 1 1 0 0 0 0 0
0100 0011
0"" S ,,0 fJ LNoo.w",,"". '" '<00
No borrow. set C to 0 . No borrow. set AC to-O
1 ¥ 1=0. set P 10 to 0 Subtract instruction. set N to 1
<!-- End of picture text -->

Notice that the resulting carry IS complemented. 

CP (IX+disp) -...-- -,DO BE d 

**3-62**

---

<!-- page:106 -->
Subtract the contents of memory location (specified by the sum of the contents of the IX register and the displacement _value_ d) from. the contents of the Accumulator. treatIng both numbers as simple binary data. Discard the result I.e., _leave_ the Accumulator alone. but modify status flags to reflect the result of the subtraction. 

This instruction IS Identical to CP (IX +disp), except that It uses the IY register Instead of the IX register. 

**CPO - COMPARE ACCUMULATOR WITH MEMORY. DECREMENT ADDRESS AND BYTE COUNTER** 

<!-- Start of picture text -->
t '- xx-yy ...J.. r
5 Z ACP/ON C' Data
F [i Jx Ix r{! 1 reset Set if otherwise BC-1 ';'0. L lluu-1  ') Memory
A xx "/
B.C tt uu "I - VV pp
D.E .-rrf' ppqq-1 •qq
H.L pp qq "'*" - 1
SP
PC mmmm t-.... Program
IX Memory
IV mmmm+v
I I ED mmmm
R I A9 m mmm+l
I- __ ~ mmmm  +  2
1----1 mmmm  + 3
CPO
'-v-"
ED A9
<!-- End of picture text -->

Compare the contents of the Accumulator with the contents of memory location (specified by the HL register pair), If A IS equal to memory. set Z flag. Decrement the HL and BC register pairs. (BC IS used as the Byte Counter.) 

**3-63**

---

<!-- page:107 -->
Suppose xx=E316. ppqq=400016. BC contains 000116. and yy=A016· After the Instruction 

<!-- Start of picture text -->
CPO
<!-- End of picture text -->

has executed. the Accumulator will still contain E316. but statuses will be modified as follows: 

<!-- Start of picture text -->
E3 1 1 10 001 1
AO 1010 0000
0100 0011
oOO~ S "  o.J }.J LN,"~""  ""It. 001 Z " 0
l,-_ ----No borrow. set AC to 0
<!-- End of picture text -->

The P _10_ flag will be reset because BC-1 =0 

Subtract Instruction _involved._ set N to 1 

Carry not affected. 

The HL register pair will contain 3FFF16. and BC=O. 

###### CPDR-COMPARE ACCUMULATOR WITH MEMORY. DECREMENT ADDRESS AND BYTE COUNTER. CONTINUE UNTIL MATCH IS FOUND OR BYTE COUNTER IS ZERO
CPDR ~ ED B9 

ThiS instruction IS Identical to CPO. except that it IS repeated until a match is found or the byte counter is zero. After each data transfer. Interrupts will be recognized and two refresh cycles will be executed. 

Suppose the HL register pair contains 500016. the BC register pair contains 00FF16. the Accumulator contains F916. and memory has contents as follows: 

|Location|Contents|
|---|---|
|500016
4FFF16
4FFE16
4FF016
4FFC16
4FFB16|AA16
BC16
1916
7A16
F916
0016|

After execution of 

###### CPDR 

the P/O flag will be 1. the Z flag will be 1. the HL register pair will contain 4FFB16. and the BC register pair will contain 00FA16. 

**3-64**

---

<!-- page:108 -->
**CPI-COMPARE ACCUMULATOR WITH MEMORY. DECREMENT BYTE COUNTER. INCREMENT ADDRESS** 

<!-- Start of picture text -->
i xx-yy .J. r
s Z ACP/ON C Data
F e X IXI x I  \£:£!Jet• resetif otherwiseBC-l ,. 0, L tluu-l - Memorv
A xx "/
B,C tl uu I.tIII" yv q
D,E Ppqq'+l)
H,L pp qq r;..a--
SP ppq t
PC mmmm ~ Program
IX "' - ' ltiI.. Memorv
IY
~mmm+v
I I ED m mmm
R I Al mmmm+l
mmmm+2
t----I mmmm + 3
CPI
-..--
ED A1
<!-- End of picture text -->

Compare the contents of the Accumulator with the contents of memory location (specified by the HL register pair!, If A IS equal to memory, set the Z flag, Increment the HL register pair and decrement the Be register pair (BC IS used as Byte Counter!, Suppose xx=E316, ppqq=400016, BC contains 003216, and yy=E316' After the instruction 

CPI 

has executed, the Accumulator will still contain E316' but statuses will be modified as follows: 

The P/O flag will be set because BC-1 oF 0, 

Subtract Instruction Involved, set N to 1. 

Carry not affected. 

The HL register pair will contain 400116, and BC will contain 003116. 

**3-65**

---

<!-- page:109 -->
###### CPIR-COMPARE ACCUMULATOR WITH MEMORY. DECREMENT BYT.E COUNTER. INCREMENT ADDRESS. CONTINUE UNTIL MATCH IS FOUND OR BYTE COUNTER IS ZERO
CPIR 

-..-..- 

ED B1 

This instruction IS Identical to CPI. except that it IS repeated until a match IS found or the byte counter is zero. After each data transfer interrupts will be recognized and two refresh cycles will be executed. 

Suppose the HL register pair contains 450016. the BC register pair contains 00FF16. the Accumulator contains F916. and memory has contents as follows: 

|Location
---|Contents
---|
|---|---|
|450016
4501 16
450216|AA16
1516
F916|

After execution of 

###### CPIR 

the P /0 flag will be 1. and the Z flag will be 1. The HL register pair will contain 450316. and the BC register pair will contain 00FC16. 

**3-66**

---

<!-- page:110 -->
###### CPL- COMPLEMENT THE ACCUMULATOR
<!-- Start of picture text -->
S ZACP/ON c Data
FOJI[]:[O
-~
A xx ::::""""1 xx
)
B,C ....... -
D,E
H,L ~
SP
PC mmmm ~"""'mmmm+) Program
IX - emorv
IY
I 2F· mmmm
R I mmmm+ 1
mmmm+2
mmmm+3
~
CPL
2F
<!-- End of picture text -->

Complement the contents of the Accumulator. No other register's contents are affected. 

Suppose the Accumulator contains 3A16· After the instruction 

CPL 

has executed, the Accumulator will contain C516· 

3A = 001 1 1010 Complement = 1 1 00 0101 

This IS a routine logical Instruction. You need not use it for binary subtraction: there are special subtract instructions (SUB, SBC). 

**3-67**

---

<!-- page:111 -->
**DAA - DECIMAL ADJUST ACCUMULATOR** 

<!-- Start of picture text -->
S ZACP/ON C Data
nXlxlxlxl Ixl
A xx I.-.. .!"Cpnvert _deCimal t:)
B.C
D.E
H.L
SP
PC mmmm I.-.. ~mmm+~ Program
IX emorY
IY
I I 27 mmmm
R I mmmm+1
mmmm+2
mmmm+3
~
DAA
27
<!-- End of picture text -->

Convert the contents of the Accumulator to binary-coded decimal form. This instruction should only be used after adding or subtracting two BCD numbers: i.e.. look upon ADD DAA or ADC DAA or INC DAA or SUB DAA or SBC DAA or DEC DAA or NEG DAA as compound. decimal arithmetic Instructions which operate on BCD sources to generate BCD answers. 

Suppose the Accumulator contains 3916 and the B register contains 4716. After the instructions 

ADD B 

DAA 

have executed. the Accumulator will contain 8616. not 8016. 

_l80_ CPU logic uses the values In the Carry and Auxiliary Carry. as well as the Accumulator contents. In the Decimal Adjust operation. 

**3-68**

---

<!-- page:112 -->
<!-- Start of picture text -->
DEC reg - DECREMENT REGISTER CONTENTS
5 Z ACP/O N C Data
F[[IXIX I x 1 1 LI
A
B.C
D.E }L C,,""UB. C. D. E.  of H.A
H.l SP orL,syy - ~
PC mmmm :.:- :I~mmm  + ~ Program
IX Memorv
IY
I i OOxxxl0l mmmm
R i I-__ -Immmm  +  1
I-__ -Immmm  +  2
1-__ -1  mmmm  +  3
R
00 xxx 101
-,-
000 for reg=B
001 for reg=C
010 forreg=D
011 for reg=E
100 for reg=H
101 forreg=L
111 for reg=A
<!-- End of picture text -->

Subtract 1 from the contents of the specified register. Suppose Register A contains 5016. After execution of DEC A 

Register A will contain 4F16. 

**3-69**

---

<!-- page:113 -->
**DEC rp - DECREMENT CONTENTS OF SPECIFIED REGISTER DEC IX PAIR DECIY** 

<!-- Start of picture text -->
S Z AC PIO N C Data
FI ! ! ! I
A
S.C
D.E ~COO,,"" DE. HL  or  " SP "
H.L IS YYYY ~
SP
PC mmmm _--~mmm+v Program
IX Memorv
IY
I I OOxxl0ll mmmm
R L mmmm+l
t----; mmmm + 2
t-----I  mmmm + 3
<!-- End of picture text -->

The illustratIOn shows execution of DEC rp: 

<!-- Start of picture text -->
1l
00 xx 1011
<!-- End of picture text -->

-.- 

00 for rp IS register pair BC 01 for rp IS register pair DE 10 for rp IS register pair HL 11 for rp IS Stack POinter 

Subtract 1 from the 16-blt value contained In the specified register pair. No status flags are affected. 

Suppose the Hand L registers contain 2F0016. After the instruction 

DEC HL 

has executed. the Hand L registers will contain 2EFF16. 

Subtract 1 from the 16-blt value contained In the IX register. 

Subtract 1 from the 16-blt value contained In the IY register. 

Neither DEC rp. DEC IX nor DEC IY affects any of the status flags. ThiS IS a defect in the Z80 instruction set. Inhented from the 8080. Whereas the DEC reg instruction is used In Iterative instruction loops that use a counter with a value of 256 or less. the DEC rp (DEC IX or DEC IY) instruction must be used if the counter value is more than 256. Since the DEC rp Instruction sets no status flags. other instructions must be added to simply 

**3-70**

---

<!-- page:114 -->
test for a zero resu It. This IS a typical loop form: 

LD DE. DATA :LOAD INITIAL 16-81T COUNTER VALUE LOOP :FIRST INSTRUCTION OF LOOP DEC DE :DECREMENT COUNTER LD A.D TO TEST FOR ZERO. MOVE D TO A OR E :THEN OR A WITH E JP NZ.LOOP :RETURN IF NOT ZERO 

**DEC (HLl - DECREMENT MEMORY CONTENTS DEC (IX+disp) DEC (lY+disp)** 

<!-- Start of picture text -->
S Z AC P/O N C Data
F([lxjxJXJ1!
A yy-l VV
S.C P;
D.E
H.L pp qq
SP
PC mmmm ;;;&'""::;;'mmm + ~ Program
IX Memory
IV
I I 35 m mmm
R I m mmm+l
mmmm+2
mmmm+3
~
<!-- End of picture text -->

The illustration shows execution of DEC (HL): 

<!-- Start of picture text -->
DEC (HL)
'-v-"
35
<!-- End of picture text -->

Subtract 1 from the contents of memory location (specified by the contents of the HL register paid. 

Suppose ppqq=450016. yy=5F16' After execution of 

DEC (HL) 

memory location 450016 will contain 5E16. 

<!-- Start of picture text -->
5F = 0 1 0 1 1 1 1 1
-01 = 1 111 1 111
10101 1 1 10
__ 0 "" S to O.JJ  r L Noo ."" ",olt. '" Z to 0
1 ¥ 1=0. set P 10 to 0 - No borrow, set AC to 0
<!-- End of picture text -->

Subtract instruction, set N to 1 

3-71

---

<!-- page:115 -->
Subtract 1 from the contents of memory location (specified by the sum of the contents of the IX register and the displacement value dl. 

This instruction is Identical to DEC (IX+displ. except that it uses the IY register instead of the IX register. 

**01 - DISABLE INTERRUPTS** 

<!-- Start of picture text -->
S Z AC Pia N C Data
FI I i I I I I
A
S.C
D.E
H.L
SP ,. -
PC mmmm t-.~ mmmm+l Program
IX ...... - emorv
IY
I I F3 mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
01
F3
<!-- End of picture text -->

When this instruction is executed. the maskable interrupt request IS disabled and the INT input to the CPU will be Ignored. Remember that when an interrupt is acknowledged. the maskable interrupt IS automatically disabled. 

The maskable interrupt request remainS disabled until It IS subsequently enabled by an EI instruction. 

No registers or flags are affected by this instruction. 

**3-72**

---

<!-- page:116 -->
**DJNZ disp - JUMP RELATIVE TO PRESENT CONTENTS OF PROGRAM COUNTER IF REG B IS NOT ZERO** 

<!-- Start of picture text -->
S ZACP/ON Data
C C xx-1 )
I I I I I I I
T..
A
S.C xx
D.E
H.L
~
SP
PC mmmm I-. ~:::l ........ {dd mmmm+ -2l + 2 Program
IX Memorv
IY
I I 10 mmmm
R I T dd-2 mmmm+ 1
mmmm+2
mmmm+3
DJNZ disp
----
10 dd-2
<!-- End of picture text -->

Decrement Register B. If remaining contents are not zero. add the contents of the DJNZ Instruction object code second byte and 2 to the Program Counter. The lump is measured from the address of the Instruction operation code. and has a range of -126 to +129 bytes. The Assembler automatically adjusts for the tWice-Incremented PC. 

If the contents of B are zero after decrementing. the next sequential Instruction IS executed. 

The DJNZ instruction IS extremely useful for any program loop operation. since the one Instruction replaces the typical "decrement-then-branch on condition" instruction sequence. 

###### EI- ENABLE INTERRUPTS
<!-- Start of picture text -->
S Z AC PIO N C Data
diLl! []
A
B.C
D.E
H.L
SP .-
PC mmmm ~~::I mmmm+ 1 Program
IX "- emorv
IY
I I FB mmmm
R I mmmm+ 1
mmmm+2
mmmm+3
~
<!-- End of picture text -->

**3-73**

---

<!-- page:117 -->
EI 

FB 

Execution of this instruction causes interrupts to be enabled. but not until one more instruction executes. 

Most Interrupt service routines end with the two instructions: 

EI :ENABLE INTERRUPTS RET :RETURN TO INTERRUPTED PROGRAM 

If Interrupts are processed serially. then for the entire duration of the interrupt service routine all maskable interrupts are disabled - which means that In a multi-interrupt application there IS a Significant possibility for one or more Interrupts to be pending when any Interrupt service routine completes execution. 

If Interrupts were acknowledged as soon as the EI instructions had executed, then the Return Instruction would not be executed. Under these circumstances. returns would stack up one on top of the other - and unnecessarily consume stack memory space. This may be illustrated as follows: 

<!-- Start of picture text -->
Interrupt
Interrupt service routine
<!-- End of picture text -->

By inhibiting Interrupts for one more instruction following execution of EI. the Z80 CPU ensures that the RET instruction gets executed in the sequence: 

EI :ENABLE INTERRUPTS RET ;RETURN FROM INTERRUPT 

It IS not uncommon for interrupts to be kept disabled while an interrupt service routine is executing. Interrupts are processed serlallv: 

<!-- Start of picture text -->
7'-\- 7'"'"'"\ -
Interrupt service routine Interrupt service routine
<!-- End of picture text -->

**3-74**

---

<!-- page:118 -->
###### EX AF,AF' -EXCHANGE PROGRAM STATUS AND ALTERNATE PROGRAM STATUS
<!-- Start of picture text -->
Alternate
S Z ACP/ON C
I I I I I I - Register Set
F'
A H A'
B',C'
B.C
D.E D',E'
H.L § H',L'
SP
PC mmmm _~-t'mmmm +  ~ Program
IX emorY
IY
I I 08· mmmm
R I mmmm+ 1
mmmm+2
mmmm+3
~
EX AF.AF
~
08
<!-- End of picture text -->

The two-byte contents of register pairs AF and AT are exchanged. 

Suppose AF contains 4F9916 and AT contains lOAA 16· After execution of EX AF,AF 

AF will contain lOAA16 and AF will contain 4F9916. 

**3-75**

---

<!-- page:119 -->
###### EX DE,HL - EXCHANGE DE AND HL CONTENTS
<!-- Start of picture text -->
SZACP/ONC Data
FO:I 10
A
S,C
D,E pp qq
H,LSP xx VV ;..: d » - ~
PC mmmm " --~mmm+~ Program
IX - emorv
IY
I I ES mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
EX DE,HL
~
EB
<!-- End of picture text -->

The D and E registers' contents are swapped with the Hand L registers' contents, 

Suppose pp=0316, qq=2A 16, xx=4116 and yv=FC 16, After the instructIOn 

EX DE,HL 

has executed, H will contain 0316, L will contain 2A 16, 0 will contain 4116 and E will contain FC 16, 

The two Instructions: 

EX DE,HL LD A,(HL) 

are equivalent to: 

but if you want to load data addressed by the D and E register into the B register, 

EX DE,HL LD B,(HL) 

has no single instruction equivalent. 

**3-76**

---

<!-- page:120 -->
###### EX (SP) ,HL - EXCHANGE CONTENTS OF REGISTER AND EX (SP),IX TOP OF STACK EX (SP),IY
<!-- Start of picture text -->
S ZACP/ON C
Data
FI I I I I I I Memory
A qq ssss
B.C pp ssss+ 1
D.E • • ssss  + 2
H.L xx yy
SP ssss ,
PC mmmm _~ mmmm+l Program
IX - Memory
IY
I I E3 mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
<!-- End of picture text -->

The illustration shows execution of EX (SP).HL. 

Exchange the contents of the L register with the top stack byte. Exchange the contents of the H register with the byte below the stack top. 

Suppose xx=2116. yv=FA16. pp=3A16. qq=E216. After the Instruction 

has executed. H will contain 3A 16. L will contain E216 and the two top stack bytes will contain FA16 and 2116 respectively. 

The EX (SPl.HL Instruction is used to access and manipulate data at the top of the stack. 

Exchange the contents of the IX register's low-order byte with the top stack bvte. Exchange the IX register's high-order byte with the byte below the stack top. 

This Instruction IS identical to EX (SPl.IX. but uses the IY register Instead of the IX register. 

**3-77**

---

<!-- page:121 -->
###### EXX - EXCHANGE REGISTER PAIRS AND ALTERNATE REGISTER PAIRS
<!-- Start of picture text -->
5 Z AC PIG N C Altemate
FI I I I I I Regtster Set
F'
A
B,CD,EH,L }. .. { ffi ~"'.C' H',L'D',E'
SPPC mmmm __~fmmmm+v Program
IX emorv
IY
. D9· mmmm
I I
R I mmmm+l
mmmm+2
mmmm+3
~
EXX
09
<!-- End of picture text -->

The contents of register pairs BC, DE and HL are swapped with the contents of register pairs B'C', D'E', and H'L' 

Suppose register pairs BC, DE and HL contain 490116, 5F0016 and 725116 respectively, and register pairs B'C', D'E', H'L' contain 000016, lOFF16 and 333316 respectively. After the execution of 

EXX 

the registers will have the following contents: 

BC: 000016: DE. lOFF16: HL: 333316: 

B'C' 490116: D'E' 5F0016: H'L' 725116 

This instruction can be used to exchange register banks to provide very fast Interrupt response times, 

**3-78**

---

<!-- page:122 -->
<!-- Start of picture text -->
HALT
<!-- End of picture text -->

<!-- Start of picture text -->
S ZACP/ONC Data
FI I I
A
B,C
D,E
H,L
SP -
PC mmmm ..... ~mmm+~ Program
IX emorv
IY
I I 76 mmmm
R mmmm+ 1
mmmm+2
mmmm+3
~
HALT
76
<!-- End of picture text -->

When the HALT instruction IS executed, program execution ceases, The CPU requires an interrupt or a reset to restart execution, No registers or statuses are affected: however, memory refresh logic continues to operate, 

**3-79**

---

<!-- page:123 -->
###### 1M 0 -INTERRUPT MODE 0
<!-- Start of picture text -->
5 Z ACP/0N C Data
F I I I I I I I
A
S.C
D.E
H.L
~
SP -
PC mmmm L-....::I mmmm + 2 Program
IX - Memory
IY
I I ED mmmm
R I 46 mmmm+ 1
I-----i mmmm +  2
1------lI mmmm +  3
IMO
--.---
ED 46
<!-- End of picture text -->

This instruction places the CPU In interrupt mode O. In this mode. the interrupting deVice will place an instructIOn on the Data Bus and the CPU will then execute that instruction. No registers or statuses are affected. 

###### 1M 1 -INTERRUPT MODE 1
This instruction places the CPU In Interr.upt mode 1. In this mode. the CPU responds to an Interrupt by executing a restart (RST) to location 003816. 

###### 1M 2 -INTERRUPT MODE 2
This instruction places the CPU In interrupt mode 2. In this mode. the CPU performs an indirect call to any specified location In memory. A 16-bit address IS formed uSing the contents of the Interrupt _Vector_ (I) register for the upper eight bits. while the lower eight bits are supplied by the interrupting device. Refer to Chapter 12 for a full descnption of interrupt modes. No registers or statuses are affected by this instruction. 

**3-80**

---

<!-- page:124 -->
###### IN A.(port) -INPUT TO ACCUMULATOR
<!-- Start of picture text -->
S Z AC P/O N C + Data
I I I I I I I I I/O port yy 14-
A I
B.C
D.E
H.l ~
SP
PC mmmm Program
IX I-. -=<:mmm  +,V Memory
IV
I I DB mmmm
R I YV mmmm+ 1
mmmm+2
mmmm+3
---IN A. '-v-'(port)
DB yy
<!-- End of picture text -->

Load a byte of data Into the Accumulator from the I/O port (identified by the second IN instruction object code byte). 

Suppose 3616 is held In the buffer of I/O port 1A 16. After the instruCtion 

IN A.(lAH) 

has executed. the Accumulator will contain 3616. 

The IN Instruction does not affect any statuses. 

Use of the IN Instruction IS very hardware dependent. Valid I/O port addresses are determined by the way in which I/O logic has been Implemented. It IS also possible to deSign a microcomputer system that accesses external logiC uSing memory reference instructions with specific memory addresses. 

**3-81**

---

<!-- page:125 -->
###### INC reg -INCREMENT REGISTER CONTENTS
<!-- Start of picture text -->
S Z AC plo N C
Flxlxlxlxlol I
A
DE B.C ~e-"oB. C. D. E. ..H  or
H.l SP LIs - YV
PC mmmm _.--3.. _ / mmmm + V 1 Program
IX Memorv
IY
I OOxxx 100 mmmm
R I mmmm+l
1----1 mmmm + 2
1----1  mmmm + 3
it
00 xxx 100
000 for reg=B
001 for reg=C
010 for reg=D
all for reg=E
100 for reg =H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Add 1 to the contents of the specified register. 

Suppose Register E contains A816. After execution of 

<!-- Start of picture text -->
INC E
<!-- End of picture text -->

Register E will contain A916. 

3-82

---

<!-- page:126 -->
**INC rp -INCREMENT CONTENTS OF SPECIFIED REGISTER PAIR INC IX INC IV** 

<!-- Start of picture text -->
F[!S Z n AC PIO ] N  [ C ] Data
B.C A } Co~mOC DE. HL or SP
D,E
H,LSP PC mmmm :;;a:-:I--'15 " mmmmYYYY - + 1 ~ Program
IX ...... - Memory
IY
I I OOxxOO11 mmmm
R I f-__-Immmm  +  1
mmmm+2
f----I mmmm  +  3
The illustration shows execution of INC rp:
~
00 xx 0011
<!-- End of picture text -->

The illustration shows execution of INC rp: 

00 for rp IS register pair BC 01 for rp IS register pair DE 10 for rp IS register pair HL 11 for rp IS Stack POinter 

Add 1 to the 16-bit value contained In the specified register pair. No status flags are affected. 

Suppose the D and E registers contain 2F7 A16. After the instruction 

INC DE 

has executed. the D and E registers will contain 2F7B16. 

Add 1 to the 16-blt value contained In the IX register. 

Add 1 to the 16-blt value contained in the IY register. 

Just like the DEC rp. DEC IX and DEC IY, neither INC rp. INC IX nor INC IY affects any status flags. This is a defect In the Z80 instruction set inherited from the 8080. 

3-83

---

<!-- page:127 -->
**INC (HL) -INCREMENT MEMORY CONTENTS INC (IX+disp) INC (lY+disp)** 

<!-- Start of picture text -->
S Z AC Pia N C Data
'xixlxlxioi I Memory
-
A ( yy+l I:!.- yy ppqq + d
B.C - ./
D.E
H.L
SP t
PC mmmm ~ - .. ::l  /" mmmm + V 3 Program
IX ppqq Memory
IV
I DD mmmm
R I - 34 mmmm+ 1
~pqq+d~ d mmmm+2
- m mmm+3
<!-- End of picture text -->

The illustration shows execution of INC (IX+d): 

<!-- Start of picture text -->
INC (IX+disp)
"-v-' -.-
DO 34 d
<!-- End of picture text -->

Add 1 to the contents of memory location (specified by the sum of the contents of Register IX and the displacement value d). 

Suppose ppqq=400016 and memory location 400F16 contains 3616. After execution of the instruction 

INC (IX+OFH) 

memory location 400F16 will contain 3716. 

<!-- Start of picture text -->
36 = 001 1 0110
1
01011
o sets S to 0 r 01 1 LNoo.",o 1 re"'t ," Z" 0
Carry status not affected I No carry. set AC to 0
...
O¥O=O. set PIO to 0 Addition instruction. set N to 0
INC (IY+disp)
"-v-' -.-
FD 34 d
<!-- End of picture text -->

This Instruction IS Identical to INC (IX+disp). except that it uses the IY register Instead of the IX register. 

Add 1 to the contents of memory location (specified by the contents of the HL register pair). 

**3-84**

---

<!-- page:128 -->
###### IND -INPUT TO MEMORY AND DECREMENT POINTER
<!-- Start of picture text -->
-
s Z ACP/O N C C xx-l ) t Data
lulxlulull! , I/O port yy I Memory
I
A ppqq
S.C xx yy
D.E .....I'" ppqq-l
H.l pp qq I..-
SP
PC mmmm ~ - Program
IX mmmm+2 Memory
IY -
I I ED mmmm
R I AA mmmm+ 1
mmmm+2
i-----1  mmmm + 3
<!-- End of picture text -->

<!-- Start of picture text -->
INo
-.--
<!-- End of picture text -->

ED AA 

Input from I/O port (addressed by Register C) to memory location (specified by HU. Decrement Registers Band HL. 

Suppose _xx=0516._ yy=1516. ppqq=240016. and 1916 IS held in the buffer of I/O port 1516. After the instruction 

###### INo 

has executed. memory location 240016 will contain 1916. The B register will contain 0416 and the HL register pair 23FF16· 

###### INDR -INPUT TO MEMORY AND DECREMENT POINTER UNTIL BYTE COUNTER IS ZERO
INoR 

-.-- 

INoR IS Identical to IND. but IS repeated until Register B=O. 

Suppose Register B contains 0316. Register C contains 1516. and HL contains 240016. The following sequence of bytes IS available at I/O port 1516: 

1716.5916 and AE16 

After the execution of 

INoR 

the HL register pair will contain 23Fo16 and Register B will contain zero, and memory locations will have contents as follows: 

|Location
Contents|
|---|
|2400
23FF
23FE
1716
5916
AE16|

This instruction is extremely useful for loading blocks of data from an Input device Into memory. 

**3-85**

---

<!-- page:129 -->
**INI - INPUT TO MEMORY AND INCREMENT POINTER** 

<!-- Start of picture text -->
5 Z AC Pia N C Data
I I I I I I I I/O port yy I Memory
A IL__..... I===~ ppqq
B.C xx VV - ~
D.E
t----::7'"---+---=.::----i-~~~ ppqq +  1
H.L pp qq ~-
SP
PC mmmm ~ - Program
IX ~mmm+v Memory
IV
I ED mmmm
R I A2 mmmm+ 1
mmmm+2
I-----f mmmm  +  3
INI
-..--
ED A2
<!-- End of picture text -->

Input from I/O port (addressed by Register CI to memory location (specified by HL). Decrement Register B: Increment register pair HL 

Suppose xx=0516. yy= 1516. ppqq=240016. and 1916 IS held In the buffer of I/O port 15 16. 

After the instruction 

###### INI 

has executed. memory location 240016 will contain 1916. The B register will contain 0416 and the HL register pair 240116. 

###### INIR -INPUT TO MEMORY AND INCREMENT POINTER UNTIL BYTE COUNTER IS ZERO
INIR 

-..-- 

INIR IS Identical to IN!. but IS repeated until Register B=O. 

Suppose Register B contains 0316. Register C contains 1516. and HL contains 240°16. The following sequence of bytes IS available at I/O port 1516' 

1716. 5916 and AE16 

After the execution of 

###### INIR 

the HL register pair will contain 240316 and Register B will contain zero. and memory locations will have contents as follows: 

|Location|Contents|
|---|---|
|2400
2401
2402|1716
59 16
AE16|

ThiS instruction IS extremely useful for loading blocks of data from a deVice Into memory. 

**3-86**

---

<!-- page:130 -->
###### IN reg,le) -INPUT TO REGISTER
<!-- Start of picture text -->
Ixlxlolxlol S Z ACP/O N C I I/O • port yy I Data
A .1
S.C Register
A. B. C. D. E.
D.E H  or L
H.L
SP "
PC mmmm _ _--::I mmmm + 2 Program
IX ........ Memorv
IY
I I ED mmmm
R I 01xxxOOO mmmm + 1
mmmm+2
.....----I mmmm +  3
<!-- End of picture text -->

<!-- Start of picture text -->
K-
ED 01 xxx 000
000 for reg=B
001 for reg=C
010 for reg=D
all for reg=E
100 for reg=H
101 forreg=L
111 for reg=A
110 for setting of status flags without
changing registers
<!-- End of picture text -->

Load a byte of data Into the specified register (reg) from the I/O port (identified by the contents of the C register). 

Suppose 4216 is held In the buffer of I/O port 3616. and Register C contains 3616. After the Instruction 

IN D.(C) 

has executed. the D register will contain 4216. 

During the execution of the instruction. the contents of Register B are placed on the top half of the Address Bus. making It possible to extend the number of addressable I/O ports. 

**3-87**

---

<!-- page:131 -->
**JP label - JUMP TO THE INSTRUCTION IDENTIFIED IN THE OPERAND** 

<!-- Start of picture text -->
S Z AC PIO N C Data
F ""1_....."--'-_....1_'
A
B.C
D.E
H.L
SP
PC mmmm Program
IX ..-( ppqq) Memory
IY
I I C3 mmmm
R I 1 I qq mmmm+ 1
I pp mmmm+2
mmmm+3
JP label
-.- '-.,,-'
C3 ppqq
<!-- End of picture text -->

Load the contents of the Jump instruction obJect code second and third bytes Into the Program Counter: thiS becomes the memory address for the next instruction to be executed. The prevIous Program Counter contents are lost 

In the follOWing sequence: 

<!-- Start of picture text -->
JP NEXT
AND 7FH
<!-- End of picture text -->

NEXT CPL 

The CPL instruction will be executed after the JP instruction. The AND instruction will never be executed. unless a Jump instruction somewhere else In the instruction sequence lumps to thiS instruction. 

**3-88**

---

<!-- page:132 -->
###### **JP** condition, label- **JUMP TO ADDRESS IDENTIFIED IN THE OPERAND IF CONDITION IS SATISIFED** 

<!-- Start of picture text -->
JP condo label
HI
11 cc 010 ppqq
I Condition Relevant Flag
000 NZ Non-Zero Z
001 Z Zero Z
010 NC No Carry C
all C Carry C
100 PO Parrty Odd Pia
101 PE Parrty Even Pia
110 P Sign Positive S
111 M Sign Negative S
<!-- End of picture text -->

This Instruction IS Identical to the JP Instruction. except that the lump will be performed only if the condition IS satisfied: otherwise. the Instruction sequentially followIng the JP condition Instruction will be executed. 

Consider the Instruction sequence 

<!-- Start of picture text -->
JP COND.LABEL
I condition not satisfied
7CH
condition
satisfied AND +
LABEL OR B
<!-- End of picture text -->

After the JP cond.label Instruction has executed. if the condition IS satisfied then the OR Instruction will be executed. If the condition IS not satisfied. the AND Instruction. being the next sequential Instruction. IS executed. 

**3-89**

---

<!-- page:133 -->
**JP (Hll - JUMP TO ADDRESS SPECIFIED BV CONTENTS JP (IX) OF 16-BIT REGISTER JP (IV)** 

<!-- Start of picture text -->
S Z ACPfON C Data
FCIIIIIJ
A
B.C
D.E
H.L pp qq
SP
PC mmmm ~ Program
IX emorv
IY
I E9 mmmm
R I mmmm+1
mmmm+2
mmmm+3
~
The Illustration shows execution of JP (HU:
JP (HU
'-v-"
E9
<!-- End of picture text -->

The Illustration shows execution of JP (HU: 

The contents of the HL register pair are moved to the Program Counter: therefore. an Implied addressing lump IS performed. 

The Instruction sequence 

has exactly the same net effect as the single InstructIOn 

Both specify that the instruction with label ADDR IS to be executed next. 

The JP (HU instruction IS usefu I when you want to Increment a return address for a subroutine that has multiple returns. 

Consider the following call to subroutine SUB: 

Using RET to return from SUB would return execution of JP ERR: therefore. if SUB executes without detecting error conditions. return as follows; 

This instruction IS identical to the JP (HU instruction. except that It uses the IX register 

3-90

---

<!-- page:134 -->
Instead of the HL register pair. 

JP (lY) --.,FD E9 

This instruction IS Identical to the JP (HU instruction, except that It uses the IY register instead of the HL register pair, 

###### JR C,disp-JUMP RELATIVE TO CONTENTS OF PROGRAM COUNTER IF CARRY IS SET
JR C, disp **--.,--.-** 38 dd-2 

**--.,--.-** 

This instruction IS identical to the JR disp instruction, except that the lump IS only executed if the Carry status equals 1, otherwise, the next instruction IS executed, 

In the following instruction sequence: 

|**,..-**|4000
4002
**-----**|JR
**----**
AND|I
•
:
**1** 
 +|C,$+8
 c=o
7FH|
|---|---|---|---|---|
|C=l|||||
|'----111|....4008|OR||B|

After the JR C,$+8 instruction, the OR instruction IS executed if the Carry status equals 1, The AND instruction IS executed if the Carry status equals 0, 

**3-91**

---

<!-- page:135 -->
**JR disp - JUMP RELATIVE TO PRESENT CONTENTS OF PROGRAM COUNTER** 

<!-- Start of picture text -->
S Z ACP/0N C
Data
FI ! I I I I
A
B.C
D.E
H.L SP PC mmmm ~ rmmmm+ (dd-21+2 - ~ Program
IX Memory
IY
I I 18 mmmm
1
R I dd-2 mmmm+ 1
mmmm+2
mmmm+3
-.--.- JR disp
18 dd-2
<!-- End of picture text -->

Add the contents of the JR instruction object code second byte. the contents of the Program Counter, and 2. Load the sum Into the Program Counter. The lump IS measured from the address of the instructIOn operation code, and has a range of -126 to + 129 bytes. The Assembler automatically adiusts for the tWice-incremented PC. 

The following assembly language statement IS used to Jump four steps forward from address 400016. 

JR $+4 

Result of this instruction is shown below: 

<!-- Start of picture text -->
Location Instruction
4000 18
4001 02
4002
4003
4004 ......111---  new PC value
<!-- End of picture text -->

3-92

---

<!-- page:136 -->
###### JR NC,disp-JUMP RELATIVE TO CONTENTS OF PROGRAM COUNTER IF CARRY FLAG IS RESET
JR NC.disp **-,.--.-** 

30 dd-2 

r-_~4000 4001 **c=o** 4002 4003 4005 

After the JR NC.$-3 instruction. the OR instruction IS executed if the Carry status equals 1. The ADD instruction IS executed if the Carry status equals O. 

###### JR NZ,disp-JUMP RELATIVE TO CONTENTS OF PROGRAM COUNTER IF ZERO FLAG IS RESET
JR NZ.disp **-,.--.-** 

20 dd-2 

ThiS instruction is Identical to the JR disp instruction. except that the jump IS only executed if the Zero status equals 0: otherwise. the next Instruclion IS executed. 

In the follOWing Instruclion sequence: 

|**___...;4..;;.0.;;..00**|**,,--_.;;..JR""-**|I
**-1'**
NZ.$+6|
|---|---|---|
|:~~~||+z=~FH|
|**z=o**
|AND||
|4005|||
|**'---"'4006**|OR|B|

After the JR NZ.$+6 instruction. the OR instruction IS executed if the Zero status equals O. The AND instruction IS executed if the Zero status equals 1. 

**3-93**

---

<!-- page:137 -->
###### JR Z,disp - JUMP RELATIVE TO CONTENTS OF PROGRAM COUNTER IF ZERO FLAG IS SET
JR Z.disp 

**--.,..---.-** 

28 dd-2 

This instruction IS Identical to the JR disp instruction. except that the lump IS only executed if the Zero status equals 1 otherwise. the next Instruction IS executed. 

In the following Instruction sequence: 

|4000|JR|I
l
Z.$+6|
|---|---|---|
|4002|AN|D:
7FH
|
|Z=l
4004
4005||t z=o|
|4006|OR|B|

After the JR Z.$+6 instruction, the OR Instruction IS executed if the Zero status equals 1. The AND Instruction IS executed if the Zero status equals O. 

###### LD A,I- MOVE CONTENTS OF INTERRUPT VECTOR OR LD A,R REFRESH REGISTER TO ACCUMULATOR
<!-- Start of picture text -->
S Z AC PIO N C Data
F'xlxlolxlol
A xx
B.C
D,E
H.l
SP
PC mmmm __,...(""mmmm + ) Program
IX Memory
IY
I I xx ED mmmm
R I 57 mmmm+ 1
mmmm+2
t------1  mmmm + 3
<!-- End of picture text -->

The illustration shows execution of LD A.I: 

Move the contents of the Interrupt Vector register to the Accumulator. and reflect Interrupt enable status in Panty/Overflow flag. 

Suppose the Interrupt Vector register contains 7F16. and Interrupts are disabled. After execu tlon of 

Register A will contain 7F16. and P/O will be O. 

Move the contents of the Refresh register to the Accumulator. The value of the Interrupt flip-flop will appear in the Parity/Overflow flag. 

**3-94**

---

<!-- page:138 -->
###### LD A,(addr) - LOAD ACCUMULATOR FROM MEMORY USING DIRECT ADDRESSING
<!-- Start of picture text -->
S Z AC Pia N C Data
F Memory
( I I I I I I
A YV YV ppqq
S,C
D,E
H,L
SP
--
PC mmmm _ ~:::r""mmm + ~ 3 Program
IX Memory
IY
I I 3A mmmm
R I , qq mmmm+ 1
'I-""":: P ;'::P--4 mmmm + 2
1----1 mmmm + 3
<!-- End of picture text -->

<!-- Start of picture text -->
LD A, (addrl
-.---.--
<!-- End of picture text -->

3A ppqq 

Load the contents of the memorv bvte (addressed directlv bv the second and third bvtes of the LD A, (addrllnstructlon object code) into the Accumulator. Suppose memorv byte 084A16 contains 2016, After the instruction 

label EQU 084AH 

has executed, the Accumulator will contain 2016- 

Remember that EQU is an assembler directive rather than an instruction: It tells the Assembler to use the 16-bit value 084A16 wherever the label appears, 

The instruction 

LD A,(Iabef) to the two LD HUabel LD A(HL) 

IS equivalent to the two instructions 

When vou are loading a single value from memory, the LD A'(Iabef) instruction IS preferred: It uses one instruction and three object program bytes to do what the LD HUabel. LD A,(HL) combination does In two instructions and four object program bytes, Also, the LD HUabeL LD A,(HL) combination uses the Hand L registers, which LD A,(Iabef) does not. 

**3-95**

---

<!-- page:139 -->
**LD A,(rp) - LOAD ACCUMULATOR FROM MEMORY LOCATION ADDRESSED BY REGISTER PAIR** 

<!-- Start of picture text -->
S Z ACP/0N C Data
FI I I ! I ! I I Memorv
I
A yy - yy ppqq
S.C
D.E }-.sc or DE contain ppqq I
H.lSP l __t
PC mmmm -. ..(;,mmm+V Program
IX Memorv
IY
I I OOOxl0l0 mrnmm
R I mmmm+l
mmmm+2
1---...... mmmm + 3
LDA,(rp)
IIw
........
o if register palr=BC
1 if register palr=DE
<!-- End of picture text -->

Load the contents of the memory byte (addressed by the BC or DE register palrllnto the Accumulator. 

Suppose the B register contains OB16, the C register contains 4A16' and memory byte 084A16 contains 3A16. After the instruction 

LD A,(BC) 

has executed, the Accumulator will contain 3A16. 

Normally, the LD A,(rp) and LD rp,data will be used together. since the LD rp,data instruction loads a 16-bit address Into the BC or DE registers as follows: 

LD BC,084AH LD A.(BC) 

**3-96**

---

<!-- page:140 -->
**LD dst,src - MOVE CONTENTS OF SOURCE REGISTER TO DESTINATION REGISTER** 

<!-- Start of picture text -->
S Z AC Pia N C Data
FI I I I I I. I Register A. B. C.
D. E.  Hir L
A
B.C
D.E ~""~'A'C D. E. H. L
H.L SP - ~
PC mmmm :;;;O:-::J.~mmm + ~ Program
IX Memorv
IY
I I 01dddsss mmmm
R I I--__ --tmmmm +  1
~---fmmmm  + 2
~---fmmmm  +  3
<!-- End of picture text -->

<!-- Start of picture text -->
ill
01 ddd sss
~
<!-- End of picture text -->

000 for dst or src=B 

001 for dst or src=C 

010 for dst or src=D 011 for dst or src=E 100 for dst or src=H 101 for dst or src=L 111 for dst or src=A 

The contents of any designated register are loaded into any other register. For example: 

LD A.B 

loads the contents of Register B into Register A. 

LD L.D 

loads the contents of Register 0 into Register L. 

LD C.C 

does nothing. since the C register has been specified as both the source and the destination. 

**3-97**

---

<!-- page:141 -->
**LD HL,(addr) -LOAD REGISTER PAIR OR INDEX REGISTER LD rp, (addr) FROM MEMORY USING DIRECT ADDRESSING LD IX,(addr) LD IY,(addr)** 

<!-- Start of picture text -->
S Z AC Pia N C Data
F I ! I ! ! ! I Memorv
A xx ppqq
B.C yy
D.E # , ppqt
H.L yy xx
SP ,
PC mmmm I-..~::I.. mmmm+3 Program
IX - Memorv
IY
I • 2.A mmm m
R I I qq mmmm+ 1
pp mmmm+2.
mmmm+3
<!-- End of picture text -->

The illustration shows execution of LD HL(ppqq): 

<!-- Start of picture text -->
LD HL.addr
-----...--
2A ppqq
<!-- End of picture text -->

Load the HL register pair from directly addressed memory location. 

Suppose memory location 400416 contains AD16 and memOry location 400516 contains 1216. After the instruction 

LD HL.(4004H) 

has executed. the HL register pair will contain 12AD16. 

~ ED 01 dd 1011 ppqq 00 for rp is register pair Be 01 for rp is register pair DE 10 for rp IS register pair HL 11 for rp IS Stack Pointer 

Load register pair from directly addressed memory. 

Suppose memory location 49FF16 contains BE16 and memory location 4A0016 contains 3316. After the Instruction 

###### LD DE.(49FFH) 

has executed. the DE register pair will contain 33BE16. 

LD IX.(addr) **-------** DO 2A ppqq 

Load IX register from directly addressed memory. 

**3-98**

---

<!-- page:142 -->
Suppose memory location 011116 contains FF16 and memory location 011216 contains 5616. After the instruction 

LO IX.(0111 H) 

has executed. the IX register will contain 56FF16· 

LO IY.(addrl **--.,---.,-** FD 2A ppqq 

Load IY register from directly addressed memory. 

Affects IY register instead of IX. Otherwise Identical to LO IX(addr). 

###### lD I,A - lOAD INTERRUPT VECTOR OR REFRESH lD R,A REGISTER FROM ACCUMULATOR
<!-- Start of picture text -->
S Z AC  Pia N C Data
F I I I I I I I
A xx
B.C
D.E
H.L
SP
PC mmmm ~~mmm+!) Program
IX - Memory
IY
IV I ED mmmm
R I ~ 4F mmmm+!
.....---,1  mmmm + 2
.....---,1  mmmm +  3
<!-- End of picture text -->

The illustration shows execution of LO R.A: 

Load Refresh register from Accumulator. 

Suppose the Accumulator contains 7F16. After the Instruction 

###### LO R.A 

has executed. the Refresh register will contain 7F 16· 

Load Interrupt Vector register from Accumulator. 

**3-99**

---

<!-- page:143 -->
<!-- Start of picture text -->
LD reg,data - LOAD IMMEDIATE INTO REGISTER
S Z AC P/O N C Data
FI I I I I I I
A
B.C
D.E Register A. B. C.
H.L }-""'''"''''"D. E, H or L ,.
SP
PC mmmm .- - :l~mmm+~ Program
IX - Memory
IY
I OOxxxll0 mmmm
R B YY mmmm+ 1
mmmm+2
Il-----;lmmmm  +  3
00 xxx 110 VV
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Load the contents of the second object code byte into one of the registers. When the instruction 

LD A,2AH 

has executed, 2A16 is loaded into the Accumulator. 

**3-100**

---

<!-- page:144 -->
###### lD rp,data-lOAD 16 BITS OF DATA IMMEDIATE INTO lD IX,data REGISTER lD IV,data
<!-- Start of picture text -->
S Z ACP/ON C Dala
H I I I I I I emorv
A
HL or
B.C
D.E r:  SOSP...Load, '" ppqq " i nto
H.L sele::::estination
~
SP
PC mmmm --~:I~mmm+v Program
IX Memorv
IY
I I OOXX0001 mmmm
R I qq mmmm+l
pp mmmm+2
mmmm+3
<!-- End of picture text -->

The illustration shows execution of LD rp,data: 

<!-- Start of picture text -->
~
00 xx 0001 ppqq
<!-- End of picture text -->

-,.00 for rp IS register pair Be 01 for rp is register pair DE 10 for rp is register pair HL 11 for rp is Stack POinter 

Load the contents of the second and third object code bytes Into the selected register pair. After the Instruction 

LD SP,217AH 

has executed, the Stack POinter will contain 217A 16· 

Load the contents of the second and third object code bytes into the Index register IX. LD IY. data --.-,.FD 21 ppqq 

Load the contents of the second and third object code bytes Into the Index Register IY 

Notice that the LD rp,data Instruction IS equivalent to two LD reg. data instructions. 

For example: 

LD HL.032AH 

is equivalent to 

**3-101**

---

<!-- page:145 -->
**LD reg,(HL) - LOAD REGISTER FROM MEMORY LD reg, (IX+disp) LD reg, (lY+disp)** 

<!-- Start of picture text -->
S Z AC Pia N C Data
FI I I I I 0
A
8.C yy +d
D.E }-- ''';'W D. E. H or A. L ,. C. ppqt
H.L ~
SP ..r -
PC mmmm ---:I mm mm + 3 Program
IX ppqq I- ....... Memory
IY
I I DD mmmm
R I - 01xxxll0· mmm m+ 1
d mmm m+2
~pqq + d) ::;:
- mmm m+3
<!-- End of picture text -->

The illustration shows execution of LD reg.(IX+disp): 

<!-- Start of picture text -->
~~.
<!-- End of picture text -->

<!-- Start of picture text -->
DDOlxxxll0d
-.-
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Load specified register from memory location (specified by the sum of the contents of the IX register and the displacement digit tiL 

Suppose ppqq=400416 and memory location 401016 contains FF16. After the instruction 

LD B(lX+OCH) 

has executed. Register B will contain FF16. 

<!-- Start of picture text -->
~J
FD 01 xxx 110 d
T... ...,...... same as for LD reg.(IX+disp)
<!-- End of picture text -->

ThiS instruction IS Identical to LD reg.(IX+displ. except that It uses the IY register instead of the IX register. 

**3-102**

---

<!-- page:146 -->
<!-- Start of picture text -->
m
01xxxll0
-.-
'-l----I.... same as for LD reg,(lX+disp)
<!-- End of picture text -->

Load specified register from memory location (specified by the contents of the HL register paid. 

###### lD SP,Hl- MOVE CONTENTS OF Hl OR INDEX REGISTER lD SP,IX TO STACK POINTER lD SP,IY
<!-- Start of picture text -->
S Z AC P/O N C Data
FI I I I I I I
A
S.C
D.E
H.L pp qq
SPPC mmmm l:;)" _ --,. mmmm + 1 Program
IX emorv
IY
I I F9 mmmm
R I mmmm+ 1
mmmm+2
mmmm+3
~
The illustration shows execution of LD SP,HL.
LD SP,HL
'-v-"
F9
<!-- End of picture text -->

The illustration shows execution of LD SP,HL. 

Load contents of HL Into Stack POinter. 

Suppose pp=0816 and qq=3F16. After the Instruction 

LD SP,HL 

has executed, the Stack POinter will contain 083F16· 

Load contents of Index Register IX into Stack POinter. 

Load contents of Index Register IY Into Stack Pointer. 

**3-103**

---

<!-- page:147 -->
**LD (addr),A - STORE ACCUMULATOR IN MEMORY USING DIRECT ADDRESSING** 

<!-- Start of picture text -->
S Z AC Pia N C Data
o::or::n Memorv
A yy yy ppqq
B,C
D,E
H,L
SP ...r -
PC mmmm ~mmmm+3 Program
IX ..... - Memorv
IY
I I 32 mmmm
R I I qq mmmm+1
pp mmmm+2
1----; mmmm + 3
<!-- End of picture text -->

<!-- Start of picture text -->
kr
32 ppqq
<!-- End of picture text -->

Store the Accumulator contents In the memory byte addressed directly by the second and third bytes of the LD (addrl,A Instruction object code, 

Suppose the Accumulator contains 3A16. After the instruction 

<!-- Start of picture text -->
label EQU 084AH
LD Oabell.A
<!-- End of picture text -->

has executed, memory byte 084A16 will contain 3A16' 

Remember that EQU IS an assembler directive rather than an InstructioTi. It tells the Assembler to use the 16-bit value 084AH whenever the word "label" appears. 

The instruction 

IS equivalent to the two instructions 

When you are storing a Single data value In memory, the LD Oabell.A instruction IS preferred because It uses one instruction and three object program bytes to do what the LD H(label), LD (HL).A combination does In two Instructions and four oblect program bytes. Also, the LD H(label), LD (HL).A combination uses the Hand L registers, while the LD (labell.A Instruction does not. 

**3-104**

---

<!-- page:148 -->
###### lD (addr),Hl-STORE REGISTER PAIR OR INDEX lD (addrl.rp REGISTER IN MEMORY USING DIRECT lD (addr) ,xv ADDRESSING
<!-- Start of picture text -->
S Z AC Pia N C Data
F 0 I I I 0 Memorv
A yy ppqq
B,C xx ~ ppqq  +  1
D.E /' I
H.L xx yy
SP .- -
PC mmmm t-.--:I mmmm + 4 Program
IX ...... Memory
IY
I ED rnmmm
R 01010011 mmmm+1
qq mmmm+2
pp mmmm+3
<!-- End of picture text -->

The illustration shows execution of LD (ppqql.DE: 

<!-- Start of picture text -->
lZ-
ED 01 xx 0011 ppqq
.......
<!-- End of picture text -->

00 for rp is register pair BC 01 for rp is register pair DE 10 for rp IS register pair HL 11 for rp is Stack Pointer 

Store the contents of the specified register pair in memory. The third and fourth object code bytes give the address of the memory location where the low-order byte is to be written. The high-order byte is written into the next sequential memory location. 

Suppose the BC register pair contains 3C2A 16. After the Instruction 

label EQU 084AH 

LD (Iabell.BC 

has executed. memory byte 084A16 will contain 2A16. Memory byte 084B16 will contain 3C16. 

Remember that EQU is an assembler directive rather than an instruction: it tells the Assembler to use the 16-bit value 084A16 whenever the word "label" appears. 

~ 22 ppqq 

This is a three-byte version of LD (addrl,rp which directly specifies HL as the source register pair. 

**3-105**

---

<!-- page:149 -->
~ DO 22 ppqq 

Store the contents of Index register IX In memory. The third and fourth object code bytes give the address of the memory location where the low-order bvte is to be Written. The high-order byte is written into the next sequential memory location. 

# rr 

FD 22 ppqq 

This instruction is identical to the LD (addrl.lX instruction. except that it uses the IY register instead of the IX register. 

**3-106**

---

<!-- page:150 -->
**LD (HL),data - LOAD IMMEDIATE INTO MEMORY LD (lX+disp),data LD (lY+disp) ,data** 

<!-- Start of picture text -->
S Z ACP/ON C Data
F Memory
D:IIDJ
A . . xx +d
S.C
D.E ~l
H.L
SP ,. -
PC mmmrn ~mmmm+4 Program
IX ppqq ...... - Memory
IV
I I DO mmmm
R I - 36 mmmm+ 1
~pq q+drl- d mmmm+2
'-- xx mmmm+3
<!-- End of picture text -->

The illustration shows execution of LD (lX+d),xx: 

Load Immediate Into the Memory location designated by base relative addressing. Suppose ppqq=540016. After the instruction 

has executed. memory location 540916 will contain FA16. 

LD (lY+disp),data --..- -.--- 

FD 36 d xx 

This instruction IS identical to LD (IX +disp),data. but uses the IY register instead of the IX register. 

Load Immediate Into the Memory location (specified by the contents of the HL register pair), 

The Load Immediate Into Memory instructions are used much less than the Load Immediate Into Register instructions. 

**3-107**

---

<!-- page:151 -->
<!-- Start of picture text -->
LD (HLl.reg - LOAD MEMORY FROM REGISTER
LD (IX+disp),reg
LD (lY+disp),reg
S ZACP/ON C Data
FcrJ I I n
A Contents of A, B,
B.C C. 0, E, H or L
D.E >----is Vy
H,L pp qq YV ]
SP
PC mmmm ~ mmmm+~ Program
IX Memorv
IY
I I 01110xxx mmmm
R I mm mm+l
mmmm+2
1----; mmmm + 3
<!-- End of picture text -->

The illustration shows execution of LD (HU.reg: 

<!-- Start of picture text -->
T1
01110xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg =H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Load memory location (specified by the contents of the HL register pair) from specified register. 

Suppose ppqq=450016 and Register C contains F916. After the instruction 

LD (HU,C 

has executed, memory location 450016 will contain F916. 

<!-- Start of picture text -->
J:Y
DD 01110 xxx  a
T ... same as for LD (HU,reg
<!-- End of picture text -->

Load memory location (specified by the sum of the contents of the IX register and the 

**3-108**

---

<!-- page:152 -->
displacement value dl from specified register. 

<!-- Start of picture text -->
LD (IY+disp).reg
:LI
FD 0111 0 xxx  a
<!-- End of picture text -->

**T'----_..... same** as for LD (HU.reg 

This instruction IS identical to LD (IX+disp).reg. except that It uses the IY register instead of the IX register. 

###### LD (rp),A -LOAD ACCUMULATOR INTO THE MEMORY LOCATION ADDRESSED BY REGISTER PAIR
<!-- Start of picture text -->
S Z ACP/Q N C Data
I I I I I I I I Memory
I
A yy yy
B.C
....BC mOE I
D.E } contain ppqq
H.L
-
S P l ppqq !
PC mmmm ~-:J..mmmm+--.,- 01 Program
IX ~ Memorv
IV
I I OOOXOO10 mmmm
R mmmm+ 1
mmmm+2
1----1 mmmm  +  3
LD (rp).A
il1
o if register palr=BC
1 if register pair=DE
<!-- End of picture text -->

Store the Accumulator in the memory byte addressed by the BC or DE register pair. 

Suppose the BC register pair contains 084A16 and the Accumulator contains 3A16. After the instruction 

LD (BC).A 

has executed. memory byte 084A 16 will contain 3A 16. 

The LD (rp).A and LD rp.data will normally be used together. since the LD rp.data instruction loads a 16-blt address into the BC or DE registers as follows: 

LD BC.084AH LD (BC).A 

**3-109**

---

<!-- page:153 -->
**LDD - TRANSFER DATA BETWEEN MEMORY LOCATIONS, DECREMENT DESTINATION AND SOURCE ADDRESSES** 

<!-- Start of picture text -->
Set if BC-l '" O. reset otherwise
S Z ACP/O+N C Data
FO 101 I§IJ
ppqq-l
A ppqq
B.C----t-t--.....----uu---"f"':jl{'·
D.E.LII- 1I-____~r::::r---4---~ss~--_t:::_:_-~~--1.!:.PP!::..-__ L __ .:1:qq::!....__"~Iy--~ rrss rrss-l
SPII- ~==_-----.....
PC  Jt- ....;.m;;;m.;;;m~m~ _t....
IX  11- --1
IY .,.. -;
I ED mmmm
II---;:A~8-'1I mmmm  +  1
R t---, mmmm  +  2
1---, mmmm  +  3
LDD
--.,--
ED A8
<!-- End of picture text -->

Transfer a byte of data from memory location addressed by the HL register pair to memory location addressed by the DE register pair. Decrement contents of register pairs BC., DE. and HL. 

Suppose register pair BC contains 004F16. DE contains 454516. HL contains 201216. and memory location 201216 contains 1816. After the instruction 

###### LDD 

has executed. memory location 454516 will contain 1816. register pair BC will contain 004E16. DE will contain 454416. and HL will contain 201116. 

**3-110**

---

<!-- page:154 -->
###### **LDDR-TRANSFER DATA BETWEEN MEMORY LOCATIONS UNTIL BYTE COUNTER IS** ZERO. DECREMENT **DESTINATION AND SOURCE ADDRESSES** 

LDDR 

"-v-' ED B8 

This instruction IS Identical to LDD, except that It IS repeated until the BC register pair contains zero, After each data transfer, Interrupts will be recognized and two refresh Cycles will be executed, 

Suppose we have the following contents In memory and register pairs: 

|Registe|r/Contents|Location/Contents|
|---|---|---|
|HL
DE
BC|201216
454516
000316|201216 1816
201116 AA16
2010162516|

After execution of 

###### LDDR 

register pairs and memory locations will have the following contents: 

|Regis|ter/Contents|Location/|Contents|Location/|Contents|
|---|---|---|---|---|---|
|HL|200916|201216|1816|454516|1816|
|DE|454216|201116|AA16|454416|AA16|
|BC|000016|201016|2516|454316|2516|

This instruction is extremely useful for transferring blocks of data from one area of memory to another, 

**3-111**

---

<!-- page:155 -->
LDI- **TRANSFER DATA BETWEEN MEMORY** LOCATIONS. INCREMENT **DESTINATION AND SOURCE ADDRESSES** 

<!-- Start of picture text -->
Set if BC-1 ,p O. reset otherwise
S Z ACP'ON C
FI 101 liD
Ar----:'~-~t--~~----ir:;
B.C  II-__....:t::.,t__ ......,f-__..;:u:;;,u__--4~/'"
D.E .L~-....£!Pp~-.J.--~q~q ~ __ ~r~r __ -l~--~s;s---I~---=~=---'"'I __ ~~ ......... --~ 1.==='1
SP II------- --------f..
PC I- m...m...m......m --t~
IX  11- ---1
IY .... ..,.. --I
I ED mmmm
R t--;A:;:.O-.... mmmm + 1
1-----4 mmmm + 2
t---.... mmmm + 3
LDI
-...-
ED AO
<!-- End of picture text -->

Transfer a byte of data from memory location addressed by the HL register pair to memory location addressed by the DE register pair. Increment contents of register pairs HL and DE. Decrement contents of the BC register pair. 

Suppose register pair BC contains 004F16. DE contains 454516. HL contains 201216. and memory location 201216 contains 1816. After the instruction 

LDI 

has executed. memory location 454516 will contain 1816. register pair BC will contain 004E16. DE will contain 454616. and HL will contain 201316. 

3-112

---

<!-- page:156 -->
###### **LDIR - TRANSFER DATA BETWEEN MEMORY LOCATIONS UNTIL BYTE COUNTER IS** ZERO. INCREMENT **DESTINATION AND SOURCE ADDRESSES** 

LOIR '-v-' ED BO 

This Instruction is Identical to LOL except that It IS repeated until the BC register pair contains zero. After each data transfer. Interrupts will be recognized and two refresh cycles will be executed. 

Suppose we have the following contents In memory and register pairs: 

|Register/Contents|Location/Contents|
|---|---|
|HL
201216|2012161816|
|DE
454516
BC
000316|201316 C016
201416 F016|

After execution of 

LOIR 

register pairs and memory will have the following contents: 

|Register|/Contents|Location/|Contents|Location/Contents|
|---|---|---|---|---|
|HL|201516|201216|1816|454516
1816|
|DE|454816|201316|C016|454616
C016|
|BC|000016|201416|F016|454716
F016|

This instruction is extremely useful for transferring blocks of data from one area of memory to another. 

###### NEG - NEGATE CONTENTS OF ACCUMULATOR
<!-- Start of picture text -->
S ZACP/ON c Data
F~I€J
-
A xx =-- -, J. Xx'+ 1 )
B.C
D.E
H.L
SP -
PC mmmm ~mmmm+2 Program
IX ........ Memory
IY
I .ED mmmm
R I 44 mmmm+ 1
I----~ mmmm + 2
I--__ ~ mmmm + 3
<!-- End of picture text -->

Negate contents of Accumulator. This is the same as subtracting contents of the Accumulator from zero. The result is the two's complement. 80H will be left unchanged. Suppose xx=5A 16. After the instruction 

NEG 

has executed. the Accumulator will contain A616· 

5A 0101 1010 Two's complement = 1 01 0 01 1 0 

**3-113**

---

<!-- page:157 -->
<!-- Start of picture text -->
NOP - NO OPERATION
<!-- End of picture text -->

<!-- Start of picture text -->
5 Z AC Pia N C Data
Fcr::IIIIJ
A
B.C
D.E
H.L ~
SP
PC mmmm ~~~mmm+l-" ~ Program
IX emorv
IY
I 00 mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
NOP
--.--
00
<!-- End of picture text -->

This IS a one-byte instruction which performs no operation, except that the Program Counter IS Incremented and memory refresh continues. This instruction is present for several reasons: 

- 1) A program error that fetches an object code from non-existent memory will fetch 00. It is a good idea to ensure that the most common program error will do nothing. 

- 2) The NOP Instruction allows you to give a label to an object program byte: HERE NOP 

- 3) To fine-tune delay times. Each NOP instruction adds four clock cycles to a delay. 

NOP is not a very useful or frequently used instruction. 

3-114

---

<!-- page:158 -->
###### OR data - OR IMMEDIATE WITH ACCUMULATOR
S ZACP!ON C F~ 

<!-- Start of picture text -->
S ZACP!ON C Data
F~
A xx :::;;o::-=C.xx OR  YY~
B,C
D,E
H,L SP , -
PC mmmm ~ mmmm+2 Program
IX ...... Memory
IY
I ~ F6 mmmm
R r yy mmmm+ 1
mmmm+2
mmmm+3
OR data
F6 yy
<!-- End of picture text -->

OR the Accumulator with the contents of the second instruction object code byte. Suppose xx=3A 16· After the instruction 

OR 7CH 

has executed. the Accumulator will contain 7E16' 

<!-- Start of picture text -->
3A 0011 1010
7C 01 1 1 1 100
0111 1110
o sets S to  o.....J LSiX 1 bits, set PIO to 1
<!-- End of picture text -->

LNon-zero result. set Z to 0 

This IS a routine logical instruction: it IS often used to turn bits" on" For example, the instruction 

OR SOH 

will unconditionally set the high-order Accumulator bit to 1. 

3-115

---

<!-- page:159 -->
###### OR reg - OR REGISTER WITH ACCUMULATOR
<!-- Start of picture text -->
'XIXI11xloioiS ZACP/DN C ff '- .......xxOR Y~ . Data
A xx
B.
B,C
D,E }-IIIo-C,,"",.1.0, E, H orAL
H,L IS yy -
SP ".
PC mmmm Program
IX ~mmmm+\ - Memory
IY
I 10110xxx mmmm
R 1l-__--4mmmm + 1
11-__ -1  mmmm + 2
11-__ -1  mmmm + 3
OR reg
-..--
10110 xxx
0i50 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Logically OR the contents of the Accumulator with the contents of Register A. B. C. D. E. H or L. Store the result in the Accumulator. 

Suppose xx=E316 and Register E contains A816' After the instruction 

OR E 

has executed. the Accumulator will contain EB16. 

<!-- Start of picture text -->
E3 1 1 10 001 1
A8 = 1010 1000
1 110 101 1
1 sets S to 1.-J LSix 1 bits. set P!O to 1
LNon-zero result. set Z to 0
<!-- End of picture text -->

3-116

---

<!-- page:160 -->
###### OR (HL) -OR MEMORY WITH ACCUMULATOR OR (IX+disp) OR (lY+disp)
<!-- Start of picture text -->
S ZACP/ON c Data
F IxlxllIxlolo' Memory
A xx 1.....oL.....:I~XORyy ~ yy qq
B.C -
D.E
P f
H.L PP qq
SP
PC mmmm :::::;; -.- mmmm + 1 Program
IX ......... - Memory
IY
I I B6 m mmm
R I mmmm+l
mmmm+2
mmmm+3
~
<!-- End of picture text -->

The illustration shows execution of OR (HL): 

OR contents of memory location (specified by the contents of the HL register pair) with the Accumulator. 

Suppose xx=E316. ppqq=400016. and memory locatIOn 400016 contains AS16. After the instruction 

OR (HU 

has executed. the Accumulator will contain E816. 

OR contents of memory location (specified by the sum of the contents of the IX register and the displacement value d) with the Accumulator. 

This instructIOn IS Identical to OR (lX+displ. except that It uses the IY register instead of the IX register. 

3-117

---

<!-- page:161 -->
###### OUT (e) ,reg - OUTPUT FROM REGISTER
<!-- Start of picture text -->
s Z AC PIO N C t Data
IJ 0 I I I I/O port yy I
I
A I
B.C yy
}__ ,,,,,J ~ ",
D.E D. E, H or L
H.L ~
SP
PC mmmm ~mmm+.D Program
IX Memorv
IY
I I ED mmmm
R I 01xxx001 mmmm  + ,
mmmm+2
r------1 mmmm  +  3
<!-- End of picture text -->

<!-- Start of picture text -->
li
ED 01 xxx  001
--
000 for reg=B
001 for reg=C
010 for reg=D
all for reg=E
100 for reg=H
101 forreg=L
111 for reg=A
<!-- End of picture text -->

Suppose yy= 1F16 and the contents of Hare AA16. After the execution of OUT (Cl.H 

AA16 will be In the buffer of I/O port 1F16. 

**3-118**

---

<!-- page:162 -->
**OUTD - OUTPUT FROM MEMORY. DECREMENT ADDRESS** 

<!-- Start of picture text -->
s Z AC Pia N C C xx-l ) Data
+
F Memorv
IT IEEI u I  11  ] I j
Lf<! 0IW I
A ppqq
B.C xx yy
D.E ~ Ppqq-l)
H.L SP PP qq -- -
PC mmmm ~  - Program
IX ~mmm+2 Memorv
IY -
I I ED mmmm
R I AB mmmm+l
mmmm+2
1----1 mmmm + 3
aUTO
-.,-..'
ED AB
<!-- End of picture text -->

Output from memory location specified by HL to I/O port addressed by Register C. Registers Band HL are decremented. 

Suppose xx=OA16' yy=FF16. ppqq=500016. and memory location 500016 contains 7716. After the instruction 

###### aUTO 

has executed. 7716 will be held In the buffer of I/O port FF16. The B register will contain 0916, and the HL register pair 4FFF16. 

###### OTDR - OUTPUT FROM MEMORY. DECREMENT ADDRESS, CONTINUE UNTIL REGISTER 8=0
###### OTOR 

-.,-..' 

ED BB 

OTOR is identical to aUTO, but is repeated until Register B contains 0. 

Suppose Register B contains 0316, Register C contains FF16' and HL contains 500016. Memory locations 4FFE16 through 500016 contain: 

Location/Contents 

After execution of 

###### OTOR 

register pair HL will contain 4FF016. Register B will contain zero, and the sequence Fl16' 1B16, CA 16 will _have_ been written to I/O port FF16. 

ThiS instruction IS very useful for transferring blocks of data from memory to output _devices._ 

**3-119**

---

<!-- page:163 -->
###### OUTI- OUTPUT FROM MEMORY. INCREMENT ADDRESS
<!-- Start of picture text -->
lulxlulul1l S Z ACP/O N C I C xx-1 I/O port + vv I Memorv Data
A + ppqq
S,C xx yy - ~
D.E .. -r ppqq+l
H,L pp qq io!J!Y .....
SP
PC mmmm --.... Program
IX ""'~mmm+2 Memorv
IV -
I I ED m mmm
R I A3 mmmm+l
mmmm+2
mmmm+3
~
OUTI
-.,-'
ED A3
<!-- End of picture text -->

Output from memory location specified by HL to I/O port addressed by Register C. Register 8 IS decremented and the HL register pair IS Incremented. 

Suppose xx=OA16, yy=FF16' ppqq=500016, and memory location 500016 contains 7716. After the instruction 

###### OUTI 

has executed, 7716 will be held in the buffer of I/O port FF16. The 8 register will contain 0916 and the HL register pair will contain 500116, 

###### OTIR - OUTPUT FROM MEMORY. INCREMENT ADDRESS, CONTINUE UNTIL REGISTER 8=0
OTIR 

###### -.,- 

ED 83 

OTIR is Identical to OUTI. except that It IS repeated until Register 8 contains O. 

Suppose Register 8 contains 0416, Register C contains FF16' and HL contains 500016. Memory locations 500016 through 500316 contain: 

|Location/|Contents|
|---|---|
|500016
500116
500216
500316|CA16
1816
81 16
AD16|

After execution of 

###### OTIR 

register pair HL will contain 500416, Register 8 will contain zero and the sequence CA16. 1816, 8116 and AD16 will have been written to I/O port FF16. 

This instruction IS very useful for transferring blocks of data from memory to an output device, 

**3-120**

---

<!-- page:164 -->
###### OUT (port),A - OUTPUT FROM ACCUMULATOR
<!-- Start of picture text -->
s Z AC P/O N C + Data
F 0 .. 1 I CO I I/O port yy  ~
A +
S.C
D.E
H.L SP - ~
PC mmmm ~mmm+!) Program
IX Memory
IY
I I D3 mmmm
R I yy mmmm+l
mmmm+2
mmmm+3
OUT (portl.A
1/1
03 yy
<!-- End of picture text -->

Output the contents of the Accumulator to the I/O port Identified by the second OUT instruction oblect code byte. 

Suppose 3616 IS held in the Accumulator. After the instruction 

OUT (lAHl.A 

has executed. 3616 will be in the buffer of I/O port 1A16. 

The OUT instruction does not affect any statuses. Use of the OUT Instruction is very hardware-dependent. Valid _1/0_ port addresses are determined by the way In which _1/0_ logiC has been Implemented. It is also possible to deSign a microcomputer system that accesses external logiC uSing memory reference instructions with specific memory addresses. OUT instructions are frequently used In special ways to control microcomputer logic external to the CPU. 

**3-121**

---

<!-- page:165 -->
###### **POP rp - READ FROM THE TOP OF THE STACK** POP IX **POPIY** 

<!-- Start of picture text -->
S Z ACP/ON C Data
I I I I I ! I Memory
qq 5555
A pp 5555 + 1
S.C 5555 + 2
D.E ~A 5555+2)
H.L
SP SSSS
~-=
PC mmmm "'-~:J. mmmm + 1 Program
IX - Memory
IV
I 11000001 mmmm
R I mmmm+1
mmmm+2
11----1 mmmm + 3
<!-- End of picture text -->

The illustration shows execution of POP BC. 

<!-- Start of picture text -->
POP rp
1Z-
11 xx 0001
<!-- End of picture text -->

00 for rp s reg ster pa r BC 01 for rp s reg ster pa r DE 10 for rp s reg ster pa r HL 11 for rp s reg ster pa r A and F 

POP the two top stack bytes in10 the designated register pair. 

Suppose qq=0116 and pp=2A16· Execution of 

###### POP HL 

loads 0116 into the L register and 2A 16 Into the H register. Execution of the instruction paPAF 

loads 01 Into the status flags and 2A 16 Into the Accumu lator. Thus. the Carry status will be set to 1 and other statuses will be cleared. 

POP the two top stack bytes Into the IX register. 

POP the two top stack bytes Into the IY register. 

The POP Instruction IS most frequently used to restore register and status contents which have been saved on the stack; for example. while servicing an Interrupt. 

**3-122**

---

<!-- page:166 -->
###### **PUSH rp-WRITE TO THE TOP OF THE STACK** PUSH IX **PUSHIY** 

<!-- Start of picture text -->
Data
I I I CTJ Memory
qq ssss-2
A I pp ssss-l
D,EB,C L SSSS-2) ssss
H,L -
//
PC SP mmmm SSSS ~-,. _,......; mmmm+2 ') Program
IX - Memory
IV ppqq
I I FD rnmmm
R I E5 mmmm+ 1
1----1  mmmm + 2
11----1  mmmm + 3
<!-- End of picture text -->

The illustration shows execution of PUSH IY: 

PUSH the contents of the IY register onto the top of the stack, 

Suppose the IY register contains 45FF16' Execution of the instructIOn 

###### PUSH IY 

loads 4516, then FF16 onto the top of the stack, 

PUSH the contents of the IX register onto the top of the stack, 

<!-- Start of picture text -->
JK
11 xx 0101
<!-- End of picture text -->

00 for rp is register pair Be 01 for rp IS register pair DE 10 for rp is register pair HL 11 for rp IS register pair A and F 

PUSH contents of deSignated register pair onto the top of the stack, 

Execution of the instruction 

###### PUSH AF 

loads the Accumulator and then the status flags onto the top of the stack, 

The PUSH Instruction is most frequently used to save register and status contents: for example, before servicing an Interrupt 

**3-123**

---

<!-- page:167 -->
<!-- Start of picture text -->
RES b,reg - RESET INDICATED REGISTER BIT
S Z AC PIa N C Data
FD_J I I I ,
A YYYYYYYY 0
B.C &
D.E
H.L
SP
PC mmmm ~mmm+:D Program
IX Memory
IY
I I CB mmmm
R I 10bbbxxx mmmm + 1
mmmm+2
1----1 mmmm + 3
<!-- End of picture text -->

<!-- Start of picture text -->
-ll\
CB 10 bbb xxx
-.- -.-
Bit bbb ~ Register
o 000 000 B
1 001 001 C
2 010 010 o
3 011 011 E
4 100 100 H
5 101 101 L
6 110 111 A
7 111
<!-- End of picture text -->

Reset Indicated bit within specified register. 

After the instruction 

RES 6.H 

has executed. bit 6 In Register H will be reset. (Bit 0 IS the least significant bit.) 

**3-124**

---

<!-- page:168 -->
**RES b,(HL) - RESET BIT b OF INDICATED MEMORY POSITION RES b,(lX+disp) RES b, (lY+disp)** 

<!-- Start of picture text -->
S ZACP/ON C
F' I I I I I I
A 0 YvvvYYYV ppqq+ d
B.C
D.E
H.L I Data
SP ,
PC mmmm ~mmmm+4 Program
IX ppqq - Memorv
IY
I I 1 DO mmm m
R I CB mmm m+l
CPpqq+d~ d mmm m+2
10bbbll0 mmm m+3
mmmm+4
<!-- End of picture text -->

The illustration shows execution of SET b.(IX+disp). Bit 0 IS execution of SET b.(IX+disp). Bit 0 IS the least significant bit. 

<!-- Start of picture text -->
~
DDCB d 10 bbb 110
bbb Bit Reset
000 0
001 1
010 2
011 3
100 4
101 5
110 6
111 7
<!-- End of picture text -->

Reset Indicated bit within memory location Indicated by the sum of Index Register IX and d. 

Suppose IX contains 411016. After the instruction 

RES 0.(IX+7) 

has executed. bit 0 In memory location 411716 will be O. 

<!-- Start of picture text -->
~
FDCB d 10 bbb 110
-.-
bbb IS the same as In RES b.(IX+disp)
<!-- End of picture text -->

This Instruction IS identical to RES b. (IX+displ. except that it uses the IY register instead 

**3-125**

---

<!-- page:169 -->
of the IX register. 

<!-- Start of picture text -->
RES b.(HU
III
CB 10 bbb 110
<!-- End of picture text -->

bbb IS the same as in RES b.(IX+disp) 

Reset Indicated bit within memory location Indicated by HL. 

Suppose HL contains 444416. After execution of 

RES 7.(HU 

bit 7 in memory location 444416 will be O. 

<!-- Start of picture text -->
RET - RETURN FROM SUBROUTINE
5 ZACP/ON C Data
emorv
Fern I I I
qq xxxx
A PP xxxx+ 1
B.C xxxx + 2
D.E
H.L - ~
SP xxxx _---i  xxxx +  2) r
PC mmmm Program
IX emorv
IY
RI I ~~). C9. mmmm mmmm+l
mmmm+2
mmmm+3
~
RET
C9
<!-- End of picture text -->

Move the contents of the top two stack bytes to the Program Counter: these two bytes provide the address of the next Instruction to be executed. Previous Program Counter contents are lost. Increment the Stack POinter by 2. to address the new top of stack. 

Every subroutine must contain at least one Return (or conditional Return) instruction: thiS IS the last instruction executed within the subroutine. and causes execution to return to the calling program. 

**3-126**

---

<!-- page:170 -->
###### RET cond - RETURN FROM SUBROUTINE IF CONDITION IS SATISFIED
### ~ 

<!-- Start of picture text -->
11 xxx 000
<!-- End of picture text -->

<!-- Start of picture text -->
Condition Relevant Flag
000 NZ Non-Zero Z
001 Z Zero Z
010 NC Non-Carry C
011 C Carry C
100 PO PantyOdd Pia
101 PE Parity Even PIO
110 P Sign Positive S
111 M Sign Negative S
<!-- End of picture text -->

This instruction IS Identical to the RET instruction. except that the return IS not executed unless the condition IS satisfied: otherwise. the instruction sequentially followIng the RET cond instruction will be executed. 

Consider the instruction sequence: 

<!-- Start of picture text -->
CALL SUBR
AND 7CH'-'1
I
I
S : :First subroutine instruction
I
: condition satisfied
R T cond I
----------'
condition not
satisfied
a 80H
<!-- End of picture text -->

After the RET cond is executed. if the condition IS satisfied then execution returns to the AND instruction which follows the CALL. If the condition IS not satisfied. the OR instruction. being the next sequential instruction. IS executed. 

**3-127**

---

<!-- page:171 -->
###### RETI- RETURN FROM INTERRUPT
<!-- Start of picture text -->
S Z ACP/0N C Data
I I I I I I I Memorv
qq XXXX
A pp XXXX + 1
B.C XXXX + 2
D.E
H.L -
SP xxxx l:::XXX+2)
PC mmmm -... Program
IX - Memory
IV
RI • I - ppqq r 4DED mmmm+1 mmmm
mmmm+2
mmmm+3
~
RETI
'-.,-'
ED 4D
<!-- End of picture text -->

Move the contents of the top two stack bytes to the Program Counter: these two bytes provide the address of the next instruction to be executed. PrevIous Program Counter contents are lost. Increment the Stack POinter by 2. and address the new top of stack. 

This Instruction IS used at the end of an Interrupt service routine. and. in addition to returning control to the Interrupted program. it is used to signal an I/O deVice that the Interrupt (outine has been completed. The I/O deVice must provide the logic necessary to sense the Instruction operation code: refer to An Introduction to Microcomputers: Volume 2 for a deSCription of how the RETI instruction operates With the Z80 familv of deVices. 

**3-128**

---

<!-- page:172 -->
**RETN - RETURN FROM NON-MASKABLE INTERRUPT** 

<!-- Start of picture text -->
S ZACP/ON C Data
FCIIII:D Memory
qq mmmm
A pp mmmm+l
e.C mmmm+2
D.E
H.L .r
SP xxxx -.:..1 xxxx +2
PC mmmm Program
IXIY - Memory
RI I L r L( ppqq - r ED 45 mmmm+ mmmm 1
mmmm+2
mmmm+3
<!-- End of picture text -->

<!-- Start of picture text -->
---RETN
ED 45
<!-- End of picture text -->

Move the contents of the top two stack bytes to the Program Counter: these two bytes provide the address of the next instruction to be executed. PrevIous Program Counter contents are lost. Increment the Stack Pointer by 2 to address the new top of stack. Restore the Interrupt enable logiC to the state It had prior to the occurrence of the nonmaskable Interrupt. 

ThiS instruction IS used at the end of a service routine for a non-maskable interrupt. and causes execution to return to the program that was interrupted. 

**3-129**

---

<!-- page:173 -->
**RL reg - ROTATE CONTENTS OF REGISTER LEFT THROUGH CARRY** 

<!-- Start of picture text -->
s Z AC P/O N i Data
FIXIXIOIXIO,I
A
u.u
D.E
H.L
SPPC mmmm __ ~'::mmm0 - Program
IX Memorv
IY
I I CB mmmm
R I 00010001 mmmm  +  1
mmmm+2
11-----11 mmmm +  3
<!-- End of picture text -->

The illustratton shows execution of RL C. 

-t\ CB 00010 xxx 000 for reg=B 001 for reg=C 010 for reg=D 011 for reg=E 100 for reg=H 101 for reg=L 111 for reg=A 

Rotate contents of specified register left one bit through Carry. 

Suppose D contains A916 and Carry=O. After the instruction 

RL D 

has executed. D will contain 5216 and Carry will be 1 

<!-- Start of picture text -->
Before After
Register D Carry Register D Carry
1101010011 [ill ~ ill
<!-- End of picture text -->

o sets S to 0......J L.Non-zero result. set Z to 0 3 ones. set P/0 to 0 

3-130

---

<!-- page:174 -->
**RL (HL) - ROTATE CONTENTS OF MEMORY LOCATION RL (lX+dispjLEFT THROUGH CARRY RL (lY+disp)** 

<!-- Start of picture text -->
A_----~f_ ____I
B.C  11-------;-------;
D.EH.L  11-------;-------;
SP  11--------'-------;
PC  II------m-m-m-=mr--------i-....r
aJ
IX  t------j)pi)ipqi!cql------r--..........__"" Memory
IYI  ------'"""'Ir--------; DD mmmm
R CB mmmm+ 1
d mmmm+2
........__,..rr'lIII""il---;;,6;,.....--1 mmmm + 3
1-__ -1 mmmm  +  4
<!-- End of picture text -->

The illustration shows execution of RL (lX+disp): 

<!-- Start of picture text -->
RL (lX+disp)
--.--- ~
~
<!-- End of picture text -->

Rotate contents of memory location (specified by the sum of the contents of Index Register IX and displacement Integer d) left one bit through Carry. 

Suppose the IX register contains 400016. memory location 400716 contains 2F, 6. and Carry is set to 1. After execution of the Instruction 

RL (lX+7) 

memory location 400716 will contain 5F16. and Carry is 0: 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1001011111 OJ ~ [QJ
o sets S to 0.J L.Non-zero result. set Z to 0
6 ones. set P 10 to 1
R
FD CB d 16
<!-- End of picture text -->

This Instruction IS Identical to RL (IX+displ. but uses the IY register Instead of the IX register. 

**3-131**

---

<!-- page:175 -->
<!-- Start of picture text -->
RL {HU
~
CB 16
<!-- End of picture text -->

Rotate contents of memory location (specified by the contents of the HL register pair) left one bit through Carry. 

###### RLA - ROTATE ACCUMULATOR LEFT THROUGH CARRY
<!-- Start of picture text -->
S ZACPION~ Data
I F I I 101 lo~
,
B.C
D.E
H.L
~
SP
PC mmmm ~"""'"":l ,. mmmm+l Program
IXIY ....... - emorY
I I 17 mmmm
R I mmmm+1
mmmm+2
mmmm+3
~
RLA
17
<!-- End of picture text -->

Rotate Accumulator contents left one bit through Carry status. 

Suppose the Accumulator contains 2A16 and the Carry status is set to 1. After the instruction 

RL.A 

has executed. the Accumulator will contain F516 and the Carry status will be reset to 0: 

|Before||After||
|---|---|---|---|
|Accumulator|Carry
|Accumulator|Carry|
|10 1 1 1 1 0 1 0**I**|**OJ**|11111 01011|@]|

**3 -132**

---

<!-- page:176 -->
###### RLC reg - ROTATE CONTENTS OF REGISTER LEFT CIRCULAR
<!-- Start of picture text -->
S Z AC P/O N C ) Data
F lxlxlOlxlOI ..........
A
B.C
H.L
SP
PC mmmm Program
....... -::I.....:: mmm +.:D
IX Memory
IY
I. I CB mmmm
R I 00000011 mmmm + 1
mmmm+2
I----i mmmm  +  3
<!-- End of picture text -->

<!-- Start of picture text -->
The illustration shows execution ofJlRLC E.
CB 000 00 xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Rotate contents of specified register left one bit. copying bit 7 Into Carry. 

Suppose Register D contains A916 and Carry is 1. After execution of 

RLC D 

Register D will contain 5316 and Carry will be 1. 

<!-- Start of picture text -->
Before After
Register D Carry Register D Carry
11010 10011 IJJ
o  sets S to 0
4 ones. set P/0 to 1
<!-- End of picture text -->

**3-133**

---

<!-- page:177 -->
###### RLC (HL)ROTATE CONTENTS OF MEMORY LOCATION RLC (IX+disp) LEFT CIRCULAR RLC (IV+disp)
<!-- Start of picture text -->
s C Data
~]]TI[]rr2I:J.------------~ L_J:i::Q Memory iiiw::d._.J ppqq
A
B.C
D.E
t
H.L pp qq
SP -
PC mmmm :.~mmm+V Program
IX - Memory
IY
I CB mmmm
R I 06 mmm m+1
mmmm+2
1------1 mmmm +  3
<!-- End of picture text -->

The illustration shows execution of RLC (HL): 

<!-- Start of picture text -->
RLC (HL)
'-v-"
CB 06
<!-- End of picture text -->

Rotate contents of memory location (specified by the contents of the HL register paid left one bit. copying bit 7 Into Carry. 

Suppose register pair HL contains 54FF16· Memory location 54FF16 contains A516. and Carry IS O. After execution of 

RLC (HL) 

memory location 54FF16 will contain 4B16. and Carry will be 1 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1101001011 @] OJ
o  sets S to 0
4 ones, set P /0 to 1
<!-- End of picture text -->

<!-- Start of picture text -->
RLC (IX+disp)
'-v-"-
~
<!-- End of picture text -->

Rotate memory location (specified by the sum of the contents of Index register IX and displacement Integer d) left one bit. cOPYing bit 7 into Carry. 

Suppose the IX register contains 400016. Carry is 1. and memory location 400716 contains 2F16. After the instruction 

RLC (IX+7) 

**3-134**

---

<!-- page:178 -->
has executed. memory location 400716 will contain 5E16. and Carry will be 0: 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1001011111 III ~ @]
o sets S to o.-J L.Non-zero result. set Z to 0
5 ones. set P /0 to 0
RLC (lY+disp)
'-.r-"-'-
~
<!-- End of picture text -->

This instruction IS identical to RLC (IX+disp). but uses the IY register Instead of the IX register. 

**RLCA - ROTATE ACCUMULATOR LEFT CIRCULAR** 

<!-- Start of picture text -->
S Z AC P / ON  0 Data
FI I 101 101
B.C
D.E
H.L
SP
PC mmmm __ --:r--mmmm + 1 Program ::
IX ....... emory
IY
I I 07 mmmm
R I mmmm+ 1
mmmm+2
mmmm+3
~
RLCA
--..-
07
<!-- End of picture text -->

Rotate Accumulator contents left one bit. copying bit 7 Into Carry. 

Suppose the Accumulator contains 7A16 and the Carry status IS set to 1. After the instruction 

RLCA 

has executed. the Accumulator will contain F416 and the Carry status will be reset to 0: 

<!-- Start of picture text -->
Before After
Accumulator Carry Accumulator Carry
1011110101 OJ 1111101001 @]
<!-- End of picture text -->

RLCA should be used as a logical instruction. 

**3-135**

---

<!-- page:179 -->
**RLD - ROTATE ONE BCD DIGIT LEFT BETWEEN THE ACCUMULATOR AND MEMORY LOCATION** 

<!-- Start of picture text -->
S Z AC PIO N C Data
F'xIXlolxlol I
B.CA x Y ; s PP1
D.E
H.L PP qq
SP -
PC mmmm _~~mmm+:D Program
IX - Memory
IY
I ED mmmm
R I .----1 6F  mmmmmmmm++ 2 1
t-__-lImmmm +  3
RLD
--.".-'
ED 6F
<!-- End of picture text -->

The four low-order bits of a memory locatIOn (specified by the contents of register pair HL) are copied Into the four high-order bits of the same memory location. The prevIous contents of the four high-order bits of that memory location are copied into the four low-order bits of the Accumulator. The prevIous four low-order bits of the Accumulator are copied Into the four low-order bits of the specified memory location. 

Suppose the Accumulator contains 7F16. HL register pair contains 400016. and memory location 400016 contains 1216. After execution of the instruction 

RLD 

the Accumulator will contain 7116 and memory location 400016 will contain 2F16: 

<!-- Start of picture text -->
Before After
Accumulator Memorv Accumulator Memory
7 I F J o::DJ~l ffi]
\ \t_.,/ll~
..... ...'
high-order blt=O~::t-~~~-O Non-zero result. set Z to 0
4 ones. set P/0 to 1
<!-- End of picture text -->

3-136

---

<!-- page:180 -->
###### RR reg - ROTATE CONTENTS OF REGISTER RIGHT THROUGH CARRY
<!-- Start of picture text -->
r CIIII 'I
s Z ACP/D N C Data
FlxlxlOlxlOI
A
~
D.E
H.L
PCSP mmmm -. ::l. - mmmm + 2 Program
IX Memory
IY
I I CB mmmm
R I 00011001 mmmm + 1
mmmm+2
!----I,I  mmmm +  3
<!-- End of picture text -->

The illustration shows execution ofL\RR C: 

<!-- Start of picture text -->
CB 00011 xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 forreg=L
111 for reg=A
<!-- End of picture text -->

Rotate contents of specified register nght one bit through Carry. 

Suppose Register H contains OF 16 and Carry IS set to 1. After the instruction RR H 

has executed. Register H will contain 8716. and Carry will be 1 

<!-- Start of picture text -->
-- Before -- After
Register H Carry Register H Carry
100 00 111 11
1 sets S to 1 LNon-zero result. set Z to  a
4 ones. set P/0 to 1
<!-- End of picture text -->

3-137

---

<!-- page:181 -->
<!-- Start of picture text -->
RR (HL) - ROTATE CONTENTS OF MEMORY LOCATION
RIGHT THROUGH CARRY
RR (IX+disp)
RR (lY+disp)
S
Z ACPrON q
IXIXIOIXIOIVI Memory
Data t
ppqq +d
A
B.C
D.E
H.L
SP
PC mmmm Program
~--.{"mmmm +l:)
IX Memory
IY ppqq
I I FD mmm m
R I i CB mmmm+l
(Ppqq+d~ d mmmm+2
- lE mmmm+3
mmmm+4
<!-- End of picture text -->

The illustratIOn shows execution of RR (lY+disp): 

<!-- Start of picture text -->
RR (lY+~)
-.,,-'J;;h
<!-- End of picture text -->

Rotate contents of memory location (specified by the sum of the contents of the IY register and the displacement value dl right one bit through Carry. 

Suppose the IY register contains 450016. memory locatIOn 450F16 containS 1D16. and Carry IS set to O. After execution of the instruction 

RR (lY+OFHl 

memory location 450F16 will contain OE16. and Carry will be 1 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1000111011 @] OJ
o  sets S to 0
3 ones. set P/0 to 0
<!-- End of picture text -->

<!-- Start of picture text -->
RR (lX+disp)
-.,,-' -.-
~
<!-- End of picture text -->

ThiS instruction is Identical to RR (lY+displ. but uses the IX register Instead of the IY register. 

**3-138**

---

<!-- page:182 -->
RR (HU ~ CB lE 

Rotate contents of memory location (specified by the contents of the HL register pair) fight one bit through Carry. 

###### RRA-ROTATE ACCUMULATOR RIGHT THROUGH CARRY
<!-- Start of picture text -->
s Z AC P/O N i Data
F  I I 101 101
1
B.C
D.E
H.L ~
SP
PC mmmm ~...:mmm+) Program
IX emorY
IY
I' I 1F mmmm
R I mmmm+ 1
mmmm+2
mmmm+3
~
RRA
IF
<!-- End of picture text -->

Rotate Accumulator contents fight one bit through Carry status. 

Suppose the Accumulator contains 7A16 and the Carry status IS set to 1. After the instruction 

RRA 

has executed. the Accumulator will contain B016 and the Carry status will be reset to 0: 

|Before
Accumulator
|Carry
|After
Accumulator|Carry|
|---|---|---|---|
|1011110101|m|**11011 11011**|**@]**|

**3-139**

---

<!-- page:183 -->
###### RRC reg - ROTATE CONTENTS OF REGISTER RIGHT CIRCULAR
<!-- Start of picture text -->
s Z AC PIO N C Data
FLXIXIOIXIOl
A
B.C
D.E
SP -
PC mmmm ~mmm+!) Program
IX - Memory
IY
I I CB mmmm
R I 00001101 mmmm + 1
mmmm+2
1----1 mmmm + 3
<!-- End of picture text -->

The illustration shows execution of RRC L: 

<!-- Start of picture text -->
RRC reg
l~
CB 00001 xxx
000 for reg=B
001 for reg=C
010 for reg=O
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Rotate contents of specified register right one bit clrcularry. copying bit 0 Into the Carry status. 

Suppose Register 0 contains A916 and Carry is O. After execution of 

RRC 0 

Register 0 will contain 0416. and Carry will be 1 

<!-- Start of picture text -->
Before After
Register 0 Carry Register 0 Carry
1101010011 [Q] 1110101001 IT1
4 ones. , set "" P/0  S " to,..re.,,,"1 "'"It. '" Z 100
<!-- End of picture text -->

**3-140**

---

<!-- page:184 -->
###### RRC (HL)ROTATE CONTENTS OF MEMORV LOCATION RRC OX +disp) RIGHT CIRCULAR RRC OV +disp)
<!-- Start of picture text -->
S ZACP/ON C Data
FXXOXO Memory
A pPqq
B.C
D.E
H.L pp qq +
SP
PC mmmm -- :I~mmm+:D Program
IX Memory
IY
1\ I CB mmmm
R I OE mmmm+ 1
mmmm+2
mmmm+3
~
<!-- End of picture text -->

The illustration shows execution of RRC (HL): 

<!-- Start of picture text -->
RRC (HU
~
CB OE
<!-- End of picture text -->

Rotate contents of memory location (specified by the contents of the HL register pair) right one bit circularly. copYing bit 0 into the Carry status. 

Suppose the HL register pair contains 450016. memory location 450016 contains 3416. and Carry is set to 1. After execution of 

RRC (HL) 

memory location 450016 will contain 1A16. and Carry will be 0: 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1001101001 OJ
o sets S to 0 L.Non-zero result. set Z to 0
3 ones. set PIO to 0
RRC (IX+disp)
'Xh
<!-- End of picture text -->

Rotate contents of memory location (specified by the sum of the contents of the IX 

3-141

---

<!-- page:185 -->
register and the displacement value d) right one bit circularly, copying bit 0 into the Carry status. 

RRC (IY+disp) E 

This instruction IS identical to the RRC (IX+disp) instruction, but uses the IY register instead of the IX register. 

###### RRCA - ROTATE ACCUMULATOR RIGHT CIRCULAR
<!-- Start of picture text -->
s Z AC P/O N C Data
FL I 101 101
B.C
D.E
H.L ~
SP
PC mmmm ~~~mmm+l -, V Program
IX emorY
IY
1 I OF mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
---RRCA
OF
<!-- End of picture text -->

Rotate Accumulator contents fight one bit circularly, cOPYing bit 0 into the Carry status. 

Suppose the Accumulator contains 7A16 and the Carry status is set to 1. After the instruction 

###### RRCA 

has executed, the Accumulator will contain 3016 and the Carry status will be reset to 0: 

|Before
Accumulator|Carry
|After
Accumulator|Carry|
|---|---|---|---|
|1011110101|OJ|1001111011|[Q]|

RRCA should be used as a logical instruction. 

**3-142**

---

<!-- page:186 -->
**RRD - ROTATE ONE BCD DIGIT RIGHT BETWEEN THE ACCUMULATOR AND MEMORY LOCATION** 

<!-- Start of picture text -->
S Z AC p!a N C Data
Ixlxlolxlol I M~ry
r I~~
A x I V r I s q
B.C I
D.E
H.L PP qq P t
SP "
PC mmmm __~:.l mmmm + 2 Program
IX Memory
IY
I I ED mmmm
R I 67 mmmm+1
mmmm+2
.----I  mmmm  +  3
--RRD
ED 67
<!-- End of picture text -->

The four high-order bits of a memory location (specified by the contents of register pair HL) are copied Into the four low-order bits of the same memory location. The previous contents of the four low-order bits are copied into the four low-order bits of the Accumulator. The prevIous four low-order bits of the Accumulator are copied Into the four high-order bits of the specified memory location. 

Suppose the Accumulator contains 7F16' HL register pair contains 400016, and memory location 400016 contains 1216. After execution of the instruction 

RRD 

the Accumulator will contain 7216 and memory location 400016 will contain F116: 

<!-- Start of picture text -->
Before After
Accumulator Memory Accumulator Memory
7
\ F J ~  rpj}2 \ I SE2 lIDJ
"
'<, /' L
High-order blt=:'-S:t :-: ° Non-zero result,
4 ones, set P/O to 1 set Z to °
<!-- End of picture text -->

**3-143**

---

<!-- page:187 -->
<!-- Start of picture text -->
RST n - RESTART
S Z ACP/O N C Data
F 0 I I I I :J Memory
I mm+1 ppqq-2
A 1-' mm ppqq-l
B.C - ppqq
D.E {:" ppqq-2 )
H.L SP ppqq -- .......
PC mmmm ~~mmm+y. Program
IX Memorv
IY I
I I Cooooooooooxxxooo -6 - 11 xxx 111 mmmm
R I mmmm+1
mmmm+2
mmmm+3
lA-
11 xxx 111
<!-- End of picture text -->

Call the subroutine ongined at the low memory address specified by n. 

When the instruction 

###### RST 18H 

has executed. the subroutine origlned at memory location 001816 is called. The preVIOUS Program Counter contents are pushed to the top of the stack. 

Usually. the RST Instruction is used in conjunction with Interrupt processing. as described in Chapter 12. 

<!-- Start of picture text -->
SUBROUTINE
CALL USING
RST
<!-- End of picture text -->

If your application does not use all RST instruction codes to service Interrupts. do not oYerlook the possibility of calling subroutines uSing RST Instructions. Ongin frequently used subroutines at appropriate RST addresses. and these subroutines can be called with a single-byte RST instruction instead of a three-byte CALL Instruction. 

**3-144**

---

<!-- page:188 -->
###### SBC A,data-SUBTRACT IMMEDIATE DATA FROM ACCUMULATOR WITH BORROW
<!-- Start of picture text -->
s Z AC P/O N [ 1 Data
F I X 1 X  I X  1 X  11 'I X I (. : xx-yy-C")---
A xx
B.C
D.E
H.lSP " - ~
PC mmmm ~mmmm+2 Program
IX - Memory
IV
I I DE mmmm
R I '-- YV mmmm+ 1
mmmm+2
mmmm+3
SBC--A. data
DE -.- yy
<!-- End of picture text -->

Subtract the contents of the second object code byte and the Carry status from the Accumulator. 

Suppose xx=3A 16 and Carry= 1. After the instruction 

SBC A.7CH 

<!-- Start of picture text -->
has executed, the Accumulator will contain B016·
3A 0011 1010
Twos comp of 7C 1 000 0 1 00
Twos comp of Carry 1 1 1 1 1 1 1 1
101 1 1 101
1 "" 5" 1
fJ L Noo - w , '""'t ." Z" 0
Borrow. set C to 1 - Borrow. set AC to 1
1Of 1=0, set Pia to 0 Subtract Instruction, set N to 1
<!-- End of picture text -->

The Carry flag IS set to 1 for a borrow and reset to 0 if there IS no borrow. 

**3-145**

---

<!-- page:189 -->
**SBC A,reg - SUBTRACT REGISTER WITH BORROW FROM ACCUMULATOR** 

<!-- Start of picture text -->
I
S Z ACPIQ N C .t Data
Ixlxlxlxlqxl " xx-yy-C
A xx
B.C " ~c,~I~,
D.E C, D. E, H or L
H.L SP is yy -
PC mmmm ~~.J..mmmm+ _/' :i 1 ) Program
IX Memorv
IY
I H l00llxxx mmmm
R I mmmm+ 1
t---""'1 mmmm +  2
t-----t mmmm +  3
SBC A. reg
~
10011 xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Subtract the contents of the specified register and the Carry status from the Accumulator. 

Suppose xx=E316' Register E contains A016. and Carry=l. After the instruction 

SBC A.E 

has executed. the Accumu lator will contain 4216. 

<!-- Start of picture text -->
E3 1110 0011
Two's comp of AO 0110 0000
Two's comp of 1 1 1 1 1 1 1 1 1
0100
r 0010L Noo-"" re,,'t '" Z ,,0
No borrow. set C to 0 '------No borrow. set AC to 0
1-+1 =0. set PIO to 0 Subtract Instruction, set N to 1
<!-- End of picture text -->

The Carry flag is set to 1 for a borrow and reset to 0 if there IS no borrow. 

**3-146**

---

<!-- page:190 -->
###### SBC A,(HL)SUBTRACT MEMORY AND CARRY FROM SBC A, (IX+disp) ACCUMULATOR SBC A,(lY+disp)
<!-- Start of picture text -->
S ZACP/ON C Data
F IXIXIXIXlllX Memorv
.1
A xx .:;"".-=C xx-yy-C).- yy
B.C - PP;
D.E
H.l PP qq
SP
PC mmmm .-. ---::I~mmm~ - + V 1 Program
IX Memorv
IY
I 9E mmm m
R I mmmm+ 1
mmmm+2
mmmm+3
~
<!-- End of picture text -->

The illustration shows execution of SBC A.(HL): 

Subtract the contents of memory location (specified by the contents of the HL register paid and the Carry from the Accumulator. 

Suppose Carry=O. ppqq=400016' xx=3A16, and memory location 400016 contains 7C 16. After execution of the instruction 

SBC A,(HL) 

the Accumulator will contain BE16. 

<!-- Start of picture text -->
3A 0011 1010
Two's comp of 7C 1 000 0100
Two's comp of Carry o
101 1 1 1 10
1 sets S to 1
f.J L Noo-""  ""It '" Z to  a
Borrow, set C to 1 '-------Borrow, set AC to 1
O¥O=O, set PIO to 0 Subtract instruction, set N to 1
<!-- End of picture text -->

The Carry flag is set to 1 for a borrow and reset to 0 if there IS no borrow. 

SBC A,{IX+disp) "-v-" -,- 

DD 9E d 

Subtract the contents of memory location (specified by the sum of the contents of the IX register and the displacement value d) and the Carry from the Accumulator. 

This instruction IS identical to the SBC A,{IX+disp) instruction, except that It uses the IY register Instead of the IX register. 

**3-147**

---

<!-- page:191 -->
**SBC Hl,rp - SUBTRACT REGISTER PAIR WITH CARRY FROM HAND l** 

<!-- Start of picture text -->
: I[~[IISZACPIONC x[I1 ~xI!ExIII1I!ZX}~--------II"'II>1E? Data
B.C Be. DE. HL or SP
D.E I contains ~yyy
H.L xx I xx
SP
PC mmmm ~ :1. -- mmmm + 2 Program
IX - Memorv
IV
I I ED mmmm
R I 01xx0010 mmmm + 1
mmmm+2
....---11 mmmm + 3
lX
01 xx 0010
00 for rp is register pair BC
01 for rp IS register pair DE
10 for rp IS register pair HL
11 for rp IS Stack POinter
<!-- End of picture text -->

Subtract the contents of the designated register pair and the Carry status from the HL register pair. 

Suppose HL contains F4A216. BC contains A03416, and Carry=O. After the instruction SBC HL,BC 

has executed, the HL register pair will contain 546E16: 

<!-- Start of picture text -->
Two's camp of F4A2 1111 0100 1010 0010
Two's camp of A034 0101 1111 1100 1100
Two's camp of Carry o
0101 0100 0110 1110
o sets S to 0 LNon-zero result, set Z to 0
tJ
No borrow, set C to 0 1.... No borrow,
1 ¥ 1=0, set P/O to 0 Subtract instruction, set N to 1
<!-- End of picture text -->

The Carry flag IS set to 1 for a borrow and reset to 0 if there IS no borrow. 

**3-148**

---

<!-- page:192 -->
<!-- Start of picture text -->
SCF - SET CARRY FLAG
S ZACP/ON C~ Data
F' I I I I I 1
A
B.C
D.E
H.L
SP
PC mmmm :::::;;: '"I mmmm+ 1 Program
IX emorY
""""' - -
IY
I I 37 mmmm
R I mmmm+l
mmmm+2
mmmm+3
~
SCF
37
<!-- End of picture text -->

When the SCF instruction IS executed. the Carry status IS set to 1 regardless of ItS preVIOUS value. No other statuses or register contents are affected. 

**3-149**

---

<!-- page:193 -->
###### SET b,reg - SET INDICATED REGISTER BIT
<!-- Start of picture text -->
S Z AC PIO N C Data
d I I I I
A -
"
S,C 1
D,E I' ....... -
H,L VVVV VVVY
SP -
PC mmmm ~:I~mmm+v Program
IX - Memory
IY
I CS mmmm
R • I 11bbbxxx mmmm + 1
mmmm+2
1----1 mmmm  + 3
<!-- End of picture text -->

<!-- Start of picture text -->
11\
CB 11 bbb xxx
-,- -.-
Bit bbb xxx Register
o 000 000 B
1 001 001 C
2 010 010 D
3 011 011 E
4 100 100 H
5 101 101 L
6 110 111 A
7 111
<!-- End of picture text -->

SET indicated bit within specified register, After the instruction 

SET 2.L 

has executed. bit 2 In Register L will be set. (Bit 0 IS the least significant bit.) 

**3-150**

---

<!-- page:194 -->
**SET b,(HL) -SET BIT b OF INDICATED MEMORY POSITION SET b,(IX+disp) SET b,(IY+disp)** 

<!-- Start of picture text -->
S Z AC Pia N C
F I I I I I I I
A q
B.C
yvyy yyyy P;
D.E
H,L PP qq'
SP
PC mmmm ~~mmm+2 -- :> Program
IX - Memory
IY
I CB mmmm
R I l1bbbllO mm mm+l
I-----f  mmmm + 2
I--__-fmmmm  +  3
<!-- End of picture text -->

The illustration shows execution of SET b,(HU. Bit 0 is the least significant bit 

<!-- Start of picture text -->
lr~
<!-- End of picture text -->

<!-- Start of picture text -->
CB 11 bbb 110
Bit Set bbb
o 000
1 001
2 010
3 011
4 100
5 101
6 110
7 111
<!-- End of picture text -->

Set Indicated bit within memory location Indicated by HL Suppose HL contains 400016. After the instruction 

SET 5.(HL) 

has executed. bit 5 In memory position 400016 will be 1. 

<!-- Start of picture text -->
~
DD CB d 11 bbb 110
<!-- End of picture text -->

Set Indicated bit within memory location Indicated by the sum of Index Register IX and displacement 

**3-151**

---

<!-- page:195 -->
Suppose Index Register IX contains 400016. After execution of 

SET 6.(lX+5H) 

<!-- Start of picture text -->
bit 6 In memory location 400516 ~ will be 1.
FD CB d 11 bbb 110
bbb is the same as In SET b. (HU
<!-- End of picture text -->

This instruction IS identical to SET b.(lX+displ. except that It uses the IY register instead of the IX register. 

###### SLA reg - SHIFT CONTENTS OF REGISTER LEFT ARITHMETIC
<!-- Start of picture text -->
S ZAcP/ON 9- Data
FIX'X'O'X'O' '.
A
/'
0
" ")
D.E
H.L
SP ,
PC mmmm 1-&:""::1 mmmm + 2 Program
IX ...... - Memory
IV
I i CB mmmm
R I 001ססoo1 mmmm + 1
1-----1 mmmm + 2
1-__--1 mmmm + 3
<!-- End of picture text -->

The illustration shows execution of SLA C. 

<!-- Start of picture text -->
SLA reg
r~
CB 00100 xxx
-.-
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Shift contents of specified register left one bit. resetting the least significant bit to O. Suppose Register B contains 1F16. and Carry= 1. After execution of 

SLA B 

Register B will contain 3E16 and Carry will be zero. 

**3-152**

---

<!-- page:196 -->
<!-- Start of picture text -->
Before After
Register B Carry Register B Carry
10001 1 1 111 [Q]
o sets S to 0 ~Non-zero result. set Z to 0
5 ones. set P/O to 0
<!-- End of picture text -->

**SLA (HL) - SHIFT CONTENTS OF MEMORY LOCATION SLA (lX+disp) LEFT ARITHMETIC SLA (lY+disp)** 

<!-- Start of picture text -->
S Z AC P/O N C Data
F0X1i1XI 0  I 1 411I Memory
A l
S.C pp qq
D.EH.L pp qq •
SP
PC mmmm ~~mmm+v Program
IX - Memory
IY
I I CB mmmm
R I 26 mmm m+l
mmmm+2
1----1 mmmm + 3
<!-- End of picture text -->

The illustration shows execution of SLA (HU: 

SLA (HU --.,.-' CB 26 

Shift contents of memory location (specified by the contents of the HL register pairlleft one bit. resetting the least significant bit to O. 

Suppose the HL register pair contains 450016. memory location 450016 contains 8416. and Carry=O. After execution of 

<!-- Start of picture text -->
SLA (HU
<!-- End of picture text -->

memory location 450016 will contain 0816. and Carry will be 1. 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1100001001 ill ill
o sets S to 0 LNon-zero result. set Z to 0
<!-- End of picture text -->

lone. set _P/O_ to 0 

**3-153**

---

<!-- page:197 -->
SLA (IX+disp) n 

Shift contents of memory location (specified by the sum of the contents of the IX register and the displacement value d) left one bit arithmetically. resetting least significant bit to O. 

SLA OY+disp) n 

This instruction IS identical to SLA Ox+displ. but uses the IY register instead of the IX register. 

<!-- Start of picture text -->
SRA reg - ARITHMETIC SHifT RIGHT CONTENTS Of
REGISTER
S Z AC P/O N C Data
IXIXIOIXI.OI
A +
S.C ( i41
D.E '-
H.L ~
SP .",.
PC mmmm :::;;;::"""'" mmmm+2 Program
IYIX ..... - Memory
I • CS mmmm
R 00101111 mmmm + 1
1I-----lI mmmm + 2
I----i mmmm + 3
<!-- End of picture text -->

The illustration shows execution of SRA A: 

<!-- Start of picture text -->
--t\
CB 00101 xxx
-.-
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Shift specified register right one bit. Most significant bit is unchanged. Suppose Register H contains 5916. and Carry=O. After the instruction 

SRA H 

has executed. Register H will contain 2C16 and Carry will be 1. 

**3-154**

---

<!-- page:198 -->
<!-- Start of picture text -->
Before After
Register H C Register H C
10 1 0 1 1 00 1i @] III
o sets S to 0 l.Non-zero result. set Z to 0
3 ones. set P/0 to 0
<!-- End of picture text -->

**SRA (HL)ARITHMETIC SHIFT RIGHT CONTENTS OF SRA (lX+disp) MEMORY POSITION SRA (lY+disp)** 

<!-- Start of picture text -->
S Z ACP!ON  f Data
IX\X\O\X\O\lI Memory
A
+d
B.C ppqt
D.E L
H.L
SP -
PC mmmm -." '" _/ :1  mmmm  + V  4 Program
IX ppqq Memory
IY
I I DO mmm m
R I CB mmm m+l
~pqq+d~ d mmm m+2
2E mmm m+3
mmm m+4
<!-- End of picture text -->

The illustration shows execution of SRA (IX+disp): 

<!-- Start of picture text -->
SRA (IX+disp)
'-v-" -.-
J;:hr
<!-- End of picture text -->

Shift contents of memory location (specified by the sum of the contents of Register IX and the displacement value d) right. Most significant bit is unchanged. Suppose Register IX contains 340016. memory location 34AA16 contains 2716. and Carry=1. After execution of 

<!-- Start of picture text -->
SRA (IX+OAAH)
<!-- End of picture text -->

memory location 34AA16 will contain 1316. and Carry will be 1. 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1001001111 ill OJ
o  sets S to 0 LNon-zero result. set Z to 0
3 ones. set P 10 to 0
<!-- End of picture text -->

**3-155**

---

<!-- page:199 -->
SRA (IY+disp) 

<!-- Start of picture text -->
J:h
<!-- End of picture text -->

This instruction IS identical to SRA (IX+disp). but uses the IY register Instead of the IX register. 

<!-- Start of picture text -->
SRA (HL)
'-v-'
CB 2E
<!-- End of picture text -->

Shift contents of memory location (specified by the contents of the HL register pair) fight one bit. Most significant bit IS unchanged. 

**SRL reg - SHIFT CONTENTS OF REGISTER RIGHT LOGICAL** 

<!-- Start of picture text -->
-
r
s Z AC P/O N C '- 0 ~ Data
FIOIXIOIXIOI
A
S.C
~.~
H.L
SP ...r
PC mmmm -. -:::l mmmm + 2 Program
IX Memorv
IY
I I CS mmmm
R B 00111011 mmmm + 1
mmmm+2
1----1  mmmm + 3
The illustration shows execution of l\ SRL E:
CB 00111 xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Shift contents of specified register fight one bit. Most significant bit IS reset to O. Suppose Register D contains 1F16. and Carrv=O. After execution of 

SRL D 

Register D will contain OF16. and Carry will be 1. 

**3-156**

---

<!-- page:200 -->
<!-- Start of picture text -->
Before After
Register D Carry Register D Carry
1000111111 @] 10000 11111 IJJ
~
4 ones. set P/0 to 1 L...Non-zero result, set Z to 0
SRL (HL)- SHIFT CONTENTS OF MEMORY LOCATION
SRL (IX+disp) RIGHT LOGICAL
SRL (lY+disp)
<!-- End of picture text -->

<!-- Start of picture text -->
s Z AC Pia N C
: m:EJ 0 I x ro:~~
B,C
D,E ,
H,L pp I qq
sp
PC mmmm l..OiL.~mmm+V Program
IX - Memory
IY
I I CB mmmm
R I 3E mmmm+l
I- __ -immmm  +  2
I-__ -immmm  +  3
<!-- End of picture text -->

The illustration shows execution of SRL (HL): 

<!-- Start of picture text -->
SRL (HL)
~
CB 3E
<!-- End of picture text -->

Shift contents of memory location (specified by the contents of the HL register paid right one bit Most significant bit is reset to 0, 

Suppose the HL register pair contains 200016. memory location 200016 containS 8F16. and Carry=O, After execution of 

SRL (HL) 

memory location 200016 will contain 4716. and Carry will be 1. 

<!-- Start of picture text -->
Before After
Memory Carry Memory Carry
1100011111 [Q] 1010001111 OJ
~
4 ones. set P/0 to 1 L. Non-zero result, set Z to 0
SRL (IX+disp)
~
<!-- End of picture text -->

Shift contents of memory location (specified by the sum of the contents of the IX register and the displacement value d) right one bit Most Significant bit IS reset to 0, 

3-157

---

<!-- page:201 -->
<!-- Start of picture text -->
SRL (IY+disp)
J:h,
<!-- End of picture text -->

This instruction is identical to SRL (IX+disp), but uses the IY register Instead of the IX register. 

###### SUB data-SUBTRACT IMMEDIATE FROM ACCUMULATOR
<!-- Start of picture text -->
S ZACP/ON C Data
F[x  Lx J x I X  11 I x I
A xx ~~:x:yyr
B.C
D.E
H.L
SP -
PC mmmm ~~mmm+) Program
IX - Memory
IY
I D6 mmmm
R I I - yy mmmm+l
mmmm+2
mmmm+3
SUB data
D6 VV
<!-- End of picture text -->

Subtract the contents of the second oblect code byte from the Accumulator. 

Suppose xx=3A16· .After the instruction 

<!-- Start of picture text -->
SUB 7CH
<!-- End of picture text -->

has executed. the Accumulator will contain BE16. 

<!-- Start of picture text -->
3A 001 1 1010
Two's comp of 7C = 1 000 01 00
1 01 1 1 1 1 0
1 sets S to 1 I U t L NOO'"'' co,"". '" Z to 0
Borrow, set C to 1 - Borrow. set AC to 1
o¥ OdO, set P 10 to 0 Subtract Instruction, set N to 1
<!-- End of picture text -->

Notice that the resulting carry is complemented. 

**3-158**

---

<!-- page:202 -->
###### SUB reg - SUBTRACT REGISTER FROM ACCUMULATOR
<!-- Start of picture text -->
S Z ACP/0N C - Data
-, xx-yy
~ .......
r.
A xx
B.C c,
D.E }-coo"IA'D. E. H  or L  IS YY
H.L SP ~ - ~
PC mrnmm ::::;;0:--::1 mmmm + 1 Program
IX IY ...... - Memory
I I 10010xxx mmmm
R I ~__-Immmm  + 1
~__-Immmm  + 2
~__-Immmm  +  3
SUB reg
'-".-'
10010 XXX
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Subtract the contents of the specified register from the Accumulator. 

Suppose xx=E3 and Register H contains A016. After execution of SUB H 

the Accumulator will contain 4316. 

E3 1 1 10 001 1 Two's comp of AO = 01 1 0 0000 0100 o sets S to 0 **r** 0011 LNo"""m re'Olt '" Z to a No borrow, set C to 0 **'-------No** borrow. set AC toO 1 ¥ 1=0, set _P/O_ to 0 Subtract Instruction, set N to 1 

Notice that the resulting carry is complemented. 

**3-159**

---

<!-- page:203 -->
**SUB (HL) - SUBTRACT MEMORY FROM ACCUMULATOR SUB (IX+disp) SUB (IY+disp)** 

<!-- Start of picture text -->
S Z AC Pia N C Data
'xlXIXlxlllxl Memorv
" -
A xx '-.--:1 xx-yy ).- yy ppqq +d
B.C
D,E
H.L
SP
PC mmmm -- ~mmm+v Program
IX ppqq ,.... - Memory
IV
I DD mmmm
R I - 96 mmmm+ 1
~pqq+d~ d mmmm+2
- mmmm+3
<!-- End of picture text -->

The illustration shows execution of SUB (lX+d): 

SUB (lX+disp) ~-.- 

DD 96 d 

Subtract contents of memory location (specified by the sum of the contents of the IX register and the displacement value d) from the Accumulator. 

Suppose ppqq=400016. xx=FF16. and memory location 40FF16 contains 5016. After execution of 

SUB (lX+OFFH) 

the Accumulator will contain AF16· 

<!-- Start of picture text -->
FF 1 1 1 1 1 1 1 1
Two's comp of 50 = 1 0 1 1 0000
1 01 0 1 1 1 1
1 sets S to 1 LNoo."ro re,"1t .., Z to a
fJ
No borrow. set C to 0 .....-----  No borrow. set AC to 0
1 "'1-1 =0. set PIO to 0 Subtract instruction, set N to 1
that the resulting carry IS complemented,
SUB (lY+disp)
---...-.. -.-
FD 96 d
<!-- End of picture text -->

Notice that the resulting carry IS complemented, 

This Instruction IS identical to SUB (IX+displ. except that It uses the IY register Instead of the IX register. 

Subtract contents of memory location (specified by the contents of the **HL** register pair) from the Accumulator, 

**3-160**

---

<!-- page:204 -->
###### XOR data - EXCLUSIVE-OR IMMEDIATE WITH ACCUMULATOR
<!-- Start of picture text -->
S Z ACP/O N C Data
F~
A XX ;,,;,,& ~x-;;'yyr
B.C
D.E
H.L SP - ~
PC mmmrn ~~mmm+~ Program
IX Memorv
IY
I EE mmmm
R I '- Vy mmmm+ 1
mmmm+2
mmmm+3
XOR data
EE Vy
<!-- End of picture text -->

Exclusive-OR the contents of the second oblect code byte with the Accumulator. Suppose xx=3A16. After the instruction 

XOR 7CH 

has executed. the Accumulator will contain 4616. 

<!-- Start of picture text -->
3A 001 1 1010
7C = 0 1 1 1 1 1 00
0100 0110
o  sets S to 0..J LNon-zero result. set Z to 0
<!-- End of picture text -->

LThree 1 bits. set _PIO_ to 0 

The Exclusive-OR instruction IS used to test for changes In bit status. 

**3-161**

---

<!-- page:205 -->
###### XOR reg - EXCLUSIVE-OR REGISTER WITH ACCUMULATOR
<!-- Start of picture text -->
S Z ACP/O N C Data
IXIXI1 iXIOIOI ::1.......  xx  "f yy)
f,
A -.
B,C ~ Coo.~ol~'
C, D, E, H or L
D,E
IS yy
H,L ~
SP /"
PC mmmm ...--,. mm mm + 1 Program
IX - Memory
IY
I I 10101xxx mmmm
R I mmmm+l
II----I mmmm  +  2
II- __ -Immmm  +  3
XOR reg
~
10101 xxx
000 for reg=B
001 for reg=C
010 for reg=D
011 for reg=E
100 for reg=H
101 for reg=L
111 for reg=A
<!-- End of picture text -->

Exclusive-OR the contents of the specified register with the Accumulator, Suppose xx=E316 and Register E contains A016, After the instruction 

XOR E 

has executed, the Accumulator will contain 4316, 

LThree 1 bitS, set PIO to 0 

The Exclusive-OR instruction IS used to test for changes In bit status. 

3-162

---

<!-- page:206 -->
**XOR (HL) - EXCLUSIVE-OR MEMORY WITH ACCUMULATOR XOR (IX+disp) XOR (lY+disp)** 

<!-- Start of picture text -->
S Z AC PIO N C Data
Ixlxl 1 1XIOIOI Memory
-
A xx -..---:t'" xx¥ yy ~ yy ppqq +d
S.C
o.E •
H.L
PC SP mmmm ......- :.J.  , mmmm+ 3 Program
IX ppqq 10- " Memory
IY
I I 00 mmmm
R I - AE mmmm+l
le..(ppqq+~ d mmmm+2
mmmm+3
<!-- End of picture text -->

The illustration shows execution of XOR (IX+disp): 

Exclusive-OR contents of memory location (specified by the sum of the contents of the IX register and the displacement value d) with the Accumulator. 

Suppose xx=E316. ppqq=450016. and memory location 45FF16 contains A016. After the Instruction 

has executed. the Accumulator will contain 4316. 

XOR (IY+disp) ~-.- 

FD AE d 

This instruction is identical to XOR (IX+displ. except that It uses the IY register Instead of the IX register. 

XOR (HU --..-' 

Exclusive-OR contents of memory location (specified by the contents of the HL register paid with the Accumulator. 

3-163

---

<!-- page:207 -->
###### _8080A/Z80_ COMPATIBILITY
**Although the zao microprocessor can certainly be used on its own merits. one of its important characteristics is its compatibility with the aOaOA microprocessor.** This compatibility has the following features: 

**8080A/Z80 COMPATIBILITY FEATURES** 

- 1) All 8080A machine language Instructions are also Z80 machine language instructions. 

- 2) All 8080A registers are also Z80 registers (see Table 3-6). 

- 3) Almost all 8080A programs will run on a Z80. with some minor differences to be noted later. 

- 4) The Z80 has instructions, registers, and other features not present on the 8080A. so Z80 programs will not generally run on 8080A processors. 

**Note that this compatibility does not extend to assembly language source statements** since Z80 assemblers and 8080A assemblers use different operation code mnemonics. **Table 3-7 contains a list of the aOaOA mnemonic codes and the corresponding Z80 codes. while Table 3-8 is the same list organized by Z80 codes.** 

Readers should note the binary coding limitations that thiS compatibility places on the extra featu res of the Z80 microprocessor. The 8080A has some unused operation codes (see Table 3-9) that are used for some of the Z80's extra Instructions. But there are simply not enough such codes to _cover_ the large number of features in a simple form. 

Thus, many of the added Z80 instructions require a 2-byte operation code. The first byte IS CB, DO, ED. or FD. Note the follOWing meanings of these codes from Table 3-9: 

**8080AlZ80 ASSEMBLY LEVEL CONVERSION** 

**8080A UNUSED OPERATION** **CODES** 

**2-BYTE OPERATION CODES** 

CB - a register or bit operation DO - an operation involVing register IX ED - a miscellaneous non-8080A instruction not _covered_ elsewhere 

FD - an operation involVing register IY 

The second byte of the operation code describes the actual operation to be performed. 

**FASTER AND SLOWER EXECUTING INSTRUCTIONS** 

The end result is that these multi-byte instructions execute rather **FASTER AND** slowly (and use more memory) because an additional memory **SLOWER** access is required. The reader should be aware of this _vanatlon_ In **EXECUTING** execution times and try to use faster executing instructions when **INSTRUCTIONS** possible. This warning particularly applies to the extra shift instructions (RLC, RRC, RL. RR. SRA, SRL) and to instructions Involving the Index registers IX and IY. 

**There are a few minor incompatibilities between the 8080A and the Z80.** These are: 

**8080A/Z80 INCOMPATIBILITIES** 

- 1) The Z80 uses the P (or P/O) flag to Indicate twos complement _overflow_ after anthmetlc operations. The 8080A always uses thiS flag for panty. 

- 2) The Z80 and 8080A execute the DAA Instruction differently. On the Z80, thiS instruction will correct decimal subtraction as well as decimal addition. On the 8080A. It will correct only decimal addition. 

- 3) The Z80 rotate instructions clear the AC flag. The 8080A rotate Instructions do not affect the AC flag. 

**3-164**

---

<!-- page:208 -->
Table 3-6. Register and Flag Correspondence between Z80 and 8080A 

|zao Register|SOaOA Register|
|---|---|
|A|A|
|A'|None|
|B|B|
|B'|None|
|C|C|
|C'|None|
|0|0|
|0'|None|
|E||
|E'|None|
|F|Least Significant Half of PSW|
|F|None|
|H|H|
|H'|None|
|I|None|
|IX|None|
|IY|None|
|L||
|L'|None|
|R|None|
|PC|PC|
|SP|SP|
|zao Register Pelrs|BOaOA Register Pairs|
|BC|B|
|DE|D|
|HL|H|
|AF|PSW|
|zao Flags|aOaOA Flags|
|C (Carry)|C (Carryi|
|H (Half-Carry)|AC (Auxiliary Carryi|
|N (Subtract)|None|
|Pia (Paritv/Overflowl|P (Paritvi|
|S(Sign)|S(Sign)|
|Z (Zero)|Z (Zeroi|

The Z80 is not compatible with the extra features of the 8086 microprocessor. The codes used for RIM and SIM on the 8085 are used for relative jumps (NZ and NC) on the Z80. 

8085/Z80 INCOMPATIBILITIES 

Instruction timings on the 8080A, 8085, and Z80 all TIMING differ. Programs that depend on precise instruction timINCOMPATIBILITIES ings will therefore execute properly only on the processor for which they were written. 

The N flag on the Z80 occupies bit 2 of the F register; the corresponding bit in the Processor Status Word of the 8080A is always a logic '1'. 

3-165

---

<!-- page:209 -->
Table 3-7 Correspondence between 8080A and Z80 Mnemonics 

|**aoaOA**|Mnemonic|**zao**|Mnemonic|**aoaO**|**A** Mnemonic|**za**|**o** Mnemonic|
|---|---|---|---|---|---|---|---|
|ACI|**data**|ADC|A,data|LHLD|addr|LD|HL,(addr)|
|ADC|**reg or M**|ADC|A,rag or (HLI|LXI|rp,datale|LD|rp,datale|
|ADD|**reg or M**|ADD|A,reg or (HU|MOV|**reg,reg or M**|LD|reg,rag or (HU|
|ADI|**data**|ADD|A,data|MOV|**reg or M,reg**|LD|rag or (HLI,reg|
|ANA|**reg or M**|AND|reg or (HU|MVI|**reg or M,data**|LD|reg or (HU,data|
|ANI|dete|AND|data|NOP||NOP||
|CALL|addr|CALL|eddr|ORA|**reg or M**|OR|reg or (HLI|
|CC|**addr**|CALL|C.addr|ORI|**data**|OR|**data**|
|CM|addr|CALL|M,addr|OLrr|port|OUT|(portl.A|
|CMA||CPL||PCHL||JP|(HU|
|CMC||CCF||POP|pr|POP|pr|
|CMP|**reg or M**|CP|reg or (HU|PUSH|pr|PUSH|pr|
|CNC|**addr**|CALL|NC,addr|RAL||RLA||
|CNZ|**addr**|CALL|NZ,addr|RAR||RRA||
|CP|addr|CALL|P,addr|RC||RET|C|
|CPE|**addr**|CALL|PE,addr|RET||RET||
|CPI|**data**|CP|data|RLC||RLCA||
|CPO|addr|CALL|PO,addr|RM||RET|M|
|CZ|addr|CALL|Z,addr|RNC||RET|NC|
|DAA||DAA||RNZ||RET|NZ|
|DAD|rp|ADD|HL,rp|RP||RET|P|
|OCR|**reg or M**|DEC|reg or (HLI|RPE||RET|PE|
|DCX|rp|DEC|rp|RPO||RET|PO|
|01||01||RRC||RRCA||
|EI||EI||RST|n|RST|n|
|HLT||HALT||RZ||RET|Z|
|IN|port|IN|A,(portl|saa|**reg or M**|sac|A.reg or (HLI|
|INR|**reg or M**|INC|rag or (HU|SBI|**data**|SBC|**A,data**|
|INX|rp|INC|rp|SHLD|**addr**|LD|(addrl.HL|
|JC|**addr**|JP|C.addr|SPHL||LD|SP,HL|
|JM|addr|JP|M,addr|STA|**addr**|LD|(addr).A|
|JMP|**addr**|JP|**addr**|STAX|**8 or 0**|LD|(BCI or (DEI.A|
|JNC|addr|JP|NC,addr|STC||SCF||
|JP|addr|JP|P,addr|SUB|**reg or M**|SUB|rag or (HU|
|JNZ|addr|JP|NZ,addr|SUI|data|SUB|data|
|JPE|**addr**|JP|**PE,addr**|XCHG||EX|DE,HL|
|JPO|**addr**|JP|PO.addr|XRA|**reg or M**|XOR|**reg or (HLl**|
|JZ|**addr**|JP|Z,addr|XRI|**data**|XOR|**data**|
|LOA|addr|LD|A,(addrl|XTHL||EX|(SPI.HL|
|LDAX|a or 0|LD|A,(aC) or (DEI|||||

3-166

---

<!-- page:210 -->
Table 3-8. Correspondence between _l80_ and 8080A Mnemonlc~ 

|**zao **|**Mnemonic**|**aOaOA M**|**nemonic**|**za**|**o Mnemonic**|**BOaOA **|**Mhemonic**|
|---|---|---|---|---|---|---|---|
|ADC|A,data|ACI|**data**|INC|rp|INX|rp|
|ADC|A(HLI|ADC|M|INC|xv|-||
|ADC|Areg|ADC|reg|INC|**(xv + disp)**|||
|ADC|A.lxv + displ|-||IND||-||
|ADC|HL,rp|-||INDR||-||
|ADD|A,data|ADI|**data**|INI||-||
|ADD|A,(HLI|ADD|M|INIR||-||
|ADD
|**A.reg**
|ADD|reg|JP|**addr**|JMP|**addr**|
|ADD
ADD|A(xv + displ
HL,rp|-
bAD|rp|JP
JP|C,addr
(HLI|JC
PCHL|addr|
|ADD|IX,pp|-||JP|M.addr|JM|**addr**|
|ADD|IY.IT|-||JP|NC.addr|JNC|**addr**|
|AND|**data**|ANI|**data**|JP|NZ,addr|JNZ|**addr**|
|AND|(HLI|ANA|M|JP|P,addr|JP|**addr**|
|AND|reg|ANA|reg|JP|PE.addr|JPE|**addr**|
|AND|(xv + disp)|-||JP|PO,addr|JPO|**addr**|
|BIT|b,(HLI|||JP|Z.addr|JZ|**addr**|
|BIT
|**b,reg**
|-||JP|xv|-||
|BIT|**b,{xy +** displ|-||JR|C.disp|-||
|CALL|**addr**|CALL|addr|JR|**disp**|-||
|CALL|C.addr|CC|addr|JR|NC,disp|-||
|CALL|M.addr|CM|**addr**|JR|NZ.disp|-||
|CALL|NC,addr|CNC|**addr**|JR|Z,disp|-||
|CALL|NZ.addr|CNZ|**addr**|LD|A.laddrl|LDA|**addr**|
|CALL|P.addr|CP|addr|LD|A.lBC) or (DE)|LDAX|**8 or 0**|
|CALL|PE,addr|CPE|addr|LD|AI|||
|CALL
|PO,addr
|CPO
|**addr**
|LD|AR|-||
|CALL|Z,addr|CZ|**addr**|LD|(addr),A|STA|**addr**|
|CCF||CMC||LD|(addr),BC or DE|-||
|CP|**data**|CPI|**data**|LD|(addrl,HL|SHLD|**addr**|
|CP|(HL)|CMP|M|LD|(addrl,SP|-||
|CP|reg|CMP|reg|LD|(addrl,xv|-||
|CP|(xv + displ|-||LD|(BCI or (DE),A|STAX|**8 or 0**|
|CPD||-||LD|BC or DE,(addr)|-||
|CPDR||-||LD|HL,(addr)|LHLD|**addr**|
|CPI||-||LD|(HLl,data|MVI|**M,dats**|
|CPIR||-||LD|(HLI,reg|MOV|**M,reg**|
|CPL||CMA||LD|I,A|-||
|DAA||DAA||LD|R,A|-||
|DEC|(HLI|DCR|M|LD|**reg,data**|MVI|**reg,data**|
|DEC|reg|DCR|reg|LD|reg.lHL)|MOV|reg,M|
|DEC|rp|DCX|rp|LD|**reg,reg**|MOV|**reg,reg**|
|DEC|xv|-||LD|**reg.(xv + dispi**|-||
|DEC|**{XV + dispj**|-||LD|rp,datat6|LXI|rp,datat6|
|DI||DI||LD|SP,(addri|-||
|DJNZ|**disp**|-||LD|SP,HL|SPHL||
|EI||EI||LD|SP,xv|-||
|EX|AF,AF|-||LD|**xYdata16**|-||
|EX|DE,HL|XCHG||LD|**,**
xy.laddrl|-||
|EX|(SP),HL|XTHL||LD|**(xv + dispi,dat8**|-||
|EX|(SP),xv|-||LD|(xy + disp),reg|-||
|EXX||-||LDD||-||
|HALT||HLT||LODR||-||
|1M|m|-||LOI||-||
|IN|A.lpOrtl|IN|port|LOIR||-||
|IN|reg.lCI|||NEG||-||
|INC|(HLI|INR|M|Nap||Nap||
|INC|reg|INR|reg|OR|**data**|ORI|**data**|

- **indicates that there IS no corresponding lnstructlon.** 

**3-167**

---

<!-- page:211 -->
Table 3-8. Correspondence between Z80 

and 8080A Mnemonics (Continued) 

|Z80|Mnemonic|8080A M|nemonic|Z80|Mnemonic|8080A M|nemonic|
|---|---|---|---|---|---|---|---|
|OR|IHLI|ORA|M|RR|IHLI|-||
|OR|reg|ORA|reg|RR|reg|-||
|OR|Ixv + displ|-||RR|Ixv + displ|-||
|OTOR||-||RRA||RAR||
|OTIR||-||RRC|IHLI|-||
|OUT|ICl,reg|-||RRC|reg|-||
|OUT|IportlA|OUT|port|RRC|**(xv + disp)**|-||
|OUTO||-||RRCA||RRC||
|OUTI||-||RRO||-||
|POP|pr|POP|pr|RST|n|RST|n|
|POP|xv|-||S8C|A,data|581|**data**|
|PUSH|pr|PUSH|pr|S8C|A,IHLI|SB8|M|
|PUSH|xv|-||SBC|A,reg|588|reg|
|RES|b,lHLI|-||SBC|A,(xv + displ|-||
|RES|b,reg|-||SBC|HL,rp|-||
|RES|b,lxv + displ|-||SCF||STC||
|RET||RET||SET|b,(HLI|-||
|RET|C|RC||SET|b,reg|-||
|RET|M|RM||SET|**b,(xv + disp)**|-||
|RlIT|NC|RNC||SLA|IHLI|-||
|RET|NZ|RNZ||SLA|reg|-||
|RET|P|RP||SLA|(XV + displ|-||
|RET|PE|RPE||SRA|IHLI|-||
|RET|PO|RPO||SRA|reg|-||
|RET|Z|RZ||SRA|(xv + displ|-||
|RETI||-||SRL|IHL)|-||
|RETN||-||SRL|reg|-||
|RL|(HLI|-||SRL|**(xv + dispi**|-||
|RL|reg|-||SU8|**data**|SUI|**data**|
|RL|(XV + displ|-||SU8|IHLI|SU8|M|
|RLA||RAL||SU8|reg|SUB|reg|
|RLC|IHLI|-||SUB|Ixv + displ|-||
|RLC|reg|-||XOR|**data**|XRI|data|
|RLC|**(xv + disp)**|-||XOR|IHLI|XRA|M|
|RLCA||RLC||XOR|reg|XRA|reg|
|RLO||-||XOR|(xv + displ|-||

**indicates that there IS no corresponding instruction** 

3-168

---

<!-- page:212 -->
Table 3-9. Unused 8080A Operation Codes and Their _Z80_ Meanings 

|8080A Operation Code||Z|80 Use|||
|---|---|---|---|---|---|
|OB|EX AF.AF'|||||
|10|DJN7 disp|||||
|18|JR disp|||||
|20 IRIM on 8085i|JR NZ.disp|||||
|28|JR Z.disp|||||
|30 ISIM on BOB5)|JR NC.disp|||||
|3B|JR C.disp|||||
|CB|BIT. RES. RL. RL|C. RR. RR|C. SET. SLA|. SRA. S|RL|
|OS|EXX|||||
|DO|**All instructIons in**|**volving R**|**egIster IX.**|||
|ED|ADC
HL.rp|LD|A.I|NEG||
||CPO|LD|A.R|OTDR||
||CPDR|LD|laddr).rp|OTIR||
||CPI|LD|I.A|OUT|ICl.res|
||CPIR|LD|R.A|aUTO||
||1M
m|LD|**rp,(addr)**|OUTI||
||IN
reg.IC)|LDD||RETI||
||IND|LDDR||RETN||
||INDR|LDI||RLD||
||INI|LDIR||RRD||
||INIR|||SBC|HL.rp|
|FD|**All InstructIons In**|**volvmg R**|**egIster IY.**|||

3-169

---

<!-- page:213 -->
###### ZILOG zao ASSEMBLER CONVENTIONS
**The standard zao assembler is available from zao manufacturers and on the major time-sharing networks; it is also part of most development systems. Cross assembler versions are available for most large computers and many minicomputers.** 

###### ASSEMBLER FIELD STRUCTURE
**The assembly language instructions have the standard field structure (see Table 2-1). The required delimiters are:** 

- **1) A colon after a label, except for the pseudo-operations EQU, DEFL, and MACRO, which require a space.** 

- **2) A space after the operation code.** 

- **3) A comma between operands in the operand field. (Remember this oneil** 

- **4) A semicolon before a comment. 5) Parentheses around memory references.** 

TYPical zao assembly language Instructions are: 

START LD A.(1000l :GET LENGTH ADD HL.DE HALT 

###### LABELS
**The assembler allows six characters in labels; the first character must be a letter, while subsequent characters must be letters, numbers, ?, or the underbar character (_I. We will use only** capital letters **or numbers, although some versions of the assembler allow lower-case letters and other symbols.** 

###### RESERVED NAMES
**Some names are reserved as keywords and should not be used by the programmer. These are the register names (A, B, C. D. E, H, L, I, Rl. the double register names (IX, IV, SPI. the register names (AF, BC. DE. HL, AF'. BC', DE', HL'I. and the states of the four testable flags (C, NC, Z, NZ, M, P, PE. PO).** 

###### PSEUDO-OPERATIONS
**The assembler has the following basic pseudo-operations:** 

|**DEFB**|**DEFINE BYTE**|
|---|---|
|**DEFL**
|**DEFINE LABEL**|
|**DEFM**|**DEFINE STRING**|
|**DEFS**|**DEFINE STORAGE**|
|**DEFW**|**DEFINE WORD**|
|**END**|**END**|
|**EQU**|**EQUATE**|
|**ORG**|**ORIGIN**|

DEFB. DEFM. and DEFW are the Data pseudo-operations used to **DEFB,DEFM,** place data in ROM. DEFB IS used for 8-blt data. DEFW for 16-blt **DEFW** data. and DEFM for ASCII strings (63 or less characters long). The **PSEUDO-** only unusual feature to remember IS that DEFW stores the eight **OPERATIONS** least significant bits of data In the first word and the eight most significant bits In the second word. This IS the standard 8080A/8085/Z80 procedure for stonng addresses In memory. but IS contrary to normal practice. You must be aware of the order when stonng 16-blt data. 

3-170

---

<!-- page:214 -->
Note that DEFB and DEFW define the value of only a single byte or single word. respectively. Establishing a table of values requires a series of DEFB or DEFW pseudo-operations. one for each byte or word of data. 

###### Examples:
ADDR: DEFW 3165H results in (ADDR) = 65. and (ADDR+1) = 31 (hexadecimal). 

TCONV' DEFB 32 

ThiS pseudo-operation places the number 32 In the next byte of ROM and assigns the name TCONV to the address of that byte. 

ERROR: DEFM 'ERROR' ThiS pseudo-operation places the 7-bit ASCII characters E. R. R. O. and R In the next five bytes of ROM and assigns the name ERROR to the address of the first byte. 

OPERS: DEFW FADD DEFW FSUB DEFW FMUL DEFW FDIV 

ThiS series of pseudo-operations places the addresses FADD. FSUB. FMUL. and FDIV In the next eight bytes of memory and assigns the name OPERS to the address of the first byte. Note that the first byte contains the least significant bits of address FADD. 

DEFS IS the Reserve pseudo-operation used to assign locations In RAM: It allocates a specified number of bytes. 

EQU IS the Equate or Define pseudo-operation used to assign values to names. 

DEFL IS similar to EQU. except that DEFL allows the name to be redefined later. DEFL IS much like the SET directive In other assemblers. It should only be used to define assembly time variables (i.e.. those variables used In conditional assembly or conditional macro expansion statements). 

ORG IS the standard Origin pseudo-operation. 

zao programs usually have several origins: the origins are used as follows: 

**DEFS PSEUDO-** **OPERATION EQU PSEUDO-** **OPERATION DEFL PSEUDO-** **OPERATION** 

**ORG PSEUDOOPERATION** 

- 1) To specify the RESET address (usually zero). 

- 2) To specify interrupt entry POints (usually 0 to 6616 but may be anywhere in memory. 

- 3) To specify the starting address of the main program. 

- 4) To specify the starting addresses of subroutines. 

- 5) To define areas for RAM storage. 

- 6) To define an area for the RAM Stack. 

- 7) To specify addresses used for I/O ports and special functions. 

**3-171**

---

<!-- page:215 -->
###### Examples:
RESET EOU 0 ORG RESET 

This sequence places the RESET instruction sequence in memory beginning at address O. 

INT1 EOU 38H ORG INT1 

The instruction sequence that follows is stored In memory beginning at location 3816' 

END simply marks the end of the assembly language program. **END** The special purpose pseudo-operations CONDo MACRO, ENDC. ~~i~~~ioN and ENDM are described later in this chapter. 

###### LABELS WITH PSEUDO-OPERATIONS
**The rules and recommendations for labels with zao pseudo-operations are as follows:** 

- 1) EOU, DEFL, and MACRO require labels, since the function of these pseudo-operations IS to define the meaning of that label. 

- 2) DEF8, DEFM. DEFW, and DEFS usually have labels. 

- 3) ORG, CONDo EN DC. ENDM, and END should not have labels, since the meaning of such labels IS unclear. 

###### ADDRESSES
The Zilog Z80 assembler allows entries In the address field In any of the following forms: 

- 1) Decimal (the default case) Example: 1247 

**NUMBERS AND CHARACTERS IN ADDRESS FIELD** 

- 2) Hexadecimal (must start with a digit and end with an H) Examples: 142CH. OE7H 

- 3) Octal (must end with a or 0, but 0 IS far less confusing) Example: 12470 or 12470 

- 4) Binary (must end with B) Example: 1001001000111B 

- 5) ASCII (enclosed In single quotation marks) Example: 'HERE' 

- 6) As an offset from the Program Counter ($) Example: $+237H 

All anthmetic and logic operations within an address field assume all arguments are 16-bit data: they produce 16-bit results, These operations are allowed as part of expressions In the address field. 

**ASSEMBLER ARITHMETIC AND LOGICAL OPERATIONS** 

When defining address constants, hexadecimal notation should be used. Binary constants of 16 bits are unwieldy and hence errorprone. Octal constants are inconvenient due to the fact that addresses are stored in low-order byte high-order byte format. ThiS diVISion occurs In the middle of an octal digit. which causes you to have to split a digit. For example. to express the address 9D7FH or 1165770 In low-high format you get 7F9DH or 772360. As you can see. In hexadecimal notation the digits are simply transposed. while no such simple relationship eXists for octal notation. 

**3-172**

---

<!-- page:216 -->
|OPERATOR|FUNCTION|PRIORITY|
|---|---|---|
|+|UNARY PLUS|1|
|-|UNARY MINUS|1|
|.NOT. or \|LOGICAL NOT|1|
|.RES.|RESULT|1|
|**..**|EXPONENTIATION|2|
|.|MULTIPLICATION|3|
|/|DIVISION|3|
|.MOD.|MODULO|3|
|.SHR.|LOGICAL SHIFT RIGHT|3|
|.SHL.|LOGICAL SHIFT LEFT|3|
|+|ADDITION|4|
|-|SUBTRACTION|4|
|.AND. or &
|LOGICAL AND|5|
|.OR. or I|LOGICAL OR|6|
|.XOR.|LOGICAL XOR|6|
|.EO. or =|EQUALS|7|
|.GT. or >|GREATER THAN|7|
|.LT. or <|LESS THAN|7|
|.UGT.|UNSIGNED GREATER THAN|7|
|.ULT.|UNSIGNED LESS THAN|7|

In address expressions with more than one operator. the order of evaluation IS defined by the priorities given in the list above. Operators having the same priorities are evaluated from left to right. Expressions In parentheses are evaluated first. Remember that enclosing an expression entirely In parentheses Indicates a memory address. 

###### Note the following:
- 1) The Result operator (.RES.) causes overflow to be suppressed; I.e.. a change in sign caused by overflow into the sign bit does not result In an assembler error. 

- 2) The shifts have the form: 

.SHR. op 1.0p2 .SHL. op 1. op2 

where op1 IS the number to be shifted and op2 IS the number of shifts. The shifts are logical. I.e.. zeros are shifted Into the high-order or low-order bits. respectively. 

- 3) The comparison operators produce a result of either logical True (all ones) or logical False (zero). 

- 4) The operators .GT. and .LT. assume signed twos complement numbers. whereas .UGT. and .ULT. assume unsigned operands. This means that. for .GT. and .LT.. positive twos complement numbers are larger than negative twos complement numbers. while the opposite IS the case for .UGT. and .ULT. 

3-173

---

<!-- page:217 -->
###### CONDITIONAL ASSEMBLY
**The ZSO assembler has a simple conditional assembly capability based on the pseudo-operations COND and ENDC.** COND IS followed by an expression. for example: COND BASE - 1000H or COND BASE - OPER1 

**COND AND ENDC PSEUDOOPERATIONS** 

If the expression is not zero. the assembler Includes all of the instructions up to the ENDC pseudo-operation In the program: if the expression IS zero. the assembler Ignores all instructions between COND and ENDC. 

We will not use conditional assemblies or refer to this capability again: It IS sometimes handy for adding or eliminating debugging instructions. or configuflng unique versions of a common program. 

###### MACROS
**The standard ZSO assembler has a macro capability that assigns names to instruction sequences.** Use the pseudo-operation MACRO to begin the definition and ENDM to end It. The macro may have parameters and may Include any assembly language Instructl0!1s except the definitions of other macros. 

**MACRO AND ENDM PSEUDO· OPERATIONS** 

The macro capability IS often a convenient programming shorthand. but we will not use It. 

Note that instruction sequences defined by macros are generally qUite short they should not exceed ten or fifteen instructions. longer sequences Should be made Into subroutines to conserve memory space. 

Every MACRO pseudo-operation must have a label: the label is the name with which you Identify the macro. For a diSCUSSion of thiS sublect. see Chapter 2. 

3-174

---

<!-- page:218 -->
###### Chapter 4 SIMPLE PROGRAMS
**The only way to learn assembly language programming is to write assembly language programs. That is whilt we will do for the next six chapters. which contain examples of typical microprocessor tasks. Problems at the end of each chapter contain variations on the examples given in the text of the chapter. You should try to run the examples on a ZSO-based microcomputer system to ensure that you understand the material covered in the chapter.** 

In thiS chapter we begin with some very simple programs. 

###### GENERAL FORMAT OF EXAMPLES
**Each program example contains the following parts:** 

- 1) A title that describes the general problem. 

- 2) A statement of purpose which describes the specific task that the program performs. plus the memory locations that it uses. 

- 3) A sample problem showing input data and results. 

- 4) A flowchart if the program logic IS complex. 

- 5) The source program or assembly language listing of the program. 

- 6) The object program or hexadecimal machine lang.uage listing of the program. 

- 7) Explanatory notes that discuss the instructions and methods used in the program. 

**The problems at the end of the chapter are similar to the examples; problems should be programmed on a ZSO-based microcomputer system using the examples as guidelines.** 

The source programs in the examples have been constructed as follows: 

- **...----....,** 

- 1) Standard Zilog Z80 assembler notation IS used. as sum- **GUIDELINES** marized In Chapter 3. **FOR EXAMPLES** 

- 2) The forms In which data and addresses appear are selected for clarity rather than for consistency. We use hexadecimal numbers for memory addresses. instruction codes. and 8CD data: decimal for numeric constants: binary for logical masks: and ASCII for characters. 

- 3) Frequently used instructions and programming techniques are emphasized. 

- 4) Examples illustrate tasks that microprocessors perform In communications. instrumentation. computer. business equipment. industrial. and military applications. 

- 5) Detailed comments are included. 

- 6) Simple and clear structures are emphaSized. but programs are as effiCient as possible within thiS gUideline. The notes often describe more efficient procedures. 

- 7) Programs use consistent memory allocations. Each program starts in memory location 0000 (the RESET location) and ends With the HALT instruction. If your 

**4-1**

---

<!-- page:219 -->
microcomputer has no monitor and no Interrupts. you may prefer to end programs with an endless loop instruction. e.g.: 

HERE: JR HERE 

The hexadecimal version IS 18 followed by FE. You may replace the HALT or JR HERE instruction with a RESTART or JP instruction that transfers control back to the monitor in some Z80-based microcomputers. 

Consult the user's manual for your microcomputer to determine the required memory allocations and terminating instruction for your particular system. 

###### GUIDELINES FOR PROBLEMS
**When tackling the problems at the end of each chapter. try to work within the following guidelines:** 

**PROGRAMMING GUIDELINES** 

- 1) Comment each program so that others can understand it. The comments can be bnef and ungrammatical: thev should explain the purpose of a section or instruction in the program. Comments should not describe the operation of Instructions: that description is available In manuals. You do not have to comment each statement or explain the obvious. You may follow the format of the examples but provide less detail. 

- 2) Emphasize clarity. simplicity. and good structure in programs. While programs should be reasonably efficient do not worry about saving a single byte of program memory or a few microseconds. 

- 3) Make programs reasonably general. Do not confuse parameters (such as the number of elements in an array) with fixed constants (such as 7T or ASCII C). 

- 4) Never assume fixed initial values for parameters. i.e.. use an instruction to load an Initial value into a parameter. 

- 5) Use assembler notation as shown In the examples and defined in Chapter 3. 

- 6) Use hexadecimal notation for addresses. Use the clearest possible form for data. 

- 7) If your microcomputer allows it start all programs In memory location 0000 and use memory locations starting with 004016 for data and temporary storage. Otherwise. establish equivalent addresses for your microcomputer and use them consistently. Again. consult the user's manual. 

- 8) Use meaningful names for labels and vanables. e.g .. SUM or CHECK rather than X. Y. or Z. 

- 9) Execute each program on your microcomputer. There is no other way of ensuring that your program is correct. We have provided sample data with each problem. Be sure that the program works for special cases. 

**We now summarize some useful information that you should keep in mind when writing programs.** 

**USING THE ACCUMULATOR** 

Almost all processing instructions (e.g.. ADD. SUBTRACT. **USING THE** AND, OR) use the Accumulator. In most cases you will load **ACCUMULATOR** data Into the Accumulator With LD. using either LD A, (addrl to load data from any memory location or using LD A.(HU to load data from the address specified in Registers Hand L. Remember that the parentheses indicate a memory address rather than data. 

The preferred method of accessing memory is using implied addreSSing via Registers Hand L. that IS. uSing (HL). This code causes the Z80 to perform a memory access uSing the address stored in Registers Hand L. You can use LD HL. data16 to load a fixed num- 

**USING REGISTER PAIR HL** 

**4-2**

---

<!-- page:220 -->
ber Into Registers Hand L or LD HL,(addrl to load the contents of two successive memory locations Into Hand L. You can use INC HL or DEC HL to increment or decrement (by 1) the address in Registers Hand L. 

The 8-bit anthmetic and logical operations all use the data In the Accumulator as one of their operands and place their result into the Accumulator. 

Some of the 8-bit anthmetlc and logical operations have special **SPECIAL** uses, for example: **INSTRUCTIONS** 

SUB A (or XOR A) clears the Accumulator. 

ADD A,A shifts the Accumulator left one bit logically. This instruction also multiplies the contents of the Accumulator by 2. AND A (or OR A) clears the Carry flag while preserving the contents of the Accumulator. 

A logical AND can mask off parts of a word. The required mask has T bits In the pOSItions that you want to reserve and '0' bits In the positions that you want to clear. 

###### PROGRAM EXAMPLES
###### Ones Complement
**Purpose:** Logically complement the contents of memory location 0040 and place thA result into memory location 0041. 

###### Sample Problem:
(0040) 6A Result: (0041) 95 **Program:** LD A,(40H) :GET DATA CPL ;COMPLEMENT LD (41Hl.A :STORE RESULT HALT 

###### Source Program:
###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic!|
|---|---|---|---|
|0000|3A|LD|A,(40H)|
|0001|40|||
|0002|00|||
|0003|2F|CPL||
|0004|32|LD|(41Hl.A|
|0005|41|||
|0006|00|||
|0007|76|HALT||

The LD A, (addr) and LD (addrl,A instructions contain addresses to determine the source or destination of the data. The addresses are 16 bits long, with the eight least Significant bits In the word Immediately following the instruction code and the eight most significant bits in the next word (this order IS contrary to normal computer practice). CPL IS a one-word instruction that Inverts each bit of the Accumulator. It replaces each '0' with a T and each T with a '0', Just like a set of Inverter gates. 

HALT IS used to end all the examples. 

Note that we could also place an address into Registers Hand L and then use that address throughout the program. This is shown in the following program. 

**4-3**

---

<!-- page:221 -->
###### Source Program:
LD HL,40H POINT TO OPERAND LD A,(HL) GET DATA CPL COMPLEMENT INC HL POINT TO DESTINATION LD (HL),A ;STORE RESULT HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|21|LD|HLAOH|
|0001|40|||
|0002|00|||
|0003|7E|LD|A,(HL)|
|0004|2F|CPL||
|0005|23|INC|HL|
|0006|77|LD|(HL),A|
|0007|76|HALT||

Which version do YOU think is better? 

The two versions require the same number of bytes of memory even though the second version is two instructions longer, This is because the second version uses fewer explicit addresses, 

###### 8-Bit Addition
**Purpose:** Add the contents of memory locations 0040 and 0041, and place the result Into memory location 0042. 

###### Sample Problem:
(0040) 38 (0041) 2B Result: (0042) 63 

###### Source Program:
LD A,(40H) :GET FIRST OPERAND LD B,A ;SAVE FIRST OPERAND LD A,(41H) :GET SECOND OPERAND ADD A,B ;ADD OPERANDS LD (42Hl.A ;STORE SUM HALT 

**4-4**

---

<!-- page:222 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|3A|LD|A (40H)|
|0001|40|||
|0002|00|||
|0003|47|LD|B.A|
|0004|3A|LD|A.(41H)|
|0005|41|||
|0006|40|||
|0007|80|ADD|AB|
|0008|32|LD|(42Hl.A|
|0009|42|||
|OOOA|00|||
|OOOB|76|HALT||

Here again. we could alternatively use Registers Hand L as the source for all addresses. 

###### Source Program:
LD HLAOH LD A(HU ;GET FIRST OPERAND INC HL ADD A.(HU ;ADD SECOND OPERAND INC HL LD (HU.A ;STORE RESULT HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HL,40H|
|0001|40|||
|0002|00|||
|0003|7E|LD|A.(HU|
|0004|23|INC|HL|
|0005|86|ADD|A.(HU|
|0006|23|INC|HL|
|0007|77|LD|(HU.A|
|0008|76|HALT||

In thiS case. the program using Registers Hand L IS Shorter than the one using direct addressing. Why? 

LD HL,40H loads the contents of the following two words of program memory Into Register Pair HL. The first word goes into Register L. the second Into Register H. 

The code (HU means that data IS obtained from or sent to the memory location addressed by Registers Hand L. Thus. LD A.(HU loads the Accumulator with the contents of the addressed memory location; LD (HU.A loads the addressed memory location with the contents of the Accumulator. ADD A(HU adds the contents of the location addressed by HL to the contents of the Accumulator. Remember that Hand L contain a 16-blt address. but the memory location with that address contains eight bits of data. Note the difference between ADD A.(HU and ADD A.H or ADD A.L. 

INC HL performs a 16-bit Increment in one instruction cycle. The CPU doesn't use the 8-bit arithmetic Unit for the Increment; It uses the incrementer that It normally uses to increment the 16-bit Program Counter. 

**4-5**

---

<!-- page:223 -->
LDA.(HU and LD (HU,A are preferable to LD A.(addr) and LD (addr).A whenever you use the same memory location repeatedly or use adjacent locations. because LD A(HU and LD (HU.A require less program memory and time. Note. however. that you must load Registers Hand L before you can use (HL). 

###### Shift Left One Bit 

Purpose: Shift the contents of memory location 0040 left one bit and place the result into memory locatiOn 0041. Clear the empty bit position. This type of shift IS known as a logical shift. In a logical shift. a value of zero is always shifted in. 

###### Sample Problem: 

(0040) 6F Result: (0041) DE 

###### Source Program: 

LD A.(40H) :GET DATA ADD A.A :SHIFT LEFT LD (41H).A :STORE RESULT HALT 

###### Object Program: 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|3A|LD|A.(40H)|
|0001|40|||
|0002|00|||
|0003|87|ADD|A.A|
|0004|32|LD|(41H).A|
|0005|41|||
|0006|00|||
|0007|76|HALT||

ADD A.A Simply adds the contents of the Accumulator to itself. The result. of course. is twice the onginal data. which is the same result that a logical left shift would produce. The least Significant bit of the result IS zero. since 0+0 = 1+1 = 0: 1+1 also produces a Carry to the next bit. 

Alternatively. we could replace ADD A.A with SLA A. certainly the more obvious choice. However. SLA A requires two words of program memory and eight clock cycles. while ADD A.A requires one word of program memory and four clock cycles. The difference IS caused by the fact that SLA A is one of the extra instructions added to the original 8080A set (re;"ember the companson presented earlier). 

###### Mask Off Most Significant Four Bits 

Purpose: Place the least Significant four bits of memory location 0040 into the least Significant four bits of memory location 0041. Clear the most significant four bits of memory location 0041. 

###### Sample Problem: 

(0040) 3D Resu It: (0041) OD 

4-6

---

<!-- page:224 -->
###### Source Program:
LD A.(40H) :GET DATA AND 00001111B :MASK 4 LSB'S LD (41H).A :STORE RESULT HALT 

Note: B means binary In standard Z80 assembler notation. 

**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|3A|LD|A.(40H)|
|0001|40|||
|0002|00|||
|0003|E6|AND|00001111B|
|0004|OF|||
|0005|32|LD|(41H),A|
|0006|41|||
|0007|00|||
|0008|76|HALT||

The mask (00001111) IS written In binary to make ItS function clearer to the reader. Binary notation for masks is generally much clearer than hexadeCimal notation. although the resu Its are the same. Hexadecimal notation shou Id be used for masks longer than four bits. The comments should explain the masking operation. 

When the argument In the address field IS a number. AND logically ANDs the contents of the Accumulator with the contents of the word of program memory immediately following the instruction. AND may be used to clear bits that are not in use. The four least significant bits could be an Input from a switch or an output to a numeric display. 

###### Clear a Memory Location
**Purpose:** Clear memory location 0040. 

###### Source Program:
SUB A LD (40H),A :CLEAR LOCATION 40 HALT 

###### Object Program:
|Memory Address|Memory Contents|Instruc|tion|
|---|---|---|---|
|(Hex)|(Hex)|(Mnem|onic)|
|0000|97|SUB|A|
|0001|32|LD|(40H).A|
|0002|40|||
|0003|00|||
|0004|76|HALT||

SUB A subtracts the number in the Accumulator from Itself. The result IS to clear the Accumulator. SUB A. XOR A. or LD A.O can all clear the Accumulator. LD A.O takes more time and memory but doesn't affect the status flags. 

###### Word Disassembly
**Purpose:** Divide the contents of memory location 0040 into two 4-blt sections and store them In memory locations 0041 and 0042. Place the four most significant bits of memory location 0040 into the four least Significant bit positions 

**4-7**

---

<!-- page:225 -->
of memory location 0041, place the four least significant bits of memory location 0040 into the fou r least significant bit positions of memory location 0042. Clear the four most significant bit positions of memory locations 0041 and 0042. 

###### Sample Problem:
(0040) 3F Result: (0041) 03 (0042) OF **Program:** LD HLAOH LD A.(HU :GET DATA LD B,A RRA ;SHIFT DATA RIGHT 4 TIMES RRA RRA RRA AND 00001111B :MASK OFF MSB'S INC HL LD (HLl,A ;STORE MSB'S LD A,B :RESTORE ORIGINAL DATA AND 00001111B ;MASK OFF LSB'S INC HL LD (HL),A :STORE LSB'S HALT 

###### Source Program:
###### Object Program:
|Memory Address
(Hex)|Memorv Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|21|LD|HLAOH|
|0001|40|||
|0002|00|||
|0003|7E|LD|A.(HL)|
|0004|47|LD|B,A|
|0005|1F|RRA||
|0006|1F|RRA||
|0007|lF|RRA||
|OOOB|1F|RRA||
|0009|E6|AND|00001111B|
|OOOA|OF|||
|OOOB|23|INC|HL|
|OOOC|77
|LD|(HLl,A|
|0000|78|LD|A,B|
|OOOE|E6|AND|00001111B|
|OOOF|OF|||
|0010|23|INC|HL|
|0011|77|LD|(HLl,A|
|0012|76|HALT||

Instructions usmg the address in Registers Hand L occupy only one word of program memory. However, HL must be loaded before the address can be used. Thus, implied memory addressing saves time and memory, as compared to direct memory addressing, only when the program repeatedly uses the same address or consecutive addresses. 

**4-8**

---

<!-- page:226 -->
RRC shifts the Accumulator right one bit circular. with the least significant bit going to the most significant bit positiOn and to the Carry. Shifting the Accumulator right four times requires four RRCs. We could use SRL A to provide a logical shift directly (no final AND would then be necessary). However. SRL A requires tWice as much time and memory as RRC. Try substituting SRL A for RRC and see the difference. Another alternative would be to use the RLD instruction to replace both the mask and the store. However. this solution IS not optimal In terms of either storage or execution speed due to the constraint that the high-order nibble of each result must equal zero. 

Many _Z80_ instructions affect a pair of 8-bit registers. The pairs are HL (H and L). DE (0 and El. and 8C (8 and Cl. Registers B. D. and H are the most significant eight bits of the pairs; Registers C. E. and L are the least significant eight bits. The common instructions that use pairs of registers are LD rp (Load Register Pair). INC rp (Increment Register Pair). DEC rp (Decrement Register Pair). and .ADD HL.rp (Add Register Pair to Hand L). 

###### Find Larger of Two Numbers
**Purpose:** Place the larger of the contents of memory locations 0040 and 0041 Into memorv location 0042. Assume that the contents of memorv locations 0040 and 0041 are unsigned binary numbers. 

###### Sample Problems:
|a||(0040)
(0041)|3F
2B|
|---|---|---|---|
||Result:|(0042)|3F|
|b||(0040)
(0041)|75
A8|
|**Source **|Result:
 **Program:**|(0042)|A8|
||LD|HL.40H||
||LD|A.(HL)|:GET FIRST OPERAND|
||INC|HL
||
||CP
JR|(HL)
C.DONE|:IS SECOND OPERAND LARGER?|
||LD|A.(HL)|;YES. GET SECOND OPERAND INSTEAD|
|DONE.|INC|HL||
||LD
HALT|(HL).A|;STORE LARGER OPERAND|

###### Object Program:
|Memory Address
(Hex)|Memorv Contents
(Hex)|Instru
(Mnem|ction
onlc)|
|---|---|---|---|
|0000|21|LD|HLAOH|
|0001|40|||
|0002|00|||
|0003|7E|LD|A(HL)|
|0004|23|INC|HL|
|0005|BE|CP|(HL)|
|0006|30|JR|NC.DONE|
|0007|01|||
|0008|7E|LD|A(HL)|
|0009|23
DONE:|INC|HL|
|OOOA|77|LD|(HL).A|
|OOOB|76|HALT||

**4-9**

---

<!-- page:227 -->
CP (HL) sets the flags as if the contents of the memory location addressed by Hand L had been subtracted from the contents of the Accumulator. However, the contents of the Accumulator are left unchanged for later comparisons or other processing. 

If A is the contents of-the Accumulator and X is the second operand for a CP instruction, then the flags are set as follows: 

- 1) Zero = 1 if A = X Zero = 0 if A _f:._ X 

- 2) Carry = 1 if A < X Carry = 0 if A 2;; X 

(A, X are unsigned binary numbers) 

CP sets the Carry to 1 if a borrow would be necessary to actually perform the subtraction. I.e.. if the number being subtracted from the contents of the Accumulator is greater than those contents. Thus, the sequence CPo JR NC.DONE causes a Jump to DONE if the contents of the Accumulator are greater than or equal to the other number. 

JR NC,DONE causes a jump to memory location DONE if the Carry flag = O. Otherwise (if Carry = 1). the computer continues with the next sequential memory location after the JR instruction. 

DONE is a label. a name which you assign to a location In memory so that it IS easier to remember. Note that labels are followed by a colon on the line where they are defined. 

The label makes the destination of the branch clearer. particularly when relative addressing IS being used. The assembler calculates the required offset (caution: some zao assemblers will not do thiS). Using a label is preferable to Just specifying the offset (j.e.. JR NC.$+3) since the zao's instructions vary in length. You could therefore easily make an error In determining an offset. 

If the branch conditions are not satisfied, the processor simply proceeds to the next sequential location In program memory (i.e.. it executes the instruction LD A,(HL}l. 

The zao assemblers allow SIX characters in labels - the first must be a letter. while the others may be letters or numbers (some special characters are allowed but we will not use them). 

The JR instruction uses relative addressing in which the second word of the Instruction IS an 8-blt twos complement number that the CPU adds to the address of the next instruction to find the target address. In the example, the relative offset is 0009 (target address) minus 0008 (address Immediately follOWing the branch) or 01. 

We should note that some Z80 assemblers will not calculate the offset In the form shown. These assemblers require an offset in the address field, rather than the label of the target instruction. If you have such an assembler. use the form JR NC,DONE-$. Remember that $ means "the address of the current instruction" 

The Z80 has two sets of Jump Instructions, JP (Jump) and JR (Jump RelatiVe). The JP Instructions require a complete memory address; they occupy three bytes of memory and execute In ten clock cycles. The JR instructions require only a one-word offset: they occupy two bytes of memory and execute in 12 cycles if a jUmp is actually performed and in 7 if not. So the JR instructions use less memory than JP instructions but may require a little extra time if a jump IS performed hhe extra time IS used to execute the required 16-blt addition of program counter and offset). 

**4-10**

---

<!-- page:228 -->
###### 16-Bit Addition
**Purpose:** Add the 16-bit number in memory locations 0040 and 0041 to the 16-bit number in memory locations 0042 and 0043. The most significant eight bits are in memory locations 0041 and 0043. Store the result in memory locations 0044 and 0045. with the most significant bits in 0045. 

###### Sample Problem:
(0040) 2A (0041) 67 (0042) F8 (0043) 14 Result: 672A + 14F8 = 7C22 (0044) 22 (0045) = 7C 

###### Source Program:
LD HL.(40H) :GET FIRST 16-81T NUM8ER LD DE.(42H) :GET SECOND 16-BIT NUMBER ADD HL.DE .16-BIT ADDITION LD (44H),HL :STORE 16-BIT RESULT HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|2A|LD|HL.(40H)|
|0001|40|||
|0002|00|||
|0003|ED|LD|DE.(42H)|
|0004|58|||
|0005|42|||
|0006|00|||
|0007|19|ADD|HL.DE|
|0008|22|LD|(44H).HL|
|0009|44|||
|OOOA|00|||
|OOOB|76|HALT||

LD HL,(addr) loads Registers Hand L from two memory locations. the one specified in the instruction and the next consecutive one. The contents of the first addressed location go to Register L. The contents of the next location go to Register H. Thus. LD HL,(40H) means L = (40), H = (41), The actual transfer proceeds one byte at a time and takes 16 clock cycles. The advantage of the 16-bit Load Instruction over two 8-bit Load Instructions is that the CPU has to fetch only one instruction from memory. 

Note the difference betweell LD HL,(addr). which loads the contents of the two RAM locatIOns at addr and addr+1 into Hand L. and LD HL.data16. which loads the contents of the next two bytes pOinted to by the instruction counter into Hand L. Since these two bytes immediately follow the op-code. loads of thiS type are referred to as load immediate instructions. 

LD DE.(addr) is similar to LD HL,(addr) except that it takes one extra word of memory and four more clock cycles. This is one of the Instructions that is present in the Z80 set but not in the _8080/8085_ sets. An alternative approach is: 

EX DE.HL :SAVE FIRST 16-BIT NUMBER IN DE LD HL,(42H) :GET SECOND 16-BIT NUMBER 4-11

---

<!-- page:229 -->
EX DE.HL exchanges the contents of Registers D and E with Hand L. No numbers are changed or destroyed. The advantage of EX DE.HL will become obvIous if you try to replace it with a series of LD instructions. 

ADD HL.DE adds the 16-blt number In Registers D and E to the 16-bit number in Registers Hand L. The result IS placed into Registers Hand L. ADD HL.DE actually adds one byte at a time. It executes in 11 clock cycles. 

LD (addrl.HL stores the contents of Registers Hand L Into two memory locatIOns. the one specified In the instruction and the next consecutive one. The contents of L go Into the specified location and the contents of H go Into the next location. Thus. LD (44Hl.HL means (44) = L. (45) = H.As with LD HL.(addrl. the actual transfer proceeds one byte at a time and requires 16 clock cycles. 

Although the zao IS an a-bit processor. It has instructions that handle 16-bit numbers. These instructions are Intended pnmarily for handling addresses. but you can also use them for 16-blt data. The most common ones and their uses are: 

- 1) ADD HL,rp -16-Bit Add 

Used to access tables and to add 16-blt data units 

- 2) DEC rp - 16-8it Decrement 

   - Used to subtract one from the contents of a register pair 

- 3) INC rp - 16-8it Increment 

Used to add one to the contents of a register pair 

- 4) LD rp,data16 -16-8it Load Immediate 

   - Used to Initialize a register pair with a fixed value, e.g .. the starting address of an array or table 

- 5) LD HL.(addrl- 16-8it Load HL Direct 

   - Used to place vanable addresses Into the main address register (H and L) 

- 6) LD (addrl.HL - 16-8it Store HL Direct 

   - Used to store addresses to memory from the main address register (H and L). 

###### Table of Squares
**Purpose:** Calculate the square of the contents of memory location 0040 from a table and place it Into memory location 0041. Assume that memory location 0040 contains a number between 0 and 7 inclusive (0 ~ (0041) ~ 7). 

The table occupies memory locations 0050 to 0057 

|Memory Address||Entry||
|---|---|---|---|
|(Hex)|(Hex)|(D|ecimall|
|0050|00|0|(0<sup>2</sup>)|
|0051|01|1|(12)|
|0052|04|4|(22)
|
|0053|09|9|(3<sup>2</sup>)
|
|0054|10|16|(4<sup>2</sup>)|
|0055|19|25|(52)
|
|0056|24|36|(6<sup>2</sup>)
|
|0057|31|49|(7<sup>2</sup>)|

###### Sample Problems:
a. (0041) 03 Result: (0042) 09 b. (0041) 06 Result: (0042) 24 

**4-12**

---

<!-- page:230 -->
###### Source Program:
LD A.(40H) :GET DATA LD L.A ;MAKE DATA INTO 16-BIT INDEX LD H.O LD DE,SOTAB ;GET STARTING ADDRESS OF TABLE ADD HL.DE ;INDEX TABLE WITH DATA LD A,(HL) ;GET SQUARE OF DATA LD (41H).A HALT ORG 50H ;SQUARE TABLE SQTAB: DEFB o DEFB 1 DEFB 4 DEFB 9 DEFB 16 DEFB 25 DEFB 36 DEFB 49 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|3A|LD|A.(40H)|
|0001|40|||
|0002|00|||
|0003|6F|LD|L.A|
|0004|26|LD|H.O|
|0005|00|||
|0006|11|LD|DE.SOTAB|
|0007|50|||
|0008|00|||
|0009|19|ADD|HL.DE|
|OOOA|7E|LD|A.(HL)|
|OOOB|32|LD|(41H).A|
|oooe|41|||
|0000|00|||
|OOOE|76|||
|0050|00
SQTAB:|DEFB|0|
|0051|01|DEFB|1|
|0052|04|DEFB|4|
|0053|09|DEFB|9|
|0054|10|DEFB|16|
|0055|19|DEFB|25|
|0056|24|DEFB|36|
|0057|31|DEFB|49|

Note that you must also enter the table of squares into memory (the assembler pseudooperation DEFB will handle this!' The table of squares is constant data, not parameters that may change; that is why you can initialize the table using the DEFB pseudo-operation, rather than by executing instructions to load values into the table. Remember that the table is part of the program memory (ROM in most systems). 

LD LA moves the data in the Accumulator to Register L. The data IS the eight least significant bits of the index. You cannot always assume that the data presented to your 

**4-13**

---

<!-- page:231 -->
program is in the proper range. It is always a good practice to range check all critical _values._ Range checking consists of testing a _value_ to ensure that It is within the proper lower and upper limits. Any byte can _have_ a _value_ in the range 0 to 255. If the _value_ stored in the byte at location 0040H is greater than _seven,_ the program will reference an undefined byte beyond the end of the square table, causing the program to generate erroneous results Range checking will _prevent_ this error from occurring. 

LO H,O clears Register H so that it does not interfere with the 16-bit addition of starting address and index. _Never_ assume that a register contains zero at the start of a program. 

LO OE.SQTAB loads the starting address of the table Into Registers 0 and E. We use 0 and E for the starting address since the ADD HL Instruction does not change 0 and E. Thus, the starting address of the table will still be in 0 and E after the addition, in the _event_ that we want another element from the table. 

ADD HL,OE adds the starting address and the Index: the result in Hand L is thus the address of the correct entry. LO A.(HL) then _moves_ that entry to the Accumulator. 

Arithmetic that a microprocessor cannot do directly in a few instructions is often best performed with lookup tables. Lookup tables Simply contain all the possible answers to the problem: they are organized so that the answer to a particu lar problem can be found easily, The arithmetic problem now becomes an accessing problem - how do we get the correct answer from the table? We must know two things: the position of the answer in the table (called the index) and the base. or starting, address of the table. The address of the answer is then the base address plus the index, 

The base address. of course. is a fixed number for a particular table, How can we determine the index? In simple cases. where a single piece of data is _involved._ we can organize the table so that the data is the Index. In the table of squares, the Oth entry in the table contains zero squared. the first entry one squared, etc. In more complex cases, where the spread of input _values_ is _very_ large or there are _several_ data items _involved_ (e.g.. roots of a quadratic or number of permutations), we must use more. complicated methods to determine indexes. 

The basic tradeoff in using a table is time _vs._ memory. Tables are faster. since no computations are required. and simpler. since no mathematical methods must be _devised_ and tested. _However,_ tables can occupy a large amount of memory if the range of the input data is large, We can often reduce the size of a table by limiting the accuracy of the results, scaling the input data. or organizing the table _cleverly._ Tables are often used to compute transcendental and trigonometric functions. linearize inputs. _convert_ codes, and perform other mathematical tasks. 

###### 16-Bit Ones Complement
**Purpose:** Place the ones complement of the 16-bit number in memory locations 0040 and 0041 into memory locations 0042 and 0043, The most significant bytes are in locations 0041 and 0043. 

###### Sample Problem:
||(0040)|67|
|---|---|---|
||(0041)|E2|
|Result:|(0042)|98|
||(0043)|10|

The ones complement _inverts_ each bit of the original number: the sum of the original number and its ones complement will always be all 1 bits. 

4-14

---

<!-- page:232 -->
###### Source Program:
LD HL,{40Hl :GET DATA LD A.L :COMPLEMENT 8 LSS'S CPL LD LA LD A.H :COMPLEMENT 8 MSS'S CPL LD H.A LD (40H).HL :STORE ONES COMPLEMENT HALT 

**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|2A|LD|HL,{40H)|
|0001|40|||
|0002|00|||
|0003|7D|LD|A.L|
|0004|2F|CPL||
|0005|6F|LD|LA|
|0006|7C|LD|A.H|
|0007|2F|CPL||
|0008|67|LD|H.A|
|0009|22|LD|(42H).HL|
|OOOA|42|||
|OOOS|00|||
|OOOC|76|HALT||

Despite the Z80's 16-bit instructions. you must use 8-bit instructions to perform most arithmetic and logical operations. The 16-bit instructions can. however. be used to load and store data and occasionally to do a few 16-bit arithmetic operations. such as addition. subtraction. incrementing. and decrementing. You will soon learn that the 16-bit instructions are far from a complete set and you may often run into awkward problems if using them to manrpulate 16-blt data. 

###### PROBLEMS
###### 1) Twos Complement
**Purpose:** Place the twos complement of the contents of memory location 0040 into memory location 0041. The twos complement is the ones complement plus one. 

###### Sample Problem:
(0040) = 3E Result: (0041) = C2 

The sum of the original number and its twos complement is zero (try the sample case). **2) 8-Bit Subtraction** 

**Purpose:** Subtract the contents of memory location 0041 from the contents of memory location 0040. Place the result into memory location 0042. 

###### Sample Problem:
(0040) 77 (0041) 39 Result: (0042) 3E 

**4-15**

---

<!-- page:233 -->
~--~ .. _--- 

###### 3) Shift Left Two Bits
**Purpose:** Shift the contents of memory location 0040 left two bits and place the result into memory location 0041. Clear the two least significant bit positions. 

###### Sample Problem:
(0040) = 50 

Result: (0041) = 74 

###### 4) Mask Off least Significant Four Bits
**Purpose:** Place the four most significant bits of the contents of memory location 0040 into memory location 0041. Clear the four least significant bits of memory location 0041. 

**Sample Problem:** 

(0040) C4 

Resu It: (0041) CO 

###### 5) Set a Memory location to All Ones
**Purpose:** Memory location 0040 IS set to all ones (FF hex). 

###### 6) Word Assembly
**Purpose:** Combine the four least significant bits of memory locations 0040 and 0041 Into a word and store them in memory location 0042. Place the four least significant bits of memory location 0040 Into the four most significant bit POSItions of memory location 0042; place the four least Significant bits of memory location 0041 Into the four least Significant bit positions of memory location 0042. 

###### Sample Problem:
(0040) 6A (0041) 83 Result: (0042) A3 

###### 7) Find Smaller of Two Numbers
**Purpose:** Place the smaller of the contents of memory locations 0040 and 0041 Into memory location 0042. Assume that 0040 and 0041 contain unsigned binary numbers. 

###### Sample Problems:
a. (0040) 3F (0041) 2B Result: (0042) 28 b. (0040) 75 (0041) A8 Result: (0042) 75 

###### 8) 24-Bit Addition
Purpose: Add the 24-blt number in memory locations 0040.0041. and 0042 to the 24bit number in memory locations 0043. 0044. and 0045. The most significant eight bits are in memory locations 0042 and 0045: the least significant eight bits are in memory locations 0040 and 0043. Store the result In memory locations 0046. 0047. and 0048 with the most significant bits in 0048 and the least significant bits in 0046. 

**4-16**

---

<!-- page:234 -->
###### Sample Problem:
(0040) 2A (0041) 67 (0042) 35 (0043) F8 (0044) A4 (0045) 51 Result: (0046) 22 (0047) OC (0048) 87 that is, 35672A +51A4F8 870C22 

###### 9) Sum of Squares
**Purpose:** Calculate the squares of the contents of memory locations 0040 and 0041 and add them together, Place the result Into memory location 0042. Assume that memory locations 0040 and 0041 both contain numbers between 0 and 7 inclusive (0 ~ (0040) ~ 7 and 0 ~ (0041) ~ 7), Use the table of squares from the example entitled Table of Squares. 

###### Sample Problem:
(0040) 03 (0041) 06 Result: (0042) 2D that IS, 3<sup>2</sup> +6<sup>2</sup> = 9 + 36 =45 2D (hex) 

###### 10) 16-Bit Twos Complement
**Purpose:** Place the twos complement of the 16-blt number In memory locations 0040 and 0041 (most Significant bits in 0041) Into memory locations 0042 and 0043 (most significant bits In 0043). 

###### Sample Problems:
a. (0040) 00 (0041) 58 Result: (0042) 00 (0043) A8 b. (0040) 72 (0041) 00 Result: (0042) 8E (0043) FF 

4-17

---

<!-- page:235 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:236 -->
###### Chapter 5 SIMPLE PROGRAM LOOPS
The program loop IS the basIc structure that forces the CPU to repeat a sequence of instructions. Loops _have_ four sections: 

- 1) The initialization section. which establishes the starting values of counters. address registers (pointers), and other variables. 

- 2) The processing section. where the actual data manipulation occurs. This is the section that does the work. 

- 3) The loop control section. which updates counters and pointers for the next Iteration. 

- 4) The concluding section. which analyzes and stores the results. 

Note that the computer performs Sections 1 and 4 once. while it may perform Sections 2 and 3 many times. Thus. the execution time of the loop will mainly depend on the execution time of Sections 2 and 3. You will want Sections 2 and 3 to execute as quickly as possible; do not worry about the execution time of Sections 1 and 4. A typical program loop can be flowcharted as shown in Figure 5-1. or the positions of the processing and loop control sections may be _reversed_ as shown in Figure 5-2. The processing section in Figure 5-1 IS always executed at least once. while the processing section In Figure 5-2 may not be executed at all. Figure 5-1 seems more natural. but Figure 5-2 IS often more efficient and avoids the problem of what to do when there IS no data (a bugaboo for computers. and the frequent cause of silly situations like the computer dunning someone for a bill of $0.00). 

The loop structure can be used to process entire blocks of data. To accomplish this. the program must increment an address register (usually register pair HL) after each iteration so that the address register points to the next element in the data block. The next iteration will then perform the same operations on the data in the next memory location. The computer can handle blocks of any length with the same set of instructions. 

Implied addressing through register pairs (particularly HL) is the key to processing a block of data with the zao. since it allows you to vary the actual memory address by changing the contents of registers. Indexed addressing. while longer and slower on the zao than implied addressing, may be handy when processing more than one block of data. Note that In the immediate and direct addressing modes. the addresses that are used are completely determined by the instruction (and thus fixed if the program memory IS read-only). . 

**5-1**

---

<!-- page:237 -->
<!-- Start of picture text -->
Initialization
SectIon
Processing
SectIon
Loop Control
Section
Concluding
Section
<!-- End of picture text -->

Figure 5-1. Flowchart of a Program Loop 

5-2

---

<!-- page:238 -->
<!-- Start of picture text -->
Initialization
Section
Ves
Processing Concluding
Section Section
<!-- End of picture text -->

Figure 5-2. A Program Loop that Allows Zero Iterations 

###### EXAMPLES
###### **Sum** of Data 

**Purpose:** Calculate the sum of a series of numbers. The length of 

the series IS In memory location 0041. and the series begins In memory location 0042. Store the sum in memory location 0040. Assume that the sum IS an 8-bit number so that you can Ignore carnes. 

**8·BIT SUMMATION** 

###### Sample Problem:
(0041) 03 (0042) 28 (0043) 55 (0044) 26 Result: (0040) (0042) + (0043) + (0044) 28+55+26 A3 

There are three entries In the sum, since (0041 )=03. 

**5-3**

---

<!-- page:239 -->
###### Flowchart:
<!-- Start of picture text -->
POint.r = 41
Count = (Point.rl
Sum = 0
POInter :; Pointer + 1
Sum = Sum
+ (Polnt.rl
Count Count - 1
(401 Sum
<!-- End of picture text -->

Note: (Pointed is the contents of the memory location addressed by Pointer. Remember that on the ZSO, Pointer IS a 16-bit address, while (Pointed is an S-blt byte of data. 

###### Source Program:
LD HL.41 H LD B,(HL) :COUNT LENGTH OF SERIES SUB A :SUM = ZERO SUMO: INC HL ADD A,(HL) :SUM = SUM + DATA DEC B JR NZ,SUMD LD (40H).A :STORE SUM HALT 

**5-4**

---

<!-- page:240 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|21|LD|HL.41H|
|0001|41|||
|0002|00|||
|0003|46|LD|B.(HU|
|0004|97|SUB|A|
|0005|23
SUMO:|INC|HL|
|0006|86|ADD|A.(HU|
|0007|05|DEC|B|
|0008|20|JR|NZ.SUMD|
|0009|FB|||
|OOOA|32|LD|(40H),A|
|OOOB|40|||
|OOOC|00|||
|0000|76|HALT||

The initialization section of the program IS the first three instructions which set the sum. counter. and data pointer to their starting values. 

Note that you can use LD to transfer data between memory and any of the primary general purpose registers O.e.. A. B. C. D. E. H. U uSing the address in Registers Hand L. However. the only transfers allowed uSing direct addreSSing are those that move data to or from the Accumulator O.e.. LD A.(addrl and LD (addrl.A - there IS no instruction LD E.(addr). for example), 

The processing section of the program is the single Instruction ADD A.(HU which adds the contents of the memory location being addressed by Registers Hand L to the contents of the Accumulator. and stores the result In the Accumulator. This instruction does the real work of the program. 

The loop control section of the program consists of the instructions INC HL and DEC B. INC HL updates the pOinter so that the next Iteration adds the next number to the sum. DEC B decrements the counter that keeps track of how many iterations are left. 

The Instruction JR NZ causes a branch if the Zero flag is zero. The offset IS a twos complement number. and the count begins from the memory location Immediately followIng the JR instruction. In this case. the reqUired lump is from memory location OOOA to memory location 0005. So the offset IS: 

If the Zero flag IS one. the CPU executes the next instruction In sequence O.e.. LD (40H),A), Since DEC B was the last instruction before JR to affect the Zero flag. JR NZ.SUMD causes a Jump to SUMO if DEC B does not produce a zero result. I.e.. 

(The 2 IS caused by the two-word JR Instruction!' 

**5-5**

---

<!-- page:241 -->
The loop control sequence DEC followed by JR NZ IS so common that the Z80 has a special instruction that both decrements the counter and performs the jump. This instruction IS DJNZ. Decrement and Jump on Not Zero, which decrements Register Band then lumps by the specified relative offset if the remainder IS not zero. So we could change the end of the example to: 

DJNZ SUMO LD (40Hl.A HALT object form: 07 10 DJNZ SUMO 08 FC 09 32 LD (40Hl.A OA 40 OB 00 OC 76 HALT 

Which has the object form: 

This change saves one byte of memory and three clock cycles. Note, however, that you must use Register B as the counter since this is the register that DJNZ decrements. 

Since the offset in Z80 relative lumps IS only one byte long. such lumps can go no further than 127 locations forward or 128 locations backward (actually 129 forward or 126 backward, since the count starts at the end of the 2-word instruction). Longer jumps must use the JP instructions. 

Most computer loops count down rather than up so that the Zero flag can serve as an eXit condition. Remember that the Zero flag IS 1 if the result was zero and 0 if the result was not zero. Try rewriting the program so that it counts up rather than down: which method IS more effiCient? 

The order of instructions is often very Important. DEC B must come right before JR NZ,SUMD, since otherwise the Zero result set by DEC B could be changed by another instruction. INC HL must come before ADD A. (HL) or else the first number added to the sum will be the contents of memory location 0041 Instead of the contents of memory location 0042. 

###### 16-Bit Sum of Data
**Purpose:** Calculate the sum of a series of numbers. The length of the series IS In memory location 0042 and the series itself beginS In memory location 0043. Store the sum in memory locations 0040 and 0041 (eight least significant bits In 0040). 

###### Sample Problem:
(0042) 03 (0043) C8 (0044) FA (0045) 96 Result: C8 + FA + 96 = 0258 (0040) 58 (0041) = 02 

**5-6**

---

<!-- page:242 -->
###### Flowchart:
<!-- Start of picture text -->
POinter = 42
Count := (Pointer!
Suml = 0
Sumu = 0
Pointer "" Pointer + 1
Suml =Suml
+ (PolOterl
Sumu -=:: Sumu + 1
Count Count - 1
No
(40) = Suml
(411 ~ Sumu
<!-- End of picture text -->

**Source Program:** LD HLA2H LD S,(HU :COUNT = LENGTH OF SERIES SUS A :LSS'S OF SUM = 0 LD C,A :MSB'S OF SUM = 0 DSUMD: INC HL ADD A,(HU :SUM = SUM + DATA JR NC,CHCNT INC C :ADD CARRY TO MSS'S OF SUM CHCNT DJNZ DSUMD LD HLAOH LD (HU,A :STORE LSS'S OF SUM INC HL LD (HU,C :STORE MSS'S OF SUM HALT 

**5-7**

---

<!-- page:243 -->
**Object Program:** 

|Memorv Address
(Hex)|Memorv Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HLA2H|
|0001|42|||
|0002|00|||
|0003|46|LD|B.(HL)|
|0004|97|SUB|A|
|0005|4F|LD|C.A|
|0006|23
DSUMD:|INC|HL|
|0007|86|ADD|A.(HL)|
|0008|30|JR|NC.CHCNT|
|0009|01|||
|OOOA|OC|INC|C|
|OOOB|10
CHCNT'|DJNZ|DSUMD|
|OOOC|F9|||
|OOOD|21|LD|HL40H|
|OOOE|40|||
|OOOF|00|||
|0010|77|LD|(HL).A|
|0011|23|INC|HL|
|0012|71|LD|(HL).C|
|0013|76|HALT||

The structure of this program IS the same as the structure of the last one. The most significant bits of the sum now must be initialized and stored. The processing section consists of three instructions (ADD A.(HL); JR NC.CHCNT; and INC Cl. Including a Conditional Jump. 

JR NC.CHCNT causes a lump to memory location CHCNT if the Carry = O. Thus. if there IS no carry from the 8-blt addition. the program jumps around the statement that increments the most significant bits of the sum. The relative offset IS: 

The _relative_ offset for DJNZ DSUMD IS: 

INC C adds 1 to the contents of Register C. Note that INC BC IS a 16-blt Increment that adds 1 to Register C and adds the resulting carry to Register B; INC C IS an 8-bit increment that does not account for the carry. 

**5-8**

---

<!-- page:244 -->
###### Number of Negative Elements
**Purpose:** Determine the number of negative elements (most significant bit 1) in a block. The length of the block is in memory location 0041 and the block Itself starts in memory location 0042. Place the number of negative elements in memory location 0040. 

###### Sample Problem:
(0041) 06 (0042) 68 (0043) F2 (0044) 87 (0045) 30 (0046) 59 (0047) 2A 

Result: (0040) 02. since 0043 and 0044 contain numbers with an MSB of 1. 

###### Flowchart:
<!-- Start of picture text -->
Pomter = 41
Count = (Pointerl
Nne9 = 0
<!-- End of picture text -->

<!-- Start of picture text -->
Nne9 = Nne9 + 1
Count = Count - 1
No
(401  = Nne9
<!-- End of picture text -->

**5-9**

---

<!-- page:245 -->
###### Source Program:
LD HL,41H LD B.(HL) :COUNT = NUMBER OF ELEMENTS LD C.O :NUMBER OF NEGATIVES = ZERO SRNEG: INC HL LD A.(HU :GET NEXT ELEMENT AND A ;JS MSB ZERO? JP P.CHCNT INC C :NO. ADD 1 TO NUMBER OF NEGATIVES CHCNT DJNZ SRNEG LD A.C :STORE NUMBER OF NEGATIVES LD (40H),A HALT 

**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|21||LD|HL,41H|
|0001|41||||
|0002|00||||
|0003|46||LD|B.(HU|
|0004|OE||LD|C.O|
|0005|00||||
|0006|23|SRNEG:|INC|HL|
|0007|7E||LD|A.(HU|
|OOOB|A7||AND|A|
|0009|F2||JP|P.CHCNT|
|OOOA|OD||||
|OOOB|00||||
|OOOC|OC||INC|C|
|OOOD|10|CHCNT:|DJNZ|SRNEG|
|OOOE|F7||||
|OOOF|79||LD|A.C|
|0010|32||LD|(40H),A|
|0011|40||||
|0012|00||||
|0013|76||HALT||

AND A simply sets the flag bits according to the contents of the Accumulator without affecting those contents: OR A has the same effect. This is necessary since merely loadIng the Accu mu latar does not affect the flags. 

JP P.CHCNT requires a full 16-blt address. There IS no relative Jump on the Sign flag like there IS on the Carry and Zero flags. 

Note that all we really want to do IS test the value of bit 7 of the memory location addressed by Registers Hand L. The zao has a special bit testing instruction. BIT. that IS designed specifically for thiS purpose. BIT sets the Z flag to the complement of the indicated bit Within the Indicated register or memory location. For example. BIT 5.D will set Z to 1 if bit 5 of Register D IS zero. and to 0 if bit 5 of Register D IS one. An implementation of this alternative IS as follows. 

**5-10**

---

<!-- page:246 -->
###### Source Program:
LD HL,41 H LD B.(HL) ;COUNT = NUMBER OF ELEMENTS LD C.O :NUMBER OF NEGATIVES = ZERO SRNEG: INC HL BIT 7.(HL) :IS NEXT ELEMENT NEGATIVE? JR Z.CHCNT INC C ;YES. ADD 1 TO NUMBER OF NEGATIVES CHCNT DJNZ SRNEG LD A.C :STORE NUMBER OF NEGATIVES LD (40Hl.A HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HL,41 H|
|0001|41|||
|0002|00|||
|0003|46|LD|B.(HL)|
|0004|OE|LD|C.O|
|0005|00|||
|0006|23
SRNEG:|INC|HL|
|0007|CB|BIT|7.(HL)|
|0008|7E|||
|0009|28|JR|Z.CHCNT|
|OOOA|01|||
|OOOB|OC|INC|C|
|OOOC|10
CHCNT|DJNZ|SRNEG|
|0000|F8|||
|OOOE|79|LD|A.C|
|OOOF|32|LD|(40Hl.A|
|0010|40|||
|0011|00|||
|0012|76|HALT||

BIT 7. (HU sets the Z bit if bit 7 of the memory location addressed by Registers Hand L IS zero. and clears the Z bit if bit 7 of that location is one. BIT does not affect any registers or memory locations. 

This program uses JR Z.CHCNT since no incrementing IS necessary if the addressed bit IS zero. 

Still another approach would be to use the instruction RLC (HL) to shift the sign bit of the data In memory to the Carry. The required jump would then be JR NC.CHCNT However. this approach uses extra time (RLC (HL) takes 15 cycles as compared to the 12 needed by BIT 7. (HL)) and also changes the data In memory which may be needed for other purposes. Note that these disadvantages are related: the extra time IS needed to return the result to the memory location. 

###### Find Maximum
**Purpose:** Find the largest element in a block of data. The length of the block IS In memory location 0041 and the block itself begins in memory location 0042. Store the maximum In memory location 0040. Assume that the numbers in the block are all 8-blt unsigned binary numbers. 

5-11

---

<!-- page:247 -->
###### Sample Problem:
(0041) 05 (0042) 67 (0043) 79 (0044) 15 (0045) E3 (0046) 72 

Result: (0040) E3, since this is the largest of the five unsigned numbers, 

**Flowchart:** 

<!-- Start of picture text -->
Pointer = 41
Count = (Pointer)
Max = 0
Pointer =  POinter + 1
Max =  (Pointer}
Count = Count - 1
No
1401 = Max
<!-- End of picture text -->

5-12

---

<!-- page:248 -->
###### Source Program:
||LD|HLA1H|:POINT TO COUNT|
|---|---|---|---|
||LD|B.(HU|:COUNT = NUMBER OF ELEMENTS|
||SUB|A|:MAXIMUM = MINIMUM POSSIBLE VALUE (ZERO)|
|NEXTE:|INC|HL||
||CP|(HU|:IS NEXT ELEMENT ABOVE MAXIMUM?|
||JR|NC.DECNT||
||LD|A.(HU|:YES. REPLACE MAXIMUM WITH ELEMENT|
|DECNT:|DJNZ|NEXTE||
||LD
HALT|(40H).A|:SAVE MAXIMUM|

**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HLA1H|
|0001|41|||
|0002|00|||
|0003|46|LD|B.(HU|
|0004|97|SUB|A|
|0005|23
NEXTE:|INC|HL|
|0006|BE|CP|(HU|
|0007|30|JR|NC.DECNT|
|0008|01|||
|0009|7E|LD|A.(HU|
|OOOA|10
DECNT'|DJNZ|NEXTE|
|OOOB|F9|||
|OOOC|32|LD|(40H).A|
|OOOD|40|||
|OOOE|00|||
|OOOF|76|HALT||

The relatiYe offset for JR NC.DECNT IS: 

OOOA -0009 --0-1 

The relative offset for DJNZ NEXTE IS: 

0005 05 -OOOC +F4 F9 

The first three instructions of this program form the initialization section. 

This program takes advantage of the fact that zero IS the smallest 8-blt unsigned binary number. When you set the register that contains the maximum value -In this case the Accumulator - to the minimum possible value before you enter the loop. then the program will set the Accumulator to a larger value unless all the elements In the array are zeros. 

**5-13**

---

<!-- page:249 -->
The program works properly if there are two elements. but not if there are one or none at aU Why? How could you solve this problem? 

The instruction CP (HU sets the Carry flag as follows (ELEMENT IS the contents of the address In Registers Hand L and MAX IS the contents of the Accumulatod: 

CARRY = 1 if ELEMENT> MAX CARRY = 0 if ELEMENT ~ MAX 

If CARRY = O. the program proceeds to DECNT and does not change the maximum. If CARRY = 1. the program replaces the old maximum with the current element by executing the instruction LD A.(HU. 

The program does not work if the numbers are signed because negative numbers will appear to be larger than positive numbers. The problem IS somewhat tncky because overflow could make the result appear to have the wrong sign. 

Remember that overflow occurs when the magnitude of a result affects its sign bit. The Z80 has a Panty/Overflow flag that indicates when twos complement overflow has occurred. Anthmetic operations that result In overflow set this flag. You can then test ItS value With the instructIOns JP PE.ADDR (Jump on Panty Even - or Jump on Overflow) or JP PO.ADDR (Jump on Panty Odd - or Jump on No Overflow). One thing you may have to watch IS that thiS Z80 usage IS inconSistent With the 8080A or 8085 microprocessors. which always use the P flag to indicate panty. The 8080A and 8085 microprocessors have no overflow Indicator. 

###### Justify a **Binary Fraction** 

**Purpose:** Shift the contents of memory location 0040 left until the most Significant bit of the number IS 1. Store the result In memory location 0041 and the number of left shifts required In memory location 0042. If the contents of memory location 0040 are zero. clear both 0041 and 0042. 

Note: The process IS iust like converting a number to a SCientific notation:"ib?example: 0.0057 = 5.7 x 10-<sup>3</sup> 

###### Sample Problems:
|a.||(0040)|22|
|---|---|---|---|
||Result:|(0041)
(0042)|88
02|
|b||(0040)|01|
||Result:|(0041)|80|
|||(0042)|07|
|c.||(0040)|CB|
||Result:|(0041)|CB|
|||(0042)|00|
|d.||(0040)|00|
||Result:|(0041)
|00|
|||(0042)|00|

**5-14**

---

<!-- page:250 -->
###### Flowchart:
<!-- Start of picture text -->
Nshft c 0
Numb 140)
Yes
Yes
Shift Numb
1411 Numb
lelt 1 bit
142) Nshlt
Nshlt = Nsht + 1
<!-- End of picture text -->

###### Source Program:
||LD
LD|B.O
HL.40H|NUMBER OF SHIFTS=ZERO|
|---|---|---|---|
||LD|A.(HU|:GET DATA|
||AND|A|IS DATA ZEROt|
||JR|Z.DONE|YES. DONE|
|CHKMS.|JP|M.DONE|;DONE IF SIGN BIT IS ONE|
||INC|B|;ADD 1 TO NUMBER OF SHIFTS|
||ADD|A.A|:SHIFT LEFT ONE BIT|
||JP|CHKMS||
|DONE:|INC|HL||
||LD
INC|(HU.A
HL|:SAVE JUSTIFIED DATA|
||LD
HALT|(HU,B|:SAVE NUMBER OF SHIFTS|

**5-15**

---

<!-- page:251 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|0000|06||LD|B.O|
|0001|00||||
|0002|21||LD|HLAOH|
|0003|40||||
|0004|00||||
|0005|7E||LD|A.(HU|
|0006|A7||AND|A|
|0007|28||JR|Z.DONE|
|0008|08||||
|0009|FA|CHKMS.|JP|M.DONE|
|OOOA|11||||
|OOOB|00||||
|OOOC|04||INC|B|
|OOOD|87||ADD|A.A|
|OOOE|C3||JP|CHKMS|
|OOOF|09||||
|0010|00||||
|0011|23|DONE:|INC|HL|
|0012|77||LD|(HU.A|
|0013|23||INC|HL|
|0014|70||LD|(HU.B|
|0015|76||HALT||

JP M.DONE causes a Jump to location DONE if the Sign bit IS 1. This condition may mean that the last result was a negative number or may Just mean that ItS most significant bit was 1 - the computer supplies only the results: the programmer must prOVide the interpretation. 

ADD A.A adds the number in the Accumulator to itself. The program uses this instructIOn. rather than RLA or RLCA. because ADD A affects the Sign bit while RLA and RLCA do not. 

We could reorganize this program so as to eliminate an extraneous JP and use relative rather than absolute lumps. One reorganized version would be: 

||LD
LD|B.O
HL40H|:NUMBER OF SHIFTS = ZERO|
|---|---|---|---|
||LD|A.(HU|:GET DATA|
||AND|A|:IS DATA ZERO?|
||JR|Z.DONE|;YES. DONE|
||DEC
|B|:ADJUST NUMBER OF SHIFTS BACK ONE|
|CHKMS:|INC
RLA|B|:ADD 1 TO NUMBER OF SHIFTS
:SHIFT LEFT ONE BIT|
||JR
RRA|NC.CHKMS|:CONTINUE IF MSB NOT ONE
:ADJUST DATA BACK|
|DONE:|INC|HL||
||LD
INC|(HU.A
HL|:SAVE JUSTIFIED DATA|
||LD
HALT|(HU.D|:SAVE NUMBER OF SHIFTS|

Show that this version also works. What are its advantages and disadvantages as compared to the prevIous program? 

**5-16**

---

<!-- page:252 -->
###### PROBLEMS
###### 1) Checksum of Data
- **Purpose:** Calculate the checksum of a series of numbers. The length of the series IS in memorv location 0041 and the series itself begins m memory location 0042. Store the checksum in memory location 0040. The checksum is formed bv Exclusive-ORing all the numbers in the series together. 

Note: Such checksums are often used m paper tape and cassette svstems to ensure that the data has been read correctly. The calculated checksum is compared to the one stored with the data - if the two checksums do not agree. the system will usually either indicate an error to the operator or automatically read the data agam. 

###### Sample Problem:
(0041) 03 (0042) 28 (0043) 55 (0044) 26 Result: (0040) (0042) EB (0043) EB (0044) 28EB55EB26 00101000 EB01010101 011 11101 EB00100110 01011011 5B 

###### 2) Sum of 16-Bit Data
**Purpose:** Calculate the sum of a series of 16-bit numbers. The length of the series IS in 

memory location 0042 and the series itself begms m memory location 0043. Store the sum in memory locations 0040 and 0041 (eight most significant bits in 0041). Each 16-bit number occupies two memory locations. with the eight most significant bits in the higher address. Assume that the sum can be contained in 16 bits. 

###### Sample Problem:
(0042) 03 (0043) F1 (0044) 28 (0045) 1A (0046) 30 (0047) 89 (0048) 4B Result: 28F1 + 301A + 4B89 =A494 (0040) 94 (0041) = A4 

**5-17**

---

<!-- page:253 -->
###### 3) Number of Zero, Positive, and Negative Numbers
**Purpose:** Determine the number of zero. positive (most significant bit zero but entire number not zerol. and negative (most significant bit 1) elements In a block. The length of the block IS in memory location 0043 and the block Itself starts In memory location 0044. Place the number of negative elements In memory location 0040. the number of zero elements In memory location 0041. and the number of positive elements in memory location 0042. 

###### Sample Problem:
(0043) 06 (0044) 68 (0045) F2 (0046) 87 (0047) 00 (0048) 59 (0049) 2A Resu It: 2 negative. 1 zero. and 3 positive. so (0040) 02 (0041) 01 (0042) 03 

###### 4) Find Minimum
**Purpose:** Find the smallest element In a block of data. The length of the block is In memory location 0041 and the block Itself begins In memory location 0042. Store the minimum In memory location 0040. Assume that the numbers In the block are 8-blt unsigned binary numbers. 

###### Sample Problem:
(0041) 05 (0042) 67 (0043) 79 (0044) 15 (0045) E3 (0046) 72 Resu It: (0040) 15. since this IS the smallest of the five unsigned numbers. 

###### 5) Count 1 Bits
**Purpose:** Determine how many bits in memory location 0040 are one and place the result In memory location 0041. 

###### Sample Problem:
(0040) 38 =00111011 Result: (0041) 05 

**5-18**

---

<!-- page:254 -->
###### Chapter 6 CHARACTER-CODED DATA
Microprocessors often handle character-coded data. Not only do keyboards, teletypewriters, communications devices, displays, and computer terminals expect or provide character-coded data: many instruments, test systems, and controllers also reqUire data in this form. The most commonly used code IS ASCII. Baudot and EBCDIC are found less frequently. We will assume all of our character-coded data to be 7-blt ASCII with the most significant bit zero (see Table 6-1). 

Some principles to remember In handling ASCII-coded data are: 

- 1) The codes for the numbers and letters form ordered sub-sequences. The codes for the decimal numbers are hex 30 through 39, so that you can convert between decimal and 

|**HANDLING**
DATA IN
**ASCII**|
|---|

   - ASCII with a simple additive factor. The codes for the upper-case letters are hex 41 through 5A. so that you can do alphabetic ordering by sorting the data In increasing numerical order. 

- 2) The computer draws no distinction between printing and non-printing characters. This distinction is made only by I/O devices. 

- 3) An ASCII device will handle only ASCII data. To print a 7 on an ASCII printer. the microprocessor must send hex 37 to the printer: hex 07 is the 'bell' character. Similarly, the microprocessor will receive the character 9 from an ASCII keyboard as hex 39: hex 09 IS the 'tab' character. 

- 4) Some ASCII devices do not use the full character set. For example, control characters and lower-case letters may be Ignored or printed as spaces or question marks. 

- 5) Some widely used ASCII characters are: 

   - OA 16 - line feed (LF) 

OD 16 - carnage return (CR) 

2016 - space 

   - 3F 16 - ? (question mark) 

   - 7F 16 - rubout or delete character 

- 6) Each ASCII character occupies seven bits. This allows a large character set but IS wasteful when the data is limited to a small subset such as the decimal numbers. An a-bit byte, for example. can hold only one ASCII-coded decimal digit. while I' can hold two BCD-coded digits. 

**6-1**

---

<!-- page:255 -->
Table 6-1. Hex-ASCII Table 

|~
**Hex LSD**|0|1|2|3|4|6|6|7|
|---|---|---|---|---|---|---|---|---|
|0|NUL|OLE|SP|0|@|P||p|
|1|SOH|DCl|I|1|A|Q|a|q|
|2|STX|DC2|"|2|B|R|b|r|
|3|ETX|DC3|#|3|C|S|c|s|
|4|EOT|DC4|$|4|0|T|d|t|
|6|ENQ|NAK|%|5|E|U|e|u|
|6|ACK|SYN|&|6|F|V|f|v|
|7|BEL|ETB||7|G|W|g|w|
|8|BS|CAN|(|8|H|X|h|x|
|9|HT|EM|)|9|I|Y|I|Y|
|A|LF|SUB|.|:|J|Z|I|z|
|B|VT|ESC|+||K|[|k|I|
|C|FF|FS||<|L|\|I|I|
|D|CR|GS|-|=|M|1|m|I|
|E|SO|RS||>|N|A|n|-|
|F|SI|US|/|?|0|-|0|DEL|

###### EXAMPLES
###### Length of a String of Characters
- **Purpose:** Determine the length of a string _of_ ASCII characters (seven bils with most significant bit zerol. The string starts In memory location 0041. the end of the string IS marked by a carriage return character ('CR', hex 001. Place the length of the string (excluding the carriage returnl Into memory location 0040. 

###### Sample Problems:
a. (0041) 00 Result: (0040) 00 since the first character is a camage return. b (00411 52 'R' (0042) 41 'A' (0043) 54 T (00441 48 'H' (0045) 45 'E' (0046) 52 'R' (0047) 00 CR Result: (0040) 06 

6-2

---

<!-- page:256 -->
###### Flowchart:
<!-- Start of picture text -->
Pomter 41
Length 0
Yes
Length =  Length + 1
POinter = Pointer + 1 (40) Length
<!-- End of picture text -->

###### Source Program:
||LD|HL.41H|:POINTER = START OF STRING|
|---|---|---|---|
||LD|B.O|:STRING LENGTH=ZERO|
||LD|A.ODH|:GET ASCII CARRIAGE RETURN TO COMPARE|
|CHKCR:|CP
|(HL)|;IS CHARACTER A CARRIAGE RETURN?|
||JR|Z.DONE|;YES. DONE|
||INC|B|:NO. ADD 1 TO STRING LENGTH|
||INC
|HL||
||JR|CHKCR
|:TRY NEXT CHARACTER|
|DONE:|LD|A.B
|;SAVE STRING LENGTH|
||LD|(40H).A||
||HALT|||

**6-3**

---

<!-- page:257 -->
**Object Program:** 

|Memorv Address
(Hex)|Memorv Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|0000|21||LD|HL.41 H|
|0001|41||||
|0002|00||||
|0003|06||LD|B.O|
|0004|00||||
|0005|3E||LD|A.ODH|
|0006|aD||||
|0007|BE|CHKCR:|CP|(HL)|
|0008|28||JR|Z.DONE|
|0009|04||||
|OOOA|04||INC|B|
|OOOB|23||INC|HL|
|OOOC|18||JR|CHKCR|
|OOOD|F9||||
|OOOE|78|DONE:|LD|A.B|
|OOOF|32||LD|(40H).A|
|0010|40||||
|0011|00||||
|0012|76||HALT||

The camage return (CR) IS just another ASCII character (hex aD) as far as the computer IS concerned. The fact that the output device treats the carnage return as a control character rather than as a pnntlng character does not affect the computer. 

The Compare Instruction. CPo sets the flags as if a subtraction had been performed. but leaves the camage return character In the Accumulator for later comparisons. The Zero (Z) flag IS affected as follows: 

Z = 1 if the character in the stnng is a carnage return 

Z = a if It is not a carnage retu rn 

The instruction INC B adds 1 to the string length counter in Register B. LD B.O Initializes this counter to zero before the loop begins. Remember to initialize vanables before uSing them in a loop. 

This loop does not terminate because a counter is decremented to zero. The computer will simply continue examining characters until it finds a camage return. You may have to place a maximum count in a loop like this to avoid problems with erroneous strings that do not contain a carnage return. What would happen if the example program were used with such a stnng? 

Note that. by rearranging the logiC and changing the initial conditions. you can shorten the program and decrease ItS execution time. If we adjust the flowchart so that the program increments the counter and pOinter before it looks for the camage return. only one Jump instruction is necessary instead of two. The new flowchart and program are as follows: 

**6-4**

---

<!-- page:258 -->
###### Flowchart:
<!-- Start of picture text -->
POinter 40
Length -1
length = Length + 1
POInter  = POinter + 1
(40) Length
<!-- End of picture text -->

###### Source Program:
||LD|HLAOH|:POINTER = BYTE BEFORE STRING
|
|---|---|---|---|
||LD|B.OFFH|:LENGTH =-1|
||LD|A.ODH|:GET ASCII CARRIAGE RETURN TO COMPARE|
|CHKCR:|INC
|HL||
||INC|B|:ADD 1 TO STRING LENGTH|
||CP
|(HU|:IS CHARACTER A CARRIAGE RETURN?|
||JR
|NZ.CHKCR|:NO. CHECK NEXT CHARACTER
|
||LD|A.B
|:YES. SAVE STRING LENGTH|
||LD
|(40Hl.A||
||HALT|||

**6-5**

---

<!-- page:259 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|21||LD|HLAOH|
|0001|40||||
|0002|00||||
|0003|06||LD|B.OFFH|
|0004|FF||||
|0005|3E||LO|AOOH|
|0006|OD||||
|0007|23|CHKCR:|INC|HL|
|0008|04||INC|8|
|0009|BE||CP|(HL)|
|OOOA|20||JR|NZ.CHKCR|
|OOOB|FB||||
|OOOC|78||LO|A,B|
|OOOD|32||LD|(40H),A|
|OOOE|40||||
|OOOF|00||||
|0010|76||HALT||

The task of looking for a particular value In a list table, or stnng IS a common one. The Z80 microprocessor has. in fact special instructions that simplify this task. 

I""':""'~~-"""" These special Instructions are called Block Search Instructions; **BLOCK** they operate as follows: **SEARCH INSTRUCTIONS** CPI compares the contents of the memory location addressed by **..** 

CPI compares the contents of the memory location addressed by **..** HL with the contents of the Accumulator (just like CP (HUl. It then Increments HL and decrements the byte counter (register pair BC). The Panty/Overflow bit IS reset if the byte counter is decremented to zero and set otherwise. CPO IS the same instruction except that It decrements HL Instead of incrementing It. 

CPIR and CPDR are the repeated forms of the Block Search instructions. These instructions repeat the basic Search instruction until either BC IS decremented to zero or a true comparison occurs (i.e.. A = (HUl. Remember that decrementing BC to zero resets the Panty/Overflow bit while finding a match sets the Zero bit. 

Note that BC contains a 16-bit counter. Thus. the Block Search Instructions can handle stnngs of any length. 

A version of the prevIous program uSing CPI IS shown below. 

###### Source Program:
||LD
|HLAlH|:POINTER = START OF STRING|
|---|---|---|---|
||LD|BC.O|:BYTE COUNTER = ZERO|
||LD
|A,ODH|:GET ASCII CARRIAGE RETURN TO COMPARE|
|CHKCR:|CPI
||:IS CHARACTER A CARRIAGE RETURN?|
||JR
|NZ.CHKCR
|:NO, CHECK NEXT CHARACTER|
||LD
SUB|A.OFFH
C|:YES. CALCULATE STRING LENGTH|
||LO
HALT|(40H),A|:SAVE STRING LENGTH|

**6-6**

---

<!-- page:260 -->
**Object Program:** 

|Memory Address
(f~ex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LO|HL.41 H|
|0001|41|||
|0002|00|||
|0003|01|LO|BC.O|
|0004|00|||
|0005|00|||
|0006|3E|LO|A.OOH|
|0007|00|||
|0008|ED
CHKCR:|CPI||
|0009|Al|||
|OOOA|20|JR|NZ.CHKCR|
|OOOB|FC|||
|OOOC|3E|LO|A.OFFH|
|0000|FF|||
|OOOE|91|SUB|C|
|OOOF|32|LO|(40Hl.A|
|0010|40|||
|0011|00|||
|0012|76|HALT||

A little manipulation is necessary to calculate the string length. since CPI decrements the byte counter (BC) Instead of incrementing It as we did with INC B In the earlier program. Also. the byte counter IS decremented one extra time when the camage return IS found. How cou Id you adjust the initial conditions to handle this problem? 

In fact. we can Imorove the program even further by using CPIR to remove the need for the relative lump JR. CPIR does everything that CPI does. but it also automatically repeats the comparison procedure unless A = (HL) or BC has been decremented to zero. The program uSing CPIR is shown below. 

###### Source Program:
|LO|HL,41 H|:POINTER = START OF STRING|
|---|---|---|
|LO|BC.O|:BYTE COUNTER = ZERO|
|LO|A.OOH|:GET ASCII CARRIAGE RETURN TO COMPARE|
|CPIR||:SEARCH FOR CARRIAGE RETURN|
|LO|A.OFFH|:CALCULATE STRING LENGTH FROM COUNTER|
|SUB|C||
|LD|(40H).A|:SAVE STRING LENGTH|
|HALT|||

**6-7**

---

<!-- page:261 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LO|HL.41H|
|0001|41|||
|0002|00|||
|0003|01|LO|BC,O|
|0004|00|||
|0005|00|||
|0006|3E|LO|A,OOH|
|0007|00|||
|0008|ED|CPIR||
|0009|Bl|||
|OOOA|3E|LO|A,OFFH|
|OOOB|FF|||
|OOOC|91|SUB|C|
|0000|32|LO|(40H),A|
|OOOE|40|||
|OOOF|00|||
|0010|76|HALT||

The multiple operation Instructions like CPI and CPIR have the same effect as the sequences they replace. The savings in execution time and memory come about because the processor needs fewer instructions for each pass through the loop. Thus, the real savings IS in loop execulon. 

All these programs assume that the string is less than 256 bytes long. How would you change them to handle longer strings? 

###### Find First Non-Blank Character
**Purpose:** Search a string of ASCII characters (seven bits With most significant bit zero) 

for a non-blank character. The string starts in memory location 0042. Place the address of the first non-blank character into memory locations 0040 and 0041 (most significant bits In 0041), A blank character is hex 20 in ASCII. 

###### Sample Problems:
<!-- Start of picture text -->
a. (0042) 37 '7'
Resu It: (0040) 42, since memory location 0042 contains a non-blank
character.
(0041) 00
b. (0042) 20 SP
(0043) 20 SP
(0044) 20 SP
(0045) 46 F
(0046) 20 SP
Result: (0040) 45, since the three previous memory locations all
contain blanks.
(0041) 00
<!-- End of picture text -->

**6-8**

---

<!-- page:262 -->
###### Flowchart:
<!-- Start of picture text -->
POinter 42
No
POinter = POinter + 1 (40 and 41) =  POinter
<!-- End of picture text -->

###### Source Program:
lD Hl,42H :POINTER = START OF STRING lD A,20H :GET ASCII SPACE FOR COMPARISON CHBlK: CP (HU :IS CHARACTER AN ASCII SPACE? JR NZ,DONE :NO. THROUGH INC Hl JR CHBlK :YES. EXAMINE NEXT CHARACTER DONE, lD (40Hl.Hl :NO. SAVE ADDRESS OF FIRST NON-BLANK CHARACTER 

HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|21||lD|HL.42H|
|0001|42||||
|0002|00||||
|0003|3E||lD|A,20H|
|0004|20||||
|0005|BE|CHBlK,|CP|(HU|
|0006|20||JR|NZ.DONE|
|0007|03||||
|0008|23||INC|Hl|
|0009|18||JR|CHBlK|
|OOOA|FA||||
|OOOB|22|DONE,|LD|(40Hl.Hl|
|OOOC|40||||
|OOOD|00||||
|OOOE|76||HALT||

**6-9**

---

<!-- page:263 -->
Looking for spaces in strings IS a common task. Spaces often are eliminated from strings when they are used simply to increase readability or to fit partlcu lar formats. It is obviously wasteful to store and transmit beginning. ending or extra spaces. particularly if you are paying for the communications capability and memory required. Data and program entry. however. are much simpler if extra spaces are tolerated. Microcomputers are often used In situations like this to convert data between forms that are easy for humans to use and forms that are efficiently handled on computers and communications lines. 

The Instruction LD (addrl.HL is convenient for stonng addresses in the Z80 format (least significant byte first). LD (40Hl.HL stores the contents of Register L in memory location 0040 and the contents of Register H In memory location 0041. 

Again. if we alter the initial conditions so that the loop control section precedes the processing section. we can reduce the number of bytes In the program and decrease the loop's execution time. The rearranged flowchart is: 

<!-- Start of picture text -->
Pointer 41
POinter ':= Pointer + 1
f40 and 41) 0::: POinter
<!-- End of picture text -->

|**Source **|**Program:**|||
|---|---|---|---|
||LD
LD
|HL,41H
A,20H
|:POINT TO BYTE BEFORE STRING
:GET ASCII SPACE FOR COMPARISON|
|CH8LK:|INC
|HL||
||CP
|(HL)
|;IS CHARACTER .AN ASCII SPACE?|
||JR
|Z.CHBLK
|:YES. KEEP EXAMINING CHARACTERS|
||LD
HALT|(40Hl.HL|:NO. SAVE ADDRESS OF FIRST NON-BLANK
CHARACTER|

**6-10**

---

<!-- page:264 -->
###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|21||lD|Hl.41H|
|0001|41||||
|0002|00||||
|0003|3E||lD|A,20H|
|0004|20||||
|0005|23|CHBlK:|INC|Hl|
|0006|BE||CP|(HU|
|0007|28||JR|Z.CHBlK|
|0008|FC||||
|0009|22||lD|(40H).Hl|
|OOOA|40||||
|OOOB|00||||
|OOOC|76||HALT||

As In the previous example. we could replace the sequence INC Hl, CP (HU with the single instruction CPI. However. since we do not need the byte counter In this program. CPI takes Just as much memory (two bytes) and more time (16 clock cvcles Instead of 13) than the instructions It replaces. We could not use CPIR here since we want the program to terminate when the characters are **not** the same. 

###### Replace Leading Zeros with Blanks
**Purpose:** Edit a string of ASCII deCimal characters by replacing all leading zeros with blanks. The string starts in memory location 0041: assume that It consists entirely of ASCII-coded decimal digits. The length of the string IS in memory location 0040. 

###### Sample Problems:
a. (0040) = 02 (0041) = 36 '6' 

The program leaves the string unchanged, since the leading digit is not zero. b. (0040) 08 (0041) 30 '0' (0042) 30 '0' (0043) 38 '8' Result: (0041) 20 SP (0042) 20 SP 

6-11

---

<!-- page:265 -->
###### Flowchart:
<!-- Start of picture text -->
Count (40)
POinter 41
(Pointer) = ASCII SP
= 20 (Hexl
Pointer = POinter + 1
Count .== Count - 1
<!-- End of picture text -->

###### Source Program:
<!-- Start of picture text -->
LD HLAOH
LD B,(HL) :COUNT = STRING LENGTH
LD A:O' :GET ASCII ZERO FOR COMPARISON
CHKZ: INC HL
CP (HL) ;15 LEADING DIGIT ZERO?
JR NZ,DONE ;NO, THROUGH
LD (HL),20H ;REPLACE LEADING ZERO WITH BLANK
DJNZ CHKZ ;EXAMINE NEXT DIGIT IF ANY
DONE: HALT
<!-- End of picture text -->

Single quotation marks around characters indicate ASCII. 

**6-12**

---

<!-- page:266 -->
**Object Program:** 

|Memory Address
(Hexl|Memory Contents
(Hexl|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|21|LD|HL.40H|
|0001|40|||
|0002|00|||
|0003|46|LD|B.(HU|
|0004|3E|LD|A.-D'|
|0005|30|||
|0006|23
CHKZ:|INC|HL|
|0007|BE|CP|(HU|
|0008|20|JR|NZ.DONE|
|0009|04|||
|000A|36|LD|(HU.20H|
|OOOB|20|||
|OOOC|10|DJNZ|CHKZ|
|DODD|F8|||
|OOOE|76
DONE:|HALT||

You will frequently want to edit decimal strings before they are printed or displayed to improve their appearance. Common editing tasks include eliminating leading zeros. JustifYing numbers. adding signs or other identifYing markers. and rounding. Clearly. printed numbers like 0006 or $27.34382 can be confUSing and annoying. 

Here the loop has two exits - one if the processor finds a non-zero digit and the other if it has examined the entire stnng. 

The instruction LD (HU.20H places 20 (hex) Into the memory location addressed by Registers Hand L. You could also initialize Register C to 20 hex (i.e.. LD C.20H) and use LD (HU.C to replace the leading zero With a blank. Note the tradeoffs Involved In this example. LD (HU.C executes faster than LD (HU.20H and would thus decrease the Inner loop's execution time. The overhead reqUired. however. IS an LD C.20H Instruction in the initialization section of the routine. If this example were to be used in a cash register application. which sequence would you choose and why? 

All digits In the string are assumed to be ASCII: that IS. the digits are hex 30 through 39 rather than the ordinary decimal 0 to 9. The conversion from decimal to ASCII is Simply a matter of adding hex 30 to the decimal digit. 

You may have to be careful. when blanking leading zeros. to leave one zero In the event that all the digits are zero. How would you do this? 

Note that each ASCII digit requires eight bits. as compared to four for a BCD digit. Therefore. ASCII IS an expensive format in which to store or transmit numerical data. 

###### Add Even Parity to ASCII Characters
**Purpose:** Add even parity to a stnng of 7-blt ASCII characters. The length of the string IS in memory location 0040 and the stnng itself begins In memory location 0041. Place even parity In the most significant bit of each character by setting the most significant bit to 1 if that makes the total number of 1 bits in the word an even number. 

**6-13**

---

<!-- page:267 -->
###### Sample Problem;
||(0040)|06|
|---|---|---|
||(0041)|3,1|
||(0042)|32|
||(0043)|33|
||(0044)|34|
||(0045)|35|
||(0046)|36|
|Result:|(0041)|81|
||(0042)|82|
||(0043)|33|
||(0044)|84|
||(0045)|35|
||(0046)|36|

###### Flowchart;
<!-- Start of picture text -->
Pointer 41
Count (40)
(Pointer! =  (Pomter!
OR10000000B
(set parity bit!
POinter =  POinter + 1
Count = Count - 1
<!-- End of picture text -->

**6-14**

---

<!-- page:268 -->
###### Source Program:
||LD
LD
LD|HL.40H
B,(HU
C,10000000B|:GET STRING LENGTH
:GET PARITY BIT OF 1|
|---|---|---|---|
|SETPR:|INC|HL||
||LD|A,(HU|:GET A CHARACTER|
||OR|C|:SET PARITY BIT TO 1 AND TEST PARITY|
||JP|PO,CHCNT|:IS PARITY NOW EVEN?|
||LD|(HU.A|:YES. SAVE CHARACTER WITH EVEN PARITY|
|CHCNT|DJNZ
HALT|SETPR||

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HL.40H|
|0001|40|||
|0002|00|||
|0003|46|LD|B.(HU|
|0004|OE|LD|C,10000000H|
|0005|80|||
|0006|23
SETPR:|INC|HL|
|0007|7E|LD|A.(HU|
|0008|B1|OR|r"-|
|0009|E2|JP|PO,CHCNT|
|OOOA|OD|||
|OOOB|00|||
|OOOC|77|LD|(HU.A|
|OOOD|10
CHCNT|DJNZ|SETPR|
|OOOE|F7|||
|OOOF|76|HALT||

Parity IS often added to ASCII characters before they are transmitted on nOIsy communication lines, to provide a simple error-checking facility. Parity detects all single-bit errors but does not allow error correction (i.e.. you know that an error has occurred when the received parity IS wrong, but you cannot tell which bit was changed). 

LD C, 1OOOOOOOB saves a panty bit of 1 in Register C. (Note the use of the binary mask: the purpose of the mask IS clearer when It is specified in thiS manner rather than as 80H or 128 deCimal.) 

The instruction OR C sets the panty (most significant) bit to 1 while retaining all the other bits as they were. as well as selling the Z80 Panty flag. 

The follOWing procedure is used to determine if the panty of the byte in memory is odd or even. We OR a panty bit Into the byte loaded from memory and then test to see if the panty is odd. If the panty IS odd. then the byte In memory has even panty. and we jump down to decrement the count of remaining bytes. If the panty is even. then we know that the byte in memory has odd panty, and therfore we store the byte in the Accumulator Into that memory location. 

The conditional jumps JP PO (Jump on Parity Odd) and JP PE (Jump on Panty Even) are seldom used except In panty generation and checking. Note that there are no **relative** jumps conditional on the value of the Panty bit. just as there are none conditional on the value of the Sign bit. 

**6-15**

---

<!-- page:269 -->
Do not confuse the Panty bit 1n£luded In each character and the Z80's Parity flag, which IS set to 1 if the last anthmetlc or 800lean result had even parity. 

An alternative approach uses the Z80 SET instruction. This version takes a little longer but does not require a temporary register for the parity bit. 

###### Source Program:
LD HL,40H LD B,(HL) :GET STRING LENGTH SETPR: INC HL LD A,(HL) :GET A CHARACTER OR A ;OOES CHARACTER HAVE EVEN PARITY? JP PE,CHCNT SET 7,(HL) :NO, SET PARITY BIT TO 1 CHCNT DJNZ SETPR HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HL,40H|
|0001|40|||
|0002|00|||
|0003|46|LD|8,(HL)|
|0004|23
SETPR:|INC|HL|
|0005|7E|LD|A,(HL)|
|0006|B7|OR|A|
|0007|EA|JP|PE,CHCNT|
|0008|OC|||
|0009|00|||
|OOOA|CB|SET|7,(HL)|
|OOOB|FE|||
|OOOC|10
CHCNT|OJNZ|SETPR|
|0000|F6|||
|OOOE|76|HALT||

###### Pattern Match
**Purpose:** Compare two stnngs of ASCII characters to see if they are the same. The length of the strings IS In memory location 0041, one string starts In memory location 0042 and the other in memory location 0052. If the two stnngs match, clear memory location 0040: otherwise, set memory location 0040 to FF hex (all ones). 

###### Sample Problems:
a. (0041) 03 (0042) 43 'C' (0043) 41 'A' (0044) 54 T (0052) 43 'C' (0053) 41 'A' (0054) 54 T Result: (0040) 00, since the two strings are the same. 

**6-16**

---

<!-- page:270 -->
b. 

(0041) 03 (0042) 52 'R' (0043) 41 'A' (0044) 54 T (0052) 43 'C' (0053) 41 'A' (0054) 54 T Result: (0040) FF. since the first characters In the stnngs differ. 

Note: The matching process ends as soon as the CPU finds a difference - the rest of the strings need not be examined. 

**Flowchart:** 

<!-- Start of picture text -->
POinter 1 = 42
POinter 2 = 52
Count = (411
Mark = FF (he.1
Mark 0
(401 Mark
<!-- End of picture text -->

**6-17**

---

<!-- page:271 -->
###### Source Program:
LD HL,41H LD B.(HU :COUNT = LENGTH OF STRINGS INC HL ;POINTER 1 = START OF STRING 1 LD DE.52H ;POINTER 2 = START OF STRING 2 LD C.OFFH :MARK = FF (HEX) CHCAR: LD A.(DE) :GET CHARACTER FROM STRING 2 CP (HL) :IS THERE A MATCH? JR NZ.DONE NO. DONE INC DE INC HL DJNZ CHCAR :CHECK NEXT PAIR IF ANY LEFT LD C.O :MARK = 0 IF ALL CHARACTERS MATCH DONE: LD A.C LD (40Hl.A ;SAVE MARK HALT 

###### Object Program:
|Memorv Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|21||LD|HL.41 H|
|0001|41||||
|0002|00||||
|0003|46||LD|B.(HU|
|0004|23||INC|HL|
|0005|11||LD|DE.52H|
|0006|52||||
|0007|00||||
|0008|DE||LD|C.OFFH|
|0009|FF||||
|OOOA|lA|CHCAR:|LD|A.(DE)|
|OOOB|BE||CP|(HL)|
|OOOC|20||JR|NZ.DONE|
|DODD|06||||
|OOOE|13||INC|DE|
|OOOF|23||INC|HL|
|0010|10||DJNZ|CHCAR|
|0011|F8||||
|0012|DE||LD|C.O|
|0013|00||||
|0014|79|DONE:|LD|A.C|
|0015|32||LD|(40Hl.A|
|0016|40||||
|0017|00||||
|0018|76||HALT||

Matching strings of ASCII characters is an essential part of looking for commands. recognizing names. identifYing vanables or operation codes In assemblers and compilers. finding files. and many other tasks. 

The program uses two pointers. one In Register Pair HL and the other In Register Pair DE. The onlv instructions that use the address In DE are LD A.(DE) (Load Accumulator From Memory Location Addressed by DE) and LD (DEl.A (Store Accumulator in Memory Location Addressed by DE). ArithmetiC and logical operations With memory and transfers to or from other registers (e.g.. ADD A(HL); AND (HL); LD B. (HL); LD (HL).E) can only be performed using the address in Register Pair HL. or using an Index register. 

**6-18**

---

<!-- page:272 -->
The order of operations is _very_ important because of the small number of instructions that use the address In Register Pair DE. You must _move_ a character from the string pOinted to by DE to the Accumulator and compare It to a character in the string pointed to by HL. This order of operations IS necessary because the Z80 has no instruction which allows a comparison to a character in a string pOinted to by DE. 

For example. if you replaced LD A.{DE) With LD A,(HL). what would the next instruction be? This asymmetry IS peculiar to the Z80 and can cause programming nightmares. 

Note that each Iteration updates both pointers. 

ThiS program could take _advantage_ of the fact that a register IS known to contain zero after a particular conditional Jump is executed. When the DJNZ CHCAR instruction is executed. if the branch IS not performed. then we know that Register B contains zero. Therefore. we can _move_ Register B to Register C. our flag register. to indicate that a match has been found. 

We could also use the Z80's SET and RESET Instructions to handle the flag if we needed to conserve bits for other purposes. 

###### PROBLEMS
###### 1) Length of a Teletypewriter Message
**Purpose:** Determine the length of an ASCII message. All characters are 7-bit f\SCII 

With MSB = O. The stnng of characters In which the message IS embedded starts In memory location 0041. The message Itself starts With an ASCII STX character (hex 02) and ends with ETX (hex 03). Place the length of the message (the number of characters between the STX and the ETX but including neither) Into memory location 0040. 

###### Sample Problem:
(0041) 40 (0042) 02 STX (0043) 47 'G' (0044) 4F '0' (0045) 03 ETX Result: (0040) 02. since there are two characters between the STX In location 0042 and ETX in location 0045. 

###### 2) Find Last Non-Blank Character
**Purpose:** Search a string of ASCII characters for the last non-blank character. The string starts in memory location 0042 and ends With a carriage return character (hex 00). Place the address of the last non-blank character into memory locations 0040 and 0041 (most significant bits in 00411. 

###### Sample Problems:
a. (0042) 37 '7' (0043) 00 CR Result: (0040) 42. since the last (and only) non-blank character IS In memory location 0042. (0041) 00 

**6-19**

---

<!-- page:273 -->
b. (0042) 41 'A' (0043) 20 SP (0044) 48 'H' (0045) 41 'A' (0046) 54 'T' (0047) 20 SP (0048) 20 SP (0049) _ob_ CR Result: (0040) 46 (0041) 00 

###### 3) Truncate Decimal String to Integer Form
**Purpose:** Edit a string of ASCII decimal characters by replacing all digits to the right of the decimal POint with ASCII blanks (hex 20). The string starts In memory location 0041 and is assumed to consist entirely of ASCII-coded decimal digits and a possible decimal point (hex 2E). The length of the string is in memory location 0040. If no decimal point appears in the string, assume that the decimal point is implicitly at the far right. 

**Sample Problems:** 

<!-- Start of picture text -->
a. (0040) 04
(0041) 37 '7'
(0042) 2E"
(0043) 38 '8'
(0044) 31 '1'
Result: (0041) 37'7'
(0042) 2E"
(0043) 20 SP
(0044) 20 SP
b. (0040) 03
(0041) 26 '6'
(0042) 37 '7'
(0043) 31 '1'
Result: Unchanged, as number is assumed to be 671.
<!-- End of picture text -->

###### 4) Check Even Parity in ASCII Characters
**Purpose:** Check even parity In a stnng of ASCII characters. The length of the string IS In memory location 0041, and the stnng Itself begins in memory location 0042. If the parity of all the characters In the string is correct. clear memory location 0040: otherwise, place FF hex (all ones) into memory location 0040. 

**6-20**

---

<!-- page:274 -->
**Sample Problems:** a. (0041) 03 (0042) B1 (0043) B2 (0044) 33 Result: (0040) 00, since all the characters have even parity. b. (0041) 03 (0042) B1 (0043) B6 (0044) 33 Result: (0040) FF since the character In memory location 0042 does not have even parity. 

**5) String Comparison** 

**Purpose:** Compare two strings of ASCII characters to see which is larger (i.e.. which follows the other in 'alphabetical' ordering). The length of the strings is In memory location 0041, one string starts in memory location 0042 and the other in memory location 0052. If the string starting In memory location 0042 is greater than or equal to the other string, clear memory location 0040: otherwise, set memory location 0040 to FF hex (all ones). 

**Sample Problems:** a. (0041) 03 (0042) 43 'C' (0043) 41 'A' (0044) 54 T (0052) 42 'B' (0053) 41 'A' (0054) 54 T Result: (0040) 00, since CAT IS 'larger thitn BAT b. (0041) 03 (0042) 43 'C' (0043) 41 'A' (0044) 54 T (0052) 43 'C' (0053) 41 'A' (0054) 54 T Result: (0040) 00, since the two strings are equal. c. (0041) 03 (0042) 43 'C' (0043) 41 'A' (0044) 54 T (0052) 43 'C' (0053) 55 'U' (0054) 54 T Result: (0040) FF. since CUT IS 'larger' than CAT 

**6-21**

---

<!-- page:275 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:276 -->
###### Chapter 7 CODE CONVERSION
Code conversion is a continual problem in most microcomputer applications. Peripherals provide data In ASCII. BCD. or various special codes. The system must convert the data into some standard form for processing. Output devices may require data In ASCII. BCD. seven-segment. or other codes. Therefore, the system must convert the results to a sUitable form after the processing IS completed. 

There are several ways to approach code conversion: 

- 1) Some conversions can easily be handled by algorithms Invo[ving arithmetic or [oglcal functions. The program may, however, have to handle some special cases separately. 

- 2) More complex conversions can be handled With lookup tables. The lookup table method requires [ittle programming and IS easy to apply. However. the table may occupy a large amount of memory if the range of input values IS large. 

- 3) Hardware IS readily available for some conversion tasks. Typlca[ examples are decoders for BCD to seven-segment conversion and Universal Asynchronous Receiver/Transmitters (UARTs) for conversion between para[lel (ASCII) and serial (teletypeWriter) formats. 

In most applicatIOns, the program should do as much as possible of the code conversion work. ThiS results In a savings in parts and board space as we[1 as In increased reliability. Furthermore, most code conversions are easy to program and require [ittle execution lime. 

###### EXAMPLES
###### Hex to ASCII
**Purpose:** Convert the contents of memory location 0040 to an ASCII character. Memory location 0040 contains a Single hexadecimal digit (the four most significant bits are zero). Store the ASCII character In memory location 0041. 

###### Sample Problems:
a. (0040) OC Result: (0041) 43 'C' b. (0040) 06 Result: (0041) 36 '6' 

**7-1**

---

<!-- page:277 -->
###### Flowchart:
<!-- Start of picture text -->
Data =(401
Data = Data
Ves
+ ASCII A
-ASCII 9 - 1
Result =
Data + ASCII Zero
(411 = Result
<!-- End of picture text -->

###### Source Program:
LD A,(40H) :GET DATA CP 10 :IS DATA 10 OR MORE? JR C,ASCZ ADD A.'A'-'9'-1 :YES,ADD OFFSET FOR LETTERS ASCZ: ADD A.'O' :ADD OFFSET FOR ASCII LD (4IHl,A :STORE ASCII RESULT HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|3A|LD|A,(40H)|
|0001|40|||
|0002|00|||
|0003|FE|CP|10|
|0004|OA|||
|0005|38|JR|C,ASCZ|
|0006|02|||
|0007|C6|ADD|A.'A'-'9'-1|
|0008|07|||
|0009|C6
ASCZ:|ADD|A.'O'|
|OOOA|30|||
|0008|32|LD|(41Hl,A|
|OOOC|41|||
|DODD|00|||
|OOOE|76|HALT||

7-2

---

<!-- page:278 -->
In this program. the basIc Idea IS to add ASCII 0 to all the hexadecimal digits. This addition converts the decimal digits correctly; however. there IS a break between ASCII 9 (39 hex) and ASCII A (41 hex) which must be considered. This break must be added to the nondecimal digits A, 8. C. D. E, and F This is accomplished by the ADD A instruction which adds the offset 'A'-'9'-1 to the contents of the Accumulator. Can you explain why the offset IS .A' -'9'-17 

Note that the addition terms are placed in the assembly language program in ASCII form (apostrophes surround an ASCII character or string of characters). The offset for the letters is left as an arithmetic expression. The effort IS to make the purpose of the terms as clear as possible in the assembly language listing. The extra assembly time IS a very small price to pay for a large Increase in clarity. 

This routine could be used In a variety of programs; for example, monitor programs must convert hexadecimal digits to ASCII In order to display the contents of memory locations in hexadecimal on an ASCII printer or video display. 

Another (quicker! conversion method that requires no conditional lumps at all is the following program, described by Allison In Computer magazine.<sup>1</sup> 

|LD|A,(40HI|;GET HEX LJIGIT|
|---|---|---|
|ADD|A,90H|;DEVELOP EXTRA 6 AND CARRY|
|DAA|||
|ADC|AAOH|;ADD IN CARRY. ASCII OFFSET|
|DAA|||
|LD|(4IHI,A|;STORE ASCII DIGIT|
|HALT|||

Try this program on some digits. Can you explain why It works? 

###### Decimal to Seven-Segment
**Purpose:** Convert the contents of memory location 0040 to a seven-segment code In memory location 0042. If memory location 0040 does not contain a Single deCimal digit. clear memory location 0042. 

Seven-segment table; The following table can be used to convert decimal numbers to seven-segment code. The seven-segment code is organized With the most significant bit always zero followed by the code (1 = on, 0 = offl for segments g, f, e, d, c, b. and a (see Figure 7-1). 

<!-- Start of picture text -->
Digit Code
0 3F
1 06
2 58
3 4F
4 66
5 6D
6 7D
7 07
8 7F
9 6F
<!-- End of picture text -->

Figure 7-1. Seven-segment Arrangement 

7-3

---

<!-- page:279 -->
Note that the table uses 70 for 6 rather than the alternative 7C (top bar off) to avoid confusion with lower case b. and 6F for 9 rather than 67 (bottom bar off), for no particular reason. 

**Sample Problems:** 

<!-- Start of picture text -->
a. (0040) 03
Result: (0042) 4F
b. (0040) 28
Result: (0042) 00
<!-- End of picture text -->

**Flowchart:** 

<!-- Start of picture text -->
Data =(40)
Ves
Result =
Result =0
(SSEG + Datal
(421  = Result
<!-- End of picture text -->

Note that the addition of base address SSEG and Index (DATA) produces the address that contains the answer. 

**7-4**

---

<!-- page:280 -->
|**Source **|**Program:**|||
|---|---|---|---|
||LD|B.O|;GET ERROR CODE TO BLANK DISPLAY|
||LD|A.(40H)|:GET DATA|
||CP|10|;IS DATA A DECIMAL DIGIT?|
||JR|NC.DONE|:NO. KEEP ERROR CODE|
||LD|L.A|;YES. MAKE DATA INTO A 16-BIT INDEX|
||LD|H.O||
||LD|DE.SSEG|;GET BASE ADDRESS OF 7-SEGMENT TABLE|
||ADD|HL.DE|;FIND ELEMENT BY INDEXING|
||LD|B.(HL)|:GET 7-SEGMENT CODE FROM TABLE|
|DONE.|LD|A,B|:SAVE 7-SEGMENT CODE OR ERROR CODE|
||LD|(42Hl.A||
||HALT|||
||ORG|20H|:SEVEN-SEGMENT CODE TABLE|
|SSEG:|DEFB|3FH||
||DEFB|06H||
||DEFB|5BH||
||DEFB|4FH||
||DEFB|66H||
||DEFB|6DH||
||DEFB|7DH||
||DEFB|07H||
||DEFB|7FH||
||DEFB|6FH||

**7-5**

---

<!-- page:281 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic!|
|---|---|---|---|
|0000|06|LD|B,O|
|0001|00|||
|0002|3A|LD|A,(40H)|
|0003|40|||
|0004|00|||
|0005|FE|CP|10|
|0006|OA|||
|0007|30|JR|NC,DONE|
|0008|08|||
|0009|6F|LD|L,A|
|OOOA|26|LD|H,O|
|OOOB|00|||
|OOOC|11|LD|DE,SSEG|
|0000|20|||
|OOOE|00|||
|OOOF|19|ADD|HL,DE|
|0010|46|LD|B,(HU|
|0011|78
DONE:|LD|A.B|
|0012|32|LD|(42Hl.A|
|0013|42|||
|0014|00|||
|0015|76|HALT||
|0020|3F
SSEG:|DEFB|3FH|
|0021|06|DEFB|06H|
|0022|5B|DEFB|5BH|
|0023|4F|DEFB|4FH|
|0024|66|DEFB|66H|
|0025|60|DEFB|6DH|
|0026|70|DEFB|7DH|
|0027|07|DEFB|07H|
|0028|7F|DEFB|7FH|
|0029|6F|DEFB|6FH|

The program calculates the memory address of the desired code by adding the Index (i.e.. the digit to be displayed) to the base address of the seven-segment code table. This procedure IS known as a table lookup. 

The assembly language pseudo-operalion DEFB (Define Byte) places constant data into program memory. Such data may Include tables, headings, error messages, priming messages. format characters, thresholds, etc. The label attached to a DEFB pseudooperation IS assigned the value of the address Into which the byte of data is placed. 

Tables are often used to perform code conversions that are more complex than the previous example. Such tables typically contain all the results organized according to the input data, e.g .. the first entry IS the code corresponding to the number zero. 

Seven-segment displays provide recognizable forms of the decimal digits and a few letters and other characters. Calculator-type seven-segment displays are inexpensive, easy to combine, and use little power. However. the seven-segment coded digits are somewhat difficult to read. 

The assembler simply places the data for the table into memory. Note that one DEFB pseudo-operation fills one byte of memory. We have left some memory space between the program and the table to allow for later additions or corrections. 

**7-6**

---

<!-- page:282 -->
An alternative approach would be to use one of the Z80's Index registers, say IX. The programmer must be aware of the following features of the Z80's Index registers: 

**USE OF zao INDEX REGISTERS** 

- 1) The fixed offset In program memory IS only eight bits long and so cannot hold a complete memory address. It must be used either as a short displacement or to hold the eight least Significant bits of a memory address. 

- 2) The Index registers are 16 bits long. Either IX or IY can be loaded from memory Just like a register pair - from two consecutive memory addresses with the least significant eight bits at the lower address. 

- 3) All operations involVing the Index registers take extra time and memorv because one word of the operation code Simply declares that an Index register is to be used. 

The following program uses Register IX to perform the table lookup: 

###### Source Program:
||LD|B,O|:GET ERROR CODE TO BLANK DISPLAY|
|---|---|---|---|
||LD|A,(40H)|:GET DATA|
||CP|10|:IS DATA A DECIMAL DIGIT?|
||JR|NC,DONE|:NO, KEEP ERROR CODE|
||LD|HL,41 H|:SAVE TABLE PAGE NUMBER IN MEMORY|
||LD|(HLI,O||
||LD|IX,(40H)|:GET TABLE OFFSET|
||LD|B,(IX+SSEG)|:GET 7-SEGMENT CODE FROM TABLE|
|DONE.|LD
LD
HALT|A,B
(42Hl.A|:SAVE 7-SEGMENT CODE OR ERROR CODE|

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|06|LD|B.O|
|0001|00|||
|0002|3A|LD|A.(40H)|
|0003|40|||
|0004|00|||
|0005|FE|CP|10|
|0006|OA|||
|0007|30|JR|NC.DONE|
|0008|OC|||
|0009|21|LD|HL,41 H|
|OOOA|41|||
|OOOB|00|||
|OOOC|36|LD|(HLI,O|
|0000|00|||
|OOOE|DO|LD|IX,(40H)|
|OOOF|2A|||
|0010|40|||
|0011|00|||
|0012|DO|LD|B,(IX+SSEG)|
|0013|46|||
|0014|20
|||
|0015|78
DONE.|LD|A.B|
|0016|32|LD|(42Hl.A|
|0017|42|||
|0018|00|||
|0019|76|HALT||

**7-7**

---

<!-- page:283 -->
The indexed load mstruction LD B.OX + SSEG) adds the index (j.e.. the digit to be displayed) to the base of the seven-segment table to get the address of the desired code. Note that the 16-bit index register contains the data as its eight least significant bits and the most significant bits of the starting address of the table as Its eight most significant bits. This odd arrangement is necessary because the offset Included with the m- dexed instruction is only eight bits long and can therefore hold only the eight least significant bits of the starting address of the table. 

A more general program would allow the table to be placed anywhere in memory. If the table startmg address is SSEGM (eight MSBs) and SSEGL (eight LSBs). the instruction LD (HU.O must be replaced by LD (HU.SSEGM. Why is thiS change necessary? 

Note that all operations involvmg Index Register IX have a 2-word operation code in which the first word is DD. 

Clearly thiS IS not a very efficient use of the mdex registers. These **MOVING DATA** registers really become useful when you must access several data **WITHIN** in a block. The block might contain the characteristics of a **A BLOCK** message. the parameters of an equation. the current state of a process or machine. or the data for a video display. You could, for example. take the COntents of the twelfth location m the block and move them to the twentieth location With either of the followmg programs. assuming that the starting address of the block IS stored in memory locations PTR and PTR+l. 

- 1) Using DE and HL. 

LD DE.(PTR) ;GET STARTING ADDRESS LD HL.12 :CALCULATE SOURCE ADDRESS ADD HL.DE LD A,(HU :GET DATA FROM SOURCE LD HL.20 :CALCULATE DESTINATION ADDRESS ADD HL,DE LD (HU.A ;MOVE DATA TO DESTINATION 2) Usmg IX. LD IX.(PTR) :GET STARTING ADDRESS LD A.OX+12) ;GET DATA FROM SOURCE LD OX+201.A ;MOVE DATA TO DESTINATION 

The program using the mdex registers IS far shorter and clearer. Its only limitation is that the offsets must be small enough to fit into an 8-blt byte. 

###### ASCII to Decimal
**Purpose:** Convert the contents of memory location 0040 from an ASCII character to a decimal digit and store the result in memory location 0041. If the contents of memory location 0040 are not the ASCII representation of a decimal digit. set the contents of memory location 0041 to FF (hex). 

###### Sample Problems:
a. (0040) 37 '7' Result: (0041) 07 b. (0040) 55 Result: (0041) FF 

**7-8**

---

<!-- page:284 -->
###### Flowchart:
<!-- Start of picture text -->
Data =(401
Yes
Yes
Result  =
Result = FF (Hexl
Data - ASCII 0
(411 = Result
<!-- End of picture text -->

###### Source Program:
LD B.OFFH :GET ERROR MARKER LD A, (40H) :GET DATA SUB '0' :IS DATA BELOW ASCII ZERO? JR C.DONE :YES. NOT A DIGIT CP '9'+1 :IS DATA ABOVE ASCII NINE JR NC.DONE :YES. NOT A DIGIT LD B.A ;SAVE DIGIT IF VALID DONE: LD A.B :SAVE DIGIT OR ERROR MARKER LD (41H).A HALT 

**7-9**

---

<!-- page:285 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|06|LD|B,OFFH|
|0001|FF|||
|0002|3A|LD|A,(40H)|
|0003|40|||
|0004|00|||
|0005|D6|SUB|'0'|
|0006|30|||
|0007|38|JR|C,DONE|
|0008|05|||
|0009|FE|CP|'9'+1|
|OOOA|3A|||
|OOOB|30|JR|NC,DONE|
|OOOC|01|||
|OOOD|47|LD|B,A|
|OOOE|78
DONE:|LD|A.B|
|OOOF|32|LD|(41H),A|
|0010|41|||
|0011|00|||
|0012|76|HALT||

This program handles ASCII-coded characters lust like ordinary numbers. Note that the decimal digits and the letters form groups of consecutive codes. Strings of letters (like names) can be alphabetized by placing their ASCII representations In increasing numerical order (ASCII B = ASCII A + 1 for example), 

Subtracting ASCII zero (30 hex) from any ASCII decimal digit gives the BCD representation of that digit 

ASCII to decimal conversion IS necessary when decimal numbers are being entered from an ASCII device like a teletypewnter or video terminal. 

The basIC idea of the program IS to determine if the character is between ASCII 0 and ASCII 9, inclusive. If the character IS, It'S an ASCII decimal digit. since the digits form a sequence. It may then be converted to decimal simply by subtracting hex 30 (ASCII 0), e.g.. ASCII 7 - ASCII 0 = 37-30 = 7 

Note that one comparison IS done with an actual subtraction (SUB '0') since the subraction is necessary to convert ASCII to decimaL The other companson is done with an Implied subtraction (CP '9'+1) since the final result IS now in the Accumulator if the onginal number was valid. 

###### BCD to Binary
**Purpose:** Convert two BCD digits in memory locations 0040 and 0041 to a binary number in memory location 0042. The most significant BCD digit is in memory location 0040. 

**Sample Problems:** 

a. (0040) 02 (0041) 09 Resu It (0042) 1D (hex) = 29 (declmaJ) b. (0040) 07 (0041) 01 Result: (0042) 47 (hex) = 71 (deCimal) 

**7-10**

---

<!-- page:286 -->
Note: No flowchart is Included since the program multiplies the most significant digit by 10 simply by using the formula lOx = 8x + 2x. Multiplying by 2 requires one arithmetic left shift and multiplying by 8 requires three such shifts. 

###### Source Program:
|LD|HLAOH|:GET MOST SIGNIFICANT DIGIT (MSD)|
|---|---|---|
|LD|A(HU||
|ADD|A.A|;MSD TIMES TWO|
|LD|B.A|:SAVE MSD TIMES TWO|
|ADD|AA|;MSD TIMES FOUR|
|ADD|A.A|;MSD TIMES EIGHT|
|ADD|A.B|:MSD TIMES TEN|
|INC|HL|:POINT TO LEAST SIGNIFICANT DIGIT|
|ADD|A(HU|;ADD TO FORM BINARY EQUIVALENT|
|INC|HL||
|LD
HALT|(HU.A|:STORE BINARY EQUIVALENT|

**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|21|LD|Hl,40H|
|0001|40|||
|0002|00|||
|0003|7E|LD|A(HL)|
|0004|87|ADD|A.A|
|0005|47|LD|B.A|
|0006|87|ADD|A.A|
|0007|87|ADD|A.A|
|0008|80|ADD|A.B|
|0009|23|INC|HL|
|OOOA|86|ADD|A.(HL)|
|OOOB|23|INC|HL|
|OOOC|77|LD|(HU.A|
|OOOD|76|HALT||

BCD entries are converted to binary in order to save on storage and to simplify calculations. However. the conversion may offset some of the advantages of binary storage and arithmetic. 

This program multiplies the BCD digit in memory locatIOn 0040 by ten uSing repeated additions<sup>2</sup> Note that ADD A.A multiplies the contents of the Accumulator by 2. This allows you to multiply the contents of the Accumulator by small decimal numbers In a few instructions. How would you use this procedure to multiply by 167 by 12? by 7? 

BCD numbers reqUire about 20% more storage than do binary numbers. Representing 0 to 999 reqUires 12 bits In BCD form but only 10 bits In binary (since 2<sup>10</sup> = 1024::::: 1000). 

###### Convert Binary Number to ASCII String
**Purpose:** Convert the 8-bit binary number In memory location 0041 to eight ASCII characters (either ASCII 0 or ASCII 1) in memory locatIOns 0042 through 0049 (the most significant bit is in 0042). 

**7-11**

---

<!-- page:287 -->
###### Sample Problem:
(0041) 02 = 11010010 Result: (0042) 31 '1' (0043) 31 '1' (0044) 30 '0' (0045) 31 '1' (0046) 30 '0' (0047) 30 '0' (0048) 31 '1' (0049) 30 '0' 

###### Flowchart:
<!-- Start of picture text -->
Pointer = 41
Data = (Pointer)
Counter = 8
POinter = POinter H
(Pointer! = ASCII 0
Shift Data left one bit
No
(Pointerl =
Counter  = Counter -1 ASCII 1. i.e..
(Pointed + 1
<!-- End of picture text -->

###### Source Program:
LD HL.41 H LD A.(HU :GET DATA LD B,8 :COUNTER = NUMBER OF BITS IN WORD LD CO' :GET ASCII ZERO TO STORE IN STRING CONV: INC HL LD (HU.C :PUT ASCII ZERO IN STRING RLA :IS NEXT 81T OF DATA 1? JR NC.COUNT :YES. MAKE STRING ELEMENT ASCII ONE INC (HU COUNT DJNZ CONV HALT 

**7-12**

---

<!-- page:288 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HL,41H|
|0001|41|||
|0002|00|||
|0003|7E|LD|A.(HU|
|0004|06|LD|B.8|
|0005|08|||
|0006|OE|LD|_CO'_|
|0007|30|||
|0008|23
'CONV:|INC|HL|
|0009|71|LD|(HU.C|
|OOOA|17|RLA||
|OOOB|30|JR|NC.COUNT|
|OOOC|01|||
|OOOD|34|INC|(HL)|
|OOOE|10
COUNT|DJNZ|CONY|
|OOOF|F8|||
|0010|76|HALT||

The ASCII digits form a sequence so ASCII 1 = ASCII 0+ 1. Remember that the Z80 registers have special uses. You should place the loop counter into Register B so that you can use the DJNZ instruction. 

Be careful of the difference between INC HL. which adds one to the 16-blt contents of Register Pair HL. and INC (HL). which adds one to the 8-blt contents of the memory location addressed by Register Pair HL. 

Binary-to-ASCII conversion is necessary when numbers are printed in binary form on an ASCII device. 

The conversion to ASCII simply Involves adding ASCII 0 (hex 30). 

###### PROBLEMS
###### 1) ASCII to Hex
**Purpose:** Convert the contents of memory location 0040 to a hexadeCimal digit and store the result in memory location 0041. Assume that memory location 0040 contains the ASCII representation of a hexadeCimal digit (7 bits with MSB OJ. 

###### Sample Problems:
|a.||(0040)|43|'C'|
|---|---|---|---|---|
||ResuIt:|(0041)|OC||
|b.||(0040)|36|'6'|
||Result:|(0041)|06||

###### 2) Seven-Segment to Decimal
**Purpose:** Convert the contents of memory location OU40 from a seven-segment code to a deCimal number In memory location 0041. If memory location 0040 does not contain a valid seven-segment code. set memory location 0041 to FF (hex). Use the seven-segment table given under the DeCimal to Seven-Segment example and try to match codes. 

**7-13**

---

<!-- page:289 -->
###### Sample Problems:
a. (0040) 4F Resu It: (0041) 03 b (0040) 28 Result: (0041) FF 

###### 3) Decimal to ASCII
**Purpose:** Convert the contents of memory location 0040 from a decimal digit to an ASCII character and store the resu It in memory location 0041. If the number In memory location 0040 is not a deCimal digit. set the contents of memory location 0041 to an ASCII blank character (20 hex!. 

###### Sample Problems:
a. (0040) 07 Result: (0041) 37 _'T_ b. • (0040) 55 Result: (0041) 20 SP 

###### 4) Binary to BCD
**Purpose:** Convert the contents of memory location 0040 to two BCD digits in memory locations 0041 and 0042 (most Significant digit In 0041). The number In memory location 0040 IS unsigned and less than 100. 

###### Sample Problems:
a. (0040) 10 (29 decimal) Result: (0041) 02 (0042) 09 b. (0040) 47 (71 deCimal) Resu It: (0041) 07 (0042) 01 

###### 5) ASCII String to Binary Number
**Purpose:** Convert the eight ASCII characters in memory locations 0042 through 0049 to an B-bit binary number In memory location 0041 (the most Significant bit IS in 0042). Clear memory location 0040 if all the ASCII characters are either ASCII 1 or ASCII 0 and set it to FF otherwise. 

###### Sample Problems:
a. (0042) 31 '1' (0043) 31 '1' (0044) 30 '0' (0045) 31 '1' (0046) 30 '0' (0047) 30 '0' (0048) 31 '1' (0049) 30 '0' Result: (0041) 02 (0040) 00 

b. same as 'a' except: 

(0045) 37 '7' Result: (0040) FF 

**7-14**

---

<!-- page:290 -->
**REFERENCES** 

1. Allison, D.R.. "A Design Philosophy for Microcomputer Architectures," Computer. February 1977. pp. 35-41. This IS an excellent article which we recommend highly. 

2. Other BCD-to-blnary conversion methods are discussed in JA Tabb and M.L. Roginsky, "Microprocessor Algorithms Make BCD-Binary Conversions Super-fast:' EON. January 5, 1977. pp. 46-50 and In J.B. Peatman, Microcomputer-based Design, McGraw-HilL New York, 1977. pp. 400-406. 

**7-15**

---

<!-- page:291 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:292 -->
###### Chapter 8 ARITHMETIC PROBLEMS
Most arithmetic in microprocessor applications consists of multiple-word binary or decimal manipulations. A decimal correction (decimal adjust) or some other means for performing decimal arithmetic is frequently the only arithmetic Instruction provided besides basic addition and subtraction. You must Implement other arithmetic operations with sequences of instructions. 

Multiple-precIsion binary arithmetic requires simple repetitions of the basIc single-word Instructions. The Carry bit transfers Information between words. Add with Carry and Subtract with Carry use the Information from the prevIous arithmetic operations. You must be careful to clear the Carry before operating on the first words (obviously there IS no carry Into or borrow from the least significant bits). 

Decimal arithmetic is a common enough task for microprocessors that most have special instructions for this purpose. These instructions may either perform decimal operations directly or correct the results of binary operations to the proper decimal form. Decimal arithmetic IS essential in such applications as point-of-sale terminals. calculators. check processors. order entry systems. and banking terminals. 

You can implement multiplication and divIsion as series of additions and subtracilons respectively. much as they are done by hand. Double-word operations are necessary since a multiplication produces a result twice as long as the operands. while a division similarly contracts the length of the result. Multiplications and divisions are time-consuming when done In software because of the repeated arithmetiC and shift operations that are necessary. Of course. multiplying or dividing by a power of 2 is simple because such operalions can be implemented with an appropriate number of left or right arithmetiC shifts. 

###### EXAMPLES
###### Multiple-Precision Addition
**Purpose:** Add two multiple-word binary numbers. The length of the numbers (in bytes) is In memory location 0040. the numbers themselves start (least significant bits first) in memory locations 0041 and 0051. respectively. and the sum replaces the number starting in memory location 0041. 

**8-1**

---

<!-- page:293 -->
###### Sample Problem:
<!-- Start of picture text -->
(0040) 04
(0041) C3
(0042) A7
(0043) 58
(0044) 2F
(0051) 88
(0052) 35
(0053) DF
(0054) 14
Result: (0041) 78
(0042) DD
(0043) 3A
(0044) 44
that IS. 2F58A7C3
+ 14DF3588
443ADD78
<!-- End of picture text -->

**Flowchart:** 

<!-- Start of picture text -->
CoUnt
Pointer 1
Pointer 2
Carry
(Pointer 1) =
(Pointer 1) t
(Pointer 2) +
ll-_-.;c;;arrv;.;.__..1 (This step also produces a new Carry)
Pointer 1 =  Pointer 1
+ 1
POInter 2 =  Pointer 2
+ 1
Count = Cnunt - 1
<!-- End of picture text -->

**8-2**

---

<!-- page:294 -->
###### Source Program:
LD HLAOH ;COUNT = LENGTH OF STRINGS (IN BYTES) LD B.(HU INC HL ;POINTER 1 = FIRST WORD OF STRING 1 LD DE.51H ;POINTER 2 = FIRST WORD OF STRING 2 AND A ;CLEAR CARRY TO START ADDW: LD A.(DE) ;GET WORD FROM STRING 2 ADC A.(HU ;ADD WORD FROM STRING 1 LD (HU.A ;STORE RESULT IN STRING 1 INC DE INC HL DJNZ ADDW HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|21||LD|HL.40H|
|0001|40||||
|0002|00||||
|0003|46||LD|B.(HU|
|0004|23||INC|HL|
|0005|11||LD|DE.51H|
|0006|51||||
|0007|00||||
|0008|A7||AND|A|
|0009|lA|ADDW;|LD|A.(DE)|
|OOOA|8E||ADC|A.(HL)|
|OOOB|77||LD|(HU.A|
|OOOC|13||INC|DE|
|OOOD|23||INC|HL|
|OOOE|10||DJNZ|ADDW|
|OOOF|F9||||
|0010|76||HALT||

The relative address for DJNZ ADDW IS: 

09 09 -10 +FO f.'9 

The Instruction AND A is used to clear the Carry bit. Any other logical operation would have the same effect. The Carry must be cleared. since there is no carry Involved in the addition of the least significant bytes. 

The instruction ADC. Add with Carry. includes the Carry from the previous words In the addition.ADC IS the only Instruction In the loop that affects the Carry Remember that neither INC nor DJNZ does. 

Both the pOinter In Register Pair DE and the one in HL must be updated during each Iteration. 

**8-3**

---

<!-- page:295 -->
This procedure can add binary numbers of up to 256 bytes In length. Note that the ten binary bits correspond to three decimal digits. since 2<sup>10</sup> = 1024 = 1000. So. you can calculate the number of bits required to give a certain accuracy in decimal digits. For example. ten decimal digit accuracy requires: 

**DECIMAL ACCURACY IN BINARY** 

(10 digits)." "x ( **-3** 10d'"bitS) = 33 bits Iglts 

If we were only transferring the data from one place In memory to another and not also processing it. we could use the ZBO's powerfu I block transfer instruction LDIR. This single instruction moves a byte of data from the address In HL to the addre"ss in 

**BLOCK TRANSFER INSTRUCTIONS** 

DE. increments the pOinters in HL and DE. and decrements the byte counter in Be. It repeats the move operation until BC is decremented to zero. LDI is the same instruction without the repetition factor: LDD and LDDR are non-repeated and repeated moves. respectively. that decrement the pointers rather than incrementing them. 

A program to transfer a fixed number of bytes (LENGTH) from one place in memory (starting at PTR1) to another place in memory (starting at PTR2) IS the following. 

###### Block Move
**Purpose:** Move a block of data BC characters long from the address In HL to the address In DE. 

###### Sample Problem:
(HL) 40 (DE) 50 (BC) 3 (0040) 31 (0041) 32 (0042) 33 (0050) 0 (0051) 0 (0052) 0 Result: (0050) 31 (0051) 32 (0052) 33 

###### Source Program:
LD BC.LENGTH :COUNT = LENGTH OF TRANSFER (IN BYTES) LD HL.PTR1 :POINTER 1 = START OF DATA SOURCE AREA LD DE.PTR2 :POINTER 2 = START OF DATA DESTINATION . AREA LDIR HALT 

**8-4**

---

<!-- page:296 -->
###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|clion
onic)|
|---|---|---|---|
|0000
0001|01|LD|BC.LENGTH|
|0002|LENGTH|||
|0003
0004|21|LD|HL.PTRl|
|0005|PTRl|||
|0006|11|LD|DE.PTR2|
|0007||||
|0008|PTR2|||
|0009|ED|LDIR||
|OOOA|BO|||
|OOOB|76|HALT||

Try to Implement the same program without the LDIR instruction. How many bytes of memory and clock cycles does It require each way? 

###### Decimal Addition
**Purpose:** Add two multiple-word decimal (BCD) numbers. The length of the numbers is in memory location 0040. the numbers themselves start (least significant bits first! In memory locations 0041 and 0051. respectively. and the sum replaces the number starting in memory location 0041. 

###### Sample Problem:
(0040) 04 (0041) 85 (0042) 19 (0043) 70 (0044) 36 (0051) 59 (0052) 34 (0053) 66 (0054) 12 Result: (0041) 44 (0042) 54 (0043) 36 (0044) 49 that is. 36701985 +12663459 49365444 

**8-5**

---

<!-- page:297 -->
**Flowchart:** 

<!-- Start of picture text -->
Count 140)
Pointer 1 41
POInter 2 51
Carry 0
Pointer 1 =
(PoInter 11 +
(Pointer 2) +
Carry +
Decimal correction (This step also produces a new Carry'
Pointer 1 =
POinter 1 + 1
Pointer 2 =
Pointer 2 + 1
Count = Count - 1
<!-- End of picture text -->

###### Source Program:
||LD
LD|HLAOH
B.(HL)|:COUNT = LENGTH OF STRINGS (IN BYTESI|
|---|---|---|---|
||INC|HL|:POINTER 1 = FIRST WORD OF STRING 1|
||LD|DE.51H|:POINTER 2 = FIRST WORD OF STRING 2|
||AND|A|:CLEAR CARRY TO START|
|DECAD|LD|A(DE)|:GET 2 DECIMAL DIGITS FROM STRING 2|
||ADC|A.(HL)|:ADD PAIR OF DIGITS FROM STRING 1|
||DAA||:MAKE ADDITION DECIMAL|
||LD
INC|(HL).A
DE|:STORE RESULT IN STRING 1|
||INC|HL||
||DJNZ
HALT|DECAD||

**8-6**

---

<!-- page:298 -->
**Object Program:** 

|Memory Address
Memory Contents
(Hex)
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|
|0000
21|LD|HLAOH|
|0001
40|||
|0002
00|||
|0003
46|LD|B,(HL)|
|0004
23|INC|HL|
|0005
11|LD|DE.51H|
|0006
51|||
|0007
00|||
|OOOB
A7|AND|A|
|0009
lA
DECAD:|LD|A,(DE)|
|OOOA
SE|ADC|A,(HL)|
|OOOB
27|DAA||
|OOOC
77|LD|(HL),A|
|0000
13|INC|DE|
|OOOE
23|INC|HL|
|OOOF
10|DJNZ|DECAD|
|0010
FS|||
|0011
76|HALT||
|cimal Adjust instruction (DAA) uses the Carry (C) a|nd Half|**~~r~~DECIMAL**|
|H) bits to correct the following situations:||**ADJUST**|

The Decimal Adjust instruction (DAA) uses the Carry (C) and Half Carry (H) bits to correct the following situations: 

- 1 The sum of two digits IS between 10 and 15, inclUSive. In this case, SIX must be added to the sum to give the right result. I.e. 

0101 (5) + 1000 (S) 1101 (D) + 0110 0001 0011 (BCD 13, which IS correctl 

- 2) The sum of two digits IS 16 or more. In this case the result IS a proper BCD number but SIX less than It should be, I.e. 

1000 (S) + 1001 (9) 0001 0001 (BCD 11) + 0110 0001 0111 (BCD 17. which IS correctl 

Six must be added in both situations. However, case 1 can be recognized by the fact that the sum IS not a BCD digit. It IS between 10 and 15 (or A and F hexadecimal). Case 2 can be recognized only by the fact that the Carry (most Significant digltl or Half Carry (least Significant digit) has been set to 1, since the result is a valid BCD number. DAA is the only instruction that uses the Half Carry. Note that DAA operates only on the Accumulator. 

The zao microprocessor also has a flag that distinguishes between Add Instructions (ADD. ADC) and Subtract instructions (SUB, SBC). This flag, called the Add/Subtract flag or N flag, IS 

**ADD/SUBTRACT FLAG** 

cleared by all Add instructions and set by all Subtract Instructions. The sole use of this flag IS to allow the DAA instructIOn to correctly change binary addition Into BCD addition and binary subtraction into BCD subtraction. The SOSO and SOS5 microprocessors do not have an N flag, and so their DAA Instructions operate properly only after addition. 

**8-7**

---

<!-- page:299 -->
DAA can be used only after instructions that place their result into the Accumulator and that properly affect the Carry. Half-Carry. and Add/Subtract flags. Thus. you cannot use DAA after INC (since INC does not affect the Carry!. DEC. or any of the double-word instructions that place their results into the Index registers or Register Pair HL. 

ThiS procedure can add deCimal (BCD) numbers of any length. **ACCURACY IN** Here four binary bits are required for each decimal digit. so ten- **BINARY AND** digit accuracy requires: **_"-_ BCD** **_OJ_** 

10 x 4 = 40 bits 

as opposed to 33 bits In the binary case. ThiS IS essentially fiye 8-bit words Instead of four. The deCimal procedure also takes a little longer per word because of the extra DAA instruction. 

###### 8-Bit Binary Multiplication
**Purpose:** Multiply the 8-bit unsigned number In memory location 0040 by the 8-bit unsigned number In memory location 0041. Place the eight least significant bits of the result Into memory location 0042 and the eight most Significant bits into memory location 0043. 

###### Sample Problems:
a. (0040) 03 (0041) 05 Result: (0042) OF (0043) 00 or In deCimal 3 x 5 = 15 ~ ~04m 6F (0041) 61 Result: (0042) OF (0043) 2A or 111 x 97 = 10.767 

You can perform multiplication on a computer In the same way that you do long multiplication by hand. Since the numbers are binary. the only problem IS whether to multiply by 0 or 1; multiplying by zero obViously gives zero as a result. while multiplying by one produces the same number that you started with (the multiplicand). So, each step In a binary multiplication can be reduced to the following operation. 

If the current bit in the multiplier IS 1. add the multiplicand to the partial product. 

**-------. MULTIPLICATION ALGORITHM** 

The only remaining problem IS to ensure that you line everything up correctly each lime. The following operations perform thiS task. 

1) Shift multiplier left one bit so that the bit to be examined is placed Into the Carry. 

2) Shift product left one bit so that the next addition is lined up correctly. 

The complete process for binary mu Itiplicatlon is as follows: 1 

Step 1 - InitializatIOn 

Product = 0 Counter = 8 

Step 2 - Shift Product so as to line up properly Product = 2 x Product (LSB = 0) 

Step 3 - Shift Multiplier so bit goes to Carry Multiplier = 2 x MUltiplier 

**8-8**

---

<!-- page:300 -->
Step 4 - Add Multiplicand to Product if Carry IS 1 

If Carry = 1. Product = Product + Multiplicand 

Step 5 - Decrement Counter and check for zero Counter = Counter - 1 

**If** Counter _=I_ 0 go to Step 2 

In the case of Sample Problem b. where the multiplier is 61 (hex) and the multiplicand is 6F (hex) the process works as follows: 

Initialization: 

|Product|0000|
|---|---|
|Multiplier|61|
|Multiplicand|6F|
|Counter
ration of steps 2-5:|08|
|Product|0000|
|Multiplier|C2|
|Multiplicand|6F|
|Counter|07|
|Carry from Multiplier|0|

After first Iteration of steps 2-5: 

After second Iteration: 

|Product|006F|
|---|---|
|Multiplier|84|
|Mu Itiplicand|6F|
|Counter|06|
|Carry from Multiplier|1|

After third iteration: 

|P|roduct|0140|
|---|---|---|
|Mu|ltiplier|08|
|Multip|licand|6F|
|C|ounter|05|
|Carry from Mu|ltiplier|1|

After fourth Iteration: 

|Product|029A|
|---|---|
|Multiplier|10|
|Multiplicand|6F|
|Counter|04|
|Carry from Multiplier|0|

After fifth Iteration: 

|P|roduct|0534|
|---|---|---|
|Mu|ltiplier|20|
|Multip
C|licand
ounter|6F
03|
|Carry from Mu|ltiplier|0|

After sixth iteration: 

|Product|OA68|
|---|---|
|Multiplier|40|
|Multiplicand|6F|
|Counter|02|
|Carry from Multiplier|0|

|**8-9**|
|---|

---

<!-- page:301 -->
After seventh iteration: 

||Product|1400|
|---|---|---|
||Multiplier|80|
|M|ultiplicand|6F|
||Counter|01|
|Carry from|Multiplier|o|

After eighth Iteration: 

|Product|2AOF|
|---|---|
|Multiplier|00|
|Multiplicand|6F|
|Counter|00|
|Carry from Multiplier|1|

**Flowchart:** 

<!-- Start of picture text -->
Multiplicand (40l
Multiplier (41l
Product 0
Count 8
<!-- End of picture text -->

<!-- Start of picture text -->
Product = 2  x Product
(Shift left 1 bill
Multiplier =2xMultlplier
IShift left 1 bill
Product =
Product +
Multiplicand
Count == Count - 1
No
142 and 43l =
Product
<!-- End of picture text -->

<!-- Start of picture text -->
8-10
<!-- End of picture text -->

---

<!-- page:302 -->
###### Source Program:
||LD
LD|HLAOH
E.(HL)|:GET MULTIPLICAND|
|---|---|---|---|
||LD|0.0|:EXTEND TO 16 BITS|
||INC|HL||
||LD|A.(HL)|:GET MULTIPLIER|
||LD|HL.O|:PRODUCT = ZERO|
||LD|B.8|:COUNT = BIT LENGTH OF MULTIPLIER|
|MULT|ADD|HL.HL|:SHIFT PRODUCT LEFT 1 BIT|
||RLA||;SHIFT MULTIPLIER LEFT 1 BIT|
||JR|NC.CHCNT|:IS CARRY FROM MULTIPLIER 17|
||ADD|HL.DE|:YES. ADD MULTIPLICAND TO PRODUCT|
|CHCNT|DJNZ|MULT||
||LD
HALT|(42HLHL|;SAVE PRODUCT IN MEMORY|

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|21|LD|HL.40H|
|0001|40|||
|0002|00|||
|0003|5E|LD|E.(HL)|
|0004|16|LD|0.0|
|0005|00|||
|0006|23|INC|HL|
|0007|7E|LD|A.(HL)|
|0008|21|LD|HL.O|
|0009|00|||
|OOOA|00|||
|OOOB|06|LD|B.8|
|OOOC|08|||
|0000|29
MULT|ADD|HL.HL|
|OOOE|17|RLA||
|OOOF|30|JR|NC.CHCNT|
|0010|01|||
|0011|19|ADD|HL.DE|
|0012|10
CHCNT|DJNZ|MULT|
|0013|F9|||
|0014|22|LD|(42HI.HL|
|0015|42|||
|0016|00|||
|0017|76|HALT||

Note that the multiplicand must be extended to 16 bits by clearing Register 0 so that It can be added to the product using the ADD HL.DE instruction. 

The Instruction ADD HUHL acts as a 16-blt logical left shift for the 16-blt product. 

In this program. the Z80 16-blt instructions handle data rather than addresses. LD HL.O is used to initialize the product; ADD HL.HL to perform a 16-bit logical left shift: ADD HL.DE to add the multiplicand to the partial product; and LD (42HI.HL to store the result in memory. You must be careful to extend 8-blt quantities (like the multiplicand In this example) to 16 bits. Note that you cannot use the 16-blt facililles simultaneously for addreSSing and data manipulation. However. if you have no other'need for the alternate registers. you could save the old contents of the regular registers there and restore 

**8-11**

---

<!-- page:303 -->
them afterward using the EXX instruction. This instruction exchanges the contents of Register Pairs BC. DE. and HL with the contents of their alternate counterparts in just four clock cycles. 

Besides its obvious use in calculators and point-of-sale terminals. multiplication is a key part of almost all signal processing and control algorithms. The speed at which multiplications can be performed determines the usefulness of a CPU in process control. signal detection. and signal analysis. 

The algonthm takes between 390 and 440 clock cycles to multiply on a _Z80_ microprocessor. The precise time depends on the number of one bits in the mUltiplier. Other algorithms may be able to reduce the average execution time somewhat but 400 clock cycles will still be a typical execution time for a software muItiplication<sup>2</sup> 

###### 8-Bit Binary Division
**Purpose:** Divide the 16-bit unSigned number in memory locations 0040 and 0041 (most significant bits In 0041) by the 8-blt unsigned number In memory location 0042. The numbers are normalized so that 1) the most significant bits of both the dividend and the diVisor are zero and 2) the number in memory location 0042 IS greater than the number in memory location 0041. i.e.. the quotient is an 8-blt number. Store the quotient in memory location 0043 and the remainder in location 0044. 

###### Sample Problems:
a. (0040) 40 (64 decimal) (0041) 00 (0042) 08 Result (0043) = 08 (0044) =00 I.e.. 64/8 = 8 b. (0040) 6D (12.909 decimal! (0041) 32 (0042) 47 (71 decimal! Result (0043) = B5 (181 decimal) (0044) = 3A (58 decimal! I.e.. 12.909/71 = 181 with a remainder of 58 

You can perform division on the computer lust like you would perform diVISion with pen and paper. i.e.. using trial subtractions. Since the numbers are binary. the only question IS whether the bit 

In the quotient IS 0 or 1. I.e.. whether or not the divisor can be subtracted from what is left of the dividend. Each step in a binary division can be reduced to the following operation: 

If the diVisor can be SUbtracted from the eight 

most Significant bits of the diVidend Without a borrow. the corresponding bit in the quotient IS 1. otherwise it IS O. 

The only remaining problem is to line up the diVidend and quotient properly. You can do this by shifting the dividend and quotient logically left one bit before each tnal subtraction. The diVidend and quotient can share a 16-bit register. since the procedure clears one bit of the diVidend at the same time as It determines one bit of the quotient. 

**8-12**

---

<!-- page:304 -->
The complete process for binary division is: 

Step 1 - Initialization: Quotient = 0 Counter = 8 

Step 2 - Shift Dividend and Quotient so as to line up properly: Dividend = 2 x Quotient Quotient = 2 x Quotient 

Step 3 - Perform trial Subtraction. If no Borrow add 1 to Quotient: If 8 MSBs of Dividend> Divisor then MSBs of Dividend = MSBs of Dividend - Divisor Quotient = Quotient + 1 

Step 4 - Decrement counter and check for zero: Counter = Counter - 1 if Cou nter ;b O. go to Step 2 Remainder = 8 MSBs of Dividend 

In the case of sample problem b. where the dividend is 3260 (hex) and the divisor IS 47 (hex). the process works as follows: 

Initialization: 

|DiVidend
3260|
|---|
|Divisor
47|
|Quotient
00
Counter
00|

After first iteration of Steps 2 - 4: (Note that the diVidend is shifted prior to the trial subtraction) 

|Dividend
1
Divisor|DDA
47|
|---|---|
|Quotient
Counter|01
07|

After second iteration of Steps 2 - 4: 

|Dividend
DiVisor
Quotient
Counter|3BB4
47
02
06|
|---|---|

After third Iteration: 

|DiVidend
DiVisor|3068
47|
|---|---|
|Quotient
Counter|05
05|

After fourth iteration: 

|Dividend
1900
Divisor
47|
|---|
|Quotient
OB
Counter
04|

After fifth Iteration: 

|Dividend
Divisor|33AO
47|
|---|---|
|Quotient
Counter|16
03|

**8-13**

---

<!-- page:305 -->
After sixth iteration: 

||Dividend|2040|
|---|---|---|
||Divisor|47|
||Quotient|2D|
||Counter|02|
|After seventh iteration:|||
||Dividend|4080|
||Divisor|47|
||Quotient|5A|
||Counter|01|
|After eighth Iteration:|Dividend|3AOO|
||Divisor|47|
||Quotient|B5|
||Counter|00|

After eighth Iteration: 

So the quotient IS B5 and the remainder IS 3A. 

The MSBs of dividend and divisor are assumed to be zero so as to simplify calculations (the shift prior to the trial subtraction would otherwise place the MSB of the dividend In the Carry). Problems that are not In this form must be simplified by removing parts of the quotient that would overflow an 8-blt word. For example: 

The last problem IS now In the proper form. An extra divIsion may be necessary. 

**8-14**

---

<!-- page:306 -->
###### Flowchart:
<!-- Start of picture text -->
Dividend =
(40 and 411
Divisor (42)
Count 8
Quotient = 0
8 MSBs of
Dividend = 8 MSBs
of Dividend - Divisor
Quotient =QuQtient + 1
Count = Count - 1
No
(43l = Quotient
(44l = 8 MSBs of
Dividend
<!-- End of picture text -->

###### Source Program:
||LD
LD
LD|HL.(40Hl
A,(42Hl
C.A|;GET DIVIDEND
:GET DIVISOR|
|---|---|---|---|
||LD|B.8|;COUNT = NUMBER OF BITS IN DIVISOR|
|DIV:|ADD|HL.HL|;SHIFT DIVIDEND. QUOTIENT LEFT 1BIT|
||LD
SUB|A.H
C|;CAN DIVISOR BE SUBTRACTED?|
||JR|C.CNT|:NO. GO TO NEXT STEP|
||LD|H,A|:YES, SUBTRACT DIVISOR FROM DIVIDEND|
||INC|L|:ADD 1TO QUOTIENT|
|CNT|DJNZ|DIV||
||LD
HALT|(43Hl.HL|;SAVE QUOTIENT. REMAINDER IN MEMORY|

**8-15**

---

<!-- page:307 -->
~~---~._--- 

**Object Program:** 

|Memorv Address
(Hex)|Memorv Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|0000|2A||LD|HL.(40H)|
|0001|40||||
|0002|00||||
|0003|3A||LD|A,(42H)|
|0004|42||||
|0005|00||||
|0006|4F||LD|C,A|
|0007|06||LD|B,8|
|0008|08||||
|0009|29|DIV:|ADD|HL,HL|
|OOOA|7C||LD|A,H|
|OOOB|91||SUB|C|
|OOOC|38||JR|C,CNT|
|0000|02||||
|OOOE|67||LD|H,A|
|OOOF|2C||INC|L|
|0010|10|CNT:|DJNZ|_DIV_|
|0011|F7||||
|0012|22||LD|(43Hl,HL|
|0013|43||||
|0014|00||||
|0015|76||HALT||

Register Pair HL holds both the dividend and the quotient. The quotient simply replaces the dividend in Register L as the dividend is shifted left logically. 

For longer division problems, you could use the instruction SBC HL which subtracts the contents of a register pair and the contents of the Carry from the contents of Register Pair HL. 

The instruction INC L sets the least significant bit of the quotient to 1. since ADD HL,HL has previously cleared that bit. 

Division is necessary In calculators, terminals, communications error checking, control algorithms, and many other applications. 

This algorithm takes between 400 and 430 clock cycles to divide on a Z80 microprocessor. The precise time depends on the number of one bits in the quotient. Other algorithms may reduce the average execution time somewhat. but 400 clock cycles will still be typical for a software divIsion. Some of the references listed at the end of this chapter discuss faster methods for implementing division. 

**8-16**

---

<!-- page:308 -->
###### Self-Checking Numbers Double Add Double Mod 10
**Purpose:** Calculate a checksum digit from a string of BCD digits. The length of the string of digits (number of words) is in memory location 0041, the string of digits (2 BCD digits to a word) starts in memory location 0042. Calculate the checksum digit by the Double Add Double Mod 10 technique<sup>3</sup> and store it in memory location 0040. 

The Double Add Double Mod 10 technique works as follows: 

- 1) Clear the checksum to start. 

**SELF-CHECKING NUMBERS** 

- 2) Multiply the leading digit by two and add the result to the checksum. 

- 3) Add the next digit to the checksum. 

- 4) Continue the alternating process until you have used all the digits. 

- 5) The least significant digit of the checksum IS the self-checking digit. 

Self-checking digits are commonlv added to Identification numbers on credit cards. inventory tags, luggage, parcels. etc .. when they are handled by computerized systems. They may also be used in routing messages. identifying files, and other applications. The purpose of the digits is to minimize entry errors such as transposing digits (69 instead of 961. shifting digits (7260 Instead of 37261. missing digits by one (65 instead of 641. etc. You can check the self-checking number automatically for correctness upon entry and can eliminate many errors immediately. 

The analysis of self-checking methods is qUite complex. For example, a plain checksum will not find transposition errors (4 + 9 = 9 + 4). The Double Add Double algOrithm will find Simple transpOSition errors (2 x 4 + 9 = 17 '" 2 x 9 + 4); but will miss some errors, such as transpositions across even numbers of digits (367 Instead of 763). However. thiS method will find many common errors! The value of a method depends on what errors it will detect and on the probability of particular errors in an application. 

For example, if the string of digits IS 

549321 

the result will be: 

Checksum 5 x 2 + 4 + 9 x 2 + 3 + 2 x 2 + 1 = 40 Se!f-checklng digit 0 (least significant digit of a checksum) 

Note that an erroneous entry like 543921 would produce a different self-checking digit (41. but erroneous entries like 049321 or 945321 would not be detected. 

###### Sample Problems:
a. (0041) 03 (0042) 36 (0043) 68 (0044) 51 Result: Checksum = 3 x 2 + 6 + 6 x 2 + 8 + 5 x 2 + 1 = 43 (0040) 03 b. (0041) 04 (0042) 50 (0043) 29 (0044) 16 (0045) B3 

Result: Checksum = 5 x 2 + 0 + 2 x 2 + 9 + 1 x 2 + 6 + 8 x 2 + 3 = 50 (0040) = 00 

**8-17**

---

<!-- page:309 -->
**Flowchart:** 

<!-- Start of picture text -->
Checksum 0
Count (41)
Pointer 42
<!-- End of picture text -->

<!-- Start of picture text -->
POinter = POinter +  1
Count = Count - 1
<!-- End of picture text -->

(40) = Checksum AND 000011116 

**8-18**

---

<!-- page:310 -->
|**Source **|**Program:**|||
|---|---|---|---|
||LD|A,(41H)|;COUNT = LENGTH OF STRING IN BYTES|
||LD|B.A||
||LD|C.O|;CHECKSUM = 0|
||LD|HL,42H|;POINT TO START OF STRING OF DIGITS|
|CHDIG.|LD|A.(HU|;GET TWO BCD DIGITS FROM STRING
|
||LD|D.A|;SAVE COpy|
||RRA
RRA||;GET MSD BY SHIFTING AND MASKING|
||RRA|||
||RRA|||
||AND|00001111B||
||ADD|A.A|;DOUBLE MSD|
||DAA||;MAKE DOUBLED MSD DECIMAL|
||ADD|A.C|;ADD DOUBLED MSD TO CHECKSUM|
||DAA||;KEEP CHECKSUM DECIMAL|
||LD|C,A||
||LD|A.D|;GET LEAST SIGNIFICANT DIGIT|
||AND|00001111B|;(MASK OUT MSD)|
||ADD|A.C|;ADD LSD TO CHECKSUM|
||DAA||;KEEP CHECKSUM DECIMAL|
||LD|C.A||
||INC|HL||
||DJNZ|CHDIG||
||AND|00001111B|;MASK OFF SELF-CHECKING DIGIT|
||LD
HALT|(40Hl.A|;SAVE SELF-CHECKING DIGIT|

**8-19**

---

<!-- page:311 -->
**Object Program'** 

|Memory Address|Memorv Contents
|Instruc
|tion
|
|---|---|---|---|
|(Hex)|(Hex)|(Mnem|onic)|
|0000|3A|LD|A.(41H)|
|0001|41|||
|0002|00|||
|0003|47|LD|8.A
|
|0004|OE|LD|C.O|
|0005|00|||
|0006|21|LD|HL.42H|
|0007|42|||
|0008|00|||
|0009|7E
CHDIG:|LD|A(HU|
|OOOA|57|LD|D.A|
|0008|1F|RRA||
|OOOC|1F|RRA||
|0000|1F|RRA||
|OOOE|1F|RRA||
|OOOF|E6|AND|000011118|
|0010|OF|||
|0011|87|ADD|A.A|
|0012|27|DAA||
|0013|81|ADD|AC|
|0014|27|DAA||
|0015|4F|LD|C.A|
|0016|7A|LD|A.D|
|0017|E6|AND|000011118|
|0018|OF|||
|0019|81|ADD|A.C|
|001A|27|DAA||
|0018|4F|LD|C.A|
|001C|23|INC|HL|
|0010|10|DJNZ|CHDIG|
|001E|EA|||
|001F|E6|AND|000011118|
|0020|OF|||
|0021|32|LD|(40H),A|
|0022|40|||
|0023|00|||
|0024|76|HALT||

The digits are removed by shifting and masking. Four right shifts are needed to separate out the most significant digit. 

A decimal adjust (DAA) must follow each addition to produce the proper decimal result. A single DAA after a series of additions will not work (try ItO. Remember that DAA works only on the Accumulator. 

There IS no problem with carries from the deCimal sum. since the procedure uses only the least Significant digit of the checksum anyway. 

**8-20**

---

<!-- page:312 -->
An alternative (and superior) approach IS to use the Z80 decimal shift instruction RLD. This instruction IS a 4-blt shift that moves the contents of the four least significant 

**DECIMAL SHIFT INSTRUCTIONS** 

bits of the memory location addressed by HL Into the four most significant bits of that location. the previous contents of the four most significant bits of that location Into the four least significant bits of the Accumulator. and the previous contents of the four least significant bits of the Accumulator Into the four least significant bits of the memory location. Thus. RLD not only moves a single digit to the Accumulator. but it also shifts the next digit so that it can be moved to the Accumulator with the next RLD. Figure 8-1 shows an example of how RLD works; RRD is the same instruction except that the shift is right instead of left. 

The Double Add Double Mod 10 algorithm can be implemented as follows uSing RLD: 

###### Source Program:
||LD|A.(41Hl|;COUNT =LENGTH OF STRINGS (IN BYTES)|
|---|---|---|---|
||LD|B.A||
||LD|C.O|;CHECKSUM = 0|
||LD|HL,42H|;POINT TO START OF STRING OF DIGITS
|
|CHDIG;|SUB|A|;CLEAR MSD
|
||RLD||;GET MSD FROM STRING|
||ADD|A.A|;DOUBLE MSD|
||DAA||;MAKE DOUBLED MSD DECIMAL|
||ADD|A.C|;ADD DOUBLED MSD TO CHECKSUM|
||DAA||;KEEP CHECKSUM DECIMAL|
||LD|C.A||
||SUB|A|;CLEAR MSD|
||RLD||;GET LSD FROM STRING|
||ADD|A.C|;ADD LSD TO CHECKSUM|
||DAA||;KEEP CHECKSUM DECIMAL|
||LD|C.A||
||INC|HL||
||DJNZ|CHDIG||
||AND|00001111B|;MASK OFF SELF-CHECKING DIGIT|
||LD
HALT|(40H),A|;SAVE SELF-CHECKING DIGIT|

8-21

---

<!-- page:313 -->
**Object Program:** 

|Memorv Address
(Hex)|Memorv Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|3A||LD|A.(41H)|
|0001|41||||
|0002|00||||
|0003|47||LD|B.A|
|0004|OE||LD|C.O|
|0005|00||||
|0006|21||LD|HL42H|
|0007|42||||
|0008|00||||
|0009|97|CHDIG:|SUB|A|
|OOOA|ED||RLD||
|OOOB.|6F||||
|OOOC|87||ADD|A.A|
|OOOD|27||DAA||
|OOOE|81||ADD|A.C|
|OOOF|27||DAA||
|0010|4F||LD|C.A|
|0011
|97||SUB|A|
|0012|ED||RLD||
|0013|6F||||
|0014|81||ADD|A,C|
|0015|27||DAA||
|0016|4F||LD|C.A|
|0017|23||INC|HL|
|0018|10||DJNZ|CHDIG|
|0019|EF||||
|001A|E6||AND|00001111B|
|001B|OF||||
|001C|32||LD|(40H),A|
|0010|40||||
|001E|00||||
|001F|76||HALT||

We could Improve this program even further (it is already shorter than the prevIous version), Since we are dropping the most significant digit at the end anyway. there is no reason to clear it out each time with the SUB A instruction, 

**8-22**

---

<!-- page:314 -->
<!-- Start of picture text -->
Initial Conditions
{HLI =4000
{AI =7F
{4oool = 12
After ALD
{AI =71
{40001 =2F
Before After
Accumulator Memorv Accumuiator Memory
~ Rit2 fF<1 [E]
~/I
' , , I I I L
, ............"
High-order bit = 0,  ~::~: : ..: .. "1- 1 Non-zero result,
4 ones, set PIG to 1 set2toO
After AAD
{AI =72
{4oool = F
Before After
Accumulator Memory Accumulator Memorv
I I rn
-
- I
High-order bit = O. set S to 0 ....I---------...J
4 ones, set P/0 to 1
<!-- End of picture text -->

Figure 8-1. Examples of the Z80 Digit Shifts 

<!-- Start of picture text -->
double a decimal number (in the Accumulatod by DOUBLING
to Itself and then performing a decimal correction, AND HALVING
BINARY
NUMBERS
ADD A ;DOU8LE NUM8ER
DAA ;AND MAKE RESULT DECIMAL
<!-- End of picture text -->

You can double a decimal number (in the Accumulatod by adding It to Itself and then performing a decimal correction, I.e., 

Remember that the Accumulator can hold only valid decimal digits in the range 0~99. You cannot use SLA A (Shift Left ArithmetiC AI because that instruction always clears the Half-Carry (only Add and Subtract instructions set H properly). 

You can divide a decimal number by two simply by shifling it right logically and then subtracting three from any digit that is eight or larger (since 10 BCD IS 16 binary). The following program divides a decimal number In memory location 0040 by two and places the result Into memory location 0041. 

**8-23**

---

<!-- page:315 -->
LD A. (40Hl GET DECIMAL NUMBER SRL A DIVIDE BY 2 IN BINARY BIT 3,A IS LEAST SIGNIFICANT DIGIT 8 OR MORE? JR Z.DONE SUB 3 :YES. SUBTRACT 3 FOR DECIMAL CORRECTION DONE: LD (41H),A :STORE NUMBER DIVIDED BY 2 HALT 

Try this program and the method on the decimal numbers 28, 30, and 37 Do you understand why It works? 

Rounding is simple whether the numbers are binary or decimal. A binary number can be rounded as follows: 

If the most significant bit to be dropped IS 1, add 1 to the remaining bits. Otherwise. leave the remaining bits alone. 

This rule works because 1 is halfway between 0 and 10 in binary, much as 5 IS halfway in decimal (note that 0.5 decimal = 0.1 binary). 

So, the following program will round a 16-blt number in memory locations **0040** and 0041 (MSBs in 0041) to an 8-bit number in memory location 0041. 

LD HLAOH BIT 7,(HU :IS MSB OF EXTRA BYTE 1? JR Z.DONE INC HL ;NO. ROUND UP INC (HU DONE, HALT 

If the number IS longer than 16 bits. the rounding must npple through the other bytes as needed. 

Decimal rounding IS a bit more difficult because the crossover POint IS now BCD 50 and the rounding must produce a decimal result. The rule IS: 

If the most Significant digit IS to be dropped 

IS 5 or more, add 1 to the remaining digits. 

The following program will round a 4-digit BCD number in memory locatiOns 0040 and 0041 (MSBs in 0041) to a 2-diglt BCD number in memory locatiOn 0041. 

LD HL.40H LD A.(HU :IS BYTE TO BE DROPPED 50 OR MORE? CP 50H JR C,DONE INC HL :YES. ROUND MSB'S UP LD A.(HU ADD A.1 DAA :KEEP DIGITS DECIMAL LD (HU,A DONE, HALT 

Remember that the DAA instruction works only on numbers in the Accumulator. In this case, we could round with the instruction INC A. since we know that the Carry IS zero (Why? - remember the JR instruction). Normally, we need the sequence ADD A,l followed by DAA. since INC A does not affect the Carry. 

**8-24**

---

<!-- page:316 -->
Very often when performing multibyte twos complement signed arithmetic. it is necessary to propagate the sign bit through the high-order bytes. This operation can be performed 

**SIGN PROPAGATION** 

in a straightforward manner if. as is usually the case. the sign is in the Carry. The SSC A.A Instruction has the effect of propagating the state of the Carry throughout a word. Since A-A always equals O. SSC A.A IS equivalent to subtracting the Carry from 0 and can Yield only the values 0 and FFH. 

###### PROBLEMS
###### 1) Multiple-Precision Subtraction
**Purpose:** Subtract one multiple-word number from another. The length of the numbers is In memory location 0040. the numbers themselves start (least significant bits first) in memory locations 0041 and 0051. respectively. and the difference replaces the number starting in memory location 0041. Subtract the number starting in 0051 from the one starting In 0041. 

###### Sample Problem:
(0040) 04 (0041) C3 (0042) A7 (00431 58 (00441 2F (0051) 88 (00521 35 (0053) DF (0054) 14 Result: (0041) 08 (0042) 72 (0043) 7C (0044) 1A that IS. 2F5SA7C3 14DF35S8 1A7C7208 

###### 2) Decimal Subtraction
**Purpose:** Subtract one multiple-word decimal (SCDI number from another. The length 

of the numbers IS in memory location 0040. the numbers themselves start (least significant bits first) in memory locations 0041 and 0051. respectively. and the difference replaces the number starting in memory location 0041. Subtract the number starting In 0051 from the one starting In 0041. 

###### Sample Problem:
(0040) 04 (0041) 85 (0042) 19 (0043) 70 (00441 36 (0051) 59 (0052) 34 (0053) 66 (0054) 12 

**8-25**

---

<!-- page:317 -->
<!-- Start of picture text -->
Result: (0041) 26
(0042) 85
(0043) 03
(0044) 24
that IS, 36701985
12663459
24038526
<!-- End of picture text -->

###### 3) 8-Bit by 16-Bit Binary Multiplication
**Purpose:** Mu Itlply the 16-blt unsIgned number in memory locations 0040 and 0041 (most significant bits In 0041) by the 8-blt unsigned number In memory location 0042. Store the result In memory locations 0043 through 0045, with the most Significant bits In memory location 0045. 

###### Sample Problems:
<!-- Start of picture text -->
a. (0040) 03
(0041) 00
(0042) 05
Result: (0043) OF
(0044) 00
(0045) 00
that IS, 3 x 5 = 15
b. (0040) 6F
(0041) 72 (29,295 decimal!
(0042) 61 (97 decimal!
Result: (0043) OF
(0044) 5C
(0045) 28
that IS, 29.295 x 97 2,841.615
<!-- End of picture text -->

###### 4) Signed Binary Division
**Purpose:** Divide the 16-blt signed number in memory locations 0040 and 0041 (most Significant bits in 0041 by the 8-blt signed number In memory location 0042. The numbers are normalized so that the magnitude of memory location 0042 IS greater than the magnitude of memory location 0041. Store the quotient (Signed) In memory location 0043 and the remainder (always positive) In memory location 0044. 

###### Sample Problems:
a. (0040) co (0041) FF (-64) (0042) 08 Result: (0043) F8 (-8) quotient (0044) 00 (0) remainder b (0040) 93 (0041) ED (-4717) (0042) 47 (71 deCimal! Result: (0043) SO (-67 deCimal! (0044) 28 (+40 deCimal! 

Hint: Determine the sign of the result. perform an unsigned diVision, and adlust the quotient and remainder properly. 

**8-26**

---

<!-- page:318 -->
###### 5) Self-Checking Numbers Aligned 1, 3, 7 Mod 10
**Purpose:** Calculate a checksum digit from a string of BCD digits. The length of the string of digits (number of words) IS In memory location 0041. the string of digits (2 BCD digits to a word) starts in memory location 0042. Calculate the checksum digit by the Aligned 1. 3. 7 Mod 10 method and store It In memory location 0040. 

The Aligned 1. 3. 7 Mod 10 technique works as follows: 

- 1) Clear the checksum to start. 

- 2) Add the leading digit to the checksum. 

- 3) Multiply the next digit by 3 and add the result to the checksum. 

- 41 Multiply the next digit by 7 and add the result to the checksum. 

- 5) Continue the process (Steps 2-4) until you have used all the digits. 

- 6) The self-checking digit IS the least significant digit of the checksum. 

For example. if the string of digits IS: 

549321 

the result will be: 

Checksum 5 + 3 x 4 + 7 x 9 + 3 + 3 x 2 + 7 x 1 = 96 Self-checking digit 6 

**Sample Problems:** 

a. (0041) 03 (0042) 36 (0043) 68 (0044) 51 Result: Checksum = 3 + 3 x 6 + 7 x 6 + 8 + 3 x 5 + 7 x 1 = 93 (0040) 03 b. (0041) 04 (0042) 50 (0043) 29 (0044) 16 (0045) 83 Result: Checksum = 5 + 3 x 0 + 7 x 2 + 9 + 3 x 1 + 7 x 6 + 8 +3x3=90 (0040) = 00 

Hint: Note that 7 = 2 x 3 + 1 and 3 = 2 x 1 + 1 so the formula Mi = 2 x Mi-1 + 1 can be used to calculate the next multiplYing factor. 

**8-27**

---

<!-- page:319 -->
###### REFERENCES
1. Several multiplication algorithms are described in T. Dollhoff. "Microprocessor Software: How to Optimize Timing and Memory Usage. Part Four. Techniques for the Zilog Z80." Digital Design. February 1977. pp. 44-51. 

2. Some microprocessors (such as the 9900. 8086. and Z-8000) have hardware multiplication Instructions that are somewhat faster. but maximum speed requires the addition of external hardware. 

Other methods for implementing multiplication. divIsion. and other arithmetic tasks are discussed In: 

Geist. D. J.. "MOS Processor Picks up Speed with Bipolar Multipliers," Electronics. Ju Iy 7. 1977, pp. 113-115. 

Kolodzlnski. A. and D. Wainland. "MultiplYing with a Microcomputer," Electronic Design. January 18. 1978. pp. 78-83. 

Mick. J. R. and J. Springer. "Single-chip MUltiplier Expands Digital Role in Signal Processing," Electronics. May 13. 1976. pp. 103-108. 

Parasuraman. B.. "Hardware Multiplication Techniques for Microprocessor Systems." Computer Design. April 1977, pp. 75-82. 

Tao. 1. F. et al.. "Applications of Microprocessors in Control Problems," 1977 Joint Automatic Control Conference Proceedings. San Francisco. CA" June 22-24. 1977 Waser. S.. "State-of-the-art in High-Speed Arithmetic Integrated Circuits," Com-puter Design. July 1978. pp. 67-75. 

Weissberger. A. J. and T. Toal. "Tough Mathematical Tasks Are Child's Play for Number Cruncher," Electronics. February 17, 1977. pp. 102-107 

3. See J. R. Herr. "Self-Checking Number Systems," Computer Design. June 1974. pp.85-91. 

**8-28**

---

<!-- page:320 -->
###### Chapter 9 TABLES AND LISTS
Tables and lists are two of the basic data structures used with all computers. We have already seen tables used to perform code conversions and anthmetlc. Tables may also be used to identify or respond to commands and instructions. lineanze data. provide access to files or records. define the meaning of keys or sWitches. and choose among alternate programs. lists are usually less structured than tables. lists may record tasks that the processor must perform. messages or data that the processor must record. or conditions that have changed or should be monitored. Tables are a simple way of making decisions or solving problems. since no computations or logical functions are necessary. The task. then. reduces to organizing the table so that the proper entry IS easy to find. lists allow the execution of sequences of tasks. the preparation of sets of results. and the construction of interrelated data files (or data bases), Problems Include how to add elements to a list and remove elements from it. 

###### EXAMPLES
###### Add Entry to List
**Purpose:** Add the contents of memory location 0040 to a list if It IS not already present in the list. The length of the list is In memory location 0041 and the list Itself begins In memory location 0042. 

###### Sample Problems:
|a||~04m
|_68_
|
|---|---|---|---|
|||(0041)|04|
|||(0042)|37|
|||(0043)|61|
|||(0044)|38|
|||(0045)|1D|
||ResuIt:|(0041)
|05
|
|||(0046)|68|

The entry is added to the list. since it IS not already present. The length of the list IS increased by 1. 

|b.|(0040)|68|
|---|---|---|
||(0041)|04|
||(0042)|37|
||(0043)|68|
||(0044)|38|
||(0045)|lD|

Result: No change. since the entry IS already In the list. 

**9-1**

---

<!-- page:321 -->
###### Flowchart:
<!-- Start of picture text -->
Entry (40)
Count (411
Pointer 42
<!-- End of picture text -->

<!-- Start of picture text -->
Pointer  = POinter + 1
Count  = Count - 1
(Pointed = Entry
(411 ~ (411 + 1
<!-- End of picture text -->

###### Source Program:
||LD|HLAOH|:POINT TO ENTRY|
|---|---|---|---|
||LD|A,(HU|:GET ENTRY|
||INC|HL|:POINT TO COUNT|
||LD|B,(HU|:COUNT = LENGTH OF LIST|
||INC|HL|:POINT TO START OF LIST|
|SRLST|CP|(HU|:IS ENTRY = ELEMENT IN LIST?|
||JR|Z.DONE|:YES. THROUGH|
||INC|HL|:NO. GO ON TO NEXT ELEMENT|
||DJNZ|SRLST||
||LD|(HU,A|:ADD ENTRY TO LIST|
||LD
INC|HLA1H
{HU|:ADD 1 TO LIST LENGTH|
|DONE:|HALT|||

**9-2**

---

<!-- page:322 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|21||LD|HLAOH|
|0001|40||||
|0002|00||||
|0003|7E||LD|A.(HL)|
|0004|23||INC|HL|
|0005|46||LD|B.(HL)|
|0006|23||INC|HL|
|0007|BE|SRLST|CP|(HL)|
|0008|28||JR|Z.DONE|
|0009|08||||
|OOOA|23||INC|HL|
|OOOB|10
||DJNZ|SRLST|
|OOOC|FA||||
|0000|77|ADELM:|LD|(HL).A|
|OOOE|21||LD|HLA1H|
|OOOF|41||||
|0010|00||||
|0011|34||INC|(HL)|
|0012|76|DONE.|HALT||

We could also use the block search instruction CPIR In our example. as follows: 

###### Source Program:
||LD|HL.40H|;POINT TO ENTRY|
|---|---|---|---|
||LD|A.(HU|:GET ENTRY|
||INC|HL|;POINT TO COUNT|
||LD|B.O|;COUNT = LENGTH OF LIST (16 BITS)|
||LD|C.(HL)||
||INC|HL|:POINT TO START OF LIST|
||CPIR||:LOOK FOR ENTRY IN LIST|
||JR|Z.DONE|:DONE IF ENTRY FOUND|
||LD|(HL).A|;OTHERWISE. ADD ENTRY TO LIST|
||LD|HLAlH|:ADD 1 TO LIST LENGTH|
|DONE:|HALT|||

**9-3**

---

<!-- page:323 -->
**Object Program:** 

|Memory Address|Memory Contents|Instruc|tion|
|---|---|---|---|
|(Hex)|(Hex)|(Mnem|onic)|
|0000|21|LD|HLAOH|
|0001|40|||
|0002|00|||
|0003|7E|LD|A.(HL)|
|0004|23|INC|HL|
|0005|06|LD|B.O|
|0006|00|||
|0007|4E|LD|C.(HL)|
|0008|23|INC|HL|
|0009|ED|CPIR||
|OOOA|Bl|||
|OOOB|28|JR|Z.DONE|
|OOOC|05|||
|0000|77|LD|(HL).A|
|OOOE|21|LD|HL,41H|
|OOOF|41|||
|0010|00|||
|0011|34|INC|(HU|
|0012|76
DONE:|HALT||

Remember that CPIR automatically repeats the basic Search instruction until either BC is decremented to zero or a true comparison occurs (i.e.. A = (HUl. 

Be careful of the following slight differences from the prevIous version: 

- 1) BC is a 16-blt counter. Thus. CPIR can handle strings longer than 256 bytes. 

- 2) The Panty/Overflow bit (P/0) IS cleared if BC is decremented to zero. and set otherwise. 

I **HASHING I** 

Clearly. thiS method of adding elements IS very ineffiCient if the list is long. We could improve the procedure by limiting the search to 

part of the list or by ordering the list. We could limit the search by using the entry to get a starting POint In the list. This method IS called "hashing". and IS much like selecting a starting page In a dictionary or directory on the basIs of the first letter In an entry. We could order the list by numerical value. The search could then end when the list values went bevond the entry (larger or smaller. depending on the ordenng technique used). A new entry would have to be Inserted properly. and all the other entnes would have to be moved down In the list. 

The program could be restructured to use two tables. One table could provide a starting POint in the other table; for example. the search point could be based on the most or least significant 4-bit digit in the entry. 

9-4

---

<!-- page:324 -->
The program does not work if the length of the list could be zero (what happens?). We cou Id avoid this problem by checking the length Initially. The initialization procedure for the first program would then be: 

||LD|HLAOH|:POINT TO ENTRY|
|---|---|---|---|
||LD|A.(HL)|:GET ENTRY|
||INC|HL|:POINT TO LENGTH|
||LD|8.(HL)|:COUNT = LENGTH OF LIST|
||INC|HL|:POINT TO START OF LIST|
||INC|8|:IS COUNT ZERO?|
||DEC|8||
||JR|Z.ADELM|:YES. GO ADD ENTRY TO LIST|
|ADELM:|LD|{HL),A|:ADD ENTRY TO LIST|

Note that the sequence INC. DEC IS an easy way to check for a zero value In a register without using the Accumulator or changing the value in the register. 

The procedure: 

LD HL.ADDR INC (HU 

IS a quick way to add 1 to a counter in memory location ADDR without uSing the Accumulator. You can use DEC (HL) in a similar manner to subtract 1 from the counter. LD (HL),CONST can place a starting value (such as zero) In the counter. Memory locations should. of course. be used for counters only when no readily accessible registers are available. 

If each entry were longer than one word. a pattern-matching program would be necessary. The program would have to proceed to the next entry if a match failed: that is. skip over the last part of the current entry once a mis-match was found. 

###### Check an Ordered List
**Purpose:** Check the contents of memory location 004·1 to see if It IS in an ordered list. The length of the list IS in memory location 0042: the list itself begins In memory location 0043 and consists of unsigned binary numbers in increasIng order. If the contents of location 0041 is in the list. clear memory location 0040: otherwise. set memory location 0040 to FF (hex). 

###### Sample Problems:
a. (0041) 68 (0042) 04 (0043) 37 (0044) 55 (0045) 7D (0046) A1 Resu It: (0040) FF. since 68 IS not in the list. b. (0041) 68 (0042) 04 (0043) 37 (0044) 55 (0045) 68 (0046) A1 Result: (0040) 00. since 68 IS In the list. 

**9-5**

---

<!-- page:325 -->
###### Flowchart:
<!-- Start of picture text -->
Entry (4t)
Count (42)
Pointer 43
Mark 0
Pointer = Pointer +'
Count = Count - 1
Mark = FF (Hax)
(40) = Mark
<!-- End of picture text -->

The searching process IS a bit different here since the elements are ordered. Once we find an element larger than the entry. the search is over, since subsequent elements will be even larger. You may want to try an example to convince yourself that the procedure works. 

As In the prevIous problem. a table or other method that could choose a good starting point would speed up the search. One method would be to start in the middle and determme which half of the list the entry was In. then divide the half into halves. etc. This method IS called a binary search. since it divides the remaining part of the list In half each time.' 

**9-6**

---

<!-- page:326 -->
###### Source Program:
LD HL,41H ;POINT TO ENTRY LD A,(HL) :GET ENTRY INC HL ;POINT TO LENGTH LD B,(HL) ;COUNT = LENGTH OF LIST LD C,O ;MARK = ZERO FOR IN LIST INC HL ;POINT TO START OF LIST SRLST" CP (HL) :IS ENTRY = ELEMENT IN L1sn JR Z,DONE ;YES SEARCH COMPLETED JR C,NOTIN ;ENTRY NOT IN LIST IF LESS THAN ELEMENT INC HL DJNZ SRLST NOTIN: LD C.OFFH ;MARK = FF FOR NOT IN LIST DONE, LD A.C ;SAVE MARK LD (40Hl.A HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|21|LD|HL.41 H|
|0001|41|||
|0002|00|||
|0003|7E|LD|A,(HL)|
|0004|23|INC|HL|
|0005|46|LD|B.(HL)|
|0006|OE|LD|C.O|
|0007|00|||
|0008|23|INC|HL|
|0009|BE
SRLST:|CP|(HL)|
|OOOA|28|JR|Z.DONE|
|OOOB|07|||
|OOOC|38|JR|C,NOTIN|
|OOOD|03|||
|_OOOE_|23|INC|HL|
|OOOF|10|DJNZ|SRLST|
|0010|F8|||
|0011|OE
NOTIN:|LD|C.OFFH|
|0012|FF|||
|0013|79|LD|A.C|
|0014|32|LD|(40Hl.A|
|0015|40|||
|0016|00|||
|0017|76|HALT||

The Z80 block search instructions are not as usefuI here as In the prevIous example because we want to do more than a simple search. Now we also want to check to see if we have examined the relevant part of the list (j.e.. the part where the elements are less than or equal to the entry). Try rewriting the program to use CPl. Remember that you must use the Parity/Overflow flag to determine if the byte counter has been decremented to zero. 

**9-7**

---

<!-- page:327 -->
###### Remove Element from Queue
- **Purpose:** Memory locations 0042 and 0043 contain the address of the head of the queue (MSBs In 0043). Place the address of the first element (head) of a queue into memory locations 0040 and 0041 (MSBs in 0041) and update the queue to remove the element. Each element In the queue IS two bytes long and contains the address of the next two-byte element in the queue. The last element In the queue contains zero to Indicate that there IS no next element. 

Queues are used to store data In the order in which it will be used. or tasks in the order In which they will be executed. The queue IS a first-in. first-out data structure: I.e.. elements are removed from the queue In the same order In which they were entered. Operating systems place tasks in queues so that they will be executed in the proper order. I/O drivers transfer data to or from queues so that it will be transmitted or handled in the proper order. Buffers may be queued so that the next available one can easily be found and those that are released can easily be added to the available storage. Queues may also be used to link requests for storage. timing. or I/O so that they can be satisfied In the correct order. 

In real applications each element in the queue will typically contain a large amount of information or storage space besides the address required to link the element to the next one. 

###### Sample Problems:
<!-- Start of picture text -->
a. (0042) 6~} address of first element in queue
(0043)
(0046) 6~} address of second element in queue
(0047)
(004D) ~~} end of queue
(004E)
Result: (0040) ~g} address of element removed from queue
(0041)
(0042) 6~} address of new first element in queue
(0043)
b. (0042) ~~} empty queue
(0043)
Result: (0040) ~~} no element available from queue
(0041)
<!-- End of picture text -->

**9-8**

---

<!-- page:328 -->
###### Flowchart:
<!-- Start of picture text -->
Pointer = (42 and 431
(40 and 411  =  Pointer
(42) = (Pointad
{431 = (Pointer + 1I
<!-- End of picture text -->

###### Source Program:
LD HL.(42 H) :GET ADDRESS OF HEAD OF QUEUE LD (40H).HL :REMOVE HEAD OF QUEUE LD A.H :IS QUEUE EMPTY? OR L JR Z.DONE :YES. DONE LD E.(HL) :NO. GET ADDRESS OF NEXT ELEMENT INC HL LD D.(HL) LD {42H).DE :MOVE NEXT ELEMENT TO HEAD OF QUEUE DONE: HALT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic!|
|---|---|---|---|
|0000|2A|LD|HL.(42H)|
|0001|42|||
|0002|00|||
|0003|22|LD|(40Hl.HL|
|0004|40|||
|0005|00|||
|0006|7C|LD|A.H|
|0007|B5|OR|L|
|0008|28|JR|Z.DONE|
|0009|07|||
|OOOA|5E|LD|E.(HL)|
|OOOB|23|INC|HL|
|OOOC|56|LD|D.(HL)|
|0000|ED|LD|(42H).DE|
|OOOE|53|||
|OOOF|42|||
|0010|00|||
|0011|76
DONE:|HALT||

**9-9**

---

<!-- page:329 -->
Queuing can handle lists that are not in sequential memory locations. Each element must contain the address of the next element. Such lists allow You to handle data or taskS In the proper order. change variables. or fill In definitions In a program. Extra storage IS required. but elements can easily be added to the queue or deleted from It. 

Note the use of the sequence: 

LD A.H OR L 

to determine if the contents of a 16-blt register pair is zero. Remember that INC and DEC do not affect any flags when applied to a register pair. Try to devise some other sequences that could handle this problem -It obviously occurs whenever you use a 16bit counter rather than the 8-blt counter that we have used In most of the examples. 

One problem is that there IS no instruction that loads a register pair uSing the address in a register pair. A sequence of instructions is necessary whenever a register pair must be loaded directly. 

It may be useful to maintain pOinters to both ends of the queue rather than Just to its head. The data structure may then be used in either a first-in. first-out manner or in a last-In. first-out manner. depending on whether new elements are added to the head or the tail. How would you change the program example so that memory locations 0044 and 0045 contain the address of the last element (tail) of the queue? 

If there are no elements in the queue. the program clears memory locations 0040 and 0041. A program that requested an element from the queue would then have to check those memory locations to see if its request had been satisfied. Can you suggest other ways to provide this Information? 

###### 8-Bit Sort
**Purpose:** Sort an array of unsigned binary numbers into descending order. The length of the array is In memory location 0040 and the array Itself beginS In memory location 0041. 

###### Sample Problem:
<!-- Start of picture text -->
(0040) 06
(0041) 2A
(0042) B5
(0043) 60
(0044) 3F
(0045) D1
(0046) 19
Resu It: (0041) D1
(0042) B5
(0043) 60
(0044) 3F
(0045) 2A
(0046) 19
<!-- End of picture text -->

A simple sorting technique works as follows: 

Step 1) Clear a flag INTER. 

Step 2) Examine each consecutive pair of numbers in the array. If any are out of order. exchange them and set INTER. 

**SIMPLE SORTING ALGORITHM** 

Step 3) If INTER = 1 after the entire array has been examined. return to Step 1. 

**9-10**

---

<!-- page:330 -->
INTER will be set if any consecutive pair of numbers IS out of order. Therefore. if INTER = 0 at the end of a pass through the entire array. the array IS In proper order. 

This sorting method is referred to as a "bubble sort" It IS an easy algorithm to implement. 'However. other sorting techniques should be considered when sorting long lists where speed IS Important.<sup>2</sup> 

The technique operates as follows In a simple case. Let us assume that we want to sort an array into descending order; the array has four elements - 12, 03, 15, 08. 1st Iteration; 

Step 1) INTER = 0 Step 2) Final order of the array IS; 12 15 08 03 since the second pair (03.15) is exchanged and so is the third pair (03,08). INTER = 1. 

2nd Iteration; Step 1) INTER = 0 Step 2) Final order of the array IS; 15 12 08 03 since the first pair (12,15) is exchanged. INTER = 1. 

3rd Iteration; 

Step 1) INTER = 0 Step 2) The elements are already in order. so no exchanges are necessary and INTER remains zero. 

**9-11**

---

<!-- page:331 -->
**Flowchart:** 

<!-- Start of picture text -->
Inter o
Count (4Ol-1
POinter 41
Temp = (Pointer)
(Pointer)  = (Pointer+ 1)
IPointer+1l = Temp
Inter = 1
Pointer =  Pointer +  1
Count = Count - 1
No
No
<!-- End of picture text -->

**9-12**

---

<!-- page:332 -->
###### Source Program:
|SORT:|LD|C.O|;CLEAR INTERCHANGE FLAG|
|---|---|---|---|
||LD
LD|HL,40H
B.(HU|;COUNT = LENGTH OF ARRAY|
||DEC|B|;NUMBER OF PAIRS = COUNT-1|
||INC|HL|;POINT TO START OF ARRAY|
|PASSl|LD
INC|A,(HL)
HL|;GET ELEMENT FROM ARRAY|
||CP|(HU|;IS IT LESS THAN NEXT ELEMENT?|
||JR|NC.CNT|;NO. NO INTERCHANGE NECESSARY|
||LD
LD|D.(HL)
(HL).A|;YES. INTERCHANGE ELEMENTS|
||DEC|HL||
||LD
INC|(HU.D
HL||
||LD|C.l|;SET INTERCHANGE FLAG|
|CNT|DJNZ|PASSl||
||DEC|C|:WAS INTERCHANGE FLAG SET?|
||JR
HALT|Z.SORT|;YES. DO ANOTHER PASS|

**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|OE
SORT|LD|C.O|
|0001|00|||
|0002|21|LD|HLAOH|
|0003|40|||
|0004|00|||
|0005|46|LD|B.(HU|
|0006|05|DEC|B|
|0007|23|INC|HL|
|0008|7E
PASSl|LD|A,(HU|
|0009|23|INC|HL|
|OOOA|BE|CP|(HL)|
|0008|30|JR|NC.CNT|
|OOOC|07|||
|0000|56|LD|D.(HL)|
|OOOE|77|LD|(HL).A|
|OOOF|28|DEC|HL|
|0010|72|LD|(HL).D|
|0011|23|INC|HL|
|0012|DE|LD|C.l|
|0013|01|||
|0014|10
CNT|DJNZ|PASSl|
|0015|F2|||
|0016|OD|DEC|C|
|0017|28|JR|Z.SORT|
|0018|E7|||
|0019|76|HALT||

The case where two elements In the array are equal is very Important here. The program should not perform an interchange in that case. since that Interchange would occur in every pass. The result would be that every pass would set the Interchange flag. thus producing an endless loop. 

**9-13**

---

<!-- page:333 -->
The program must reduce the counter by 1. since the number of consecutive pairs I' one less than the number of elements (the last element has no successor). Before start ing each sorting pass, we must be careful to relnitialize the counter, pOinter. and in terchange flag. 

There are many possible minor variations on this program. For example, we could use RES O,C and SET O,C to clear and set the interchange flag instead of LD C.O and LD C.1. We could also use the sequence MOV B.C followed by DJNZ SORT to check the in· terchange flag. 

Note that Register B should be used for the Inner counter, since that counter is decremented most frequently. This allows us to take maximum advantage of the DJNZ instruction. 

Indexing would be a convenient way to perform the Interchange if the Z80's Index registers were more accessible. Try rewriting the program so as to use one of the Index registers and compare the execution time and memory usage of the rewritten program to those of the Original program. 

###### Using an Ordered Jump Table
**Purpose:** Use the contents of memory location 0040 as an index to a jump table startIng In memory location 0041. Each entry In the Jump table contains a 16-bit address with LSBs in the first word. The program should transfer control to the address with the appropriate Index; that is. if the index is 6, the program lumps to address entry #6 In the table. Assume that the table has fewer than 128 entries. 

###### Sample Problem:
<!-- Start of picture text -->
(0040) 02
(0041) 48
(0042) 00
(0043) 4C
(0044) 00
(0045) 50
(0046) 00
(0047) 54
(0048) 00
Resu It: (PC) 0050, since that is entry #2.
(starting from zero) In the Jump table.
<!-- End of picture text -->

###### Flowchart:
<!-- Start of picture text -->
(
Start ,
Index = (401 x Z
Base = , 41
JELEM =
Base + Index
t
(PCl =
(JELEMl (JELEM + 11
<!-- End of picture text -->

**9-14**

---

<!-- page:334 -->
The last box results in a transfer of control to the address obtained from the table. 

###### Source Program:
|LD|HLAOH|;POINT TO INDEX|
|---|---|---|
|LD|A.(HL)|:GET INDEX|
|ADD|A.A|:DOUBLE INDEX FOR 2-BYTE TABLE|
|LD|E.A||
|LD|D.O|;EXTEND INDEX TO 16 BITS|
|INC|HL|;BASE ADDRESS OF JUMP TABLE|
|ADD|HL.DE|:INDEX INTO JUMP TABLE|
|LD|E.(HL)|:GET LSB'S OF DESTINATION ADDRESS|
|INC|HL||
|LD|D.(HL)|;GET MSB'S OF DESTINATION ADDRESS|
|EX|DE.HL
||
|JP|(HL)|:TRANSFER CONTROL TO DESTINATION|

###### Object Program:
|Memory Address|Memory Contents|Instru|ction|
|---|---|---|---|
|(Hex)|(Hex)|(Mnem|onic)|
|0000|21|LD|HLAOH|
|0001|40|||
|0002|00|||
|0003|7E|LD|A.(HL)|
|0004|87|ADD|AA|
|0005|5F|LD|E.A|
|0006|16|LD|D.O|
|0007|00|||
|0008|23|INC|HL|
|0009|19|ADD|HL.DE|
|OOOA|5E|LD|E.(HL)|
|OOOB|23|INC|HL|
|OOOC|56|LD|D.(HL)|
|OOOD|EB|EX|DE.HL|
|OOOE|E9|JP|(HL)|

Jump tables are very useful in situations where one of several routines must be selected. Such situations arise in decoding commands. selecting test programs. choosing alternate methods. or selecting an I/O configu ration. 

The lump table replaces a whole series of conditional Jump operations. The program that accesses the jump table could be used to access several different tables merely by changing the starting address.<sup>3</sup> 

The data must be multiplied by two to give the correct Index. since each entry in the Jump table IS a two-byte address. 

The instruction JP (HL). which transfers the contents of Register Pair HL to the Program Counter. IS an indirect Jump that IS very handy in Jump tables and monitor programs. Note that JP (HL) is a 

Jump instruction. Since it places a new value into the Program Counter; however. it allows us to place a vanable address directly into the Program Counter. All of the Conditional Jump instructions (and the Call instructions) use fixed addresses. The only Jump Instructions with similar flexibility are the two-word instructions JP (IX) and JP (lY). 

No ending operation IS necessary. Since JP (HL) transfers control to the address obtained from the Jump table. 

**9-15**

---

<!-- page:335 -->
###### PROBLEMS
**1) Remove an Entry From a List** 

**Purpose:** Remove the contents of memory location 0040 from a list if It is present. The length of the list is in memory location 0041 and the list itself begins In memory location 0042. Move the entries below the one removed up one POSitiOn and reduce the length of the list by 1. 

**Sample Problems:** 

a. (0040) 68 (0041) 04 (0042) 37 (0043) 61 (0044) 28 (0045) 10 

Result: No change. since the entry is not in the list. b. (0040) 68 (0041) 04 (0042) 37 (0043) 68 (0044) 28 (0045) 1D Resu It: (0041) 03 (0042) 37 (0043) 28 (0044) 1D 

The entry is removed from the list and the ones below It are moved up one position. The length of the list IS reduced by 1. 

**9-16**

---

<!-- page:336 -->
###### 2) Add an Entry to an Ordered List
**Purpose:** Place the contents of memory location 0040 Into an ordered list if It IS not already there. The length of the list IS in memory location 0041, and the list itself beginS In memory location 0042, which consists of unsigned binary numbers in increaSing order. Place the new entry in the correct position In the list. adjust the elements below It down, and Increase the length of the list by 1. 

###### Sample Problems:
a. (0040) 6B (0041) 04 (0042) 37 (0043) 55 (0044) 70 (0045) A1 Result: (0041) 05 (0044) 6B (0045) 70 (0046) A1 b, (0040) 6B (0041) 04 (0042) 37 (0043) 55 (0044) 6B (0045) A1 

Result: No change, since the entry IS already In the list. 

###### 3) Add an Element to a Queue
**Purpose:** Add the address In memory locations 0040 and 0041 (MSBs In 0041) to a queue, The address of the first element of the queue is in memory locations 0042 and 0043 (MSBs In 0043). Each element in the queue contains either the address of the next element in the queue or zero if there IS no next element; all addresses are 16 bits long with the most significant bits In the second word of the element. The new element goes at the end {taill of the queue; ItS address will be In the element that was at the end of the queue and it will contain zero to Indicate that it is now the end of the queue, 

###### Sample Problem:
(0040) 6~} new element to be added to queue (0041) (0042) 6~} pointer to head of queue (0043) (0046)(0047) gg} last element in queue Result; (0046) 40} old last element points to (0047) 00 new last element (0040)(004E) gg} new last element In queue 

How would you add an element to the queue if memory locations 0044 and 0045 contained the address of the tail (last element) of the queue? 

**9-17**

---

<!-- page:337 -->
###### 4) 16-Bit Sort
**Purpose:** Sort an array of unsigned 16-blt binary numbers into descending order. The length of the array IS m memory location 0040 and the array itself begins In memory location 0041. Each 16-blt number is stored with the least significant bits In the first word. 

###### Sample Problem:
(0040) 03 (0041) 01 (0042) 19 (0043) 60 (0044) 3F (0045) 2A (0046) B5 Result: (0041) 2A (0042) B5 (0043) 60 (0044) 3F (0045) Dl (0046) 19 

The numbers are B52A. 3F60. and 1901 

###### 5) Using a Jump Table With a Key
**Purpose:** Use the contents of memory location 0040 as the key to a lump table starting In memory location 0041. Each entry in the Jump table contains an 8-blt key value followed by a 16-bit address (MSBs m second word) to which the program should transfer control if the key IS equal to that key value. 

###### Sample Problem:
<!-- Start of picture text -->
(0040) 38
(0041) 32
(0042) 4B
(0043) 00
(0044) 35
(0045) 40
(0046) 00
(0047) 38
(0048) 4F
(0049) 00
Result: (PC) 004F. since that address corresponds
to key value 38.
<!-- End of picture text -->

Try wrltmg the program with and without the CPIR instruction. Can you think of a way to simplify the version that uses the CPIR instruction? Hint: place all the corresponding 8-blt words into separate tables so that the pr~ram only has to add 1 to the table pomter to move from one key value to the next. 

**9-18**

---

<!-- page:338 -->
###### REFERENCES
1. Knuth describes other searching techniques In his book The Art of ComQuter Programming. Volume III: Sorting and Searching, Addison-Wesley, Reading, Mass" 1978. Knuth also has discussed searching and hashing In a more elementary way In an article entitled"Algorithms" (see the April 1977 Issue of Scientific American). 

2. There are many sorting algorithms that vary wideIv in efficiency. Knuth describes some in the book mentioned above (The Art of Comguter Programming. Volume III: Sorting and Searching). Sorting and searching algorithms are also discussed In K. A. Schember and J. R. Rumsey. "Minimal Storage Sorting and Searching Techniques for RAM Applications. a Tutorial". Comguter. June 1977. pp. 92-100. 

3. There are additional examples of the use of jump tables in L. A. Leventhal. "Cut Your Processor's Computation Time". Electronic DeSign. August 16. 1977, pp. 82-89. and in Chapter 7 of J. B. Peatman, Microcomputer-Based Design.. McGrawHill. New York, 1977 

4. This method is discussed by T. Dollhoff In "Microprocessor Software: How to Optimize Timing and Memory Usage: Part Four: Techniques for the Zilog Z80". Q!gltal Design.. February 1977. pp. 48-49. 

**9-19**

---

<!-- page:339 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:340 -->
###### Chapter 10 SUBROUTINES
None of the examples that we _have_ shown so far IS typically a program all by Itself. Most real programs perform a series of tasks. many of which may be the same or may be common to several different programs. We need a way to formulate these tasks once and make the formulations conveniently available both in different parts of the current program and In other programs. 

The standard method IS to write subroutines that perform particu- **SUBROUTINE** lar tasks. The resulting sequences of instructions can be written **LIBRARY** once. tested once. and then used repeatedly. They can form a subroutine library that provides documented solutions to common problems. 

problems. **SUBROUTINE INSTRUCTIONS** 

Most microprocessors _have_ special instructions for transferring control to subroutines and restoring control to the main program. We often refer to the special Instruction that transfers 

control to a subroutine as Call. Jump-to-Subroutine. Jump and Mark Place. or Jump and Link. The special instruction that restores control to the main program is usually called Return. On the zao microprocessor. the Call Instruction (CALL) saves the old _value_ of the Program Counter In the RAM Stack before placing the starting address of the subroutine into the Program Counter; the Return instruction (RET) gets the old _value_ from the Stack and puts it back In the Program Counter. The effect is to transfer program control. first to the subroutine and then back to the main program. Clearly the subroutine may itself transfer control to a subroutine. and so on. 

In order to be really useful. a subroutine must be general. A routine that can perform only a specialized task. such as looking for a particular letter in an input string of fixed length. will not be very useful. If. on the other hand. the subroutine can look for any letter in strings of any length. it will be far more helpful. We call the data or addresses that the subroutine allows to vary "parameters" An Important part of writing subroutines is deciding which variables should be parameters. 

One problem IS transferring the parameters to the subroutine: this process is called passing parameters. The simplest method is for the main program to place the parameters Into registers. Then the 

**PASSING PARAMETERS** 

subroutine can simply assume that the parameters are there. Of course. this technique is limited by the number of registers that are available. The parameters may, however. be addresses as well as data. For example, a sorting routine could begin with the startIng address of an array in Register Pair HL. 

Other methods are necessary when there are more parameters. One possibility is to use the Stack. The main program can place the parameters into the Stack and the subroutine can retrieve them. The advantages of this method are that the Stack is essentially unlimited In size. and that data In the Stack IS not lost _even_ if the Stack is used again. 

The disadvantages are that few zao instructions use the Stack. and the Call instruction also stores the return address In the Stack. Another method is to use an area of memory for parameters. The main program can place the address of the area Into Register Pair HL or Into one of the Index registers and the subroutine can retrieve the data as needed. However, this procedure is awkward if the parameters themselves are addresses. 

**10-1**

---

<!-- page:341 -->
Sometimes a subroutine must have special characteristics. A I **RELOCATION** r subroutine is relocatable if it can be placed anywhere in memory. You can use such a subroutine easily. regardless of the placement of other programs or the arrangement of the memory. A strictly relocatable program can use no absolute addresses: all addresses must be relative to the start of the program. A relocating loader IS necessary to place the program in memory properly: the loader will start the program after other programs and will add the starting address or relocation constant to all addresses in the program. 

A subroutine is reentrant if it can be interrupted and called by the **REENTRANT** interrupting program and still give the correct results for both the **SUBROUTINE** interrupting and interrupted programs. Reentrancy is important for standard subroutines In an interrupt-based system. Otherwise the Interrupt service routines cannot use the standard subroutines without causing errors. Microprocessor subroutines are easy to make reentrant. since the Call instruction uses the Stack and that procedure is automatically reentrant. The only remaining requirement IS that the subroutine use the registers and Stack rather than fixed memory locations for temporary storage. This IS a bit awkward. but usually can be done.if necessary. 

A subroutine is recursive if it calls itself. Such a subroutine clearly must also be reentrant. However. recursive subroutines are uncommon in microprocessor applications. 

Most programs consist of a main program and several subroutines. This IS advantageous because you can use proven routines and debug and test the other subroutines separately. You must. however. be careful to use the subroutines properly and remember their exact effects on registers and memory locations. 

###### SUBROUTINE DOCUMENTATION
Subroutine listings must provide enough information so that users need not examine the subroutine's internal structure. Among the necessary specifications are: 

**DOCUMENTING SUBROUTINES** 

- A description of the purpose of the subroutine. 

- A list of input and output parameters. 

- Registers and memory locations used. 

- A sample case. 

If these guidelines are followed. the subroutine will be easy to use. 

###### EXAMPLES
It IS important to note that the following examples all reserve an area of memory for the RAM Stack. If the monitor invour microcomputer establishes such an area. you may use it instead. If you wish to try establishing your own Stack area. remember to save and restore the monitor's Stack Pointer in order to produce a proper return at the end of your main program. 

To save the monitor Stack POinter. use the Instruction LD (addr),SP. To restore the monitor Stack Pointer. use the instruction LD SP.{addr). Both of these instructions require a two-bvte operation code (ED 78 for loading the Stack Pointer. ED 73 for storing it) in addition to the two bytes of address. 

We have used address 0080 (hex) as the starting point for the Stack. You may have to consistently replace that address with one more suitable for your configuration. You should consult your microcomputer's manual to determine the required changes. 

**10-2**

---

<!-- page:342 -->
###### Hex to ASCII
**Purpose:** Convert the contents of the Accumulator to an ASCII character. Place the result in the Accumulator. Assume that the Accumulator contains a single hexadecimal digit. 

###### Sample Problems:
a. (A) OC Result: (A) 43 'C' b. (A) 06 Result: (A) 36 '6' 

**Flowchart:** 

<!-- Start of picture text -->
IA) = IAI 'ASCII A-
ASCIl9-1
(AI = (AI + ASCII 0
<!-- End of picture text -->

###### Source Program:
The calling program starts the Stack at memory location 0080. gets the data from memory location 0040. calls the conversion subroutine, and stores the result In memory location 0041. 

ORG o LD SP,80H :START STACK AT LOCATION 0080 LD A, (40H) ;GET DATA CALL ASDEC :CONVERT DATA TO ASCII LD (41H),A :STORE RESULT HALT 

The subroutine converts a hexadeCimal digit to ASCII. 

ORG 20H ASDEC: CP 10 :IS DATA A DECIMAL DIGIT? JR C,ASCZ ADD A:A'-'9'-1 ;NO, ADD OFFSET FOR LETTERS ASCZ: ADD A:O' ;CONVERT DATA TO ASCII Rn 

**10-3**

---

<!-- page:343 -->
Subroutine Documentation: 

, SUBROUTINE ASDEC 

PURPOSE: ASDEC CONVERTS A HEXADECIMAL DIGIT IN THE ACCUMULATOR TO AN ASCII DIGIT IN THE ACCUMULATOR 

. INITIAL CONDITIONS: HEX DIGIT IN A 

: FINAL CONDITIONS: ASCII CHARACTER IN A 

. REGISTERS USED: A 

SAMPLE CASE 

INITIAL CONDITIONS: 6 IN ACCUMULATOR FINAL CONDITIONS, ASCII 6 (HEX 36) IN ACCUMULATOR 

###### Object Program:
||Memory Address
(Hex)|Memory Contents
(Hex)||Instru
{Mnem|ction
onic}|
|---|---|---|---|---|---|
|1)|Calling program|||||
||0000|31||LD|SP,80H|
||0001|80||||
||0002|00||||
||0003|3A||LD|A.(40H)|
||0004|40||||
||0005|00||||
||0006|CD||CALL|ASDEC|
||0007|20||||
||0008|00||||
||0009|32||LD|(41Hl,A|
||OOOA|41||||
||0008|00||||
||OOOC|76||HALT||
|2)|Subroutine|||||
||0020|FE|ASDEC.|CP|10|
||0021|OA||||
||0022|38||JR|C,ASCZ|
||0023|02||||
||0024|C6||ADD|A:A'-'9'-1|
||0025|07||||
||0026|C6|ASCZ:|ADD|A:O'|
||0027|30||||
||0028|C9||RET||

The Instruction LD SP.80H starts the Stack at memory location 0080. Remember that the Stack grows downward {to lower addresses!' We usually place the Stack at the high 

**10-4**

---

<!-- page:344 -->
end of RAM (i.e .. the highest address) so that It will not Interfere with other temporary storage. 

The Call instruction places the subroutine starting address (0020 hex) Into the Program Counter and _saves_ the old Program Counter (0009 hex) In the Stack. The procedure IS: STEP 1 - Decrement Stack POinter. _save_ MSBs of old Program Counter in Stack. STEP 2 - Decrement Stack Pointer. _save_ LSBs of old Program Counter in Stack. Note that the Z80 Stack POinter always contains the address of the last occupied Stack location. 

The result In this case IS: 

(OOlF) 00 (OOlE) 09 (SP) OOlE 

The _value_ that IS _saved_ IS the value of the Program Counter after the processor has fetched the entire Call instruction from memory. Note that the address ends up stored lust like other Z80 addresses. with the least significant bits In the lower address. 

The Return instruction loads the Program Counter with the contents of the bottom two memory locations In the Stack. The procedure IS: 

STEP 1 - Load eight bits from Stack Into LSBs of Program Counter. Increment Stack POinter. 

STEP 2 - Load eight bits from Stack into MSBs of Program Counter. Increment Stack POinter. 

The result In this case IS: 

This subroutine has a single Input parameter and produces a single result. The Accumulator IS the _obvious_ place to put both. 

The calling program _Involves_ three steps: plaCing the data Into the Accumulator. callIng the subroutine. and stOring the result. The overall initialization must also place the Stack In the appropriate area of memory. 

The subroutine is reentrant. since It uses no data memory; It IS relocatable. since the address ASCZ is relative. 

Note that the CALL instruction results In the execution of four or _five_ instructions taking 36 or 38 clock cycles. A subroutine call can take a long lime _even_ though It appears to be a Single instruction In the program. 

If you plan to use the Stack for parameters. remember that CALL places the return address at the top of the Stack. You can increment the Stack POinter tWice (INC SP) to get past the return address. but you must also remember to adjust the Stack POinter properly before returning. You can also _move_ the Stack POinter to Registers Hand L With the sequence: 

LD HL.O ADD HL.SP ;MOVE STACK POINTER TO ADDRESS REGISTER 

Now yOU can use Implied memory addreSSing With Hand L to ac-cess data in the Stack. Another alternative IS to _move_ the Stack POinter to an Index register (say IX) with the sequence: 

LD IX.O ADD IX.SP ;MOVE STACK POINTER TO INDEX REGISTER 

**10-5**

---

<!-- page:345 -->
This alternative has the advantage that you can now access data and addresses in the Stack with Indexed offsets. Furthermore, Register Pair HL is Immediately available for use in the subroutine. Note that you can use the instructions LD SP,HL or LD SP,IX to return an adiusted value to the Stack POinter. 

###### Length of a String of Characters
**Purpose:** Determine the length of a string of ASCII characters. The starting address of the string is In Register Pair HL The end of the string IS marked by a carnage return character (CA. hex DOl. Place the length of the string (excluding the carnage return) into the Accumulator. 

###### Sample Problems:
a. (HU 0043 (0043) 00 Result: (A) 00 b. (HU 0043 (0043) 52 'R' (0044) 41 'A' (0045) 54 'T' (0046) 48 'H' (0047) 45 'E' (0048) 52 'R' (0049) 00 CR Result: (A) 06 

**Flowchart:** 

<!-- Start of picture text -->
Pointer HL
Count 0
Ves
Count Count + 1
PQlnter Pomter + ,
<!-- End of picture text -->

**10-6**

---

<!-- page:346 -->
###### Source Program:
The calling program starts the Stack at memory location 0080. gets the starting address of the string from memory locations 0040 and 0041. calls the string length subroutine. and stores the result in memory location 0042. 

|LD|SP.80H|:START STACK AT LOCATION 0080|
|---|---|---|
|LD|HL.(40H)|:GET STARTING ADDRESS OF STRING|
|CALL|STLEN|:DETERMINE STRING LENGTH|
|LD|(42Hl.A|:STORE STRING LENGTH|
|HALT|||

The subroutine determines the length of a string of ASCII characters and places the length Into the Accumulator. 

|STLEN:|ORG
LD|20H
B.O|:STRING LENGTH
ZERO|
|---|---|---|---|
||LD|AODH|:GET ASCII CARRIAGE RETURN|
|CHKCR:|CP|(HL)|:IS CHARACTER A CARRIAGE RETURN?|
||JR|Z.DONE|:YES. END OF STRING|
||INC|B|:NO. ADD 1 TO STRING LENGTH|
||INC|HL||
||JR|CHKCR||
|DONE:|LD
RET|A.B||

Subroutine Documentation: 

:SUBROUTINE STLEN 

- :PURPOSE. STLEN DETERMINES THE LENGTH OF A STRING (NUMBER OF CHARACTERS BEFORE A CARRIAGE RETURN) 

:INITIAL CONDITIONS. STARTING ADDRESS OF 

- STRING IN REGISTER PAIR HL 

:REGISTERS USED: A.B.H.L 

;SAMPLE CASE: 

ST ARTING CONDITIONS: (HL) = 0043 (0043) = 35. (0044) = 46. (0045) = 00 FINAL CONDITIONS (A) = 02 

**10-7**

---

<!-- page:347 -->
**Object Program:** 

|Memorv Address
(Hex)|Memorv Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|1)
Calling program|||||
|0000|31||LD|SP.80H|
|0001|80||||
|0002|00||||
|0003|2A||LD|HL.(40H)|
|0004|40||||
|0005|00||||
|0006|CD||CALL|STLEN|
|0007|20||||
|0008|00||||
|0009|32||LD|(42Hl.A|
|OOOA|42||||
|OOOB|00||||
|OOOC|76||HALT||
|2)
Subroutine|||||
|0020|06|STLEN:|LD|B.O|
|0021|00||||
|0022|3E||LD|AODH|
|0023|OD||||
|0024|BE|CHKCR:|CP|(HU|
|0025|28||JR|Z.DONE|
|0026|04||||
|0027|04||INC|B|
|0028|23||INC|HL|
|0029|18||JR|CHKCR|
|002A|F9||||
|002B|78|DONE:|LD|A.B|
|002C|C9||RET||

The calling program Involves four steps: initializing the Stack POinter. placing the startIng address of the strrng Into Register Pall HL. calling the subroutine. and storrng the result. 

The subroutine is reentrant. since it does not change the contents of any memory locations. It is relocatable. since all the Jump instructions use relative addresses. 

The subroutine changes Register B and the address in Register Pair HL as well as the Accumulator. The programmer must be aware that data previously stored in Register B and the address previously loaded into HL will be lost: the subroutine documentatIOn must describe what registers are used. 

An alternative to destroYing register contents In the subroutine IS to save them In the Stack and then restore them before returning. This approach makes the calling routine Simpler. but costs extra time and memory (in the program and In the Stack). 

This subroutine has a single Input parameter. which is an address. The best way to pass thiS parameter IS through a register pall and. since the HL pall is certainly the most flexible as far as addressing options are concerned. it is the obvIous choice. 

The subroutine contains an unconditional Jump instruction. JR CHKCR. By alterrng the initial conditions prior to entering the subroutlne's loop. can yOU eliminate this iump? 

If the terminating character were not always an ASCII carriage return. we could make that character into another parameter. Now the calling program would have to place 

**10-8**

---

<!-- page:348 -->
the terminating character into the Accumulator and the starting address of the string Into Register Pair HL before calling the subroutine. 

One way to pass parameters that do not depend on vanable data is to place the values In program memory immediately after the Call Instruction. You can use the old Program Counter (saved at the top of the Stack) to access the data. but you must adjust itS value properly before returning control to the main program. For example. we could pass the value of the terminating character this way. The main program and subroutine would be: 

Calling program: 

ORG 0 LD SP.80H :START STACK AT LOCATION 0080 LD (HU.40H :GET STARTING ADDRESS OF STRING CALL STLEN :DETERMINE STRING LENGTH DEFB .TERMINATOR = ASCII PERIOD LD (42H).A :STORE STRING LENGTH HALT Subroutine: ORG 20H STLEN: POP DE :GET START OF PARAMETER LIST LD A.(DE) :GET TERMINATING CHARACTER INC DE :ADJUST RETURN ADDRESS PUSH DE LD B.O :STRING LENGTH = ZERO CHKCR: CP (HU :IS CHARACTER TERMINATOR? JR Z.DONE :YES. END OF STRING INC B :NO. ADD 1 TO STRING LENGTH INC HL JR CHKCR DONE: LD A.B RET 

This subroutine is longer and uses Register Pair DE. but the calling program need not load the terminating character Into a register. The INC DE instruction is necessary to force a return to the next instruction. rather than to the parameter list.<sup>1</sup> 

PUSH and POP transfer the contents of register pairs or index registers to and from the RAM Stack. The eight least significant bits are removed first and stored last to retain consistency With the Z80's upside-down method of storing 16-bit addresses. Remember that the RAM Stack grows downward (to lower addresses!. 

###### Add Even Parity to ASCII Characters
Purpose: Add even parity to a string of 7-bit ASCII characters. The length of the stnng 

is in the Accumulator and the starting address of the string is in Register Pair HL Place even panty in the most significant bit of each character. i.e.. set the most significant bit to 1 if that makes the total number of 1 bits In the wore' _even._ 

**10-9**

---

<!-- page:349 -->
###### Sample Problem:
||(A)
06|
|---|---|
||(HLl
0041|
||(0041)
31
(0042)
32|
||(0043)
33|
||(0044)
34|
||(0045)
35|
||(0046)
36|
|Result:|(0041)
81|
||(0042)
82|
||(0043)
33|
||(0044)
84|
||(0045)
35|
||(0046)
36|

**Flowchart:** 

<!-- Start of picture text -->
POinter fHLl
Count lA)
(Pointer) = (POinter)
OR lOOOOOOOB
(Set Panty Bid
POinter  = Pomter + 1
Count = Count - 1
<!-- End of picture text -->

**10-10**

---

<!-- page:350 -->
###### Source Program:
The calling program starts the Stack at memory location 0080, sets the starting address of the string to 0041, gets the string length from memory location 0030, and calls the even parity subroutine. 

ORG o LD SP.80H :START STACK AT LOCATION 0080 lD HL.41H :GET STARTING ADDRESS OF STRING LD A,(30H) :GET STRING LENGTH CALL EPAR HALT 

The subroutine adds even parity to a string of ASCII characters. 

|EPAR:|ORG
LD|20H
B,A||
|---|---|---|---|
||lD|C.l0000000B|:GET PARITY BIT OF 1|
|SETPR:|LD|A,(HL)|:GET A CHARACTER|
||OR|C|:SET PARITY BIT TO 1|
||JP|PO.CHCNT|:IS PARITY NOW EVEN?|
||LD|(HL),A|:YES. SAVE CHARACTER WITH EVEN PARITY|
|CHCNT|INC|HL||
||DJNZ|SETPR||
||HALT|||

Subroutine Documentation: 

:SUBROUTINE EPAR 

:PURPOSE: EPAR ADDS EVEN PARITY 

TO A STRING OF 7-BIT ASCII 

- . CHARACTERS 

:INITIAL CONDITIONS: STARTING ADDRESS 

OF STRING IN HL. LENGTH OF STRING 

- . IN A 

:FINAL CONDITIONS: EVEN PARITY IN 

MSB OF EACH CHARACTER 

:REGISTERS USED: A,B,C.H,L 

:SAMPLE CASE: 

INITIAL CONDITIONS: (HL) = 0041 (A) = 2. (0041) = 32, (0042) = 33 

FINAL CONDITIONS: (0041) = B2, (0042) = 33 

This subroutine has two parameters, an address and a number. Register Pair HL IS used to pass the address and the Accumulator to pass the number. No explicit results are returned, since the subroutine affects only the MSB of each character In the string. 

10-11

---

<!-- page:351 -->
The calling program must place the starting address of the string mto Register Pair HL and the length of the string mto the Accumulator before transferring control to the subroutine. 

The subroutine changes the values In Registers A. H. and L and uses Registers Band C for temporary storage. It IS reentrant. since it does not use any fixed memory locations for temporary storage. 

**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|1)
Calling program|||||
|0000|31||LD|SP.80H|
|0001|80||||
|0002|00||||
|0003|21||LD|HL,41 H|
|0004|41||||
|0005|00||||
|0006|3A||LD|A.(30H)|
|0007|30||||
|0008|00||||
|0009|CD||CALL|EPAR|
|OOOA|20||||
|OOOB|00||||
|OOOC|76||HALT||
|2)
Subroutine|||||
|0020|47|EPAR:|LD|B.A|
|0021|OE||LD|C.l0000000B|
|0022|80||||
|0023|7E|SETPR:|LD|A,(HL)|
|0024|Bl||OR|C|
|0025|E2||JP|PO.CHCNT|
|0026|29||||
|0027|00||||
|0028|77||LD|(HL),A|
|0029|23|CHCNT|INC|HL|
|Q02A|10||DJNZ|SETPR|
|002B|F7||||
|002C|C9||RET||

###### Pattern Match 

**Purpose:** Compare two strings of ASCII characters to see if they are the same. The length of the strings is in the Accumulator. The starting address of one string IS in Register Pair HL: the starting address of the other IS in Register Pair DE. If the two strings match, clear the Accumulator: otherwise. set theAccumulator to FF (hex). 

10-12

---

<!-- page:352 -->
###### Sample Problems:
a. (A) 03 (DE) 50 (HU 60 (0050) 43 'C' (0051) 41 'A' (0052) 54 T (0060) 43 'C' (0061) 41 'A' (0062) 54 T Result: (A) 0, since the strings are the same. b. (A) 03 (DE) 50 (HU 60 (0050) 52 'R' (0051) 41 'A' (0052) 54 T (0060) 43 'C' (0061) 41 'A' (0062) 54 T 

Result: (A) FF (hex), since the first characters differ. 

**Flowchart:** 

<!-- Start of picture text -->
Pointer 1 fDEI
Pointer 2 fHLI
Count fA)
No
Pomter 1. ;;
Pointer 1 + 1
Pomter 2 = fA) = FF fhe.)
Pointer 2 + 1
Count = Count - 1
fA)=O
<!-- End of picture text -->

10-13

---

<!-- page:353 -->
###### Source Program:
The calling program starts the Stack at memory location 0080. sets the starting addresses of the stnngs to 0050 and 0060. respectively. gets the string length from memory location 0040. calls the pattern match subroutine. and places the result into memory location 0041. 

|ORG|o||
|---|---|---|
|LD|SP.80H|:START STACKAT LOCATION 0080|
|LD|DE.60H|:GET STARTING ADDRESS OF STRING 1|
|LD|HL.50H|:GET STARTING ADDRESS OF STRING 2|
|LD|A.(40H)|:GET STRING LENGTH|
|CALL|PMTCH|:CHECK FOR MATCH|
|LD|(41Hl.A|:SAVE MATCH INDICATOR|
|HALT|||

The subroutine determines if the two strings are the same. 

||ORG|20H||
|---|---|---|---|
|PMTCH:|LD|8.A|:COUNT = STRING LENGTH|
||LD|C,OFFH|:MARK = FF (HEX) FOR NO MATCH|
|CHCAR:|LD|A.(DE)|:GET CHARACTER FROM STRING 1|
||CP|(HU|:IS THERE A MATCH WITH STRING 27|
||JR
INC|NZ,DONE
DE|:NO, DONE-STRINGS D.O NOT MATCH|
||INC|HL||
||DJNZ|CHCAR||
||LD|C,O
|:MARK = ZERO. STRINGS MATCH|
|DONE.|LD
RET|AC||

Subroutine Documentation: 

:SUBROUTINE PMTCH 

:PURPOSE: PMTCH DETERMINES IF TWO 

- . STRINGS ARE EQUIVALENT 

:INITIAL CONDITIONS: STARTING ADDRESSES 

OF STRINGS IN DE AND HL, 

LENGTH OF STRINGS IN ACCUMULATOR 

:FINAL CONDITIONS: 0 IN A IF 

STRINGS MATCH. FF IN A OTHERWISE 

:REGISTERS USED: A.B,D,E.H,L 

:SAMPLE CASE: 

STARTING CONDITIONS: (HU = 0050. (DE) = 0060. (A) = 2 (0050) = 36, (0051) = 39 

(0060) = 36, (0061) = 39 

FINAL CONDITIONS: (A) =0 SINCE THE STRINGS MATCH 

**10-14**

---

<!-- page:354 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|1)
Calling program|||||
|0000
|31
||LD|SP,80H|
|0001|80||||
|0002|00||||
|0003|11||LD|DE,60H|
|0004|60||||
|0005|00||||
|0006|21||LD|HL,50H|
|0007|50||||
|0008|00||||
|0009|3A||LD|A.(40H)|
|OOOA|40||||
|OOOB|00||||
|OOOC|CD||CALL|PMTCH|
|0000|20||||
|OOOE|00||||
|OOOF|32||LD|(41H!.A|
|0010|41||||
|0011|00||||
|0012|76||HALT||
|2)
Subroutine|||||
|0020|47|PMTCH:|LD|B,A|
|0021|OE||LD|C,OFFH|
|0022|FF||||
|0023|1A|CHCAR:|LD|A,(DE)|
|0024|BE||CP|(HU|
|0025|20||JR|NZ,DONE|
|0026|06||||
|0027|13||INC|DE|
|0028|23||INC|HL|
|0029|10||DJNZ|CHCAR|
|002A|F8||||
|002B|OE||LD|C,O|
|002C|00||||
|0020|79|DONE:|LD|A.C|
|002E|C9||RET||

This subroutine, like the preceding ones, changes all of the flags. You should generally assume that a subroutine call changes the flags unless it IS specifically stated otherwise. If the main program needs the old flag values (for later checking!. it must save them In the Stack prior to calling the subroutine. This is accomplished with the PUSH AF instruction. 

The subroutine is reentrant and changes all the main registers except C. 

This subroutine has three parameters - the two starting addresses and the length of the strings. These parameters use five general-purpose registers. 

**10-15**

---

<!-- page:355 -->
###### Multiple-Precision Addition
**Purpose:** Add two multiple-byte binary numbers. The length of the numbers in bytes is In the Accumulator. The starting addresses of the numbers are in Register Pairs DE and HL. The starting address of the result IS in Index Register IX. All the numbers begin with the least Significant bits. 

###### Sample Problem:
(A) 04 (DE) 51 (HL) 61 (IX) 71 (0051) C3 (0052) A7 (0053) 58 (0054) 2F (0061) 8S (0062) 35 (0063) DF (0064) 14 Result: (0071) = 78 (0072) = DD (0073) =3A (0074) =44 I.e. 2F58A7C3 + 14DF358S 443ADD78 

###### Flowchart:
<!-- Start of picture text -->
Count A
POinter 1 (DEI
POinter 2 (HLI
POinter 3 (IX)'
-ea 0
(POinter 3) :
(Pointer 1)
+ (Pointer 2)
---"l!""--'" + earrv (lhis step also produces new carry)
Pointer 1::: Pointer 1 + 1
POinter 2;= POinter2+1
Pointer 3== POlnter3+1
Count = Count - l
<!-- End of picture text -->

**10-16**

---

<!-- page:356 -->
###### Source Program:
The calling program starts the Stack at memory location 0080, sets the starting addresses of the vanous numbers to 0050,0060, and 0070, respectively, gets the length of the numbers from memory location 0040, and calls the multiple-precision addition subroutine. 

||ORG|o||
|---|---|---|---|
||LD
LD|SP.80H
HL,50H|;START STACK AT LOCATION 0080
:GET STARTING ADDRESS OF FIRST NUMBER|
||LD|DE.60H|:GET STARTING ADDRESS OF SECOND NUMBER|
||LD
LD
CALL
HALT|IX,70H
A,(40H)
MPADD|:GET STARTING ADDRESS OF RESULT
:GET LENGTH OF NUMBERS IN BYTES
:MULTIPLE-PRECISION ADDITION|
|The subr|outine pe
ORG|rforms multip
20H|le-precision binary addition.|
|MPADD;|LD
AND|B,A
A|:COUNT = LENGTH OF NUMBERS IN BYTES
:CLEAR CARRY TO START|
|ADDW:|LD
ADC
LD
INC
INC|A,(DE:
A,(HL)
(lXl.A
DE
HL|:GET WORD FROM FIRST NUMBER
:ADD WORD FROM SECOND NUMBER
:STORE ONE WORD OF RESULT|
||INC|IX||
||DJNZ
RET|ADOW||

Subroutine Documentation: 

:SUBROUTINE MPADD 

:PURPOSE. MPADD ADDS TWO 

- . MULTIPLE-BYTE BINARY NUMBERS 

:INITIAL CONDITIONS; STARTING ADDRESSES 

- OF NUMBERS IN D AND E, HAND L. STARTING ADDRESS OF RESULT IN IX, 

- LENGTH OF NUMBERS IN A 

;REGISTERS USED; A,B,D,E,H,L.IX 

;SAMPLE CASE: 

- STARTING CONDITIONS. (HL) = 0050, (DE) = 0060, (IX) = 0070, (A) = 2, (0050) = C3. (0051) = A7, (0060) = B8, (0061) = 35 

- FINAL CONDITIONS: (0070) = 7B, (0071) = DO 

**10-17**

---

<!-- page:357 -->
**Object Program"** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|1)
Calling program||||
|0000|31
|LD|SP.80H|
|0001|80|||
|0002|00|||
|0003|21|LD|HL,50H|
|0004|50|||
|0005|00|||
|0006|11|LD|DE.60H|
|0007|60|||
|0008|00|||
|0009|DD|LD|IX,70H|
|OOOA|21|||
|OOOB|70|||
|OOOC|00|||
|OOOD|3A|LD|A,(40H)|
|OOOE|40|||
|OOOF|00|||
|0010|CD|CALL|MPADD|
|0011|20|||
|0012|00|||
|0013|76|HALT||
|2)
Subroutine||||
|0020|47|LD|B,A|
|0021|A7|AND|A|
|0022|lA|LD|A,(DE)|
|0023|8E|ADC|A,(HL)|
|0024|DO|LD|(IXl.A|
|0025|77|||
|0026|00|||
|0027|13|INC|DE|
|0028|23|INC|HL|
|0029|DD|INC|IX|
|002A|23|||
|002B|10|DJNZ|ADDW|
|002C|F5|||
|002D|C9|RET||

We use Index Register IX to hold the result address. Try changing the program to use Register Pair BC for this purpose. What happens to the counter? 

We could also place the result address at the top of the Stack. The instruction EX (SPl.HL exchanges the top of the Stack and Register Pair HL. Change the program so that it uses thiS instruction, but remember to increment all three pOinters after each Iteration. 

This subroutine has four parameters - three addresses and the length of the numbers. Six 8-blt registers and the 16-bit Index Register IX are used for passing parameters. 

**10-18**

---

<!-- page:358 -->
###### PROBLEMS
Note that you are to write both a calling program for the sample problem and a properly documented subroutine. 

###### 1) ASCII to Hex
**Purpose:** Convert the contents of the Accumulator from the ASCII representation of a hexadecimal digit to the 4-blt binary representation of the digit. Place the result Into the Accumulator. 

###### Sample Problems:
a. (A) 43 'C' Result: (A) OC b. (A) 36 '6' Result: (A) 06 

###### 2) Length of an ASCII Message
**Purpose:** Determine the length of an ASCII-coded message. The starting address of the string of characters in which the message IS located is In Register Pair HL The message Itself starts with an ASCII STX character (hex 02) and ends with ASCII ETX (hex 03). Place the length of the message (the number of characters between the STX and the ETX) into the Accumulator. 

###### Sample Problem:
(Hl) 0041 (0041) 49 (0042) 02 STX (0043) 47 'G' (0044) 4F '0' (0045) 03 ETX Result: (A) 02 

###### 3) Check Even Parity in ASCII Characters
**Purpose:** Check the even parity of a string of ASCII characters. The length of the string 

is In the Accumulator and the starting address of the string is in Register Pair HL If the panty of all the characters in the string IS correct clear the Accumulator: otherwise, set the Accumulator to FF hex (all ones). 

###### Sample Problems:
a. (A) 03 (Hl) 0042 (0042) 81 (0043) 82 (0044) 33 Result: (A) 00, since all the characters have even parity b. (A) 03 (HU 0042 (0042) 81 (0043) 86 (0044) 33 Result: (A) FF, since the character In memory location 0043 does not have even parity 

**10-19**

---

<!-- page:359 -->
###### 4) String Comparison
**Purpose:** Compare two strings of ASCII characters to see which IS larger (i.e., which would follow the other in 'alphabetlcal' ordering). 

The length of the strings IS In the Accumulator; the starting address of string 1 is In Register Pair HL and the starting address of string 2 is In Register Pair DE. If string 1 IS larger than or equal to string 2. clear the Accumulator; otherwise, set the Accumulator to FF hex (all ones). 

**Sample Problems:** 

a, (A) 03 (DE) 0060 (HL) 0050 (0050) 43 'C' (0051) 41 'A' (0052) 54 T (0062) 42 'B' (0063) 41 'A' (0064) 54 T Result (A) = 00, since CAT IS 'larger than BAT b. (A) 03 (DE) 0060 (HL) 0050 (0050) 44 'D' (0051) 4F '0' (0052) 47 'G' (0060l 44 'D' (0061) 4F '0' (0062) 47 'G' Result (A) = 00, since the two strings are equal c. (A) 03 (DE) 0060 (HU 0050 (0050) 43 'C' (0051) 41 'A' (0052) 54 T (0060) 43 'C' (0061) 55 'U' (0062) 54 T 

Result (A) = FF (hex!. since CUT is 'larger' than CAT 

###### 5) Decimal Subtraction
**Purpose:** Subtract one multiple-digit decimal (BCD) number from another. The length of the numbers (in bytes) IS In the Accumulator and the starting addresses of the numbers are In Register Pairs DE and HL. Subtract the number with the starting address In HL from the one with the starting address In DE. The starting address of the result is in Index Register IX. All the numbers begin with the least significant digits. The sign of the result IS returned In the Accumulator - zero if the result IS positive. FF (hex) if It is negative. 

**10-20**

---

<!-- page:360 -->
###### Sample Problem:
<!-- Start of picture text -->
(A) 04
(DE) 0050
(HU 0060
(IX) 0070
(0050) 85
(0051) 19
(0052) 70
(0053) 36
(0060) 59
(0061) 34
(0062) 66
(0063) 12
Result: (A) 00 (positive)
(0070) 26
(0071) 85
(0072) 03
(0073) 24
I.e.. 36701985
12663459
+ 24038526
<!-- End of picture text -->

**10-21**

---

<!-- page:361 -->
###### REfERENCES
1. Other examples of this technique (for the 8080 microprocessor) are In S. Mazor and C. Pitchford, "Develop Cooperative Microprocessor Subroutines," Electronic Design, June 7,1978, pp. 116-118. 

10-22

---

<!-- page:362 -->
###### Chapter 11 INPUT/OUTPUT
There are two problems In the design of input/output sections: one IS how to interface peripherals to the computer and transfer data. status. and control signals: the other IS how to address I/O devtces so that the CPU can select a particular one for a data transfer. Clearly. the first problem is both more complex and more interesting. We will therefore discuss the Interfacing of peripherals here and _leave_ addressing to a more hardware-oriented book. 

In theory. the transfer of data to or from an I/O device is similar to the transfer of data to or from memory. In fact. we can consider the memory as Just another I/O _device._ The memory is. _however._ special for the following reasons: 

- 1) It operates at almost the same speed as the processor. 

- 2) It uses the same type of signals as the CPU. The only Circuits usually needed to interface the memory to the CPU are drivers. _receivers._ and _level_ translators. 

- 3) It requires no special formats or any control signals besides a ReadlWrite pulse. 

- 4) It automatically latches data sent to it 

- 5) Its word length is the same as the computer·s. 

Most I/O devices do not _have_ such convenient features. They may operate at speeds much slower than the processor: for example. a teletypewriter can transfer onlY 10 characters per second, while a slow processor can transfer 10.000 characters per second. The range of speeds is also _very_ wide - sensors may _provide_ one reading per minute. while _video_ displays or floppy disks may transfer 250.000 bits per second. Furthermore. I/O _devices_ may require continuous signals (motors or thermometers), currents rather than voltages (teletypewriters), or voltages at far different _levels_ than the signals used by the processor (gas-discharge displays). I/O _devices_ may also require special formats. protocols. or control signals. Their word lengths may be much shorter or much longer than the word length of the computer. These variations make the deSign of I/O sections difficult and mean that each peripheral presents its own special interfacing problem. 

We may. _however, provide_ a general description of _devices_ and interfacing methods. We may roughly separate _devices_ into three categories, based on their data rates: 

- 1) Slow _devices_ that change state no more than once per second. Changing their states typically requires milliseconds or longer. Such _devices_ Include lighted displays. sWitches. relays. and many mechanical sensors and actuators. 

- 2) Medium-speed _devices_ that transfer data at rates of 1 to 10.000 bits per second. Such _devices_ Include keyboards, printers, card readers. paper tape readers and punches. cassettes, ordinary communications lines, and many analog data acquiSItion systems. 

- 3) High-speed _deVices_ that transfer data at rates of over 10.000 bits per second. Such _devices_ include magnetic tapes. magnetic disks. high-speed line printers, hlghspeed communications lines, and _video_ displays. 

**11-1**

---

<!-- page:363 -->
The Interfacing of slow devices is simple. Few control signals **INTERFACING** are necessary unless the devices are multiplexed. i.e.. several **SLOW DEVICES** are handled from one port. as shown in Figures 11-1 to 11-4. Input data from slow devices need not be latched. since it remains stable for a long time interval. Output data must of course. be latched. The onlv problems with input are transitions that occur while the computer is reading the data. One-shots. cross-coupled latches. or software delay routines can smooth the transitions. 

A single port can handle several slow devices. Figure 11-1 shows a demultiplexer that automaticallv directs the next output data to the next device bv counting output operations. Figure 11-2 shows a control port that provides select inputs to a demultiplexer. The data outputs here can come in any order. but an additional output Instruction is necessary to change the state of the control port. Output demultiplexers are commonly used to drive several displays from the same output port. Figures 11-3 and 11-4 show the same alternatives for an input multiplexer. 

Note the differences between input and output with slow devices: 

- 1) Input data need not be latched. since the input device holds the data for an enormous length of time by computer standards. Output data must be latched. since the output device will not respond to data that is present for only a few CPU clock cycles. 

- 2) Input transitions cause problems because of their duration; brief output transitions cause no problems because the output devices (or the observers) react slowly. 

- 3) The major constraints on input are reaction time and responsiveness. the major constraints on output are response time and observability. 

Medium-speed devices must be synchronized in some way to **INTERFACING** the processor clock. The CPU cannot simplv treat these devices **MEDIUM·SPEED** as if they held their data forever or could receive data at any **DEVICES** time. Instead. the CPU must be able to determine when a device has new Input data or is ready to receive output data. It must also have a way of telling a device that new output data IS available or that the previous input data has been accepted. Note that the peripheral may be or contain another processor. The standard unclocked procedure is the handshake. Here the **IHANDSHAKEI** sender Indicates the availability of data to the receiver and transfers the data; the receiver completes the handshake by acknOWledging the reception of the data. The receiver may control the situation by initially requesting the data or by indicating ItS readiness to accept data; the sender then sends the data and completes the handshake by Indicating that data is available. In either case. the sender knows that the transfer has been completed successfully and the receiver knows when new data is available. 

**11-2**

---

<!-- page:364 -->
<!-- Start of picture text -->
Data Outputs 0
Data Bus )
Output Data
~
Port Inputs
Data Outputs 1
Strobe )
y
Port SelectIon Logic
Demultiplexer
Data Outputs 2
Clock >
y
Select
Counter Data Outputs 3
Inputs
)
The Counter controls where the Demultiplexer sends the data.
<!-- End of picture text -->

Figure 11-1. An Output Demultiplexer Controlled by a Counter 

<!-- Start of picture text -->
Data Outputs .. 0
)
Data Data
? Port .Inputs
Data Outputs 1
>
Oa ta Bus
Demultiplexer
Data Outputs ..2
)
Control Select Data Outputs 3
~ Port Inputs ..
)
The-  CPU sends control information to the Control Port; that port detennjnes
where the Demultiplexer sends the data.
<!-- End of picture text -->

Figure 11-2. An Output Demultiplexer Controlled by a Port 

11-3

---

<!-- page:365 -->
<!-- Start of picture text -->
Oata Inputs 0
Data Bus (
~ InputPort OataOutputs
Data Inputs 1
- ~
Port SeIec:tion Logic
Multiplaxar
A Data  Inputs 2
Cock 3
~
Salact
Countar Data Inputs 3
Inputs
~
<!-- End of picture text -->

The Countar controls which input the Multiplexer lJllleS to the Input Port. 

Figure 11-3. An Input MUltiplexer Controlled by a Counter 

<!-- Start of picture text -->
Dat8 Inputs 0
Input Data  Bus ~
""- Data Data
~ Port Outputs
A Data Ihputs 1
Multiplexer
Data Inputs 2
..
.l
~
Output Data Bus
Control Selsct
i .. Oata Inputs 3
Port Inputs
;/
~
The control information which the CPU sends to the Control Port (with an output oparationi
determines which input the Muhiplexar routes to the Oata Port.
<!-- End of picture text -->

Figure 11-4. An Input Multiplexer Controlled by a Port 

**11-4**

---

<!-- page:366 -->
Figures 11-5 and 11-6 show typical input and output operations using the handshake method. The procedure whereby the CPU checks the readiness of the peripheral before transferring data is called "polling" Clearly. polling can occupy a large amount of processor time if there are many I/O devices. There are several ways of providing the handshake signals. Among these are: 

- Separate dedicated I/O lines. The processor may handle these as additionalI/O ports or through special lines or interrupts. The zao processor does not have serial I/O lines. but the zao ParaliellnputiOutput device' (or PIO) does. 

- Special patterns on the I/O lines. These may be single start and stop bits or entire characters or groups of characters. The patterns must be easy to distinguish from background nOise or inactive states. 

|ISTROBEI|
|---|

We often call a separate I/O line that indicates the availability of data or the occurrence of a transfer a "strobe" A strobe may. for example. clock data into a latch or fetch data from a buffer. 

Many peripherals transfer data at regular intervals; i.e.. synchronously. Here the only problem is starting the process by lining up to the first Input or marking the first output. In some cases. the peripheral provides a clock input from which the processor can obtain timing information. 

Transmission errors are a problem with medium-speed devices. Several methods can lessen the likelihood of such errors; they include: 

|**REDUCING**
|
|---|
|**TRANSMISSION**
**ERRORS**|

- Sampling input data at the center of the transmission interval 

- in order to avoid edge effects; that IS. keep away from the edges where the data is changing. 

- Sampling each input several times and using majority logic such as best three out of five. 1 

- Generating and checking parity; an extra bit is used that makes the number of 1 bits in the correct data even or odd. 

• Using other error detecting and correcting codes such as checksums. LRC (longitudinal redundancy check). and CRC (cyclic redundancy check).2 ~=~~~ High-speed devices that transfer more than 10.000 bits per **INTERFACING** second require special methods. The usual technique is to con- **HIGH·SPEED** struct a special-purpose controller that transfers data directly **DEVICES** between the memory and the I/O device. This process is called **DIRECT** direct memorv access (DMA). The DMA controller must force **MEMORY** the CPU off the busses. provide addresses and control signals **ACCESS** to the memorv. and transfer the data. Such a controller will be fairly complex. typically consisting of 50 to 100 chips. although LSI devices are now available.<sup>3</sup> The CPU must initially load the Address and Data Counters in the controller so that the controller will know where to start and how much to transfer. 

11-5

---

<!-- page:367 -->
<!-- Start of picture text -->
Input
Acknowledge
Data Bus Data
CPU
~
Data Readv
a) Peripheral provides data and Data Ready signal to computer I/O section.
Input
Acknowledge
Data Bus Data
Penpheral
Data Ready
<!-- End of picture text -->

<!-- Start of picture text -->
bi CPU reads Data Readv signal from I/O section (this may be a hardware interrtJpt connection).
Input
Acknowledge
Data Bus Data
Peripheral
Data Ready
ci CPU reads data from I/O section,
Input
Acknowledge
Data Bus Data
Data Ready
d) CPU sends Input Acknowledge signal to I/O sectIon, which then provides Input Acknowledge signal
to Peripheral (this may be a hardware connection).
<!-- End of picture text -->

Figure 11-5. An Input Handshake 

11-6

---

<!-- page:368 -->
<!-- Start of picture text -->
......._ ......__-,Output Ready
Data Bus Data
CPU
Penpheral provides Penpheral Readv sIgnal to computer I/O sectIon.
Output Ready
Data Bus Data
Penpheral
Peripheral Ready
CPU reads Penpheral Ready sIgnal from 110 section (this may be a hardware Interrupt connection),
Output Ready
Data Bus Data
"
Peripheral Ready
CPU sends data to Penpheral.
Output Ready
Data Bus Data
.
Peripheral Ready
<!-- End of picture text -->

al Penpheral provides Penpheral Readv sIgnal to computer I/O sectIon. 

bi CPU reads Penpheral Ready sIgnal from _110_ section (this may be a hardware Interrupt connection), 

ci CPU sends data to Penpheral. 

d) CPU sends Output Ready signal to Penpheral (this may be a hardware connection). 

Figure 11-6. An Output Handshake 

11-7

---

<!-- page:369 -->
###### TIMING INTERVALS ([)ElAYS)
**USES OF TIMING INTERVALS** 

One problem that we will face throughout the discussion of In- **USES OF** put/output is the generation of timing intervals with specific **TIMING** lengths. Such intervals are necessary to debounce mechanical **INTERVALS** switches (to smooth their Irregular transitions). to provide pulses with specified lengths and frequencies for displays. and to provide timing for devices that transfer data regularly (for example. a teletypewriter that sends or receives one bit everv 9.1 msl. 

<!-- Start of picture text -->
METHODS
FOR
PRODUCING
TIMING
INTERVALS
<!-- End of picture text -->

We can produce timing Intervals in several wavs: 

- 1) In hardware with one-shots or monostable multivibrators. These devices produce a single pulse of fixed duration in response to a pu Ise input. 

- 2) In a combination of hardware and software with a flexible programmable timer such as the **zao** Counter-Timer Circuit (or CTC) for Z80 based microcomputers. as described in An Introduction to Microcomputers: Volume 2 - Some Real Microprocessors. The CTC can provide timing intervals of various lengths with a variety of starting and ending conditions. 

- 3) In software with delay routines. These routines use the processor as a counter. This is possible since the processor has a stable clock reference. but it clearly under-utilizes the processor. However. delay routines require no additional hardware and often use processor time that would otherwise be wasted. 

The choice among these three methods depends on your application. The software method is Inexpensive but may overburden the processor. The programmable timers are relatively expensive. but are easy to Interface and may be able to handle many complex timing tasks. 

**CHOOSING** A TIMING **METHOD** 

###### DELAY ROUTINES
A simple delay routine works as follows: 

Step 1) Load a register with a specified value. 

Step 2) Decrement the register. Step 3) If the result of Step 2 is not zero. repeat Step 2. 

**BASIC SOFTWARE** **DELAY** 

This routine does nothing except use time. The amount of time used depends upon the execution time of the various instructions. The maximum length of the delay is limited by the size of the register; however. the entire routine can be placed Inside a similar routine that uses another register. and so on. 

The following example uses Register C and the Accumulator to provide delays as long as 255 ms. The chOice of registers is arbitrary. You may. in fact. find the use of a register pair (e.g.. BC) more convenient. A PUSH BC instruction at the start of the 

**TRANSPARENT DELAY ROUTINE** 

delay routine and a POP BC at the end will result In a routine that does not affect any registers at all. Such a routine IS said to be "transparent" to the calling program. Note that the PUSH and POP instructions must be included in the time budget 

**11-8**

---

<!-- page:370 -->
###### EXAMPLE
###### Delay Program Using Accumulator
**Purpose:** The program provides a delay of 1 ms times the contents of Accumulator. **Flowchart:** 

<!-- Start of picture text -->
Count = MSCNT
Count = Count - 1
(A) =(A)- 1
No
<!-- End of picture text -->

**The value of MSCNT depends on the speed of the CPU and the memory cycle.** 

11-9

---

<!-- page:371 -->
###### Source Program:
DELAY: LD C.MSCNT :GET COUNT FOR 1 MS DELAY DLY1' DEC C :COUNT = COUNT -1 JR NZ.DLYl :CONTINUE UNTIL COUNT = ZERO DEC A :DECREMENT NUMBER OF REMAINING MS JR NZ.DELAY :CONTINUE UNTIL NUMBER OF MS = ZERO RET 

###### Object Program:
|Memorv Location
(Hex)|Memorv Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|0030|OE|DELAY:|LD|C.MSCNT|
|0031|MSCNT||||
|0032|00|DLY1:|DEC|C|
|0033|20||JR|NZ.DLYl|
|0034|FD||||
|0035|3D||DEC|A|
|0036|20||JR|NZ.DELAY|
|0037|F8||||
|0038|C9||RET||

###### Time Budget:
|In|struction|Number of Times Executed|
|---|---|---|
|LD|C.MSCNT|(A)|
|DEC|C|(A) x MSCNT|
|JR|NZ.DLYl|(A) x MSCNT|
|DEC|A|(A)|
|JR
RET|NZ.DELAY|(A)|

The total time used should be (A) x 1 ms. If the memory IS operating at full speed. the Instructions require the following numbers of clock cYcles. 

|LD|C.MSCNT|7|
|---|---|---|
|DEC|C or DEC A|4|
|JR|NZ|70r12|
|RET||10|

The alternative times for JR are for the condition being met (12) or not met (7). 

Ignoring the CALL and RET instructions (which occur only once). the program takes: 

(A) x (7+16 x MSCNT - 5 + 16) - 5 

clock cycles. The -5's are caused by the fact that JR takes less time during the final Iteration when the condition is not met. 

So. to make the delay 1 ms. 

13 + 16 x MSCNT = Nc 

cycles per millisecond. At the **~~zao~~ DELAY** = 4000. so: **LOOP CONS'rANT** 16 x MSCNT = 3987 

where Nc IS the number of clock cycles per millisecond. At the standard 4 MHz Z80 clock rate. Nc = 4000. so: 

IMSCNT - 249 (hex F9) at a Z80 clock rate of 4 MHzl 

**11-10**

---

<!-- page:372 -->
###### SIMPLE I/O DEVICES
###### THE zeo PARALLEL INPUT/OUTPUT CIRCUIT (PIO)
The key element in most Z80 Input/output sections IS the Z80 Parallel Input/Output Circuit or PIO. This device combines latches, buffers, flip-flops, and other logic circuits needed for handshaking and other simple interfacing techniques. The PIO contains many logic connections, certain sets of which can be selected according to the contents of programmable registers. Thus, the deSigner has the eqUivalent of a Circuit DeSigner's Casebook under his control. The initialization phase of the program places the appropriate values into registers to select the required logic connections. An input/output section based on PIOs can handle many different applications, and changes or corrections can be made in software rather than by rewIring. 

Figure 11-7 is the block diagram of a PIO. The deVice contains two nearly identical 8-blt ports - A, which IS usually an input port. and B, which IS usually an output port. Each port (see Figure 11-8) contains: 

- An 8-bit Data Output register 

- An 8-bit Data Input register 

- A 2-bit Mode Control register, which indicates whether the port IS In an output. input. bidirectional. or control mode 

**PIO REGISTERS AND CONTROL LINES** 

- An 8-bit Input/Output Control register, which determines whether the corresponding data pins are inputs (1) or outputs (0) in the control mode 

- Two control lines (STB and ROY) that are configured by the Mods Control register. These lines can be used for the handshaking signals shown in Figures 11-5 and 11-6. 

- A 2-bit Mask Control register (used only in the control mode) that determines the active polarity of the inputs and whether they will be logically ORed or ANDed to form an interrupt signal 

- An 8-bit Mask register (used only in the control model that determines which port lines will be monitored to form the interrupt signal 

- An 8-bit Vector Address register used with the interrupt system 

For now, we will be concerned only with the Mode Control registers, the Input/Output Control registers, and the control lines. We will discuss the interrupt-related features of the PIO in Chapter 12. 

The meanings of the bits In the various control and mask registers are related to the underlying hardware and are entirely arbitrary as far as the assembly language programmer is concerned. You must either memorize them or look them up In this chapter and in Chapter 12. 

Each PIO occupies four input port addresses and four output port 

addresses. The B/A SEL (Port B or A select) and C/O SEL (Control 

or Data Select) lines choose one of the four ports as described in 

Table 11-1. Most often, designers attach address bit AO to the B/A SEL input and address bit A1 to the C/O SEL input. The PIO then occupies four consecutive port addresses as described in the last column of Table 11-1. 

Clearlv there are far more internal control registers than there are port addresses for them, In fact. all the control registers for each port occupy one address according to the C/O SEL connection. So some of the data bits sent to a control register are actually used for addressing purposes. Note the following situations (see Table 11-2): 

DO = 0 means that the remaining data bits are loaded into the Interrupt Vector register. 

**11-11**

---

<!-- page:373 -->
<!-- Start of picture text -->
+5V GND <I>
~ ~ ~ Penpheral
Interface
~
B
Intemal :.- Data or
Control -  , Control
CPU
Logic
Interface ,............, Port A
~ B r-V I/O -
Data L_ }HandShake
8us Internal --
CPU 8us '---
8us I/O " ......-
Pia 6 B ,_. Data or
Control J • Control
lines Port 8
~ I/O
~
Interrupt } Handshake
Control
~ 3
Interrupt
Control lines
<!-- End of picture text -->

Figure 11-7 PIO Block Diagram (Courtesy of Zilog) 

11-12

---

<!-- page:374 -->
<!-- Start of picture text -->
Mode Input/Output
Control Reg Select Reg
(2 Bits! ~ (8 Bitsl
« )?
Intemal8us Data Output ... Penpheral 8-Bit
L-- ~ (8RegBits! I-- ..,) Data or
Control Bus
.A- -
Mask
Control 12RegBitsl "V -" (2MeskRegBitsl InputData .. Data (8RegBits! Input <::-.
~
READ\
t Handshake
Handshake
Interrupt Requests ....1---1 Control
Lines
Logic 14-- }
<!-- End of picture text -->

Figure 11-8. Block Diagram of PIO Port (Courtesy of Zilogl 

**11-13**

---

<!-- page:375 -->
Table 11-1. PIO Addresses 

|CONTROL OR
DATA SELECT|PORT B OR A
SELECT|REGISTER
ADDRESSED|PORT ADDRESS
(STARTING WITH PIOADD)|
|---|---|---|---|
|0|0|Data Register A|PIOADD|
|0|1|Data Register B|PIOADD+1|
|1|0|Control A|PIOADD+2|
|1|1|Control B|PIOADD+3|
|The port add|resses assume t|hat C/D SEL IS tied|to Al and B/A SEL to AO.|

Table 11-2. Addressing of PIO Control Registers 

|REGISTER|ADDRESSING|
|---|---|
|MODE CONTROL
INPUT/OUTPUT CONTROL|D3 = D2 = D1 = DO = 1
NEXT WORD AFTER MODE CONTROL
SETS MODE 3|
|MASK CONTROL REGISTER|D3 = 0, D2 = 01 = DO = 1|
|INTERRUPT MASK REGISTER|NEXT WORD AFTER MASK CONTROL
REGISTER ACCESSED WITH D4 = 1|
|INTERRUPT ENABLE|D3=02=0, D1 =DO=1|
|INTERRUPT VECTOR|00= 1|

03 = 0, D2 = D1 = DO = 1 means that the remaining data bits are loaded into the Mask Control register. If D4 = 1, the next control word is loaded into the Interrupt Mask register. Interrupts can be enabled or disabled with D3 = 02 = 0, D1 = DO = 1. 

D3 = D2 = D1 = DO = 1 means that the remaining data bits are loaded into the Mode Control register. If 07 = 06 = 1 (control model. the next control word is loaded into the Input/Output Control register. 

- This sharing of an external address means that: 

- 1) The programmer must be very careful of the order of operations. The meaning of a particular Output instruction depends on the sequence in which it occurs. 

- 2) The programmer should document the PIO configuration in detail. The device is complex, and a reader is unlikely to be able to make much sense out of the sequence of operations that configures it. 

We should note that one usually configures the control registers of the PIO just once in the initialization phase of the program. The rest of the program then uses only the PIO data registers. 

**11-14**

---

<!-- page:376 -->
###### PIO MODe CONTROL
(Pi'O'\ ~ 

The mode of operation of a PIO is established by writing a control (Pi'O'\ word to the PIO in the form shown in Figure 11-1. Table 11-3 de~ scribes the meanings of the various modes and the control words required to establish them. Note that bits 05 and 04 are not used. When power IS turned on. the PIO comes up in mode 1 (input). 

We may summarize the modes as follows: 

###### 1) Mode 0 - OUTPUT 

<!-- Start of picture text -->
PIO
OUTPUT
MODE
<!-- End of picture text -->

Writing data Into the port Output register latches the data and **OUTPUT** causes it to appear on the port Data Bus. The READY (ROY) **MODE** line goes high to indicate Data Ready: it remains high until the peripheral sends a rising edge on the STROBE (STB) line to indicate Data Accepted or Device Ready. The rising edge of STB causes an interrupt if the Interrupt has been enabled. 

**PIO INPUT MODE** 

- 2) Mode 1 -INPUT 

The peripheral latches data into the port Input register using the STROBE signal. The rising edge of STB causes an Interrupt (if enabled) and deactivates ROY. When the CPU reads the 

data. ROY goes high to indicate Data Accepted or Input Register Empty. Note that the peripheral can strobe data into the register regardless of the state of ROY. The programmer must thus handle the problem of overrun. Le.. new data being placed Into the register before the old data IS read. 

3) Mode 2 - BIDIRECTIONAL 

This mode uses all four handshake lines. so It is allowed only on Port A. The Port A ROY and STB signals are used for output control and the Port B ROY and STB signals are 

**PIO BIDIRECTIONAL MODE** 

used for Input control. The only difference between this mode and a combination of modes 0 and 1 is that data from the Port A Output register IS enabled onto the port Data Bus only when A STB is active. This allows the Port A bus to be used bidirectionally under the control of A STB (Output Data Request) and B STB (Input Data Available). Note that the B side control signals are governed bY Input Register A in this mode. 

###### 4) Mode 3 - CONTROL 

This mode does not use the ROY and STB signals. It is intended for status and control applications in which each bit has an individual meaning. When mode 3 IS selected. the next control word sent to the PIO defines the directions of the port data bits (Figure 11-9l. A '1' in a bit position makes the corresponding bus line an input. while a '0' makes it an output. 

<!-- Start of picture text -->
PIO
CONTROL
MODE
PIO
DIRECTIONS IN
CONTROL MODE
<!-- End of picture text -->

**11-15**

---

<!-- page:377 -->
<!-- Start of picture text -->
Set Mode
Ml MO Mode
~
0 0 Output When selecting Mode 3. the next word must
0 1 Input set the I/O Register:
1 0 Bidirectional
1 1 Bit Control
~
I/O = 1 Sets bit to Input
I/O =  0 Sets bit to Output
<!-- End of picture text -->

<!-- Start of picture text -->
PIO Mode Meening .Control Word
(Binaryl (Hexl
0 Output 00001111 OF
1 Input 01001111 4F
2 Bidirectional 10001111 BF
3 Control 11001111 CF
<!-- End of picture text -->

**Note that bits 4 and 5 are not used and could have any values.** 

Figure 11-9. Mode Control for the ZSO PIO 

<!-- Start of picture text -->
FEATURES OF
PIO MODES
<!-- End of picture text -->

Note the following features of the PIO modes: 

- 1) In modes 0.1, and 2 the peripheral indicates Data Ready. DeVice Ready. or Data Accepted with a rising edge on the STB line. This edge also causes an interrupt if the Interrupt IS enabled. 

- 2) In modes 0.1. and 2 the PIO indicates Data Ready. Input Buffer Empty. or Data Accepted by sending ROY high. This signal remains high until the next rising edge on STB. 

- 3) Only Port A can be used bidirectionally. If Port A IS In mode 2 (bidirectional), Port B can only be in mode 3 (cantrall since no handshake lines are available. 

- 4) The control mode (3) IS the only mode In which the Input/Output Control register IS used. Otherwise. the entire port IS used for either Input or output. 

- 5) There is no way for the processor to determine if a pulse has occurred on STB if interrupts are not being used. The PIO is designed for use In interrupt-driven rather than polling systems (see Chapter 12). STB should be tied low if it is not being used. 

- 6) The processor cannot directly control the ROY lines. The ROY line on a port goes !:!.!@1 when data is transferred to or from the port and goes Iowan the rising edge of STB. 

- 7) The contents of the data Output register can be read if the port is in the output or bidirectional mode. If the port IS In the control mode. the output register data from the lines assigned as outputs can be read. The contents of control registers cannot be read. 

- S) If the ROY output IS tied to the STB input on a port in the output mode. ROY will go high for one clock period after each output operation. This brief pulse can be used to multiplex displays as shown In Figure 11-1. 

**11-16**

---

<!-- page:378 -->
###### CONFIGURING THE PIO
The program must select the logic connections In the PIO before transfernng data to or from it. This selection (or configuration) is usually part of the startup routine. Note that the PIO comes up in the Input mode with all interrupts disabled and Inhibited and control signals deactivated (low) when power IS turned on. However. the PIO does not have a RESET Input and does not necessarily return to the reset state when the CPU IS reset. The steps in PIO configuration are: 

- 1) Establish the mode of operation by writing the appropriate control words to the Mode Control register. Interrupt control as well as I/O mode Information may have to be sent. 

|**STEPS IN**|
|---|
|**CONFIGURING A**
**PIO**|

- 2) If In mode 3. establish the directions of the I/O pins by writing a control word to the Input/Output Control register. This word must follow the control word that selected mode 3. 

Let us now look at some examples of configuring a PIO without Interrupts: 

- 1) OUTPUT PORT 

||LD
OUT|A.00001111 B
(PIOCRBl.A|:MAKE PORT B OUTPUT|
|---|---|---|---|
|2)|INPUT PORT|||
||LD
OUT|A.01 001111 B
(PIOCRAl.A|:MAKE PORT A INPUT|
|3)|BIDIRECTIONAL|PORT||
||LD
OUT|A.10001111 B
(PIOCRAl.A|:MAKE PORT A BIDIRECTIONAL|

Remember that only Port A can be bidirectional and that Port B must then be a control port. 

- 4) CONTROL PORT. ALL INPUTS 

||LD
OUT||A.11001111 B
(PIOCRAl.A|:MAKE PORT A CONTROL|
|---|---|---|---|---|
||LD
OUT||A.OFFH
(PIOCRAl.A|:ALL BITS INPUTS|
|5)|CONTROL PO|RT.|ALL OUTPUTS||
||LD
OUT||A.11001111 B
(PIOCRBl.A|:MAKE PORT B CONTROL|
||SUB
OUT||A
(PIOCRBl.A|:ALL BITS OUTPUTS|
|6)|CONTROL PO|RT.|LINES 1.5.6 INP|UTS; LINES 0.2.3.4.7 OUTPUTS|
||LD
OUT||A.11001111 B
(PIOCRAl.A|:MAKE PORT A CONTROL|
||LD
OUT||A.01100010B
(PIOCRAl.A|:L1NES 1.5.6. INPUTS-0.2.3.4.7 OUTPUTS|

11-17

---

<!-- page:379 -->
###### zao INPUT/OUTPUT INSTRUCTIONS
**ZSO** **_1/0_ INSTRUCTIONS** 

The Z80 microprocessor has an extensive set of Input/Output **ZSO** **_1/0_** instructions. All I/O instructions use 8-bit device addresses. **INSTRUCTIONS** thus allowing up to 256 input ports and 256 output ports. But remember that each PIO occupies four output port addresses and four input port addresses. 

The I/O instructions can be grouped as follows: 

- 1) Instructions that use absolute addressing. IN A. (portl and OUT (portlA transfer eight bits of data between the Accumulator and the port addressed by the second byte of the instruction. 

- 2) Single-byte instructions that use register Indirect addressing. IN reg. (C) and OUT (Cl,reg transfer eight bits of data between the specified register and the port addressed by Register C. 

- 3) Block I/O instructions. INI and OUTI transfer eight bits of data between the memory location addressed by Register Pair HL and the port addressed by Register C. Both instructions then increment Register Pair HL and decrement the byte counter in Register B. The Z flag IS set if B IS decremented to zero and reset otherwise. INO and OUTO are the same instructions except that they decrement Register Pair HL instead of Incrementing it. 

- 4) Repeated.Block I/O instructions. INIR and OTIR repeat the effects of INI and OUTI. respectively. until B IS decremented to zero. INOR and OTOR have the same relationship to INO and OUTO. 

You should note the following features of each group of instructions: 

<!-- Start of picture text -->
1':1:":/0::::------.,
~~~R~~~~L~~
ADDRESSING
1/0
INSTRUCTIONS
WITH INDIRECT
ADDRESSING
<!-- End of picture text -->

- 1) Instructions with absolute addressing. 

   - Data is always transferred to or from the Accumulator. 

   - No flags are affected. 

   - The port address is part of the program memory and cannot be changed if that memory is read-only. 

- 2) Single-byte instructions with register indirect addressing. 

   - Data can be transferred to or from any of the primary 8- bit registers (A.B.C.O.E.H.U. However. remember that Register C contains the port address. 

   - IN reg.(C) sets the Sign (S). Zero (Zl. and Parity (P/O) flags according to the value of the Input data. The Carry flag (C) is not modified. but the Half Carry (H) and Negative (N) flags are reset. OUT (Cl,reg does not affect any flags. 

**11/0 DRIVER I** 

- The port address is always in Register C. This address is not part of the program memory and cou Id be a parameter for an I/O subroutine (or I/O driver)' One I/O driver could thus be used In several different applications or with several similar I/O devices in the same application. 

**11-18**

---

<!-- page:380 -->
- 3) Block I/O instructions. • Data is always transferred to or from the memory location addressed by Register Pair HL. 

**BLOCK I/O INSTRUCTIONS** 

- The Z (Zero) flag is set if Register B is decremented to zero and cleared otherwise. The S (Sign), P/O (Panty)' and H (Half Carry) flags are affected. but their final values are uncertain. 

- The port address IS always In Register C. Here again. this address could be a parameter for an I/O dnver. 

- Register B IS an B-blt counter. Thus. the repeated Block I/O instructions can transfer a maximum of 256 bytes. This differs from the Block Move and Block Compare instructions. which use Register Pair BC as a 16-blt counter and can handle up to 65K bytes. 

Some examples of the various I/O instructions (without any timing considerations) are: 

- 1) Load the Accumulator from Input Port 2. 

**I/O INSTRUCTION** **EXAMPLES** 

a. USing absolute addressing IN A.(2) b. Using register indirect addreSSing LD C.2 IN A.(C) 

- 2) Store the contents of the Accumulator In Output Port 5. 

a. USing absolute addreSSing OUT (5),A b. Using register Indirect addreSSing LD C.5 OUT (C),A 3) Load memory location 0040 from Input Port 2. a. Using absolute addressing IN A.(2) :GET DATA LD (40H),A :STORE DATA b. Using register indirect addressing LD C.2 :GET PORT NUMBER IN A.(C) :GET DATA LD (40H),A ;STORE DATA c. USing block I/O LD C.2 :GET PORT NUMBER LD HLAOH :GET MEMORY DESTINATION INI :GET DATA 

**11-19**

---

<!-- page:381 -->
|4)|Store the|contents|of memory|location 0040 in OutPUt t'ort 5.|
|---|---|---|---|---|
||a. Using|absolute a|ddressing||
|||LD|A.(40H)|:GET DATA|
|||OUT|(5),A|:SEND DATA|
||b. Using|register in
|direct addr
|essing
|
|||LD|C.5|:GET PORT NUMBER|
|||LD|A,(40H)|:GET DATA|
||c. Using|OUT
block 110|(C),A||
|||LD|C.5|:GET PORT NUMBER|
|||LD|HLAOH|;GET MEMORY SOURCE|
|||OUTI||;SEND DATA|
|5)|Load me|mory locati|ons 0040|through 0047 from Input Port 2.|
||a. Using|absolute a
|ddressing
||
|||LD|HLAOH|;GET STARTING ADDRESS OF DATA|
|||LD|B.8|;BYTE COUNTER=8|
||INBYTE:|IN|A,(2)|;FETCH DATA BYTE|
|||LD|(HL),A|;STORE BYTE IN MEMORY|
|||INC|HL||
|||DJNZ|INBYTE||
||b. Using|block I/O|||
|||LD|HLAOH|;GET STARTING ADDRESS OF DATA|
|||LD|B.8|;BYTE COUNTER=8|
|||LD|C,2|:GET PORT NUMBER|
||INBYTE:|INI|||
||C. USing|JR
repeated b
|NZ,INBYT
lock I/O
|E|
|||LD|HL,40H|;GET STARTING ADDRESS OF DATA|
|||lD|B,8|;BYTE COUNTER=8|
|||LD|C,2|:GET PORT NUMBER|
|||INIR||:MOVE INPUT BYTES TO MEMORY|

**11·20**

---

<!-- page:382 -->
|6)
Send the 
a. USing|contents 
absolute 
|of memory loc
addressing
|ations 0040 through 0047 to Output Port 5.|
|---|---|---|---|
||LD|HL40H|:GET STARTING ADDRESS OF DATA
|
||LD
|B.8
|:GET BYTE COUNTER|
|OTBYTE:|LD
|A.(HL)
|:FETCH BYTE FROM MEMORY
|
||OUT
|(51.A
|:OUTPUT BYTE|
||INC|HL||
||DJNZ|OTBYTE||
|b. Using|block I/O|||
||LD|HLAOH|:GET STARTING ADDRESS OF DATA|
||LD|B.8|:GET BYTE COUNTER|
||LD
|C.5|:GET PORT NUMBER
|
|OTBYTE:|OUTI||:OUTPUT BYTE FROM MEMORY|
||JR|NZ.OTBYTE||
|C. USing|repeated|block I/O||
||LD|HLAOH|:GET STARTING ADDRESS OF DATA
|
||LD|B.8|:GET BYTE COUNTER|
||LD|C.5|:GET PORT NUMBER|
||OTIR||:OUTPUT BYTES FROM MEMORY
~=~~~~|
|Note that the 

|repeated 
|Block I/O inst
|ructions operate con-
**USING BLOCK**

|
|tlnuously.
Y|ou
cann|ot
provide
a|ny
timing
between
**I/O INSTRUCTIONS**|

tlnuously. You cannot provide any timing between transfers. Thus. these Instructions cannot be used unless 

the peripheral operates at the same speed as the processor or timing is handled separately in hardware. Ways to handle timing In hardware include forcing the processor Into Walt states or buffering the data. Note that the Block I/O instructions all place the contents of the byte counter (Register B) on the top half of the Address Bus during the actual I/O transfer. In output operations. Register B is decremented first. The byte counter value IS then available to external circuitry. 

An obvious application for Block I/O instructions is the configuration of PIOs. Several words must often be sent to a control register to determine operating mode. select pin directions. and establish the interrupt system. No timing problems occur. since PIOs operate at the same speed as the CPU. We will discuss the configuration of Z80 PIOs and serial Interfaces (SIOs) With Block I/O instructions later In this chapter and In Chapter 12. 

In subsequent I/O examples. we will use mainly the instructions with absolute addressIng. You can easily substitute the instructions with register indirect addreSSing as long as you remember to initialize Register C. We will occasionally Indicate applications for the Block I/O instructions. 

**11-21**

---

<!-- page:383 -->
<!-- Start of picture text -->
+5V
0
.1>
'1>
To CPU " -
PIO )
r
()
Pushbutton -1 1
<!-- End of picture text -->

Figure 11-10. A Pushbutton Circuit 

###### EXAMPLES
###### A Pushbutton Switch
**Purpose:** To Interface a single pushbutton switch (or a single-pole. single-throw (SPST) sWitch) to a Z80 microprocessor. The pushbutton IS a mechanical switch that provides a single contact closure (i.e.. a logic zero) while pressed. 

###### Circuit Diagram:
Figure 11-10 shows the circuitry required to interface the pushbutton. It uses one bit of a Z80 PIO that acts as a buffer: no latch is needed. since the pushbutton remains closed for many CPU clock cycles. Pressing the button grounds the PIO Input bit The pullup resistor ensures that the input bit is one if the button IS not being pressed. 

###### Programming Examples:
We will perform two tasks With this circuit They are: 

a) Set a memory location based on the state of the button. b) Count the number of times that the button is pressed. 

**Task 1:** Determine sWitch closure. 

- **Purpose:** Set memory location 0040 to one if the button IS not being pressed. and to zero if It IS being pressed. 

###### Sample Clises:
- 1) Button open (i.e.. not pressed) 

   - Result = (0040) = 01 

- 2) Button closed (i.e. pressed) 

   - Result = (0040) = 00 

**11-22**

---

<!-- page:384 -->
###### Flowchart:
<!-- Start of picture text -->
(0040) = 0
Input and mask
pushbutton
data
(00401 = 1
<!-- End of picture text -->

###### Source Program:
LD A.Ol00llllB :MAKE PORT A INPUT OUT (PIOCRAl.A LD HL.40H :MARKER =0 LD (HU,O IN A.(PIODRA) :READ BUTTON POSITION AND MASK ;IS BUTTON CLOSED (O)? JR Z,DONE ;YES, DONE INC (HU ;NO. MARKER = 1 DONE: HALT 

**11-23**

---

<!-- page:385 -->
**Object Program:** 

|Memory Location
(Hex)|Memory Contents
(Hex)|I
(|nstruction
Mnemonic)|
|---|---|---|---|
|0000|3E|LD|A.Ol00llllB|
|0001|4F|||
|0002|03|OUT|(PIOCRA).A|
|0003|PIOCRA|||
|0004|21|LD|HL,40H|
|0005|40|||
|0006|00|||
|0007|36|LD|(HU,O|
|0008|00|||
|0009|DB|IN|A.(PIODRA)|
|OOOA|PIODRA|||
|OOOB|E6|AND|MASK|
|OOOC|MASK|||
|0000|28|JR|Z,DONE|
|OOOE|01|||
|OOOF|34|INC|(HU|
|0010|76|HALT||

The port addresses PIOCRA and PIODRA depend on how the PIO is connected in your microcomputer. The PIO control lines are not used In this example. In fact. we could place the A side of the PIO In the control mode With the starting sequence: 

LD A.ll00l111B :MAKEPORT A CONTROL OUT (PIOCRA).A LD A.OFFH :ALL BITS INPUTS OUT (PIOCRA).A 

MASK depends on the bit to which the pushbutton IS connected; It has a one In the button position and zeros elsewhere. 

|Button Position|Mask|
|---|---|
|(Bit Number)|Binary
Hex|
|0|00000001
01|
|1|00000010
02|
|2|00000100
04|
|3|00001000
08|
|4|00010000
10|
|5|00100000
20|
|6|01000000
40|
|7|10000000
80|

If the button is attached to bit 0 or bit 7 of the Input port. the program can use a Shift instruction to set the Carry and thereby determine the button's state. For example. 

|Bit 7|||
|---|---|---|
|IN|A.(PIODRA)|:READ BUnON POSITION|
|RLA
JR|NC.DONE|:IS BUnON CLOSED (ZERO)?
:YES. DONE|
|Bit 0|||
|IN|A,(PIODRA}|:READ BUnON POSITION|
|RRA
JR|NC,DONE|;IS BUnON CLOSED (ZERO)?
:YES. DONE|

**11-24**

---

<!-- page:386 -->
The procedure for bit 7 is even simpler if we have the address of the PIO data register in Register C. This is because the Input instructions using register indirect addressing (e.g.. IN A,(C)) affect the Sign flag. The required sequence is: 

.§.!.!l. (PIODRA in Register C) IN A,(C) :READ BUTTON POSITION JP P,DONE :DONE IF BUTTON CLOSED (ZERO) 

If the button is attached to bits 6 or 7 of the input port. the program can use the Sign bit to determine the button's state. For example. 

Bit 7 IN A, (PIODRAl :READ BUTTON POSITION AND A :IS BUTTON CLOSED (ZERO)? JP P.DONE ;YES. DONE 

IN A,(port} does not affect the flags: therefore, we must use the AND A instruction to set the flags without changing the Accumulator. 

Bit 6 IN A,(PIODRA) :READ BUTTON POSITION ADD A.A :IS BUTTON CLOSED (ZERO)? JP P.DONE :YES, DONE 

RLA cannot be used because it does not affect the Sign bit. 

**11-25**

---

<!-- page:387 -->
**Task 2:** Count switch closures. 

**Purpose:** Count the number of button closures by incrementing memory location 0040 after each closu reo 

###### Sample Case:
Pressing the button ten times after the start of the program should give (0040) = OA 

Note: In order to count the number of times that the button has been pressed. we must be sure that each closure causes a single transition. However. a mechanical pushbutton does not produce a single transition for each closure. because the mechanical contacts bounce back and forth before settling Into their final positions. We can use a one-shot to eliminate the bounce or we can handle It In software. 

The program can debounce the pushbutton by waiting after it finds a closure. The reqUired delay IS called the debouncing time and IS part of the specifications of the pushbutton. It IS 

**DEBOUNCING IN SOFTWARE** 

tYPically a few milliseconds long. The program should not examine the pushbutton durIng this period because It might mistake the bounces for new closures. The program may either enter a delay routine like the one described previously or may simply perform other tasks for the specified amount of time. 

Even after debouncing. the program must still wait for the present closure to end before looking for a new closure. ThiS procedure avoids double counting. The following program uses a software delay of 1 ms to debounce the pushbutton. You may want to try varYing the delay or eliminating It entirely to see what happens. To run thiS program. you must also enter the delay subroutine into memory starting at location 0030. 

###### Flowchart:
<!-- Start of picture text -->
Count =0
No
Count =  Count + 1
Debounce button
with 1 ms walt
<!-- End of picture text -->

**11-26**

---

<!-- page:388 -->
###### Source Program:
LD A.Ol00llll B :MAKE PORT A INPUT OUT (PIOCRAl.A LD HLAOH LD (HL).O :CLOSURE COUNT = ZERO CHKCL: IN A. (PIODRA) :READ BunON POSITION AND MASK :IS BUnON BEING PRESSED (D)? JR NZ.CHKCL :NO. WAIT UNTIL IT IS INC (HL) ;YES. INCREMENT CLOSURE COUNT CALL DELAY :WAIT 1 MS TO DEBOUNCE CHKOP: IN A.(PIODRA) :READ BUnON POSITION AND MASK :IS BUnON STILL BEING PRESSED (D)? JR Z.CHKOP ;YES. WAIT FOR RELEASE JR CHKCL :NO. LOOK FOR NEXT CLOSURE 

###### Object Program:
|Memory Location
(Hex)|Memorv Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|0000|3E||LD|A.Ol00lll1B|
|0001|4F||||
|0002|D3||OUT|(PIOCRAl.A|
|0003|PIOCRA||||
|0004|21||LD|HLAOH|
|0005|40||||
|0006|00||||
|0007|36||LD|(HL).O|
|0008|00||||
|0009|DB|CHKCL:|IN|A.(PIODRA)|
|OOOA|PIODRA||||
|OOOB|E6||AND|MASK|
|OOOC|MASK||||
|DODD|20||JR|NZ.CHKCL|
|OOOE|FA||||
|OOOF|34||INC|(HU|
|0010|CD||CALL|DELAY|
|0011|30||||
|0012|00||||
|0013|DB|CHKOP;|IN|A.(PIODRA)|
|0014|PIODRA||||
|0015|E6||AND|MASK|
|0016|MASK||||
|0017|28||JR|Z.CHKOP|
|0018|FA||||
|0019|18||JR|CHKCL|
|001A|EE||||

The three instructions beginning with the label CHKOP are used to determine when the sWitch reopens. 

Clearly we do not really need a PIO for this simple interface. An addressable tn-state buffer wou Id do the Job at far lower cost. 

11-27

---

<!-- page:389 -->
###### A Toggle Switch
**Purpose:** To interface a single-pole. double-throw (SPOT) toggle switch to a Z80 microprocessor. The toggle IS a mechanical device that is either in the normally closed (NC) position or the normally open (NO) position. 

###### Circuit Diagram:
**DEBOUNCING WITH CROSS·COUPLED** NAND GATES 

Figure 11-11 shows the circuitry required to Interface the **DEBOUNCING** switch. Like the pushbutton. the switch uses one bit of a Z80 **WITH** PIO that serves as an addressable buffer. Unlike the button. the **CROSS·COUPLED** switch may be left in either position. Typical program tasks are NAND GATES to determine the switch position and to see if the position has changed. Either a one-shot with a pulse length of a few milliseconds or a pair of crosscoupled NAND gates (see Figure 11-12) can debounce a mechanical switch. 

The circuits will produce a single step or pulse In response to a change in switch position even if the switch bounces before settling into its new position. 

###### Programming Examples:
We will perform two tasks involving this circuit. They are: 

- 1) Set a memory location to one when the switch is closed. 

- 2) Set a memorv location to one when the state of the sWitch changes. 

**Task 1:** Wait for switch to close. 

**Purpose:** Memorv location 0040 is zero until the switch is closed and then is set to one: that is. the processor clears memory location 0040. walts for the sWitch to be closed. and then sets memory location 0040 to one. 

The sWitch could be marked Run/Halt. since the processor will not proceed until the switch is closed. 

###### Flowchart:
<!-- Start of picture text -->
lOO4OJ = 0
(0040J = 1
<!-- End of picture text -->

**11-28**

---

<!-- page:390 -->
<!-- Start of picture text -->
+5V
To CPU
SWitch Debounce Pia
Circuit
NO
<!-- End of picture text -->

Figure 11-11. A Toggle SWitch Circuit 

<!-- Start of picture text -->
+5V
To I/O Port (Pial
SWItch
- -
<!-- End of picture text -->

Figure 11-12. A Debounce Circuit Based on Cross-coupled NAND Gates 

**11-29**

---

<!-- page:391 -->
###### Source Program:
LD A.01001111B :MAKE PORT A INPUT OUT (PIOCRA),A LD HLAOH LD (HU.O :MARKER = ZERO WAITC: IN A.(PIOORA) :READ SWITCH POSITION AND MASK ;IS SWITCH CLOSED (ZERO)? JR NZ.WAITC :NO. WAIT FOR SWITCH TO CLOSE INC (HU :YES. MARKER = 1 HALT 

###### Object Program:
|Memorv Location
(Hex)|Memorv Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|0000|3E||LD|A.01001111B|
|0001|4F||||
|0002|03||OUT|(PIOCRA),A|
|0003|PIOCRA||||
|0004|21||LD|HLAOH|
|0005|40||||
|0006|00||||
|0007|36||LD|(HU,O|
|0008|00||||
|0009|DB|WAITC:|IN|A.(PIODRA)|
|OOOA|PIODRA||||
|OOOB|E6||AND|MASK|
|OOOC|MASK||||
|0000|20||JR|NZ,WAITC|
|OOOE|FA||||
|OOOF|34||INC|(HU|
|0010|76||HALT||

11-30

---

<!-- page:392 -->
**Task 2:** Wait for sWitch to change. 

**Purpose:** Memory location 0040 remains zero until the sWitch position changes: I.e.. the processor walts until the sWitch changes. then sets memory location 0040 to 1. 

**Flowchart:** 

|**Source **|**Program:**
|(401 = 0
Old data =
**switch position**
New data=
**switch position**
(401 = 1

|
|---|---|---|
||LD|A.Ol00llllB
;MAKE PORT A INPUT|
||OUT
|(PIOCRAl.A
|
||LD|HL,40H|
||LD|(HL).O
:MARKER = ZERO|
||IN|A.(PIODRA)
:GET OLD SWITCH POSITION|
||AND|MASK|
||LD|B.A|
|SRCH:|IN
AND|A,(PIODRA)
MASK
:GET NEW SWITCH POSITION|
||CP|B
;ARE NEW AND OLD POSITIONS THE SAME?|
||JR|Z.SRCH
:YES. WAIT|
||INC
HALT|(HL)
:NO. MARKER = ONE|

**11-31**

---

<!-- page:393 -->
**Object Program:** 

|Memory Location
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic!|
|---|---|---|---|
|0000
|3E
|LD|A.01001111B|
|0001|4F|||
|0002|03|OUT|(PIOCRAl.A|
|0003|PIOCRA|||
|0004|21|LD|HL,40H|
|0005|40|||
|0006|00|||
|0007|08|IN|A.(PIODRA)|
|0008|PIODRA|||
|0009|E6|AND|MASK|
|OOOA|MASK|||
|0008|47|LD|8.A|
|OOOC|08
SRCH:|IN|A.(PIOORA)|
|0000|PIOORA|||
|OOOE|E6|AND|MASK|
|OOOF|MASK|||
|0010|88|CP|8|
|0011|28|JR|Z.SRCH|
|0012|F9|||
|0013|34|INC|(HL)|
|0014|76|HALT||

A Subtract or Exclusive OR could replace the Compare in the program. Either of these Instructions would. however. change the contents of the Accumulator. The Exclusive OR would be useful if several SWitches were attached to the same Pia. since it would produce a one bit for each switch that changed state. How would you rewrite thiS program so as to debounce the switch in software? 

11-32

---

<!-- page:394 -->
<!-- Start of picture text -->
S7 A7
AS
S
l ~ 0 34 2 1 .. ~ A4ASA3A2A1 PIO ~ To CPU
AO
Common
-- --
<!-- End of picture text -->

Figure 11-13. A Multiple-Position SWitch 

**A Multiple-Position (Rotary, Selector, or Thumbwheell Switch** 

**Purpose:** To Interface a multiple-position sWitch to a microprocessor. The lead corresponding to the switch position IS grounded. while the other leads are high (logic ones). 

###### Circuit Diagram:
Figure 11-13 shows the circuitry required to Interface an 8-posltlon sWitch. The sWitch uses all eight data bits of one side of a PIG. TYPical tasks are to determine the position of the sWitch and to check whether or not that position has changed. Two special situations must be handled: 

- 1) The sWitch IS temporarily between positions so that no leads are grounded. 

- 2) The sWitch has not yet reached ItS final position. 

The first of these situations can be handled by waiting until the input is not all ones. I.e.. until a switch lead is grounded. We can handle the second situation by examining the switch again after a delay (such as 1 or 2 seconds) and only accepting the Input when It remains the same. This delay will not affect the responsiveness of the system to the switch. We can also use another SWitch (i.e.. a Load sWitch) to tell the processor when the selector sWitch should be read. 

###### Programming Examples:
We will perform two tasks involVing the circuit of Figure 11-13. These are: 

- a) Monitor the switch until it is In a definite position. then determine the posItion and store its binary value in a memory location. 

- b) Walt for the position of the SWitch to change. then store the new position in a memory location. 

If the SWitch IS in a position. the lead from that position IS grounded through the common line. Pullup resistors on the input lines aVOid problems caused by noise. 

**11-33**

---

<!-- page:395 -->
Table 11-3. Data Input vs. Switch Position 

|SWihPOSii||Data Input|
|---|---|---|
|tc ton|Binary|Hex|
|0|11111110|FE|
|1|11111101|FD|
|2|11111011|FB|
|3|11110111|F7|
|4|11101111|EF|
|5|11011111|DF|
|6|10111111|BF|
|7|01111111|7F|

**Task 1:** Determine switch position. 

**Purpose:** The program waits for the sWitch to be In a specific position and then places the number of that posItion Into memory location 0040. 

Table 11-3 contains the data Inputs corresponding to the various switch positions. This scheme IS inefficient. since It requires eight bits to distinguish among eight different posItIOns. 

A TTL or MOS encoder could reduce the number of bits needed. Figure 11-14 shows a cirCUit uSing the 74LS148 TTL 8-to-3 encoder<sup>4</sup> We attach the sWitch outputs in Inverse order. since the 74LS148 deVice has active-low inputs and outputs. The output of 

<!-- Start of picture text -->
USING
A TTL
ENCODER
<!-- End of picture text -->

the encoder cirCUit IS a 3-blt representation of the sWitch position. Many switches include encoders so that their outputs are coded. usually as a BCD digit (in negative logic!. 

The encoder produces active-low outputs. so. for example. switch position 5. which IS attached to Input 2. produces an output of 2 in negative logic (or 5 In posItive logic!. You may want to verify the double negative for yourself. 

<!-- Start of picture text -->
7 iQ
6 1,
01 t 0 5 423 1 '5121'4is3 74LS146 Encoder 8-10-3 °2~,0 0 :: A2A,Ao PIO ~To CPU
17
Common
"::?'
<!-- End of picture text -->

Figure 11-14. A Multiple-POSItIOn Switch with an Encoder 

**11-34**

---

<!-- page:396 -->
###### Flowchart:
<!-- Start of picture text -->
Data =
SWltch position
Position~O
Shift data
nght 1 bit
Yes
Position =
Positkln + 1 (0040) = PositIon
<!-- End of picture text -->

###### Source Program:
||LD
OUT|A,01001111B
(PIOCRAl.A|;MAKE PORT A INPUT|
|---|---|---|---|
|CHKSW:|IN|A,(PIODRA)|:GET SWITCH DATA|
||CP|OFFH|;IS SWITCH **IN** A POSITION?|
||JR|Z,CHKSW|;NO, WAIT FOR A POSITION|
||LD|B,O|:SWITCH POSITION = ZERO|
|CHPOS.|RRA||;IS NEXT BIT GROUNDED POSITION?|
||JR|NC,DONE|;YES, SWITCH POSITION FOUND|
||INC
JR|B
CHPOS|;NO, INCREMENT SWITCH POSITION|
|DONE:|LD
LD
HALT|HLAOH
(HL),B|;STORE SWITCH POSITION|

**11-35**

---

<!-- page:397 -->
**Object Program:** 

|Memorv Location
(Hex)|Memorv Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|3E|LD|A.01001111B|
|0001|4F|||
|0002|03|OUT|(PIOCRA).A|
|0003|PIOCRA|||
|0004|DB
CHKSW:|IN|A,(PIODRA)|
|0005|PIODRA|||
|0006|FE|CP|OFFH|
|0007|FF|||
|0008|28|JR|Z.CHKSW|
|0009|FA|||
|OOOA|06|LD|B.O|
|OOOB|00|||
|OOOC|1F
CHPOS:|RRA||
|0000|30|JR|NC.DONE|
|OOOE|03|||
|OOOF|04|INC|B|
|0010|18|JR|CHPOS|
|0011|FA|||
|0012|21
DONE:|LD|HLAOH|
|0013|40|||
|0014|00|||
|0015|70|LD|(HU.B|
|0016|76|HALT||

Suppose that a faulty switch or defective PIO results in the input always being OFF16. How could you change the program so that it would detect this error? 

There IS an unconditional jump. JR CHPOS. In the source program. Can vou change the Initial conditions so as to make this Instruction unnecessary? 

This example assumes that the sWitch is debounced in hardware. How would you change the program to debounce the sWitch in software? 

11-36

---

<!-- page:398 -->
**Task 2:** Walt for switch position to change. 

**Purpose:** The program waits for the sWitch position to change and places the new position (decoded) into memory location 0040. The program walts until the switch reaches its new position. 

**Flowchart:** 

<!-- Start of picture text -->
Old data =
Position =  -1
SWitch posi~ion
Shift data right 1 bit
New data = Position =
SWitch position Position + 1
(0040) = PositIon
<!-- End of picture text -->

**11-37**

---

<!-- page:399 -->
###### Source Program:
||LD
OUT|A,01001111B
(PIOCRA),A|:MAKE PORT A INPUT|
|---|---|---|---|
|CHFST|IN|A,(PIODRA)|:GET SWITCH DATA|
||CP|OFFH|:IS SWITCH IN A POSITION?|
||JR|Z,CHFST|:NO, WAIT UNTIL IT IS|
||LD|B,A||
|CHSEC:|IN
CP|A,(PIODRA}
OFFH|:GET NEW SWITCH DATA
:IS SWITCH IN A POSITION?|
||JR|Z.CHSEC|:NO, WAIT UNTIL IT IS|
||CP|B|:IS POSITION SAME AS BEFORE?|
||JR|Z,CHSEC|:YES, WAIT FOR IT TO CHANGE|
||LD|B.OFFH|:SWITCH POSITION = -1|
|CHPOS.|INC
RRA
|B|;INCREMENT SWITCH POSITION
:IS NEXT BIT GROUNDED POSITION?|
||JR
LD
LD
HALT|C,CHPOS
HL40H
(HLLB|:NO, KEEP LOOKING FOR GROUNDED POSITION
:STORE SWITCH POSITION|

**11-38**

---

<!-- page:400 -->
**Object Program:** 

|Memorv Location
(Hex)|Memorv Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|3E||LD|A.Ol00llllB|
|0001|4F||||
|0002|D3||OUT|(PIOCRAl.A|
|0003|PIOCRA||||
|0004|DB|CHFST|IN|A,(PIODRA)|
|0005|PIODRA||||
|0006|FE||CP|OFFH|
|0007|FF||||
|0008|28||JR|Z,CHFST|
|0009|FA||||
|OOOA|47||LD|B.A|
|OOOB|DB|CHSEC:|IN|A,(PIODRA)|
|OOOC|PIODRA||||
|DODD|FE||CP|OFFH|
|OOOE|FF||||
|OOOF|28||JR|Z,CHSEC|
|0010|FA||||
|0011|B8||CP|B|
|0012|28||JR|Z,CHSEC|
|0013|F7||||
|0014|06||LD|B.OFFH|
|0015|FF||||
|0016|04|CHPOS;|INC|B|
|0017|IF||RRA||
|0018|38||JR|C,CHPOS|
|0019|FC||||
|001A|21||LD|HLAOH|
|001B|40||||
|001C|00||||
|001D|70||LD|(HU.B|
|DOlE|76||HALT||

An alternative method for determining if the switch is in a position is: 

CHKSW: IN A,(PIODRA) INC A JR Z,CHKSW 

Why does this work? What happens to the input data? 

**11-39**

---

<!-- page:401 -->
###### A Single LED
**Purpose:** To interface a single light-emitting diode to a zao microprocessor. The LED can be attached so that either a logic zero or a logic one turns it on. 

###### Circuit Diagram:
Figure 11-15 shows the circuitry required to interface an LED. The LED lights when its anode IS positive with respect to its cathode (Figure 11-15a). Therefore, YOU can either light the LED by grounding the cathode and having the computer supply a one to the anode (Figure 11-15b) or by connecting the anode to +5 volts and having the computer supply a zero to the cathode (Figure 11-15cl. Using the cathode IS the most common approach. The LED is brightest when It operates from pulsed currents of about 10 or 50 mA applied a few hundred times per second. LEOs have a very short turn-on time (in the microsecond range) so they are well sUited to multiplexing (operating several from a Single port). LED circuits usually need peripheral or transistor dnvers and current-limiting resistors. MaS devices normally cannot dnve LEOs directly and make them bnght enough for easy viewing. 

Note: The Pia has an output latch on each port. However. the B port is normally used for output. since it has somewhat more drive capability. In particular. the B port outputs are capable of driving Darlington transistors (providing 1.5 mA minimum at 1.5 V). Darlington transistors are high-gain transistors capable of switching large amounts of current at high speed: they are useful In driving solenoids, relays, and other deVices. 

**Task:** Turn the light on or off. 

**Purpose:** The program turns a single LED either on or off. 

A Send a LogiC One to the LED (turn a pOSitive display on or a negative display off). 

###### Source Program:
(form data initially) 

LD A.00001111 B :MAKE PORT B OUTPUT OUT (PIOCRBl.A LD A.MASKP :GET DATA FOR LED OUT (PIODRB),A :SEND DATA TO LED HALT 

An alternative uSing the control mode IS: 

LD A.11001111B :MAKE PORT B CONTROL OUT (PIOCRBl.A SUB A :MAKE ALL B LINES OUTPUTS OUT (PIOCRB),A LD A.MASKP :GET DATA FOR LED OUT (PIODRBl.A :SEND DATA TO LED HALT data) IN A, (PIODRB) :GET OLD DATA SET LED,A ;TURN ON LED BIT OUT (PIODRBl.A :SEND DATA TO LED HALT 

(update data) 

MASKP has a one bit In the LED position and zeros elsewhere. Note that we can read the PIO Data Output register when the PIO IS In the output mode. We can also read any combination of input data and output register data when the PIO is in the control mode: the combination is defined by the assignment of Inputs and outputs. 

**11-40**

---

<!-- page:402 -->
<!-- Start of picture text -->
R ~ A_nO_d-1e~lde
a) +svO~------------''VV'w BaSIC LED CircUItry, The resistor R should limit the maximum current to 50 rnA and ~t
the average current to 10 mA.
From CPU R
PIO Dnver
hI Interfacing an LED with positive logic. A iOglC T from the CPU turns the LED on.
r sv
~R
From CPU
PIO Dnver
cl Interfacing an LED with negatlve logic. A logic '0' from the CPU turns the LEO on. The driver or the CPU
may Invert the logic levels.
<!-- End of picture text -->

Figure 11-15. Interfacing an LED 

11-41

---

<!-- page:403 -->
###### Object Program:
|Memory Location
(Hex)|Memory Contents
(Hex)|(|Instruction
Mnemonic)|
|---|---|---|---|
||(form data initially)|||
|0000|3E|LO|A.0000ll11B|
|0001|OF|||
|0002|03|OUT|(PIOCRBl.A|
|0003|PIOCRB|||
|0004|3E|LD|A.MASKP|
|0005|MASKP|||
|0006|D3|OUT|(PIOORBl.A|
|0007|PIODRB|||
|0008|76|HALT||
||(update data)|||
|0009|OB|IN|A.(PIODRB)|
|OOOA|PIOORB|||
|OOOB|CB|SET|LEO.A|
|OOOC|LEO|||
|OOOD|D3|OUT|(PIOORB).A|
|OOOE|PIOORB|||
|OOOF|76|HALT||

B. Send a Logic Zero to the LEO !turn a positive display off or a negative displav on), 

The differences are that MASKP must be replaced by its logical complement MASKN and SET LEO.A must be replaced by RES LEOA Note that the second byte of the object code for SET LED.A and RES LED.A depends on the actual bit position to which the name LEO refers. 

MASKN has a zero bit In the LED position and ones elsewhere. 

**11-42**

---

<!-- page:404 -->
<!-- Start of picture text -->
B6 9
BS - f
From. CPU B4 e
.J\.
PIO B3 Dnvers d Display
-y
B2 c
B, b
BO a Common
__1__
l
6+sv
!Common- (Common-
87 may be used for decImal POlOt LED. Cathode I Anode)
<!-- End of picture text -->

Figure 11-16. Interfacing a Seven-Segment Display 

###### Seven-Segment LED Display
**Purpose:** To Interface a seven-segment LED display to a Z80 microprocessor. The display may be either common-anode (negative logicl or common-cathode (positive loglcl. 

###### Circuit Diagram:
Figure 11-16 shows the circuitry required to Interface a seven-segment display. Each segment may have one, two. or more LEOs attached in the same way. There are two ways of connecting the displays. One is tYing all the cathodes together to ground (see Figure 11-17a); this is a 

<!-- Start of picture text -->
COMMON-ANODE
OR
COMMON-CATHODE
DISPLAYS
<!-- End of picture text -->

"common-cathode" display. TYing all the anodes together to a POSitive voltage supply (see Figure 11-17bl is a "common-anode" display, and a logic zero at a cathode lights a segment. So the common-cathode display uses positive logic and the common-anode display negative logic. Either display requires appropriate drivers and resistors. 

The Common line from the display IS tied either to ground or to +5 volts. The display segments are customarily labelled: 

<!-- Start of picture text -->
a
b
9
e
d
<!-- End of picture text -->

**11-43**

---

<!-- page:405 -->
<!-- Start of picture text -->
a) Common-cathode
go----..It/'I/Ir---tiIDlIt-----,
eo-----~"'"""--t.tt_----...,
d o-----"rw--~ti----- ...
b o-----J\rw--~ti----- ...
oo------'\iM~--ti.H_----_...
- -
b) Common-anode +5V
go-----"M---ttllBI-----4j9
e  o------I\il\J\l---ti.H_------f
do-----J\rw--tfIIIltt-----...
co----'tN~-... IH----__f
bo----....l\M---HllIli-------1
oo-----..I'/i~---tt.tt_------I
<!-- End of picture text -->

Figure 11-17, Seven-Segment Display Organization 

**11-44**

---

<!-- page:406 -->
Table 11-4. Seven-Segment Representations of Decimal Numbers 

|Number|Hexadecimal Re|p.resentation|
|---|---|---|
||Common-cathode|Common-anode|
|0|3F|40|
|1|06|79|
|2|5B|24|
|3|4F|30|
|4|66|19|
|5|6D|12|
|6|7D|02|
|7|07|78|
|8|7F|00|
|9|67|18|

Bit 7 is always zero and the others are g. f. e. d. c. b. and a in decreasing order of slgnifi cance. 

Note: The seven-segment display IS widely used because it **SEVEN-SEGMENT** contains the smallest number of separately controlled seg- **REPRESENTATIONS** ments that can provide recognizable representations of all the decimal digits (see Figure 11-18 and Table 11-4). Seven-segment displays can also produce some letters and other characters (see Table 11-5). Better representations reqUire a substantially larger number of segments and more circuitry. 5 Since seven-segment displays are so popular. low-cost seven-segment decoder/drivers have become widelY available. The most popular devices are the 7447 common-anode driver and the 7448 common-cathode dnver<sup>6</sup> : these devices have Lamp Test Inputs (that turn all the segments on) and blanking inputs and outputs (for blanking leading or trailing zeros). 

**11-45**

---

<!-- page:407 -->
<!-- Start of picture text -->
0: Segments f. e, d. c, b. a ~ 3: Segments g. d. c, b. a Q!J
a 0
f b b
9
e c c
d d
1: Segments C, b ~ 4: Segments 9. f, C, b 2!:1
b f b
9
c c
2: Segments 9, e, d, b, a 2!) 5: Segments 9, f, d, C, a 2!)
a a
f
I,
9 9
e c
d d
<!-- End of picture text -->

Figure 11-18. Seven-Segment Representations of Decimal Digits 

**11-46**

---

<!-- page:408 -->
<!-- Start of picture text -->
6: Segments g, f, e, d. c. a  e!:' 8: Segments g. f. e, d. c, b. a ~
a a
b
9 9
e e
d d
Note that the alternate representation with a off may This is the same as LAMP TEST.
be reserved for the lower case letter 'b'. -
7: Segments c. b, a ~ 9: Segments g, f. c, b. a 2r'
a a
b b
9
An alternate has segment d on also.
<!-- End of picture text -->

Figure 11-18. Seven-Segment Representations of Decimal Digits (Continued) 

11-47

---

<!-- page:409 -->
Table 11-5. Seven-Segment Representations of Letters and Symbols Upper-case Letters 

|Letter|Hexadecimal Representation

|
|---|---|
||Common-cathode
Common-anode|
|A|77
08|
|C|39
46|
|E|79
06|
|F|71
OE|
|H|76
09|
|I|06
79|
|J|1E
61|
|L|38
47|
|0|3F
40|
|p|73
OC|
|U|3E
41|
|y|66
19|

Lower-case Letters and Special Characters 

||Hexadecimal Representation|
|---|---|
|Character||
||Common-cathode
Common-anode|
|b|7C
03|
|c|58
27|
|d|5E
21|
|h|74
OB|
|n|54
2B|
|a|5C
23|
|r|50
2F|
|u|1C
63|
|-|40
3F|
|7|53
2C|

**11-48**

---

<!-- page:410 -->
###### **Task 1:** Display a decimal digit. 

**Purpose:** Display the contents of memory location 0040 on a seven-segment display if it contains a decimal digit. Otherwise. blank the display. 

###### Sample Problems:
- a. (0040) = 05 

   - Result IS 5 on display 

- b. (0040) = 66 

Result is a blank display 

**Flowchart:** 

<!-- Start of picture text -->
Code Blank
Data (0040)
Code = (SSEG +
Dala)
Send code
to display
<!-- End of picture text -->

**11-49**

---

<!-- page:411 -->
###### Source Program:
||LD
OUT|A.00001111 B
(PIOCRBl.A|;MAKE PORT B OUTPUT|
|---|---|---|---|
||lD|B,BlANK|;GET BLANK CODE|
||lD|A,(40H)|;GET DATA|
||CP|10|:IS DATA A DECIMAL DIGIT?|
||JR|NC,DSPlY|:NO, DISPLAY BLANKS|
||LD|DE,SSEG|:GET BASE ADDRESS OF SEVEN-SEGMENT
,
TABLE|
||LD|H,O|:MAKE DATA INTO 16-BIT INDEX|
||LD|l,A||
||ADD|HL.DE|:ACCESS ELEMENT IN TABLE|
||LD|B,(HL)|:GET SEVEN-SEGMENT CODE|
|DSPlY:|lD|AB||
||OUT
HALT|(PIODRBl.A|:SEND CODE TO DISPLAY|

BLANK is 00 for a common-cathode display, FF for a common-anode display, An alternative procedure would be to put the blank code at the end of the table and replace all Improper data values with 10, I.e.. 

||lD|A,(40Hl|;GET DATA|
|---|---|---|---|
||CP|10|;IS DATA A DECIMAL DIGIT?|
||JR|C,CNVRT|:YES, CONVERT DIRECTLY TO SEVEN-SEGMENT|
||LD|A,10|:NO, GET INDEX FOR BLANK CODE|
|CNVRT:|LD|DE,SSEG|:GET BASE ADDRESS OF SEVEN-SEGMENT TABLE|

Table SSEG IS either the common-cathode or common-anode representation of the decimal digits from Table 11-4. 

**11-50**

---

<!-- page:412 -->
**Object Program:** 

|Memory Location
(Hex)|Memory Contents
(Hex)||Instruct
(Mnemo|ion
nic!|
|---|---|---|---|---|
|0000|3E||LD|A.OOOOllllB|
|0001|OF||||
|0002|D3||OUT|(PIOCRB),A|
|0003|PIOCRB||||
|0004|06||LD|B.BLANK|
|0005|BLANK||||
|0006|3A||LD|A.(40H)|
|0007|40||||
|0008|00||||
|0009|FE||CP|10|
|OOOA|OA||||
|OOOB|30||JR|NC.DSPLY|
|OOOC|08||||
|OOOD|11||LD|DE.SSEG|
|OOOE|20||||
|OOOF|00||||
|0010|26||LD|H.O|
|0011|00||||
|0012|6F||LD|L.A|
|0013|19||ADD|HL.DE|
|0014|46||LD|B.(HL)|
|0015|78|DSPLY'|LD|A.B|
|0016|D3||OUT|(PIODRBl.A|
|0017|PIODRB||||
|0018|76||HALT||
|0020-0029||SSEG:|(seven-s
table)|egment code|

Several displays may be multiplexed. as shown In Figure 11-19. A brief strobe on the B RDY line clocks the counter and directs data to the next display. Note that B RDY IS tied directly back to B STB. Le.. the ready line essentially provides ItS own acknowledgment. The timing of the PIO IS such that this connection results in a strobe with a duration of one clock period. Such a brief strobe is exactly what the counter requires. RESET starts the deCimal counter at nine so that the first output operation clears the counter and directs data to the first display. 

The follOWing program uses the delay routine to pulse each of ten common-cathode displays for 1 ms. 

11-51

---

<!-- page:413 -->
<!-- Start of picture text -->
O. C. B. and A (0 most significant. A
least significant) are the 4-bit output
from the counter. These 4 bits actiVate
the correspondingly numbered output
from the decoder. and hence the correspondingly numbered displav.
From CPU
PIO
B ROY
0
Oock
Decade C 4 to 10
Counter B Decoder/Dover
Reset A
<!-- End of picture text -->

Figure 11-19. Multiplexed Seven-Segment Displays 

11-52

---

<!-- page:414 -->
###### **Task 2:** Display ten decimal digits. 

**Purpose:** Display the contents of memory locations 0040 through 0049 on ten 7-segment displays that are multiplexed with a counter and a decoder. 

###### Sample Problem:
(0040) 66 (0041) 3F (0042) 7F (0043) 7F (0044) 06 (0045) 5B (0046) 07 (0047) 4F (0048) 6D (0049) 7D Display reads 4088127356 

###### Source Program:
||LD
OUT|A.00001111 B
(PIOCRB).A|;MAKE PORT B OUTPUT|
|---|---|---|---|
|DRUN:|LD|HLAOH|;POINT TO START OF DATA|
||LD|B.10|:NUMBER OF DISPLAYS=10|
||LD|C.PIODRB|;GET PORT NUMBER|
|DSPLY:|OUT1||;SEND DATA TO DISPLAY|
||CALL|DELAY|:WAIT 1 MS|
||JR|NZ.DSPLY|:COUNT DISPLAYS|
||JR|DRUN|;START ANOTHER SCAN|

Here we must select the PIO output mode. since the circuit uses the handshake signals. 

Note that OUTI sends the data to the output port addressed by Register C. Increments the address in Register Pair HL. and decrements the counter in Register B. We have assumed that subroutine DELAY does not affect the Z flag so that it can be used afterwards for a conditional branch. 

**11-53**

---

<!-- page:415 -->
###### Object Program:
|Memorv Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|3E|LO|A.00001111 B|
|0001|OF|||
|0002|03|OUT|(PIOCRBl.A|
|0003|PIOCRB|||
|0004|21
ORUN:|LO|HLAOH|
|0005|40|||
|0006|00|||
|0007|06|LD|B.10|
|0008|OA|||
|0009|OE|LD|C.PIOORB|
|OOOA|PIOORB|||
|OOOB|ED
DSPLY:|OUTI||
|OOOC|A3|||
|0000|CO|CALL|DELAY|
|OOOE|30|||
|OOOF|00|||
|0010|20|JR|NZ.OSPLY|
|0011|F9|||
|0012|18|JR|ORUN|
|0013|FO|||

**11-54**

---

<!-- page:416 -->
###### PROBLEMS
###### 1) An On-Off Pushbutton
**Purpose:** Each closure of the pushbutton complements (inverts) all the bits in memory location 0040. The location Initially contains zero. The program should continuouslY examine the pushbutton and complement location 0040 with each closure. You may wish to complement a display output port instead. so as to make the resu Its easier to see. 

###### Sample Case:
Location 0040 initially contains zero. 

The first pushbutton closure changes location 0040 to FF (hex). the second changes it back to zero. the third back to FF (hex). etc. Assume that the pushbutton is debounced in hardware. How would you Include debouncing In your program? 

###### 2) Debouncing a Switch in Software
**Purpose:** Debounce a mechanical switch by waiting until two readings. taken a debounce time apart. give the same result Assume that the debounce time (in ms) is in memory location 0040 and place the SWitch position into memory location 0041. 

###### Sample Problem:
(0040) = 03 causes the program to walt 3 ms between readings. 

###### 3) Control for a Rotary Switch
**Purpose:** Another SWitch serves as a Load SWitch for a four-position unencoded rotarY switch. The CPU walts for the Load switch to close (be zero). and then reads the position of the rotarY SWitch. This procedure allows the operator to move the rotary SWitch to ItS final position before the CPU tries to read It The program should place the pOSition of the rotarY SWitch into memory location 0040. Debounce the Load SWitch In software. 

###### Sample Problem:
Place rotary switch in position 2. Close Load switch. 

Result: (0040) = 02 

**11-55**

---

<!-- page:417 -->
###### 4) Record Switch Positions on lights
**Purpose:** A set of eight sWitches should have their positions reflected In eight LEOs. That is to say. if the switch is closed (zero). the LED should be on. otherwise the LED should be off. Assume that the CPU output port is connected to the cathodes of the LEOs. 

**Sample Problem:** 

SWITCH 0 CLOSED SWITCH 1 OPEN SWITCH 2 CLOSED SWITCH 3 OPEN SWITCH 4 OPEN SWITCH 5 CLOSED SWITCH 6 CLOSED SWITCH 7 OPEN Result: LED o ON LED 1 OFF LED 2 ON LED 3 OFF LED 4 OFF LED 5 ON LED 6 ON LED 7 OFF 

How would you change the program so that a switch attached to bit 7 of Port A of PIO #2 determines whether or not the displays are active (j.e., if the control switch is closed. the displays attached to Port B reflect the switches attached to Port A: if the control switch is open. the displays are always off)? A control switch is useful when the displays may distract the operator. as In an airplane. 

How would you change the program so as to make the control sWitch an on-off pushbutton; that IS. each closure reverses the previous state of the displays? Assume that the displays start In the active state and that the program examines and debounces the pushbutton before sending data to the displays. 

###### 5) Count on a Seven-Segment Display
**Purpose:** The program should count from 0 to 9 continuously on a seven-segment display. starting with zero. 

Hint: Try different timing lengths for the displays and see What happens. When does the count become visible? What happens if the display is blanked part of the time? 

**11-56**

---

<!-- page:418 -->
###### MORE COMPLEX I/O DEVICES
More complex I/O devices differ from simple keyboards. switches. and displays In that: 

- 1) They transfer data at higher rates. 

- 2) They may have their own Internal clocks and timing. 

- 3) They produce status Information and require control information. as well as transferring data. 

Because of their high data rates. you cannot handle these I/O devices casually. If the processor does not provide the appropriate service. the system may miss Input data or produce erroneous output data. You are therefore working under much more exacting constraints than In dealing with simpler devices. Interrupts are a convenient method for handling complex I/O devices. as we shall see in Chapter 12. 

Peripherals such as keyboards. teletypewnters. cassettes. and floppy disks produce their own Internal timing. These devices provide streams of data. separated by specific timIng Intervals. The computer must synchronize the initial in- 

**SYNCHRONIZING WITH I/O** **DEVICES** 

put or outPut operation with the penpheral clock and then provide the proper Interval between subsequent operations. A Simple delay loop like the one shown previously can produce the timing Interval. The synchronization may require one or more of the followIng procedures: 

- 1) Looking for a transition on a clock or strobe line provided by the penpheral for timIng purposes. A simple approach would be to tie the strobe to a PIO STB input and look for a change in the Interrupt (INT) output. However. there is no way to directly address the INT output (and thus determine ItS value) and no way to clear It other than through an interrupt service routine. Thus. to use the PIO in a polling system. one must make the strobe available at an Input port and latch It if necessary. If the strobe must be latched. a circuit must also be provided to clear the latch as part of the subsequent Input or output transfer. 

- 2) Finding the center of the time Interval during which the data is stable. We would prefer to determine the value of the data at the center of the pulse rather than at the edges. where the data may be changing. Finding the center requires a delay of one-half of a transmission Interval (bit time) after the edge. Sampling the data at the center also means that small timing errors have little effect on the accuracy of the reception. 

- 3) Recognizing a special starting code. ThiS is easy if the code IS a single bit or if we have some timing information. The procedure IS more complex if the code is long and could start at any time. Shifting will be necessary to determine where the transmitter is starting ItS bits. characters. or messages (this IS often called a search for the correct "framing"). 

- 4) Sampling the data several times. This reduces the probability of receiVing data incorrectly from nOIsy lines. MaJonty logic (such as best 3 out of 5 or 5 out of 8) can be used to deCide on the actual data value. 

Reception IS. of course. much more difficult than transmission. since the penpheral controls the receptIOn and the computer must Interpret timing information generated by the penpheral. In transmiSSion. the computer provides the proper timing and formatting for a specific penpheral. 

Penpherals may require or provide other Information beSides **CONTROL** data and timing. We refer to other information transmitted by **AND STATUS** the computer as "control information". It may select modes of **INFORMATION** operatIOn. start or stop processes. clock registers. enable buffers. choose formats or protocols. provide operator displays. count operations. or 

**11-57**

---

<!-- page:419 -->
Identify the type and prionty of the operation. We refer to other information transmitted by the peripheral as "status information"; it may Indicate the mode of operation. the readiness of devices. the presence of error conditions. the format of protocol in use, and other states or conditions. 

The computer handles control and status information just like data. This information seldom changes, even though actual data may be transferred at a high rate. The control or status Information may be single bits. digits. words, or multiple words. Often single bits or short fields are combined and handled by a single input or output port. 

Combining status and control information into bytes reduces the total number of I/O port addresses required by the peripherals. However. the combination does mean that Individual status Input bits must be separately interpreted and control output bits must be separately determined. The procedures for Isolating status bits and setting or resetting control bits are as follows: 

Separating Out Status Bits 

Step 1) Read status data from the penpheral 

**SEPARATING STATUS INFORMATION** 

Step 2) Logical AND with a mask (the mask has ones In bit positions that must be examined and zeros elsewhere) 

Step 3) Shift the separated bits to the least significant bit positions 

If the field IS a single bit. Step 2 IS unnecessary since we can test the bit With the BIT instruction. If the single bit is In the most significant. next to most significant. or least significant position. we can use shift logical (AND .A or OR A) instructions to determine its value. Remember also that the Input instructions With register indirect addressing (e.g.. IN A.(C)) affect the Sign flag. These somewhat more accessible bit positions are often reserved for the most frequently used status information. You Should try to write the reqUired Instruction sequences for the Z80 processor. 

Step 3 is unnecessary if the field is a single bit. since the Zero flag will contain the complement of that bit after Step 2 (try It!). A Shift or Load instruction can replace Step 2 if the field IS a single bit and occupies the least significant. most significant. or next to most significant bit position. These POSitions are often reserved for the most frequently used status information. You should try to wnte the required Instruction sequences for the 6800 processor. 

<!-- Start of picture text -->
Setting and Clearing Control Bits COMBINING
CONTROL
Step 1) Read pnor control Information
INFORMATION
Step 2) Logical AND with mask to clear bits (mask has zeros
<!-- End of picture text -->

Step 2) Logical AND with mask to clear bits (mask has zeros in bit positions to be cleared, ones elsewhere) 

Step 3) Logically OR with mask to set bits (mask has ones in bit positions to be set. zeros elsewhere) 

Step 4) Send new control information to peripheral 

Here again the procedure is simpler if the field IS a single bit and occupies a position at the end of the word. 

**11-58**

---

<!-- page:420 -->
Some examples of separating and combining status bits are: 

- 1) A 3-bit field In bit positions 2 through 4 of a PIO data register IS a scaling factor. Place that factor Into the Accu mulator. 

· READ STATUS DATA FROM INPUT PORT 

IN A.(PIQDR) :READ STATUS DATA 

· MASK OFF SCALING FACTOR AND SHIFT 

AND 00011100B .;MASK SCALING FACTOR RRCA ;SHIFT TWICE TO NORMALIZE RRCA 

- 2) The Accumulator contains a 2-blt field that must be placed into bit positions 3 and 4 of a PIO data register. 

,MOVE DATA TO FIELD POSITIONS 

RLA :SHIFT DATA TO BIT POSITIONS 3 AND 4 RLA RLA AND 00011000B :CLEAR OTHER BIT POSITIONS LD B.A :SAVE NEW FIELD VALUE 

· COMBINE NEW FIELD VALUE WITH OTHER DATA 

IN A.(PIODR) ;CLEAR OLD FIELD VALUE AND 11100111B OR B ;INSERT NEW FIELD VALUE OUT (PIODR),A 

Documentation IS a serious problem In handling control and **DOCUMENTING** status information. The meanings of status inputs or control **STATUS AND** outputs are seldom obvious. The programmer should clearly in- **CONTROL** dicate the purposes of Input and output operations In the com- **TRANSFERS** ments. e.g.. "CHECK IF READER IS ON:' "CHOOSE EVEN PARITY OPTION:' or "ACTIVATE BIT RATE COUNTER." The bit manipulation. Logical. and Shift instructions will otherwise be very difficult to remember. understand. or debug. 

**11-59**

---

<!-- page:421 -->
Table 11-6. Comparison Between Independent Connections and Matrix Connections for Keyboards 

|Keyboard Size|Number of Lines with
Independent Connections|Number of Lines with
Matrix Connections|
|---|---|---|
|3x3|9|6|
|4x4|16|8|
|4x6|24|10|
|5x5|25|10|
|6x6|36|12|
|6x8|48|14|
|8x8|64|16|

###### EXAMPLES
###### An Unencoded Keyboard
**Purpose:** Recognize a key closure from an unencoded 3 x 3 keyboard and place the number of the key that was pressed mto the Accumu lator. 

Keyboards are Just collections of switches (see Figure 11-20). Small numbers of keys are easiest to handle if each key is attached separately to a bit of an input port. Interfacing the keyboard IS then the same as mterfacmg a set of sWitches. 

Keyboards with more than eight keys require more than one input port and therefore mu Itibyte operations. This IS partlcu larly wasteful if the keys are logically separate. as in a calculator or terminal keyboard where the user will only strike one at a time. The number of mput lines required may be reduced by connectmg the keys into a matrix. as shown in Figure 11-21. Now each key represents a potential connection between a row and a column. The keyboard matrix requires n + m external lines. where n IS the number of rows and m is the number of columns. This compares to n x m external lines if each key IS separate. Table 11-6 compares the number of keys required by typical configurations. 

A program can determme which key has been pressed by usmg **KEYBOARD** the external lines from the matrix. The usual procedure is a **SCAN** "keYboard scan." We ground Row 0 and examine the column 

lines. If any lines are grounded. a key in that row has been pressed. causmg a row-tocolumn connection. We can determine which key was pressed by determming which column line is grounded: that is. which bit of the input port is zero. If no column line IS grounded. we proceed to Row 1 and repeat the scan. Note that we can check to see if any keys at all haye been pressed by grounding all the rows at once and examinmg the columns. 

The keyboard scan requires that the row lines be tied to an output port and the column lines to an input port. Figure 11-22 shows the arrangement. The CPU can ground a particular row by placmg a zero m the appropriate bit of the output port and ones m the other bits. 

The CPU can determine the state of a particular column by examining the appropriate bit of the input port. 

**11-60**

---

<!-- page:422 -->
<!-- Start of picture text -->
Kev 1
..L
o
_ r
Key 2
.1.
o
_r
Kev3
..L
o
_r
Each key IS a switch lust like a pushbutton and grounds an Input Qit if it is pressed. ...;-
<!-- End of picture text -->

Figure 11-20. A Small Keyboard 

<!-- Start of picture text -->
Column 0 Column 1 Column 2
Row 0
Row 1
Row 2
Each key now serves to connect a row to a column. For  Instance. kay 4 connects row 1 to column 1.
<!-- End of picture text -->

Figure 11-21. A Keyboard Matrix 

11-61

---

<!-- page:423 -->
<!-- Start of picture text -->
Column 0 Column 1 Coiumn 2
00 t---If---+---4II------t--~IJ_--t--Row 0
Data Bus
(from CPU) PIO
Output 0,1I---"---t---f1---+---4F---t--  Row 1
Port
OzIl---.---t--......IIf---+---4If---t--Row 2
10
PIO
Input
Port
Data Bus (to CPU)
<!-- End of picture text -->

Figure 11-22. I!OArrangement for a Keyboard Scan 

11-62

---

<!-- page:424 -->
**Task 1:** Determine key closure. 

**Purpose:** Wait for a key to be pressed. 

The procedure is as follows: 

**WAITING FORA KEY CLOSURE** 

- 1l Ground all the rows by cleanng all the output bits. 

- 2) Fetch the column Inputs by reading the Input port. 3) Return to Step 1 if all the column inputs are ones. 

**Flowchart:** 

<!-- Start of picture text -->
Ground  all
keyboard rows
<!-- End of picture text -->

###### Source Program:
LD A.01001111B :MAKE PORT A INPUT OUT (PIOCRA).A LD A00001111 B :MAKE PORT B OUTPUT OUT (PIOCRB),A SUB A :GROUND ALL KEYBOARD ROWS OUT (PIODRB).A WAITK, IN A,(PIODRA) :GET KEYBOARD COLUMN DATA AND 00000111B ;MASK COLUMN BITS CP 00000111B :ARE ANY COLUMNS GROUNDED? JR Z,WAITK ;NO, WAIT UNTIL ONE IS HALT 

**11-63**

---

<!-- page:425 -->
###### Object Program:
|Memorv Location
(Hex)|Memorv Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|3E|LD|A.01001111B|
|0001|4F|||
|0002|03|OUT|(PIOCRAl.A|
|0003|PIOCRA|||
|0004|3E|LD|A.00001111 B|
|0005|OF|||
|0006|03|OUT|(PIOCRBl.A|
|0007|PIOCRB|||
|0008|97|SUB|A|
|0009|03|OUT|(PIODRBl.A|
|OOOA|PIODRB|||
|OOOB|DB
WAITK:|IN|A.(PIODRA)|
|OOOC|PIODRA|||
|0000|E6|AND|00000111B|
|OOOE|07|||
|OOOF|FE|CP|00000111B|
|0010|07|||
|0011|28|JR|Z,WAITK|
|0012|F8|||
|0013|76|HALT||

PIO Port B IS the keyboard output port and Port A IS the Input pon. 

Masking off the column bits eliminates any problems that could be caused by the states of the unused Input lines. 

We could generalize the routine by naming the output and masking patterns: 

|ALLG|EQU
11111000B|
|---|---|
|OPEN|EQU
00000111 B|

These names could then be used In the actual program: a different keyboard would require only a change In the definitions and are-assembly. 

Of course. one port of a PIO IS all that IS really necessary for a 3 x 3 or 4 x 4 keyboard. Try rewriting the program so that It uses only Port A. The PIO must be placed into the control mode so that lines can be indiVidually selected as inputs or outputs. 

**11-64**

---

<!-- page:426 -->
###### **Task 2:** Identify key. 

**Purpose:** Identify a key closure by placing the number of the key into the Accumulator. 

The procedure is as follows: 

- 1) Set key number to -1. counter to number of rows. and output pattern to all ones except for a zero In bit O. 

- 2) Ground a row by sending the output pattern to the keyboard output port. 

- 3) Update the output. pattern by shifting the zero bit left one position. 

- 4) Fetch the column inputs by reading the input port. 

- 5) If any column inputs are zero. proceed to Step 8. 

- 6) Add the number of columns to the key number to reach the next row. 

- 7) Decrement counter. Go to Step 2 if any rows have not been scanned. otherwise to Step 10. 

- 8) Add 1 to key number. Shift columh inputs nght one bit. 

- 9) If Carry = 1. return to Step 8. 

- 10) End of program. 

**Flowchart:** 

<!-- Start of picture text -->
Ground row bv
output of
Scan Pattern
Update Scan Pattern Kev Number =
Kev Number + 1
by shifting left Shift column inputs
circularlv nght 1 bit
Kev Number =
Kev Number +
Number of Columns
Counter =  Counter - 1
Ves
<!-- End of picture text -->

**11-65**

---

<!-- page:427 -->
###### Source Program:
||LD|A.01001111B|:MAKE PORT A INPUT|
|---|---|---|---|
||OUT|(PIOCRA).A||
||LD
|A.00001111 B
|:MAKE PORT BOUTPUT|
||OUT|(PIOCRB).A||
||LD|B.3
|:COUNT=NUMBER OF ROWS
|
||LD|C.PIODRB|:GET OUTPUT PORT NUMBER|
||LD|D.3|:GET NUMBER OF COLUMNS|
||LD|E.1111111OB|;START SCAN PATIERN TO GROUND ROW
ZERO|
||LD|H.00000111 B|:GET KEYBOARD MASKING PATIERN|
||LD|L.OFFH
|:KEY NUMBER=-1|
|FROW:|OUT|(C),E|:SCAN A ROW|
||RLC
|E
|:UPDATE SCAN PATIERN FOR NEXT ROW|
||IN
|A.(PIODRA)|:GET KEYBOARD COLUMN DATA|
||AND|H|:MASK COLUMN BITS|
||CP|H|:ARE ANY COLUMNS GROUNDED?|
||JR|NZ.FCOL|:YES. GO FIND WHICH ONE|
||LD
|A.L|:NO. UPDATE KEY NUMBER FOR NEXT ROW|
||ADD
|A.D
||
||LD|L.A||
||DJNZ|FROW|;EXAMINE NEXT ROW IF ANY LEFT|
||INC|L
|;IDENTIFY CASE IN WHICH KEY NOT FOUND|
||JR|DONE||
|FCOL:|INC|L|;INCREMENT KEY NUMBER|
||RRA||;IS THIS COLUMN GROUNDED?|
||JR|NC.FCOL|;NO. EXAMINE NEXT COLUMN|
|DONE,|HALT|||

**11-66**

---

<!-- page:428 -->
**Object Program:** 

|Memorv Address|Memory Contents||Instruc|tion|
|---|---|---|---|---|
|(Hex)|(Hex)||(Mnem|onic)|
|0000|3E||LD|A.01001111B|
|0001|4F||||
|0002|03||OUT|(PIOCRAl.A|
|0003|PIOCRA||||
|0004|3E||LD|A.00001111 B|
|0005|OF||||
|0006|03||OUT|(PIOCRBl.A|
|0007|PIOCRB||||
|0008|06||LD|B.3|
|0009|03||||
|OOOA|OE||LD|C.PIODRB|
|OOOB|PIODRB||||
|OOOC|16||LD|0.3|
|0000|03||||
|OOOE|1E||LD|E.11111110B|
|OOOF|FE||||
|0010|26||LD|H.00000111 B|
|0011|07||||
|0012|2E||LD|L.OFFH|
|0013|FF||||
|0014|ED|FROW'|OUT|(Cl.E|
|0015|59||||
|0016|CB||RLC|E|
|0017|03||||
|0018|DB||IN|A.(PIODRA)|
|0019|PIODRA||||
|001A|A4||AND|H|
|001B|BC||CP|H|
|001C|20||JR|NZ.FCOL|
|0010|08||||
|001E|70||LD|A.L|
|001F|82||ADD|A.D|
|0020|6F||LD|L.A|
|0021|10||DJNZ|FROW|
|0022|F1||||
|0023|2C||INC|L|
|0024|18||JR|DONE|
|0025|04||||
|0026|2C|FCOL:|INC|L|
|0027|1F||RRA||
|0028|30||JR|NC.FCOL|
|0029|FC||||
|002A|76||HALT||

Each time a row scan fails. we must add the number of columns to the key number so as to move past the present row (try It on the keyboard In Figure 11-22). 

**11-67**

---

<!-- page:429 -->
What is the result of the program if no keys are being pressed? Note the extra INC L instruction so that the program differentiates between no keys pressed and the last key being pressed. What IS the final value in the Accumulator for these two cases? Note that the Zero flag could also be used to distinguish the case where no keys were pressed. Can you explain how? 

An alternative approach would be to use the PIG in Its control mode so that lines could be changed from Inputs to outputs. The procedure would be: 

- 1) Ground all the columns and save the row Inputs. 

- 2) Ground all the rows and save the column Inputs. 

- 3) Use the row and column Inputs together to determine the key number from a table. 

Try to write a program to implement this procedure. 

This program can be generalized by making the number of rows. the number of columns. and the masking pattern Into named parameters with EQU pseudo-operations. 

**11-68**

---

<!-- page:430 -->
<!-- Start of picture text -->
':'0 A ~ Kevboard Data Inputs
A7
Data Bus
( PIO
to CPU
ASTB Kevboard Strobe
B4 .;J
(---FL or --u- )
<!-- End of picture text -->

Figure 11-23. I/O Interface for an Encoded Keyboard 

###### An Encoded Keyboard
**Purpose:** Fetch data. when it IS available. from an encoded keyboard that provides a strobe along with each data transfer. 

An encoded keyboard provides a unique code for each key. It has Internal electronics that perform the scanning and Identification procedure of the prevIous example. The tradeoff IS between the simpler software required by the encoded keyboard and the lower cost of the unencoded keyboard. 

Encoded keyboards may use diode matrices. TTL encoders. or MaS encoders. The codes may be ASCII. EBCDIC. or a custom code. PROMs are often part of the encoding CirCUitry. 

The encoding Circuitry may do more than lust encode key IROLLOVER I closures. It may also debounce the keys and handle "rollover." the problem of more than one key being struck at the same time. Common ways of handling rollover are: "2-key rollover." whereby two keys (but not more) struck at the same time are resolved Into separate closures. and "n-key rollover." whereby any number of keys struck at the same time are resolved Into separate closures. 

The encoded keyboard also prOVides a strobe With each data transfer. The strobe signals that a new closure has occurred. Figure 11-23 shows the interface between an encoded keyboard and the Z80 microprocessor. The rising edge of the strobe latches the data Into the input port. We also tie the strobe to the B Side of the Pia so that the CPU can determine when a rising edge has occurred. Of course, the B port of one Pia could hold status Signals from up to eight ports. The software would then have to determine which ports were active with a shifting and masking operation. 

We have assumed In the program that the strobe signal is long enough for the CPU to handle it in software. If it is not. the Signal will have to be latched and cleared (with ROY) when the mput or output transfer occurs. 

You may have to watch the polarity of the strobe. since the Pia always reacts to a rising edge. An Inverter gate may be necessary. 

**11-69**

---

<!-- page:431 -->
**Task:** Input from keyboard. 

**Purpose:** Walt for the rising edge of a strobe at the B port of a Pia and then place the data from Port A Into the Accumulator. 

###### Flowchart:
<!-- Start of picture text -->
Read
status port
Read
status port
Read
data port
<!-- End of picture text -->

The hardware must hold the control lines in a logic one state during reset to prevent the accidental setting of status flags. 

###### Source Program:
||LD
OUT|A,01001111B
(PIOCRAl,A|:MAKE PORT A INPUT|
|---|---|---|---|
||LD
OUT|A,11001111 B
(PIOCRBl.A|:MAKE PORT B CONTROL|
||LD|A.OFFH|:ALL PORT B LINES INPUTS|
||OUT|(PIOCRBl,A||
|SRCHL:|IN|A,(PIODRB)|:EXAMINE STATUS PORT|
||BIT|STB.A|:HAS STROBE LINE GONE LOW?|
||JR|NZ,SRCHL|:NO, WAIT UNTIL IT HAS|
|SRCHH:|IN|A(PIODRB)|:EXAMINE STATUS PORT AGAIN|
||BIT
|STB.A
|:RISING EDGE FOUND?|
||JR|Z,SRCHH|:NO, WAIT UNTIL ONE OCCURS|
||IN
HALT|A(PIODRA)|:YES, FETCH DATA|

**11-70**

---

<!-- page:432 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic!|
|---|---|---|---|
|0000|3E|LO|A.01 001111 B|
|0001|4F|||
|0002|03|OUT|(PIOCRA),A|
|0003|PIOCRA|||
|0004|3E|LO|A,11001111B|
|0005|CF|||
|0006|03|OUT|(PIOCRBl,A|
|0007|PIOCRB|||
|0008|3E|LO|A.OFFH|
|0009|FF|||
|OOOA|03|OUT|(PIOCRBl,A|
|OOOB|PIOCRB|||
|OOOC|DB
SRCHL.|IN|A.(PIOORB)|
|0000|PIOORB|||
|OOOE|CB|BIT|STB.A|
|OOOF|STB|||
|0010|20|JR|NZ.SRCHL|
|0011|FA|||
|0012|DB
SRCHH:|IN|A.(PIOORB)|
|0013|PIOORB|||
|0014|CB|BIT|STB.A|
|0015|STB|||
|0016|28|JR|Z.SRCHH|
|0017|FA|||
|0018|DB|IN|A.(PIOORA}|
|0019|PIOORA|||
|001A|76|HALT||

If the CPU repeats this routine. It will not fetch another character until the next rising edge occurs on the strobe line. A continuing high level on the strobe line will be ignored. 

STB depends on which bit of Port B IS used. Figure 11-23 shows bit 4 being used. but bits O. 6. and 7 are. as usual. the easiest to examine. Try rewriting the program to use the more accessible bit positions. 

The second bvte of the Bit instructions depends on the value of STB but is not equal to that value. For example. the second byte IS 4F16 if STB = 1. 5716 if STB = 2. etc. 

**11-71**

---

<!-- page:433 -->
###### A Digital-to-Analog Converter
**Purpose:** Send data to an 8-blt digltal-to-analog converter. which has an active-low latch enable. 

Oigital-to-analog converters produce the continuous signals required by solenoids. relays. actuators. and other electrical and mechanical output devices. Typical converters consist of sWitches and resistor ladders with the appropriate resistance values<sup>7</sup> The user must generally provide a reference voltage and some other digital and analog circuitry. although complete Units are becoming available at low cost. 

Figure 11-24 describes the 8-bit Signetlcs NE5018 O/A converter. which contains an on-chip 8-blt parallel data input latch. A low level on the LE (Latch Enable) input gates the input data Into the latches. where it remains after LE goes high. 

Figure 11-25 illustrates the Interfacing of the device to a Z80 microprocessor. Here the A side of the Pia is used to generate the Latch Enable signal. The ROY line from the Pia could be used In the mode where It is tied to the STS line to form a pulse lasting one clock cycle. However. one clock cycle may not be long enough. since the NE5018 reqUires a 400 ns pulse. Furthermore. the polanty IS the opposite of that needed by the NE5018. 

Note that the Pia latches the output data. The data therefore remains stable during and after the conversion. The converter typically requires only a few microseconds to produce an analog output. Thus. the converter latch could be left enabled if the port were not used for any other purpose. 

In applications where eight bits of resolution are not enough. 10- to 16-blt converters can be used. Additional port logic IS required to pass all the data bits: some converters provide part of this logiC. 

The Pia here serves both as a parallel data port and as a serial control port. Of course. if Port A is used for control. it could actually handle up to eight bits. 

**Task:** Output to converter. 

**Purpose:** Send data from memory location 0040 to the converter. 

**Flowchart:** 

<!-- Start of picture text -->
} Data = 10040)
Sand data
to converter
Pulse
Latch Enable
<!-- End of picture text -->

**11-72**

---

<!-- page:434 -->
<!-- Start of picture text -->
Digital
LE DB7 DOO DBS DB4 DBJ DB2 DBl DBO GND
MSB LSB
Latches and
Switch Drivers
Sum
VCC j • 0 Node
R
I
VREF
Out >-e--oVOut
OAC Current
-- VREF Output I 0 AmpCamp
~ Adj
w o Analog
• GND
DAC Switches
4 --
R
VREF
In
f"
Bipolar
Offset
VCC
All R values equal 5k n and are thermally matched
<!-- End of picture text -->

Figure 11-24 Signetics NE5018 D/A Converter

---

<!-- page:435 -->
<!-- Start of picture text -->
Data Bus Analog
from CPU .. B7 NE5018 Output
a Pia D/A
BO r
Converter
A4 i:f
I •
<!-- End of picture text -->

Figure 11-25. Interface for an a-bit Digital-to-Analog Converter 

###### Source Program:
|LD
OUT|A.11001111B
(PIOCRAl.A|:MAKE PORT A CONTROL|
|---|---|---|
|SUB|A|:ALL PORT A PINS OUTPUTS|
|OUT|(PIOCRAl.A||
|LD|A.00001111 B|:MAKE PORT B OUTPUT|
|OUT|(PIOCRBl.A||
|LD|A.(40H)|:GET DATA|
|OUT|(PIODRB},A|:SEND DATA TO DAC|
|IN|A.(PIODRA)|:GET OLD CONTROL DATA|
|RES|4.A|:BRING LATCH ENABLE LOW|
|OUT|(PIODRAl.A||
|SET|4.A|:BRING LATCH ENABLE HIGH|
|OUT
HALT|(PIODRA).A||

**11-74**

---

<!-- page:436 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|0000|3E|LD|A.11001111B|
|0001|CF|||
|0002|03|OUT|(PIOCRAl.A|
|0003|PIOCRA|||
|0004|97|SUB|A|
|0005|03|OUT|(PIOCRAl.A|
|0006|PIOCRA|||
|0007|3E|LD|A.00001111 B|
|0008|OF|||
|0009|03|OUT|(PIOCRBl.A|
|OOOA|PIOCRB|||
|OOOB|3A|LD|A.(40H)|
|OOOC|40|||
|0000|00|||
|OOOE|03|OUT|(PIODRB).A|
|OOOF|PIODRB|||
|0010|DB|IN|A.(PIODRAl|
|0011|PIODRA|||
|0012|CB|RES|4.A|
|0013|A7|||
|0014|03|OUT|(PIODRAl.A|
|0015|PIODRA|||
|0016|CB|SET|4.A|
|0017|E7|||
|0018|03|OUT|(PIODRAl.A|
|0019|PIODRA|||
|001A|76|HALT||

The particular bit that must be set and reset depends. of course. on how the Latch Enable IS connected to the control port. Bit a is often convenient to use for control purposes since. if that bit is orlginallv cleared. It can be set with an INC Instruction and reset with a DEC instruction. 

We could use the automatic brief strobe from BACK if the Latch Enable were actlvehigh (and if this strobe were long enough when BACK IS tied back to B STB). The program would then be: 

|LD|A.00001111 B|:MAKE PORT B OUTPUT|
|---|---|---|
|OUT|(PIOCRB).A||
|LD|A.(40H)|:GET DATA|
|OUT
HALT|(PIODRB).A|;SEND DATA TO DAC AND ENABLE LATCH|

An Inverter gate could produce an active-low signal. Note how many fewer instructions are necessary. 

**11-75**

---

<!-- page:437 -->
###### Analog-to-Dlgltal Converter
**Purpose:** Fetch data from an 8-bit analog-ta-digital converter that requires an Initiate Conversion pulse to start the conversion process and has a Data Valid line to indicate the completion of the process and the availability of valid data. 

Analog-ta-digital converters handle the continuous signals produced by vanous types of sensors and transducers.<sup>8</sup> The converter produces the digital input which the computer requires. 

One form of analog-to-digital converter IS the successive approximation device. which makes a direct 1-bit companson during each clock cycle. Such converters are fast but have little nOise Immunitv. Dual slope integrating converters are another form of analog-to-digital converter. These devices take longer but are more resistant to noise. Other techniques. such as the Incremental charge balancing technique. are also used. 

Analog-to-digital converters usuallv reqUire some external analog and digital circuitry. although complete units are becoming available at low cost. 

Figure 11-26 shows the 8-bit Teledyne Semiconductor 8703 _AID_ converter. The device contains a result latch and tristate data outputs. A pulse on the Initiate Conversion line starts conversion of the analog input; after about two milliseconds the result will go to the output latches. and the Data Valid output will Indicate this by switching first low and then high. Data is read from the latches by applying '0' to the ENABLE input. 

Figure 11-27 shows the interface for the Z80 processor and the 8703 converter.<sup>9</sup> Port B is used to prOVide an Initiate Conversion pulse (active-high) of sufficient length. The Data Valid signal is tied to A STB so that Data Valid going low and then high will latch the converted data into Port A. The Data Valid signal is also tied to a bit of Port B so that the CPU can determine ItS value. The important edge on the Data Valid line IS the lowta-hlgh edge. which indicates the completion of the conversion. As in the case of the encoded keyboard. additional circuitry will be necessary if the pulse on Data Valid is too short to be handled in software. Note that we are using Port B here for both status and control. 

**11-76**

---

<!-- page:438 -->
<!-- Start of picture text -->
0. 1I'!'
~. +5V
19
Binary
INITIAT E VOO Output
CONVERS ION
...r1- - 21 1 - 2" - - ENABLE
MS8
R IN 1Mfi' ::;::<1NT 68 pF ..!2P AMP
VIN I " ~mparator Internal 5
'''''''''':~ ....... Clock 6
liN = 10pA .5ViA ) FoS.... 270pFloon I 16 -V + p + - ControlLogicand M Counters Data ~ LatchesOutput 89 10 ;. l a'8itata
........-..I-..I I 201<fi ~ Adjust Zero lookfi ' .. -. • lkO ( .)) --------- I fo4- • 11 12LS8 ' r
I 22
·5V -.1- * 23 Data BUSY Valid
Vss GNO
13 18 ,,17 20
·20pA ~ ~ RREF'3201<0 RBiAS ~ lOOkO
fO'll'!'
l l
.... '*
VREF -5V
·Components chosen for VIN (FS) lOV. VREF -64V
<!-- End of picture text -->

<!-- Start of picture text -->
Figure 11-26. Teledyne 8703 AID Converter
<!-- End of picture text -->

---

<!-- page:439 -->
<!-- Start of picture text -->
Data Bus Analog
to CPU Input
T Bledvn. 8703
":7
< PIO AID
Ao Converter
Data InitIate
85 82 Valid Conversion
A STB ----
I • I ,
<!-- End of picture text -->

Figure 11-27. Interface for an 8-bit Analog-to-Digltal Converter 

**Task:** Input from converter. 

**Purpose:** Start the conversion process. wait for Data Valid to go low and then high. and then read the data and store it in memory location 0040. 

**Flowchart:** 

<!-- Start of picture text -->
Pulse lniti8te
Conversion
line
Read data from
data Input port
100401 = Data
<!-- End of picture text -->

Note that here the PIO serves as a parallel data port. a serial status port. and a serial control port. 

**11-78**

---

<!-- page:440 -->
###### Source Program:
||LD
OUT|A.01001111 B
(PIOCRA).A|:MAKE PORT A INPUT|
|---|---|---|---|
||LD|A.11 001111 B|:MAKE PORT B CONTROL|
||OUT|(PIOCRBl.A||
||LD|A.00001111 B|:B4-7 OUTPUT. BO-3 INPUT|
||OUT|(PIOCRBl,A||
||LD|A.00100000B|:SEND INITIATE CONVERSION HIGH|
||OUT|(PIODRB),A||
||SUB|A|:SEND INITIATE CONVERSION LOW|
||OUT|(PIODRB).A||
|WTLOW:|IN|A.(PIODRB)|:HAS DATA VALID GONE LOW?|
||BIT
|2.A||
||JR|NZ.WTLOW|:NO. WAIT|
|WTHI:|IN|A.(PIODRB)|:IS DATA AVAILABLE?|
||BIT
|2.A||
||JR|Z.WTLOW|:NO. WAIT|
||IN|A.(PIODRA)|:YES. FETCH DATA FROM CONVERTER|
||LD
HALT|(40Hl.A|:SAVE CONVERTER DATA|

**11-79**

---

<!-- page:441 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|0000|3E||LO|A.01001111 B|
|0001|4F||||
|0002|03||OUT|(PIOCRAl.A|
|0003|PIOCRA||||
|0004|3E||LO|A.11 001111 B|
|0005|CF||||
|0006|03||OUT|(PIOCRBl.A|
|0007|PIOCRB||||
|0008|3E||LO|A.00001111 B|
|0009|OF||||
|OOOA|03||OUT|(PIOCRBl.A|
|OOOB|PIOCRB||||
|OOOC|3E||LO|A.00100000B|
|0000|20||||
|OOOE|03||OUT|(PIOORBl.A|
|OOOF|PIOORB||||
|0010|97||SUB|A|
|0011|03||OUT|(PIOORBl.A|
|0012|PIOORB||||
|0013|DB|WTLOW:|IN|A.(PIOORB)|
|0014|PIOORB||||
|0015|CB||BIT|2.A|
|0016|57||||
|0017|20||JR|NZ.WTLOW|
|0018|FA||||
|0019|DB|WTHI:|IN|A.(PIOORB)|
|001A|PIOORB||||
|001B|CB||BIT|2.A|
|001C|57||||
|0010|28||JR|Z.wTHI|
|001E|FA||||
|001F|DB||IN|A.(PIOORA)|
|0020|PIOORA||||
|0021|32||LO|(40H).A|
|0022|40||||
|0023|00||||
|0024|76||HALT||

One approach to configUring PI Os IS to use the repeated Block Output Instruction OTIR and a table In memory containing the words to be sent to the Control register. A typical routine would be: 

LO B,LENG ;COUNT = NUMBER OF CONTROL WORDS LO C,PIOCR ;GET CONTROL PORT NUMBER LO HL,CTLTAB :STARTING ADDRESS OF PIO CONTROL TABLE OTIR :CONFIGURE PIO 

In fact. another table (or the Stack) could be used to hold the number of control words and the port number for each PIO. 

**11-80**

---

<!-- page:442 -->
<!-- Start of picture text -->
One state
Zero state
l' '0' '0' '0' '" '0'
Start ~,.-----.,,~-...-- Panty Stop Stop
-...------ ..._----...
Bit 7 Data Bits Bit Bit Bit
Ol.racter is ASCII 'E' with odd parity  (45 hex;.
Remember that the transmission order is Start bit
~L~Q~t~~~a~~~~~&~~
bit, Stop ~ (' n Stop bit ('1').
<!-- End of picture text -->

Figure 11-28. Teletypewriter Data Format 

###### A Teletypewriter (TTY)
**Purpose:** Transfer data to and from a standard 10-character-persecond serial teletypewriter, 

The common teletypewriter transfers data In an asynchronous 

serial mode. The procedure is as follows: 

- 1) The line is normally In the one state, 

- 2) A Start bit (zero bit) precedes each character, 

- 3) The character is usually 7-blt ASCII with the least Significant bit transmitted first. 

<!-- Start of picture text -->
STANDARD
TTY
CHARACTER
FORMAT
<!-- End of picture text -->

- 4) The most Significant bit IS a Parity bit, which may be even, odd. or fixed at zero or one. 

- 5) Two stop bits (logic one) follow each character, 

Figure 11-28 shows the format. Note that each character requires the transmission of eleven bits. of which onlY seven contain information, Since the data rate is ten characters per second, the bit rate IS 10 x 11, or 110 Baud, Each bit therefore has a width of 1/110 of a second, or 9.1 milliseconds, This width is an average: the teletypeWriter does not maintain it to any high level of accuracy. 

For a teletypewriter to communicate properly with a computer. the follOWing procedures are necessary. 

Receive (flowcharted In Figure 11-29): 

- Step 1) Look for a Start bit (a logic zero) on the data line, Step 2) Center the reception by waiting one-half bit time. or 4.55 milliseconds, 

|TTY
|
|---|
|**RECEIVE**|
|**MODE**|

- Step 3) Fetch the data bits. waiting one bit time before each one. Assemble the data bits into a word by first shifting the bit to the Carry and then circularly shifting the data with the Carry, Remember that the least Significant bit is received first. 

- Step 4) Generate the received Parity and check' it against the transmitted Parity, If they do not match. Indicate a "Parity error," 

- Step 5) Fetch the Stop bits (waiting one bit time between Inputs). If they are not correct (if both Stop bits are not onel. Indicate a "framing error," 

11-81

---

<!-- page:443 -->
<!-- Start of picture text -->
Gat Input data
Panty
error
Wait one-ha~
Count =2
bit tune
Count 8
Wait one bit time
Oats o
Wait one bit time Get input data
Get ,"put data
Carry = Input date
Shift dete nght
with Carry
Framing
Count = Count-1
error
Count =  Count - ,
Generate
received panty
<!-- End of picture text -->

Figure 11-29. Flowchart for Receive Procedure 

11-82

---

<!-- page:444 -->
**Task 1:** Read data. 

**Purpose:** Fetch data from a teletYpewriter through bit 7 of a PIO data port and place the data into memory location 0060. For procedure. see Figure 11-29. **Source Program:** 

|(Assume 
necessary|that the s
)|erial port is bit 7|of the PIO and that no panty or framing check IS|
|---|---|---|---|
||LD|A.01001111B|:MAKE PORT A INPUT|
||OUT|(PIOCRA),A||
|WTSTB:|IN|A.(PIODRA)|:READ SERIAL LINE|
||RLA||:IS THERE A START BIT?|
||JR|C.wTSTB|:NO. WAIT UNTIL THERE IS|
||CALL|DHALF|:YES. DELAY HALF BIT TIME TO CENTER|
||LD|D.10000000B|:COUNT WITH BIT IN MSB|
|RCVB:|CALL|DFULL|:WAIT 1 BIT TIME|
||IN|A.(PIODRA)|:READ SERIAL LINE|
||RLA||:MOVE BIT TO CARRY|
||RR|o|:MOVE BIT TO ASSEMBLED WORD|
||JR|NC.RCVB|:CONTINUE IF COUNT BIT NOT IN CARRY|
||LD|A.D||
||LD
HALT|(60H).A||
|(Delay pr|ogram)|||
||ORG|30H||
|DHALF'|PUSH|DE|:SAVE OLD REGISTERS|
||LD|D.B|:HALF BIT LENGTH COUNT|
||JR|DLY16||
|DFULL:|PUSH|DE|:SAVE OLD REGISTERS|
||LD|0.16|;FULL BIT LENGTH COUNT|
|DLY16:|LD|E.8DH|;DELAY 1/16TH BIT TIME|
|DLY1.|DEC|E||
||JR|NZ.DLY1||
||DEC|o||
||JR|NZ.DLY16||
||POP
RET|DE|;RESTORE OLD REGISTERS|

Remember that bit 0 of the data is received first. 

**11-83**

---

<!-- page:445 -->
**Object Program:** 

|Memory Address|Memory Contents||Instruc
|tion
|
|---|---|---|---|---|
|(Hex)|(Hexl||(Mnem|onic)|
|0000|3E||LD|A.Ol00ll11 B|
|0001
|4F
||||
|0002
|D3
||OUT|(PIOCRA),A|
|0003|PIOCRA||||
|0004
|DB
|WTSTB:|IN|A.(P1ODRA)|
|0005|PIODRA
||||
|0006|17||RLA||
|0007
|38
||JR|C,WTSTB|
|0008|FB||||
|0009|CD||CALL|DHALF|
|OOOA
|30
||||
|OOOB|00||||
|OOOC|16||LD|D.10000000B|
|OOOD|80||||
|OOOE|CD|RCVB:|CALL|DFULL|
|OOOF
|35
||||
|0010|00||||
|0011|DB||IN|A.(PIODRAI|
|0012|PIODRA
||||
|0013|17||RLA||
|0014|CB||RR|D|
|0015
|lA
||||
|0016
|30
||JR|NC.RCVB|
|0017
|F6
||||
|0018|7A||LD|A.D
|
|0019
|32
||LD|(60H).A|
|001A
|60
||||
|001B|00||||
|001C|76||HALT||
|0030
|D5
|DHALF:|PUSH
|DE
|
|0031
|16||LD|D.8|
|0032|08||||
|0033|18||JR|DLY16|
|0034|03||||
|0035|D5|DFULL:|PUSH|DE|
|0036
|16
||LD|D.16|
|0037|10||||
|0038|1E|DLY16:|LD|E.8DH|
|0039|8D||||
|003A|1D|DLY1:|DEC|E|
|0038|20||JR|NZ.DLY1|
|003C|FD||||
|003D
|15
||DEC|D|
|003E
|20
||JR|NZ.DLY16|
|003F
|F8
||||
|0040|Dl||POP|DE|
|0041|C9||RET||

**11-84**

---

<!-- page:446 -->
This program assumes that the Stack can be used for subroutine calls, i.e., the monitor must initialize the Stack Pointer. Otherwise you will have to initialize the Stack Pointer as shown in Chapter 10. 

The constants for the delay routine were calculated Just as shown earlier in this chapter. You might try determining them for yourself. The delays do not have to be highly accurate because the reception is centered, the messages are short, the bit rate is low, and the teletypewriter is not highly accurate itself. 

How would you extend this program to check for the two stop bits? They must both be one or a framing error has occurred. 

You can extend this program to check odd parity by replacing the LD A,D Instruction with the sequence: 

**11-85**

---

<!-- page:447 -->
<!-- Start of picture text -->
Carry = 0 (Start bitl
Get output data
Shift data left
circularly with Carry
Count =11
SeIl\j data to
Output Port
Shift data nght
circularly with Carry
Carry = 1 {Stop bitl
Wait 1 bit time
Count = Count - 1
<!-- End of picture text -->

Figure 11-30. Flowchart for Transmit Procedure 

**Task 2:** Wnte data. 

**Purpose:** Transmit data to a teletypewriter through bit 0 of a PIO data register. The data is in memory location 0060. 

Transmit (flowcharted in Figure 11-30) 

Step 1) Transmit a Start bit O.e.. a logic zero). Step 2) Transmit the seven data bits. starting with the least significant bit. Step 3) Generate and transmit the Panty bit. Step 4) Transmit two Stop bits (i.e.. logic ones). 

|TTY
|
|---|
|**TRANSMIT**
**MODE**|

The transmission routine must wait one bit time between each operation. 

**11-86**

---

<!-- page:448 -->
**Source Program:** (Assume that parity need not be generated) 

: MAKE PIO INTO OUTPUT PORT 

LD A.00001111 B :MAKE PORT B OUTPUT OUT (PIOCRB),A 

: GET DATA AND CLEAR START BIT 

LD A, (60H) :GET DATA ADD A.A :SHIFT LEFT AND FORM START BIT LD B.ll ;COUNT = 11 BITS 

. TRANSMIT A BIT AND UPDATE DATA 

TBIT: OUT (PIODRB),A :TRANSMIT A BIT RRA :UPDATE FOR NEXT BIT SCF :FORM STOP BIT (LOGIC ONE) 

: DELAY 9.1 MS AND COUNT BITS 

CALL DFULL :DELAY 9.1 MS DJNZ TBIT :COUNT DOWN 11 BITS HALT 

The DFULL subroutine IS the same as before. Remember that bit 0 of the data must be transferred first. 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|3E
||LD|A.OOOOllllB|
|0001|OF||||
|0002|D3||OUT|(PIOCRB),A|
|0003|PIOCRB||||
|0004|3A||LD|A,(60H)|
|0005|60||||
|0006|00||||
|0007|87||ADD|A.A|
|0008|06||LD|B.ll|
|0009|DB||||
|OOOA|D3|TBIT:|OUT|(PIODRB),A|
|OOOB|PIODRB||||
|OOOC|IF||RRA||
|DODD|37||SCF||
|OOOE|CD||CALL|DFULL|
|OOOF|35||||
|0010|00||||
|0011|10||DJNZ|TBIT|
|0012|F7||||
|0013|76||HALT||

11-87

---

<!-- page:449 -->
ADD A.A clears the least significant bit so that It can be used as the start bit. The most significant bit is saved in the Carry. In actual applications. the startup routine should place a logic '1' on the teletypewriter line after configuration since that line should normally be In the mark (one) state. 

Each character consists of 11 bits. starting with a start bit (zero) and ending with two stop bits (ones). 

This program can easily be extended to generate 7-bit characters with odd parity In the most significant bit. The parity generation routine (to be Inserted after LD A.(60H)) IS: 

||ANA|A|;IS PARITY ODD?||
|---|---|---|---|---|
||JP|PO.STBIT|;YES. NO PROBLEM||
||SET|7.A|;NO. MAKE IT ODD BY SETTING MSB||
|STBIT:
How wo|ADD
uld you g|A.A
enerate even|;SHIFT LEFT AND FORM START BIT
 panty?||
|These p|rocedures|are sufficien|tly common and complex to merit a|**IUARTI**|

These procedures are sufficiently common and complex to merit a special LSI device: the UART. or Universal Asynchronous Recelver/Transmitter.<sup>10</sup> The UART will perform the reception procedure and provide the data In parallel form and a Data Ready signal. It will also accept data in parallel form. perform the transmission procedure. and provide a Penpheral Ready signal when It can handle more data. UARTs may have many other features. Including: 

- 1) Ability to handle various bit lengths (usually 5 to 8l. panty options. and numbers of Stop bits (usually 1. 1-1/2. and 2). 

- 2) Indicators for framing errors. parity errors. and "overrun errors" (failure to read a character before another one IS received). 

- 3) RS-232<sup>11</sup> compatibility: I.e.. a Request-to-Send (RTS) output signal that indicates the presence of data to commUnications equipment and a Clear-to-Send (CTS) Input signal that indicates. in response to RTS. the readiness of the communications equipment. There may be provisions for other RS-232 signals. such as Received Signal Quality. Data Set Ready. or Data T~rmlnal Ready. 

- 4) Tristate outputs and control compatibility with a microprocessor. 

- 5) Clock options that allow the UART to sample incoming data several times In order to detect false Start bits and other errors. 

- 6) Interrupt facilities and controls. 

UARTs act as four parallel ports: an input data port. an output data port. an input status port. and an output control port. The status bits Include error Indicators as well as Ready flags. The control bits select vanous options. UARTs are Inexpensive ($5 to $50. depending on features) and easy to use. 

11-88

---

<!-- page:450 -->
###### THE zeo SERIAL INPUT/OUTPUT DEVICE (SIO)
The ZSO Serial Input/Output Device or 510 (see Figure 11-31) IS a complete communications contrdller specifically designed for use in ZSO-based microcomputers. It can serve a variety of communications functions. but we will only discuss ItS use as a simple asynchronous recelverltransmitter.<sup>12</sup> 

The 510 has two complete channels (A and B) which can both receive and transmit serial data (see Figure 11-32). Channels that can receive and transmit simultaneously are called full-duplex. 

Alternatives include half-duplex (able to transmit and receive, but not at the same time). receive-only, and transmit-only. 

An 510 occupies four Input port addresses and four output port addresses. The B/A (Channel B or A Select) and C/O (Control or Data Select) li.,es choose one of the four ports as described in Table 11-7. Most often, designers attach address bit AO to the B/A Input and address bit A1 to the C/O input. The 510 then occupies four consecutive port addresses as described in the last column of Table 11-7 

As with the PIO, SIOs have more control registers than addresses. In fact. each 510 has eight registers in each channel for control and three registers for status. Figure 11-33 

**ADDRESSING 810 READ AND WRITE REGISTER** 

contains diagrams of each control or Write register: Figure 

11-34 contains diagrams of each status or Read register. Two transfers are reqUired to read or write any of the registers except Write Register O. The first transfer (written Into Write Register 0) contains three bits that direct the next transfer to or from the selected register. Note, In Figure 11-33, that these three bits occupy the three least Significant bit positions and that zeros in the other bit posilions indicate a byte that has no function other than addressing. 

**11-89**

---

<!-- page:451 -->
<!-- Start of picture text -->
Senal Data
Internal Channel Clock
+5V GND <l> Control Channel A
LogIc SYNC
WAITfRDY
++ +
Data
CPU Discrete Modem or
Bus Control Other
and
I/O Controls
Status
Control
Senal Data
Internal ....II---Channel Clock
Control Channel B
Logic
jnterrupt Control
Lines
<!-- End of picture text -->

Figure 11-31. Block Diagram of the ZBO SIO 

Table 11-7 SIO Addresses 

|CONTROL OR
DATA SELECT|CHANNEL B OR A
SELECT|REGISTER
ADDRESSED|PORT ADDRESS
(STARTING WITH SIOADDl|
|---|---|---|---|
|0
0|0
1|Data Register A
Data Register B|SIOADD
SIOADD+1|
|1|0|Control A|SIOADD+2|
|1|1|Control B|SIOADD+3|
|The po|rt addresses assume|that C/O IS tied|to A1 and B/A to AO|

**11-90**

---

<!-- page:452 -->
<!-- Start of picture text -->
TxD TxC
I
II
XMIT "-
Shift and
CRC Bit Insert " SYNC
Generator RegIsters
XMIT
Buffer
i" .: ~
Internal Bus Channel ~
II Control
and
i" Status
'< '7
REC
FIFO
CRC SYNC
Checker REC Detect
~ Shift Bit Stnp and -v
I 1
RxD RxC
<!-- End of picture text -->

Figure 11-32. Block Diagram of $10 Channel 

11-91

---

<!-- page:453 -->
###### Write Regllte..
**The ZSO 510 contains eight registers in each channel that are programmed (written into) by the system software** to configure the functional personality of each channal. All Write registers. with the exception of Write Aegister 0, **require two bytes to be property programmed. The first byte contains three bits that pOint to the selected register** (DO~02); **the second byte IS the actusl control word that is being written to that register to configure the SIO.** 

**Write Register 0 is 8 special case. RESET (either internal command or external input) will initialize the 510 to Write** Aegister O. All basic commands (CM02-CMDO) and CAC controls (CACO, CACn cen be accessed with a single byte **using Write Register O.** 

Contained in the first byte of any Write register access are the basic commands (CM02-CMDO) and the CAC controls (CACO,CAC1) so that meximum system control and flexibility is maintained. 

**Write** Regilt" 0 

<!-- Start of picture text -->
0 0 0 Register 0
0 0 1 Aegister 1
0 1 0 Aegister 2
0 1 1 Aegister 3
1 0 0 Aegister 4
1 0 1 Aegister 5
1 1 0 RegIster 6
1 1 1 Register 7
o 0 o Null Code
o 0 1 Send Abort (SOLC)
o 1 o Reset External or Status interrupts
o 1 1 Channel Reset
1 0 o Aeset Ax Interrupt on First Charseter
1 0 , Rsset Tx Interrupt Pending
1 1 o Error Aem
1 1 1 Aetum from Interrupt (Ch-A Onlyl.
o 0 Null Code
o 1 Aeset Ax CAC Checker
1 0 Aeset Tx CAC Generstor
1 1 Aeset CAe/SYNCS Sent/Sending latch
<!-- End of picture text -->

###### Write Regllter 1
<!-- Start of picture text -->
I 07 1 06  1 05  1 D4 I 03 I 02 I 01  I  DO  I
~ ~ • t
External Interrupt Enable
Tx Interrupt Enable
Status Affects Vector (Ch-B Only;
0 0 Ax Interrupt Disable
0 1 Rx Interrupt on Rrst Charactsr Only or Error
1 0 Interrupt on All Rx Characters (Parity Affects Vector)
1 1 Interrupt on All Ax Charscters (Parity Doea Not Affect Vector)
WAIT/AEADY on AIT
WAIT FN/AEAOY FN
WAIT/AEAOY Enable
<!-- End of picture text -->

Figure 11-33. SIO C9ntrol or Write Registers 

.11-92

---

<!-- page:454 -->
<!-- Start of picture text -->
Write Register 2
I 07 1 06 1 05 I 04 1 03  1 02 1 01  1 DO  I
~
,
VO
V1
V2
V3 Interrupt
V4 Vector
V5
V6
V7
Write Register 3
I 07 1 06  1 05 I 04 1 03 102 I 01 I , DO I
Rx Enable
SYNC Character Load Inhibit
Address Search Moda (SOLC)
Rx CRC Enable
Enter Hunt Moda
Auto Enables
o 0 Rx 5 Bits/Character
o 1 Rx 6 Bits/Character
1 0 Rx 7 Bits/Charactar
1 1 Rx 6 Bits/Character
Write Register 4
'-----  Parity Enable
L... Parity Even/Odd
o 0 SYNC Modss Enable
o 1 1 Stop Bit/Character
1 0 1-1/2 Stop Bits/Character
1 1 2 Stop Bits/Character
o 0 8 Bit SYNC Character
o 1 16 Bit SYNC Character
1 0 SOLC Mode (01111110 SYNC Ragl
1 1 External SYNC Mode
o 0 x1 Clock Mode
o 1 x16 Clock Mode
1 0 x32 Clock Mode
1 1 x64 Clock Mods
<!-- End of picture text -->

Figure 11-33. 510 Control or Write Registers (Continued) 

**11-93**

---

<!-- page:455 -->
<!-- Start of picture text -->
Write Reglater 6
I 07 1 06  1 OS  1 04 1 03  1 02 1 01  1DO  I
•
I ,
Tx CRC Eneble
RTS
SOlC/CRC-16
Tx Eneble
Send BREAK
0 0 Tx S Bits {or lessl/Cheracter
0 1 Tx 7 Bits/Character
1 0 Tx 6 Bits/Cherecter
1 1 Tx 6 Bits/Cheracter
OTR
Write Regleter 6
I 07  1 D61 Dsl 041 D3 1 021 DIlDO I
II
f
SYNC Bit 0
SYNC Bit 1
SYNC Bit 2
SYNC Bit 3
Aiso SOlC Address Fiei
SYNC Bit 4
SYNC BitS
SYNC Bit 6
SYNC Bit 7
Write Reglater 7
I D7 1D6 I DS ID4 103 I D2 I Dl I DO  I
j
f
SYNC Bit 6
SYNC Bit 9
SYNC Bit 10
SYNC Bit 11 For  SOle it must be programmed
SYNC Bit 12 to "01111110" for F1eg Recognition
SYNC Bit 13
SYNC Bit 14
SYNC Bit lS
<!-- End of picture text -->

Figure 11-33. SIO Control or Write Registers (Continued) 

11-94

---

<!-- page:456 -->
###### Read Raglate.. 

The zao SID contains threa registers thet can be read to obtain the status of each channel. Status information includes error conditions, interrupt vector, and standard communication interface protocol signals. To read the con~ tents of e selected Raad registar. the system software must first write out to the SID the byte containing pointer information (OO~D2) in exactly the same manner 8S s Write register operation. Then. by issuing a READ operation, the contents of the addressed Read/Status register can be read by the zao CPU. 

The real power in this type of command structure is that the programmer has complete freedom, after pointing to the selected register. of either reading or writing to initialize or test that register. By designing software to Initialize the zao Sig in a modular. structured fashion. the programmer can use the powerful ZSO BlOCk I/O instructions to significantiv simplify and speed his software development and debug. 

<!-- Start of picture text -->
Read Reglater 0
I 07 106 105 104 103 I 02 101 1DO I
I
~ ,
Rx Character Available
Interrupt Pending (Ch-A Oniyi
Tx Buffer Empty
OCO
SYNC/HUNT
CTS
Sending CRC/SYNCS
BREAK/ABORT
Read Register 1
I 07 106 1 05 1 04 103 102 101 1DO I
~
An Sent
I-Field Bits I-FiBld Bits In
in PreVIOus Second Previous
Byte Bvte
1 0 0 0 3
Ftesidue Data for
0 1 0 0 4
8 Rx Bits/Character
1 1 0 0 5
0 0 1 0 6 Programmed
1 0 1 0 7
0 1 1 0 6
1 1 1 1 6
0 0 0 2 8
Panty Error } Special Rx
Ax Overrun Error
Condition
CRC/Framlng Error
Interrupts
End of Frame (SOLCI
<!-- End of picture text -->

Figure 11-34. 510 Status or Read Registers 

11-95

---

<!-- page:457 -->
<!-- Start of picture text -->
Reed Register 2 (Channel B Onlyl
I07/ 06/ osl 041 031 021 01 I DO  I
L VO
VI
V2
V3 Interrupt
V4 Vector
VS
V6
V7
<!-- End of picture text -->

Figure 11-34. SIO Status or Read Registers (Continued) 

**11-96**

---

<!-- page:458 -->
Note the following special features of the SIO: 

- 1) Input and output Instructions address physically distinct **SPECIAL** registers. There is no way to read the control registers or write **FEATURES** into the status registers. **OFSIO** 

- 2) All control registers for a channel share a single port address. Thus two bytes are required to change the contents of any control reg'ister except Register O. 

- 3) RESET Initializes the SIO to Write Register O. It also disables ISiOl both receivers arrd transmitters. deactivates all control sig~ nals. and disables all interrupts. We will discuss the SIO Interrupt system in Chapter 12. 

- 4) The SIO must be configured before It can be used. The easiest way to do this is by placing the required bytes into a table and using the repeated Block I/O instruction. The table must Include both the bytes needed to address the various registers and the data that must be placed Into them. A typical routine would be: 

|LD|B.LENG|;NUMBER OF WORDS IN TABLE|
|---|---|---|
|LD|C.SIOCRA|;PORT NUMBER|
|LD|HL.CTLTAB|;START OF CONTROL TABLE|
|OTIR||;CONFIGURE SIO|

- 5) The RS-232 signals are all active-low. However. the SIO control bits for these signals are active-high O.e.. a logic '1' In a control bit sends an RS-232 signal lowl. 

- 6) The SIO requires an external clock. In asynchronous communications at 110 Baud. 1760 Hz is usually supplied and the X16 mode is used. The SIO will sample the bits at the clock frequency for synchronization and to avoid false start bits caused by nOise on the line. 

- 7) The Data Ready (Rx Character Available) flag IS bit 0 of Read Register O. The Peripheral Ready (Ix Buffer Empty) flag IS bit 2 of Read Register O. 

- 8) Error status bits (panty. overrun. and framing) are in Read Register 1. 

11-97

---

<!-- page:459 -->
###### EXAMPLES
###### **Teletypewriter** **_1/0_ via a USART** 

**Task 1:** Read from teletypewriter through SIO 

**Purpose:** Receive data from a teletypewriter through an SIO and place the data into memory location 0040. The data IS _7-bit_ ASCII with odd parity. 

###### Source Program:
||LD
OUT|AA
(SIOCRAl.A|:ACCESS WRITE REGISTER 4|
|---|---|---|---|
||LD|A.01 000001 B
|:X16 CLOCK MODE. ODD PARITY|
||OUT|(SIOCRA).A||
||LD|A.3
|:ACCESS WRITE REGISTER 3|
||OUT|(SIOCRA).A||
||LD
OUT|A.Ol000001B
(SIOCRAl.A
|:7 BIT CHARACTERS. ENABLE RECEIVER|
||SUB|A|:ACCESS READ REGISTER 0|
||OUT|(SIOCRA).A||
|WAITD:|IN|A.(SIOCRA)|;GET STATUS|
||RRA||:IS DATA AVAILABLE?|
||JR|NC,WAITD|:NO. WAIT|
||IN|A.(SIODRA)|:YES. GET DATA|
||LD
HALT|(40Hl.A|:SAVE DATA IN MEMORY|

**11-98**

---

<!-- page:460 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|0000|3E||LO|AA|
|0001|04||||
|0002|03||OUT|(SIOCRA),A|
|0003|SIOCRA||||
|0004|3E||LO|A,01000001B|
|0005|41||||
|0006|03||OUT|(SIOCRA),A|
|0007|SIOCRA||||
|0008|3E||LO|A,3|
|0009|03||||
|OOOA|03||OUT|(SIOCRA),A|
|OOOB|SIOCRA||||
|OOOC|3E||LO|A,01000001 B|
|0000|41||||
|OOOE|03||OUT|(SIOCRA),A|
|OOOF|SIOCRA||||
|0010|97||SUB|A|
|0011|03||OUT|(SIOCRA),A|
|0012|SIOCRA||||
|0013|DB|WAITO:|IN|A,(SIOCRA)|
|0014|SIOCRA||||
|0015|1F||RRA||
|0016|30||JR|NC.WAITO|
|0017|FB||||
|0018|DB||IN|A,(SIOORA)|
|0019|SIOORA||||
|001A|32||LO|(40H),A|
|001B|40||||
|001C|00||||
|0010|76||HALT||

**11-99**

---

<!-- page:461 -->
The program establishes Write Register 4 as follows: 

Bits 7 and 6 = 01 to select X16 clock mode (1760 Hz must be supplied) Bit 1 = 0 to select odd parity 

**EXAMPLE OFSIO CONFIGURATION** 

Bit 0 = 1 to enable parity checking 

The program establishes Write RegIster 3 as follows: 

Bits 7 and 6 = 01 for 7 bIts per character Bit 0 = 1 to enable the receiver 

The received data status bit IS bit 0 of Read Register O. 

Note that any errors found will be reported in Read Register 1: 

Bit 6 = 1 for a framing error (no stop bit> 

Bit 5 = 1 for an overrun error (more data received before previous data read) 

**SIO ERROR STATUS** 

Bit 4 = 1 for a parity error 

Try adding an error checking routine to the program. Set 

(0061) 0 if no errors occurred 1 if a parity error occurred 2 if an overrun error occurred 3 if a framing error occurred. 

Note that the receiver always checks for one stop bit. 

**11·100**

---

<!-- page:462 -->
**Task 2:** Wnte to teletype through SIO. 

|**Purpose:**|Send data
The data|from memory l
 is 7-blt ASCII wi|ocation 0040 to a teletypewriter through an SIO.
th odd panty.|
|---|---|---|---|
|**Source P**|**rogram:**|||
||LD|AA|:ACCESS WRITE REGISTER 4|
||OUT|(SIOCRA},A||
||LD|A.01001101B|:X16 CLOCK MODE. 2 STOP BITS. ODD PARITY|
||OUT|(SIOCRA},A||
||LD|A.5|:ACCESS WRITE REGISTER 5|
||OUT|(SIOCRA},A||
||LD
OUT|A.00101000B
(SIOCRA},A|:7 BIT CHARACTERS. ENABLE TRANSMITIER|
||SUB|A|:ACCESS READ REGISTER 0|
||OUT|(SIOCRA},A
||
|WAITR:|IN|A.(SIOCRA)|:GET STATUS|
||BIT|2.A|:IS TRANSMITIER READY?|
||JR|Z.WAITR|:NO. WAIT|
||LD|A.(40H)|:YES. GET DATA|
||OUT
HALT|(SIODRA},A|:AND TRANSMIT IT|

**11-101**

---

<!-- page:463 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hex)|Instru
(Mnem|ction
onic)|
|---|---|---|---|
|0000|3E|LO|A,4|
|0001|04|||
|0002|03|OUT|(SIOCRA).A|
|0003|SIOCRA|||
|0004|3E|LD|A,01001101B|
|0005|40|||
|0006|03|OUT|(SIOCRA).A|
|0007|SIOCRA|||
|0008|3E|LO|A,5|
|0009|05|||
|OOOA|03|OUT|(SIOCRA).A|
|OOOB|SIOCRA|||
|OOOC|3E|LD|A,00101000B|
|0000|28|||
|OOOE|03|OUT|(SIOCRA),A|
|OOOF|SIOCRA|||
|0010|97|SUB|A|
|0011|03|OUT|(SIOCRA).A|
|0012|SIOCRA|||
|0013|OB
WAITR:|IN|A,(SIOCRA)|
|0014|SIOCRA|||
|0015|CB|BIT|2,A|
|0016|57|||
|0017|28|JR|Z,WAITR|
|0018|FA|||
|0019|3A|LO|A,(40H)|
|001A|40|||
|001B|00|||
|001C|03|OUT|(SIOORA).A|
|OOlD|SIOORA|||
|001E|76|HALT||

The program establishes Write Register 4 as follows: 

Bits 7 and 6 = 01 to select X16 clock mode (1760 Hz must be supplied) 

Bits 3 and 2 = 11 to add 2 stop bits to each character 

Bit 1 = 0 to select odd parity 

Bit 0 = 1 to enable parity generation 

The program establishes Write Register 5 as follows: 

Bits 6 and 5 = 01 for 7 bits per character 

Bit 3 = 1 to enable the transmitter 

The transmitter status bit is bit 2 of Read Register 1. 

**11·102**

---

<!-- page:464 -->
###### STANDARD INTERFACES 

Other standard Interfaces besides the TTY current-loop and RS-232 can also be used to connect peripherals to the microcomputer. Popular ones include: 

- 1) The senal RS449. RS422, and RS423 Interfaces.<sup>13</sup> 

- 2) The 8-bit parallel General Purpose Interface Bus, also known as IEEE-488 or Hewlett-Packard Interface Bus (HPIBl.14 

- 3) The S-l 00 or Altalr/lmsai hobbYist bus.<sup>15</sup> This is also an 8-bit bus. 

- 4) The Intel Multibus.<sup>16</sup> This IS another 8-blt bus that can, however, be expanded to handle 16 bits In parallel. 

###### PROBLEMS
###### 6) Separating Closures from an Unencoded Keyboard
**Purpose:** The program should read entnes from an unencoded 3 x 3 keYboard and 

place them Into an array. The number of entnes required IS In memory location 0040 and the array starts In memory location 0041. 

Separate one closure from the next by waiting for the current closure to end. Remember to debounce the keyboard (this can be Simply alms wait). 

###### Sample Problem:
(0040) = 04 Entnes are 7. 2. 2, 4 Resu It: (0041) 07 (0042) 02 (0043) 02 (0044) 04 

###### 7) Read a Sentence from an Encoded Keyboard
**Purpose:** The program should read entnes from an ASCII keyboard (7 bits with a zero 

Parity bit) and place them Into an array until It receives an ASCII penod (hex 2El. The array starts in memory location 0040. Each entry IS marked by a strobe as In the example given under An Encoded Keyboard. 

###### Sample Problem:
Entnes are H. E. L. L. O.. Result: (0040) 48 H (0041) 45 E (0042) 4C L (0043) 4C L (0044) 4F 0 (0045) 2E 

**11-103**

---

<!-- page:465 -->
###### 8) A Variable Amplitude Square Wave Generator
**Purpose:** The program should generate a square wave, as shown In the next figure, using a D/A converter. Memory location 0040 contains the scaled amplitude of the wave, memory location 0041 the length of a half cycle in milliseconds, and memory location 0042 the number of cycles, 

Assume that a digital output of 8016 to the converter results In an analog output of zero volts, In general. a digital output of D results in an analog output of VOUT = -VREF _(D-80)/80_ volts. 

<!-- Start of picture text -->
Sample Problem:
(0040) AO (hex)
(0041) 04
(0042) 03
Result:
+VREF I
iVREF i
~:: -V:E~ ~----F----t- ---F----\- ----1-- ---\-----1-
-VREF -4H'
I 4ms TI~ ~
I
The base voltage IS 8016 = 0 volts.
Full scale IS 10016 = -VREF volts.
So A016 = (AO-80)/80 X -VREF = -VREF/4
<!-- End of picture text -->

The program produces 3 pulses of amplitude VREF/4 with a half cycle length of 4 ms, 

###### 9) Averaging Analog Readings
**Purpose:** The program should take four readings from an AID converter ten milliseconds apart and place the average In memory location 0040. Assume that the AID conversion time can be Ignored. 

###### Sample Problem:
Readings are (hex) 86, 89, 81. 84 

Result: (0040) = 85 

###### _10)_ A 30 Character-per-Second Terminal
**Purpose:** Modify the transmit and receive routines of the example given under A Teletypewriter to handle a 30 cps terminal that transfers ASCII data with one stop bit and even parity. How could you write the routines to handle either terminal depending on a flag bit in memory location 0060: e.g., (0060) = 0 for the 30 cps terminal. (0060) = 1 for the 10 cps terminal? 

**11-104**

---

<!-- page:466 -->
###### REFERENCES
1. Barnes. J., and V Gregory. "Use Microcomputers to Enhance Performance with NOIsy Data." EON. August 20. 1976. pp. 71-72. 

2. Swanson. R.. "Understanding Cyclic Redundancy Codes." Computer Design. November 1975. pp. 93-99: and McNamara. J. E.. Technical Aspects Qfi5iila Communication. Digital Equipment Corp.. Maynard. Mass. 1977 

3. For example. the Z80 Direct Memory Access Controller (or DMA) for Z80 based microcomputers IS described in An IntroductIOn to Microcomputers: Volume 2- Some Real Microprocessors. 

4. The TTL Data Book for Design Engineers. Texas Instruments Inc.. P O. Box 5012. Dallas. Texas 75222. 1976. 

5. Dilatush. E.. "Special Report: Numeric and Alphanumeric Displays." EON. February 5. 1978. pp. 26-35. 

6. See Reference 4. 

- 7 Hnatek. E. R.. A User's Handbook of _DIA_ and _AID_ Converters. Wiley. New York. 1976. 

8. See Reference 7 

9. See also D. Guzeman. "Marry Your p.P to Monolithic AIDs." Electronic Design. -- 

January 18. 1977. pp. 82-86. 

10. For a discussion of UARTs. see P Rony et al.. "The Bugbook Ila." E and L Instruments Inc.. 61 First Street. Derby. CT. 06418: or D. G. Larsen et al.. "INWAS: InterfaCing With Asynchronous Serial Mode," IEEE Transactions on Industrial Electronics and Control Instrumentation. February 1977, pp. 2-12. Also see McNamara. Reference 2. 

11. The offiCial RS-232 standard IS available as "Interface between Data Terminal Equipment and Data Communications Equipment EmplOYing Serial Binary Data Interchange." EIA RS-232C August. 1969. You can find Introductory descriptions of RS-232 In G. Pickles. "Who's Afraid of RS-232?," Kilobaud. May 1977. pp. 50-54 and in C. A. Ogdin. "Microcomputer Buses - Part II." Mini-Micro Systems. July 1978. pp. 76-80. Ogdin also describes the newer RS-449 standard. 

12. The SIO is discussed more completely In Volume 3 of An Introduction to Microcomputers; the follOWing reference describes ItS use as a data link controller: Welssberger. A. J.. "Data-Link Control Chips; Bringing Order to New Protocols," Electronics. June 8. 1978. pp. 104-112. 

13. Electronic Industries ASSOCiation. "Electrical Characteristics of Balanced Voltage Digital Interface CirCUits," EIA RS-422. April 1975. 

   - Electronic Industries ASSOCiation. "Electrical Characteristics of Unbalanced Voltage Digital Interface CirCUits," EIA RS-423. April 1975. 

Electronic Industries ASSOCiation. "General Purpose 37-Posltlon and 9-Posltlon Interface for Data Terminal EqUipment and Data Circuit Terminating EqUipment EmplOYing Serial Binary Data Interchange," EIA RS-449. November 1977 

- Morris. D.. "ReVised Data Interface Standards." Electronic Design. September 1. -- 

- 1977. pp. 138-141. 

**11-105**

---

<!-- page:467 -->
14. Institute of Electrical and Electronics Engineers, "IEEE Standard Digital Interface for Programmable Instrumentation," IEEE Std 488-1975-ANSI Me 1.1-1975. 

   - J. B. Peatman, Microcomputer-Based Design, McGraw-HilI. New York, 1977; Loughry, D. C. and M. S. Allen, "IEEE Standard 488 and Microprocessor Synergism," Proceedings olthe IEEE, February 1978, pp. 162-172. 

15. Morrow. G.. and H. Fullmer, "Proposed Standard for the S-100 Bus," Computer, May 1978. pp. 84-89. 

   - Smith. M. L.. "Build Your Own Interface:' Kilobaud, June 1977, pp. 22-28. 

16. Rolander, T.. "Intel Multibus Interfacing:' Intel Application Note AP-28. Intel CorporatIOn, Santa Clara. CA.. 1977 

**11-106**

---

<!-- page:468 -->
###### Chapter 12 INTERRUPTS
Interrupts are inputs that the CPU examines as part of each instruction cycle. These inputs allow the CPU to react to asYnchronous events in a more efficient manner than polling each _device._ When Interrupts are utilized to initiate I/O. generally more hardware than ordinary. programmed I/O IS required. but this provides a faster and more direct response. 1 

Why use Interrupts? Interrupts allow events such as alarms. power failure. the passage of a certain amount of time. and peripherals haVing data or being ready to accept data to get the immediate attention of the CPU. The programmer does not need to poll _every_ 

**REASONING BEHIND INTERRUPTS** 

_deVice._ nor need the programmer worry about the system completely missing events. An interrupt system IS like the bell on a telephone -It nngs when a calliS _received_ so that you don't _have_ to pick up the _receiver_ occaSionally to see if someone IS on the line. The CPU can go about ItS normal business (and get a lot more done!. When something happens. the interrupt rouses the CPU and forces it to service the input before resuming normal operations. Of course. this simple description becomes more complicated (just like a telephone SWitchboard) when there are many Interrupts of varying importance and there are tasks that cannot be interrupted. 

The implementation of Interrupt systems vanes greatly. Among the questions that must be answered to characterize a particular system are: 

**CHARACTERISTICS OF INTERRUPT SYSTEMS** 

- 1) How many Interrupt Inputs are there? 

- 2) How does the CPU respond to an interrupt? 

- 3) How does the CPU determine the source of an Interrupt if the number of sources exceeds the number of Inputs? 

- 4) Can the CPU differentiate between Important and unimportant interrupts? 

- 5) How and when IS the Interrupt svstem enabled and disabled? 

There are many different answers to these questions. The aim of all the Implementations. _however._ is to _have_ the CPU respond rapidly to interrupts and resume normal activity afterwards. 

The number of Interrupt Inputs on the CPU chip determines the number of different responses that the CPU can produce Without any additional hardware or software. Each Input can produce a different Internal response. Unfortunately. most microprocessors _have_ a _very_ small number (one or two. tYPically) of separate Interrupt Inputs. 

The ultimate response of the CPU to an interrupt must be to transfer control to the correct Interrupt service routine and to _save_ the current _value_ of the Program Counter. The CPU must therefore execute a Jump-to-Subroutine or Call instruction with the beginning of the Interrupt service routine as ItS address. ThiS action will save the return address In the Stack and transfer control to the interrupt service routine. The amount of external hardware required to produce thiS response vanes greatly. Some CPUs internally generate the instruction and the address: others require external hardware to form them. The CPU can only generate a different instruction or address for each separate input. 

**12-1**

---

<!-- page:469 -->
If the number of Interrupting devices exceeds the number of Inputs. the CPU will need extra hardware or software to identify the source of the Interrupt. In the simplest case. the software can be a polling routine which checks the status of the _devices_ that may be interrupting. The only _advantage_ of such a system over normal polling IS that the CPU knows that at least one _device_ is _active._ The alternative solution IS for additional hardware to provide a unique data input (or _"vector")_ for each source. The two alternatives can be mixed: the _vectors_ can Identify groups of inputs from which the CPU can identify a particular one by polling. 

**IPRIORITY I** 

An interrupt system that can differentiate between important and unimportant interrupts IS called a "priority Interrupt system." Internal hardware can provide as many priority levels as there are inputs. External hardwarll can provide additional levels through the use of a Priority register and comparator. The external hardware does not allow the Interrupt to reach the CPU unless its priority IS higher than the contents of the Priority register. A PriOrity interrupt system may need a special way to handle low-priority Interrupts that may be Ignored for long periods of time. 

**ENABLING AND DISABLING INTERRUPTS** 

Most interrupt systems can be enabled or disabled. In fact. most **ENABLING** CPUs automatically disable Interrupts when a RESET is performed **AND** (so that the programmer can configure the Interrupt system) and **DISABLING** on accepting an interrupt (so that the Interrupt will not interrupt **INTERRUPTS** its own _service_ routine). The programmer may wish to disable interrupts while preparing or processing data. performing a timing loop. or executing a mu Itl-byte operation. 

**NON-MASKABLE INTERRUPT** 

An Interrupt that cannot be disabled (sometimes called a "nonmaskable InterrupC) may be useful to warn of power failure. an _event_ that obviously must take precedence over all other ac- _tiVitieS._ 

**DISADVANTAGES OF INTERRUPTS** 

The advantages of interrupts are _obvious._ but there are also disadvantages. These include: 

- 1) Interrupt systems may require a large amount of extra hardware. 

- 2) Interrupts still require data transfers under program control through the CPU. There is no speed _advantage_ as there is With DMA. 

- 3) Interrupts are random inputs. which makes debugging and testing difficult. Errors may occur sporadically. and therefore may be _very_ hard to find.<sup>2</sup> 

- 4) Interrupts may involve a large amount of _overhead_ if many registers must be _saved_ and the source must be determined by polling. 

###### zso INTERRUPT SYSTEM
The zao's internal response to an interrupt IS fairly complex. since there are three different operating modes. The interrupt system consists of: 

- 1) An active-low maskable interrupt Input (lNT) and an _actlve-_ low non-maskable Interrupt input (NMi). 

- 2) Two enable flipcflops (lFF1 and IFF2). IFF1 can be set or reset to enable or disable interrupts. IFF2 serves as temporary storage for IFF1 during non-maskable interrupts. 

<!-- Start of picture text -->
ZSO
INTERRUPT
INPUTS
<!-- End of picture text -->

**12-2**

---

<!-- page:470 -->
The ZSO checks the current status of the interrupt system at the end of each instruction cycle. If an interrupt is active and enabled. the response is as follows:<sup>3</sup> 

**_lSO_ INTERRUPT RESPONSE** 

- 1) The CPU disables the Interrupt system by clearing IFF1. IFF2. however. is left in its original state if a non-maskable interrupt has occurred. Note that RESET clears both Interrupt flip-flops so that the system can be configured before interrupts are enabled. 

- 2) The CPU executes a special Interrupt Acknowledge cycle. distinguished by the M1 signal (operation code fetch) being active. MREO (memory request) inactive (so the CPU will not perform ItS normal memory access). and 10RO (input/output request) active so that an interrupt response vector can be placed on the Data Sus. 

The remainder of the response depends on the Interrupt mode and the source. 

**Note in particular that the** **_lSO_ will check for interrupts after each transfer or comparison in a Block Move. Block Compare. or Repeated Block I/O instruction.** 

The ZSO has the following special instructions for use with the Interrupt system: 

**_lSO_ INTERRUPT INSTRUCTION** 

- 1) EI (Enable Interrupts) enables the maskable Interrupt by setting the Interrupt flip-flops. 

- 2) 01 (Disable Interrupts) disables the maskable Interrupt by clearing the Interrupt flipflops. 

- 3) RST (Restartlls a one-word Call instruction that saves the current value of the Program Counter in the Stack and Jumps to the address specified In the instruction. Table 12-1 contains the various Restart instructions and their destination addresses. RST is often used in interrupt systems because it IS a one-word Instruction that is easy to form and place on the Data Bus. 

- 4) RETI (Return from Interrupt) acts exactly like a normal Return (RET) Instruction except that ZSO peripheral chips (PI Os. SIOs. and CTCs) recognize this Instruction and use it as a notification that the current Interrupt service routine has been completed. 

- 5) RETN (Return from Non-Maskable Interrupt) acts exactly like a normal Return (RET) Instruction except that it loads IFF1 from IFF2 so as to restore the original state of the interrupt system. 

- 6) LD A.I loads the Accumulator with the contents of the I (Interrupt _Vector)_ register. This instruction (and LD A.R) also places IFF2 into the _PIO_ bit of the Flag register. That flag can then be tested or saved in the Stack. 

- 7) LD LA loads the I (Interrupt Vector) register with the contents of the Accumulator. S) 1M (Set Interrupt Model determines the mode in which interrupts are serviced. The three options are O. 1. or 2; these are described later in this chapter. 

###### Non-Maskable Interrupt
**_lSO_ NON-MASKABLE INTERRUPT** 

The non-maskable interrupt is an edge-sensitive (negative **_lSO_** edge triggered) input. The processor therefore reacts only to **NON-MASKABLE** the edge of a pulse on thiS line. and the pulse will not interrupt **INTERRUPT** its own service routine. Non-maskable interrupts are useful for applications that must respond to loss of power li.e.. must save data in a low-power memory or switch to a backup battery). Typical applications are commUnications equipment that must retain codes and partial messages and test equipment that must keep track of partially completed tests. 

**12-3**

---

<!-- page:471 -->
Table 12-1 The Restart (RST) Instructions 

|**RST Instruction**|**Operation Code**|**Destinati**|**on Address**|
|---|---|---|---|
|**(Mnemonic)**|Hex!|(Hex)|(Decimal)|
|RSTO|C7|0000|0|
|RST 8|CF|0008|08|
|RST 10H
|D7|0010|16|
|RST 18H|OF|0018|24|
|RST 20H|E7|0020|32|
|RST 28H|EF|0028|40|
|RST 30H|F7|0030|48|
|RST 38H|FF|0038|56|

The Z80 responds to a non-maskable interrupt as follows: 

- 1) It clears IFF1, thus disabling all interrupts (but saving the old state of IFF1 In IFF2L 

- 2) It Ignores the next Instruction fetched from memory and instead jumps to memory location 006616. saving the old value of the Program Counter in the Stack, 

Remember that a RETN instruction at the end of the service routine will restore the old state of IFF1 from IFF2, 

We will not discuss the non-maskable Interrupt further. Henceforth. we will assume that all Interrupt inputs are tied to INT 

###### ZSO Interrupt Modes
The Z80 has three interrupt modes, The programmer can choose any of these modes with the appropriate 1M instruction, On reset. the processor always enters Mode O. The modes are: 

###### Mode 0
In this mode. the CPU uses the data input during the Interrupt Acknowledge cycle as an instruction, This mode is the same as the 8080 Interrupt response mode,4 

The normal data input that must be proVided externally is a RST instruction (see Table 12-lL 

RST is useful In Interrupt systems for the following reasons: 

- 1) It IS a one-word Instruction and so requires only one fetch cycle, 

<!-- Start of picture text -->
RESTART
INSTRUCTION
<!-- End of picture text -->

- 2) It prOVides eight different destination addresses or vectors, 

- 3) Its vectors are far enough apart to allow Jump instructions to reach the actual service routines, 

- 4) It is easy to form. since five of the bits are always '1.' An 8-to-3 encoder can proVide the other three bits qUite easily, 

RST has the following disadvantages: 

- 1) It cannot provide more than eight vectors, 

- 2) Its vectors are not far enough apart to allow space for entire Interrupt serYlce routines, 

- 3) Its vectors are In a fixed area of memory, 

- 4) RST 0 has the same destination address as the RESET input and is therefore very difficult to use, The system needs hardware to differentiate between RESET and RST O. since the two cannot be distinguished by software alone, 

**12-4**

---

<!-- page:472 -->
Remember that RST saves the old Program Counter in the Stack Just as CALL does. 

###### Mode 1
In this mode. the CPU Ignores the data input dUring the Interrupt Acknowledge cycle and always executes RST 38H. thus Jumping to memory location 003816 and saving the old Program Counter In the Stack. This mode IS equivalent to Mode 0 if the data input IS always RST 38H (FF16). 

The advantage of this mode IS that no external hardware IS required. Its disadvantages are that there IS no way to directly differentiate among Interrupt sources and the destination address IS fixed. Mode 1 is useful In applications that have only one or _two_ interrupt sources and In which minimum hardware cost IS essential. 

###### Mode 2
In this mode. the CPU uses the data input as part of an address from which to get the starting address of the Interrupt service routine. When an interrupt IS accepted. the CPU: 

- 1) Disables further Interrupts by clearing IFF1 and IFF2. 

- 2) Stores the old Program Counter In the RAM Stack. 

- 3) Forms a pOinter from the contents of Register I (eight MSBs) and the Data Bus Input dUring the Interrupt Acknowledge cycle (eight LSBs). The least significant bit of this pOinter IS forced to zero. 

- 4) Fetches an address from the _two_ memory locations starting with the one referred to by the pOinter (see Figure 12-1). 

- 5) Transfers control to the address obtained from memory. 

Interrupt response in thiS mode requires 19 clock cycles. 

The advantage of thiS mode is that It can provide a full page of 128 Interrupt service vectors located anywhere In memory. The disadvantages of thiS approach are that the interrupt response is slower and the system must be initialized. as follows: 

- 1) The table of vectors must be loaded Into memorv if it IS not In ROM. 

- 2) The I register must be loaded with the eight most significant bits (or page number) of the table address. Note that RESET clears Register I. You can load I with a value as follows: 

LD A.IPGNO ;GET INTERRUPT PAGE NUMBER LD LA :STORE IN VECTOR REGISTER 

3) Interrupt Mode 2 must be set with the instruction 1M 2. 

Mode 2 IS designed to work with Z80 PIOs. SIOs. and CTCs. PIO and SIO Interrupts are described later In this chapter. 

###### ZSO/SOSO INTERRUPT COMPATIBILITY
Mode 0 for the Z80 interrupt system IS. as mentioned. identical to the 8080 Interrupt response. The 8080 does not have Interrupt Modes 1 or 2. although Mode 1 IS really Just a special case of Mode O. The 8080 also has no NMI input. 

The 8085 has additional Interrupt inputs. not available on either the 8080 or the Z80. The 8085 also has a non-maskable interrupt (called TRAP) that forces a call to a different address (2416) than that used by the Z80 NMI input. 

**12-5**

---

<!-- page:473 -->
<!-- Start of picture text -->
, \
desired starting address
pointed to by:
Interrupt
8 Bits from 7 bits from Service
I I Register I Peripheral lo~ low-order > Routine
Starting
high-order
Address
Table
<!-- End of picture text -->

Figure 12-1. Forming an Interrupt Vector In Interrupt Mode 2 

###### PIO INTERRUPTS
Most Z80 Interrupt systems involve PIOs. Each port of the PIO has the follOWing features for use with Interruots: 

<!-- Start of picture text -->
PIO
INTERRUPTS
<!-- End of picture text -->

- 1) An 8-blt Interrupt Vector register used to hold the eight least significant bits of the table address formed by the CPU In Interrupt Mode 2. 

- 2) An Interrupt enable bit. 

- 3) An Interrupt Control register used to determine the logical operation performed and the active polarity monitored for generating Interrupts In the control mode. 

- 4) An Interrupt Mask register used to determine which data lines will be monitored to generate Interrupts in the control mode. 

The Interrupt Vector register In each port can be accessed by WritIng a control word with a zero In ItS least Significant bit. as shown below (see also Table 11-2): 

<!-- Start of picture text -->
PIO
INTERRUPT
VECTOR
<!-- End of picture text -->

<!-- Start of picture text -->
07 06 05 04 03 02 01 00
Signifies this control word is an
Interrupt vector
<!-- End of picture text -->

A tYPical sequence to establish the value In this register is: 

LD A.IVECT OUT (PIOCRI.A 

where IVECT has a '0' In ItS least Significant bit. The starting address for the Interrupt service routine IS at address IVECT on the page aSSigned to the table of starting addresses for service routines. 

**12-6**

---

<!-- page:474 -->
<!-- Start of picture text -->
07 06 05 04 03 02 01 00
......_ ..-_..v- V
used In Mode 3 only signifies Interrupt control word
<!-- End of picture text -->

Figure 12-2. Format for a PIO Interrupt Control Word 

<!-- Start of picture text -->
07 06 05 04 03 02 01 00
<!-- End of picture text -->

**Only those port lines whose mask bit IS zero will be monitored for generatmg an mterrupt.** 

Figure 12-3. Format for a PIO Interrupt Mask 

We can set the Interrupt control word in each port by writing a control word with the format shown In Figure 12-2. If the port IS In Mode 3. bits 06. 05. and 04 have the following meanings: 

- 1) 06 = 1 means that all monitored I/O lines must become active to cause an Interrupt (j.e.. a 10gicaiANOl. while 06 = 0 means 

**PIO INTERRUPT CONTROL MODE** 

- that any monitored I/O line becoming active will cause an Interrupt (i.e.. a logical OR) 

Note that an Interrupt occurs only if the logical equation IS true when Interrupts are enabled or if It changes from false to true while Interrupts are enabled. 

- 2) 05 defines the active polaflty (high or lowl of the monitored I/O lines 05 means active high. 05 = 0 means active low. 

- 31 04 = 1 means that the next control word IS an Interrupt mask (Figure 12-3) Only lines with a mask bit of zero will be monitored. 04 = 0 means that the mask does not follow. 

Bit 7 of the Interrupt control word determines the value of the Interrupt enable flip-flop for the port. Interrupts may be generated if the flip-flop IS set. Power-on resets thiS flip-flop. but remember that the PIO has no RESET input. The Interrupt ena- 

**ENABLING AND DISABLING PIO INTERRUPTS** 

ble flip-flop may be set or reset without affecting the rest of the Interrupt control word by writing a control word with the flip-flop value in bit 7 and 0011 in the four least significant bits. 

Setting bit 4 of the Interrupt control word clears any pending Interrupts. ThiS can be used to clear interrupts that may have occurred Inadvertently dUfing a reset. 

**12-7**

---

<!-- page:475 -->
###### Examples
1) Interrupting output port with vector located at address **EXAMPLES OF** 8016. Remember that the page number IS in the CPU I **PIO INTERRUPT** register. **CONFIGURATION** LD A.OOOOllll B :MAKE PORT B OUTPUT OUT (PIOCRB).A LD A.80H :VECTOR ADDRESS = 80 HEX OUT (PIOCRA).A LD A, 10000011 B :ENABLE Pia INTERRUPT OUT (PIOCRBl.A 

An alternative that clears pending Interrupts as well as enabling interrupts from the port IS: 

LD A, 10010111 B :ENABLE Pia INTERRUPT OUT (PIOCRA).A 

An interrupt will occur on the rising edge of STB. 

- 2) Interrupting Input port with vector located at address 6016. 

LD A,Ol 001111 B :MAKE PORT A INPUT OUT (PIOCRA).A LD A,60H :VECTOR ADDRESS = 60 HEX OUT (PIOCRA).A LD A,l 0000011 B :ENABLE Pia INTERRUPT OUT (PIOCRA).A 

An interrupt will occur on the rising edge of STB. 

- 3) Interrupting control port with vector located at address 4816. An Interrupt will,_\Je generated if data lines A4 and A7 both go low. 

LD A.ll0011118 :MAKE PORT A CONTROL OUT (PIOCRA).A LD Al0001000B :L1NES 4,7 INPUTS - OTHERS OUTPUTS OUT (PIOCRA).A LD AA8H :VECTOR ADDRESS = 48 HEX OUT (PIOCRA).A LD A.ll010111B :ENABLE Pia INTERRUPT OUT (PIOCRA).A LD A,0111 0111 B :MONITOR LINES 4.7 ONLY OUT (PIOCRA),A 

The Interrupt control word has: 

bit 7 1 to enable the Interrupt bit 6 1 to generate an Interrupt only if all monitored lines are or become active (a logical AND) bit 5 a to specify that a logic '0' is the active state to be monitored bit 4 1 to Indicate that a mask word follows (and to reset pending interrupts) 

**12-8**

---

<!-- page:476 -->
4) Interrupting control port with vector located at address 2816. An Interrupt will be generated if any of the data lines go high. 

LD A.11001111B :MAKE PORT B CONTROL OUT (PIOCRB},A LD A.OFFH :ALL LINES INPUTS OUT (PIOCRB},A LD A.28H :VECTOR ADDRESS = 28 HEX OUT (PIOCRB},A LD A.10110111B :ENABLE INTERRUPTS OUT (PIOCRB},A SUB A :MONITOR ALL LINES OUT (PIOCRB},A 

The Interrupt control word has: 

bit 7 1 to enable the Interrupt bit 6 0 to generate an interrupt if any monitored lines become active (a logical OR) bit 5 1 to specify that a logic '1' IS the active state to be monitored bit 4 1 to indicate that a mask word follows (and to reset pending interrupts). 

Obviously a repeated Block Output instruction could be used to shorten these programs considerably. 

Each PIO also has a single interrupt output and enable signals for daisy chaining. The INT output is active-low when the PIO has an interrupt request. The enable signals are: 

lEI" (Interrupt Enable In) - high if no other deVices of higher priority are being serviced by a CPU interrupt service routine. 

**DAISY CHAINING Pia INTERRUPTS** 

lEO (Interrupt Enable Out) - high if lEI IS high and the CPU IS not servicing an interrupt from this PIO 

**Pia DAISY CHAIN SIGNALS** 

lEI and lEO can be used to form a daiSY chain (see Volume 1 of.£ill Introduction to Microcoml;1uters) in which PIOs and other devices that are connected to the chain closer to the CPU can block interrupt requests from devices further from the CPU. The advantages of the daiSY chain are: 

**ADVANTAGES AND DISADVANTAGES OF DAISY CHAIN INTERRUPTS** 

- 1) It Identifies each source uniquely. 

- 2} It requires no other hardware. 

- 3) It is easy to expand or rearrange in hardware. 

The disadvantages of the daiSY chain are: 

- 1) It can be vaned or changed only in hardware. 

- 2) It does not provide for eventual servicing of low pnonty interrupts. 

- 3) It requires extra time because signals must ripple through the chain. 

The Z80 automatically waits long enough for the signals to ripple through a chain of up to four devices when operating in Interrupt Mode 2. Additional hardware can be added to allow longer chains. 

**12-9**

---

<!-- page:477 -->
**DEVICE OPERATION IN A DAISY DAISY CHAIN** 

Note that a partlcu lar device in the chain operates as follows: 

- 1) It places Its Interrupt vector on the bus during an Interrupt **IN A DAISY DAISY** 

- Acknowledge cycle only if it has a pending interrupt re- **CHAIN** 

- quest and Interrupt Enable In is high (indicating no higher priority devices are being serviced). Interrupt Enable Out IS also set low. Within a device. Port A interrupts take precedence over Port B interrupts. 

- 2) It subsequently brings ItS Interrupt Enable Out high (enabling lower priority devices) only if a RETI Instruction is executed while ItS Interrupt Enable In IS high. 

Thus. a particular device will be serViced only when it has the highest priority request and will block lower-priority requests until ItS service routine has been completed. A hlgher-prlorltv device can Interrupt a lower-priority service routine without any difficulty. Note that a RETI Instruction at the end of the high Priority routine will not be recognized by the lower-priority device. 

###### SIO INTERRUPTS
The 510 can also serve as a source for interrupts. You should note the follOWing features of the 510 Interrupt-based systems: 

<!-- Start of picture text -->
SIO
INTERRUPTS
<!-- End of picture text -->

- 1) The transmitter Interrupt IS enabled by setting bit 1 of Write Register 1 on each channel. 

- 2) The Interrupt vector is affected by bits 2. 3. and 4 of Write Register 1 according to Tables 12-2 and 12-3. 

- 3) The Interrupt vector IS In Write Register 2 on Channel B only. It can be read from Read Register 2 on Channel B only. 

- 4) Bit 01 of Read Register 0 on Channel A IS 1 if any Interrupt condition is presenH1j1 the entire 510. 

,. 

Within an 510. Channel A Interrupts have priority over Channel B interrupts. receiver Inl terrupts have priOrity over transmitter interrupts. and transmitter Interrupts have priOrity over external or status interrupts. 

SIOs can be used in a polling Interrupt system. The CPU must check each 510 for activity by examining bit 1 of Read Register 9 on Channel A. I.e., 

|be used|in a polling Interrupt system. The CPU must|**POLLING**|
|---|---|---|
|h 510 for|activity by examining bit 1 of Read Register 9|**INTERRUPT**|
|SUB
l A. I.e.,|:ACCESS READ REGISTER 0
A|**SYSTEMS**
**WITH SIOs**|
|OUT|(SIOCRAl.A||
|IN|;GET 510 STATUS
A.(SIOCRA)||
|BIT|:ANY INTERRUPTS PENDING?
1.A||
|JR|;YES. INTERRUPT ACTIVE
NZ.SERVE||

The Important features of a zao polling system are: 

- 1) The first Interrupt examined has the highest priority. since the remaining interrupts will not be examined if the first one is active. The second interrupt has the next highest priOrity. and so on. 

- 2) The service routine must clear the SIO Interrupt by reading or writing the appropriate data register even if a data transfer is otherwise unnecessary. 

**12-10**

---

<!-- page:478 -->
Table 12-2. Further Vectoring of SIO Interrupts (Bit 2 of SIO Write Register 1 on Channel B is 1) 

<!-- Start of picture text -->
Status Affects Vector (02) (Channel B  Onlvl
if this bit IS 1. the vector retumed from an Interrupt acknowtedge cycle will be venable according to the following:
V3 V2 Vl
0 0 0 Ch 8 Transmit Buffer Empty
Ch B 0 0 1 Ch B ExtemaJfStatus Change
0 1 0 Ch B Receive Character Available
0 1 1 Ch B Special Receive Condition-
1 0 0 Ch A Transmit Buffer Empty
1 0 1 Ch A External/Status Change
Ch A
1 1 0 Ch A Receive Character Available
1 1 1 Ch A Special Receive Condition-
Panty Error or
Rx Overrun Error or
·Speclal Receive Conditions .....
CRC/Framing Error or
End of Frame (SOLCl
If this bit is O. the fixed vector programmed in the Interrupt Vector register is returned.
<!-- End of picture text -->

Table 12-3. SIO Interrupt Modes (Bits 3 and 4 of Write Register 1) 

Rec Int Mode 0 (03). Rec Int Mode 1 (04) 

Receive Interrupt Mode 0 and Receive Interrupt Mode 1 together specify the venous character available conditions: 

||04|03||
|---|---|---|---|
|Mode|Rec Int
Mode 1|Rec Int
Mode 0||
|0|0|0|Receiver interrupts disabled|
|1|0|1|Receive Interrupt on first character
onlverror|
|2|1|0|Interrupt on all Receive Characters-
Parity error affects Vector|
|3|1|1|Interrupt on all Receive Characters-
Parity error does not affect Vector|

12-11

---

<!-- page:479 -->
###### INTERRUPT EXAMPLES
###### A Startup Interrupt
**Purpose:** The computer waits for a Pia interrupt to occur before starting actual operations. 

Many systems remain inactive until the operator actually starts them or a DATA READY signal IS received. On RESET. such systems must initialize the Stack Pointer. enable the startup interrupt. and execute a HALT Instruction. Remember that RESET disables the processor interrupt and power-on disables all Pia Interrupts. In the flowchart. the decision as to whether startup is active is made In hardware O.e.. by the CPU examining the interrupt Input Internally) rather than in software. 

###### Flowchart:
|||**Initialize Stack Pointer**
Enable stertup
**mterrupt on PIO**
Enable CPU interrupt|
|---|---|---|
|**Source Program:**|||
|Main Program:|||
|RESET
EQU|o||
|ORG|RESET||
|LD
|SP.l00H
|:PUT STACK AT END OF MEMORY
|
|LD
|A.Ol 001111 B
|:PUT Pia IN INPUT MODE|
|OUT
|(PIOCRA).A||
|LD
|A.l0000111 B
|:ENABLE Pia INTERRUPT|
|OUT
|(PIOCRA).A||
|EI
||:ENABLE INTERRUPTS|
|HALT||:AND WAIT|
|Interrupt Service R|outine:||
|ORG|INTRP||
|LD
|SP.l00H
|:REINITIALIZE STACK POINTER|
|JP|START|;START MAIN PROGRAM|

**12-12**

---

<!-- page:480 -->
**Object Program:** 

|Memory Address
(Hex)|Memory Contents
(Hexl|Instruc
(Mnem|tion
onic)|
|---|---|---|---|
|Main Program:||||
|0000|31|LD|SP.100H|
|0001|00|||
|0002|01|||
|0003|3E|LD|A.01001111 B|
|0004|4F|||
|0005|03|OUT|(PIOCRA),A|
|0006|PIOCRA|||
|0007|3E|LD|A.10000111 B|
|0008|87|||
|0009|03|OUT|(PIOCRA),A|
|OOOA|PIOCRA|||
|OOOB|FB|EI||
|OOOC|76|HALT||
|Interrupt Service Ro|utine:|||
|INTRP|31|LD|SP.100H|
|INTRP+1|00|||
|INTRP+2|01|||
|INTRP+3|C3|JP|START|
|INTRP+4||||
|INTRP+5|START|||

The main program must initialize the Stack Pointer. since the interrupt response always stores the old Program Counter in the Stack. Here the service routine simply reinltializes the Stack Pointer before the actual startup routine is executed. An alternative would be to increment the Stack POinter twice before jumping to the startup routine. Remember that the Z80 comes up In Interrupt Mode O. Any other mode would require the execution of an 1M Instruction. 

**INTERRUPTS ON PARTICULAR MICROCOMPUTERS** 

The exact location of the Interrupt service routine varies **INTERRUPTS ON** with the microcomputer. If your microcomputer has no **PARTICULAR** monitor. you can start the interrupt service routine **MICROCOMPUTERS** wherever the external hardware or vector table directs the CPU. Of course. yOU should place the routine so that It does not Interfere with fixed addresses or with other programs. 

If your microcomputer has a monitor. the monitor will often oc- **INTERRUPT** cupy the RESET and Interrupt service addresses. It will then supply **HANDLING** service routines or the addresses of those routines. A typical moni- **BY** tor routine initialization would be: . **MONITORS** 

MONIN: PUSH HL ;SAVE OLD REGISTER CONTENTS LD HL.USRINT ;GET USER ADDRESS FOR SERVICE JP (HU ;JUMP TO USER SERVICE ADDRESS 

locations USRINT significant bits at program. 

You must then place the address of your service routine into memory and USRINT+1. using the normal Z80 address format with the least the lower address. Remember that MONIN is an address in the 

12-13

---

<!-- page:481 -->
You can Include the loading of memory locations USRINT and USRINT+1 in your main program: I.e.. 

LD HUNTRP :GET STARTING ADDRESS OF SERVICE ROUTINE LD (USRINTl.HL :STORE IT AS USER ADDRESS 

These instructions come before the enabling of the Interrupts. 

In this example. the return address that the zao stores in the Stack is not useful. However. the main program still must initialize the Stack POinter so that there is a definite place to put that address. You may not need the LD SP instruction if the monitor In your microcomputer manages the Stack POinter. 

The main program enables onlY the interrupt from the startup Pia. The Pia could, of course, be In any mode. The interru pt is enabled by setting bit 7 of an Interrupt control word and writing that word to the Pia control port. The Pia interrupt is enabled before the overall Interrupt system IS enabled With the EI instruction. 

Remember that RESET and accepting an interrupt automatically disable the Interrupt system. This allows the real startup routine to configure all the PIOs and other Interrupt sources without being Interrupted. 

No action IS needed In the interrupt service routine, since the Interrupt IS automatically cleared as part of the Interrupt Acknowledge cycle Involving a particular Pia. 

The implementations of the instructions EI (Enable Interrupts) and 01 (Disable Interrupts) differ on the zao. 01 takes effect Immediately after its execution, while EI takes effect after the execution of the following Instruction. The reasoning behind thiS fact is discussed In Chapter 3 under the deSCription of the EI Instruction. 

###### A Keyboard Interrupt
**Purpose:** The computer waits for a keyboard interrupt and places the data from the keyboard into memory location 0040. 

**Sample Problem:** 

Keyboafd data 06 Result: (0040) 06 

**Flowchart:** 

<!-- Start of picture text -->
Initialize Stack POInter
Enable kevDoaro
Interrupt on rJlO
Enable ~PU interrupt
1401 data
<!-- End of picture text -->

**12-14**

---

<!-- page:482 -->
###### Source Program:
|Main Pro|gram:|||
|---|---|---|---|
|RESET|EQU|o||
||ORG|RESET||
||LD|SP,lOOH|:PUT STACK AT END OF MEMORY|
||LD|A.01001111B|:PUT PIO IN INPUT MODE|
||OUT|(PIOCRA).A||
||LD
OUT|A,10000111B
(PIOCRA).A|;ENABLE PIO INTERRUPTS|
||EI||;ENABLE CPU INTERRUPTS|
|HERE:
Interrupt|JR
 Service|HERE
Routine:|;DUMMY MAIN PROGRAM|
||ORG|INTRP||
||EX|AF.AF'|;SAVE ACCUMULATOR. FLAGS|
||IN|A.(PIODRA)|;GET KEYBOARD DATA|
||LD|(40H).A|;SAVE KEYBOARD DATA|
||EX|AF.AF|;RESTORE ACCUMULATOR. FLAGS|
||EI
RETI||:RE-ENABLE INTERRUPTS|

###### Interrupt Service Routine: 

###### Object Program:
|Memorv Address
(Hex)|Memorv Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|Main Program:|||||
|0000|31||LD|SP,100H|
|0001|00||||
|0002|01||||
|0003|3E||LD|A.01001111 B|
|0004|4F||||
|0005|D3||OUT|(PIOCRA).A|
|0006|PIOCRA||||
|0007|3E||LD|A,10000111B|
|0008|87||||
|0009|D3||OUT|(PIOCRA).A|
|OOOA|PIOCRA||||
|0008|FB||EI||
|OOOC|18|HERE:|JR|HERE|
|OOOD|FE||||
|Interruot Service Rout|ine:||||
|INTRP|08||EX|AF.AF'|
|INTRP+1|DB||IN|A.(PIODRA)|
|INTRP+2|PIODRA||||
|INTRP+3|32||LD|(40Hl.A|
|INTRP+4|40||||
|INTRP+5|00||||
|INTRP+6|08||EX|AF,AF'|
|INTRP+7|FB||EI||
|INTRP+8|ED||RETI||
|INTRP+9|4D||||

**12-15**

---

<!-- page:483 -->
The JR HERE is an endless loop (jump-ta-self) instruction that is used to represent the main program. After interrupts are enabled in a working system, the main program goes about its business until an Interrupt occurs and then resumes execution after the interrupt service routine is completed. 

|The RET instructio
control back to the
can simply Increm|n at the end of 
 JR instructiOn. 
ent the Program|the service routine transfers
Ifyou wanttoavoid this, you
 Counter In the Stack, e.g..|**CHANGING THE**
**RETURN**
**ADDRESS**|
|---|---|---|---|
|EX
INC|(SP).HL
HL|:GET RETURN ADDRESS
:INCREMENT RETURN ADDRESS|TWICE|
|INC|HL|||
|EX|(SPl.HL|:RESTORE ADJUSTED ADDRESS|TO STACK|

The RET instruction will now transfer control to the Instruction follOWing the JR. Note the use of EX (SP).HL: this instruction exchanges the contents of Register Pair HL with the contents of the memory locatiOns at the top of the Stack. By using It we can adjust the return address without affecting the contents of Register Pair HL. 

Since the zao does not automatically save its registers, you can use them to pass parameters and results between the main program and the interrupt service routine. So, yOU could leave the data in the Accumulator instead of in memory location 0040. This is, however, a dangerous practice that should be aVOided in all but the most triVial systems. In most applications, the processor is using its registers during normal program execution: having the Interrupt service routines randomly change the contents of those registers would surely cause havoc. In general. no Interrupt service routine should ever alter any register unless that register's contents have been saved prior to its alteration and will be restored at the completion of the routine. 

Note that you must explicitly re-enable the Interrupts anhe end of the service routine, since the processor disables the interrupt system when It accepts an interrupt. Servicing a PIO interrupt deactivates the interrupt Signal so that the same Interrupt is not serviced again. 

If interrupt service routines are never themselves interrupted (i.e.. **SAVING** there is only one level of interrupts). the instructions EX AFAF VALUES IN and EXX are a convenient way to save and restore the old contents **PRIMED** of the user registers. EXX exchanges the contents of BC, DE, and **REGISTERS** HL with the contents of their primed equlyalents. The two instructions together take only two bytes of memory and eight clock cycles. However, this method cannot be used if there are other interrupt levels (since there IS only a single set of primed registers) or if the primed registers are needed In either the main program or the Interrupt service routine. 

A more general approach to saving and restoring registers is to use the Stack. PUSH sayes the contents of a register pair and POP restores the contents. Howeyer, PUSH takes 11 clock cycles and POP 10, so this approach is slower. It also uses extra memorv locations In the Stack. The advantage of this method IS that it can be expanded indefinitely (as long as there is room in the Stack) since nested service routines will not destroy the data saved by the earlier routines. 

An alternative approach would be for the Interrupt routine to maintain control until it received an entire line of text (e.g.. a string of characters ending with a camage return). The main program would be: 

**FILLING A BUFFER VIA INTERRUPTS** 

**12-16**

---

<!-- page:484 -->
|Main Pro|gram:|||
|---|---|---|---|
|RESET|EQU|0||
||ORG|RESET||
||LD|SP,100H|;PUT STACK AT END OF MEMORY|
||LD|A.01001111 B|:PUT PIO IN INPUT MODE|
||OUT|(PIOCRA),A||
||LD|A.10000111 B|;ENABLE PIO INTERRUPTS|
||OUT|(PIOCRA),A||
||LD|HL.70H|;INITIALIZE BUFFER POINTER|
||LD|(40Hl.HL|;SAVE BUFFER POINTER|
||EI||;ENABLE CPU INTERRUPT|
|HERE:|JR|HERE|:DUMMY MAIN PROGRAM|
|Interrupt|Service|Routine:||
||ORG|INTRP||
||EX|AF,AF|;SAVE A. FLAGS|
||EXX||:SAVE OTHER REGISTERS|
||LD|HL.(40H)|:GET BUFFER POINTER|
||IN|A.(PIODRA)|;GETKEYBOARD DATA|
||LD|(HL).A|:SAVE DATA IN BUFFER|
||CP|CR|:IS DATA A CARRIAGE RETURN?|
||JR|Z,ENDL|:YES. END OF LINE|
||INC|HL|:NO. INCREMENT BUFFER POINTER|
||LD|(40Hl.HL||
||EXX||;RESTORE OTHER REGISTERS|
||EX|AF.AF|:RESTORE A. FLAGS|
||EI
RETI||;RE-ENABLE INTERRUPTS|
|ENDL:|JP|LPROC|;PROCESS LINE WITHOUT INTERRUPTS|

When the processor receives a carriage return. It leaves the Interrupt system disabled while It handles the line, 

An alternative approach would be to fill another buffer while handling the first one: this approach is called double buffering. 

The line processing routine IS begun at address LPROC with interrupts disabled. the old register contents in the primed registers. and the onglnal return address at the top of the Stack. 

In a real application. the CPU could perform other tasks between interrupts. It could. for Instance. edit. move. or transmit a line from one buffer while the Interrupt was filling another buffer. 

###### A Printer Interrupt
**Purpose:** The computer waits for a printer interrupt and sends the data from memory location 0040 to the printer. 

**Sample Problem:** 

(0040) 51H 

Result: Pnnter receives a 51 H (ASCII Qj when It is ready, 

**12-17**

---

<!-- page:485 -->
###### Flowchart:
**Initialize Stack Pointer Enable pnnter interrupt on PIO** Data =(40) Enabla CPU interrupt Send data to prjnter 

###### Source Program:
|Main Pr|ogram:|||
|---|---|---|---|
|RESET|EQU|a||
||GRG|RESET||
||LD|SP,100H|;PUT STACK AT END OF MEMORY|
||LD|A.00001111 B|:PUT PIO IN OUTPUT MODE|
||OUT|(PIOCRA),A||
||LD
OUT|A.10000111B
(PIOCRA),A|;ENABLE PIO INTERRUPTS|
||EI||;ENABLE CPU INTERRUPTS|
|HERE:|JR|HERE|;DUMMY MAIN PROGRAM|
|Interrup|t Service R
ORG|outine:
INTRP||
||EX|AF.AF
|;SAVE ACCUMULATOR, FLAGS|
||LD|A.(40H)|:GET DATA|
||OUT|(PIODRA),A|;SEND DATA TO PRINTER|
||EX|AF.AF|;RESTORE ACCUMULATOR. FLAGS|
||EI
RETI||:RE-ENABLE INTERRUPTS|

Interrupt Service Routine: 

**12-18**

---

<!-- page:486 -->
**Object Program:** 

|Memorv Address
(Hex)|Memorv Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|Main Program:|||||
|0000|31||LD|SP.l00H|
|0001|00||||
|0002|01||||
|0003|3E||LD|A.OOOOllllB|
|0004|OF||||
|0005|03||OUT|(PIOCRA).A|
|0006|PIOCRA||||
|0007|3E||LD|A.l0000111B|
|OOOS|S7||||
|0009|03||OUT|(PIOCRA).A|
|OOOA|PIOCRA||||
|OOOB|FS||EI||
|OOOC|lS|HERE:|JR|HERE|
|0000|FE||||
|Interrupt Service Ro|utine:||||
|INTRP|OS||EX|AF.AF|
|INTRP+l|3A||lD|A.(40H)|
|INTRP+2|40||||
|INTRP+3|00||||
|INTRP+4|03||OUT|(PIODRA).A|
|INTRP+5|PIODRA||||
|INTRP+6|OS||EX|AF.AF|
|INTRP+7|FB||EI||
|INTRP+S|ED||RETI||
|INTRP+9|40||||

Here. as with the keyboard. you could have the printer continue to interrupt until it transferred an entire line of text. The main program and the service routine would be: 

**EMPTYING A** BUFFER WITH **INTERRUPTS** 

Main Program: 

|RESET|EQU|o||
|---|---|---|---|
||ORG|RESET||
||LD|SP.l00H|:PUT STACK AT END OF MEMORY|
||LD|A.00001111 B|:PUT PIO IN OUTPUT MODE|
||OUT|(PIOCRA).A||
||lD|A.10000111 B|;ENABLE PIO INTERRUPTS|
||OUT|(PIOCRA),A||
||LD|HL,70H|:INITIALIZE BUFFER POINTER|
||LD|(40H).HL|SAVE SUFFER POINTER|
||EI||ENABLE CPU INTERRUPT|
|HERE:|JR|HERE|DUMMY MAIN PROGRAM|

**12-19**

---

<!-- page:487 -->
Interrupt Service Routine: 

ORG INTRP EX AF.AF ;SAVE A. FLAGS EXX ;SAVE OTHER REGlSTERS LD HL.(40 H) :GET BUFFER POINTER LD A.(HU :GET A BYTE OF DATA FROM BUFFER OUT (PIODRAl.A :SEND DATA TO PRINTER CP CR :IS DAtA A CARRIAGE RETURN? JR ENOL ;YES. END OF LINE INC HL :NO. INCREMENT BUFFER POINTER LD (40Hl.HL EXX :RESTORE OTHER REGISTERS EX AF.AF' :RESTORE A. FLAGS EI :RE-ENABLE INTERRUPTS RETI ENOL: JP LCOMP :HANDLE COMPLETED LINE 

Again. double buffering could be used to allow I/O and processing to occur at the same time without ever halting the CPU 

###### A Real-Time Clock Interrupt
- **Purpose:** The computer waits for an interrupt from a real-time clock. 

A real-time clock simply provides a regular series of pulses. The interval between the pulses can be used as a time reference. Real-time clock interrupts can be counted to give any multiple of the baSIC time Interval. A real-time clock can be produced by dividing down the CPU clock. by uSing a separate timer or a programmable timer like the CTC for ZBO-based microcomputers. or by using external sources such as the AC line frequency. 

Note the tradeoffs involved in determining the frequency of the real-time clock. A high frequency (say 10 kHz) allows the creation of a wide range of time intervals of high accuracy. On the other hand. the overhead Involved In counting real-time clock 

**FREQUENCY OF REAL-TIME CLOCK** 

Interrupts may be considerable. and the counts will quickly exceed the capacity of a single B-bit register or memory location. The choice of frequency depends on the precIsion and timing requirements of your application. The clock may. of course. consist partly of hardware: a counter may count high frequency pulses and Interrupt the processor only occasionally. A program will have to read the counter to measure time to high accuracy. 

One problem IS synchronizing operations with the real-time clock. Clearly. there will be some effect on the precision of the timing interval if the CPU starts the measurement randomly dUring a clock period. rather than exactly at the 

**SYNCHRONIZATION WITH REAL-TIME CLOCK** 

beginning. Some ways to synchronize operations are: 

- 1) Start the CPU and clock together. RESET or a startup interrupt can start the clock as well as the CPU. 

- 2) Allow the CPU to start and stop the clock under program control. 

- 3) Use a high-frequency clock so that an error of less than one clock period will be small. 

- 4) line up the clock (by waiting for an edge or interrupt) before starting the measurement. 

**12-20**

---

<!-- page:488 -->
A real-time clock interrupt should have very high priority, since **PRIORITY** the precIsion of the timing Intervals will be affected by any delay **OF REAL-TIME** In servicing the interrupt. The usual practice IS to make the real- **CLOCK** time clock the highest Priority Interrupt except for power failure. The clock interrupt service routine is generally kept extremely short so that it does not interfere with other CPU activities. 

###### a) Wait for Real-Time Clock
###### Source Program:
Main Program: 

RESET EQU o ORG RESET LD SP.100H :PUT STACK AT END OF MEMORY LD A.01001111B :PUT PIO IN INPUT MODE OUT (PIOCRAl.A LD A,10000111B :ENABLE PIO INTERRUPTS OUT (PIOCRAl.A EI :ENABLE CPU INTERRUPTS HERE: JR HERE :DUMMY MAIN PROGRAM 

Interrupt Service Routine: 

ORG INTRP HALT ;END CLOCK INTERRUPT 

###### Object Program:
|Memory Address
(Hex)|Memory Contents
(Hex)||Instru
(Mnem|ction
onic)|
|---|---|---|---|---|
|Main Program:|||||
|0000|31||LD|SP,100H|
|0001|00||||
|0002|01||||
|0003|3E||LD|A,01001111B|
|0004|4F||||
|0005|D3||OUT|(PIOCRAl.A|
|0006|PIOCRA||||
|0007|3E||LD|A.10000111B|
|0008|87||||
|0009|D3||OUT|(PIOCRAl.A|
|OOOA|PIOCRA||||
|OOOB|FB||EI||
|OOOC|18|HERE:|JR|HERE|
|OOOD|FE||||
|Interrupt Service Ro|utine:||||
|INTRP|76|||HALT|

The service routine does not have to do anything, since servicing the PIO Interrupt automatically clears It and there is no data to send or receive. 

The real-time clock interrupt always occurs on'a rising edge if a PIO STROBE signal is used for the clock input. 

12-21

---

<!-- page:489 -->
###### bl Wait for 10 Real-Time Clock Interrupts
###### Source Program:
|Main Pro|gram:|||
|---|---|---|---|
|RESET|EQU|o||
||ORG|RESET||
||LD|SP,100H|:PUT STACK AT END OF MEMORY|
||LD|A0100llllB|:PUT PIO IN INPUT MODE|
||OUT|(PIOCRAl.A||
||LD|A.l0000lllB|:ENABLE PIO INTERRUPTS|
||OUT|(PIOCRAl.A||
||LD|HL.40H|:CLOCK COUNTER= ZERO|
||LD|(HL).O||
||LD|Al0|:NUMBER OF COUNTS = 10|
||EI||:ENABLE CPU INTERRUPTS|
|WTTEN:|CP|(HL)|:HAVE TEN COUNTS ELAPSED?|
||JR|NZ.wTTEN|:NO. WAIT|
|Interrupt|HALT
 Service|Routine:|:YES. DONE|
||ORG|INTRP||
||EXX||:SAVE USER REGISTERS|
||EX|AF.AF'|:SAVE A FLAGS|
||LD
INC|HL.40H
(HL)|:INCREMENT CLOCK COUNTER|
||EX|AF.AF'|:RESTORE A. FLAGS|
||EXX||:RESTORE USER REGISTERS|
||EI
RETI||:RE-ENABLE INTERRUPTS|

**12-22**

---

<!-- page:490 -->
**Object Program:** 

|Memory Address
(Hex)|M!lmory Contents
(Hex)||Instruc
(Mnem|tion
onic)|
|---|---|---|---|---|
|Main Program:|||||
|0000|31||LD|SP.l00H|
|0001|00||||
|0002|01||||
|0003|3E||LD|A.Ol001111B|
|0004|4F||||
|0005|D3||OUT|(PIOCRAl.A|
|0006|PIOCRA||||
|0007|3E||LD|A,10000111B|
|OOOS|S7||||
|0009|D3||OUT|(PIOCRAl.A|
|OOOA|PIOCRA||||
|OOOB|21||LD|HLAOH|
|OOOC|40||||
|OOOD|00||||
|OOOE|36||LD|(HL).O|
|OOOF|00||||
|0010|3E||LD|A.l0|
|0011|OA||||
|0012|FB||EI||
|0013|BE|WTTEN:|CP|(HL)|
|0014|20||JR|NZ.WTTEN|
|0015|FD||||
|0016|76||HALT||
|Interrupt Service Rou|tine:||||
|INTRP|U9||EXX||
|INTRP+l|OS||EX|AF.AF'|
|INTRP+2|21||LD|HLAOH|
|INTRP+3|40||||
|INTRP+4|00||||
|INTRP+5|34||INC|(HL)|
|INTRP+6|OS||EX|AF.AF'|
|INTRP+7|D9||EXX||
|INTRP+S|FB||EI||
|INTRP+9|ED||RETI||
|INTRP+l0|4D||||

An alternative approach uses the Stack to save and restore register values. To save H. L. and the flags requires: 

PUSH HL :SAVE REGISTERS HAND L PUSH AF :SAVE ACCUMULATOR AND FLAGS 

To restore them requires the sequence: 

POP AF :RESTORE ACCUMULATOR AND FLAGS POP HL :RESTORE REGISTERS HAND L 

Note that. if the Stack IS used. registers must be restored In the opposite order from that In which they were saved. Clearly the order In which EXX and EX AF.AF' are executed does not matter. 

**12-23**

---

<!-- page:491 -->
This Interrupt service routine merely updates the counter In memorv location 0040. It IS transparent to the main program. 

**A more realistic real-time clock interrupt routine could maintain real time in several memory locations.** For example. the following routine uses addresses 0040 through 0043 as follows: 

**MAINTAINiNG REAL TIME** 

0040 - hundredths of seconds 0041 seconds 0042 minutes 0043 - hours 

We assume that the routine IS triggered by a 100 Hz clock. **Flowchart:** 

<!-- Start of picture text -->
Clear clock interrupt
Hundredths  =
Hundredths + 1
Hundredths = 0
Seconds =
Seconds + 1
Seconds = 0
Minutes
Minutes + 1
Minutes = 0
Hours
Hours + 1
End
<!-- End of picture text -->

**12-24**

---

<!-- page:492 -->
###### Source Program:
||ORG|INTRP||
|---|---|---|---|
||PUSH|AF|:SAVE REGISTERS|
||PUSH|HL||
||LD|HLAOH
|:UPDATE HUNDREDTHS OF SECONDS|
||INC|(HL)
||
||LD|A.100||
||CP|(HL)|;IS THERE A CARRY TO SECONDS?|
||JR|NZ.DONE|:NO. DONE|
||LD|(HL).O|;YES. HUNDREDTHS=0|
||INC|HL
|:UPDATE SECONDS|
||INC|(HL)||
||LD|A.50||
||CP|(HL)|:IS THERE A CARRY TO MINUTES?|
||JR|NZ.DONE|:NO. DONE|
||LD|(HL).O|;YES. SECONDS=0|
||INC|HL
|:UPDATE MINUTES|
||INC|(HL)||
||CP|(HL)|:IS THERE A CARRY TO HOURS?|
||JR|NZ,DONE|:NO. DONE|
||LD|(HL).O|:YES, MINUTES=0|
||INC
|HL
|:UPDATE HOURS|
||INC|(HL)||
||LD|A.24|:DAY COMPLETED?|
||JR|NZ,DONE|:NO. DONE|
||LD|(HL).O|:YES, HOURS=0|
|DONE:|POP|HL|:RESTORE REGISTERS|
||POP|AF||
|Now a w|EI
RETI
alt of 300|ms could be p|:RE-ENABLE INTERRUPTS
roduced in the main program with the routine:|
||LD
LD|HLAOH
A.(HL)|:GET PRESENT TIME (HUNDREDTHS OF SECS)|
||ADD|A.30|:DESIRED TIME IS 30 COUNTS LATER|
||CP|100
|;MOD 100|
||JR|c,Wno||
||SUB|100||
|WT30:|CP|(HL)|:DESIRED TIME REACHED?|
||JR|NZ,WT30|;NO, WAIT|

Be careful In thiS program of the difference between INC HL and INC (HL). INC HL adds 1 to the 15-blt contents of Register Pair HL. while INC (HU adds 1 to the B-bit contents of the memory location addressed by HL. 

Of course, the program could perform other tasks and check the elapsed time only occasionally. How would you produce a delay of seven seconds? Of three minutes? 

Sometimes you may want to keep time either as BCD digits or as ASCII characters. How would you revise the last program to handle these alternatives? 

You can disable the clock Interrupt (or any other interrupt) when it IS no longer needed In any of the following ways. 

**DISABLING INTERRUPTS** 

- 1) By executing a 01 instruction in the main program. This disables the entire interrupt system. 

- 2) By clearing bit 7 of the interrupt control word dUring the service routine or dUring the main program. This disables only the interrupt from one port of one PIO. 

**12-25**

---

<!-- page:493 -->
3) By not re-enabling the interrupt during' the service routine. 

Remember that the CPU automatically disables interrupts upon accepting one. Thus. the interrupt system is disabled unless the service routine explicitly re-enables it. Note. however. that you must be very careful about not re-enabling the interrupts. since the main program would be completely unaware that interrupts were no longer allowed. In general. all Interrupt service routines should 're-enable the interrupts before returning; any other policy means that the service routines are not transparent to the main program. 

###### A Teletypewriter Interrupt
**Purpose:** The computer walts for data to be received from a teletypewriter and stores the data in memory location 0040. 

**al Using an SIO** 

(7-bit characters with odd parity and 2 stop bits). 

**SIO INTERRUPT ROUTINE** 

**Source Program:** 

Main Program: 

|RESET|EQU|0||
|---|---|---|---|
||LD|AA|:ACCESS WRITE REGISTER 4|
||OUT|(SIOCRA).A||
||LD|A01000001B|;X16 CLOCK MODE. PARITY|
||OUT|{SIOCRA).A||
||LD|A.3||
||OUT|{SIOCRA).A||
||LD|A.01000001B|;7 BIT CHARACTERS. ENABLE RECEIVER|
||OUT|{SIOCRA).A||
||LD|A1|;ACCESS WRITE REGISTER 1|
||OUT|(SIOCRA).A||
||LD|A.00011000B|;ENABLE RECEIVER INTERRUPT ON ALL CHARS|
||OUT|(SIOCRA).A||
||EI||;ENABLE CPU INTERRUPTS|
|HERE:|JR|HERE|;DUMMY MAIN PROGRAM|
|Interrupt|Service R
ORG|outine:
INTRP||
||PUSH|AF|;SAVE ACCUMULATOR. FLAGS|
||IN|A.(SIODRA)|;READ CHARACTER FROM SIO|
||LD|(40H).A|;SAVE CHARACTER IN MEMORY|
||POP|AF|;RESTORE ACCUMULATOR. FLAGS|
||EI
RETI||;RE-ENABLE INTERRUPTS|

Interrupt Service Routine: 

**12-26**

---

<!-- page:494 -->
**Object Program:** 

|Memory Address
|Memory Contents
|Instruc|tion|
|---|---|---|---|
|(Hex)|(Hex)|(Mnem|onic)|
|Main Program:||||
|0000|3E|LD|AA|
|0001|04|||
|0002|D3|OUT|(SIOCRA).A|
|0003|SIOCRA|||
|0004|3E|LD|A01000001B|
|0005|41|||
|0006|D3|OUT|(SIOCRA).A|
|0007|SIOCRA|||
|0008|3E|LD|A.3|
|0009|03|||
|OOOA|D3|OUT|(SIOCRAl.A|
|OOOB|SIOCRA|||
|OOOC|3E|LD|AOl000001 B|
|OOOD|41|||
|OOOE|D3|OUT|(SIOCRA),A|
|OOOF|SIOCRA|||
|0010|3E|LD|A.l|
|0011|01|||
|0012|D3|OUT|(SIOCRAl.A|
|0013|SIOCRA|||
|0014|3E|LD|A.00011000B|
|0015|18|||
|0016|D3|OUT|(SIOCRA).A|
|0017|SIOCRA|||
|0018|FB|EI||
|0019|18
HERE:|JR|HERE|
|001A|FE|||
|Interrupt Service Rou|tine:|||
|INTRP|F5|PUSH|AF|
|INTRP+l|DB|IN|A.(SIODRA)|
|INTRP+2|SIODRA|||
|INTRP+3|32|LD|(40Hl.A|
|INTRP+4|40|||
|INTRP+5|00|||
|INTRP+6|Fl|POP|AF|
|INTRP+7|FB|EI||
|INTRP+8|ED|RETI||
|INTRP+9|4D|||

This service routine assumes that only the receive interrupt from one channel of the SIO has been enabled. Otherwise. either further vectoring will be reqUired by changing control bits 02. 03. and 04 of Write Register 0 (see the discussion of SIO interrupts earlier in this chapter) or the routine will have to examine the status bits in Read Register O. The key status bits are: 

- Bit 0 - Receive Character Available -1 when at least one character is available in the receive buffers. 

- Bit 1 - Interrupt pending (Channel A only) -1 if any interrupt IS pending in the entire SIO. 

**12-27**

---

<!-- page:495 -->
Bit 2 - Transmit Buffer Empty -1 if the Transmit buffer IS empty. 

Obviously. It would be far shorter and simpler to configure the SIO by using a table (in ROM) and the repeated Block I/O Instruction, i.e.. 

LD B.6 :NUMBER OF BYTES IN CONFIGURATION LD C,SIOCRA ;SIO CONTROL PORT LD HL.SIOTBL :START OF SIO CONFIGURATION TABLE OTIR ;CONFIGURE SIO 

This method requires 9 bytes of memory for the program and 6 bytes for the table, as compared to the 23 bytes used In the example to configure the SIO. The program establishes the SIO registers as follows: WRITE REGISTER 4 

Bit 7 = 0, bit 6 = 1 for X16 clock mode Bit 1 = 0 to select odd panty Bit 0 = 1 to enable panty generation WRITE REGISTER 3 

Bit 7 = 0, bit 6 = 1 to select 7-bit characters Bit 0 = 1 to enable the receiver 

WRITE REGISTER 1 

Bit 4 = 1, bit 3 = 1 to produce an Interrupt on all received characters With parity errors not affecting the vector. 

The CPU clears the Received Character Available bit by reading a character from the SIO Data register. The Interrupt Pending bit IS cleared automatically when the Interrupt is serviced. 

**bl Using a PIO** 

(Received data tied to data bit 7 of PIO Port A), 

**Source Program:** 

Main Program: 

LD A,11001111B ;MAKE PORT A CONTROL OUT (PIOCRA),A LD A,10000000B :MAKE BIT 7 INPUT, OTHERS OUTPUTS OUT (PIOCRAl.A LD A,10010111B :ENABLE INTERRUPT ON START BIT (0) OUT (PIOCRA).A LD A,01111111B :MASK OUT ALL OTHER BITS OUT (PIOCRAl.A EI :ENA8LE CPU INTERRUPTS HERE: JR HERE :DUMMY MAIN PROGRAM Interrupt Service Routine: ORG INTRP PUSH AF :SAVE ACCUMULATOR, FLAGS LD A,000001118 :DISABLE START 81T INTERRUPT OUT (PIOCRAl.A CALL TTYRCV :FETCH DATA FROM TTY LD A,100001118 :ENABLE START BIT INTERRUPT OUT (PIOCRAl.A POP AF :RESTORE ACCUMULATOR, FLAGS EI :RE-ENABLE INTERRUPTS RETI 

**12-28**

---

<!-- page:496 -->
**Object Program:** 

|Memory Address|Memory Contents
||Instruc|tion|
|---|---|---|---|---|
|(Hex)|(Hex)||(Mnem|onic)|
|Main Program:|||||
|0000|3E||LO|A,11 001111 B|
|0001|CF||||
|0002|03||OUT|(PIOCRAl.A|
|0003|PIOCRA||||
|0004|3E||LO|A,1OOOOOOOB|
|0005|80||||
|0006|03||OUT|(PIOCRAl.A|
|0007|PIOCRA||||
|0008|3E||LO|A,10010111B|
|0009|97||||
|OOOA|03||OUT|(PIOCRA).A|
|OOOB|PIOCRA||||
|OOOC|3E||LO|A.Olll1111B|
|0000|7F||||
|OOOE|03||OUT|(PIOCRAl.A|
|OOOF|PIOCRA||||
|0010|FB||EI||
|0011|18|HERE:|JR|HERE|
|0012|FE||||
|l'lterrupt Service Ro|utine:||||
|INTRP|F5||PUSH|AF|
|INTRP+l|3E||LO|A.OOOOOlll B|
|INTRP+2|07||||
|INTRP+3|03||OUT|(PIOCRA).A|
|INTRP+4|PIOCRA||||
|INTRP+5|CO||CALL|TIVRCV|
|INTRP+6|TIVRCV||||
|INTRP+7|||||
|INTRP+8|3E||LO|A.l0000lllB|
|INTRP+9|87||||
|INTRP+l0|03||OUT|{PIOCRA).A|
|INTRP+ll|PIOCRA||||
|INTRP+12|Fl||POP|AF|
|INTRP+13|FB||EI||
|INTRP+14|EO||RETI||
|INTRP+15|40||||

These programs assume that the monitor initializes the Stack Pointer. Otherwise. it will have to be loaded In the main program. 

Subroutine TTVRCV is the TTV receive routine shown In the prevIous chapter. 

The edge used to cause the Interrupt IS very Important here. An Interrupt must occur when the data line changes from the normal MARK or '1' state to the SPACE or '0' state. since this transition identifies the start of the transmission. 

The service routine must disable the PIO Interrupt. since otherwise each '1' -to-'O' transition In the character will cause an interrupt. Of course. you must re-enable the PIO interrupt after the entire character has been read. 

**12-29**

---

<!-- page:497 -->
Note the use of the PIO In the control mode: 

- 1) The PIO is placed in the control mode by establishing Mode 3. 

- 2) The next control word defines which data lines are to be inputs ('1') and which are to be outputs ('0'). 

- 3) The interrupt control word has. besides the usual enable In bit 7, 

   - bit 6 = 0 to perform a logical OR of the monitored data lines for an interrupt (not used in this case. since onlY one line is monitored) 

   - bit 5 = 0 to define the actlye polarity of the data lines as low (for the start bit in thiS case) 

bit 4 = 1 to indicate that a mask word follows. 

- 4) The next control word contains the Interrupt masks. Only those port lines with a mask bit of zero will be monitored for generating an Interrupt. 

The net result is for an interrupt to be generated if bit 7 is zero or changes from one to zero. Note that further interrupts occur only when a change occurs In the status of the logical equation. Here again. the PIO could be configured by using a table and the repeated block output Instruction. 

###### MORE GENERAL SERVICE ROUTINES
More general service routines that are part of a complete interrupt-driven system must handle the follOWing tasks: 

- 1) Saving all registers that are used In the Interrupt serVice routine In the Stack so that the Interrupted program can be correctly resu med. 

**TASKS FOR GENERAL SERVICE ROUTINES** 

Remember that the Z80 Push instruction transfers a register pair (or an index register) to the Stack. PUSH AF (F is the Flag register) transfers the Accumulator and flags to the Stack. 

A routine to save all the registers In the Stack would be: 

PUSH AF :SAVE ACCUMULATOR. FLAGS PUSH BC :SAVE REGISTERS B.C PUSH DE ;SAVE REGISTERS D.E PUSH HL :SAVE REGISTERS H.L PUSH IX :SAVE INDEX REGISTER IX PUSH IY ;SAVE INDEX REGISTER IY EX AF.AF' EXX PUSH AF ;SAVE PRIMED ACCUMULATOR. FLAGS PUSH BC ;SAVE PRIMED REGISTERS B.C PUSH DE ;SAVE PRIMED REGISTERS D.E PUSH HL ;SAVE PRIMED REGISTERS H.L 

Of course. only those registers that are used by the Interrupt service routine must be saved. 

- 2) RestOring all registers from the Stack after completing the Interrupt service routine. Remember that registers must be restored In the opposite order from that In which they were saved. 

- 3) Enabling and disabling interrupts appropriately. Remember that the CPU automatically disables ItS Interrupts upon accepting one. 

The service routines should be transparent as far as the Interrupted program IS concerned (j.e.. they should have no incidental effects). 

**12-30**

---

<!-- page:498 -->
Any standard subroutines that are used by an Interrupt service routine must be reentrant. If some subroutines cannot be made reentrant. the interrupt service routine must have separate versions to use.<sup>5</sup> 

###### PROBLEMS
###### 1) A Test Interrupt
- **Purpose:** The computer walts for a Pia interrupt to occur. then executes the endless loop instruction: 

HERE: JR HERE 

until the next Interrupt occurs. 

###### 2) A Keyboard Interrupt
**Purpose:** The computer waits for a 4-digit entry from a keyboard and places the digits Into memory locations 0040 through 0043 (first one received in 0040). Each digit entry causes an Interrupt. The fourth entry should also result in the disabling of the keyboard interrupt. 

###### Sample Problem:
Keyboard data = 04. 06, 01. 07 Result: (0040) 04 (0041) 06 (0042) 01 (0043) 07 

###### 3) A Printer Interrupt
**Purpose:** The computer sends four characters from memory locations 0040 to 0043 (starting with 0040) to the printer. Each character is requested by an interrupt. The fourth transfer also disables the printer interrupt. 

###### 4) A Real-Time Clock Interrupt
**Purpose:** The computer clears memory location 0040 initially and then complements memory location 0040 each time the real-time clock Interrupt occurs. 

How would you change the program so that it complements memory location 0040 after every ten Interrupts? How would you change the program so that it leaves memory location 0040 at zero for ten clock penods. FF16 for five clock periods, and so on continuously? You may want to use a display rather than memory location 0040 so that it will be easier to see. 

###### 5) A Teletypewriter Interrupt
**Purpose:** The computer receives TTY data from an interrupting SIO and stores the characters In a buffer starting in memory location 0040. The process continues until the computer receives a carriage return (OD16). 

Assume that the characters are 7-blt ASCII With odd panty. How would you change your program to use a Pia? Assume that subroutine TTYRCV is available. as In the example. Include the carriage return as the final character in the buffer. 

**12-31**

---

<!-- page:499 -->
###### REfERENCES
1. You may want to review the discussion of Interrupts In Volume 1 of An Introduction to Microcomputers. 

2. For a discussion of designing with interrupts, see R. L. Baldridge, "Interrupts Add Power. Complexity to Microcomputer System Design," EDN, August 5, 1977, pp. 67-73. - 

3. See Volume 2 of An Introduction to Microcomputers. 

4. See An Introduction to Microcomputers, Volume 2 and 8080A/8085 Assembly Language Programming. 

5. For further discussion and some real-life examples of designing Z80-based systems with Interrupts, see pp. 5-24 through 5-37 of Z80 Programming for Logic Design and the following: 

Baldridge, R. L..""lnterrupts Add Power, Complexity to Microcomputer System Design," EDN. August 5, 1977. pp. 67-73. 

Pond, R. M.. "Let Microprocessors Communicate:' Electronic Design, Noyember 8. 1977, pp. 88-90. **--** 

Shima. M.. and R. Blacksher. "Improved Microprocessor Interrupt Capability:' Electronic Design, April 26. 1978. pp. 96-100. 

Weller. W. J.. Practical Microcomputer Programming: the Z80. Northern Technology Books, Evanston. III.. 1978. 

Winston. A. W., and T. B. Smith, "Use of the Z-80 in Data Collection and Control:' IECI '78 Proceedings - Industrial Applications of Microprocessors, March 20-22, 1978, pp. 208-214. 

The Proceedings of the IEEE's Industrial Electronics and Control Instrumentation Group's Annual Meeting on "Industrial Applications of Microprocessors" contains many Interesting articles. Volumes (starting with 1975) are available from IEEE Service Center. CP Department. 445 Hoes Lane. Piscataway, NJ 08854. 

**12-32**

---

<!-- page:500 -->
###### Chapter 13 PROBLEM DEFINITION AND PROGRAM DESIGN
###### THE TASKS OF SOFTWARE DEVELOPMENT
In the previous chapters. we have concentrated on the writing of short programs in assembly language. While this is an Important tOpiC. it IS only a small part of software development. Although writing assembly language programs IS a major task for the beginner. it soon becomes Simple. By now. you should be familiar with standard methods for programming In assembly language on the _l80_ microprocessor. **The next four chapters will describe how to formulate tasks as programs and how to combine short programs to form a working system.** 

**Software development consists of many stages.** Figure 13-1 is a flowchart of the software development process. **Its stages are:** 

**STAGES OF SOFTWARE DEVELOPMENT** 

- Problem definition 

- Program design 

- Coding 

- Debugging 

- Testing 

- Documentation 

- Maintenance and redeSign 

Each of these stages IS Important in the construction of a working system. Note that coding. the writing of programs in a form that the computer understands. is only one of seven stages. 

In fact. **coding is usually the easiest stage to define and perform.** The rules for writing computer programs are easy to learn. They vary somewhat from computer to computer. but the basIc techniques remain the same. Few software prOjects run into trou- 

**RELATIVE IMPORTANCE OF CODING** 

ble because of coding: indeed. coding IS not the most time-consuming part of software development. Experts estimate that a programmer can write one to ten fully debugged and documented statements per day. Clearly. the mere coding of one to ten statements is hardly a full day's effort. On most software prolects. coding occupies less than 25% of the programmer's time. 

**Measuring progress in the other stages is difficult.** You can say that half of the program has been written. but you can hardly say that half of the errors have been removed or half of the problem has been defined. Timetables for such stages as program design. 

debugging. and testing are difficult to produce. Many days or weeks of effort may result in no clear progress. Furthermore. an Incomplete job In one stage may result In tremendous problems later. For example. poor problem definition or program design can make debugging and testing very difficult. Time saved in one stage may be spent many times over In later stages. 

13-1

---

<!-- page:501 -->
<!-- Start of picture text -->
Problem definition
Program design
Debugging
Testing
No
No
Documentation
Maintenence  end
nedesign
<!-- End of picture text -->

Figure 13-1. Flowchart of Software Develooment 

**13-2**

---

<!-- page:502 -->
###### DEFINITION OF THE STAGES
###### Problem definition Is the formuletlon of the task in terms of
**the requirements that it places on the computer.** For example. what is necessary to make a computer control a tool. run a series of electrical tests. or handle communications between a central controller and a remote instrument? Problem definition requires that you determine the forms and rates of Inputs and outputs. the amount and speed of processing that IS needed. and the types of possible errors and their handling. Problem definition takes a vague idea of building a computer-controlled system and defines the tasks and requirements for the computer. 

**Program design is the outline of the computer program which** 

**will perform the tasks that have been defined.** In the design stage. the tasks are described in a way that can easily be converted into a program. **Among the useful techniques in this stage are flowcharting. structured programming. modular programming. and top-down design.** 

**Coding is the writing of the program in a form that the comIr"'C-O-D-I-N-G""1 puter can either directly understand or translate.** The form may be machine language. assembly language. or a high-level language. **Debugging.** also called program verification. **is making the proI** DEBUGGINGI **gram do what the design specified that it would do.** In this stage. you use such tools as breakpoints. traces. simulators. logic analyzers. and in-circuit emulators. The end of the debugging stage is hard to define. since you never know when you have found the last error. **Testing.** also referred to as program validation. **is ensuring that ITESTINGI the program performs the overall system tasks correctly.** The 

designer uses simulators. exercisers. and various statistical techniques to get some measure of the program's performance. **Documentation is the description of the program in the** IDOCUMENTATIONI **proper form for users and maintenance personnel.** Documentation also allows the designer to develop a program library so that subsequent tasks will be far simpler. Flowcharts. comments. memory maps. and library forms are some of the tools used in documentation. 

<!-- Start of picture text -->
Maintenance and redesign are the servicing. improvement. MAINTENANCE
and extension of the program. Clearly. the designer must be AND
ready to handle field problems in computer-based equipment. REDESIGN
<!-- End of picture text -->

**and extension of the program.** Clearly. the designer must be ready to handle field problems in computer-based equipment. Special diagnostic modes or programs and other maintenance 

tools may be reqUired. Upgrading or extension of the program may be necessary to meet new requirements or handle new tasks. 

**The rest of this chapter will consider only the problem definition and program design stages.** Chapter 14 will discuss debugging and testing. and Chapter 15 will discuss documentation. extension. and redesign. We will bring all the stages together In some simple systems examples In Chapter 16. 

###### PROBLEM DEFINITION
Typical microprocessor tasks require a lot of definition. For example. what must a program do to control a scale. a cash register. or a signal generator? Clearly. we have a long way to go Just to define the tasks involved. 

13-3

---

<!-- page:503 -->
###### DEFINING THE INPUTS
How do we start the definition? The obvious place to begin is with the inputs. **We should begin by listing all the inputs that the computer may receive in this application.** 

Examples of inputs are: 

- Data blocks from transmission lines 

- Status words from peripherals 

- Data from _AID_ converters 

**Then. we may ask the following questions about each input:** 

- 1) What is ItS form; I.e., what signals will the computer actually receive? 

- 2) When is the Input available and how does the processor know It is available? Does the processor have to request the Input with a strobe signal? Does the input proVide Its own clock? 

- 3) How long is It available? 

- 4) How often does it change. and how does the processor know that it has changed? 

- 5) Does the Input consist of a sequence or block of data? Is the order Important? 

- 6) What should be done if the data contains errors? These mav include transmission errors. incorrect data. sequencing errors. extra data. etc. 

- 7) Is the input related to other Inputs or outputs? 

###### DEFINING THE OUTPUTS
The next step to define IS the output. **We must list all the outputs that the computer must produce.** Examples of outputs Include: 

- Data blocks to transmission lines 

- Control words to peripherals 

- Data to 01 A converters 

**Then. we may ask the following questions about each output:** . 

- 1) What IS ItS form; I.e.. what signals must the computer produce? 

- 2) When must it be available. and how does the peripheral know It IS available? 

- 3) How long must it be available? 

- 4) How often must It change. and how does the peripheral know that it has changed? 

- 5) Is there a sequence of outputs? Is the order Important? 

- 6) What should be done to avoid transmission errors or to sense and recover from peripheral failures? 

- 7) How IS the output related to other inputs and outputs? 

13-4

---

<!-- page:504 -->
###### PROCESSING SECTION
Between the reading of input data and the sending of output results IS the processing section. Here **we must determine exactly how the computer must process the input data. The questions are:** 

- 1) What IS the basIc procedure (algorithm) for transforming Input data Into output results? 

- 2) What time constraints exist? These may Include data rates. delay times. the time constants of input and output devices. etc. 

- 3) What memory constraints eXist? Do we have limits on the amount of program memory or data memory. or on the size of buffers? 

- 4) What standard programs or tables must be used? What are their requirements? 

- 5) What special cases exist and how should the program handle them? 

- 6) How accurate must the results be? 

7) How should the program handle processing errors or special conditions such as overflow. underflow. or loss of significance? 

###### ERROR HANDLING
**An important factqr in many applications is the handling of errors.** Clearly. the deSigner must make provisions for recovering from common errors and for diagnosing malfunctions. **Among the questions that the designer must ask at the definition stage are:** 

- 1) What errors could occur? 

- 1) What errors could occur? **ERROR** 2) Which errors are most likely? If a person operates the **CONSIDERATIONS** system. human error IS the most common. Following human errors. communications or transmiSSion errors are more common than mechanicaL electricaL mathematical. or processor errors. 

- 3) Which errors will not be Immediatelv obVIOUS to the system? A special problem IS the occurrence of errors that the system or operator may not recognize as Incorrect. 

- 4) How can the system recover from errors with a minimum loss of time and data and yet be aware that an error has occurred? 

- 5) Which errors or malfunctions cause the same system behavior? How can these errors or malfunctions be distinguished for diagnostic purposes? 

- 6) Which errors involve special system procedures? For example. do panty errors reqUire retransmission of data? 

Another question is: How can the field techniCian systematically find the source of malfunctions Without being an expert? Built-In test programs. special diagnostics. or signature analYSIS can help.1 

**13-5**

---

<!-- page:505 -->
###### HUMAN FACTORS
Many microprocessor-based systems Involve human interaction. **Human factors must be considered throughout the development process for** such **systems. Among the questions that the designer must ask are:** 

**OPERATOR INTERACTION** 

- 1) What input procedures are most natural for the human operator? 

- 2) Can the operator easily determine how to begin. continue and end the input operations? 

- 3) How IS the operator Informed of procedural errors and equipment malfunctions? 

- 4) What errors is the operator most likely to make? 

- 5) How does the operator know that data has been entered correctly? 

- 6) Are displays In a form that the operator can easily read and understand? 7) Is the response of the system adequate for the operator? 

- 8) Is the system easy for the operator to use? 

- 9) Are there guiding features for an inexperienced operator? 

- 10) Are there shortcuts and reasonable options for the experienced operator? 

- 11) Can the operator always determine or reset the state of the system after interruptions or distractions? 

Building a system for people to use is difficult. The microprocessor can make the system more powerful. more flexible. and more responsive. However. the designer still must add the human touches that can greatly increase the usefulness and attractiveness of the system and the productivity of the human operator.<sup>2</sup> 

###### EXAMPLES
###### Response to a Switch
**Figure 13-2 shows a simple system in which the input is from a single SPST switch and the output is to a single LED display. In response to a switch closure. the processor turns the display on for one second.** ThiS system should be easy to define. 

**Let us first examine the input** and answer each of the questions previously presented: 

<!-- Start of picture text -->
DEFINING
SWITCH AND
LIGHT
SYSTEM
SWITCH AND
LIGHT INPUT
<!-- End of picture text -->

- 1) The Input IS a single bit. which may be either '0' (switch closed) or '1' (switch open). 

- 2) The input IS always available and need not be requested. 

- 3) The input IS available for at least several milliseconds after the closure. 

- 4) The input will seldom change more than once every few seconds. The processor has to handle only the bounce In the SWitch. The processor must monitor the SWitch to determine when it is closed. 

- 5) There is no sequence of Inputs. 

- 6) The obVIOUS Input errors are switch failure. failure In the input CirCUitry, and the operator attempting to close the SWitch again before a sufficient amount of time has elapsed. We will discuss the handling of these errors later. 

- 7) The Input does not depend on any other Inputs or outputs. 

**13-6**

---

<!-- page:506 -->
<!-- Start of picture text -->
+5V
Input
Port
+5V=--=!-
cpu
Output
Port
<!-- End of picture text -->

**The switch IOput IS a .r jf the sWitch is open, .O' if the sWItch is closed. The CPU applies the output to the cathode of the LED: a '0' lights the display.** 

Figure 13-2. The Switch and light System 

**The next requirement in defining the system is to examine the output.** The answers to our questions are: 

- 1) The output IS a single bit which is '0' to turn the display on, '1' to turn it off. 

**SWITCH AND LIGHT OUTPUTS** 

- 2) There are no time constraints on the output. The peripheral does not need to be informed of the availability of data. 

- 3) If the displav is an LED, the data need be available for only a few milliseconds at a pulse rate of about 100 times per second. The observer will see a continuously lit display. 

- 4) The data must change (go off) after one second. 

- 5) There is no sequence of outputs. 

- 6) The possible output errors are display failure and failure In the output circuitry. 

- 7) The output depends only on the switch input and time. 

**The processing section is extremely simple. As soon as the switch input becomes a logic '0', the CPU turns the light on (a logic '0') for one second.** No time or memory constraints exist. 

**Let us now look at the possible errors and malfunctions.** These are: 

- Another sWitch closure before one second has elapsed 

**SWITCH AND LIGHT ERROR HANDLING** 

- SWitch failure 

- Display failure 

- Computer failure 

Surely the first error IS the most likely. The simplest solution is for the processor to Ignore switch closures until one second has elapsed. This bnef unresponsive penod will hardly be noticeable to the human operator. Furthermore, ignoring the switch dunng this period means that no debouncing cirCUitry or software IS necessary, since the system will not react to the bounce anyway. 

**13-7**

---

<!-- page:507 -->
Clearly. the last three failures can produce unpredictable results. The display may stay on. stay off. or change state randomly. Some possible ways to Isolate the failures would be: 

- Lamp-test hardware to check the display; i.e.. a button that turns the light on independently of the processor 

- A direct connection to the sWitch to check ItS operation 

- A diagnostic program that exercises the input and output circuits 

If both the display and sWitch are working. the computer is at fault. A field technician with proper equipment can determine the cause of the failure. 

**A Switch-Based Memory loader** 

**Figure 13-3 shows a system that allows the user to enter DEFINING A data into any memory location in a microcomputer. One inSWITCH-BASED put** port. DPORT, **reads data from eight toggle switches. MEMORY LOADER The other input port. CPORT, is used to read control infor-** 

**mation. There are three momentary switches: High Address, Low Address and Data. The output is the value of the last completed entry from the data switches; eight LEDs are used for the display.** 

The system will also. of course, require various resistors. buffers. and drivers. 

**We shall first examine the inputs.** The characteristics of the sWitches are the same as in the previous example; however. here there IS a distinct sequence of inputs, as follows: 

- 1) The operator must set the data sWitches according to the eight most significant bits of an address, then 

- 2) press the High Address button. The high address bits will &ppear on the lights, and the program will interpret the data as the high byte of the address. 

- 3) Then the operator must set the data switches with the value of the least significant byte of the address and 

- 4) press the Low Address button. The low address bits will appear on the lights, and the program will consider the data to be the low byte of the address. 

- 5) Finally, the operator must set the desired data into the data sWitches and 

- 6) press the Data button. The display will now show the data. and the program stores the data in memory at the previously entered address. 

The operator may repeat the process to enter an entire program. Clearly, even in this simplified situation, we will have many possible sequences to consider. How do we cope with erroneous sequences and make the system easy to use? 

**Output is no problem. After each input, the program sends to the displays the complement (since the displays are active-Iowl of the input bits.** The output data remainS the same until the next input operation. 

**The processing section remains quite simple.** There are no time or memory constraints. The program can debounce the switches by waiting for a few milliseconds. and must provide complemented data to the displays. 

**13-8**

---

<!-- page:508 -->
<!-- Start of picture text -->
Input
Port
DPORT
Data
Bus
High Address
Input Low Address
CPU Port
CPORT
Data
+5V
Output
Port
<!-- End of picture text -->

Figure 13-3. The Switch-Based Memory Loader 

**13-9**

---

<!-- page:509 -->
**The most likely errors are operator mistakes.** These include: 

- Incorrect entries 

- Incorrect order 

**MEMORY LOADER ERROR HANDLING** 

- Incomplete entries; for example. forgetting the data 

The system must be able to handle these problems in a reasonable wav. since they are certain to occur In actual operation. 

**The designer must also consider the effects of equipment failure.** Just as before. the possible difficulties are: 

- Switch failure 

- Display failure 

- Computer failure 

In this svstem. however. we must pav more attention to how these failures affect the system. Acomputer failure will presumably cause very unusual behavior by the system. and will be easy to detect. A display failure may not be immediately noticeable; here a Lamp Test feature will allow the operator to check the operation. Note that we would like to test each LED separately. in order to diagnose the case in which output lines are shorted togethe~ In addition. the operator may not immediately detect switch failure; however. the operator should soon notice it and establish which switch is faulty by a process of elimination. 

Let us look at some of the possible operator errors. Typical errors will be: 

- Erroneous data 

- Wrong order of entries or sWitches 

- Trying to go on to the next entry Without completing the current one 

<!-- Start of picture text -->
OPERATOR
ERROR
CORRECTION
IN MEMORY
LOADER
<!-- End of picture text -->

The operator will presumably notice erroneous data as soon as it appears on the displays. What IS a viable recovery procedure for the operator? Some of the options are: 

- 1) The operator must complete the entry procedure; I.e.. enter Low Address and Data if the error occurs In the High Address. Clearly. this procedure is wasteful and would only serve to annoy the operator. 

- 2) The operator mav restart the entry process by returning to the high address entry steps. ThiS solution IS useful if the error was in the High Address. but forces the operator to re-enter earlier data if the error was in the Low Address or Data stage. 

- 3) The operator may enter any part of the sequence at any time simply by setting the Data switches With the desired data and pressing the corresponding button. ThiS procedure allows the operator to make corrections at any point in the sequence. 

ThiS type of procedure should always be preferred over one that does not allow Immediate error correction. has a variety of concluding steps. or enters data Into the svstem without allowing the operator a final check. Any added complication in hardware or software will be justified in increased operator efficiency. You should always prefer to let the microcomputer do the tedious work and recognize arbitrary sequences; It never gets tired and never forgets what was in the operating manual. 

A further helpful feature would be status lights that would define the meaning of the displav. Three status lights. marked "High Address", "Low Address", and "Data". wou Id let the operator know what had been entered without haVing to remember which button was pressed. The processor would have to monitor the sequence. but the _added_ complication in software would simplify the operator's task. Clearly. three separate sets of displays pius the ability to examine a memory location would be even more helpful to the operator. 

**13-10**

---

<!-- page:510 -->
<!-- Start of picture text -->
,--- Kevboard - Kevboard Strobe
~ Input Port A- I Kevboard Data
.....
Dispiay .....
~ Output POrUsi "Y> Displav
.
- XMIT - Peripheral Readv Strobe
CPU
---. ~ To Central Computer
Output Port ~
"-- RCV Data Strobe
~ Input Port ..oL From Central Computer
.....
. BUSY Displav
W Status Output Light Port
READY Displav
<!-- End of picture text -->

Figure 13-4. Block Diagram of a Verification Terminal 

**We should note that, although we have emphasized human interaction, machine or system interaction has many of the same characteristics. The microprocessor should do the work. If complicating the microprocessor's task makes error recovery simple and the causes of failure obvious, the entire system will work better and be easier to maintain.** Note that you should not wait until after the software has been completed to consider system use and maintenance: instead. yOU should include these factors in the problem definition stage. 

###### A Verification Terminal
<!-- Start of picture text -->
DEFINING A
VERIFICAnONnON
TERMINAL
<!-- End of picture text -->

**Figure 13-4 is a block diagram of a simple credit-verification DEFINING A terminal. One input port derives data from a keyboard (see VERIFICAnONnON Figure 13-5): the other input port accepts verification data** **TERMINAL from a transmission line. One output port sends data to a set of displays (see Figure 13-6): another sends the credit card number to the central computer. A third output port turns on one light whenever the terminal is ready to accept an inquiry, and another light when the operator sends the information. The "Busy" light turns off when the response returns.** Clearly. the Input and output of data will be more complex than In the previous case. although the processing is still simple. 

13-11

---

<!-- page:511 -->
<!-- Start of picture text -->
ODD
DDDB
DOOG
D
The digIt keys allow digIt entnes.
CLEAR deletes the entIre entry.
SEND transmIts the entry to the central computer.
Figure 13-5. Verification Terminal Keyboard
READYo o BUSY
The display conSists of ten 7-segment displays. whIch may be multiplexed. controlled bv a shift
register, or addressed separateIv. Two additional lights, READY end BUSY, are also present.
<!-- End of picture text -->

Figure 13-6. Verification Terminal Display 

13-12

---

<!-- page:512 -->
Additional displays may be useful to emphasize the meaning of the response. Many terminals use a green light for "Yes". a red light for "No". and a yellow light for "Consult Store Manager." Note that these lights will still have to be clearly marked with their meanings to allow for a color-blind operator. 

**VERIFICATION TERMINAL** **INPUTS** 

**Let us first look at the keyboard input.** This is. of course, **VERIFICATION** different from the switch input. since the CPU must have some **TERMINAL** way of distinguishing new data. **We will assume that each key** **INPUTS closure provides a unique hexadecimal code (we can code each of the 12 keys into one digiti and a strobe. The program will have to recognize the strobe and fetch the hexadecimal number that identifies the key.** There IS a time constraint. since the program cannot miss any data or strobes. The constraint IS not serious. since keyboard entries will be at least several milliseconds apart. 

**The transmission input similarly consists of a series of characters. each identified by a strobe (perhaps from a UARTI. The program will have to recognize each strobe and fetch the character. The data being sent across the transmission lines is usually organized into messages.** A possible message format is: 

- Introductory characters, or header 

- Terminal destination address 

- Coded yes or no 

- Ending characters, or trailer 

The terminal will check the header. read the destination address, and see if the message is intended for it. If the message is for the terminal. the terminal accepts the data. The address could be (and often is) hard-wired into the terminal so that the terminal receives only messages Intended for it. This approach simplifies the software at the cost of some flexibility. 

**The output is also more complex than in the earlier examples. If the displays are multiplexed. the processor must not only send the data to the display port but must also direct the data to a particular display.** We will need either a separate control port 

**VERIFICATION TERMINAL** **OUTPUTS** 

or a counter and decoder to handle this. Note that hardware blanking controls can blank leading zeros as long as the first digit in a multi-digit number is never zero. Software can also handle this task. Time constraints include the pulse length and frequency required to produce a continuous display for the operator. 

**The communications output will consist of a series of characters with a particular format. The program will also have to consider the time required between characters.** A possible format for the output message is: 

- Header 

- Terminal address 

- Credit card number 

- Trailer 

**A central communications computer may poll the terminals. checking for data ready to be sent.** 

**The processing in this system involves many new tasks.** such as: 

- IdentifYing the control keys by number and performing the proper actions 

- Adding the header, terminal address, and trailer to the outgOing message 

- Recognizing the header and trailer in the returning message 

- Checking the Incoming terminal address 

**13-13**

---

<!-- page:513 -->
Note that none of the tasks involve any complex arithmetic or any serious time or memory constraints. 

**The number of possible errors in this system is, of course, much larger than in the earlier examples. Let us first consider** 

**VERIFICATION TERMINAL ERROR** **HANDLING** 

**the possible operator errors.** These include: 

- Entering the credit card number IncorrectIv 

- Trying to send an incomplete credit card number 

- Trying to send another number while the central computer is processing one 

- Clearing non-existent entries 

Some of these errors can be easily handled by correctly structuring the program. For example, the program should not accept the Send key until the credit card number has been completely entered. and It should ignore any additional keYboard entries until the response comes back from the central computer. Note that the operator will know that the entry has not been sent. since the Busy light will not go on. The operator will also know when the keyboard has been locked out (the program is ignoring keyboard entries!. since entries will not appear on the display and the Ready light will be off. 

Incorrect entries are an obvious problem. If the operator recog- 

Incorrect entries are an obvious problem. If the operator recog- **CORRECTING** nizes an error. he can use the Clear key to make corrections. The **KEYBOARD** operator would probably find It more convenient to have two Clear **ERRORS** keys, one that cleared the most recent key and one that cleared 

the entire entry. This would allow both for the situation in which the operator recognizes the error immediately and for the situation in which the operator recognizes the error late in the procedure. The operator should be able to correct errors immediately and have to repeat as few keys as possible. The operator will. however, make a certain number of errors without recognizing them. Most credit card numbers include a selfchecking digit: the terminal could check the number before permitting it to be sent to the central computer. This step wou Id save the central computer from wasting precious processing time checking the number. 

This requires. however. that the terminal have some way of informing the operator of the error. perhaps by flashing one of the displays or by providing some other special indicator that the operator is sure to notice. 

Still another problem is how the operator knows that an entry has been lost or processed Incorrectly. Some terminals simply unlock after a maximum time delay. The operator notes that the Busy light has gone off Without an answer being received. The operator is then expected to try the entry again. After one or two retries, the operator should report the failure to supervisory personnel. 

**Many equipment failures are also possible. Besides the displays, keyboard, and processor, there now exist the problems of communications errors or failures and central computer failures.** 

**13-14**

---

<!-- page:514 -->
The data transmission will probably have to Include error checking and correcting procedures. Some possibilities are: 

- 1) Parity provides an error detection facility but no correction CORRECTING mechanism. The receiver will need some way of request- **TRANSMISSION** ing retransmiSSion. and the sender will have to save a copy / **ERRORS** of the data until proper reception IS acknowledged. Panty IS. however. very simple to Implement. 

- 2) Short messages may use more elaborate schemes. For example. the yes/no response to the terminal could be coded so as to provide error detection and correction capability. 

- 3) An acknowledgement and a limited number of retries could trigger an indicator that would inform the operator of a communications failure (inability to transfer a message without errors) or central computer failure (no response' at all to the message within a certain period of time!. Such a scheme. along with the Lamp Test. would allow simple failure diagnosis. 

A communications or central computer failure indicator should also "unlock" the terminal. Le.. allow it to accept another entry. ThiS is necessary if the terminal will not accept entries while a verification is in progress. The terminal may also unlock after a certain maximum time delay. Certain entries could be reserved for diagnostics: Le.. certain credit card numbers could be used to check the internal operation of the terminal and test the displays. 

###### REVIEW OF PROBLEM DEFINITION
**Problem definition is as important a part of software development as it is of any other engineering task. Note that it does not require any programming or knowledge of the computer; rather, it is based on an understanding of the system and sound engineering judgment. Microprocessors can ofter flexibility that the designer can use to provide a range of features which were not previously available.** 

**Problem definition is independent of any particular computer, computer language, or development system. It should, however, provide guidelines as to what type or speed of computer the application will require and what kind of hardware/software trade-ofts the designer can make. The problem definition stage is in fact independent of whether or not a computer is used at all, although a knowledge of the capabilities of the computer can help the designer in suggesting possible implementations of procedures.** 

**13-15**

---

<!-- page:515 -->
###### PROGRAM DESIGN
**Program design is the stage in which the problem definition is formulated as a program. If the program is small and simple. this stage may involve little more than the writing of a one-page flowchart. If the program is larger or more complex. the designer should consider more elaborate methods** 

**We will discuss flowcharting. modular programming. structured programming. and top-down design. We will try to indicate the reasoning behind these methods. and their advantages and disadvantages.** We will not, however. advocate any particular method since there is no evidence that one method is always superior to all others. You should remember that the goal is to produce a good working system. not to follow religiously the tenets of one methodology or another. 

**All the methodologies** do, however. **have some** obvious **principles in common.** Many of these are the same principles that apply to any kind of design. **such as:** 

- 1) Proceed In small steps. Do not try to do too much at one time. 

<!-- Start of picture text -->
BASIC
PRINCIPLES
OF PROGRAM
DESIGN
<!-- End of picture text -->

- 2) Divide large lobs Into small. logicallY separate tasks. Make the sub-tasks as independent of one another as possible, so that they can be tested separately and so that changes can be made in one without affecting the others. 

- 3) Keep the flow of control as simple as possible so as to make it easier to find errors. 

- 4) Use pictOrial or graphic descriptions as much as possible. They are easier to Visualize than word descriptions. This is the great advantage of flowcharts. 

- 5) Emphasize clarity and simplicity at first. You can Improve performance (if necessary) once the system IS working. 

- 6) Proceed in a thorough and systematic manner. Use checklists and standard procedures. 

- 7) Do not tempt fate. Either do not use methods that you are not sure of. or use them very carefully. Watch for Situations that might cause confUSion. and clarify them as soon as possible. 

- 8) Keep in mind that the system must be debugged. tested and maintained. Plan for these later stages. 

- 9) Use simple and consistent terminology and methods. Repetitiveness is no fault In program design, nor is complexity a virtue. 

- 10) Have your design completely formulated before you start coding. Resist the temptation to start writing down instructions: it makes no more sense than making parts lists or laYing out circuit boards before you know exactly what will be In the system. 

- 11) Be particu larly carefu I of factors that may change. Make the implementation of likely changes as simple as possible. 

**13-16**

---

<!-- page:516 -->
<!-- Start of picture text -->
Input/Output
Processing operation
(Arithmetic. LogIC. Data Movement)
o D
Decision logiC
<:>
Subroutine
Connector pOint
oo
Connector arrows
1
( ) Terminal (Beginning pomt or EndingJ
<!-- End of picture text -->

Figure 13-7 Standard Flowchart Symbols 

###### FLOWCHARTING
Flowcharting is certainly the best-known of all program design methods. Programming textbooks describe how programmers first write complete flowcharts and then start writing the actual program. In fact. few programmers have ever worked this way, and flowcharting has often been more of a loke or a nuisance to programmers than a design method. We will try to describe both the advantages and disadvantages of flowcharts, and show the place of this technique in program design. 

**ADVANTAGES OF FLOWCHARTING** 

**The basic advantage of the flowchart is that it is a pictorial** 

**representation.** People find such representations much more **FLOWCHARTING** meaningfuL than written descriptions. The designer can visualIze the whole system and see the relationships of the various parts. Logical errors and inconsistencies often stand out instead of being hidden In a printed page. **At its best. the flowchart is a picture of the entire system.** 

**13-17**

---

<!-- page:517 -->
**Some of the more specific advantages of flowcharts are:** 

- 1) Standard symbols exist (see Figure 13-7) so that flowcharting forms are widely recognized. 

- 2) Flowcharts can be understood by someone without a programming background. 

- 3) Flowcharts can be used to divide the entire project mto sub-tasks. The flowchart can then be exammed to measure overall progress. 

- 4) Flowcharts show the sequence of operations and can therefore aid m locating the sou rce of errors. 

- 5) Flowcharting is widely used m other areas besides programming. 

- 6) There are many tools available to aid In flowcharting. including programmer's templates and automated drawmg packages. 

These advantages are all important. There is no question that flowcharting will continue to be widely used. But **we should note some of the disadvantages of flowcharting as a program design method. e.g.:** 

**DISADVANTAGES OF FLOWCHARTING** 

- 1) Flowcharts are difficult to deSign, draw, or change in all except the simplest situations. 

- 2) There is no easy way to debug or test a flowchart. 

- 3) Flowcharts tend to become cluttered. DeSigners find it difficult to balance between the amount of detail needed to make the flowchart useful and the amount that makes the flowchart little better than a program listing. 

- 4) Flowcharts show only the program organization. They do not show the organization of the data or the structure of the input/output modules. 

- 5) Flowcharts do not help with hardware or tlmmg problems or give hmts as to where these problems might occur. 

- 6) Flowcharts allow for highly unstructured design. Lines and arrows backtrackmg and looping all over the chart are the antithesis of good structured design princIples. 

Thus, **flowcharting is a helpful technique** that you should not try to extend too far. **Flowcharts are useful as program documentation. since they have standard forms and are comprehensible to non-programmers.** As a deSign tool. **however.** flowcharts cannot provide much more than a starting outline; **the programmer cannot debug a detailed flowchart** and the flowchart is often more difficult to design than the program itself. 

**13-18**

---

<!-- page:518 -->
###### eXAMPLES
###### Response to a Switch
**This simple task, in which a single switch turns on a light for one second, is easy to flowchart.** In fact. such tasks are typical examples for flowcharting books, although they form a small part of most systems. The data structure here IS so simple that It can be safely Ignored. 

**FLOWCHARTING SWITCH AND LIGHT SYSTEM** 

**Figure 13-8 is the flowchart.** There is little difficulty In deciding on the amount of detail required. The flowchart gives a straightforward picture of the procedure, which anyone could understand. 

Note that the most useful flowcharts may Ignore program vanables and ask questions directly. Of course, compromises are often necessary here. **Two versions of the flowchart are sometimes helpful- one general version in layman's language, which will be useful to non-programmers, and one programmer's version in terms of the program variables, which will be useful to other programmers.** 

**A third type of flowchart, a data flowchart, may also be helpful.** This flowchart serves as a cross-reference for the other flowcharts, since It shows how the program handles a particular 

~~--- **DATA FLOWCHARTS** 

type of data. Ordinary flowcharts show how the program proceeds, handling different types of data at different POints. Data flowcharts, on the other hand, show how particular types of data move through the system, passing from one part of the program to another. Such flowcharts are very useful in debugging and maintenance, since errors most often show up as a particular type of data being handled incorrectly. 

**13-19**

---

<!-- page:519 -->
<!-- Start of picture text -->
Turn light on
Turn light off
End
( )
<!-- End of picture text -->

Figure 13-8. Flowchart of One-Second Response to a SWitch 

###### The Switch-Based Memory loader
This system (see Figure 13-3) IS considerably more complex than the previous example. and involves many more deCISions. **The flowchart (see Figure 13-91 is more difficult to write and not as straightforward as the previous example.** In this example. we face the problem that there IS no way to debug or test the flowchart. 

**FLOWCHARTING THE SWITCH-BASED MEMORY LOADER** 

The flowchart In Figure 13-9 Includes the improvements we suggested as part of the problem definition. Clearly. **this flowchart is beginning to get cluttered and lose its advantages over a written description.** Adding other features that define the meaning of the entry with status lights and allow the operator to check entries after completion would make the flowchart even more complex. Writing the complete flowchart from scratch could quicklV become a formidable task. However. once the program has been written. the flowchart IS useful as documentation. 

**13-20**

---

<!-- page:520 -->
<!-- Start of picture text -->
High bvte of Low bvte of
Address = Address = Data =SWltches
Switches SWitches
Ught. = Switches lights =  SvvitchE:s Ughts = Switches
Walt Wait
Store Data
debounce debounce
at Address
time time
Walt
debounce
time
No No
Walt
debounce
time
<!-- End of picture text -->

Figure 13-9. Flowchart of Switch-Based Memory Loader 

**13-21**

---

<!-- page:521 -->
<!-- Start of picture text -->
Oasr Entry Array
Key Pointer =  Start
of Entrv Array
Key  Coonter =  0
Kev= Keyboard
Input Oata
(Key PoInter) =  Kev
Kev Pointer  =
Key -Point... + 1
Key  Counter =
Key  Counter + 1
<!-- End of picture text -->

Figure 13-10. Flowchart of Keyboard Entry Process 

###### The Credit-Verification Terminal
**In this application** (see Figures 13-4 through 13-6), the **FLOWCHARTING** flowchart will be even more complex than In the switch-based **THE CREDIT** memory loader case. Here, **the best idea is to flowchart** sec- **VERIFICATION tions separately so that the flowcharts remain manageable, FLOWCHARTING** However, the presence of data structures (as In the multi-digit **SECTIONS** display and the messages) will make the gap between flowchart and program much wider. 

Let us look at some of the sections. **Figure 13-10 shows the keyboard entry process for the digit keys.** The program must fetch the data after each strobe and place the digit into the display array if there is room for It. If there are already ten digits In the array, the program Simply ignores the entry. 

The actual program will have to handle the displays at the same time. Note that either software or hardware must de-activate the keyboard strobe after the processor reads a digit. 

**13-22**

---

<!-- page:522 -->
<!-- Start of picture text -->
Kev = Keyboard
Input Data
<!-- End of picture text -->

Figure 13-11. Flowchart of Keyboard Entry Process with Send Key 

**Figure 13-11 adds the Send key.** This key. of course. IS optional. The terminal could just send the data as soon as the operator enters a complete number. However. that procedure would not give the operator a chance to check the entire entry. The flowchart with the Send key is more complex because there are two alternatives. 

- 1) If the operator has not entered ten digits. the program must Ignore the Send key and place anv other key into the entrv. 

- 2) If the operator has entered ten digits. the program must respond to the Send kev by transferring control to the Send routine. and Ignore all other keys. 

Note that the flowchart has become much more difficult to organize and to follow. There is also no obvious wav to check the flowchart. 

**13-23**

---

<!-- page:523 -->
<!-- Start of picture text -->
Clear Display Array
Kev PoIntar = Start
of Display Array
Kev Counter  =0
Kay = Keyboard
Input Data
(Kev POinter)  = Key
Key Pointer =
Key PcMnter + 1
<!-- End of picture text -->

Figure 13-12. Flowchart of Keyboard Entry Process with Function Keys 

**Figure 13-12 shows the flowchart of the keyboard entry process with all the function keys.** In this example. the flow of control IS not simple. Clearly. some written desCriptIOn IS necessary. The organization and layout of complex flowcharts requires careful planning. We have followed the process of adding features to the flowchart one at a time. but this still results In a large amount of redrawing. Again we should remember that throughout the keyboard entry process. the program must also refresh the displays if they are multiplexed and not controlled by shift registers or other hardware. 

**13-24**

---

<!-- page:524 -->
<!-- Start of picture text -->
AJ---......
Header flag = 0
Parity Error flag = 0
Address Match f1ag=O
Address Pointer =Sta
of terminal address
Address Counter  =0
Nmess =0
Panty Error Messg INmessi =
Character
flag = 1
Nmess =  Nmess +
Header flag = 1
Address Counter =
Address Counter + 1 Tum off Busv
Address POinter = light
Address Pointer + 1
<!-- End of picture text -->

Figure 13-13. Flowchart of Receive Routine 

13-25

---

<!-- page:525 -->
**Figure 13-13 is the flowchart of a receive routine.** We assume that the serra I/para lie I conversion and error checking are done in hardware (e.g.. by a UART). The processor must: 

- 1) Look for the header (we assume that It IS a single character). 

- 2) Read the destination address (we assume that It is three characters long) and see if the message IS meant for this terminal: I.e.. if the three characters agree with the terminal address. 

- 3) Wait for the trailer character. 

- 4) If the message is meant for the terminal, turn off the Busy light and go to Display Answer routine. 

- 5) In the event of any errors. request retransmission by going to RTRAN routine. 

This routine Involves a large number of decisions, and the flowchart IS neither simple nor obvious. 

**Clearly, we have come a long way from the simple flowchart (Figure 13-8) of the first example. A complete set of flowcharts for the transaction terminal would be a major task.** It would consist of several interrelated charts with complex logic. and would require a large amount of effort. Such an effort would be just as difficult as writIng a preliminary program. and not as useful. since you could not check it on the computer. 

###### MODULAR PROGRAMMING
Once programs become large and complex. flowcharting is no longer a satisfactory deSign tool. However, the problem definitIOn and the flowchart can give you some idea as to how to diVide the program Into reasonable sub-tasks. **The division of the entire program into sub-tasks or modules is called "modular programming."** Clearly. most of the programs we presented In earlier chapters would typically be modules In a large system program. **The problems that the designer faces in modular programming are how to divide the program into modules and how to put the modules together.** 

- **The advantages of modular programming are obvious: ADVANTAGES** 1) A single module is easier to write. debug, and test than an **OF MODULAR** entire program. **PROGRAMMING** 

- 1) A single module is easier to write. debug, and test than an entire program. 

- 2) A module IS likely to be useful in many places and In other programs. particularly if it IS reasonably general and performs a common task. You can build up a library of standard modules. 

- 3) Modular programming allows the programmer to diVide tasks and use previously written programs. 

- 4) Changes can be Incorporated into one module rather than into the entire system. 

- 5) Errors can often be Isolated and then attributed to a Single module. 

- 6) Modular programming gives an Idea of how much progress has been made and how much of the work IS left. 

**13-26**

---

<!-- page:526 -->
**The idea of modular programming is such an obvious one DISADVANTAGES that its disadvantages are often ignored. These include: OF MODULAR PROGRAMMING** 

- 1) Fitting the modules together can be a major problem. particularly if different people wnte the modules. 

- 2) Modules require very careful documentation. since they may affect other parts of the program. such as data structures used by all the modules. 

- 3) Testing and debugging modules separately IS difficult. since other modules may produce the data used by the module being debugged and still other modules may use the results. You may have to write special programs (called "dnvers") Just to produce sample data and test the programs. These drivers require extra programming effort that adds nothing to the system. 

- 4) Programs may be very difficult to modulanze. If you modulanze the program poorly. integration will be very difficult. since almost all errors and changes will Involve several modules. 

- 5) Modular programs often require extra time and memory. since the separate modules may repeat functions. 

Therefore. while modular programming is certainly an improvement over trying to wnte the entire program from scratch. It does have some disadvantages as well. 

**Important considerations include restricting the amount of information shared by modules, limiting design decisions that are subject to change to a single module and restricting the access of one module to another.**<sup>**3**</sup> 

**An obvious problem is that there are no proven, PRINCIPLES OF systematic methods for modularizing programs. We MODULARIZATION should mention the following principles:**<sup>**4**</sup> 

- 1) Modules that reference common data should be parts of the same overall module. 2) Two modules In which the first uses or depends on the second. but not the reverse. should be separate. 

- 3) A module that IS used by more than one other module should be part of a different overall module than the others. 

- 4) Two modules In which the first IS used by many other modules and the second IS used by only a few other modules should be separate. 

- 5) Two modules whose frequencies of usage are significantly different should be part of different modu les. 

- 6) The structure or organization of related data should be hidden within a single module. 

**If you find it very difficult to modularize your program, it is a strong indication that the problem is poorly defined, and redefinition is called for.** Too many special cases. each requiring special handling. or the use of a large number of variables. each requirIng special processing. are problems that can be most efficiently handled. by redefining the tasks at hand. 

**13-27**

---

<!-- page:527 -->
###### EXAMPLES
###### Response to a Switch
**This simple program can be divided into two modules:** 

**Module 1 waits for the switch to be turned on and turns the light on in response.** 

**MODULARIZING THE SWITCH AND LIGHT** **SYSTEM** 

###### Module 2 provides the one-second delay.
Module 1 is likely to be specific to the system. since It will depend on how the sWitch and light are attached. Module 2 will be generally useful. since many tasks require delays. Clearly. it would be advantageous to have a standard delay module that could provide delays of varying lengths. The module will require careful documentation so that vou will know how to specifv the length of the delay. how to call the module. and what registers and memory locations the module affects. 

A general version of Module 1 would be far less useful. since It would have to deal with different types and connections of switches and lights. 

You would probably find it simpler to write a module for a particular configuration of sWitches and lights rather than try to use a standard routine. Note the difference between thiS situation and Module 2. 

###### The Switch-Based Memory loader
**The switch-based memory loader is difficult to modularize, since all the programming tasks depend on the hardware configuration and the tasks are so simple that modules hardly seem worthwhile.** The flowchart In Figure 13-9 suggests that one module might be the one that walts for the operator to press one of the three pushbuttons. 

**MODULARIZING THE SWITCH- BASED MEMORY LOADER** 

Some other modules might be: 

- A delay module that provides the delay required to debounce the sWitches 

- A sWitch and display module that reads the data from the switches and sends it to the displays 

- A Lamp Test module 

Highly system-dependent modules such as the last two are unlikely to be generally useful. ThiS example IS not one In which modular programming offers great advantages. 

###### The Verification Terminal
**The verification terminal,** on the other hand. lends Itself very well to modular programming. The entire system **can easily be divided into three main modules:** 

- **Keyboard and display module** 

**MODULARIZING THE VERIFICATION TERMINAL** 

- **Data transmission module** 

- **Data reception module** 

A general keyboard and display module could handle many keyboard- and displaybased systems. The sub-modules would perform such tasks as: 

- Recognizing a new keyboard entry and fetching the data 

- Clearing the array in response to a Clear key 

- Entering digits into storage 

- Looking for the terminator or Send key 

- 0 isplaYlng the dig its 

**13-28**

---

<!-- page:528 -->
Although the key Interpretations and the number of digits will vary. the basic entry. data storage. and data display processes will be the same for many programs. Such function keys as Clear would also be standard. Clearly. **the designer must consider which modules will be useful in other applications, and pay careful attention to those modules.** 

The data transmission module could also be divided Into such sub-modules as: 

- 1) Adding the header character. 

- 2) Transmitting characters as the output line can handle them. 

- 3) Generating delay times between bits or characters. 

- 4) Adding the trailer character. 

- 5) Checking for transmission failures: I.e.. no acknowledgement or Inability to transmit without errors. 

The data reception module could Include sub-modules which: 

- 1) Look for the header character. 

- 2) Check the message destination address against the terminal address. 

- 3) Store and interpret the message. 

- 4) Look for the trailer character. 

- 5) Generate bit or character delays. 

Note here how Important it IS that each design decision (such as the bit rate. message format. or error-checking procedure) be Implemented In only one module. A change I.n any of these decisions will then require changes only to that Single module. The other 

**INFORMATION HIDING** **PRINCIPLE** 

modules should be written so that they are totally unaware of the values chosen or the methods used in the Implementing module. **An important concept here is the "information-hiding principle:'5 whereby modules share only information that is absolutely essential to getting the task done. Other information is hidden within a single module.** 

An Important use of thiS principle is In error handling. Whenever a module detects a lethal error. It should not undertake recovery procedures. Instead. it should pass the error status back up to the calling module and allow It to make the decIsion of how to recover from the error. The reason for thiS IS that the lower level procedure often does not have enough Information to adequately decide what recovery procedures are necessary. For example. suppose we have a module that accepts numeric Input from a user. ThiS module terminates normally when the user enters a string of numeric digits terminated by a carnage return. Entry of any non-numeric characters causes the module to Immediately terminate abnormally. Since the module does not know In what context It is being used (i.e.. IS It part of an assembler. an Interactive editor. or a file management system?) It cannot make a valid deCISion of what action to take when encountering an Invalid character. If a single error recovery method was designed Into the module. it would lose ItS generality and become specifiC to those situations that employ this error recovery technique. 

**13-29**

---

<!-- page:529 -->
###### REVIEW OF MODULAR PROGRAMMING
###### Modular programming can be very helpful if you abide by the following rules:
- 1) **Use modules of 20 to 50 lines.** Shorter modules are usually a waste of time, while longer modules are seldom general and may be difficult to Integrate. 

**RULES FOR MODULAR PROGRAMMING** 

- 2) **Try to make modules reasonably general.** Differentiate between common features like ASCII code or asynchronous transmiSSion formats. which will be the same for many applications and key identifications. and number of displays or number of characters In a message, which are likely to be unique to a particular application. Make the changing of the latter parameters simple. Malor changes like different character codes should be handled by separate modules. 

- 3) **Take extra time on modules** like delays. display handlers, keyboard handlers. etc. **that will be useful in other projects or in many different places in the present program.** 

- 4) **Try to keep modules as distinct and logically separate as possible.** Restrict the flow of information between modules and Implement each design decision in a single module. 

- 5) **Do not try to modularize simple tasks** where rewriting the entire task may be easier than assembling or modifYing the module. 

###### STRUCTURED PROGRAMMING
**How do you keep modules distinct and stop them from interacting? How do you write a program that has a clear sequence of operations so that you can isolate and correct errors? One answer is to use the methods known as "structured programming"• whereby each part of the program consists of elements from a limited set of structures and each structure has a single entry and a single exit.** 

Figure 13-14 shows a flowchart of an unstructured program. If an error occurs in Module B. we have five possible sources for that error. Not only must we check each sequence, but we also _have_ to make sure that any changes made to correct the error do not affect any of the other sequences. The usual result IS that debugging becomes like wrestling an octopus. Every time you think the situation IS under control. there IS another loose tentacle somewhere. 

**13-30**

---

<!-- page:530 -->
<!-- Start of picture text -->
B
<!-- End of picture text -->

Figure 13-14. Flowchart of an Unstructured Program 

The solution is to establish a clear sequence of operations so that you can isolate errors. Such a sequence uses single-entry, single-exit modules. **The basic modules that are needed are:** 

- 1) **An ordinary sequence;** I.e.. a linear structure In which statements or structures are executed consecutively. In the sequence: 

**BASIC STRUCTURES OF STRUCTURED PROGRAMMING** 

S1 S2 S3 

the computer executes S1 first. S2 second, and S3 third. S1. S2. and S3 may be single instructions or entire programs. 

- 2) **A conditional structure.** 

The common one is "if C then S1 else S2." where C is a condition and S1 and S2 are statements or sequences of statements. The computer executes S1 if C IS true, and S2 if C is false. Figure 13-15 shows the logic of this structure. Note that the structure has a single entry and a single eXit: there IS no way to enter or leave S1 or S2 other than through the structure. 

- 3) **A loop structure.** 

The common loop structure IS "while C do S," where C IS a condition and S IS a statement or sequence of statements. The computer checks C and executes S if C IS true. This structure (see Figure 13-16) also has a Single entry and a Single eXIt. Note that the computer will not execute S at all if C IS onglnally false, since the value of C IS checked before S is executed. 

**13-31**

---

<!-- page:531 -->
<!-- Start of picture text -->
Sl S2
<!-- End of picture text -->

Figure 13-15. Flowchart of the If-Then-Else Structure 

<!-- Start of picture text -->
s
<!-- End of picture text -->

Figure 13-16. Flowchart of the Do-While Structure 

**In** most structured programming languages. an alternative looping construct is provided. This construct is known as the do-until clause, **Its** basic structure is "do S until C", where C is a condition and S is a statement or sequence of statements. It is similar to the do-while construct except that the test of the looping condition C is performed at the end of the loop. This has the effect of guaranteeing that the loop is alwavs executed at least once. This IS illustrated by the flowchart in Figure 13-17 The common Indexcontrolled or DO loop can be Implemented as a special case of either of these two baSIC looping constructs. 

**13-32**

---

<!-- page:532 -->
<!-- Start of picture text -->
Start
s
<!-- End of picture text -->

Figure 13-17 Flowchart of the Do-Until Structure 

- 4) **A case structure.** 

Although not a primitive structure like sequential. if-then-else. and do-while. the case structure is so commonly used that we Include it here as an adjunct to the basIc structure descriptions. The case structure is "case I of SO. S1. .Sn". where I IS an index and SO. S1. .Sn are statements or sequences of statements. If I IS equal to zero then statement SO is executed: if I is equal to 1 then statement S1 is executed. etc. Only one of the n statements IS executed. After ItS execution. control passes to the next sequential statement following the case statement group. If I IS greater than n (j.e.. the number of statements In the case statement). then none of the statements in the case statement IS executed. and control IS passed directly to the next sequential statement following the case statement. This is illustrated by the flowchart In Figure 13-18. 

**Note the following features of structured programming:** 

- **11 Only the three basic structures, and possibly a small number of auxiliary structures, are permitted.** 

- **21 Structures may be nested to any level of complexity so that any program can, in turn, contain any of the structures.** 

- **31 Each structure has a single entry and a single exit.** 

**Some examples of the conditional structure illustrated in Figure 13-15 are:** 

- 1) S2 Included: 

<!-- Start of picture text -->
EXAMPLES
OF
STRUCTURES
<!-- End of picture text -->

- if X ;;:::. 0 then NPOS = NPOS + 1 else NNEG = NNEG + 1 

Both S1 and S2 are single statements. 

- 2) S2 omitted: 

   - if X;bO then Y = 1/X 

Here no action is taken if C (X _;b0)_ is false. S2 and "else" can be omitted in this case. 

**13-33**

---

<!-- page:533 -->
<!-- Start of picture text -->
No
so
S1
Sn
'------II...... ---~....----  -----... --~
<!-- End of picture text -->

Figure 13-18. Flowchart of the Case Structure 

**Some examples of the loop structure illustrated in Figure 13-16 are:** 

1) Form the sum of integers from 1 to N. 1=0 SUM =0 do while 1< N 1=1+1 SUM = SUM + I end 

The computer executes the loop as long as f < N. If N = O. the program within the "dowhile" is not executed at all. 

- 2) Count characters in an array SENTENCE until you find an ASCII period. NCHAR =0 do while SENTENCE (NCHAR) ~ PERIOD NCHAR = NCHAR + 1 

- end 

The computer executes the loop as long as the character in SENTENCE is· not an ASCII period. The count is zero if the first character is a period. 

**13-34**

---

<!-- page:534 -->
###### The advantages of structured programming are:
- 11 The sequence of operations is simple to trace. This allows you to test and debug easily. 

**ADVANTAGES OF STRUCTURED PROGRAMMING** 

- 21 The number of structures IS limited and the terminology is standardized. 

- 31 The structures can easily be made into modules. 

- 4) Theoreticians have proved that the given set of structures is complete: that is. all programs can be written In terms of the three structures. 

- 5) The structured version of a program is partly self-documenting and fairlY easy to read. 

- 6) Structured programs are easy to describe with program outlines. 

- 71 Structured programming has been shown in practice to increase programmer productivity. 

**Structured programming basically forces much more discipline on the programmer than does modular programming. The result is more systematic and betterorganized programs.** 

**DISADVANTAGES OF STRUCTURED PROGRAMMING** 

###### The disadvantages of structured programming are:
- 11 Only a few high-level languages (e.g.. PLIM. PASCAL) will directly accept the structures. The programmer therefore has to go through an extra translation stage to convert the structures to assembly language code. The structured version of the program. however. is often useful as documentation. 

- 2) Structured programs often execute more slowlY and use more memory than unstructured programs. 

- 3) Limiting the structures to the four basic forms makes some tasks very awkward to perform. The completeness of the structures only means that all programs can be Implemented with them: It does not mean that a given program can be Implemented efficiently or conveniently. 

- 4) The standard structures are often quite confUSing. e.g.. nested "if-then-else" structures may be very difficult to read. since there may be no clear indication of where the Inner structures end. A series of misted "do-while" loops can also be difficult to read. 

- 5) Structured programs consider only the sequence of program operations. not the flow of data. Therefore. the structures may handle data awkwardly. 

- 6) Few programmers are accustomed to structured programming. Many find the standard structures awkward and restrictive. 

**We are neither advocating nor discouraging the use of structured programming. It is one way of systematizing program design. In general. structured programming is most useful in the following situations:** 

- Larger programs. perhaps exceeding 1000 instructions 

- Applications In which memory usage IS not CriticaL 

- Low-volume applications where software development costs. particularly testing and debugging. are important factors. 

WHEN TO **USE STRUCTURED PROGRAMMING** 

- Applications involving string manipulation. process control. or other algonthms rather than Simple bit manipulations. 

**13-35**

---

<!-- page:535 -->
**In the future. we expect the cost of memory to decrease. the average size of microprocessor programs to increase. and the cost of software development to increase. Therefore. methods like structured programming. which decrease software development costs for larger programs but use more memory. will become more valuable.** 

Just because structured programming concepts are usually expressed in high-level languages does not mean that structured programming is not applicable to assembly language programming. On the contrary. the assembly language programmer. with the total freedom of expression that assembly level programming allows. needs the structUring concepts provided by structured programming. Creating modules with single entry and exit POints. using simple control structures and keeping the compleXity of each module minimal makes assembly language coding more efficient. 

###### EXAMPLES
###### Response to a Switch
**The structured version of this example is:** 

SWITCH = OFF do while SWITCH = OFF READ SWITCH end LIGHT = ON DELAY 1 LIGHT = OFF 

**STRUCTURED PROGRAMMING IN THE SWITCH AND LIGHT SYSTEM** 

ON and OFF must have the proper definitions for the switch and light. We assume that DELAY IS a module that provides a delay given by ItS parameter in seconds. 

A statement In a structured program may actually be a subroutine. However. in order to conform to the rules of structured programming. the subroutine cannot have any exits other than the one that returns control to the main program. 

Since "do-while" checks the condition before executing the loop. we set the variable SWITCH to OFF before starting. The structured program IS straightforward. readable. and easy to check by hand. However, It would probably require somewhat more memory than an unstructured program. which would not have to initialize SWITCH and could combine the reading and checking procedures. 

###### The Switch-Based Memory Loader
**The switch-based memory loader is a more complex structured programming problem. We may implement the flowchart of Figure 13-9 as follows (an • indicates a commentl:** 

**STRUCTURED PROGRAMMING** FOR THE **SWITCH-BASED MEMORY LOADER** 

• INITIALIZE VARIABLES 

HIADDRESS = 0 

LOADDRESS = 0 

- THIS PROGRAM USES A DO-WHILE CONSTRUCT WITH NO CONDITION 

- (CALLED SIMPLY DO-FOREVER). THEREFORE. THE SYSTEM CONTINUALLY 

- EXECUTES THE PROGRAM CONTAINED IN THIS DO-WHILE LOOP 

do forever 

**13-36**

---

<!-- page:536 -->
• TEST FOR HIADDRESS BUnON: PERFORM THE REQUIRED PROCESSING ·IF IT IS ON. 

if HIADDRBunON = 1 then begin HIADDRESS = SWITCHES LIGHTS = SWITCHES do DELAY (DEBOUNCE TIME) until HIADDRBUnON i= 1 end 

• TEST FOR LOADDRESS BUnON: PERFORM LOW ADDRESS PROCESSlf'lIG ·IF IT is ON. if LOADDRBUnON = 1 then begin LOADDRESS = SWITCHES LIGHTS = SWITCHES do DELAY (DEBOUNCE TiME) until LOADDRBUnON i= 1 end 

• TEST FOR DATABUnON. AND STORE DATA INTO MEMORY ·IF IT IS ON. 

if DATABUnON = 1 then begin DATA = SWITCHES LIGHTS = SWITCHES (HIADDRESS. LOADDRESSJ = DATA do DELAY (DEBOUNCE TIME) until DATABUnON i= 1 end end • THE LAST END ABOVE TERMINATES THE do forever LOOP 

Structured programs are not easy to write. but they can give a great deal of Insight into the overall program logiC. You can check the logic of the structured program bv hand before writing any actual code. 

**13-37**

---

<!-- page:537 -->
###### The Ctedit-Verification Terminal
**Let us look at the keyboard entrY for the transaction terminal.** We will assume that the display array is ENTRY, the keyboard strobe is KEYSTROBE. and the keyboard data is KEYIN, **The struc· tured program without the function keys is:** 

NKEYS = 10 

• CLEAR ENTRY TO START do while NKEYS > 0 NKEYS = NKEYS - 1 ENTRY(NKEYS) = 0 • end 

**STRUCTURED PROGRAM FOR THE CREDIT· VERIFICATION TERMINAL STRUCTURED KEYBOARD ROUTINE** 

• FETCH A COMPLETE ENTRY FROM KEYBOARD 

do while NKEYS < 10 if KEYSTROBE = ACTIVE then begin KEYSTROBE = INACTIVE ENTRY(NKEYS) = KEYIN NKEYS = NKEYS + 1 end end 

**Adding the SEND key means that the program must ignore extra digits after it has a complete entry. and must ignore the SEND key until it has a complete entry. The structured program is:** NKEYS = 10 

• CLEAR ENTRY TO START do while NKEYS > 0 NKEYS = NKEYS • 1 ENTRY(NKEYS) = 0 end 

• WAIT FOR COMPLETE ENTRY FOLLOWED BY SEND KEY do while KEY _i=_ SEND or NKEYS _i=_ 10 if KEY STROBE = ACTIVE then begin KEYSTROBE = INACTIVE KEY = KEYIN if NKEYS _i=_ 10 and KEY _i=_ SEND then begin ENTRY(NKEYS) = KEY NKEYS = NKEYS + 1 end end end 

**13-38**

---

<!-- page:538 -->
Note the following features of this structured program. 

- 1) The second if-then is nested within the first one. since keys are only entered after a strobe is recognized. If the second if-then were on the same level as the first. a single key could fill the entry. since its value would be entered into the arrav during each iteration of the do-while loop. 

- 2) KEY need not be defined In Itia IIv. ~ince NKEYS IS set to zero as part of the clearing of the entry. 

**Adding the CLEAR key allows the program to clear the entry originally by simulating the pressing of CLEAR:** I.e.. by setting NKEYS to 10 and KEY to CLEAR before starting. The structured program must also clear only digits that have previously been filled. **The new structured program is:** 

• SIMULATE COMPLETE CLEARING 

NKEYS = 10 KEY = CLEAR 

• WAIT FOR COMPLETE ENTRY AND SEND KEY do while KEY #SEND or NKEYS # 10 

• CLEAR WHOLE ENTRY IF CLEAR KEY STRUCK if KEY = CLEAR then begin KEY =0 do while NKEYS > 0 NKEYS = NKEYS - 1 ENTRY(NKEYS) = 0 end end 

• GET DIGIT IF ENTRY INCOMPLETE 

if KEYSTROBE = ACTIVE then begin KEYSTROBE = INACTIVE KEY = KEYIN if KEY < 10 and NKEYS # 10 then begin ENTRY(NKEYS) = KEY NKEYS = NKEYS + 1 end end end 

Note that the program resets KEY to zero after clearing the array. so that the operation IS not repeated. 

**13-39**

---

<!-- page:539 -->
**We can similarly build a structured program for the receive routine.** An initial program could look just for the header and trailer characters. We will assume that RSTB is the indicator that a character IS ready. **The structured· program is:** 

**STRUCTURED RECEIVE** **ROUTINE** 

• CLEAR HEADER FLAG TO START HFLAG = 0 

• WAIT FOR HEADER AND TRAILER do while HFLAG = 0 or CHAR ~TRAILER • GET CHARACTER IF READY, LOOK FOR HEADER if RSTB = ACTIVE then begin RSTB = INACTIVE CHAR = INPUT if CHAR = HEADER then HFLAG = 1 end 

**13-40**

---

<!-- page:540 -->
**Now we can add the section that checks the message address against the three digits in TERMINAL ADDRESS (TERMADDR). If any of the corresponding digits are not equal, the ADDRESS MATCH flag (ADDRMATCH) is set to 1.** 

• CLEAR HEADER FLAG. ADDRESS MATCH FLAG. ADDRESS COUNTER TO START HFLAG = 0 ADDRMATCH = 0 ADDRCTR = 0 

• WAIT FOR HEADER. DESTINATION ADDRESS AND TRAILER 

do while HFLAG = 0 or CHAR ;6TRAILER OR ADDRCTR;63 

• GET CHARACTER IF READY if RSTB = ACTIVE then begin RSTB = INACTIVE CHAR = INPUT end 

• CHECK FOR TERMINAL ADDRESS AND HEADER if HFLAG = 1 and ADDRCTR ;6 3 then begin ADDRMATCH = 1 ADDRCTR = ADDRCTR + 1 end if CHAR = HEADER then HFLAG = 1 end 

The program must now walt for a header. a three-digit identification code. and a trailer. You must be careful of what happens dUring the Iteration when the program finds the header. and of what happens if an erroneous Identification code character is the same as the trailer 

**13-41**

---

<!-- page:541 -->
**A further addition can store the message in MESSG. NMESS is the number of characters in the message: if it is not zero at the end. the program knows that the terminal has received a valid message.** We have not tried to minimize the logic expressions in this program. 

• CLEAR FLAGS. COUNTERS TO START HFLAG =0 ADDRMATCH = 0 ADDRCTR =0 NMESS = 0 • WAIT FOR HEADER. DESTINATION ADDRESS AND TRAILER do while HFLAG = 0 or CHAR ~TRAILER or ADDRCTR ~3 • GET CHARACTER IF READY if RSTB = ACTIVE then begin RSTB = INACTIVE CHAR = INPUT end • READ MESSAGE IF DESTINATION ADDRESS = TERMINAL ADDRESS if HFLAG = 1 and ADDRCTR = 3 then if ADDRMATCH = 0 and CHAR ~TRAILER then begin MESSG(NMESS) = CHAR NMESS = NMESS + 1 end • CHECK FOR TERMINAL ADDRESS if HFLAG = 1 and ADDRCTR _1=_ 3 then if CHAR ~TERMADDR(ADDRCTR) then begin ADDRMATCH = 1 ADDRCTR = ADDRCTR + 1 end • LOOK FOR HEADER if CHAR = HEADER then HFLAG = 1 end 

**13-42**

---

<!-- page:542 -->
The program checks for the Identification code only if it found a header during a preVIOUS iteration. It accepts the message only if It has previously found a header and a complete. matching destination address. The program must work properly during the iterations when it finds the header. the trailer and the last digit of the destination address. It must not try to match the header with the terminal address or place the trailer or the final digit of the destination address in the message. **You might try adding the rest of the logic from the flowchart (Figure 13-131 to the structured program. Note that the order of operations is often critical. You must be sure that the program does not complete one phase and start the next one during the same iteration.** 

###### REVIEW OF STRUCTURED PROGRAMMING
**Structured programming brings discipline to program design. It forces you to limit the types of structures you use and the sequence of operations. It provides singleentry, single-exit structures, which you can check for logical accuracy. Structured programming often makes the designer aware of inconsistencies or possible combinations of inputs. Structured programming is not a cure-all, but it does bring some order into a process that can be chaotic. The structured program should also aid in debugging, testing, and documentation.** 

**Structured programming is not simple. The programmer must not only define the problem adequately, but must also work through the logic carefully. This is tedious and difficult, but it results in a clearly written, working program.** 

**The particular structures we have presented are not ideal and TERMINATORS are often awkward. In addition, it can be difficult to disFOR tinguish where one structure ends and another begins, particSTRUCTURES ularly if they are nested. Theorists may provide better struc-** 

**tures in the future, or designers may wish to add some of their own.** Some kind of terminator for each structure seems necessary. since Indenting does not always clarify the situation. "End" IS a logical terminator for the "do-while" loop. There IS no obVIOUS terminator. however. for the "if-then-else" statement: some theOrists have suggested "endif" or "fi" ("if" backwardS), but these are both awkward and detract from the readability of the program. 

**We suggest the following rules for applying structured proRULES FOR gramming: STRUCTURED PROGRAMMING** 

- 1) **Begin by writing a basic flowchart** to help define the logic of the program. 

- 2} **Start with the "sequential," "if-then-else:' and "do-while" constructs.** They are known to be a complete set. Le.. any program can be written In terms of these structures. 

- 3) **Indent each level** a few spaces from the previous level. so that you will know which statements belong where. 

- 4) **Use terminators for each structure;** e.g.. "end" for the "do-while" and "endif" or "fi" for the "if-then-else" The terminators plus the indentation should make the program reasonably clear. 

- 5} **Emphasize simplicity and readability.** Leave lots of spaces. use meaningful names. and make expressions as clear as possible. Do not try to minimize the logic at the cost of clarity. 

- 6) **Comment the program** In an organized manner. 

- 7) **Check the logic.** Try all the extreme cases or special conditions and a few sample cases. Any logical errors you find at this level will not plague you later. 

**13-43**

---

<!-- page:543 -->
###### TOP-DOWN DESIGN
**The remaining problem is how to check and integrate modules or structures. Certainly we want to divide a large task into sub-tasks. But how do we check the sub-tasks in isolation and put them together? The standard procedure, called "bottom-up design," requires extra work in testing and debugging and leaves the entire integration task to the end. What we need is a method that allows testing and debugging in the actual program environment and modularizes system integration.** 

**This method is "top-down design." Here we start by writing the overall supervisor program. We replace the undefined subprograms by program "stubs," temporary programs that may either record the entry, provide the answer to a selected test problem, or do nothing. We then test the supervisor program to see that its logic is correct.** 

**We proceed by expanding the stubs. Each stub will often contain sub-tasks, which we will temporarily represent as stubs. This process of expansion, debugging, and testing continues until all the stubs are replaced by working programs.** Note that testing and integration occur at each level. rather than all at the end. No special dnver or data generation programs are necessary. We get a clear idea of exactly where we are in the design. **Top-** 

**TOP-DOWN DESIGN METHODS** **STUBS** 

**EXPANDING STUBS ADVANTAGES OF TOP-DOWN** **DESIGN** 

**down design assumes modular programming, and is compatible with structured programming as well.** 

**The disadvantages of top-down design are:** 

- 1) The overall design may not mesh well with system hardware. 

- 2) It may not take good advantage of existing software. 

**DISADVANTAGES OF TOP-DOWN** **DESIGN** 

- 3) Stubs may be difficult to write, particularly if they must work correctly In several different places. 

- 4) Top-down design may not result In generally useful modules. 

- 5) Errors at the top level can have catastrophic effects, whereas errors In bottom-up design are usually limited to a particular modu Ie. 

**In large programming projects, top-down design has been shown to greatly improve programmer productivity. However, almost all of these projects have used some bottom-up design in cases where the top-down method would have resulted in a large amount of extra work.** 

**Top-down design is a useful tool that should not be followed to extremes. It provides the same discipline for system testing and integration that structured programming provides for module design. The method, however, has more general applicability, since it does not assume the use of programmed logic. However, top-down design may not result in the most efficient implementation.** 

**13-44**

---

<!-- page:544 -->
**EXAMPLES** 

###### Response to a Switch
**The first structured programming example actually demonstrates top-down design as well. The program was:** 

SWITCH = OFF do while SWITCH = OFF READ SWITCH end LIGHT = ON DELAY 1 LIGHT = OFF 

**TOP-DOWN DESIGN OF SWITCH AND LIGHT** **SYSTEM** 

**These statements are really stubs. since none of them is fully defined.** For example. what does READ SWITCH mean? If the switch were one bit of input port SPORT. it really means: 

SWITCH = SPORT AND SMASK 

where SMASK has a '1' bit in the appropriate position. The masking may. of course. be implemented with a Bit Test Instruction. 

Similarly. DELAY 1 actually means (if the processor Itself provides the delay): 

REG = COUNT do while REG ~O REG = REG - 1 end 

COUNT is the appropriate number to provide a one-second delay. **The expanded version of the program is:** 

SWITCH =0 

do while SWITCH = 0 SWITCH = SPORT AND MASK end LIGHT = ON REG = COUNT do while REG ~O REG = REG - 1 end LIGHT = NOT (LIGHT) 

**Certainly this program is more explicit, and could more easily be translated into actual instructions or statements.** 

**13-45**

---

<!-- page:545 -->
###### The Switch-Based Memory Loader
This example is more complex than the first example. so we must proceed systematically. Here again. **the structured program contains stubs.** 

For example. if the HIGH ADDRESS button IS one bit of input port CPORT. "if HIADDRBUTTON = 1" really means: 

**TOP-DOWN DESIGN OF SWITCH-BASED MEMORY** **LOADER** 

- 1) Input from CPORT 

- 2) Complement 

- 3) Logical AND with HAM ASK 

where HAMASK has a '1' in the appropriate bit POSItIOn and 'Os' elsewhere. Similarly the condition "if DATABUTTON = 1" really means: 

- 1) Input from CPORT 

- 2) Complement 

- 3) Logical AND with DAMASK 

So. the,lnitial stubs could lust assign values to the buttons. e.g" 

###### HIADDRBUTTON = 0 

LOADDRBUTTON = 0 

OATABUTTON = 0 

A run of the supervisor program should show that it takes the implied "else" path through the "if-then-else" structures. and never reads the SWitches. Similarly. if the stub were: 

HIADDRBUTTON = 1 

the supervisor program should stay in the "do while HIADDRBUTTON = 1" loop waitIng for the button to be released. These simple runs check the overall logiC. 

Now **we can expand each stub and see if the expansion produces a reasonable overall result. Note "ow debugging and testing proceed in a straightforward and modular manner.** We expand the HIADDRBUTTON = 1 stub to: 

READ CPORT 

HIADDRBUTTON = NOT (CPORT) AND HAMASK 

The program should wait for the HIGH ADDRESS button to be closed. The program should then display the values of the SWitches on the lights. This run checks for the proper response to the HIGH ADDRESS button. 

We then expand the LOW ADDRESS button module to: 

READ CPORT 

LOADDIi13UTTON = NOT (CPORT) AND LAMASK 

With the LOW ADDRESS button in the closed position. the program should display the values of the switches on the lights. This run checks for the proper response to the LOW ADDRESS button. 

Similarly. we can expand the DATA button module and check for the proper response to that button. The entire program will then have been tested. 

**When all the stubs have been expanded. the coding, debugging, and testing stages will all be complete. Of course, we must know exactly what results eac" stub should produce. However, many logical errors will become obvious at each level without any further expansion.** 

**13-46**

---

<!-- page:546 -->
<!-- Start of picture text -->
Kevboard
ACK =0
No
TransmIt
Receive Displav
<!-- End of picture text -->

Figure 13-19 Initial Flowchart for Transaction Terminal 

###### The Transaction Terminal
This example. of course. will have more levels of detail. **We** cou Id **start with the following program** (see Figu re 13-19 for a flowchart): 

KEYBOARD ACK =0 do while ACK = 0 TRANSMIT RECEIVE end DISPLAY 

**TOP-DOWN DESIGN OF VERIFICATION TERMINAL** 

**Here KEYBOARD, TRANSMIT, RECEIVE, and DISPLAY are program stubs that will be expanded later.** KEYBOARD. for example. could slmplv place a ten-digit verified number into the appropriate buffer. 

**13-47**

---

<!-- page:547 -->
<!-- Start of picture text -->
VER =0
No
Complete =0
Yes
KEVIN
Verify
KEVOS
<!-- End of picture text -->

Figure 13-20. Flowchart for Expanded KEYBOARD Routine 

**The next stage of expansion could produce the following program for KEYBOARD (see Figure 13-201:** 

VER = 0 

do while VER = 0 

<!-- Start of picture text -->
EXPANDING
THE
KEYBOARD
ROUTINE
<!-- End of picture text -->

COMPLETE =0 do while COMPLETE = 0 KEYIN KEYDS end VERIFY end 

Here VER = 0 means that an entry has not been verified: COMPLETE = 0 means that the entry is incomplete. KEYIN and KEYDS are the keyboard Input and display routines respectively VERIFY checks the entry. A stub for KEYIN would simply place a random entry (from a random number table or generator) Into the buffer and set COMPLETE to 1. 

**We would continue by similarly expanding. debugging. and testing TRANSMIT. RECEIVE. and DISPLAY. Note that you should expand each program by one level so that you do not perform the integration of an entire program at anyone time. You must use your judgment in defining levels. Too small a step wastes time, while too large a step gets you back to the problems of system integration that top-down design is supposed to solve.** 

**13-48**

---

<!-- page:548 -->
###### REVIEW OF TOP-DOWN DESIGN 

Top-down design brings discipline to the testing and integration stages of program design. It provides a systematic method for expanding a flowchart or problem definition to the level required to actually write a program. Together with structured programming, it forms a complete set of design techniques. 

Like structured programming, top-down design is not simple. The designer must have defined the problem carefully and must work systematically through each level. Here again the methodology may seem tedious, but the payoff can be substantial if you follow the rules. 

We recommend the following approach to top-down design: 

- 1) Start with a basic flowchart. 

- 2) Make the stubs as complete and as separate as possible. 

|FORMAT
FOR|
|---|
|TOP-DOWN
DESIGN|

- 3) Define precisely all the possible outcomes from each stub and select a test set. 

- 4) Check each level carefully and systematically. 

- 5) Use the structures from structured programming. 

- 6) Expand each stub by one level. Do not try to do too much In one step. 

- 7) Watch carefully for common tasks and data structures. 

- 8l Test and debug after each stub expansion. Do not try to do an entire level at a time. 

- 9) Be aware of what the hardware can do. Do not hesitate to stop and do a little bottom-up design where that seems necessary. 

###### REVIEW OF PROBLEM DEFINITION AND PROGRAM DESIGN 

You should note that we have spent an entire chapter without mentioning any specific microprocessor or assembly language, and without writing a single line of actual code. Hopefully, though, you now know a lot more about the examples than you would have if we had just asked you to write the programs at the start. Although we often think of the writing of computer instructions as a key part of software development, it is actually one of the easiest stages. 

Once you have written a few programs, coding will become simple. You will soon learn the instruction set, recognize which instructions are really useful, and remember the common sequences that make up the largest part of most programs. You will then find that many of the other stages of software development remain difficult and have few clear rules. 

We have suggested here some ways to systematize the important early stages. In the problem definition stage, you must define all the characteristics of the system - its inputs, outputs, processing, time and memory constraints, and error handling. You must particularly consider how the system will interact with the larger system of which it is a part, and whether that larger system includes electrical equipment, mechanical equipment, or a human operator. You must start at this stage to make the system easy to use and maintain. 

In the program design stage, several techniques can help you to systematically specify and document the logic of your program. Modular programming forces you to divide the total program into small, distinct modules. Structured programming provides a systematic way of defining the logic of those modules, while top-down design is a systematic method for integrating and testing them. Of course, no one can compel you to follow all of these techniques; they are. in fact, guidelines more than anything else. But they do provide a unified approach to design, and you should consider them a basis on which to develop your own approach. 

13-49

---

<!-- page:549 -->
###### REFERENCES
1. See. for example. V. P Srinl. "Fault DiagnosIs of Microprocessor Systems." Computer. January 1977. pp. 60-65. For a description of signature analysis. see G. Gordon and H. Nadig. "Hexadecimal Signatures Identify Trouble-spots In Microprocessor Systems." Electronics. March 3. 1977. pp. 89-96. There IS also an Application Note (#222) entitled "A DeSigner's GUide to Signature AnalysIs" available from Hewlett-Packard. 

2. For a brief diSCUSSion of human factors conSiderations. see G. Morns. "Make Your Next Instrument DeSign Emphasize User Needs and Wants." EON. October 20. - 

1978. pp. 100-105. 

3. D. L. Parnas (see the references below) has been a leader In the area of modular programming. 

4. Collected by B. W. Unger (see reference below!. 

5. Formulated by D. L. Parnas. 

The follOWing references prOVide additional information on problem definition and program design: 

Chaplin. N.. Flowcharts. Auerbach. Princeton. N. J.. 1971. 

Dahl. O. J.. C. A. R. Hoave. and E. W. Dijkstra. Structured Programming. Academic Press. New York. N. Y.. 1972. 

Dalton. W. F.. "DeSign Microcomputer Software like Other Systems - Systematically." Electronics. January 19. 1978. pp. 97-101. 

Dijkstra. E. w.. A Discipline of Programming. Prentice-Hall. Englewood Cliffs. N. J.. 1976. 

Halstead. M. H.. Elements of Software SCience. American ElseVier. New Yark. 1977 

Hughes. J. K. and J. I. Michtom. A Structured Approach to Programming. Prentice-Hall. Englewood Cliffs. N. J.. 1977 

Morgan. D. E. and D. J. Taylor. "A Survey of Methods for Achieving Reliable Software." Computer. February 1977. pp. 44-52. 

Myers. W.. "The Need for Software Engineering." Computer. February 1978. pp. 12-25. Parnas. D. L.. "On the Criteria to be Used In Decomposing Systems Into Modules." Com-munications ~ the ACM. December 1972. pp. 1053-1058. 

Parnas. D. L.. "A Technique for the Specification of Software Modules with Examples." Communications £! the ACM. May 1973. pp. 330-336. 

Schneider. V.. "Prediction of Software Effort and Prolect Duralion - Four New Formulas." SIGPLAN Notices. June 1978. pp. 49-59. 

Shnelderman. B. et al.. "Experimental Investigations of the Utility of Detailed Flowcharts in Programming." CommunicatiOns ~ the ACM. June 1977. pp. 373-381. 

Ulrickson. R. W .. "Software Modules Are the Building Blocks." Electronic Design. February 1. 1977. pp. 62-66. 

Ulrickson. R. W .. "Solve Software Problems Step-by-Step." Electronic Design. January 18.1977. pp. 54-58. **--** 

Unger. B. W" "Programming Languages for Computer System SimulatiOn." Simulation. April 1978. pp. 101-110. 

**13-50**

---

<!-- page:550 -->
Wirth. N.. Algorithms + Data Structures = Programs. Prentice-Hail. Englewood Cliffs. N. J .. 1976. 

Wirth. N.. Systematic Programming: an Introduction. Prentice-Hail. Englewood Cliffs. N. J.. 1973. 

Yourdon. E. U.. Techniques of Program Structure and Design. Prentice-Hall. Englewood Cliffs. N. J .. 1975. 

**13-51**

---

<!-- page:551 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:552 -->
###### Chapter 14 DEBUGGING AND TESTING
As we noted at the beginning of the previous chapter. debugging and testing are among the most time-consuming stages of software development. **Even though such methods as modular programming. structured programming. and top-down design can simplify programs and reduce the frequency of errors. debugging and testing still are difficult** because they are so poorly defined. The selection of an adequate set of test data is seldom a clear or sCientific process. Finding errors sometimes seems like a game of "Pin the tail on the donkey." except that the donkey IS moving and the programmer must position the tail by remote control. Surely. few tasks are as frustrating as debugging programs. 

**This chapter will first describe the tools available to aid in debugging. It will then discuss basic debugging procedures. describe the common types of errors. and present some examples of program debugging. The last sections will describe how to select test data and test programs.** 

We will not do much more than describe the purposes of most of the debugging tools. There is very little standardization In this area. and not enough space to discuss all the devices and programs that are currentlv available. The examples should give you some Idea of the uses, advantages, and limitations of particular hardware or software aids. 

###### SIMPLE DEBUGGING TOOLS
**The simplest debugging tools available are:** 

- **A single-step facility** 

- **A breakpoint facility** 

- **A Register Dump program (or utility)** 

- **A Memory Dump program** 

**The single-step facility allows you to execute the program one** 

**step at a time.** Most ZSO-based microcomputers have thiS facility. since the circuitry IS fairly simple. Of course. **the only things that** 

**you will be able to see when the computer executes a single-step are the states of the output lines that you are monitoring.** The most important lines are: 

- Data Sus 

- Address Bus 

Control lines MREO (Memory Requestl. 10RO (Input/Output Request), RD (Memory Read), and WR (Memory Write). 

**If you monitor these lines (either in hardware or in software). you will be able to see the progression of addresses. instructions. and data as the program executes. You will be able to tell what kind of operations the CPU is performing.** ThiS information will Inform you of such errors as Incorrect Jump instructions. omitted or incorrect addresses. erroneous operation codes. or Incorrect data values. However. you cannot see the contents of registers and flags Without some additional debugging facility or a speCial sequence of instructions. Many of the operations of the program cannot be checked In real time. 

**14-1**

---

<!-- page:553 -->
Table 14-1 Z80 Restart and Interrupt Addresses 

|Instruction or External Input|Instruction Oblect Code|Destination Address|
|---|---|---|
|(Mnemonic!
(Pinl|(Hex)|(Hex)|
|RST OOH|C7|0000|
|RST 08H|CF|0008|
|RST 10H|07|0010|
|RST 18H|OF|0018|
|RST 20H|E7|0020|
|RST 28H|EF|0028|
|RST 30H|F7|0030|
|RST 38H or INT In Mode 1
NMI|FF|0038
0066|

**LIMITATIONS OF SINGLESTEP MODE** 

There are many errors that a single-step mode cannot help you **LIMITATIONS** to find. These Include timing errors and errors In the Interrupt **OF SINGLE-** or DMA systems. Furthermore. the single-step mode IS very **STEP MODE** slow. typically executing a program at less than one millionth of the speed of the processor Itself. To single-step through one second of real processor time would take more than ten days. The single-step mode IS useful only to check the logic of short Instruction sequences. 

**IBREAKPOINT)** 

**A breakpoint is a place at which the program will automatIBREAKPOINT) ically halt or wait so that the user can examine the current status of the system. The program will usually not start again until the operator requests a resumption of execution.** Breakpoints allow you to check or pass through an entire section of a program. Thus. to see if an initialization routine IS correct. you can place a breakpOint at the end of It and run the program. You can then check memory locations and registers to see if the entire section IS correct. However. note that if the section IS not correct. you'lI still have to Pin down the error. either With earlier breakPOints or With a Single-step mode. 

**Breakpoints complement the single-step mode. You can use breakpoints either to localize the error or to pass through sections that you know are correct. You can then do the detailed debugging in the single-step mode.** In some cases. breakpoints do not affect program timing; they can then be used to check Input/output Interrupts. 

Breakpoints often use part or all of the microprocessor Interrupt system. Some microprocessors have a speCial SOFTWARE INTER- 

RUPT or TRAP facility that can act as a breakpoint. **On the Z80, if** 

**you are not already using all the RST vectors in your program, you can use the RST (Restart) instruction as a breakpoint.** Table 14-1 gives the destination addresses for the vanous RST Instructions. Chapter 12 describes the RST Instruction In more detail. The breakpoint routine can pnnt register and memory contents or iust wait (e.g .. execute HALT or a conditional Jump dependent on a switch input) until you allow the computer to proceed. If you are not uSing the maskable Interrupt (lNT) or the nonmaskable Interrupt (NMI) In your system. you can use those vectors as externally controlled breakpoints. But remember that the interrupts (including NMI) and RST use the Stack and Stack Pointer to store the return address. Figure 14-1 shows a routine where RST results in an endless loop. You would have to clear this breakpoint with a RESET or Interrupt signal. 

**14-2**

---

<!-- page:554 -->
Figure 14-1. A Simple Breakpoint Routine 

||ORG|lBH|
|---|---|---|
|RST1B|EQU|lBH|
||JR|RST1B
WAIT IN PLACE|

**The simplest method for inserting breakpoints is to replace the first byte of the instruction with a RST instruction or to replace the instruction with a Jump or CALL instruction.** Use of a RST instruction IS preferred on the zao. since It Involves the replacement of only a single byte. whereas a JP or CALL Involves three bytes. The JR instruction IS not sUitable for breakpointlng because you cannot guarantee that the debug software IS within -126 to +129 bytes of the instruction being breakpointed. Multiple-byte Instructions used to Implement breakpoints can cause problems on the zao due to the presence of single-byte instructions. To illustrate this program. examine the program segment shown below: 

|Memory Address|Memory Contents||Instruction||
|---|---|---|---|---|
|(Hex)|(Hex)||(Mnemonic)||
|100|7B||LD|A.E|
|101|87|L1|ADD|A.A|
|102|87|L2:|ADD|AA|

If you wish to set a breakpoint at location 10016 using a 3-byte CALL or JP. the code at locations 10116 and 10216 will also get overlaid by the CALL or JP instruction. This means that the debugger has to be aware that these locations have also been modified. Any transfers of control to L1 or L2 while the breakpoint IS set will produce unexpected results unless the debugger IS designed to catch this case. This added complexity can be avoided by uSing a RST instruction. 

Many monitors have facilities for inserting and removing breakpoints implemented via some type of Jump Instruction. Such breakpoints do not affect the timing of the program until 

**INSERTING BREAKPOINTS** 

the breakpoint IS executed. However. note that this procedure will not work if part or all of the program IS In ROM or PROM. Other monitors Implement breakpoints by actually checking the address lines or the Program Counter In hardware or In software. ThiS method allows breakpOints on addresses In ROM or PROM. but It may affect the timing if the address must be checked In software. A more powerful facility would allow the user to enter an address to which the processor wou Id transfer control. Another possibility would be a return dependent on a switch: 

|RST18|ORG
EQU|18H
18H||
|---|---|---|---|
||PUSH|AF|:SAVE ACCUMULATOR. FLAGS|
|WAITS;|IN|A.(PIODRA)|:GET SWITCH DATA|
||BIT|SW.A|:IS SWITCH CLOSED?|
||JR|NZWAITS|:NO. WAIT UNTIL IT IS|
||POP|AF|:RESTORE ACCUMULATOR. FLAGS|
||RET|||

Remember to re-enable the interrupts if the routine uses an external interrupt input. 

**14-3**

---

<!-- page:555 -->
<!-- Start of picture text -->
Store all registers
in Stack
COUNT  =  Number of
bytes In register =  22
Data POinter  =
Stack Pointer + 20
Store Data POinter
In Stack
Data Pointer ==
Data POinter - 1
Print (Data POinter)
as 2 hex digits
COUNT = COUNT -1
Restore all registers
from Stack
<!-- End of picture text -->

Figure 14-2. Flowchart of Register Dump Program 

**A Register Dump utility on a microcomputer is a program that lists the contents of all the CPU registers.** ThiS Information is usually not directly obtainable. **The following routine will print** 

**the contents of all the registers on the system printer.** if we assume that PRTHEX prints the contents of the Accumulator as two hexadecimal digits. Figure 14-2 IS a flowchart of the program and Figure 14-3 shows a typical result. We assume that the routine IS entered With a CALL instruction that stores the old Program Counter at the top of the Stack. 

**14-4**

---

<!-- page:556 -->
· PLACE ALL CPU REGISTER CONTENTS IN STACK (PC ALREADY ON STACK) 

PUSH AF ;SAVE REGULAR USER REGISTERS PUSH BC PUSH DE PUSH HL PUSH IX ;SAVE INDEX REGISTERS PUSH IY EX AF.AF ;ACCESS AND SAVE PRIMED CPU REGISTERS EXX PUSH AF PUSH BC PUSH DE PUSH HL 

· USE STACK POINTER AS STARTING ADDRESS 

LD HL.O ;GET STACK POINTER ADD HL.SP LD DE.20 ;COMPUTE ORIGINAL STACK POINTER ADD HL.DE PUSH HL ;SAVE ORIGINAL STACK POINTER IN STACK 

· PRINT CONTENTS OF REGISTERS 

- ORDER IS PC(HIGHl.PC(LOWlAF.B.C.D.E.H.L.IX(HIGHl.IX(LOWl.IY(HIGHl. IY (LOWl,A·.F .S·. C'. O' .E'.H· .L' .SP(HIGHl,SP(LOW) 

LD B.22 ;NUMBER OF BYTES = 22 PRNTl DEC HL LD A,(HU :GET A BYTE FROM STACK CALL PRTHEX :AND PRINT IT DJNZ PRNTl 

, RESTORE REGISTERS FROM STACK 

POP HL :POP AND DISCARD ORIGINAL STACK POINTER POP HL ;RESTORE PRIMED CPU REGISTERS POP DE POP BC POP AF EX AF.AF EXX POP IY :RESTORE INDEX REGISTERS POP IX POP HL ;RESTORE REGULAR CPU REGISTERS POP DE POP BC POP AF RET 

**14-5**

---

<!-- page:557 -->
|10|(A)|
|---|---|
|42|(F)|
|07
|(B)
|
|3E|(C)|
|23|(D)|
|01|(E)|
|17|(H)|
|01|(L)|
|D3|(IX)|
|58||
|E2|(lY)|
|A2||
|36|(A')|
|67|(F)|
|E8|(B')|
|11|(C')|
|EB|(D')|
|09|(E')|
|D7|(H')|
|66|(L')|
|68
E2|(STACK POINTER)|

Figure 14-3 Results of a Typical Z80 Register Dump 

**14-6**

---

<!-- page:558 -->
**A Memory Dump is a program that lists the contents of memo-** 

**ry on an output device (such as a printer).** This is a much more efficient way to examine data arrays or entire programs than Just looking at single locations. However. very large memory dumps are not useful (except to supply scrap paper) because of the sheer mass of information that they produce. They may also take a long time to execute on a slow printer. **Small dumps may.** however, **provide the programmer with a reasonable amount of information that can be examined as a unit. Relationships such as regular repetitions of data patterns or offsets of entire arrays may become obvious.** 

A general dump IS often rather difficult to write. The programmer should be careful of the following situations: 

- 1) The size of the memory area exceeds 256 bytes. so that an 8-bit counter will not suffice. 

- 2) The ending location IS an address smaller than the starting location. This can be treated as an error. or simply cause no output. since the user would seldom want to print the entire memory contents In an unusual order. 

Since the speed of the Memory Dump depends on the speed of the output device, the effiCiency of the routine seldom matters. **The following program will ignore cases where the starting address is larger than the ending address. and will handle blocks of any length.** We assume that the starting address is in Register Pair DE and the ending address IS in Register Pair HL. 

. STOP IF ENDING ADDRESS BEFORE STARTING ADDRESS 

|AND|A|:CLEAR CARRY|
|---|---|---|
|SBC|HL,DE|:IS ENDING ADDRESS BEFORE STARTING?|
|JR|C.DONE|:YES. DO NOT DUMP ANYTHING|
|XCHG||:GET STARTING ADDRESS INTO HL|
|INC|DE|:COUNT = NUMBER OF LOCATIONS TO BE
DUMPED|

###### PRINT CONTENTS OF LOCATIONS 

|DUMP:|LD|A.(HLl|:GET CONTENTS OF A LOCATION|
|---|---|---|---|
||CALL|PRTHEX|:AND PRINT IT|
||INC|HL||
||DEC|DE||
||LD|A.E|:ALL LOCATIONS DUMPED?|
||OR|o||
||JR|NZ,DUMP|:NO. CONTINUE DUMPING|
|DONE:|HALT|||

Note that the onlY 16-blt Subtract instruction IS SSC. which subtracts the contents of a register pair and the Carry from Register Pair HL. SBC. like other Subtract Instruclions, sets the Carry if a borrow is required (contrary to what some Z80 manuals say). 

**Figure 14-4 shows the output from a dump of memory locations 1000 to 101F.** 

**14-7**

---

<!-- page:559 -->
|23|IF|60|54|37|28|3E|00|
|---|---|---|---|---|---|---|---|
|6E|42|38|17|59|44|98|37|
|47|36|23|81|El|FF|FF|5A|
|34|ED|BC|AF|FE|FF|27|02|

Figure 14-4. Results of a Typical Memory Dump 

This routine correctly handles the case In which the starting and ending locations are the same (try It I). You will have to Interpret the results carefully if the dump area includes the Stack. since the dump subroutine itself uses the Stack. PRTHEX may also change memory and Stack locations. 

In a memory dump. the data can be displayed In a number of different ways. Common forms are ASCII characters or pairs of hexadeCimal digits for 8-bit values and four hexadecimal digits for 16-blt values. The format should be chosen based on the Intended use of the dump. It is almost always easier to Interpret an oblect code dump if It IS displayed In hexadeCimal form rather than ASCII form. 

A common and useful dump format is illustrated here: 

1000546865206475 6D 70 The dump 

Each line consists of three parts. The line starts With the hexadeCimal address of the first byte displayed on the line. Following the address are eight or sixteen bytes displayed In hexadecimal form. Last IS the ASCII representation of the same eight or SIXteen bytes. Try rewriting the memory dump program so that it will print the address and the ASCII characters as well as the hexadeCimal form of the memory contents. 

###### MORE ADVANCED DEBUGGING TOOLS
**The more advanced debugging tools that are most widely used are:** 

- **Similar programs to check software** 

- **Logic analyzers to check signals and timing** 

Many Variations of both these tools eXiSt. and we shall discuss only the standard features. 

**The simulator** is the computerized eqUivalent of the pencil-andpaper computer. It **is a computer program that goes through the operating cycle of another computer. keeping track of the con-** 

**tents of all the registers, flags, and memory locations.** We could. of course. do thiS by hand. but It would require a large amount of effort and close attentIOn to the exact effects of each instruction. The slmu lator program never gets tired or confused. forgets an instruction or register. or runs out of paper. 

Most Simulators are large FORTRAN programs. They can be purchased or used on the time-sharing serVices. The Z80 Simulator IS available In several versions from different sources. 

**14-8**

---

<!-- page:560 -->
###### Typical simulator features are:
- 1) A breakpoint facility. Usually. breakpoints can be set after a particular number of cycles have been executed. when a memory location or one of a set of memory locations is referenced. when the contents of a location or one of a set of locations are altered. or on other conditions. 

- 2) Register and memory dump facilities that can display the values of memory locations. registers. and I/O ports. 

- 3) A trace facility that will print the contents of particular registers or memory locations whenever the program changes or uses them. 

- 4) A load facility that allows you to set values initially or change them dUring the simulation. 

Some simulators can also simulate Input/output. Interrupts. and even DMA. 

**The simulator has many advantages:** 

- 1) It can provide a complete deSCription of the status of the computer. since the Simulator program is not restricted by Pin limitations or other characteristics of the underlYing circuitry. 

- 2) It can proVide breakpoints. dumps. traces. and other facilities. Without using any of the processor's memory space or control system. These facilities will therefore not Interfere with the user program. 

- 3) Programs. starting POints. and other conditions are easy to change. 

- 4) All the facilities of a large computer. including peripherals and software. are available to the microprocessor deSigner. 

**On the other hand, the simulator is limited by its software base and its separation from the real microcomputer. The major limitations are:** 

- 1) The Simulator cannot help With timing problems. since it operates far more slowly than real time and does not model actual hardware or Interfaces. 

- 2) The simulator cannot fully model the input/output section. 

- 3) The Simulator is usually qUite slow. Reproducing one second of actual processor time may require hours of computer time. Using the simulator can be qUite expensive. 

**The simulator represents the software side of debugging; it has the typical advantages and limitations of a wholly software-based approach. The simulator can provide insight into program logic and other software problems, but cannot help with timing, I/O, and other hardware problems.** 

**The logic or microprocessor analyzer is the hardware solution to debugging. Basically, the analyzer is the parallel digital version of the standard oscilloscope.** The analyzer displays information In binary. hexadecimal or mnemonic form on a CRT. and has a variety of triggering events. thresholds. and Inputs. Most analyzers also have a memory so that they can display the past contents of the busses. 

The standard procedure IS to set a triggering event. such as the occurrence of a particular address on the Address Bus or instruction on the Data Bus. For example. one might trigger the analyzer if the microcomputer tries to store data in a particular address or execute an Input or output Instruction. One may then look at the sequence of events that preceded the breakpOint. **Common problems you can find in this way include short noise spikes (or glitches). incorrect signal sequences. overlapping wave-forms. and other timing or signaling errors. Of course, a software simulator could not be used to diagnose those errors any more than a logic analyzer could conveniently be used to find errors in program logic.** 

**14-9**

---

<!-- page:561 -->
###### Logic analyzers vary in many respects. Some of these are:
- 1) Number of Input lines. At least 24 are necessary to monitor an 8-blt Data Bus and a 16-blt Address Bus. Still more are necessary for control signals. clocks. and other Important inputs. 

**IMPORTANT FEATURES OF LOGIC ANALYZERS** 

- 21 Amount of memory. Each previous state that IS saved will occupy several bytes. 

- 3) Maximum frequency. It must be several MHz to handle the fastest processors. 

- 4) Minimum signal width (important for catching glitches), 

- 51 Type and number of triggering events allowed. Important features are pre- and post-trigger delays; these allow the user to display events occurring before or after the trigger event. 

- 6) Methods of connecting to the microcomputer. This may require a rather complex Interface. 

- 7} Number of display channels. 

- 8) Binary. hexadecimal or mnemonic displays. 

- 9) Display formats. 

- 10) Signal hold time requirements. 

- 111 Probe capacitance. 

- 12) Single or dual thresholds 

All of these factors are Important In comparing different logic and microprocessor analyzers. since these instruments are new and unstandardized. A tremendous variety of products IS already _available_ and this variety will become even greater In the future. 

**Logic analyzers,** of course. **are necessary only for systems with complex timing. Simple applications with low-speed peripherals have few hardware problems that a designer cannot handle with a standard oscilloscope.** 

###### DEBUGGING WITH CHECKLISTS
The designer cannot possibly check an entire program by hand; however. there are certain trouble spots that the designer can easily check. **You can use systematic hand checking to find a large number of errors without resorting to any debugging tools.** 

**The question is where to place the effort. The answer is on points that can be handled with either a yes-no answer or with a simple arithmetic calculation.** Do not try to do complex arithmetic. follow all the flags. or try _every_ conceivable case. limit 

**WHAT TO INCLUDE IN CHECKLIST** 

your hand checking to matters that can be settled easily. _Leave_ the complex problems to be solved With the aid of debugging tools. But proceed systematically: build your checklist. and make sure that the program performs the basIc operations correctly. 

**The first step is to compare the flowchart or other program documentation with the actual code.** Make sure that everything that appears in one also appears in the other. A simple checklist will do the lob. It is easy to completely omit a branch or a processing section. 

**Next concentrate on the program loops.** Make sure that all registers and memory locations used inSide the loops are initialized correctly. This is a common source of errors; once again. a simple checklist will suffice. 

**Now look at each conditional branch.** Select a sample case that should produce a branch and one that should not: try both of them. Is the branch correct or reversed? If the branch Involves checking whether a number IS _above_ or below a threShold. try the equality case. Does the correct branch occur? Make sure that your chOice IS consistent with the problem definllion. 

**14-10**

---

<!-- page:562 -->
**Look at the loops as a whole.** Try the tirst and last Iterations by hand: these are often troublesome special cases. What happens if the number ot Iterations IS zero; I.e., there IS no data or the table has no elements? Does the program tall through correctly? Programs often will perform one Iteration unnecessarily. or. even worse. decrement counters past zero before checking them. 

**Check off everything down to the last statement. Don't assume (hopefully) that the first error is the only cine in the program. Hand checking will allow you to get the maximum benefit from debugging runs, since you will get rid of many simple errors ahead of time.** 

A quick review of the hand checking questions: 

- 1) Is every element of the program deSign In the program (and vice versa for documentation purposes)? 

<!-- Start of picture text -->
HAND
CHECKING
QUESTIONS
<!-- End of picture text -->

- 2) Are all registers and memory locations used inside loops inItialized before they are used? 

- 3) Are all conditional branches correct? 

- 4) Do all loops start and end properly? 

- 5) Are equality cases handled correctly? 

- 6) Are triVial cases handled correctly? 

###### LOOKING FOR ERRORS
**Of course, despite all these precautions (or if you skip over some of them), programs often still don't work. The designer is left with the problem of how to find the mistakes. The hand checklist provides a starting place if you didn't use it earlier; some of the errors that you may not have eliminated are:** 

- 1) **Failure to initialize variables such as counters, pointers, sums, etc.** Do not assume that registers. memory locations. or flags necessarily contain zero before they are used. 

- 2) **Inverting the logic of a conditional jump,** such as uSing Jump on Carry when you mean Jump on Not Carry. Remember the effects of a comparison or subtraction (A IS the contents of the Accumulator. M the contents of the register or memory location): 

Zero flag 1 if A =M o if A ~M Carry flag 1 if A < M o if A ~ M 

Note particularly that Carry = 0 if A = M. (the equality case). So. Jump on Carry means Jump if A < M. and Jump on Not Carry means lump if A 2:: M. If you want the equality case on the other Side. try either reversing the roles of A and M or adding 1 to M. For example. if you want a IU mp if A ~ 10. use: 

CP 10 JR NC.ADDR 

If. on the other hand. you want a lump It A > 10. use: 

CP 11 JR NC.ADDR 

- 3) **Updating the counters and pointers in the wrong place or not at all.** Be sure that there are no paths through a loop that either skip or repeat the updating instructions. 

**14-11**

---

<!-- page:563 -->
- 4) **Failure to fall through correctly in trivial cases** such as no data In a buffer. no tests to be run, or no entnes In a transaction. Do not assume that such cases will never occur unless the program specifically eliminates them. 

###### Other problems to watch for are:
- 5) **Reversing the order of operands.** Remember that the LD instruction moves the second operand into the first operand, For example, LD B,A moves the contents of A to B, not the other way around. 

- 6) **Changing condition flags before you use them.** 

Remember that INC and DEC, when applied to a single register or memory location, affect all the flags except Carry. Remember also that POP AF and EX AF.AF' affect all the flags, and that Logical instructions clear the Carry. 

- 7) **Failing to change condition flags when you intend to.** 

The Zero and Sign flags may not represent the current state of the Accumulator. since many Instructions (particularly LD) do not change the flags. Note that Incremenling or decrementing register pairs (for example, INC HL or DEC BC) and complementing the Accumulator (CPU affect no flags at all. 

- 8) **Confusing values and addresses.** 

Remember that LD HL.l000H loads HL with the number 1000 (hex) while LD HL.(1000H) loads HL with the contents of memory locations 1000 and 1001. A similar distinction applies to LD ACOUNT and LD A.(COUNT). 

- 9) **Accidentally reinitializing a register or memory location.** Make sure that no Jump Instructions transfer control back to initialization statements. 

- 10) **Confusing numbers and characters.** 

Remember that the ASCII and EBCDIC representations of digits differ from the digits themselves. For example, ASCII 7 IS hex 37. whereas hex 07 IS the ASCII BELL character. 

- 111 **Confusing binary and decimal numbers.** 

Remember that the BCD representation of a number differs from its binary representation. For example, BCD 36. when treated as a simple hexadecimal constant. is ·equlvalent to 54 deCimal (try itl. 

- 12) **Reversing the order in subtraction. Be careful also with other operations (like division) that do not commute.** Remember that SUB and CP produce A-M. not M-A. 

- 13) **Ignoring the effects of subroutines and macros.** 

Don't assume that calls to subroutines or invocations of macros will not change flags. registers, or memory locations. Be sure of exactly what effects subroutines or macros have. Note that It IS very Important to document these effects so that the user can determine them without gOing through the entire listing. 

- 141 **Using the Shift instructions improperly.** 

Remember the precise effects of RLC, RL, RRC. RR. SLA. SRA. and SRL. They are all 1-blt shifts. SLA and SRL both clear the empty bit. SRA preserves the sign (most significant bill by extending It to the nght. RLC and RRC are circular shifts that do not Include the Carry In the circular register; RL and RR are circular shifts that Include the Carry. Remember that these instructions affect all the flags, even if they are applied to the data in a memory location. Note, however. that the oneword shifts RLCA, RLA. RRCA, and RRA affect only the Carry. 

**14-12**

---

<!-- page:564 -->
###### 15) **Counting the length of an array incorrectly.** 

Remember that there are five (not fourl memory locations Included In addresses 0100 through 0104. inclusive. 

###### 16) **Confusing registers and register pairs.** 

Remember that the CPU registers and register pairs are physically the same. You can use them singly for 8-bll data or in pairs for addresses or 16-bll data. but not both at the same time. Note that INC HL actually Increments L. affecting H only if L IS incremented to zero. 

17) **Confusing 8- and 16-bit registers.** 

The Accumulator and other CPU registers are eight bits long. while the index registers. Program Counter. Stack POinter. and register pairs are 16 bits long. You cannot transfer the contents of a 16-blt register to an 8-bit register or vice versa. 

- 18) **Forgetting that 16-bit numbers or addresses occupy two memory locations.** 

LD HL,(40H) loads Register Pair HL with the contents of memory locations 0040 and 0041. Similarly. PUSH DE stores Register Pair DE In two Stack locations. Also remember that the Z80 stores all2-byte quantities in low-order/hlgh-order format. For example. LD (40Hl.HL will store the contents of Register L in location 0040 and the contents of Register H in location 0041. 

19) **Confusing the Stack and the Stack Pointer.** 

DEC. INC. and LD affect the Stack POinter. not the contents of the Stack. PUSH and POP transfer data to or from the Stack. Remember that CALL. RET. RETI. RETN. and RST also use the Stack to save or restore the Program Counter. The response to an interrupt always involves saving the old Program Counter in the Stack even if no explicit instruction IS obtained externally (as In responding to NMI or to INT In Interrupt modes 1 or 2). Note that such instructions as EX (SPl.HL do not affect the Stack POinter: they exchange the top two memory locations in the Stack With the contents of a register pair or Index register. but leave the Stack length unchanged. 

- 20) **Forgetting to initialize the Stack Pointer.** 

Remember that you must place the proper memory address Into the Stack POinter before calling any subroutines or performing any Stack operations. 

- 21) **Changing a register or memory location before using it.** 

Remember that LD changes the contents of the destination (but not the source). Be careful of instructions that Implicitly use certain registers - for example. DJNZ decrements Register B: LDI. LDIR. LDD. LDDR. CPI. CPIR. CPO. and CPDR all decrement the Byte Counter In Register Pair BC and Increment or decrement Register Pair HL. LDI. LDIR. LDD. and LDDR also increment or decrement Register Pair DE. IN!. INIR. IND. INDR. OUT I. OUTIR. aUTO. and OTOR all decrement Register B and Increment or decrement Register Pair HL. 

###### 22) **Forgetting to transfer control past sections of the program that should not be executed in particular situations.** 

Remember that the computer will proceed sequentially through the program memory unless specifically ordered to do otherWise. 

**14-13**

---

<!-- page:565 -->
**DEBUGGING INTERRUPTDRIVEN PROGRAMS** 

**Interrupt-driven programs are particularly difficult to debug. DEBUGGING since errors may occur randomly.** If. for example. the program **INTERRUPT-** enables the Interrupts a few instructions too earlv. an error will oc- **DRIVEN** cur only if an interrupt is received while the program is executing **PROGRAMS** those few instructions. **In fact you can usually assume that randomly occurring errors are caused by the interrupt system.**<sup>**2**</sup> **Typical errors in interrupt-driven programs are:** 

- 1) **Forgetting to re-enable interrupts after accepting one and servicing it.** The processor disables the interrupt system automatically on RESET or on acceptIng an Interrupt. Be sure that no possible sequences fail to re-enable the Interrupt system. Remember that. in addition to re-enabling interrupts. the program often has to perform some action to cause the interrupting Signal to be reset. If this IS not done. It will appear as if the interrupting device is constantly requesting service. 

- 2) **Using the Accumulator before saving it;** I.e" PUSH AF must precede any Input or output operations thal,involve the Accumulator. 

- 3) **Forgetting to save and restore the Accumulator and flags** (Register Pair AFI. 

- 4) **Restoring registers in the wrong order.** 

   - If the order In which thev were saved was: 

PUSH AF PUSH BC PUSH DE PUSH HL 

the order of restoration should be: 

POP HL POP DE POP BC POP AF 

- 5) **Enabling interrupts before establishing all the necessary conditions** such as priority. flags. PIO and SIO configurations. pOinters. counters. etc. A checklist can aid here. 

- 6) **Leaving results in registers and destroying them in the restoration process.** As noted earlier. registers should not be used to pass Information between the regular program and the Interrupt service routines. 

- 7) **Forgetting that RST (and NMII leaves an address in the Stack whether you use it or not.** 

You may have to re-Inltlalize or update the Stack POinter. 

- 8) **Not disabling the interrupt during multi-word transfers or instruction sequences.** 

Watch particularly for situations where the Interrupt service routine may use the same memory locations that the program IS uSing. 

**Hopefully. these lists will at least give you some ideas as to where to look for errors. Unfortunately. even the most systematic debugging can still leave some truly puzzling problems. particularly when interrupts are involved.**<sup>**3**</sup> 

**14-14**

---

<!-- page:566 -->
<!-- Start of picture text -->
Data ={40l
Yes
Result = (SSEG Result =0
+ Data)
(41) = Result
<!-- End of picture text -->

Figure 14-5. Flowchart of Decimal to Seven-Segment Conversion 

**14-15**

---

<!-- page:567 -->
###### Debugging Example 1: Decimal to Seven-Segment Conversion
The program converts a decimal number In memory location 0040 **DEBUGGING** to a seven-segment code In memory location 0041 It blanks the **A CODE** display if memory location 0040 does not contain a decimal num- **CONVERSION** ber **PROGRAM** 

**Initial Program** (from flowchart In Figure 14-5): 

LD A,40H GET DATA CP 9 :IS DATA A DECIMAL DIGIT? JR C,DONE :NO, KEEP ERROR CODE LD HL.{SSEG) :GET **BASE** ADDRESS OF 7-SEGMENT TABLE LD D,A ADD HLDE :FIND ELEMENT BY INDEXING LD A,(HL) :GET 7-SEGMENT CODE FROM TABLE DONE. LD (41H),A :SAVE 7-SEGMENT CODE OR ERROR CODE HALT SSEG. DEFB 3FH DEFB 06H DEFB 5BH DEFB 4FH DEFB 66H DEFB 6DH DEFB 7DH DEFB 07H DEFB 7DH DEFB 6FH 

USing the checklist procedure. we were able to find the follOWing errors: 

1) The block that cleared Result had been omitted. 2) The conditional branch was Incorrect. 

For example. if the data IS zero. CP 9 sets the Carry, since 0 < 9. However, the lump on the opposite condition (;.e" JR NC.DONEl still did not produce the correct result. Now the program handles the equality case Incorrectly since. if the data IS 9. CP 9 clears the Carry and causes a lump. The correct version IS: 

CP 10 ;IS DATA A DECIMAL DIGIT? JR NC.DONE NO, KEEP ERROR CODE 

**14-16**

---

<!-- page:568 -->
###### Second Program:
||LD|B.O|:GET ERROR CODE TO BLANK DISPLAY|
|---|---|---|---|
||LD|AAOH|:GET DATA|
||CP|10|:IS DATA A DECIMAL DIGIT?|
||JR|NC.DONE|:NO. KEEP ERROR CODE|
||LD|HL.(SSEG)|:GET BASE ADDRESS OF 7-SEGMENT TABLE|
||LD|D.A||
||ADD|HL.DE|:FIND ELEMENT BY INDEXING|
||LD|A.(HLI|:GET 7-SEGMENT CODE FROM TABLE|
|DONE:|LD
HALT|(41Hl.A|:SAVE 7-SEGMENT CODE OR ERROR CODE|
|SSEG.|DEFB|3FH||
||DEFB|06H||
||DEFB|5BH||
||DEFB|4FH||
||DEFB|66H||
||DEFB|6DH||
||DEFB|7DH||
||DEFB|07H||
||DEFB|7DH||
||DEFB|6FH||

This version was hand checked successfully. 

Since the program was simple. the next stage was to sing fe-step through It with read data. The data selected for the tnals was: 

o (the smallest numbed 9 (the largest numbed 10 (a border case) 6B (hex) (random) 

The first tnal was with zero In location 0040 (hex). The first error was obvIOus - LD AAOH loaded the number 40 Into A. not the contents of memory location 0040. The correct instruction was LD A(40Hl. After this correction was made. the program moved along with no apparent errors until It tried to execute the LD A.(HLI instruction. 

The contents of the Address Bus dunng the data fetch was 0647. an address that did not even eXist In the microcomputer. Clearly. something had gone wrong. 

It was now time for some more hand-checking Since we knew that JR NC.DONE was correct. the error was beyond that Instruction but before LD A(HLI. A haf)d check showed: 

- 1) LD HL. (SSEG) places 3F (hex) Into Land 06 (hex) Into H. 

   - ThiS is clearly wrong. We want LD. HL.SSEG. not LD HL.{SSEG). That IS. we want the address SSEG. not the contents of that address. to be loaded Into Register Pair HL 

- 2) LD D.A places 0 Into Register D. ThiS IS wrong - the data should be placed Into E. since we want to add It to the least significant bits of the table address. In fact. an instruction should clear Register D. since the erroneous program was not initializing or changing the other half of Register Pair DE at all. 

**14-17**

---

<!-- page:569 -->
###### Third Program:
||LD|B,O|:GET ERROR CODE TO BLANK DISPLAY|
|---|---|---|---|
||LD|A,(40HI|:GET DATA|
||CP
|10|:IS DATA A DECIMAL DIGIT?|
||JR|NCDONE|:NO, KEEP ERROR CODE|
||LD|HL,SSEG
|:GET BASE ADDRESS OF 7-SEGMENT TABLE|
||LD|E.A||
||LD|0,0|:USE DATA AS 16-BIT INDEX|
||ADD|HL,DE
|:FIND ELEMENT BY INDEXING|
||LD|A,(HU|:GET 7-SEGMENT CODE FROM TABLE|
|DONE.|LD
HALT|(41HLA|:SAVE 7-SEGMENT CODE OR ERROR CODE|
|SSEG.|DEFB|3FH||
||DEFB|06H||
||DEFB|5BH||
||DEFB|4FH||
||DEFB|66H||
||DEFB|6DH||
||DEFB|7DH||
||DEFB|07H||
||DEFB|7DH||
||DEFB|6FH||

This program produced the following results: 

|Data
Result
00
3F
09
6F
OA
OA
68
68|
|---|

The program was not clearing the reSUlt if the data was Invalid, I.e., greater than 9. The program never used the blank code In Register B. Since the program was Simple, It could be tested for all the decimal digits. The results were: 

|Data
Result
o
3F
1
06
2
5B
3
4F
4
69
5
6D
6
7D
7
07
8
70
9
6F|
|---|

Note that the result lor number 8 IS wrong - It should be 7F Since everything else IS correct the error IS almost surely In the table. In fact. entry 8 In the table had been mlscopled. 

**14-18**

---

<!-- page:570 -->
**The final program is:** 

###### DECIMAL TO 7-SEGMENT CONVERSION 

||LD|B.O|GET ERROR CODE TO BLANK DISPLAY|
|---|---|---|---|
||LD|A.(40HI|:GET DATA|
||CP
|10|.IS DATA A DECIMAL DIGIT?|
||JR|NC.DONE|:NO. KEEP ERROR CODE|
||LD|HL.SSEG|:GET BASE ADDRESS OF 7-SEGMENT TABLE|
||LD|E.A||
||LD|D.O|:USE DATA AS 16-BIT INDEX|
||ADD|HL.DE|:FIND ELEMENT BY INDEXING|
||LD|B.(HU|GET 7-SEGMENT CODE FROM TABLE|
|DONE:|LD|A.B||
||LD
HALT|(41HI.A|:SAVE 7-SEGMENT CODE OR ERROR CODE|
|SSEG.|DEFB|3FH||
||DEFB|06H||
||DEFB|5BH||
||DEFB|4FH||
||DEFB|66H||
||DEFB|6DH||
||DEFB|7DH||
||DEFB|07H||
||DEFB|7FH||
||DEFB|6FH||

**The errors encountered in this program are typical of the ones that zao assembly language programmers should anticipate. They include:** 

- 1) Failing to initialize registers or memory locations. 

- 2) Inverting the logic on conditional branches. 

- 3) Branching Incorrectly In the case In which the operands are equal. 

- 4) Confusing Immediate and direct addressing. I.e. data and addresses. 

- 51 Failing to distinguish between 8-blt data and 16-blt addresses. 

- 61 Branching to the wrong place so that one path through the program IS Incorrect 

- 7) COPYing lists of numbers (or instructions) Incorrectly. 

Note that straightforward instructions like ADD. SUB. AND. etc. seldom produce any problems. One particularly annoYing error that you should watch for IS reversing the operands on LD instructIOns. Many of these errors can be eliminated through the use oi a low-level system programming language like PLZ/ASM4 

**14-19**

---

<!-- page:571 -->
<!-- Start of picture text -->
Interchange flag = 1
Count = U,"gt~
of Array
Pointer =  Start
of Array
Interchange (Pointed
(Pointer + 1)
Interchenge fleg = 0
POinter = Pointer +
Count = Count - 1
<!-- End of picture text -->

Figure 14-6. Flowchart of Sort Program 

**14-20**

---

<!-- page:572 -->
###### Debugging Example 2: Sort into Decreasing Order
The program sorts an array of unsigned 8-blt binary numbers Into decreasing order. The array begins In memory location 0041 and ItS length IS In memory location 0040. 

**DEBUGGING** A SORT **PROGRAM** 

**Initial Program** (from flowchart In Figure 14-6): 

||LD
LD
LD|C.O
A.(40H)
C.A|:CLEAR INTERCHANGE FLAG
:COUNT = LENGTH OF ARRAY|
|---|---|---|---|
||LD|HL,41H|:POINT TO START OF ARRAY|
|PASS1|LD
INC|A.(HL)
HL|:GET ELEMENT FROM ARRAY|
||CP|(HL)|:IS IT LESS THAN NEXT ELEMENT?|
||JR|C.CNT|:NO. NO INTERCHANGE NECESSARY|
||LD
INC|(HL).A
HL|YES. INTERCHANGE ELEMENTS|
|CNT|DJNZ|PASS1||
||DEC
JR
HALT|C
NZ.PASS1|:WAS INTERCHANGE FLAG SET?
YES. DO ANOTHER PASS|

The hand check shows that all the blocks In the flowchart have been Implemented In the program and that all the registers have been initialized. The conditional branches must be examined carefully. The instruction JR C.CNT must force a branch if the new value IS less than or equal to the old value. Note that the equality case must not result in an interchange. since this will create an endless loop with the two equal elements being sWitched back and forth. 

Try an example: 

CP (HL) results In the calculatIOn of 30-37 The Carry IS set to one. This example should result In an interchange but does not. 

JR NC.CNT will proVide the proper branch In this case. If the two numbers are equal. the comparison will clear the Carry and JR NC.CNT is again correct. 

How about JR NZ.SORT at the end of the program? If there are any elements out of order. the interchange flag will be one. so the branch IS wrong. It should be JR Z.SORT. Now let's hand check the first Iteration of the program. The initialization results In the following values: 

The effects of the loop instructions are: 

LD A.(HL) :A = (0041) INC HL :HL = 0042 CP (HL) :(0041 )-(0042) JR NC.CNT LD (HU.A :(0042) = (0041) INC HL :HL = 0043 CNT DJNZ PASS1 ;B = COUNT-1 

**14-21**

---

<!-- page:573 -->
Note that we have already checked the Conditional Jump instructions. Clearly the logic is Incorrect. If the first two numbers are out of order, the results after the first Iteration should be: 

Instead, they are: 

The error in HL IS easy to correct. The second INC HL is unnecessary and should be omitted. The Interchange requires a bit more care and a temporary register, Le., 

|LD|D,(HL)|
|---|---|
|LD|(HL),A|
|DEC|HL|
|LD|(HL),D|
|INC|HL|

An Interchange always requires a temporary storage place in which one number can be saved while the other one IS being transferred. 

**14-22**

---

<!-- page:574 -->
**All of these changes require a new copy of the program. i.e.•** 

||LD|C.O|:CLEAR INTERCHANGE FLAG|
|---|---|---|---|
||LD
LD|A (40H)
C.A|;COUNT = LENGTH OF ARRAY|
||LD|HL,41 H|;POINT TO START OF ARRAY|
|PASS1:|LD
INC|A(HL)
HL|:GET ELEMENT FROM ARRAY|
||CP|(HU|:IS IT LESS THAN NEXT ELEMENT?|
||JR|NC.CNT|;NO. NO INTERCHANGE NECESSARY|
||LD|D.(HU|:YES. INTERCHANGE ELEMENTS|
||LD|(HL).A||
||DEC|HL||
||LD|(HL).D||
||INC|HL||
|CNT|DJNZ|PASS1||
||DEC|C|:WAS INTERCHANGE FLAG SET?|
||JR
HALT|NZ.PASS1|:YES. DO ANOTHER PASS|

How about the last iteration? Let's say that there are three elements: 

(0040) 03 (0041) 02 (0042) 04 (0043) 06 

Each time through. the program Increments Register Pair HL by one. So. at the start of the third Iteration. 

(HL) = 0041 + 2 = 0043 

The effects of the loop instructions are: 

LD A.(HL) :A = (0043) INC HL ;HL =0044 CP (HL) ;(0043)-(0044) 

ThiS IS incorrect the program has tned to move beyond the end of the data. The previous Iteration should. In fact. have been the last one. since the number of pairs IS one less than the number of elements. The correction IS to reduce the number of Iterations by one: thiS can be accomplished by plaCing DEC B after LD A.(40H). 

**How about the trivial cases? What happens if the array contains no elements at all. or only one element? The answer is that the program does not work correctly and may change a whole block of data improperly and without any warning (try itO. The corrections to handle the trivial cases are simple but essential; the cost is only a few bytes of memory to avoid problems that could be very difficult to solve later.** 

**14-23**

---

<!-- page:575 -->
###### The new program is:
||LD|C.O|CLEAR INTERCHANGE FLAG|
|---|---|---|---|
||LD
CP|A.(40H)
2|COUNT = LENGTH OF ARRAY
DOES ARRAY HAVE 2 OR MORE ELEMENTS?|
||JR|C.DONE|;NO, NO ACTION NECESSARY|
||LD|B.A||
||DEC|B|:NUMBER OF PAIRS = COUNT-1|
||LD|HL.41 H|;POINT TO START OF ARRAY|
|PASS1|LD
INC|A.(HU
HL|:GET ELEMENT FROM ARRAY|
||CP|(HU|;IS IT LESS THAN NEXT ELEMENT?|
||JR|NC.CNT|:NO, NO INTERCHANGE NECESSARY|
||LD|D.(HU|;YES. INTERCHANGE ELEMENTS|
||LD|(HU.A||
||DEC|HL||
||LD|(HU.D||
||INC|HL||
|CNT|DJNZ|PASS1||
||DEC
JR
HALT|C
NZ.PASS1|:WAS INTERCHANGE FLAG SET?
:YES, DO ANOTHER PASS|

Now It'S time to check the program on the computer or on the Simulator. A simple set of data IS: 

ThiS set consists of two elements In the wrong order. The program should take two passes. The first pass should rearrange the elements. producing: 

The second pass should complete the operation and produce: 

C = 00 

ThiS program IS rather long for single stepping, so we'll use breakpoints Instead. Each breakpoint will halt the computer and pnnt the contents of all the registers. The breakPOints will come: 

- 1) After LD HL,41 H to check the initialization. 

- 2) After CP (HU to check the companson. 

- 3) After the second INC HL (i.e.. lust before the label CNT) to check the Interchange. 

- 4) After DEC C to check the completion of a pass through the array. The contents oj the registers after the first breakpoint were: 

|Register
Contents|
|---|
|A
B
C
02
01
00|
|H
L
00
41|

These are all correct. so the program is performing the initialization correctly In thiS case. 

**14-24**

---

<!-- page:576 -->
The results at the second breakpoint were: 

|Register|Contents|
|---|---|
|A|00|
|B|01|
|C|00|
|H|00|
|L|**42**|
|CARRY|1|

These results are also correct. The results at the third breakpOint were: 

|Register
|Contents|
|---|---|
|A|00|
|B|01|
|C|00|
|o|01|
|H|00|
|L|**42**|

Checking memory showed: 

(0041) = 01 (0042) = 00 

The results at the fourth breakpoint were: 

|Register|Contents|
|---|---|
|A|00|
|B|01|
|C|00|
|o|01|
|H|00|
|L|**42**|

Here. Register C does not contain the correct value - it should have been set to one to Indicate that an Interchange had occurred. In fact. a look at the program shows that no instruction ever changes C to mark the Interchange. The correction IS to place the instruction LD C.l after JR NC.CNT 

Now the procedure IS to load Register C With the correct value and continue. The second Iteration of the second breakpOint gives: 

|Register|Contents|
|---|---|
|A|00|
|B|00|
|C|00|
|H|00|
|L|43|
|CARRY|1|

Clearly the program has proceeded Incorrectly Without relnltlalizing the registers (particularly HL). The conditional Jump that depends on the Interchange flag should transfer control all the way back to the start of the program. not to the label PASS1. 

**14-25**

---

<!-- page:577 -->
###### The final version of the program is:
|SORT|LD
LD|C.O
A.(40H)|;CLEAR INTERCHANGE FLAG
;COUNT = LENGTH OF ARRAY|
|---|---|---|---|
||CP|2|;DOES ARRAY HAVE 2 OR MORE ELEMENTS?|
||JR|C.DONE|;NO. NO ACTION NECESSARY|
||LD|B.A||
||DEC|B|;NUMBER OF PAIRS = COUNT-1|
||LD|HL,41 H|;POINT TO START OF ARRAY|
|PASS1|LD
INC|A.(HU
HL|;GET ELEMENT FROM ARRAY|
||CP|(HU|;IS IT LESS THAN NEXT ELEMENT?|
||JR|NC.CNT
|;NO. NO INTERCHANGE NECESSARY|
||LD|_c:,_|;YES. SET INTERCHANGE FLAG|
||LD|D.(HU|;INTERCHANGE ELEMENTS|
||LD|(HU.A||
||DEC
LD|HL
(HU.D||
||INC|HL||
|CNT|DJNZ
DEC
JR
HALT|PASS1
C
NZ.SORT|;WAS INTERCHANGE FLAG SET?
;YES. DO ANOTHER PASS|

Clearly we cannot check all the possible Input values for this program. Two other simple sets of data for debugging purposes are; 

1) Two equal elements 

(0040) 02 (0041) 00 (0042) 00 decreasing order (0040) 02 (0041) 01 (0042) 00 

2) Two elements already In decreasing order 

**14-26**

---

<!-- page:578 -->
###### INTRODUCTION TO TESTING
**Program testing is closely related to program debugging. Surely some of the test cases will be the same as the test data used for debugging, such as:** 

**USING TEST CASES FROM DEBUGGING** 

- **Trivial cases such as no data or a single element Special cases that the program singles out for some reason Simple examples that exercise particular parts of the program** 

**In the case of the decimal to seven-segment conversion program, these cases cover all the possible situations.** The test data consists of: 

- The numbers 0 through 9 

- The boundary case 10 

- The random case 68 

The program does not distinguish any other cases. **Here debugging and testing are virtually the same.** 

**In the sorting program, the problem is more difficult.** The number of elements could range from 0 to 255. and each of the elements could lie anywhere In that range. The number of possible cases IS therefore enormous. Furthermore. the program IS moderately complex. How do we select test data that will give us a degree of confidence in that program? **Here testing requires some design decisions.** The testing problem is particularly difficult if the program depends on sequences of real-time data. How do we select the data. generate It. and present It to the microcomputer in a realistic manner? 

**Most of the tools mentioned earlier for debugging are helpful in testing also. Logic or microprocessor analyzers can help check the hardware; simulators can help check the software. Other tools can also be of assistance, e.g.,** 

- 1) **I/O simulations** that can simulate a variety of devices from a single Input and a single output device. 

- 2) **In-circuit emulators** that allow you to attach the prototype to a development system or control panel and test It. 

- 3) **ROM simulators** that have the flexibility of a RAM but the timing of the particular ROM or PROM that will be used in the final system. 

- 4) **Real-time operating systems** that can provide Inputs or interrupts at specific times (or perhaps randomly) and mark the occurrence of outputs. Real-time breakPOints and traces may also be included. 

- 5) **Emulations** (often on micro programmable computers) that may provide real-time execution speed and programmable 1/0.<sup>5</sup> 

- 6) **Interlaces** that allow another computer to control the I/O system and test the microcomputer program. 

- 7) **Testing programs** that check each branch In a program for logical errors. 

- 8) **Test generation programs** that can generate random data or other distributions. Formal testing theorems eXIst. but they are usually applicable only to very short programs. 

**You must be careful that the test equipment does not invalidate the test by modifying the environment. Often, test equipment may buffer, latch, or condition input and output signals. The actual system may not do this, and may therefore behave quite differently.** 

**14-27**

---

<!-- page:579 -->
**Furthermore. extra software in the test environment may use some of the memory space or part of the interrupt system. It may also provide error recovery and other features that will not exist in the final system.** A software test bed must be lust as realistic as a hardware test bed. since software failure can be lust as Critical as hardware failure. 

**Emulations and simulations are. of course. never precise. They are usually adequate for checking logic. but can seldom help test the interface or the timing. On the other hand. real-time test equipment does not provide much of an overview of the program logic and may affect the interfacing and timing.** 

###### SELECTING TEST DATA
**Very few real programs can be checked for all cases. The designer must choose a sample set that in some sense describes the entire range of possibilities.** 

**STRUCTURED TESTING** 

Testing should. of course. be part of the total development pro- **STRUCTURED** cedure. Top-down deSign and structured programming proVide for **TESTING** testing as part of the deSign. ThiS IS called structured testlng.6 Each module within a structured program should be checked separately. **Testing. as well as design. should be modular. structured. and top-down.** 

**TESTING SPECIAL CASES** 

**But that leaves the question of selecting test data for a module. The designer must first list all special cases that a program recognizes.** These may Include: 

TriVial cases 

Equality cases 

Special situations 

The test data shou Id Include all of these. 

**You must next identify each class of data that statements within the program may distinguish.** These may Include: 

Positive or negative numbers 

**FORMING CLASSES OF DATA** 

Numbers above or below a particular threshold 

Data that does or does not Include a particular sequence or character 

Data that IS or IS not present at a particular lime 

If the modules are short. the total number of classes should still be small even though each diVISion IS multiplicative: I.e.. two two-way diVISions result In four data classes. 

**You must now separate the classes according to whether the program produces a different result for each entry in the class (as in a table) or produces the same result for each entry (such as a warning that a parameter is above a thresholdl.** In the dis- 

**SELECTING DATA FROM CLASSES** 

crete case. one may Include each element if the total number IS small or sample if the number IS large. The sample should include all boundary cases and at least one case selected randomly. Random number tables are available In books. and random number generators are part of most computer facilities. 

**You must be careful of distinctions that may not be obvious. For example. an 8-bit microprocessor will regard an 8-bit unsigned number greater than 127 as negative; the programmer must consider this when using conditional branches that depend on the Sign flag. You must also watch for instructions that do not affect flags, overflow in signed arithmetic, and the distinctions between address-length 116-bitl quantities and data-length 18-bit) quantities.** 

**14-28**

---

<!-- page:580 -->
###### Testing Example 1: Sort Program
The special cases here are obvIous: 

- No elements in the array 

<!-- Start of picture text -->
TESTING
A SORT
PROGRAM
<!-- End of picture text -->

- One element. magnitude may be selected randomly 

The other special case to be considered IS one in which elements are equal. 

There may be some problem here with signs and data length. Note that the array Itself must contain fewer than 256 elements. The use of the instruction LD C.l or SET 1.C rather than DEC C to clear the interchange flag means that there will be no difficulty if the number of elements or interchanges exceeds 128. 

We could check the effects of sign by picking half the regular test cases with numbers of elements between 128 and 255 and half between 2 and 127 All magnitudes should be chosen randomly so as to avoid unconscious bias as much as possible. 

###### **Testing Example 2: Self-Checking Numbers** (see Chapter 8) 

.....~~--.., **TESTING AN ARITHMETIC PROGRAM** 

Here we will presume that a prior validity check has ensured that the number has the right length and consists of valid digits. Since the program makes no other distinctions. test data should be selected randomly. Here a random number table or random number generator will prove Ideal: the range of the random numbers IS 0 to 9. 

###### TESTING PRECAUTIONS
**The designer can simplify the testing stage by designing pro-** 

**grams sensibly.** You should use the following rules: 

- 1) Try to eliminate trivial cases as early as possible without introducing unnecessary distinctions. 

- 21 Minimize the number of special cases. Each special case means additional testing and debugging time. 

- 3) Consider performing validity or error checks on the data prior to processing. 

- 4) Be careful of inadvertent and unnecessary distinctions. partlcularlv In handling signed numbers or uSing operations that refer to signed numbers. 

- 51 Check boundary cases by hand. These are often a source of errors. Be sure that the problem definitIOn specifies what IS to happen In these cases. 

- 6) Make the program as general as reasonably possible. Each distinction and separate routine Increases the required testing. 

- 71 DiVide the program and deSign the modules so that the testing can proceed In steps In cOnlunction With the other stages of software development<sup>7</sup> 

**14-29**

---

<!-- page:581 -->
###### CONCLUSIONS
Debugging and testing are the stepchildren of the software development process. Most projects leave far too little time for them and most textbooks neglect them. But designers and managers often find that these stages are the most expensive and time-consuming. Progress may be very difficult to measure or produce. Debugging and testing microprocessor software is particularly difficult because the powerful hardware and software tools that can be used on larger computers are seldom available for microcomputers. 

The designer should plan debugging and testing carefully. We recommend the following procedure: 

- 1) Try to write programs that can easily be debugged and tested. Modular programming. structured programming. and top-down design are useful techniques. 

- 2) Prepare a debugging and testing plan as part of the program design. Decide early what data you must generate and what equipment you will need. 

- 3) Debug and test each module as part of the top-down design process. 

- 4) Debug each module's logic systematically. Use checklists. breakpoints. and the single-step mode. If the program logic is complex. consider using the software simulator. 

- 5) Check each module's timing systematically if this is a problem. An oscilloscope can solve many problems if you plan the test properly. If the timing is complex. consider using a logic or microprocessor analyzer. 

- 6) Be sure that the test data is a representative sample. Watch for any classes of data that the program may distinguish. Include all special and trivial cases. 

- 7) If the program handles each element differently or the number of cases is large. select the test data randomly.S 

- 8) Record all test results as part of the documentation. If problems occur. you will not have to repeat test cases that have already been checked. 

14-30

---

<!-- page:582 -->
###### REfERENCES
1. For more information about logic analyzers. see: 

   - R. L. Down. "Understanding Logic Analyzers:' Computer Design. June 1977. pp. 188-191. -- 

   - W. A. Farnbach. "Bring up Your (J.P." Electronic Design. July 10. 1976. pp. 80-85. B. Farly. "Logic Analyzers Aren't All Alike:' Electronic Design. Feb. 1. 1978. pp. 70-76. -- 

K. Pines. "What Do Logic Analyzers Do?" Digital Design. September 1977, pp. 55-77 ---- 

N. A. Robin. "The logic Analyzer: A Computer Troubleshooting TooL" Computer Design. March 1976. pp. 89-96. 

- S. Runyon. "Focus on Logic and **(J.P** Analyzers:' Electronic Design. February 1. -- 

- 1977, pp. 40-50. 

A. Santoni. "The Latest Logic Analyzers Offer More Functions and Less Cost:' Electronic Design. Feb. 1. 1978. pp. 26-32. 

2. See W. J. Weller. Assembly Level Programming for Small Computers. Lexington Books. Lexington. Mass.. 1975. 

3. Some guidelines for debugging Interrupt problems are given In R. L. Baldrige. "Interrupts Add Power. Complexity to Microcomputer System Design:' EDN. August 5. 1977, pp. 67-73. 

4. See C. Bass. "PLZ: A Family of System Programming Languages for Microprocessors:' Computer. March 1978. pp. 34-39. 

5. See. for example. H. R. BUrris. "Time-Scaled Emulations of the 8080 Microprocessor:' Proceedings of the 1977 National Computer Conference. pp. 937-946. 

6. See D. A. Walsh. "Structured Testing:' Datamation. July 1977, pp. 111-118. 

- 7 Testing (and debugging) are also discussed in R. A. DeMilio et al.. "Hints on Test Data Selection: Help for the Practicing Programmer." Computer. April 1978. pp. 34-41 and in W. F, Dalton. "Design Microcomputer Software:' Electronics. January 19.1978. pp. 97-101. 

8. Random numbers and their generation are discussed in 1. G. Lewis. Distribution Sampling for Computer Simulation. Lexington Books. Lexington. Mass.. 1975 and In R. A. Mueller. et al.. "A Random Number Generator for Microprocessors:' Simula--- 

tion. April 1977, pp. 123-127 

14-31

---

<!-- page:583 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:584 -->
###### Chapter 15 DOCUMENTATION AND REDESIGN
**The working program is not the only requirement of software development. Adequate documentation is also an important part of a software product. Not only does documentation help the designer in the testing and debugging stages. it is also essential for later use and extension of the program. A poorly documented program will be difficult to maintain. use. or extend.** 

**Occasionally. a program uses too much memory or executes too slowly. The designer must then improve it. This stage is called redesign. and requires that you concentrate on the parts of the program that can yield the most improvement.** 

###### SELF-DOCUMENTING PROGRAMS
**Although no program is ever completely self-document-** 

**ing. some of the rules** that we mentioned earlier can help. These **include:** 

**RULES FOR SELF-DOCUMENTING PROGRAMS** 

- Clear. Simple structure with as few transfers of control (jumps) as possible 

- Use of meaningful names and labels 

- Use of names for I/O deVices. parameters. numerical factors. etc. 

- EmphasIs on simplicity rather than on minor savings In memory usage. execution lime. or tYPing 

For example. the following program sends a string of characters to a teletypewriter: 

LD A.(2000H) LD B.A LD HL.l000H W: LD A.(HU OUT (61.A CALL XXX INC HL DJNZ W HALT 

Even without comments we can Improve the program. as follows: 

MESSG EQU 1000H COUNT EQU 2000H TTYSIO EQU 6 LD A.(COUNT) LD B.A LD HL.MESSG OUTCH: LD A.(HU OUT (TTYSIOl.A CALL BITDLY INC HL DJNZ OUTCH HALT 

**15-1**

---

<!-- page:585 -->
--~~---~~ ---- 

Surely this program IS easier to understand than the earlier version~ Even without further documentation. you could probably guess at the function of the program and the meanings of most of the variables. **Other documentation techniques cannot substitute for self-documentation.** 

- **Some further notes on choosing names: CHOOSING USEFUL** 

- 1) **Use the obvious name** when It is available, like TTY or CRT **NAMES** 

- for output devices, START or RESET for addresses. DELAY or 

**Some further notes on choosing names:** 

   - SORT for subroutines. COUNT or LENGTH for data. 

- 2) **Avoid acronyms** like S168A for .§.ORT llHilT ,6RRAY These seldom mean anything to anybody. 

- 3) **Use full words** or close to full words when possible, like DONE. PRINT. SEND. etc. 

- 4) **Keep the names as distinct** as possible. 

###### COMMENTS
**The most obvious form of additional documentation is the comment. However, few programs (even those used as examples in books!. have effective comments. You should consider the following guidelines for good comment..s;.. --,** 

**--,** 

- 1) **Don't repeat the meaning of the instruction code.** Rather. **COMMENTING** explain the purpose of the instruction in the program. Com- **GUIDELINES** ments like 

   - DEC 8 ;8 = 8-1 

add nothing to documentation. Rather. use 

DEC 8 ;L1NE NUM8ER = LINE NUM8ER-1 

Remember that you know what the operation codes mean and anyone else can look them up in the manual. **The important point is to explain what task the program is performing.** 

- 21 **Make the comments as clear as possible.** Do not use abbreviations or acronyms unless they are well-known (like ASCII. PIO. or UART) or standard (like no for number, ms for millisecond. etc'!' Avoid comments like 

DEC 8 :LN = LN-1 or DEC 8 ;DEC LN 8Y 1 

The extra typing simply is not all that expensive. 

- 3) **Comment every important or obscure point.** 8e particularly careful to mark operations that may not have obvIous functions, such as 

AND 110111118 ;TURN TAPE READER 81T OFF or 

ADD HL.DE ;INDEX GRAY CODE TA8LE 

Clearly. I/O operations often require extensive comments. If you're not exactly sure of what an instruction does, or if you have to think about It. add a clarifYing comment. The comment will save YOU time later and will be helpful in documentation. 

**15-2**

---

<!-- page:586 -->
- 4) **Don't comment the obvious.** A comment on each line simply makes It difficult to find the Important points. Standard sequences like 

INC HL DJNZ SEARCH need not be marked unless you're dOing something special. One comment will often suffice for several lines. as In RRCA ;SWAP DIGITS RRCA RRCA RRCA LD A.C ;EXCHANGE MOST SIGNIFICANT. LEAST LD C.B SIGNIFICANT BYTES LD B.A 

- 5) **Place comments on the lines to which they refer or at the start of a sequence.** 

- 6) **Keep your comments up-to-date.** If you change the program. change the comments. 

- 7) **Use standard forms and terms** In commenting. Don't worry about repetitiveness. Varied names for the same things are confusing. even if the vanatlons are lust COUNT and COUNTER. START and BEGIN. DISPLAY and LEOS. or PANEL and SWITCHES. There's no real gain In not being consistent. The vanatlons may seem obvious to you now. but may not be clear later; others will get confused from the very beginning. 

- 8) **Make comments mingled with instructions brief.** Leave a complete explanation to header comments and other documentation. Otherwise. the program gets lost In the comments and YOU may have a hard time even finding it. 

- 9) **Keep improving your comments.** If you come to one that you can't read or understand. take the time to change It. If you find that the listing is getting crowded. add some blank lines. The comments won't Improve themselves; In fact. they will lust become worse as you leave the task behind and forget exactly what you did. 

- 10) **Before every major section, subsection, or subroutine, insert a number of comments describing the functions of the code that follows.** Care should be taken to describe all Inputs. outputs. and side effects. as well as the algonthm employed. 

- 11) It IS good practice **when modifying working programs to use comments to indicate the date, author, and type of modification made.** 

**Remember, comments are important. Good ones will save you time and effort. Put some work into comments and try to make them as effective as possible.** 

**15-3**

---

<!-- page:587 -->
###### Commenting Example 1: Multiple-Precision Addition
###### COMMENTING EXAMPLES
|The basic|program is:||
|---|---|---|
||LD|A,(30H)|
||LD|B,A|
||LD|HL,41H|
||LD|DE,51H|
||AND|A|
|ADDWD:|LD|A,(DE)|
||ADC|A,(HL)|
||LD|(HL),A|
||INC|DE|
||INC|HL|
||DJNZ|ADDWD|
||HALT||

First. comment the important POints. These are typically Inltializations, data fetches, and processing operations. Don't bother with standard sequences like updating pointers and counters. Remember that names are clearer than numbers, so use them freely. 

The new version of the program IS: 

:MULTIPRECISION ADDITION 

;THIS PROGRAM PERFORMS MULTI-BYTE ADDITION 

;INPUTS: LOCATION 30H = LENGTH OF NUMBERS (IN BYTES) LOCATIONS 41 H-50H = FIRST ADDEND IN LSB-MSB ORDER LOCATIONS 51 H-60H = SECOND ADDEND :OUTPUTS: LOCATIONS 41 H-51 H = SUM 

|LENGTH|EQU|30H||
|---|---|---|---|
|NUMB1|EQU|41H||
|NUMB2|EQU|51H||
||LDA
LD|LENGTH
B,A|;COUNT = LENGTH OF NUMBERS (IN BYTES)|
||LD|HL.NUMB1|;START AT LSB'S OF 1ST NUMBER|
||LD
AND|DE,NUMB2
A|;START AT LSB'S OF 2ND NUMBER|
|ADDWD:|LD|A,(DE)|;GET 8 BITS OF 2ND NUMBER|
||ADC|A,(HU|;ADD 8 BITS OF 1ST NUMBER|
||LD|(HL),A|;STORE RESULT IN 1ST NUMBER|
||INC|DE||
||INC|HL||
||DJNZ
HALT|ADDWD||

Second, look for any instructions that might not have obvious functions and mark them. Here, the purpose of AND A IS to clear the Carry the first time through. 

**QUESTIONS FOR COMMENTING** 

Third, ask yourself whether the comments tell you what you would need to know if you wanted to use the program, e.g.: 

1) Where is the program entered? Are there alternative entry POints? 

- 2) What parameters are necessary? How and in what form must they be supplied? 

**15-4**

---

<!-- page:588 -->
- 3) What operations does the program perform? 

- 4) From where does it get the data? 

- 5) Where does it store the results? 

- 6) What special cases does it consider? 

- 7) What does the program do about errors? 

- 8) How does It exit? 

Some of the questions may not be relevant to a particular program and some of the answers may be obvious. Make sure that you won't have to sit down and dissect the program to figure out what the answers are. Remember that too much explanation is lust dead wood that you will have to clear out of the way. Is there anything that you would add to or subtract from this listing? If so, go ahead - yOU are the one who has to feel that the commenting IS adequate and reasonable. 

. MULTIP RECISION ADDITION 

;THIS PROGRAM PERFORMS MULTI-BYTE ADDITION 

INPUTS; LOCATION 30H = LENGTH OF NUMBERS (IN BYTES) LOCATIONS 41H-50H = FIRST ADDEND IN LSB-+MSB ORDER LOCATIONS 51 H-60H = SECOND ADDEND OUTPUTS;LOCATIONS 41H-51 H = SUM 

LENGTH EQU 30H ;LENGTH OF NUMBERS NUMBl EQU 41H ;LSB'S OF 1ST NUMBER AND RESULT NUMB2 EQU 51H ;LSB'S OF 2ND NUMBER LOA LENGTH ;COUNT = LENGTH OF NUMBERS (IN BYTES) LD B,A LD HL,NUMBl ;START AT LSB'S OF 1ST NUMBER LD DE.NUMB2 ;START AT LSB'S OF 2ND NUMBER AND A ;CLEAR CARRY TO START ADDWD: LD A,(DE) ;GET 8 BITS OF 2ND NUMBER ADC A(HLl ;ADD 8 BITS OF 1ST NUMBER LD (HU,A ;STORE RESULT IN 1ST NUMBER INC DE INC HL DJNZ ADDWD HALT 

###### Commenting Example 2: Teletypewriter Output
The basic program is: 

LD A,(60H) ADD AA LD B,ll TBIT OUT (PIODRBl.A RRA SCF CALL BITDLY DJNZ TBIT HALT 

**15-5**

---

<!-- page:589 -->
Commenting the important POints and adding names gives: 

:TELETYPEWRITER OUTPUT PROGRAM 

:THIS PROGRAM PRINTS THE CONTENTS OF MEMORY LOCATION 60H TO THE TELETYPEWRITER 

INPUTS: LOCATION 60H = CHARACTER CODE OUTPUTS: NONE 

TIYPIO EQU PIODRB NBITS EOU 11 :NUMBER OF BITS PER CHARACTER TDATA EQU 60H :ADDRESS OF CHARACTER TO BE . TRANSMITIED LD A, (TDATA) :GET DATA ADD A.A :SHIFT LEFT AND FORM START BIT LD B.NBITS :COUNT = NUMBER OF BITS PER CHARACTER TBIT OUT (TTYPIO).A :SEND BIT TO TIY RRA :UPDATE FOR NEXT BIT SCF :FORM STOP BIT (LOGIC ONE) CALL BITDLY :DELAY 1 BIT TIME DJNZ TBIT HALT 

Note how easily we could change this program so that It would transfer a whole string of data. starting at the address in locations DPTR and DPTR + 1 and ending with an "03" character (ASCII ETX). Furthermore. let us make the terminal a 30 character per second device with one stop bit (we will have to change subroutine BITDLYl. Try makIng the changes before looking at the listing. 

;STRING OUTPUT PROGRAM 

:THIS PROGRAM OUTPUTS A STRING TO THE TERMINAL. TRANSMISSION CEASES WHEN AN ASCII ETX (30H) IS ENCOUNTERED 

|INPUTS:
OUTPUTS|LOCATIO
STRING T
:
NONE|NS 60H-61 H 
O OUTPUT|CONTAIN ADDRESS OF|
|---|---|---|---|
|DPTR
|EQU|60H|;LOCATION OF OUTPUT BUFFER START
.
ADDRESS|
|ENOCH|EQU|03|:ENDING CHARACTER = ASCII ETX|
|NBITS|EQU|11|:NUMBER OF BITS PER CHARACTER|
|TIYPIO|EQU|PIODRB
||
||LD|HL.(DPTR)|:GET STARTING ADDRESS OF STRING|
|TCHAR:|LD|A.(HU|:GET A CHARACTER|
||CP|ENOCH|:IS IT ENDING CHARACTER?|
||JR|Z.DONE|:YES. DONE|
||ADD|A.A|;SHIFT DATA LEFT AND FORM START BIT|
||LD|B.NBITS
|:COUNT = NUMBER OF BITS PER CHARACTER|
|TBIT:|OUT|(TTYPIO).A|:SEND BIT TO TIY|
||RRA||:UPDATE FOR NEXT BIT|
||SCF||:FORM STOP BIT (LOGIC ONE)|
||CALL
DJNZ
INC|BITDLY
TBIT
HL|;DELAY 1BIT TIME|
||JR|TCHAR||
|DONE:|HALT|||

**15-6**

---

<!-- page:590 -->
Good comments can make it easy for you to change a program to meet new requIrements. For example. try changing the last program so that it: 

- Starts each message with ASCII STX (02 hex) followed by a three-digit identification code stored In memory locations 0030 through 0032 

- Adds no start or stop bits 

- Walts 1 ms between bits 

- Transmits 40 characters. starting with the one located at the address In DPTR and DPTR+1 

- Ends each message with two consecutive ASCII ETXs (03 hex) 

###### FLOWCHARTS AS DOCUMENTATION
We have already described the use of flowcharts as a design tool In Chapter 13. Flowcharts are also useful in documentation. particularly if: 

**HINTS FOR USING FLOWCHARTS** 

- They are not so detailed as to be unreadable 

- Their decision points are clearlY explained and marked 

- They Include all branches 

- They correspond to the actual program listings 

Flowcharts are helpful if they give you an overall picture of the program. They are not helpful if they are just as difficult to read as an ordinary lisllng. 

###### STRUCTURED PROGRAMS AS DOCUMENTATION
A structured program can serve as documentation for an assembly language program if: 

- You describe the purpose of each section In the comments 

- You make it clear which statements are included In each conditional or loop structure by uSing indentation and ending markers 

- You make the total structure as Simple as possible 

- You use a consistent. well-defined language 

The structured program can help you to check the logic or improve it. Furthermore. since the structured program IS machine-independent. It can also aid you in implementIng the same task on another computer. 

###### MEMORY MAPS
A memory map is Simply a list of all the memory assignments in a program. The map allows YOU to determine the amount of memory needed. the locations of data or subroutines. and the parts of memory not allocated. The map is a handy reference for finding storage locations and entry points and for dividing memory between different routines or programmers. The map will also give you easy access to data and subroutines if YOU need them In later extensions or in maintenance. Sometimes a graphical map IS more helpful than a listing. 

**15-7**

---

<!-- page:591 -->
|**typical map **|**would be**|**:**
**TYPICAL**
**MEMORY**
**MAP**|
|---|---|---|
|||Program Memory|
|Address|Routine|Purpose|
|0000-0002|RESET|TRANSFERS CONTROL TO MAIN PROGRAM IN LOCATION
40 HEX|
|0038-003A|INTRPT|TRANSFERS CONTROL TO INTERRUPT SERVICE
IN LOCATION 300 HEX|
|0040-0265
0270-027F|MAIN
DELAY|MAIN PROGRAM
DELAY PROGRAM|
|0280-0290|DSPLY|DISPLAY CONTROL PROGRAM|
|0300-0340|KEYIN|INTERRUPT CONTROL PROGRAM FOR KEY80ARD|
|||Data Memory|
|1000|NKEYS|NUMBER OF KEYS|
|1001-1002|KPTR|KEYBOARD BUFFER POINTER|
|1003-1041|KBFR|KEYBOARD BUFFER|
|1042-1051|DBFR|DISPLAY BUFFER|
|1052-105F|TEMP|TEMPORARY STORAGE|
|10EO-10FF|STACK|RAM STACK|

###### A typical map would be:
The map may also list additional entry POints and include a specific deSCription of the unused parts of memory. 

###### PARAMETER AND DEFINITION LISTS
**Parameter and definition lists at the start of the program and each subroutine make understanding and changing the program far simpler. The following rules can help:** 

- 1) **Separate RAM locations, I/O units, parameters, definitions, and memory system constants.** 

- 2) **Arrange lists alphabetically when possible,** With a deSCription of each entry. 

|**RULES FOR**
**DEFINITION**|
|---|
|**LISTS**|

- 3) **Give each parameter that might change a name and include it in the lists.** Such parameters may Include timing constants, inputs or codes corresponding to particular keys or functions, control or masking patterns, starting or ending characters, thresholds, etc. 

- 4) **Make the memory system constants into a separate list.** These constants will Include Reset and Interrupt service addresses, the starting address of the program, RAM areas, Stack areas, etc. 

- 5) **Give each port used by an I/O device a name,** even though devices may share ports in the current system. The separation will make expansion or reconfiguratlon much simpler. 

**15-8**

---

<!-- page:592 -->
###### A typical list of definitions will be:
:MEMORY SYSTEM CONSTANTS 

**TYPICAL DEFINITION LIST** 

|RESET|EQU|0|:RESET ADDRESS|
|---|---|---|---|
|INTRP|EQU|3SH|:INTERRUPT ENTRY|
|START|EQU|40H|:START OF MAIN PROGRAM|
|KEYIN|EQU|300H|:KEYBOARD INTERRUPT PROGRAM|
|RAMST|EQU|1000H|:START OF DATA STORAGE|
|STKPTR|EQU|1100H|:START OF STACK|

|. I/O UNITS||||
|---|---|---|---|
|DSPLY|EQU|OEOH|:OUTPUT PIO FOR DISPLAYS|
|KBDIN|EQU|OE1H|:INPUT PIO FOR KEYBOARD|
|KBDOUT|EQU|OEOH|:OUTPUT PIO FOR KEYBOARD|
|TTYPIO
:RAM LOCA|EQU
TIONS|OFOH|TTY DATA PORT|
||ORG|RAMST||
|NKEYS|DEFS|1|:NUMBER OF KEYS|
|KBDPTR|DEFS|2|:KEYBOARD BUFFER POINTER|
|KBDBFR|DEFS|40H|:KEYBOARD INPUT BUFFER|
|DSPBFR|DEFS|lOH|:DISPLAY DATA BUFFER|
|TEMP|DEFS|14H|TEMPORARY STORAGE|
|:PARAMETE
BOUNCE|RS
EQU|2|:DEBOUNCING TIME IN MS|
|GOKEY|EQU|10|:IDENTIFICATION OF 'GO' KEY|
|MSCNT|EQU|133|:COUNT FOR 1 MS DELAY|
|OPEN|EQU|OFH|:PATTERN FOR OPEN KEYS|
|TPULS|EQU|1|;PULSE LENGTH FOR DISPLAYS IN MS|

;DEFINITIONS 

|ALL1|EQU|OFFH|:ALL ONES PATTERN|
|---|---|---|---|
|STCON|EQU|SOH|:START CONVERSION PULSE|

Of course, the RAM entnes will usually not be In alphabetical order, since the designer must order these so as to minimize the number of address changes required In the program. 

**15-9**

---

<!-- page:593 -->
###### LIBRARY ROUTINES
**Standard documentation of subroutines will allow you to build up a library of useful programs.** The Idea is to make these programs easily accessible. A standard format will allow you or anyone else to see at a glance what the program does. The best procedure is to make up a standard form and use It consistently. Save these programs In a well-organized manner (for example, according to processor, language, and type of program), and you will soon have a useful set. But **remember that without organization and proper documentation. using the library may be more difficult than rewriting the program from scratch.** Debugging a system requires a precise understanding of all the effects of each subroutine. 

Among the information that you will need In the standard form IS: 

- Purpose of the program 

- Processor used 

**STANDARD PROGRAM LIBRARY FORMS** 

- Language used 

- Parameters required and how they are passed to the subroutine 

- Results produced and how they are passed to the main program 

- Number of bytes of memory used 

- Number of clock cycles required. ThiS number may be an average or a tYPical figure, or It may vary Widely. Actual execution time will. of course, depend on the processor clock rate 

- Registers affected 

- Flags affected 

- A tYPical example 

- Error handling 

- SpeCial cases 

- Documented program listing 

If the program IS complex, the standard library form should also Include a general flowchart or a structured program. As we have mentioned before, a library program IS most likely to be useful if It performs a single distinct function In a reasonably general manner. 

###### LIBRARY EXAMPLES
###### Library Example 1: Sum of Data
- **Purpose:** The program SUM8 computes the sum of a set of 8-blt unsigned binary numbers. 

**Language:** Z80 assembler. 

**Initial Conditions:** Starting address of set of numbers In Register Pair HL length of set In Accumulator. 

**Final Conditions:** Sum In Accumulator. 

**Requirements:** 

Memory 7 bytes. Time 13 + 26N clock cycles, where N IS the length of the set of numbers. Registers A, B, H. L All flags affected. 

**15-10**

---

<!-- page:594 -->
**Typical Case:** (all data in hexadecimal) 

Start: 

HL 0050 A 03 (0050) 27 (0051) 3E (0052) 26 End: A 88 

**Error Handling:** Program Ignores all carries. Carry bit reflects only the last operation. Initial contents of Accumulator must be 1 or more. 

**Listing:** 

:SUM OF 8-BIT DATA 

SUM8: LD B.A :COUNT = LENGTH OF DATA BLOCK SUB A :SUM = ZERO ADD8: ADD A.(HL) :SUM = SUM + DATA ENTRY INC HL DJNZ ADD8 RET 

###### Library Example 2: Decimal-to-Seven-Segment Conversion
**Purpose:** The program SEVEN converts a decimal number to a seven-segment display code. 

**Language:** Z80 assembler. 

**Initial Conditions:** Data in Accumulator. 

**Final Conditions:** Seven-segment code in Accumulator. 

**Requirements:** 

Memory 26 bytes. including the seven-segment table (10 entnes!. Time - 74 clock cycles if the data IS valid. 40 if it is not. Registers A. B. D. E. H. L. All flags affected. 

Input data in Accumulator is destroyed. 

**Typical Case:** (data In hexadecimal) 

Start: A 05 End: A 66 

**Error Handling:** Program returns zero in the Accumulator if data IS not a deCimal digit. 

**15-11**

---

<!-- page:595 -->
###### Listing:
:DECIMAL TO SEVEN-SEGMENT CONVERSION 

SEVEN: LD B.O :GET ERROR CODE TO BLANK DISPLAY CP 10 :IS DATA A DECIMAL DIGIT? JR NC.DONE :NO. KEEP ERROR CODE LD L.A ;YES. MAKE DATA INTO A 16-81T INDEX LD H.O LD DE.SSEG :GET BASE ADDRESS OF 7-SEGMENT TABLE ADD HL.DE :FIND ELEMENT BY INDEXING LD B.(HU :GET 7-SEGMENT CODE FROM TABLE DONE: LD A.B :SAVE 7-SEGMENT CODE OR ERROR CODE RET SSEG: DEFB 3FH DEFB 06H DEFB 5BH DEFB 4FH DEFB 66H DEFB 6DH DEFB 7DH DEFB 07H DEFB 7FH DEFB 6FH 

###### library Example 3: Decimal Sum
**Purpose:** The program DECSUM adds two multi-word decimal numbers. 

**Language:** Z80 assembler. 

**Initial Conditions:** Address of LSBs of one number In Register Pair HL. address of LSBs of other number in Register Pair DE. length of numbers (in bytes) In A. Numbers arranged starting with LSBs at lowest address. 

**Final Conditions:** Sum replaces number with starting address In Register Pair HL. **Requirements:** 

- Memory 11 bytes. Time 13 + 50N clock cvcles. where N is the number of bytes involved. Registers - A. B. D. E. H. L. 

All flags affected. Carry shows if sum produced a carry. 

**Typical Case:** (data In hexadecimall 

Start: 

HL 0060 DE 0050 A 2 (0060l 34 (0061) 55 (0050) 88 (0051) 15 End: (0060) 22 CARRY(0061) o 71 

**15-12**

---

<!-- page:596 -->
**Error Handling:** Program does not check the validity of decimal Inputs. Accumulator must be 1 or greater. 

|**Listing:**||||
|---|---|---|---|
|DECSUM:|LD
AND|B.A
A|:COUNT = LENGTH OF NUMBERS (IN BYTES)
:CLEAR CARRY TO START|
|DECADD:|LD|A.(DE)|:GET 2 DECIMAL DIGITS FROM STRING 2|
||ADC|A.(HL)|:ADD PAIR OF DIGITS FROM STRING 1|
||DAA||:MAKE ADDITION DECIMAL|
||LD|(HL).A|:STORE RESULT IN STRING 1|
||INC|DE||
||INC|HL||
||DJNZ
RET|DECADD||

###### TOTAL DOCUMENTATION
Complete documentation of microprocessor software will Include all or most of the elements that we have mentioned. So. **the total documentation package may involve:** 

**DOCUMENTATION PACKAGE** 

- **General flowcharts** 

- **A written description of the program** 

- **A list of all parameters and definitions** 

- **A memory map** 

- **A documented listing of the program** 

- **A description of the test plan and test results** 

**The documentation may also include:** 

- **Programmers' flowcharts** 

- **Data flowcharts** 

- **Structured programs** 

**The documentation procedures outlined above are the minimal acceptable set of documents for non-production software. Production software demands even greater documentation efforts.** The following documents should also be produced: 

- Program Logic Manual 

- User GUide 

- Maintenance Manual 

**The program logic manual expands on the written explanation produced with the software.** It should be written for a technically competent individual who may not possess the detailed knowledge assumed In the written explanation In the software. The program logic manual should explain what the design goals of the system were. what algOrithms were chosen to implement these goals. and what tradeoffs had to be made in achieVing them. 

It should then explain In great detail what data structures were employed and how they are manipulated. It should provide a step-by-step gUide to the inner workings of the code. Finally. it should contain any special tables or graphs that help explain any of the concepts embodied in the code. Code conversion charts. state diagrams. translation matrices. and flowcharts should be Included. 

**The user guide is probably the most important and most overlooked piece of documentation. No matter how well a system is designed. it is useless If no one can use it effectively.** The user guide should provide all users. sophisticated and unsophisticated. with an introduction to the system. It should then proYide detailed ex- 

**15-13**

---

<!-- page:597 -->
planations of system features and their use. Use plenty of examples because a good example can crystallize the information contained In many pages of text. Step-by-step directions should be given. Test the user guide. I.e.. tryout the step-by-step usage procedures as yOU have documented them. Programmers with detailed knowledge of a system's design often take shortcuts that are not at all apparent to the general reader. An entire book could be written about the writing of user guides. and further diSCUSSion IS beyond the scope of this book. However. remember that yOU can never spend too much effort In preparing a user gUide. because it will be the most used of all system documents. 

**The maintenance manual is designed for the programmer who has to modify the system.** It should outline step-by-step procedures for those reconfiguratlons designed into the system. In addition. It shou Id outline any prOVISions placed Into code for future expansion. 

**Documentation should not be taken lightly or postponed until the end of the software development. Proper documentation. combined with proper programming practices. is not only an important part of the final product but can also make development simpler. faster. and more productive. The designer should make consistent and thorough documentation part of every stage of software development.** 

###### REDESIGN
**Sometimes the designer may have to squeeze the last microsecond of speed or the last byte of extra memory out of a program.** As larger Single-chip memories have become available. the memory problem has become less serious. The time problem. of course. is serious only if the application IS time-critical: in many applications the microprocessor spends most of its time waiting for external devices. and program speed IS not a malor factor. 

**Squeezing the last bit of performance out of a program is seldom as important as some writers would have you believe. In the first place. the practice is expensive** for the follOWing reasons: 

- 1) It requires extra programmer time. which is often the Single largest cost in software development. 

- 2) It sacrifices structure and Simplicity with a resulting Increase In debugging and testing time. 

- 3) The programs require extra documentation. 

- 4) The resulting programs will be difficult to extend. maintain. or re-use. 

**In the second place. the lower per-unit cost and higher performance may not really be important.** Will the lower cost and higher performance really sell more units? Or would yOU do better with more user-oriented features? **The only applications that would seem to justify the extra effort and time are very high-volume. low-cost and low-performance applications where the cost of an extra memory chip will far outweigh the cost of the extra software development.** For other applications. you 

will find that you are playing an expensive game for no reason. ------..... **However. if you must redesign a program. the following MAJOR OR hints will help. First. determine how much more perforMINOR mance or how much less memory usage is necessary. If REORGANIZATION the required improvement is 25% or less. you may be able to achieve it by reorganizing the program. If it is more than 25%. you have made a basic design error; you will need to consider drastic changes in hardware or software.** We will deal first with reorganization and later With drastic changes. You should also look at Chapter 5 of zao Programming for Logic Design for some examples. 

**15-14**

---

<!-- page:598 -->
Note particularly that saving memory can be critical if it allows a program to fit Into the limited amount of ROM and RAM available in a Simple one-chip or two-chip microcomputer. The hardware cost for small systems can thus be substantially reduced. if their requirements can be limited to the memory size and I/O limitations of that particular one-chip or two-chip system. 

###### REORGANIZING TO USE lESS MEMORY
###### The following procedures will reduce memory usage for Z80 assembly language programs:
- 1) **Replace repetitious in-line code with subroutines.** Be sure. however. that the CALL and RETURN instructions do not offset most of the gain. Note that this replacement usually results in slower programs because of the time spent in transferring control back and forth. 

- 2) **Use register operations when possible.** But remember the cost of the extra inItialization. 

- 3) **Use the Stack when possible.** The Stack Pointer IS automatically updated after each use so that no explicit updating instructions are necessary. 

- 4) **Eliminate Jump instructions.** Try to reorganize the program or use indirect Jumps (JP (HU or JP (IX or IY)). RST. or RETURN instructions. 

- 5) **Take advantage of addresses that you can manipulate as 8-bit quantities.** These include page zero and addresses that are multiples of 100 hexadeCimal. For example. you might try to place all ROM tables in one lO016-byte section of memory. and all RAM variables into another lO016-byte section. 

- 6) **Organize data and tables so that you can address them without worrying about address calculation carries or without any actual indexing.** ThiS will again allow you to manipulate 16-blt addresses as 8-bit quantities. See pages 5-1 to 5-6 of Z80 Programming for Logic Design for an example. 

- 7) **Use the 16-bit instructions to replace two separate 8-bit operations.** ThiS may be particularly useful in initialization or storing results. 

- 8) **Use leftover results from previous sections of the program.** 

- 9) **Take advantage of** such **instructions** as INC (HU. OCR (HU. LD (HU. RL (HU. and RR (HU. **which operate directly on memory locations without using registers.** 

- 10) **Use INC or DEC to set or reset flag bits.** 

- 11) **Use relative jumps rather than jumps with direct addressing.** 

- 12) **Take advantage of the Block Move. Block Search. and Block I/O instructions** whenever you are handling blocks of data. 

- 13) **Watch for special short forms of instructions** such as the Accumulator shifts (RLCA. RLA. RRCA. and RRA) and DJNZ. 

- 14) **Use algorithms rather than tables** to calculate arithmetic or logical expressions and to perform code conversions. Note that this replacement may result in slower programs. 

- 15) **Reduce the size of mathematical tables by interpolating** between entries. Here again. we are saving memory at the cost of execution time. 

- 16) **Take advantage of the alternate register set to cut down on the use of storage.** This can save time as well. 

**Although some of the methods that reduce memory usage also save time. you can generally save an appreciable amount of time only by concentrating on frequently executed loops.** Even 

**SAVING EXECUTION TIME** 

**15-15**

---

<!-- page:599 -->
completely eliminating an instruction that is executed only once can save at most a few microseconds. But a savings in a loop that is executed frequently will be multiplied many times over. 

So, **if you must reduce execution time. proceed as follows:** 

- 1) **Determine how frequently each program loop is executed.** You can do this by hand or by uSing the software simulator or another testing method. 

- 2) **Examine the loops in the order determined by their frequency of execution.** starting with the most frequent. Continue through the list until you achieve the required reduction. 

- 3) **First. see if there are any operations that can be moved outside the loop.** I.e.. repetitive calculations, data that can be placed into a register or the Stack, addresses that can be placed into register pairs or Index registers, special cases or errors that can be handled elsewhere, etc. Note that this will require extra inItialization and memory but will save time. 

- 4) **Try to eliminate Jump statements.** These are very time-consuming. Or. use Jumps with direct addressing that require more memory but less time than jumps with relative addressing. 

- 5) **Replace subroutines with in-line code.** This will save at least a CALL and a RETURN Instruction. 

- 6) **Use the Stack for temporary data storage.** 

- 7) **Use any of the hints mentioned in saving memory that also decrease execution time.** These Include the use of block handling instructions, B-bit addresses, 16-blt instructions, RST, special short forms of instructions, etc. 

- B) **Do not even look at instructions that are executed only once.** Any changes that you make In such instructions only inVite errors for no appreciable gain. 

- 9) **Avoid indexed and relative addressing whenever possible** because they take extra time. 

- 10) **Use tables rather than algorithms;** make the tables handle as much of the tasks as possible even if many entries must be repeated. 

###### MAJOR REORGANIZATIONS
**If you need more than a 26% increase in speed or decrease in memory usage. do not try reorganizing the code. Your chances of getting that much of an improvement are small unless you call in an outside expert. You are generally better off making a major change.** 

**The most obvious change is a better algorithm.** Particularly if **BETTER** you are doing sorts, searches, or mathematical calculations, you **ALGORITHMS** may be able to find a faster or shorter method in the literature. libraries of algorithms are available in some lournals and from professional groups. See, for example, References 1 through 10 at the end of this chapter. 

**More hardware can replace some of the software.** Counters. shift registers, arithmetic units, hardware multipliers, and other fast add-ons can save both time and memory. Calculators, UARTs, keyboards, encoders, and other slower add-ons may save memory even though they operate slowly. Compatible parallel and serial interfaces, and other devices specially designed for use with the ZBO may save time by taking some of the bu rden off the CPU. 

**15-16**

---

<!-- page:600 -->
###### Other changes may help as well:
- 1) **A CPU with a longer word will be faster** if the data is long enough. Such a CPU will use less total memory. 16-bit processors. for example. use memory more effiCiently than 8-bit processors. since more of their Instructions are one word long. 

**OTHER MAJOR CHANGES** 

- 2) **Versions of the CPU may exist that operate at higher clock rates.** But remember that you will need faster memory and I/O ports. and you will have to adjust any delay loops. 

- 3) **Two CPUs may be able to do the job in parallel** or separately if you can diVide the Job and solve the communications problem. 

- 4) **A specially microprogrammed processor may be able to execute the same program much faster.** The cost. however. will be much higher even if you use an offthe-shelf emu lation. 

- 5) **You can make tradeoffs between time and memory.** Lookup tables and function 

ROMs will be faster than algorithms. but will OCCUPy more memory. 

ROMs will be faster than algorithms. but will OCCUPy more memory. **_F-"---...,._ This kind of problem. in which a large improvement is necesDECIDING sary. usually results from lack of adequate planning in the ON A MAJOR definition and design stages. In the problem definition stage CHANGE you should determine which processor and methods will be adequate to handle the problem. If you misjudge. the cost later will be high. A cheap solution may result in an unwarranted expenditure of expensive development time. Do not try to just get by; the best solution is usually to do the proper design and chalk a failure up to experience. If you have followed such methods as flowcharting. modular programming. structured programming. top-down design. and proper documentation. you will be able to salvage a lot of your effort even if you have to make a major change.** 

**15-17**

---

<!-- page:601 -->
###### REFERENCES
1. Collected AlgOrithms from ACM. ACM, Inc.. P O. Box 12105, Church Street StatIOn, New York 10249. 

2. Chen, T. C.. "Automatic Computation of Exponentials, Logarithms, Ratios, and Square Roots," IBM Journal of Research and DeveIOJ:.1ment. Volume 18. pp. 380-388, July, 1972. **--** 

3. H. Schmid, Decimal ComRutation, Wiley-Intersclence, New York, 1974. 4. Knuth, D. E.. The Art of ComRuter Programming, Volume 1. Fundamental .tiJgorithms,Addison-Wesley, Reading, Mass.. 1967 

5. Knuth, D. E.. The Art of ComRuter Programming, Volume 2: Semlnumerical Alg~, Addison-Wesley, Reading, Mass.. 1969. 

6. Knuth, D. E.. The Art of Computer Programming, Volume 3: Sorting and Searchllli!' Addison-Wesley, Reading, Mass.. 1973. 

- 7 Carnahan, B. et al..~P..Rlied Numerical Methods, Wiley, New York, 1969. S. Despain, A. M. "FOUrier Transform Computers USing CORDIC Iterations," IEEE Transactions on ComRuters, October 1974. pp. 993-1001. 

9. Luke, Y L.. AlgOrithms for the ComRutation of Mathematical Functions, AcademiC Press, NewYork, 1977 

10. Hwang, K.. ComRuter Arithmetic, Wiley, New York, 1978. 

11. Dollhoff, T.. "Microprocessor Software: How to Optimize Timing and Memory Usage. Part Four: Techniques for the Zilog Z80," Digital DeSign, February 1977. pp.44-51. - **--- -** 

**15-18**

---

<!-- page:602 -->
###### Chapter 16 SAMPLE PROJECTS
###### PROJECT #1: A Digital Stopwatch
**STOPWATCH INPUT PROCEDURE** 

**Purpose:** This project is a digital stopwatch. The operator enters **STOPWATCH** two digits (minutes and tenths of minutes) from a **INPUT** calculator-like kevboard and then presses the GO kev. **PROCEDURE** The system counts down the remaining time on two seven-segment LED displavs (see Chapter 11 for a description of unencoded keyboards and LED displays). 

**Hardware:** The project uses one input port and one output port (one Z80 Parallel Input/Output Device or PIOl. two seven-segment displays. a 12-kev kevboard. a 7404 Inverter. and either a 7400 NAND gate or a 7408 AND gate. depending on the polantv of the seven-segment displays. The displays may require drivers. inverters. and resIstors. depending on their polantv and configuration. 

The hardware is organized as shown In Figure 16-1. Output lines O. 1, and 2 are used to scan the kevboard. Input lines O. 1. 2, and 3 are used to determine whether anv keys have been pressed. Output lines 0, 1, 2, and 3 are used to send BCD digits to the sevensegment decod.er/dnvers. Output line 4 IS used to activate the LED displays (if line 4 IS '1', the displays are lit). Output line 5 is used to select the left or right displav: output line 5 is '1' if the left display IS being used, '0' if the right display is being used. Thus. the common line on the left display should be active if line 4 is '1' and line 5 is '1', while the common line on the right display should be active if line 4 is '1' and line 5 IS '0' Output line 6 controls the right-hand decimal POint on the left display. It may be dnven with an inverter or simplv left on. 

**Keyboard Connections:** The keyboard IS a Simple calculator keyboard available for 50¢ from a local source. It consists of 12 unencoded key-switches arranged in four rows of three columns each. Since the wiring of the keyboard does not cOincide with the observed rows and columns. the program uses a table to Identifv the keys. Tables 16-1 and 16-2 contain the Input and output connections for the keyboard. The deCimal point key is present for operator convenience and for future expansion: the current program does not actually use the kev. 

In an actual application. the kevboard would require pullup resistors to ensure that the inputs would actuallv be read as logic '1's when the keys were not being pressed. It would also require current-limiting resistors or diodes on the output port to avoid damaging the drivers In the case where two outputs were dnvlng against each other. This could occur if two kevs in the same row were pressed at the same time. thus connecting two different column outputs. 

**16-1**

---

<!-- page:603 -->
<!-- Start of picture text -->
87 r--(not usedl
8e
Output 8S
Port 84
(PIO 83
Port 81 82
8 1
So
~ I r If
Co C1 c 2 00 0  1 02 0 3 DO 0 1 02 0 3
I
A3 R3 I OP I
Input Display Display
Port A2 R2 KeYboard and and
Port(PiaAI A  1 R1 Driver Hefti Driyer(rightl
Ao RO
Common Common
I
I
lL=D lb
<!-- End of picture text -->

Figure 16-1, Digital Stopwatch I/O Configuration 

Table 16-1, Input Connections for Stopwatch Keyboard 

|Input Bit|Kevs Connected|
|---|---|
|0|'3', '5', 'S'|
|1|'2' '6', 'g'|
|2|'0', '1', '7'|
|3|'4' '.., 'GO'|

Table 16-2, Output Connections for Stopwatch KeYboard 

|Output Bit|Keys C|onnected|
|---|---|---|
|0|'0', '2',|'3', '4'|
|1|'1' 'S',|'g' 'GO'|
|2|'5', '6',|_'1',_ '..|

**16-2**

---

<!-- page:604 -->
###### General Program Flowchart: 

<!-- Start of picture text -->
Initialization
Identify
key closure
Save key value Count time on LEOs
<!-- End of picture text -->

16-3

---

<!-- page:605 -->
**Display Connections:** The displays are seven-segment displays with their own integral decoders. A typical example would be the Texas Instruments TIL309 device. which has an Internal TTL MSI chip with latch. decoder. and driver. Clearly. standard seven-segment displays would be cheaper but would require some additional software (the seven-segment conversion routine shown In Chapter 7). Data is entered into the display as a single binary coded deCimal digit; the digits are represented as shown in Figure 11-15. The deCimal POint is a single LED that is turned on when the deCimal POint Input is a logic '1' You can find more information about displays in References 10 and 11 at the end of this chapter. 

###### Program Description:
The program IS modular and has several subroutines. The emphaSIS IS on clanty and generality rather than efficiency; obViously. the program does not utilize the full capabilities of the Z80 processor. Each section of the listing will now be described In detail. 

- 1) **Introductory Comments** 

The Introductory comments fully describe the program; these comments are a reference so that other users can easily apply. extend. and understand the program. Standard formats. indentations. and spacings Increase the readability of the program. 

###### 2) **Variable Definitions** 

All vanable definitions are placed at the start of the program so that they can easily be checked and changed. Each vanable IS placed in a list alphabetically With other variables of the same type; comments describe the meaning of each vanable. The categones are; 

- a) Memory system constants that may vary from system to system depending on the memory space allocated to different programs or types of memones 

- b) Temporary storage (RAM) used for vanables 

- cl I/O (PIO) port addresses 

- d) Definitions 

The memory system constants are placed In the definitions so that the user may relocate the program. temporary storage. and memory stack without making any other changes. The memory constants can be changed to accommodate other programs or to cOincide With a particular system's allocation of ROM and RAM addresses. 

Temporary storage IS allocated by means of DEFS (Define Storage) pseudo-operations. An ORG (ongln) pseudo-operation places the temporary storage locations in a particular part of memory. No values are placed in these locations so that the program could eventually be placed In ROM or PROM and the system could be operated from power-on reset Without reloading. 

Each port address occupied by a PIO is named so that the addresses can easily be changed to handle vaned configurations. The naming also serves to clearly distinguish control registers from data registers. 

The definitions clarify the meaning of certain constants and allow parameters to be changed easily. Each definition is given in the form (binary. hex. octal. ASCII. or decimailin which ItS meaning IS the clearest. Parameters (such as debounce time) are placed here so that they can be varied With system needs. 

**16-4**

---

<!-- page:606 -->
- 3) **Initialization** 

Memory location 0 (the reset location on the zao microprocessor) contains a lump to the starting address of the main program. The main program can thus be placed anywhere in memory and reached via a "RESET" signal. 

The initialization consists of four steps: 

   - al Place a starting value In the Stack Pointer. The Stack IS used only to store subroutine return addresses. 

   - b) Configure the PIO control registers. 

   - cl Start the number of digit keys pressed at zero. 

   - dl Initialize the location where the next digit key pressed will be saved to the start of the digit key array. An indirect procedure IS used. in which KEYAD contains the address in which the next digit will be placed. Each time a digit key is recognized. the contents of KEYAD are incremented so that the next digit key will be placed Into the next memory location. 

- 4) **Look for Key Closure** 

   - **Flowchart:** 

<!-- Start of picture text -->
Ground all keyboard
columns
<!-- End of picture text -->

Key closures are Identified by grounding all the keyboard columns and then checking for grounded rows (j.e.. column-to-row sWitch closures). Note that the program does not assume that the unused input bits are all high: Instead. the bits attached to the keyboard are isolated with a logical AND instruction. 

- 5) **Debounce Key** 

The program debounces the key closure in software by waiting for two milliseconds. This is usually long enough for a clean contact to be made. Subroutine DELAY Simply counts with Register C for 1 millisecond. The number of milliseconds IS In the Accumulator. DELAY would have to be adjusted if a slower clock or slower memories were being used. You could make the change simply by redefinIng the constant MSCNT. 

**16-5**

---

<!-- page:607 -->
###### 6) **Identify Key Closure** 

###### Flowchart:
<!-- Start of picture text -->
Ground a keyboard
column bV output of
(pattern pOinter)
Yes
"crement BV ta -e Increment key teble
pointer of keys by in a the numba column pointer by 1
(KeOL) Increment Shift keyboar,f input
attern pointer b 1 right 1 bit
Key 10 =
(key table pointer)
Use key table pOinter
to get key 10
<!-- End of picture text -->

The particular key closed IS Identified by grounding single columns and observing whether a closure is found. Once a closure IS found (so the key column is known). the key row can be determined by shifting the input. 

The patterns required to ground single keyboard columns are in a table PATT In memory. The final pattern In the table IS a marker (ECODE) which Indicates that all the columns have been grounded Without a closure being found. This pattern also Indicates to the main program that the closure could not be identified (e.g.. the key closure ended or a hardware error occurred before we could find the closure). 

**16-6**

---

<!-- page:608 -->
The key Identifications are in table KTAB In memory. The keys In the first column (attached to the least significant output bit) are followed by those In the second column. etc. 

###### IKEY1 ~ 

Within a column. the key In the row attached to the least Significant Input bit is first. etc. Thus. each time a column is scanned without finding a closure. the number of keys in a column (NROWS) must be added to the key table pOinter In order to move to the next column. The key table pointer is also Incremented by one before each bit in the row Inputs IS examined: this process stops when a zero input IS found. Note that the key table pointer IS started one location before the table. since it is always Incremented once in the search for the proper row. If we cannot Identify the key closure. we simplY Ignore It and look for another closure. 

###### 7) **Act on Key Identification** 

If the program has enough digits (two In thiS simple caseL It looks only for the GO key and Ignores all other keys. If it finds a digit key. it saves the value In the key array. increments the number of digit keys pressed. and Increments the key array pOinter. 

If the entry is not complete. the program must wait for the key closure to end so that the system will not read the same closure again. The user must wait between key closures (i.e.. release one key before pressing another one!' Note that the program will Identify double key closures as one key or the other. depending on which closure the Identification routine finds first. An improved version of thiS program would display digits as they were entered and would allow the user to omit a leading or trailing zero. (i.e.. key in ..... "7". "GO" to get a count of seventenths of a minute!' 

###### 8) **Set Up Display Output** 

The digits are placed in registers or memorv locations With bit 4 set so that the output is' sent to the displays. Bits 5 and 6 are set for the most significant digit to direct the output to the left display and to turn on the deCimal point. 

###### 9) **Pulse the LED Displays** 

Each display is turned on for two milliseconds. ThiS process IS repeated 1500 times in order to get a total delay of 0.1 minutes. or 6 seconds. The pulses are frequent enough so that the LED displays appear to be lit continuously. 

**16-7**

---

<!-- page:609 -->
###### 1O} **Decrement Display Count** 

###### Flowchart:
<!-- Start of picture text -->
Right Display =  Right
Display - 1
Left Display =
Left Display - 1
Yes
End of timer
Right Display  = 9 program
<!-- End of picture text -->

The value of the less significant digit is reduced by one. If this affects bit 4 (LEDON - used to turn the displays on), the digit has become negative. A borrow must then be obtained from the more significant digit. If the borrow from the more significant digit affects bit 4. the count has gone past zero and the countdown is finished. Otherwise, the program sets the value of the less Significant digit to 9 and continues. 

Note that comments describe both sections of the program and indiVidual statements. The comments explain what the program IS dOing, not what specific Instruction codes do. Spacing and indentation have been used to Improve readability. 

**16-8**

---

<!-- page:610 -->
;PROGRAM NAME: TIMER ;DATE OF PROGRAM: 10/24/78 ;PROGRAMMER; LANCE A. LEVENTHAL ;PROGRAM REQUIREMENTS: D1 (209) BYTES ;RAM REQUIREMENTS: 5 BYTES ;1/0 REQUIREMENTS: 1 INPUT PORT. 1 OUTPUT PORT (1 zao PIO) 

- .THIS PROGRAM IS A SOFTWARE TIMER WHICH ACCEPTS INPUTS FROM A CALCULATOR-LIKE KEYBOARD AND THEN PROVIDES A STOPWATCH 

- COUNTDOWN ON TWO 7-SEGMENT LED DISPLAYS IN MINUTES AND TENTHS 

- OF MINUTES 

;KEYBOARD 

;A 12-KEY KEYBOARD IS ASSUMED 

.THREE COLUMN CONNECTIONS ARE OUTPUTS FROM THE PROCESSOR 

- SO THAT A COLUMN OF KEYS CAN BE GROUNDED 

;FOUR ROW CONNECTIONS ARE INPUTS TO THE PROCESSOR SO THAT · COMPLETED CIRCUITS CAN BE IDENTIFIED 

;THE KEYBOARD IS DEBOUNCED BY WAITING FOR TWO MILLISECONDS 

- AFTER A KEY CLOSURE IS RECOGNIZED 

- ;A NEW KEY CLOSURE IS IDENTIFIED BY WAITING FOR THE OLD ONE TO END SINCE NO STROBE IS USED 

- :THE KEYBOARD COLUMNS ARE CONNECTED TO BITS 0 TO 2 OF THE PIO B PORT 

- THE KEYBOARD ROWS ARE CONNECTED TO BITS 0 TO 3 OF THE PIO A PORT 

;DISPLAYS 

;TWO 7-SEGMENT LED DISPLAYS ARE USED WITH SEPARATE DECODERS 

- (7447 OR 7448 DEPENDING ON THE TYPE OF DISPLAY) 

.THE DECODER DATA INPUTS ARE CONNECTED TO BITS 0 TO 3 OF THE PIO B PORT 

;BIT 4 OF THE PIO B PORT IS USED TO ACTIVATE THE LED 

- DISPLAYS (BIT 4 IS 1 TO SEND DATA TO LEDS) 

;BIT 5 OF THE PIO B PORT IS USED TO SELECT WHICH 

- LED IS BEING USED (BIT 5 IS 1 IF THE LEADING DISPLAY 

IS BEING USED. 0 IF THE TRAILING DISPLAY IS BEING USED) 

;BIT 6 OF THE PIO B PORT IS USED TO LIGHT THE DECIMAL 

- POINT LED ON THE LEADING DISPLAY (BIT 6 IS 1 IF 

- THE DISPLAY IS TO BE LIT) 

;METHOD 

;STEP 1 - INITIALIZATION 

THE MEMORY STACK POINTER (USED FOR SUBROUTINE RETURN 

   - ADDRESSES) IS INITIALIZED. THE NUMBER OF DIGIT KEYS PRESSED IS SET 

- TO ZERO. AND THE ADDRESS INTO WHICH THE NEXT DIGIT KEY 

- IDENTIFICATION WILL BE PLACED IS INITIALIZED TO THE FIRST ADDRESS 

- IN THE DIGIT KEY ARRAY 

;STEP 2 - LOOK FOR KEY CLOSURE 

ALL KEYBOARD COLUMNS ARE GROUNDED AND THE KEYBOARD ROWS ARE EXAMINED UNTIL A CLOSED CIRCUIT IS FOUND 

**16-9**

---

<!-- page:611 -->
:STEP 3 - DEBOUNCE KEY CLOSURE 

A WAIT OF 2 MS IS INTRODUCED TO ELIMINATE KEY BOUNCE 

:STEP 4 - IDENTIFY KEY CLOSURE 

- THE KEY CLOSURE IS IDENTIFIED BY GROUNDING SINGLE KEYBOARD COLUMNS AND DETERMINING THE ROW AND COLUMN OF THE KEY CLOSURE. A TABLE IS USED TO ENCODE THE KEYS ACCORDING TO THEIR ROW AND COLUMN NUMBER 

- IN THE KEY TABLE, THE DIGITS ARE IDENTIFIED BY THEIR VALUES, 

THE DECIMAL POINT KEY IS NO, 10, AND THE "GO" KEY IS NO, 11 

:STEP 5 - SAVE KEY CLOSURE 

- DIGIT KEY CLOSURES ARE SAVED IN THE DIGIT KEY ARRAY UNTIL TWO DIGITS HAVE BEEN IDENTIFIED, DECIMAL POINTS, FURTHER DIGITS, AND CLOSURES OF THE "GO" KEY BEFORE TWO DIGITS HAVE BEEN IDENTIFIED ARE IGNORED 

AFTER TWO DIGITS HAVE BEEN FOUND, THE "GO" KEY IS USED TO START THE COUNTDOWN PROCESS 

- :STEP 6 - COUNT DOWN TIMER INTERVAL ON LEDS 

   - A COUNTDOWN IS PERFORMED ON THE LEOS WITH THE LEADING DIGIT REPRESENTING THE REMAINING NUMBER OF MINUTES AND THE TRAILING DIGIT REPRESENTING THE REMAINING NUMBER OF TENTHS OF MINUTES 

TIMER VARIABLE DEFINITIONS 

:MEMORY SYSTEM CONSTANTS 

|BEGIN|EQU|50H|:BEGIN IS STARTING MEMORY LOCATION
FOR PROG|
|---|---|---|---|
|LASTM
TEMP
:RAM TE|EQU
EQU
MPORARY 
ORG|1000H
800H
 STORAGE
TEMP|:LASTM IS STARTING STACK ADDRESS
:TEMP IS START OF RAM STORAGE|
|KEYAD:|DEFS|2|:KEYAD HOLDS THE ADDRESS IN THE
DIGIT KEY ARRAY IN WHICH THE
IDENTIFICATION OF THE NEXT DIGIT
,
KEY WILL BE PLACED|
|KEYNO:|DEFS|2|:KEYNO IS THE DIGIT KEY ARRAY - IT
,
HOLDS THE IDENTIFICATIONS OF THE
,
DIGIT KEYS THAT HAVE BEEN PRESSED|
|NKEYS:|DEFS||:NKEYS HOLDS NUMBER OF DIGIT KEYS
,
PRESSED|
|:1/0 UNIT|S AND PIO|ADDRESSES||

|PIODRA
PIOCRA|EQU
EQU|OEOH
OE2H|:INPUT PIO FOR KEYBOARD|
|---|---|---|---|
|PIODRB|EQU|OE1H|:OUTPUT PIO FOR KEYBOARD AND
,
DISPLAY|
|PIOCRB|EQU|OE3H||
|:DEFINIT|IONS|||
|DECPT|EQU|6|;BIT POSITION TO TURN ON DECIMAL
POINT LED|

**16-10**

---

<!-- page:612 -->
|ECODE|EQU|OFFH|;ERROR CODE IF 10 ROUTINE DOES NOT FIND
KEY|
|---|---|---|---|
|GOKEY|EQU|11|;IDENTIFICATION NUMBER FOR "GO" KEY|
|LEDON|EQU|4|;BIT POSITION TO SEND OUTPUT TO LEOS|
|LEDSL|EQU|5|;BIT POSITION TO SELECT LEADING
DISPLAY|
|MSCNT|EQU|OF9H|:COUNT NEEDED TO GIVE 1 MS DELAY TIME|
|MXKEY|EQU|2|:MAXIMUM NUMBER OF DIGIT KEY
CLOSURES USED|
|NROWS|EQU|4|;NUMBER OF ROWS IN KEYBOARD OR KEYS
IN COLUMN|
|OPEN|EQU|00001111B|;INPUT FROM KEYBOARD IF NO KEY
CLOSED|
|TPULS|EQU|2|:NUMBER OF MS BETWEEN DIGIT DISPLAYS|
|TWAIT|EQU|2|:NUMBER OF MS TO DEBOUNCE KEYS|

ORG 0 

;RESET ROUTINE TO REACH TIMER PROGRAM 

JP BEGIN ;FIND TIMER PROGRAM 

;INITIALIZATION OF TIMER PROGRAM 

|ORG|BEGIN||
|---|---|---|
|LD|A.01001111B|;MAKE PIO PORT A INPUT|
|OUT|(PIOCRA).A||
|LD|A.00001111 B|;MAKE PIO PORT BOUTPUT|
|OUT|(PIOCRBLA||
|LD|SP.LASTM|;PUT STACK AT END OF MEMORY|
|SUB
|A
||
|LD|(NKEYS).A|:NUMBER OF DIGIT KEYS PRESSED = ZERO|
|LD
|HL.KEYNO
|;STARTING LOCATION FOR DIGIT KEYS|
|LD|(KEYAD).HL||

;SCAN KEYBOARD LOOKING FOR KEY CLOSURE 

START CALL SCANC ;WAIT FOR KEY CLOSURE 

;WAIT FOR KEY TO BE DEBOUNCED 

|LD|A.TWAIT|:GET DEBOUNCE TIME IN MS
|
|---|---|---|
|CALL
 WHICH|DELAY
 KEY WAS PRE|:WAIT FOR KEY TO STOP BOUNCING
SSED|
|CALL
CP|IDKEY
ECODE|IDENTIFY KEY CLOSURE
WAS KEY CLOSURE IDENTIFIED?|
|JR|Z.START|NO. WAIT FOR ANOTHER CLOSURE|

;IDENTIFY WHICH KEY WAS PRESSED 

;ACT ON KEY IDENTIFICATION 

**16-11**

---

<!-- page:613 -->
|LD|B,A|;SAVE KEY NUMBER|
|---|---|---|
|LD|HL,NKEYS|;CHECK FOR MAXIMUM NUMBER OF DIGIT
KEYS|
|LD|A,(HU||
|CP|MXKEY|;HAS MAXIMUM BEEN REACHED?|
|JR|Z,KEYF|;YES, LOOK FOR GO KEY|
|LD|A,B|;NO, LOOK FOR DIGIT KEYS ONLY|
|CP|10|;IS THIS KEY A DIGITI|
|JR|NC,WAITK|;NO, IGNORE IT|
|INC|(HU|;YES, INCREMENT DIGIT KEY COUNTER|
|LD
LD|HL,(KEYAD)
(HU,A|;SAVE KEY NUMBER IN ARRAY|
|INC|HL||
|LQ|(KEYADl.HL||

:WAIT FOR CURRENT KEY CLOSURE TO END 

WAITK: CALL SCANO ;WAIT FOR KEY TO BE RELEASED JR START ;GO LOOK FOR NEXT KEY 

;LOOK FOR GO KEY IF ENOUGH DIGITS FOUND 

KEYF LD A,B ;GET NUMBER OF KEY PRESSED CP GOKEY ;IS IT "GO" KEY? JR NZ,WAITK ;NO, IGNORE IT 

;PUT DIGITS INTO REGISTERS FOR DISPLAY 

|LD|HL,KEYNO||
|---|---|---|
|LD|D,(HU|;GET LEADING DIGIT|
|SET|DECPT,D|;TURN ON DECIMAL POINT|
|SET|LEDON,D|;SET OUTPUT TO LEOS|
|SET|LEDSL,D|;SELECT LEADING DISPLAY|
|INC|HL||
|LD|E,(HL)|;GET TRAILING DIGIT|
|SET|LEDON,E|;SET OUTPUT TO LEOS|

;PULSE THE LED DISPLAYS 

|LEDLP'|LD
LD|C,PIODRB
H,6|;GET OUTPUT PORT ADDRESS
;SET COUNTERS FOR 6 SECONDS|
|---|---|---|---|
|TLOOP:|LD|B,250||
|LDPUL.|OUT|(C),D|;OUTPUT LEADING DIGIT TO LED 1|
||LD
CALL|A.TPULS
DELAY
|;DELAY BETWEEN DIGITS
|
||OUT|(Cl.E|;OUTPUT TRAILING DIGIT TO LED 2|
||LD
CALL|A.TPULS
DELAY|;DELAY BETWEEN DIGITS|
||DJNZ
DEC|LDPUL
H||
||JR|NZ.TLOOP||

;DECREMENT COUNT ON LED DISPLAYS 

**16-12**

---

<!-- page:614 -->
|DEC|E|COUNT DOWN TRAILING DIGIT|
|---|---|---|
|BIT|LEDON.E|IS TRAILING DIGIT PAST ZERO?|
|JR|NZ.LEDLP|NO. CONTINUE|
|DEC|D|COUNT DOWN LEADING DIGIT|
|BIT|LEDON.D|:IS LEADING DIGIT PAST ZERO?|
|JP|Z.BEGIN|;YES. WAIT FOR NEXT TIMING TASK|
|LD|E.9|;NO. SET TRAILING DIGIT TO 9|
|SET|LEDON.E|:SET OUTPUT TO LEDS|
|JR|LEDLP|:RETURN TO DISPLAY SECTION|

;SUBROUTINE SCANC SCANS THE KEYBOARD WAITING FOR A KEY CLOSURE ;ALL KEYBOARD INPUTS ARE GROUNDED 

SCANC; SUB A ;GROUND ALL KEYBOARD COLUMNS OUT (PIODRBl.A IN A.(PIODRA) AND OPEN ;IGNORE UNUSED INPUTS CP OPEN ;ARE ANY KEYS CLOSED? JR Z.SCANC ;NO. CONTINUE SCANNING RET 

;SUBROUTINE DELAY WAITS FOR THE NUMBER OF MILLISECONDS SPECIFIED . IN REGISTER A 

DELAY EXX ;SAVE USER REGISTERS DLYl LD C.MSCNT ;LOAD REGISTER C FOR 1 MS WTLP' DEC C :WAIT 1 MS JR NZ.WTLP DEC A ;COUNT DOWN NUMBER OF MS JR NZ.DLYl EXX ;RESTORE USER REGISTERS RET 

;SUBROUTINE IDKEY DETERMINES THE ROW AND COLUMN NUMBER OF THE . KEY CLOSURE AND IDENTIFIES THE KEY BY USING A TABLE 

IDKEY LD BC.PATT ;POINT TO SCAN PATTERNS LD HL.KTAB-l ;START KEY TABLE POINTER LD DE.NROWS ;GET NUMBER OF KEYS IN A COLUMN 

;SCAN KEYBOARD COLUMNS SUCCESSIVELY LOOKING FOR CLOSURE 

|FCOL.|LD|A.(BC)|:GET PATTERN TO GROUND COLUMN|
|---|---|---|---|
||CP|ECODE|;ALL COLUMNS SCANNED?|
||RET|Z|:YES. RETURN WITH ERROR CODE|
||OUT|(PIODRBl.A|;SCAN COLUMN|
||IN|A,(PIODRA)||
||AND|OPEN|;IGNORE UNUSED INPUTS|
||CP|OPEN|;ANY KEYS IN THIS COLUMN CLOSED?|
||JR|NZ.FROW|YES. GO DETERMINE CLOSURE ROW|
||ADD|HL.DE|NO. MOVE KEY TABLE POINTER TO
NEXT COLUMN|
||INC
JR|BC
FCOL|POINT TO NEXT SCAN PATTERN|

**16-13**

---

<!-- page:615 -->
:DETERMINE ROW NUMBER OF CLOSURE 

FROW' INC HL :MOVE KEY TABLE POINTER TO NEXT ROW RRCA :NEXT ROW GROUNDED? JR C,FROW :NO, KEEP LOOKING :IDENTIFY KEY FROM TABLE LD A,(HL) :GET KEY NUMBER RET 

:SCAN PATTERNS USED TO GROUND ONE COLUMN AT A TIME 

:ERROR PATTERN USED TO INDICATE THAT ALL COLUMNS HAVE BEEN SCANNED :THE COLUMN ATTACHED TO OUTPUT BIT 0 IS SCANNED FIRST, THEN THE ONE ATTACHED TO OUTPUT BIT 1. ETC. 

PATT DEFB 00000110B DEFB 00000101B DEFB 00000011B DEFB ECODE 

:KEYBOARD TABLE 

:COLUMNS ARE PRIMARY INDEX, ROWS SECONDARY INDEX :THE KEYS IN THE COLUMN ATTACHED TO OUTPUT BIT 0 ARE FOLLOWED BY THOSE IN THE COLUMN ATTACHED TO OUTPUT BIT 1, ETC. WITHIN A COLUMN. THE KEY ATTACHED TO INPUT BIT 0 IS FIRST FOLLOWED 

. BY THE ONE ATTACHED TO INPUT BIT 1. ETC. 

:THE DIGIT KEYS ARE 0 TO 9, DECIMAL POINT IS 10, GO IS 11 

KTAB: DEFB 3 :CO,RO DEFB 2 :CO,R1 DEFB 0 :CO,R2 DEFB 4 :CO,R3 DEFB 8 :C1.RO DEFB 9 :C1.R1 DEFB 1 :C1.R2 DEFB 11 :C l.R3 DEFB 5 :C2.RO DEFB 6 :C2.R1 DEFB 7 :C2,R2 DEFB 10 :C2,R3 

:SUBROUTINE SCANO SCANS THE KEYBOARD WAITING FOR KEY CLOSURE TC END SO NEXT CLOSURE CAN BE FOUND 

SCANO: SUB A :GROUND ALL KEYBOARD COLUMNS OUT (PIODRB),A IN A,(PIODRA) AND OPEN ;IGNORE UNUSED INPUTS CP OPEN :ARE ANY KEYS STILL CLOSED? JR NZ,SCANO :YES, CONTINUE SCANNING RET END 

**16-14**

---

<!-- page:616 -->
###### PROJECT #2: A Digital Thermometer
**Purpose:** This project IS a digital thermometer which shows the temperature in degrees Celsius on two seven-segment displays. 

**Hardware:** The project uses one input port and one output port. two seven~segment displays, a 74LS04 Inverter. a 74LSOO NAND gate or a 74LS08 AND gate depending on the polarity of the displays. an Analog Devices AD7570J 8-bit monolithic _AID_ converter, an LM311 comparator. and various peripheral drivers, resistors. and capacitors as required by the displays and the converter. (See Chapter 11 and Reference 1 at the end of this chapter for discussions of _AID_ converters,) 

Figure 16-2 shows the organization of the hardware. Output line 7 from PIO Port B IS used to send a Start Conversion signal to the _AID_ converter. Input lines 0 through 7 are attached directly to the eight digital data lines from the converter. Output lines 0 through 3 are used to send BCD digits to the seven-segment _decoder/drlvers._ Output line 4 activates the displays and output line 5 selects the left or right display (line 5 IS '1' for the left display). 

The analog part of the hardware is shown In Figure 16-3. The thermistor simply provides a resistance that depends on temperature. Figure 16-4 IS a plot of the resistance and Figure 16-5 shows the range of current values over which the resistance is 

**THERMOMETER ANALOG** **HARDWARE** 

linear. The conversion to degrees Celsius in the program IS performed with a calibration table. The two potentiometers can be adjusted to scale the data properly. A clock for the _AID_ converter is generated from an RC network. The values are R7=33 k!l and C1 =1000 pF. so that the clock frequency IS about 75 kHz. At this frequency. the maximum conversion time for eight bits IS about 50 microseconds. A much longer delay is allowed for conversion so that no check for the end of conversion is necessary. The 8- bit version of the converter reqUires the follOWing special connections. The eight data lines are DB2 through DB9 (DB1 IS always high during conversion and DBO low). The Short Cycle 8-bit Input (pm 26-SC8) is tied low so that only an 8-blt conversion IS performed. In the present case, High Byte Enable (pin 20-HBEN) and Low Byte Enable (pin 21-LBENl were both tied high so that the data outputs were always enabled. 

The _AID_ converter uses the successive approximation method to perform a conversion. The ADC's data register is connected to the mputs of an internal _01_ A converter whose output (available at OUT1 and OUT2) is compared to the analog input. When a conversion IS Initiated. the ADC logic sets the data register to all zeros with the exception of the most significant bit (MSB). which is set to one. If the analog input IS less than the resulting internally generated analog value. then the MSB IS reset to zero: otherWise It remains a one. The next most significant bit IS then set to one and the process repeated until all eight bits have been "tested" In thiS way. After the eighth cycle. the value m the register IS the value which most closely corresponds to the analog input. 

ThiS method IS fast. but it requires that the input be stable dUring the conversion process. Rapidly changing or nOIsy Inputs would require additional signal conditioning. The references at the end of this chapter describe more accurate methods for handling analog _1/0._ 

**16-15**

---

<!-- page:617 -->
<!-- Start of picture text -->
67  11- "1
6S '--Inot usedl
Output 6SI- + .... ..,
Port 64 1------t---lI..-r-------,
IPIO 631-----+--+-1-----......-1-+-----,
Port 61 6ZII------I----t-+------Gj,...-t---t--t------,
6 , 1------t----;-t-- Ip-t-t---;-+---,
BOII-------t----,H-- -j--t-t--t--j----,
Start
A7 - ConversIon
AS --f
Input AS --f Displav Displav
Port A4 --f AID and and
(PIO A3 101111t---t Converter Dnver Dover
Port AI AZ ---t lIeftl (rlghtl
A, ---t
Ao - Common
l~m""
Analog lnput---------'
<!-- End of picture text -->

Figure 16-2. I/O Configuration for a Digital Thermometer 

16-16

---

<!-- page:618 -->
<!-- Start of picture text -->
R6
50 kil
OFFSET ADJ
·15Va ......... .." O+15V
+15V +5 V
R5
2Mil
22
R3 R2
·10V REF V 200 il 2 VREFVCC V OUT1 oo 5kil
+5 V
OUT2
24
CLOCK COMP
+15 V
8
C1 AD7570J SRO (not usedl
JOOOPF AID 9
Rl Converter SYNC (not usedl
Thermistor 10
D89 A7
3 ANALOG 11
088 A6
INPUT
12
087 A5
+5V DB6 13 A4 To PIO
20 14 Port A
HBEN 085 A3
21 15
LBEN 084 A2
25 16
From PIO Port 8, bit 7 STRT 083 A1
28 17
Inot usedl BUSY DB2 AD
27 18
BSEN DB1 (not usedl
26 19
5e8 (not usedl
AGND
-::-0
Note: If positive VREF 's used, the ANALOG INPUT range '5 0 to ,VREF' and the
COMPARATOR's (.J Input should be connected to OUT1 Ipln 41 of the AD7570.
RT IS the thermistor. The analog mput from the vortage divider IS:
R 8 .15 Volt
R8 + RT
Since RF = 6B kil, the Input's: 1.02 Mil Volt
RT + 68 kil
RT has a m'OImum value of 34 kil (T=50"C. see Figure 16-41 so full scale ,510 Volt.
<!-- End of picture text -->

Figure 16-3. Digital Thermometer Analog Hardware 

**16-17**

---

<!-- page:619 -->
<!-- Start of picture text -->
l000000r-----------------------,
T(OC) R(Ohm)
0 365000
25 100 000
50 34 000
-- ---- --........ 100 6000
100 000 "Q.. ..... ... ..............
..........
..........  ....
10000 .... -1- .....
o 25 50
Temperature (OC)
<!-- End of picture text -->

Figure 16-4. Thermistor Characteristics (Fenwal GA51Jl Beadl 

<!-- Start of picture text -->
100  r-------------------------,
The curve is linear (i.e.. the resistance is
independent of current) for currents less
than 0.1 milliampere.
10
0.01 0.1 1.0
I (milliampere)
<!-- End of picture text -->

Figure 16-5. TYPical E-I Curve for Thermistor (25°Cl 

**16-18**

---

<!-- page:620 -->
###### General Program Flowchart'
<!-- Start of picture text -->
(
Start ,
Initializaoon
-* 'I
Send Start
ConversIon S!gnal
to AID converter
t
Wait1ms
t
Read data from
AID converter
t
Convert data to
degrees Celsius
t
DispIav
temperature on
LEOs fa< six seconds
I
<!-- End of picture text -->

**16-19**

---

<!-- page:621 -->
###### Program Description:
###### 1) **Initialization** 

Location 0 (the Z80 microprocessor RESET location) contains a Jump to the starting address of the main program.The initialization configures the PIO control registers and starts the Stack POinter at the highest address in RAM. The Stack is used onlv to store subroutine return addresses. 

###### 2) **Send START CONVERSION Signal to AID Converter** 

The CPU pulses the START CONVERSION line by first placing a '1' on line 7 of PIO Port B and then placing a '0' on that line. Each input from the converter requires a starting pu Ise. 

###### 3) **Wait 1 ms for Conversion** 

A delav of 1 ms after the START CONVERSION pulse guarantees a completed conversion. Actuallv, the converter takes onlv a maximum of 100 microseconds for an 8-bit conversion. We could reduce the delav by checking the BUSY signal from the converter. This Signal is either a '1' (conversion complete) or '0' (conversion In progress) if the BUSY ENABLE line is addressed. In the present case there is no reason to speed the conversion process. Clearly, interrupts could be used with BUSY tied to the PIO STROBE line. 

###### 4) **Read Data from AID Converter** 

Reading the data Involves a single input operation. We should note that the Analog Devices AD7570J has an Enable input and tristate outputs so that it could be tied directly to the microprocessor Data Bus. 

The 7570 converter is, of course, underutilized In thiS particular application, particularly since we are interfaCing it to the Z80 processor through a PIO. A simpler 8-bit _AID_ converter such as the National 5357 device would do the Job at lower cost this device IS available In an 18-pln package, has a START CONVERSION input, and provides tristate outputs. It also has output latches and an END OF CONVERSION output signal. 

**16-20**

---

<!-- page:622 -->
- 5) **Convert Data to Degrees Celsius Flowchart:** 

<!-- Start of picture text -->
Value = Data rec3ived
from AID converter
Index == 0
Pornter. "" Start of table
Yes
Index  = Index + 1
Temperature =  Index
Pointer =  Pointer + 1
<!-- End of picture text -->

The conversion uses a table that contains the largest input _value_ corresponding to a given temperature. The program searches the table, looking for a _value_ greater than or equal to the _value_ received from the converter. The first 

<!-- Start of picture text -->
USING A
CALIBRATION
TABLE
<!-- End of picture text -->

such value it finds corresponds to the required temperature: that IS, if the tenth entry is the first value larger than or equal to the data, the temperature is 10 degrees. ThiS search method IS inefficient but adequate for the present application. 

Note that we must keep the entry number In decimal rather than binary. The instruction sequenCe" ADD A.l . DAA" keeps the index as two decimal digits instead of a binary number. For example, the entry number after 9 (00001001 binary) will be decimal 10 (00010000 BCD) rather than binary ten (00001010). The reason for thiS IS that we plan to displav the temperature as two deCimal digits and would _have_ to convert it from binarv to deCimal otherwise. 

The table could be obtained by calibration or _bv_ a mathematical approximation. The calibration method IS simple, since the thermometer must be calibrated any- _wav·_ The table occupies one memory location for each temperature _value_ to be displayed.<sup>1</sup> 

To calibrate the thermometer. you must first adjust the potentiometers to produce the proper overall range and then determine the converter output values corresponding to specific temperatures. 

**16-21**

---

<!-- page:623 -->
- 6) **Prepare Data for Display Flowchart:** 

<!-- Start of picture text -->
Get feast significant
digit and sat
output to LEOs
Get most
significant digit
Set output to LEOs
<!-- End of picture text -->

<!-- Start of picture text -->
BLANKING
A LEADING
ZERO
<!-- End of picture text -->

The least significant digit is masked off. We set the bit that turns on the displays. The result IS saved In Register E. 

The only difference for the most significant digit IS that a leading zero IS blanked (i.e.. the displays show "blank _T_ rather than _"OT_ for 7°C). This simplY involves not setting the bit that turns on the displays if the digit is zero. The result IS saved In Register D. 

**16-22**

---

<!-- page:624 -->
- 7) **Display Temperature for Six Seconds Flowchart:** 

<!-- Start of picture text -->
Count =  TSAMP
Send most
significant digit
to left displav
Wait 2 ms
Send least
SIgnificant digit
to right display
Walt 2ms
Count =  Count - 1
<!-- End of picture text -->

Each display is pulsed often enougn so that It appears to be lit continuously. If TPULS were made longer (say 50 msl. the displays would appear to flash on and off. 

The program uses a 16-bit counter to count the time between temperature samples. The zao has instructions to increment or decrement 16-blt register pairs or index registers. However. these Instructions do not affect the flags. so there IS no way to directly determine when the counter reaches zero. So we make this determination by logically GRing the eight most significant and the eight least significant bits of the counter. If that result is zero. the 16-blt counter IS zero. 

**16-23**

---

<!-- page:625 -->
PROGRAM NAME: THERMOMETER DATE OF PROGRAM: 10/20/78 :PROGRAMMER: L.ANCE A. LEVENTHAL :PROGRAM MEMORY REQUIREMENTS: 1548YTES :RAM REQUIREMENTS. NONE :1/0 REQUIREMENTS: 1 INPUT PORT, 1 OUTPUT PORT (1 Z80 PIO) 

- :THIS PROGRAM IS A DIGITAL THERMOMETER THAT ACCEPTS INPUTS FROM AN A/D CONVERTER ATIACHED TO A THERMISTOR. CONVERTS THE INPUT 

- , TO DEGREES CELSIUS, AND DISPLAYS THE RESULTS ON TWO SEVEN-SEGMENT LED DISPLAYS 

:A/D CONVERTER 

THEA/D CONVERTER IS AN .ANALOG DEVICES 7570J MONOLITHIC CONVERTER WHICH PRODUCES AN 8-BIT OUTPUT .THE CONVERSION PROCESS IS STARTED BY A PULSE ON THE START · CONVERSION LINE (BIT 7 OF PIO PORT B) :THE CONVERSION IS COMPLETED IN 50 MICROSECONDS AND THE , DIGITAL DATA IS LATCHED 

:DISPLAYS 

.TWO SEVEN-SEGMENT LED DISPLAYS ARE USED WITH SEPARATE DECODERS : (7447 OR 7448 DEPENDING ON THE TYPE OF DISPLAY) ;THE DECODER DATA INPUTS ARE CONNECTED TO BITS 0 TO 3 OF PIO PORT B :BIT 4 OF PIO PORT B IS USED TO ACTIVATE THE LED DISPLAYS · (BIT 4 IS 1 TO SEND DATA TO LEDS) :BIT 5 OF PIO PORT B IS USED TO SELECT WHICH LED IS BEING · USED (BIT 5 IS 1 IF THE LEADING DISPLAY IS BEING USED. , 0 IF THE TRAILING DISPL.AY IS BEING USED) 

:METHOD 

:STEP 1 - INITIALIZATION · THE MEMORY STACK (USED FOR SUBROUTINE RETURN ADDRESSES) IS · INITIALIZED :STEP 2 - PULSE START CONVERSION LINE , THE A/D CONVERTER'S START CONVERSION LINE (BIT 7 OF PIO · PORT B) IS PULSED ;STEP 3 - WAIT FOR AID OUTPUT TO SETILE A WAIT OF 1 MS ALLOWS FOR COMPLETION OF THE CONVERSION ;STEP 4 - READ A/D VALUE. CONVERT TO DEGREES CELSIUS. , A TABLE IS USED FOR CONVERSION IT.'CONTAINS THE MAXIMUM INPUT VALUE FOR EACH TEMPERATURE READING ;STEP 5 - DISPLAY TEMPERATURE ON LEDS THE TEMPERATURE IS DISPLAYED ON THE LEOS FOR SIX SECONDS BEFORE ANOTHER CONVERSION IS PERFORMED 

.THERMOMETER VARIABLE DEFINITIONS 

:MEMORY SYSTEM CONSTANTS 

**16-24**

---

<!-- page:626 -->
|BEGIN
LASTM|EQU
EQU|50H
1000H|:STARTING ADDRESS OF MAIN PROGRAM
:STARTING ADDRESS FOR RAM STACK|
|---|---|---|---|
|:1/0 UNIT|S AND P|IO ADDRESSES||
|PIODRA
PIOCRA|EQU
EQU|OEOH
OEZH|:INPUT PIO FOR CONVERTER|
|PIODRB|EQU|OE1H|:OUTPUT PIO FOR DISPLAYS|
|PIOCRB|EQU|OE3H||
|:DEFINITI|ONS|||
|LEDON
LEDSL|EQU
EQU|4
5|:BIT POSITION TO SEND DATA TOLEDS
;BIT POSITION TO SELECT LEADING DISPLAY|
|MSCNT
STCON|EQU
EQU|OF9H
10000000B|;COUNT NEEDED TO GIVE 1 MS DELAY
;OUTPUT TO BRING START CONVERSION HIGH|
|TPULS
TSAMP|EQU
EQU|Z
1500|:DISPLAY PULSE LENGTH IN MS
;TSAMP IS THE NUMBER,OF TIMES THE
;DISPLAYS ARE PULSED.IN A
:TEMPERATURE SAMPLING PERIOD. THE
:LENGTH OF A SAMPLING PERIOD IS THUS
;Z*TPULS*TSAMP MILLISECONDS.THE FACTOR
:OF Z*TPULS IS INTRODUCED BY THE FACT
.THAT EACH OF ZDISPLAYS IS PULSED FOR
.TPULS MS|

ORG 0 

|:RESET ROUTINE TO|REACH THERMO|METER PROGRAM|
|---|---|---|
|JP|BEGIN|:FIND THERMOMETER PROGRAM|
|:INITIALIZATION OF|THERMOMETER|PROGRAM|
|ORG|BEGIN||
|LD
OUT|A.Ol00llllB
(PIOCRA).A|:MAKE PIO PORT A INPUT|
|LD
OUT|A.OOOOllll B
(PIOCRB).A|:MAKE PIO PORT BOUTPUT|
|LD|SP.LASTM|:PUT STACK AT END OF RAM|

|:PULSE|START|C|ONVERSION LINE||
|---|---|---|---|---|
|START:|LD||A.STCON||
||OUT||(PIODRBl.A|;SEND START CONVERSION HIGH|
||SUB||A||
||OUT||(PIODRBl.A|:SEND START CONVERSION LOW|

**16-25**

---

<!-- page:627 -->
:DELAY 1 MS FOR CONVERSION 

LD A.l :CONVERSION DELAY TIME IN MS CALL DELAY :WAIT FOR CONVERSION :READ DIGITAL DATA FROM CONVERTER IN A. (PIODRA) :GET DATA FROM _AID_ CONVERTER :CONVERT AID DATA TO 2 BCD DIGITS CALL CONVR :CONVERT DATA TO BCD :GET LEAST SIGNIFICANT DIGIT LD B.A :SAVE BCD DIGITS AND OFH :MASK OFF LSD SET LEDON.A :SET OUTPUT TO LEDS LD E.A :SAVE LSD IN REGISTER E 

:GET MOST SIGNIFICANT DIGIT. BLANK LEADING ZERO 

||LD
RRCA
RRCA
RRCA
RRCA|A.B|;RESTORE BCD DIGITS
:SHIFT MSD|
|---|---|---|---|
||AND
|OFH
|:MASK OFF MSD
|
||JR|Z.SVMSD
|:DON'T TURN DISPLAY ON IF VALUE ZERO
|
||SET
|LEDON.A
|:SET OUTPUT TO LEOS
|
||SET|LEDSL.A|:SELECT LEADING DISPLAY|
|SVMSD:|LD|D.A|:SAVE MSD IN REGISTER 0|
|:PULSE T|HE LED D|ISPLAYS||
||LD|C.PIODRB|:GET OUTPUT PORT ADDRESS|
||LD|HL.TSAMP|:GET 16-BIT PULSE COUNTER|
|DSPLY|OUT|(CLD|:OUTPUT LEADING DIGIT TO DISPLAY|
||LD
|A.TPULS
|:DELAY DISPLAY PULSE LENGTH|
||CALL|DELAY
||
||OUT
|(C).E
|:OUTPUT TRAILING DIGIT TO DISPLAY
|
||LD|A.TPULS
|:DELAY DISPLAY PULSE LENGTH|
||CALL|DELAY||
||DEC
|HL
|:COUNT DOWN 16-BIT COUNTER|
||LD
OR
|A.H
L
|:REMEMBER DEC HL DOES NOTSETZ FLAG|
||JR|NZ.DSPLY
|:CONTINUE PULSING DISPLAYS|
||JP|START|:GO SAMPLE TEMPERATURE AGAIN|

:SUBROUTINE DELAY WAITS FOR THE NUMBER OF MILLISECONDS SPECIFIED IN REGISTER A 

**16-26**

---

<!-- page:628 -->
DELAY: EXX ;SAVE USER REGISTERS DLY1< LD C,MSCNT ;LOAD REGISTER C FOR 1 MS DELAY WTLP: DEC C ;WAIT 1 MS JR NZ.wTLP DEC A :COUNT DOWN NUMBER OF MS JR NZ.DLY1 EXX :RESTORE USER REGISTERS RET 

;SUBROUTINE CONVR CONVERTS INPUT FROM _AID_ CONVERTER TO DEGREES , CELSIUS BY USING A TABLE. INPUT DATA IS IN THE ACCUMULATOR. 

, RESULT IS 2 BCD DIGITS IN THE ACCUMULATOR 

:REGISTERS USED: A,B,C,H.L 

|CONVR;|LD|HL,DEGTB|:GET BASE ADDRESS OF CONVERSION
,
TABLE|
|---|---|---|---|
||LD|B,A|;SAVE _AID_ INPUT|
||LD|C.O|:START DEGREES AT ZERO|
|CHVAL:|LD|A.(HL)|;GET ENTRY FROM TABLE|
||CP|B|;IS _AID_ INPUT BELOW ENTRY?|
||LD|A,C|;GET VALUE IN DEGREES CELSIUS|
||RET|NC|:YES, VALUE FOUND|
||ADD|A,l|:NO. ADD 1 TO DEGREES|
||DAA||;KEEP DEGREES IN BCD|
||LD|C.A||
||INC|HL||
||JR|CHVAL||

- :TABLE DEGTB WAS OBTAINED BY CALIBRATION WITH A KNOWN REFERENCE ;DEGTB CONTAINS THE LARGEST INPUT VALUE THAT CORRESPONDS TO A PARTICULAR TEMPERATURE READING (I.E., THE FIRST ENTRY IS DECIMAL 58 SO AN INPUT VALUE OF 58 IS THE LARGEST VALUE GIVING A ZERO 

- , TEMPERATURE READING - VALUES BELOW ZERO ARE DISPLAYED AS ZERO 

**16-27**

---

<!-- page:629 -->
|DEGTB:
DEFB|5B
|
|---|---|
|DEFB|61|
|DEFB|63|
|DEFB|66|
|DEFB|69|
|DEFB
|71
|
|DEFB
|74
|
|DEFB|77|
|DEFB
|80
|
|DEFB|84|
|DEFB
|87
|
|DEFB|90|
|DEFB
|93
|
|DEFB|97|
|DEFB|101|
|DEFB 
|104
|
|DEFB|108|
|DEFB 
|112
|
|DEFB 
|116
|
|DEFB 
|120
|
|DEFB 
|124
|
|DEFB|12B|
|DEFB 
|132
|
|DEFB|136|
|DEFB|141|
|DEFB|145|
|DEFB|149|
|DEFB|154|
|DEFB 
|158
|
|DEFB|163|
|DEFB 
|167
|
|DEFB|172|
|DEFB 
|177
|
|DEFB|181|
|DEFB 
|186
|
|DEFB 
|191
|
|DEFB 
|195
|
|DEFB|200|
|DEFB 
|204
|
|DEFB|209|
|DEFB 
|214
|
|DEFB|218|
|DEFB 
|223
|
|DEFB|227|
|DEFB 
|232
|
|DEFB|236|
|DEFB|241|
|DEFB 
|245
|
|DEFB|249|
|DEFB 
|253
|
|DEFB|255|
|END||

**16-28**

---

<!-- page:630 -->
###### References
1. A method that uses far less memory IS described In T. A. Selm. "Numencallnterpolatlon for Microprocessor-based Systems:' Computer Design. February 1978. pp. 111116. -- 

See also: 

2. Auslander. D. M. et al., "Direct Digital Process Control: Practice and Algonthms for Microprocessor ApplicatIOns:' Proceedings **----** of the IEEE. February 1978. pp. 199-208 

3. Bernstein. N.. "What to Look for In Analog Input/Output Boards:' Electronics. January 19. 1978. pp. 13-119 

4. Bibbero. R. J.. Microprocessors In Instruments and Control, Wiley. New York. 1977 

5. Burton. D. P. and A. L. Dexter. Microprocessor Systems Handbook. Analog Devices. Inc.. P.O. Box 796. Norwood. MA. 02062. 1977 

6. Finkel, J.. Computer-Aided ExpenmentatlOn. Wiley. New York. 1975 

- 7, Garrett. P H.. Analog Systems for Microprocessors and Minicomputers. Reston Publishing Co.. Reston. VA.. 1978 

8. Hnatek. E. R.. A User's Handbook of D/A and A/D Converters. Wiley. New York. 1976 

9. Mrozowskl. A.. "Analog Output Chips Shnnk A-D Conversion Software:' Electronics. June 23. 1977, pp. 130-133 

10. The Optoelectronics Data Book. Texas Instruments. Inc.. P,O, Box 5012. Dallas. TX.. 1978 

11. The Optoelectronic DeSigner's Catalog. Hewlett-Packard Inc.. 1820 Embarcadero Road. Palo Alto. CA. 94303.1978 

12. Peatman. J. B.. Microcomputer-based DeSign. McGraw-HilL New York. 1977 

13. Rony. P R. et aL. "Microcomputer InterfaCing: Sample and Hold DeVices:' Computer Design. December 1977. pp. 106-108 

14. Sheingold. D. H. ed.. Analog-Digital Conversion Notes. Analog DeVices. Inc.. P O. Box 796. Norwood. MA. 02062. 1977 

**16-29**

---

<!-- page:631 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:632 -->
###### Index of Instruction Descriptions
ADC A.data 3-43 ADC A.reg 3-44 ADC A.(HLI 3-45 ADC A.(lX + displ 3-45 ADC A.(ly + displ 3-45 ADC HL.rp 3-46 ADD Adata 3-47 ADD A.reg 3-48 ADD A.(HLI 3-49 ADD A.(lX + displ 3-49 ADD A(lY + displ 3-49 ADD HL.rp 3-50 ADD XY.rp 3-51 AND data 3-52 AND reg 3-53 AND IHLI 3-54 AND (IX + disp) 3-54 AND (lY + displ 3-54 81T b.reg 3-55 BIT b.(HLI 3-56 BIT b.(lX + displ 3-56 BIT b.IIY + disp) 3-56 CALL label 3-57 CALL conditlon.label 3-58 CCF 3-59 CP data 3-60 CP reg 3-61 CP IHLI 3-62 CP (IX + displ 3-62 CP (lY + displ 3-62 CPD 3-63 CPDR 3-64 CPI 3-65 CPIR 3-66 CPL 3-67 DAA 3-68 DEC reg 3-69 DEC rp 3-70 DEC IX 3-70 DEC IY DEC (HLI 3-71 DEC (IX + disp) 3-71 DEC !lY + disp) 3-71 DI 3-72 DJNZ disp 3-73 EI 3-73 EX AF.AF· 3-75 EX DE.HL 3-76 EX (SPI.HL 3-77 EX (SPl.IX 3-77 EX (SPl.IY 3-77 EXX 3-78 HALT 3-79 

1M 0 3-80 1M 1 3-80 1M 2 3-80 IN A.(portl 3-81 INC reg 3-82 INC rp 3-83 INC IX 3-83 INC IY 3-83 INC IH LI 3-84 INC !IX + disp) 3-84 INC !lY + displ 3-84 IND 3-85 INDR 3-85 INI 3-86 INIR 3-86 IN reg.(CI 3-87 

JP label 3-88 JP condition.label 3-89 JP (HLI 3-90 JP !IX) 3-90 JP !lY) 3-90 JR C.disp 3-91 JR disp 3-92 JR NC.disp 3-93 JR NZ.disp 3-93 JR Z.disp 3-94 

LD A.I 3-94 LD A.R 3-94 LD A.(addr) 3-95 LD Alrp) 3-96 LD ds!.src 3-97 LD HL,(addr) 3-98 LD rp.(addrl 3-98 LD IX.laddri 3-98 LD IY.(addri 3-98 LD I.A 3-99 LD R.A 3-99 LD reg.data 3-100 LD rp.data 3-101 LD IX.data 3-101 LD IY.data 3-101 LD reg.IHLI 3-102 LD reg.OX + disp) 3-102 LD reg.OY + disp) 3-102 LD SP.HL 3-103 LD SP.IX 3-103 LD SP.IY 3-103 LD laddrl.A 3-104 LD laddrl.HL 3-105 LD (addrl.rp 3-105 LD laddrl.xy 3-105 LD (HLI.data 3-107 LD (IX + displ.data 3-107 LD !lY + displ.data 3-107 

**_xv_**

---

<!-- page:633 -->
###### Index of Instruction
LD IHLI.reg 3-108 LD (IX + displ.reg 3-108 LD (lY + displ.reg 3-108 LD (rpl.A 3-109 LDD 3-110 LDDR 3-111 LDI 3-112 LDIR 3-113 NEG 3-113 NOP 3-114 OR data 3-115 OR reg 3-116 OR (HLI 3-117 OR (IX + displ 3-117 OR (lY + displ 3-117 OUT (Cl.reg 3-118 OUTD 3-119 OTDR 3-119 OUTI 3-120 OTIR 3-120 OUT (portl.A 3- 121 POP rp 3-122 POP IX 3-122 POP IY 3-122 PUSH rp 3-123 PUSH IX 3-123 PUSH IY 3-123 RES b.reg 3-124 RES B.IHLI 3-125 RES b.(lX + displ 3-125 RES b.(ly + displ 3-125 RET 3-126 RET cond 3-127 RETI 3-128 RETN 3-129 RL reg 3-130 RL (HLI 3-131 RL (IX + displ 3-131 RL (lY + displ 3-131 RLA 3-132 RLC reg 3-133 RLC (HLI 3-133 RLC (IX + displ 3-134 RLC (lY + displ 3-134 RLCA 3-135 

###### Descriptions (Continued)
RLD 3-136 RR reg 3-137 RR (HLI 3-138 RR (IX + displ 3-138 RR (lY + displ 3-13B RRA 3-139 RRC reg 3-140 RRC IHLI 3-141 RRC (Ix + displ 3-141 RRC (ly + displ 3-141 RRCA 3-142 RRD 3-143 RST n 3-144 SBC A.data 3-145 SBC A.reg 3-146 SBC A.IHLI 3-147 SBC A.(lX + displ 3-147 SBC A(lY + displ 3-147 SBC HLrp 3-14B SCF 3-149 SET b.reg 3-150 SET b.(HLI 3-151 SETb.(lX+displ 3-151 SET b.(lY + displ 3-151 SLA reg 3-152 SLA IHLI 3-153 SLA (Ix + displ 3-153 SLA (IY + displ 3-153 SRA reg 3-154 SRA (HLI 3-155 SRA (IX + displ 3-155 SRA (lY + displ 3-155 SRL reg 3-156 SRL (HLI 3-157 SRL (Ix + displ· 3-157 SRL (ly + displ 3-157 SUB data 3-158 SUB reg 3-159 SUB (HU 3-160 SUB (Ix + dispi 3-160 SUB (IY + displ 3-160 XOR data 3-161 XOR reg 3-162 XOR (HLI 3-163 XOR (IX + displ 3-163 XOR (IY + displ 3-163 

**_xvi_**

---

<!-- page:634 -->
###### Index
Accumulator. using the. 4-2 Add/Subtract flag. 8-7 .Address field. numbers and characters in. 3-172 Algebraic notation. 1-8 Algorithm multiplication. 8-8 simple sorting. 9-10 Allocating RAM. 2-7 Arithmetic and Logical Expressions. 2-10 ASCII characters. 2-10 handling data In. 6-1 Assembler. 1-5 arithmetic and logical operations. 3-172 chOOSing an. 1-6 meta-.2-14 mlcro-. 2-14 one-pass. 2-14 reSident. 2-14 two-pass. 2-14 Assembler directive. 2-4 Assembly language applications. 1-10 fields. 2-1 program. 1-5 

BasIc software delav. 11-8 BCD and blnarv. accuracv In. 8-8 Blanking a leading zero. 16-22 Block I/O instruction. 6-6 use of. 11-21 Block. moving data within. 7-8 Block search instructions. 6-6 Block transfer instructions. 8-4 Binary and BCD. accuracy In. 8-8 Binary instructions. 1-1 rounding. 8-24 Binary numbers. doubling and halving. 8-23 Bootstrap loader. 2-15 Bottom-up design. 13-44 BreakpOint. 14-2 insertion of. 14-3 RST as. 14-2 Buffer double buffering. 12-7 emptYing with Interrupts. 12-19 filling via Interrupts. 12-16 Buffer. emptYing with Interrupts. 12-19 CalibratIOn table. use of. 16-21 Character format. 11-81 Checklist. what to Include In. 14-10 Coding. 13-3 relative Importance of. 13-1 Commenting examples. 15-4 gUidelines. 15-2 techniques. 2-13 

questions for. 15-4 Common-anode or common-cathode displays. 11-43 Compiler. 1-7 cost of. 1-8 Computer program. 1-1 CO NO and ENDC pseudo-operations. 3-174 Control and status Information. 11-57 Control informatIOn. combining. 11-58 Credit verification terminal. structural program for. 13-38 Cross-assembler. 2-14 Dalsv chain device operation In. 12-10 Interrupts. advantages and disadvantages. 12-9 PIO Interrupts. 12-9 Data. forming classes of. 14-28 moving Within a block. 7-8 Data flowcharts. 13-19 Debouncing In software. 11-26 With cross-coupled NAND gates. 11-28 Debugging. 13-3 code conversion program. 14-6 interrupt-driven programs. 14-14 sort program. 14-6 use of test cases from. 14-27 DeCimal accuracy In binary. 8-4 adiust. 8-7 data or addresses. 2-9 rounding. 8-24 shift Instructions. 8-21 DEFB. DEFL. DEFM. DEFS. DEFW pseudooperaltlons. 3-170. 3-171 Definition list rules jor. 15-8 typical. 15-9 Definitions. placement of. 2-7 Delay loop constant. 11-10 Delimiters. 2-2 Direct memory access (DMA). 11-5 Disabling Interrupts. 12-25 Displays. common-anode or common-cathode. 11-43 DiVISion algOrithm. 8-12 Documentation. 13-3 of status and control transfer. 11-59 of subroutines. 10-2 package. 15-13 Double buffering. 12-7 8-blt summation. 5-3 8080A unused operation codes. 3-164 8080A/Z80 assembly level conversion. 3-164 

**_xvii_**

---

<!-- page:635 -->
**Index (Continued)** 

8080A/Z80 (continued) compatibility features. 3-164 incompatibilities. 3-164 8085/Z80 Incompatibililies. 3-165 ENDC and COND pseudo-operatIOns. 3-174 Error considerations. 13-5 Errors. common. 14-11 Example format. 4-1 Examples. gUidelines for. 4-1 Execution time. saving. 15-15 External references. 2-8 

Flowcharting advantages of. 13-17 credit verification. 13-22 disadvantages of. 13-18 sections. 13-22 switch and light system. 13-19 sWitch-based memorv loader. 13-20 Flowcharts data. 13-19 hints for use. 15-7 Format. 2-2 FORTRAN. 1-7 Full-duplex. 11-89 

General service routines. tasks for. 12-30 Hand assemblv. 1-5 Hand checking questions. 14-11 Handshake. 11-2 Hashing. 9-4 Hexadecimal loader. 1-3 Hexadecimal or octal. 1-3 High-level language advantages of. 1-9 applications for. 1-10 disadvantages of. 1-9 inefficiency of. 1-8 machine Independence. 1-7 overhead for. 1-9 portability of. 1-8 syntax of. 1-10 unsUitabilitv of. 1-10 

Index registers. use of. 7-7 Information hiding prlclple. 13-29 Initializing RAM. 2-8 Input. factors In. 13-4 Instructions defining a sequence of. 2-11 faster and slower executing. 3-164 Interfaces. standard. 11-103 Interfacing high-speed deVices. 11-5 medium-speed devices. 11-2 slow deVices. 11-2 Interrupts 

disabling. 12-2. 12-25 disadvantages of. 12-2 enabling. 12-2 emptYing a line buffer with. 12-19 handling bv monitors. 12-13 Inputs. 12-2. 12-3 Instruction. 12-3 keyboard. 12-14 modes. 12-4 non-maskable. 12-2. 12-3 On particular microcomputers. 12-13 PIO. 12-6. 12-7 reasoning behind. 12-1 510.12-26.12-10 start bit interrupt. 12-28 systems. characteristics of. 12-1 I/O and memory. 11-1 categories. 11-1 driver. 11-18 Instruction examples. 11-19 instructions with absolute addreSSing. 11-18 Jumps. Indirect. 9-15 Key closure. waiting for. 11-62 Key table. 16-7 Keyboard errors. correcting. 13-14 Keyboard Interrupt 12-14 Kevboard routine. expanding the. 13-48 Keyboard scan. 11-60 Label field. 2-2 Labeling. rules of. 2-3 Labels chOice of. 2-3 In lump instructions. 2-2 Language levels application areas for. 1-10 future trends In. 1- 11 LED control. 11-39 Link editor. 2-15 Linking loaders. 2-15 Loader bootstrap. 2-15 hexadecimal. 1-3 linking. 2-15 memory. 13-10. 13-28 relocating. 2-15 Local or global variables. 2-13 Location counter. 2-7 LogiC analyzer. 14-9 Important features of. 14-10 Logical and arithmetiC expressions. 2-10 Machine language applicatIOns for. 1-10 program. 1-2 MACRO and ENDM pseudo-operations. 3-174 

**_xviii_**

---

<!-- page:636 -->
**Index (Continued)** 

Macro-assembler. 2-14 Macros advantages of. 2-12 disadvantages of. 2-12 Mamtenance and redesign. 13-3 Matrix kevboard. 11-60 Memory dump. 14-7 Memory loader error handling. 13-10 Memory map. typical. 15-8 Meta-assembler. 2-14 Micro-assembler. 2-14 Mnemonics. problems with. 1-4 Modular programmmg advantages of. 13-26 disadvantages of, 13-27 rules for. 13-30 Modularization pnnclples of. 13-27 switch and light system. 13-28 switch-based memorv loader. 13-28 verification terminal. 13-28 Multiplication algonthm. 8-8 Names choice of. 2-6. 15-2 defining. 2-6 use of. 2-6 Number svstems. 2-9 Numbers. self-checkin9. 8-17 Non-maskable interrupt. 12-2. 12-3 Object program. 1-2. 1-5 Octal or hexadeCimal. 1-3 One-pass assembler. 2-14 Operation codes. two-word. 3-164 Operator error connection in memorv loader. 13-10 Operator interaction. 13-6 ORG pseudo-operation. 3-171 Passmg parameters. 10-1 PIO addresses. 11-11 bidirectional mode. 11-15 control mode. 11-15 daisy cham signals. 12-9 directions m control mode. 11-15 mput mode. 11-15 mterrupts. enabling and disabling. 12-7 modes. 11-15. 11-16 output mode. 11-15 registers and control lines. 11-11 steps in configunng. 11-17 Polling. 12-2. 12-10 Polling interrupt svstems with SIOs. 12-10 Portabilitv. 1-6 Primed registers. saving values in. 12-16 Pnoritv.12-16 Problem definition. 13-3 

Processmg. factors m. 13-5 Program design. 13-3 basIc pnnciples of. 13-6 Programming gUidelines. 4-2 Pseudo-operations. 2-4 COND.3-174 DEF8.3-170 DEFL. 3-171 DEFM.3-170 DEFS.3-171 DEFW.3-170 END. 3-172 ENDC.3-174 ENDM.3-174 EQU.3-171 MACRO. 3-174 ORG.3-171 

RAM allocating. 2-7 initializmg. 2-8 Real-time clock. 12-20 frequency of. 12-20 prioritvof. 12-21 synchrOnization with. 12-20 Real time. mamtammg. 12-24 Receive routine. structured. 13-40 Redesign and maintenance. 13-3 Redesign. cost of. 15-14 Re-entrant subroutine. 10-2 References. external. 2-8 Register dumps. 14-4 Register Pair HL. using. 4-2 Relocating loader. 2-15 Relocation. 10-2 Relocation constant. 2-3 Reorganization. major or mmor. 15-14 Resident assembler. 2-14 Restart mstruction. 12-4 Return address. changing the. 12-16 Rollover. 11-69 RST as a breakpomt. 14-2 Searchmg methods. 9-6 Self-checking numbers. 8-17 Self-documentmg programs. rules for. 15-1 Seven-segment representations. 11-45 Sign propagation. 8-25 Simple sortmg algorithm. 9-10 Single-step. 14-1 Single-step mode. limitations of. 14-2 SIO addresses. 11-89 configuration. example of. 11-100 error status. 11-100 interrupt routine. 12-26 mterrupts.12-10 read and write register. address mg. 11-89 

**_xix_**

---

<!-- page:637 -->
###### Index (Continued)
SIO (continued) reset. 11-97 special features of. 11-97 Software developement, stages of. 13-1 Software simulator. 14-8 Source program. 1-5 Special Instructions. 4-3 Standard Interfaces. 11-103 Standard program library forms. 15-10 Standard TTY. 11-81 Start bit Interrupt. 12-28 Status and control transfers. documenting. 11-59 Status changes with instruction execution, 3-22 Status information, separating. 11-58 Stopwatch Input procedure. 16-1 Strobe. 11-5 Structures. examples of. 13-33 terminators for. 13-43 Structured kevboard routine, 13-38 Structured program for credit verification ter mlnal. 13-38 Structured programming advantages of. 13-35 basic structures of. 13-31 disadvantages of. 13-35 for sWitch-based memorv loader. 13-36 In SWitch and light system. 13-36 rules for, 13-43 when to use. 13-35 Structured receive routine. 13-40 Structed testing. 14-28 Stubs. 13-44 SUbroutine instructions. 10-1 Subroutine library. 10-1 SUbroutines. documenting. 10-2 SWitch and light error handling. 13-7 SWitch and light input. 13-6 SWitch and light outputs. 13-7 SWitch and light system. defining, 13-6 SWitch-based memory loader. defining. 13-8 SWitch bounce. 11-26 Symbol table. 2-6 Svnchronlzlng with I/O devices. 11-57 

Terminators for structures. 13-43 Testi ng. 13-3 arithmetic program. 14-29 

rules for, 14-29 sort program, 14-29 special cases. 14-28 Testing aids, 14-27 Testing, structured, 14-28 Thermometer analog hardware, 16-15 Timing incompatibilities, 3-165 Timing Intervals methods for producing. 11-8 uses of. 11-8 Timing method. choosing a, 11-8 Top-down design advantages of, 13-44 disadvantages of. 13-44 format for. 13-49 methods. 13-44 of SWitch and light system. 13-45 of switch-based memory loader. 13-46 of verification terminal. 13-47 Transmission errors correcting. 13,15 redUCing, 11-5 Transparent delay routine, 11-8 TTL encoder. uSing a. 11-34 TTY Interface. 11-81 receive mode. 11-81 standard TTY, 11-81 transmit mode. 11-86 Two-pass assembler 2-14 Two-word operation codes. 3-164 UART.11-88 Varrables. local or global. 2-13 Vectorrng. 12-2 Verification terminal defining a. 13-11 error handling. 13-14 Inputs. 13-13 outputs. 13-13 Z80 delay loop constant. 11-10 Index registers. use of. 7-7 Interrupt Inputs. 12-2 Interrupt InstrucliOn, 12-3 Interrupt response. 12-3 I/O instructions, 11-18 non-maskable interrupt. 12-3 

**_xx_**

---

<!-- page:638 -->
###### About the Author
Lance A. Leventhal is a partner in Emulative Systems Company, a San Diego-based consulting firm specializing in microprocessors and microprogramming. He serves as Technical Editor of the Society for Computer Simulation and as a Contributing Editor for Digital Design. He is a national lecturer on microprocessors for the IEEE. the author of five books and over forty articles on microprocessors, and a regular contributor to such publications as Simulation, Digital Design, and Kilobaud. 

Dr. Leventhal's previous experience includes affiliations with Linkabit Corporation, Intelcom Rad Tech, Naval Electronics Laboratory Center and Harry Diamond Laboratories. He received a B.A. degree from Washington University in St. Louis, Missouri, and M.S. and Ph.D. degrees from the University of California at San Diego. He is a member of SCS, ACM, and IEEE.

---

<!-- page:639 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:640 -->
###### OSBORNE/McGraw-Hili GENERAL BOOKS 

An Introduction to Microcomputers series by Adam Osborne Volume 0 - The Beginner's Book Volume 1 - Basic Concepts Volume 2 - Some Real Microprocessors (1_978 ed.) Volume 3 - Some Real Support Devices (1978 ed.) Volume 2 1978-1979 Update Series Volume 3 1978-1979 Update Series The 8089 I/O Processor Handbook by Adam Osborne The 8086 Book by R. Rector and G. Alexy 8080 Programming for Logic Design by Adam Osborne 6800 Programming for Logic Design by Adam Osborne Z80 Programming for Logic Design by Adam Osborne 8080A/8085 Assembly Language Programming by L. Leventhal 6800 Assembly Language Programming by L. Leventhal 6502 Assembly Language Programming by L. Leventhal Z8000 Assembly Language Programming by L. Leventhal et al. Running Wild: The Next Industrial Revolution by Adam Osborne PET-CBM Personal Computer Guide by Carroll Donahue and Janice Enger PET and the IEEE 488 Bus (GPIB) by E. Fisher and C. W. Jensen 

###### OSBORNE/McGraw-Hili SOFTWARE 

Practical Basic Programs by L. Poole et a!. Some Common BASIC Programs by L. Poole and M. Borchers Payroll with Cost Accounting - CBASIC by Lon Poole et a!. Accounts Payable and Accounts Receivable - CBASIC by Lon Poole et al. General Ledger - CBASIC by Lon Poole et al. Some Common Basic Programs - PET/CBM edited by Lon Poole et a!.

---

<!-- page:641 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---

<!-- page:642 -->
[ÜRES OLDAL vagy NINCS BEÁGYAZOTT SZÖVEG]

---
