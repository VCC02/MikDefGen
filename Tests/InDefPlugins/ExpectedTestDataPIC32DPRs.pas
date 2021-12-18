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

unit ExpectedTestDataPIC32DPRs;

{$mode ObjFPC}{$H+}

interface


uses
  Classes, SysUtils;

const
  CDPRCount = 16;
  CExpectedDPRNames: array[0..CDPRCount - 1] of string =
    ('ADEVCFG3', 'ADEVCFG2', 'ADEVCFG1', 'ADEVCFG0', 'ADEVCP3', 'ASEQ0', 'DEVCFG3', 'DEVCFG2',
     'DEVADC0', 'DEVADC1', 'DEVADC2', 'DEVADC3', 'DEVADC4', 'DEVADC7', 'DEVSN0', 'DEVSN1');

  CExpectedAddresses: array[0..CDPRCount - 1] of string =
    ('0xBFC0FF40', '0xBFC0FF44', '0xBFC0FF48', '0xBFC0FF4C', '0xBFC0FF50', '0xBFC0FF7C', '0xBFC0FFC0', '0xBFC0FFC4',
     '0xBFC54000', '0xBFC54004', '0xBFC54008', '0xBFC5400C', '0xBFC54010', '0xBFC5401C', '0xBFC54020', '0xBFC54024');

  CExpectedRegExtensions: array[0..CDPRCount - 1] of string =
    ('- - -', '- - -', '- - -', '- - -', '- - -', '- - -', '- - -', '- - -',
     '- - -', '- - -', '- - -', '- - -', '- - -', '- - -', '- - -', '- - -');

  CExpectedRegionIDs: array[0..CDPRCount - 1] of string =
    ('lowerbootaliasaltconfig',
    'lowerbootaliasaltconfig',
    'lowerbootaliasaltconfig',
    'lowerbootaliasaltconfig',
    'lowerbootaliasaltconfig',
    'lowerbootaliasaltconfig',
    'lowerbootaliasconfig',
    'lowerbootaliasconfig',
    'serial',
    'serial',
    'serial',
    'serial',
    'serial',
    'serial',
    'serial',
    'serial');


implementation

end.

