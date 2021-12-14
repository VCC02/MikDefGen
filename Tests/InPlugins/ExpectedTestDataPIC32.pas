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

unit ExpectedTestDataPIC32;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

const
  CHLSFRCount = 8; //"High level" SFRs are the physical ones, without their subregisters
  CExpectedHLSFRNames: array[0..CHLSFRCount - 1] of string =
    ('CFGCON', 'DEVID', 'SYSKEY', 'PMD1', 'PMD3', 'ETHRXWM', 'EMAC1MAXF', 'EMACxMAXF');

  CSFRCount = 8;
  CExpectedSFRNames: array[0..CSFRCount - 1] of string =
    ('CFGCON', 'DEVID', 'SYSKEY', 'PMD1', 'PMD3', 'ETHRXWM', 'EMAC1MAXF', 'EMACxMAXF');

  CExpectedSizes: array[0..CSFRCount - 1] of string =
    ('0x20', '0x20', '0x20', '0x20', '0x20', '0x20', '0x20', '0x20');

  CExpectedBitAvailabilities: array[0..CSFRCount - 1] of string =
    ('------nn------nn--nnn--nn-nnnn-n',
    'rrrrnnnnnnnnnnnnnnnnnnnnnnnnnnnn',
    'nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn',
    '-------------------n-----------n',
    '-------nnnnnnnnn-------nnnnnnnnn',
    '--------nnnnnnnn--------nnnnnnnn',
    '----------------nnnnnnnnnnnnnnnn',
    '--------------------------------');

  CExpectedAddresses: array[0..CSFRCount - 1] of string =
    ('0xBF800000', '0xBF800020', '0xBF800030', '0xBF800040', '0xBF800060', '0xBF8820B0', '0xBF882250', '0xBF882250');

  CExpectedBitNames: array[0..CSFRCount - 1] of string =
    ('\/\/\/\/\/\/DMAPRI\/CPUPRI\/CFGCON23\/CFGCON22\/CFGCON21\/CFGCON20\/CFGCON19\/CFGCON18\/ICACLK\/OCACLK\/CFGCON15\/CFGCON14\/IOLOCK\/PMDLOCK\/PGLOCK\/CFGCON10\/CFGCON9\/USBSSEN\/IOANCPN\/CFGCON6\/ECCCON1\/ECCCON0\/JTAGEN\/TROEN\/CFGCON1\/TDOEN\/',
     'VER3\/VER2\/VER1\/VER0\/DEVID27\/DEVID26\/DEVID25\/DEVID24\/DEVID23\/DEVID22\/DEVID21\/DEVID20\/DEVID19\/DEVID18\/DEVID17\/DEVID16\/DEVID15\/DEVID14\/DEVID13\/DEVID12\/DEVID11\/DEVID10\/DEVID9\/DEVID8\/DEVID7\/DEVID6\/DEVID5\/DEVID4\/DEVID3\/DEVID2\/DEVID1\/DEVID0\/',
     'SYSKEY31\/SYSKEY30\/SYSKEY29\/SYSKEY28\/SYSKEY27\/SYSKEY26\/SYSKEY25\/SYSKEY24\/SYSKEY23\/SYSKEY22\/SYSKEY21\/SYSKEY20\/SYSKEY19\/SYSKEY18\/SYSKEY17\/SYSKEY16\/SYSKEY15\/SYSKEY14\/SYSKEY13\/SYSKEY12\/SYSKEY11\/SYSKEY10\/SYSKEY9\/SYSKEY8\/SYSKEY7\/SYSKEY6\/SYSKEY5\/SYSKEY4\/SYSKEY3\/SYSKEY2\/SYSKEY1\/SYSKEY0\/',
     '\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/CVRMD\/PMD1_11\/PMD1_10\/PMD1_9\/PMD1_8\/PMD1_7\/PMD1_6\/PMD1_5\/PMD1_4\/PMD1_3\/PMD1_2\/PMD1_1\/ADCMD\/',
     '\/\/\/\/\/\/\/OC9MD\/OC8MD\/OC7MD\/OC6MD\/OC5MD\/OC4MD\/OC3MD\/OC2MD\/OC1MD\/PMD3_15\/PMD3_14\/PMD3_13\/PMD3_12\/PMD3_11\/PMD3_10\/PMD3_9\/IC9MD\/IC8MD\/IC7MD\/IC6MD\/IC5MD\/IC4MD\/IC3MD\/IC2MD\/IC1MD\/',
     'w31\/w30\/w29\/w28\/w27\/w26\/w25\/w24\/RXFWM7\/RXFWM6\/RXFWM5\/RXFWM4\/RXFWM3\/RXFWM2\/RXFWM1\/RXFWM0\/ETHRXWM15\/ETHRXWM14\/ETHRXWM13\/ETHRXWM12\/ETHRXWM11\/ETHRXWM10\/ETHRXWM9\/ETHRXWM8\/RXEWM7\/RXEWM6\/RXEWM5\/RXEWM4\/RXEWM3\/RXEWM2\/RXEWM1\/RXEWM0\/',
     'w31_EMAC1MAXF\/w30_EMAC1MAXF\/w29_EMAC1MAXF\/w28_EMAC1MAXF\/w27_EMAC1MAXF\/w26_EMAC1MAXF\/w25_EMAC1MAXF\/w24_EMAC1MAXF\/w23_EMAC1MAXF\/w22_EMAC1MAXF\/w21_EMAC1MAXF\/w20_EMAC1MAXF\/w19_EMAC1MAXF\/w18_EMAC1MAXF\/w17_EMAC1MAXF\/w16_EMAC1MAXF\/MACMAXF15\/MACMAXF14\/MACMAXF13\/MACMAXF12\/MACMAXF11\/MACMAXF10\/MACMAXF9\/MACMAXF8\/MACMAXF7\/MACMAXF6\/MACMAXF5\/MACMAXF4\/MACMAXF3\/MACMAXF2\/MACMAXF1\/MACMAXF0\/',
     '');

  CExpectedRegExtensions: array[0..CSFRCount - 1] of string =
    ('- - -', '- - -', '- - -', 'CLR SET INV', 'CLR SET INV', 'CLR SET INV', 'CLR SET INV', '- - -');

const
  CExpectedDeviceName: string = 'PIC32MZ';
  CExpectedInstructionSet: string = 'mips32r2' + LineEnding +
                                    'micromips' + LineEnding +
                                    'dspr2' + LineEnding;

  CExpectedGetMemoryInfo = '__FLASH_SIZE=0x00200000' + LineEnding +
                           '__FLASH_min_addr=0x1d000000' + LineEnding +
                           '__FLASH_max_addr=0x1d200000' + LineEnding +
                           'upperbootalias_min_addr=0x1fc20000' + LineEnding +
                           'upperbootalias_max_addr=0x1FC2FEFF' + LineEnding +
                           'lowerbootalias_min_addr=0x1fc00000' + LineEnding +
                           'lowerbootalias_max_addr=0x1FC0FEFF' + LineEnding +
                           '__BOOT_FLASH_SIZE=0x0000FF00' + LineEnding +
                           'lowerbootaliaslastpage_min_addr=0x1fc10000' + LineEnding +
                           'lowerbootaliaslastpage_max_addr=0x1FC13FFF' + LineEnding +
                           'FlashEraseSize=0x4000' + LineEnding +
                           'FlashWriteLatchSize=0x0800' + LineEnding +
                           'RAM_max_addr=0x80000' + LineEnding +
                           'EEPROM_min_addr=0x4003E000' + LineEnding +
                           'EEPROM_max_addr=0x4003E1FF' + LineEnding;

function ExpectedGetListOfInterrupts: string;
function ExpectedGetListOfAlternateInterrupts: string;


implementation

uses
  MikDefGenTestUtils;

const
  CExpectedGetListOfInterruptsFileName = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedIntListPIC32.txt';
  CExpectedGetListOfAlternateInterruptsFileName = '..' + PathDelim + 'TestData' + PathDelim + 'ExpectedAltIntListPIC32.txt';


function ExpectedGetListOfInterrupts: string;
begin
  Result := GetTextFileContent(ExtractFilePath(ParamStr(0)) + CExpectedGetListOfInterruptsFileName);
end;


function ExpectedGetListOfAlternateInterrupts: string;
begin
  Result := GetTextFileContent(ExtractFilePath(ParamStr(0)) + CExpectedGetListOfAlternateInterruptsFileName);
end;

end.

