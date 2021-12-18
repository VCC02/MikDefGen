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

unit PICSFRTypes;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, PluginUtils;

type
  TSFR = record     //record used to be passed between input plugins and executable
    Name: Pointer;   //points to a string
    Size: Byte; //number of bits
    BitAvailability: Pointer;  //points to a string of '---rrnnn' type (can also be 16 characters long for 8 bit joined registers)
    Address: DWord;
    ListOfBitNames: Pointer; //not sure what would be the best structure here, either a CRLF separated list of strings or an array of pointers
    RegExtensions: Pointer; //"CLR SET INV" for starters.
  end;

  TSFRArr = array of TSFR;


  TSerializedSFRs = record
    //strings
    ListOfSFRNames: Pointer;
    ListOfSizes: Pointer;
    ListOfBitAvailabilities: Pointer;
    ListOfAddresses: Pointer;
    ListOfBitNames: Pointer;
    ListOfRegExtensions: Pointer;

    //string lengths
    LengthOfSFRNames: Integer;
    LengthOfSizes: Integer;
    LengthOfBitAvailabilities: Integer;
    LengthOfAddresses: Integer;
    LengthOfBitNames: Integer;
    LengthOfRegExtensions: Integer;
  end;

  PSerializedSFRs = ^TSerializedSFRs;


  TSerializedDPRs = record
    //strings
    ListOfSFRNames: Pointer;
    ListOfAddresses: Pointer;
    ListOfRegExtensions: Pointer;
    ListOfRegionIDs: Pointer;

    //string lengths
    LengthOfSFRNames: Integer;
    LengthOfAddresses: Integer;
    LengthOfRegExtensions: Integer;
    LengthOfRegionIDs: Integer;
  end;

  PSerializedDPRs = ^TSerializedDPRs;


const
  CArcBitIndexSeparator: array[TArcBitSizeType] of string = ('', '_', '');   // SYSKEY0  vs.  SYSKEY_0


implementation

end.

