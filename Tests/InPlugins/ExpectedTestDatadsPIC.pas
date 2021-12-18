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

unit ExpectedTestDatadsPIC;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

const
  CHLSFRCount = 4; //"High level" SFRs are the physical ones, without their subregisters
  CExpectedHLSFRNames: array[0..CHLSFRCount - 1] of string =
    ('WREG1', 'WREG12', 'ACCA', 'ACCB');

  CSFRCount = 10;
  CExpectedSFRNames: array[0..CSFRCount - 1] of string =
    ('WREG1', 'WREG12',
    'ACCA', 'ACCAL', 'ACCAH', 'ACCAU',
    'ACCB', 'ACCBL', 'ACCBH', 'ACCBU');

  CExpectedSizes: array[0..CSFRCount - 1] of string =
    ('0x10', '0x10',
     '0x28', '0x10', '0x10', '0x10',
     '0x28', '0x10', '0x10', '0x10');

  CExpectedBitAvailabilities: array[0..CSFRCount - 1] of string =
    ('nnnnnnnnnnnnnnnn', 'nnnnnnnnnnnnnnnn',
     'rrrrrrrrnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn', 'nnnnnnnnnnnnnnnn', 'nnnnnnnnnnnnnnnn', 'rrrrrrrrnnnnnnnn',
     'rrrrrrrrnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn', 'nnnnnnnnnnnnnnnn', 'nnnnnnnnnnnnnnnn', 'rrrrrrrrnnnnnnnn');

  CExpectedAddresses: array[0..CSFRCount - 1] of string =
    ('0x0002', '0x0018',
     '0x0022', '0x0022', '0x0024', '0x0026',
     '0x0028', '0x0028', '0x002A', '0x002C');

  CExpectedBitNames: array[0..CSFRCount - 1] of string =
    ('WREG1_15\/WREG1_14\/WREG1_13\/WREG1_12\/WREG1_11\/WREG1_10\/WREG1_9\/WREG1_8\/WREG1_7\/WREG1_6\/WREG1_5\/WREG1_4\/WREG1_3\/WREG1_2\/WREG1_1\/WREG1_0\/',
     'WREG12_15\/WREG12_14\/WREG12_13\/WREG12_12\/WREG12_11\/WREG12_10\/WREG12_9\/WREG12_8\/WREG12_7\/WREG12_6\/WREG12_5\/WREG12_4\/WREG12_3\/WREG12_2\/WREG12_1\/WREG12_0\/',

     'ACCA_SIGNEXT_7\/ACCA_SIGNEXT_6\/ACCA_SIGNEXT_5\/ACCA_SIGNEXT_4\/ACCA_SIGNEXT_3\/ACCA_SIGNEXT_2\/ACCA_SIGNEXT_1\/ACCA_SIGNEXT_0\/ACCA_ACCAU_7\/ACCA_ACCAU_6\/ACCA_ACCAU_5\/ACCA_ACCAU_4\/ACCA_ACCAU_3\/ACCA_ACCAU_2\/ACCA_ACCAU_1\/ACCA_ACCAU_0\/ACCA_ACCAH_15\/ACCA_ACCAH_14\/ACCA_ACCAH_13\/ACCA_ACCAH_12\/ACCA_ACCAH_11\/ACCA_ACCAH_10\/ACCA_ACCAH_9\/ACCA_ACCAH_8\/ACCA_ACCAH_7\/ACCA_ACCAH_6\/ACCA_ACCAH_5\/ACCA_ACCAH_4\/ACCA_ACCAH_3\/ACCA_ACCAH_2\/ACCA_ACCAH_1\/ACCA_ACCAH_0\/ACCA_ACCAL_15\/ACCA_ACCAL_14\/ACCA_ACCAL_13\/ACCA_ACCAL_12\/ACCA_ACCAL_11\/ACCA_ACCAL_10\/ACCA_ACCAL_9\/ACCA_ACCAL_8\/ACCA_ACCAL_7\/ACCA_ACCAL_6\/ACCA_ACCAL_5\/ACCA_ACCAL_4\/ACCA_ACCAL_3\/ACCA_ACCAL_2\/ACCA_ACCAL_1\/ACCA_ACCAL_0\/',
     'ACCAL_15\/ACCAL_14\/ACCAL_13\/ACCAL_12\/ACCAL_11\/ACCAL_10\/ACCAL_9\/ACCAL_8\/ACCAL_7\/ACCAL_6\/ACCAL_5\/ACCAL_4\/ACCAL_3\/ACCAL_2\/ACCAL_1\/ACCAL_0\/',
     'ACCAH_15\/ACCAH_14\/ACCAH_13\/ACCAH_12\/ACCAH_11\/ACCAH_10\/ACCAH_9\/ACCAH_8\/ACCAH_7\/ACCAH_6\/ACCAH_5\/ACCAH_4\/ACCAH_3\/ACCAH_2\/ACCAH_1\/ACCAH_0\/',
     'SIGNEXT_7\/SIGNEXT_6\/SIGNEXT_5\/SIGNEXT_4\/SIGNEXT_3\/SIGNEXT_2\/SIGNEXT_1\/SIGNEXT_0\/ACCAU_7\/ACCAU_6\/ACCAU_5\/ACCAU_4\/ACCAU_3\/ACCAU_2\/ACCAU_1\/ACCAU_0\/',

     'ACCB_SIGNEXT_7_ACCBU\/ACCB_SIGNEXT_6_ACCBU\/ACCB_SIGNEXT_5_ACCBU\/ACCB_SIGNEXT_4_ACCBU\/ACCB_SIGNEXT_3_ACCBU\/ACCB_SIGNEXT_2_ACCBU\/ACCB_SIGNEXT_1_ACCBU\/ACCB_SIGNEXT_0_ACCBU\/ACCB_ACCBU_7\/ACCB_ACCBU_6\/ACCB_ACCBU_5\/ACCB_ACCBU_4\/ACCB_ACCBU_3\/ACCB_ACCBU_2\/ACCB_ACCBU_1\/ACCB_ACCBU_0\/ACCB_ACCBH_15\/ACCB_ACCBH_14\/ACCB_ACCBH_13\/ACCB_ACCBH_12\/ACCB_ACCBH_11\/ACCB_ACCBH_10\/ACCB_ACCBH_9\/ACCB_ACCBH_8\/ACCB_ACCBH_7\/ACCB_ACCBH_6\/ACCB_ACCBH_5\/ACCB_ACCBH_4\/ACCB_ACCBH_3\/ACCB_ACCBH_2\/ACCB_ACCBH_1\/ACCB_ACCBH_0\/ACCB_ACCBL_15\/ACCB_ACCBL_14\/ACCB_ACCBL_13\/ACCB_ACCBL_12\/ACCB_ACCBL_11\/ACCB_ACCBL_10\/ACCB_ACCBL_9\/ACCB_ACCBL_8\/ACCB_ACCBL_7\/ACCB_ACCBL_6\/ACCB_ACCBL_5\/ACCB_ACCBL_4\/ACCB_ACCBL_3\/ACCB_ACCBL_2\/ACCB_ACCBL_1\/ACCB_ACCBL_0\/',
     'ACCBL_15\/ACCBL_14\/ACCBL_13\/ACCBL_12\/ACCBL_11\/ACCBL_10\/ACCBL_9\/ACCBL_8\/ACCBL_7\/ACCBL_6\/ACCBL_5\/ACCBL_4\/ACCBL_3\/ACCBL_2\/ACCBL_1\/ACCBL_0\/',
     'ACCBH_15\/ACCBH_14\/ACCBH_13\/ACCBH_12\/ACCBH_11\/ACCBH_10\/ACCBH_9\/ACCBH_8\/ACCBH_7\/ACCBH_6\/ACCBH_5\/ACCBH_4\/ACCBH_3\/ACCBH_2\/ACCBH_1\/ACCBH_0\/',
     'SIGNEXT_7_ACCBU\/SIGNEXT_6_ACCBU\/SIGNEXT_5_ACCBU\/SIGNEXT_4_ACCBU\/SIGNEXT_3_ACCBU\/SIGNEXT_2_ACCBU\/SIGNEXT_1_ACCBU\/SIGNEXT_0_ACCBU\/ACCBU_7\/ACCBU_6\/ACCBU_5\/ACCBU_4\/ACCBU_3\/ACCBU_2\/ACCBU_1\/ACCBU_0\/');

  CExpectedRegExtensions: array[0..CSFRCount - 1] of string =
    ('- - -', '- - -',
    '- - -', '- - -', '- - -', '- - -',
    '- - -', '- - -', '- - -', '- - -');

const
  CExpectedDeviceName: string = 'PIC16bit';
  CExpectedInstructionSet: string = 'dspicv2';

  //Flash, XRAM, YRAM, DMA
  CExpectedGetMemoryInfo = '__FLASH_SIZE=0x00040000' + LineEnding +     //this size is larger than max - min
                           '__FLASH_min_addr=0x200' + LineEnding +
                           '__FLASH_max_addr=0x2ac00' + LineEnding +
                           '__XRAM_RAM_START=0x00000800' + LineEnding +
                           '__YRAM_RAM_START=0x00004800' + LineEnding +
                           '__XRAM_RAM_max_addr=0x000047FF' + LineEnding +
                           '__XRAM_RAM_SIZE=0x00004000' + LineEnding +
                           '__YRAM_RAM_max_addr=0x000077FF' + LineEnding +
                           '__YRAM_RAM_SIZE=0x00003000' + LineEnding +
                           '__DMA_RAM_SIZE=0x00000800' + LineEnding +
                           '__DMA_RAM_START=0x00007800' + LineEnding +
                           '__DMA_RAM_max_addr=0x00007FFF' + LineEnding +
                           'EEPROM_min_addr=0x3E000' + LineEnding +
                           'EEPROM_max_addr=0x3E1FF' + LineEnding +
                           'SFR_max_addr=0x07FF' + LineEnding;

  //Flash, XRAM     - XRAM limits are set as attributes of <edc:GPRDataSector
  CExpectedGetMemoryInfo2 = '__FLASH_SIZE=0x00010000' + LineEnding +
                            '__FLASH_min_addr=0x100' + LineEnding +
                            '__FLASH_max_addr=0x00AF80' + LineEnding +
                            '__XRAM_RAM_START=0x00000800' + LineEnding +
                            '__XRAM_RAM_max_addr=0x000027FF' + LineEnding +
                            '__XRAM_RAM_SIZE=0x00002000' + LineEnding;

  //Flash, XRAM, DMA
  CExpectedGetMemoryInfo3 = '__FLASH_SIZE=0x00010000' + LineEnding +
                            '__FLASH_min_addr=0x100' + LineEnding +
                            '__FLASH_max_addr=0x00AF80' + LineEnding +
                            '__XRAM_RAM_START=0x00001000' + LineEnding +
                            '__XRAM_RAM_max_addr=0x0000DFFF' + LineEnding +
                            '__XRAM_RAM_SIZE=0x0000D000' + LineEnding +
                            '__DMA_RAM_SIZE=0x00001000' + LineEnding +
                            '__DMA_RAM_START=0x0000D000' + LineEnding +
                            '__DMA_RAM_max_addr=0x0000DFFF' + LineEnding;

  //Flash, XRAM, YRAM
  CExpectedGetMemoryInfo4 = '__FLASH_SIZE=0x00010000' + LineEnding +
                            '__FLASH_min_addr=0x100' + LineEnding +
                            '__FLASH_max_addr=0x00AF80' + LineEnding +
                            '__XRAM_RAM_START=0x00001000' + LineEnding +
                            '__YRAM_RAM_START=0x00002000' + LineEnding +
                            '__XRAM_RAM_max_addr=0x00001FFF' + LineEnding +
                            '__XRAM_RAM_SIZE=0x00001000' + LineEnding +
                            '__YRAM_RAM_max_addr=0x0000DFFF' + LineEnding +
                            '__YRAM_RAM_SIZE=0x0000C000' + LineEnding;

    //Flash, XRAM   - XRAM limits are set as attributes of <edc:DataSpace
  CExpectedGetMemoryInfo5 = '__FLASH_SIZE=0x00010000' + LineEnding +
                            '__FLASH_min_addr=0x100' + LineEnding +
                            '__FLASH_max_addr=0x00AF80' + LineEnding +
                            '__XRAM_RAM_START=0x00001000' + LineEnding +
                            '__XRAM_RAM_max_addr=0x0000DFFF' + LineEnding +
                            '__XRAM_RAM_SIZE=0x0000D000' + LineEnding;


function ExpectedGetListOfInterrupts: string;
function ExpectedGetListOfAlternateInterrupts: string;
function ExpectedGetListOfInterrupts2: string;


implementation

uses
  MikDefGenTestUtils;

const
  CExpectedGetListOfInterruptsFileName = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedIntListdsPIC.txt';
  CExpectedGetListOfAlternateInterruptsFileName = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedAltIntListdsPIC.txt';

  CExpectedGetListOfInterruptsFileName2 = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedIntListdsPIC2.txt';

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

