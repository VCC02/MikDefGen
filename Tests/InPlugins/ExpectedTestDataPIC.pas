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

unit ExpectedTestDataPIC;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

const
  CHLSFRCount = 16; //"High level" SFRs are the physical ones, without their subregisters
  CExpectedHLSFRNames: array[0..CHLSFRCount - 1] of string =
    ('RXERRCNT', 'BRGCON1', 'BRGCON2', 'RXF6SIDL', 'RXF11SIDL', 'B2D0', 'RXM1EIDL', 'IPR3', 'T3CON',
    'TMR3',
    'FSR0',
    'TBLPTR',
    'TOS',
    'CLKRCON',
    'MD9CON0',
    'SPI1CON0');

  CSFRCount = 26;
  CExpectedSFRNames: array[0..CSFRCount - 1] of string =
    ('RXERRCNT', 'BRGCON1', 'BRGCON2', 'RXF6SIDL', 'RXF11SIDL', 'B2D0', 'RXM1EIDL', 'IPR3', 'T3CON',
      'TMR3', 'TMR3L', 'TMR3H',
      'FSR0', 'FSR0L', 'FSR0H',
      'TBLPTR', 'TBLPTRL', 'TBLPTRH', 'TBLPTRU',
      'TOS', 'TOSL', 'TOSH', 'TOSU',
      'CLKRCON', 'MD9CON0', 'SPI1CON0');

  CExpectedSizes: array[0..CSFRCount - 1] of string =
    ('0x8', '0x8', '0x8', '0x8', '0x8', '0x8', '0x8', '0x8', '0x8',
     '0x10', '0x8', '0x8',
     '0x10', '0x8', '0x8',
     '0x18', '0x8', '0x8', '0x8',
     '0x18', '0x8', '0x8', '0x8',
     '0x8', '0x8', '0x8');

  CExpectedBitAvailabilities: array[0..CSFRCount - 1] of string =
    ('rrrrrrrr', 'nnnnnnnn', 'nnnnnnnn', 'nnn-n-nn', 'nnn-n-nn', 'nnnnnnnn', 'nnnnnnnn', '--nnnnn-', 'nnnnnnnn',
     'nnnnnnnnnnnnnnnn', 'nnnnnnnn', 'nnnnnnnn',
     '----nnnnnnnnnnnn', 'nnnnnnnn', '----nnnn',
     '--nnnnnnnnnnnnnnnnnnnnnn', 'nnnnnnnn', 'nnnnnnnn', '--nnnnnn',
     '---nnnnnnnnnnnnnnnnnnnnn', 'nnnnnnnn', 'nnnnnnnn', '---nnnnn',
     'n--nnnnn', 'n-rn---n', 'n----nnn');

  CExpectedAddresses: array[0..CSFRCount - 1] of string =
    ('0x0E41', '0x0E43', '0x0E44', '0x0E49', '0x0E5D', '0x0EA6', '0x0EFF', '0x0FA5', '0x0FB1',
     '0x0FB2', '0x0FB2', '0x0FB3',
     '0x0FE9', '0x0FE9', '0x0FEA',
     '0x0FF6', '0x0FF6', '0x0FF7', '0x0FF8',
     '0x0FFD', '0x0FFD', '0x0FFE', '0x0FFF',
     '0x0039', '0x007A', '0x0084');

  CExpectedBitNames: array[0..CSFRCount - 1] of string =
    ('REC7\/REC6\/REC5\/REC4\/REC3\/REC2\/REC1\/REC0\/',
     'SJW1\/SJW0\/BRP5\/BRP4\/BRP3\/BRP2\/BRP1\/BRP0\/',
     'SEG2PHTS\/SAM\/SEG1PH2\/SEG1PH1\/SEG1PH0\/PRSEG2\/PRSEG1\/PRSEG0\/',
     'SID2\/SID1\/SID0\/RXF6SIDL4\/EXIDEN\/RXF6SIDL2\/EID17\/EID16\/',
     'SID2_RXF11SIDL\/SID1_RXF11SIDL\/SID0_RXF11SIDL\/RXF11SIDL4\/EXIDEN_RXF11SIDL\/RXF11SIDL2\/EID17_RXF11SIDL\/EID16_RXF11SIDL\/',
     'B2D07\/B2D06\/B2D05\/B2D04\/B2D03\/B2D02\/B2D01\/B2D00\/',
     'EID7\/EID6\/EID5\/EID4\/EID3\/EID2\/EID1\/EID0\/',
     'IPR3_7\/IPR3_6\/RC2IP\/TX2IP\/CTMUIP\/CCP2IP\/CCP1IP\/IPR3_0\/',
     'TMR3CS1\/TMR3CS0\/T3CKPS1\/T3CKPS0\/SOSCEN\/NOT_T3SYNC\/RD16\/TMR3ON\/',
     'TMR3_TMR3H7\/TMR3_TMR3H6\/TMR3_TMR3H5\/TMR3_TMR3H4\/TMR3_TMR3H3\/TMR3_TMR3H2\/TMR3_TMR3H1\/TMR3_TMR3H0\/TMR3_TMR3L7\/TMR3_TMR3L6\/TMR3_TMR3L5\/TMR3_TMR3L4\/TMR3_TMR3L3\/TMR3_TMR3L2\/TMR3_TMR3L1\/TMR3_TMR3L0\/',
     'TMR3L7\/TMR3L6\/TMR3L5\/TMR3L4\/TMR3L3\/TMR3L2\/TMR3L1\/TMR3L0\/',
     'TMR3H7\/TMR3H6\/TMR3H5\/TMR3H4\/TMR3H3\/TMR3H2\/TMR3H1\/TMR3H0\/',
     '\/\/\/\/FSR0_FSR0H3\/FSR0_FSR0H2\/FSR0_FSR0H1\/FSR0_FSR0H0\/FSR0_FSR0L7\/FSR0_FSR0L6\/FSR0_FSR0L5\/FSR0_FSR0L4\/FSR0_FSR0L3\/FSR0_FSR0L2\/FSR0_FSR0L1\/FSR0_FSR0L0\/',
     'FSR0L7\/FSR0L6\/FSR0L5\/FSR0L4\/FSR0L3\/FSR0L2\/FSR0L1\/FSR0L0\/',
     '\/\/\/\/FSR0H3\/FSR0H2\/FSR0H1\/FSR0H0\/',
     '\/\/TBLPTR_TBLPTRU5\/TBLPTR_TBLPTRU4\/TBLPTR_TBLPTRU3\/TBLPTR_TBLPTRU2\/TBLPTR_TBLPTRU1\/TBLPTR_TBLPTRU0\/TBLPTR_TBLPTRH7\/TBLPTR_TBLPTRH6\/TBLPTR_TBLPTRH5\/TBLPTR_TBLPTRH4\/TBLPTR_TBLPTRH3\/TBLPTR_TBLPTRH2\/TBLPTR_TBLPTRH1\/TBLPTR_TBLPTRH0\/TBLPTR_TBLPTRL7\/TBLPTR_TBLPTRL6\/TBLPTR_TBLPTRL5\/TBLPTR_TBLPTRL4\/TBLPTR_TBLPTRL3\/TBLPTR_TBLPTRL2\/TBLPTR_TBLPTRL1\/TBLPTR_TBLPTRL0\/',
     'TBLPTRL7\/TBLPTRL6\/TBLPTRL5\/TBLPTRL4\/TBLPTRL3\/TBLPTRL2\/TBLPTRL1\/TBLPTRL0\/',
     'TBLPTRH7\/TBLPTRH6\/TBLPTRH5\/TBLPTRH4\/TBLPTRH3\/TBLPTRH2\/TBLPTRH1\/TBLPTRH0\/',
     '\/\/TBLPTRU5\/TBLPTRU4\/TBLPTRU3\/TBLPTRU2\/TBLPTRU1\/TBLPTRU0\/',
     '\/\/\/TOS_TOSU4\/TOS_TOSU3\/TOS_TOSU2\/TOS_TOSU1\/TOS_TOSU0\/TOS_TOSH7\/TOS_TOSH6\/TOS_TOSH5\/TOS_TOSH4\/TOS_TOSH3\/TOS_TOSH2\/TOS_TOSH1\/TOS_TOSH0\/TOS_TOSL7\/TOS_TOSL6\/TOS_TOSL5\/TOS_TOSL4\/TOS_TOSL3\/TOS_TOSL2\/TOS_TOSL1\/TOS_TOSL0\/',
     'TOSL7\/TOSL6\/TOSL5\/TOSL4\/TOSL3\/TOSL2\/TOSL1\/TOSL0\/',
     'TOSH7\/TOSH6\/TOSH5\/TOSH4\/TOSH3\/TOSH2\/TOSH1\/TOSH0\/',
     '\/\/\/TOSU4\/TOSU3\/TOSU2\/TOSU1\/TOSU0\/',
     'EN\/CLKRCON6\/CLKRCON5\/CLKRDC1\/CLKRDC0\/CLKRDIV2\/CLKRDIV1\/CLKRDIV0\/',
     'EN_MD9CON0\/MD9CON0_6\/MD9CON0_OUT\/OPOL\/MD9CON0_3\/MD9CON0_2\/MD9CON0_1\/MD9CON0_BIT\/',
     'EN_SPI1CON0\/SPI1CON0_6\/SPI1CON0_5\/SPI1CON0_4\/SPI1CON0_3\/LSBF\/MST\/BMODE\/');

  CExpectedRegExtensions: array[0..CSFRCount - 1] of string =
    ('- - -', '- - -', '- - -', '- - -', '- - -', '- - -', '- - -', '- - -', '- - -',
    '- - -', '- - -', '- - -',
    '- - -', '- - -', '- - -',
    '- - -', '- - -', '- - -', '- - -',
    '- - -', '- - -', '- - -', '- - -',
    '- - -', '- - -', '- - -');


const
  CExpectedDeviceName: string = 'PIC-8bit';
  CExpectedInstructionSet: string = 'egg';

  CExpectedGetMemoryInfo = '__FLASH_SIZE=0x00010000' + LineEnding +
                           '__FLASH_min_addr=0x0' + LineEnding +
                           '__FLASH_max_addr=0x10000' + LineEnding +
                           '__EXTFLASH_min_addr=' + LineEnding +
                           '__EXTFLASH_max_addr=' + LineEnding +
                           'RAM_max_addr=0x1000' + LineEnding +
                           'EEPROM_min_addr=0xF000' + LineEnding +
                           'EEPROM_max_addr=0xF0FF' + LineEnding;

function ExpectedGetListOfInterrupts: string;
function ExpectedGetListOfAlternateInterrupts: string;

function ExpectedGetListOfInterrupts2: string;


implementation

uses
  MikDefGenTestUtils;

const
  CExpectedGetListOfInterruptsFileName = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedIntListPIC.txt';
  CExpectedGetListOfAlternateInterruptsFileName = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedAltIntListPIC.txt';

  CExpectedGetListOfInterruptsFileName2 = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedIntListPICK42.txt';


function ExpectedGetListOfInterrupts: string;
begin
  Result := GetTextFileContent(ExtractFilePath(ParamStr(0)) + CExpectedGetListOfInterruptsFileName);
end;


function ExpectedGetListOfAlternateInterrupts: string;
begin
  Result := GetTextFileContent(ExtractFilePath(ParamStr(0)) + CExpectedGetListOfAlternateInterruptsFileName);
end;


function ExpectedGetListOfInterrupts2: string;
begin
  Result := GetTextFileContent(ExtractFilePath(ParamStr(0)) + CExpectedGetListOfInterruptsFileName2);
end;

end.

