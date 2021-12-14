{
    MikDefGen  - Tool for adding device support to compilers
    Copyright (C) 2021 VCC
    initial release date: 02 Dec 2021
    initial author: VCC

    This file is part of MikDefGen project.

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"),
    to deal in the Software without restriction, including without limitation
    the rights to use, copy, modify, merge, publish, distribute, sublicense,
    and/or sell copies of the Software, and to permit persons to whom the
    Software is furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included
    in all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
    EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
    MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
    IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
    DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
    TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE
    OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
}

unit ExpectedTestDataPICDup;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

const
  CHLSFRCount = 4; //"High level" SFRs are the physical ones, without their subregisters
  CExpectedHLSFRNames: array[0..CHLSFRCount - 1] of string =
    ('SCANPR', 'TMR0H', 'PR0', 'PROGRAM_REG');

  CSFRCount = 4;
  CExpectedSFRNames: array[0..CSFRCount - 1] of string =
    ('SCANPR', 'TMR0H', 'PR0', 'PROGRAM_REG');

  CExpectedSizes: array[0..CSFRCount - 1] of string =
    ('0x8', '0x8', '0x8', '0x8');

  CExpectedBitAvailabilities: array[0..CSFRCount - 1] of string =
    ('-----nnn', 'nnnnnnnn', '--------', '-----nnn');

  CExpectedAddresses: array[0..CSFRCount - 1] of string =
    ('0x00B5', '0x0319', '0x0319', '0x0400');

  CExpectedBitNames: array[0..CSFRCount - 1] of string =
    ('\/\/\/\/\/PR2\/PR1\/SCANPR_PR0\/',
     'TMR0H7\/TMR0H6\/TMR0H5\/TMR0H4\/TMR0H3\/TMR0H2\/TMR0H1\/TMR0H0\/',
     '',
     '\/\/\/\/\/PROG2\/PROG1\/PROG0\/');

  CExpectedRegExtensions: array[0..CSFRCount - 1] of string =
    ('- - -', '- - -', '- - -', '- - -');


const
  CExpectedDeviceName: string = 'PIC-8bit';
  CExpectedInstructionSet: string = 'egg';


implementation


end.

