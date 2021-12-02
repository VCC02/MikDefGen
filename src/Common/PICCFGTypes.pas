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

unit PICCFGTypes;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

type
  TSetting = record   //a.k.a.  <SETTING0>, <SETTING1> .. <SETTINGn>
    WREQ: DWord;   //same as mask????   ////////////TBD  for 16-bit, most values can be found under <edc:WORMHole nodes
    WVALUE: DWord;    //edc:when="(field &amp; 0x3) == <value>      //depending on bit position (a.k.a. bit offset)
    SDESC: string;    //edc:desc
  end;

  PSetting = ^TSetting;
  TSettingArr = array of TSetting;   //array of <edc:DCRFieldSemantic


  TField = record    //<edc:DCRFieldDef
    SKEY: string;    //edc:cname
    WMASK: DWord;    //edc:mask
    SDESC: string;   //edc:desc
    WINIT: DWord;    //looks like UI default value. Not sure how to set.
    SFLAGS: string;  //found an "xh" in P24FJ128GA010.mlk  //////////////////// ToDo  search for '<SFLAGS >' or '<SFLAGS>' in all mlks
    WMIN: DWord;     ///////////?????????  set to 0 for now   can also be an offset if the register does not start at 0
    WFUSEADDR: DWord;  ///////////can be <edc:DCRDef edc:_addr  for 8-bit PIC, or  <edc:WORMHole edc:dstaddr  for 16-bit PIC     TBD
    WFUSEMASK: DWord;  ///probably same as WMASK ///////////
    SETTING: TSettingArr;   //edc:nzwidth  looks like Length(SETTING)   array of <edc:DCRFieldSemantic
  end;

  PField = ^TField;
  TFieldArr = array of TField;


  TCFGBit = record     //<edc:DCRDef
    SKEY: string;      //edc:cname
    WADDR: DWord;      //edc:_addr
    WUNUSED: DWord;    //(not edc:impl) and $FF
    DEFVALUE: string;  //edc:default  if '', then no tag should be provided in generated file
    FIELD: TFieldArr;  //<edc:DCRModeList
  end;

  PCFGBit = ^TCFGBit;
  TCFGBitArr = array of TCFGBit;

  ///

  TSerializedSettingInfo = record   //same as TSetting, but strings are split into a pointer and a length
    WREQ: DWord;
    WVALUE: DWord;
    SDESC: Pointer;
    LengthOfSDESC: Integer;
  end;

  PSerializedSettingInfo = ^TSerializedSettingInfo;


  TSerializedFieldInfo = record     //same as TField, but strings are split into a pointer and a length. Also, the SETTING array is missing.
    SKEY: Pointer;
    LengthOfSKEY: Integer;

    WMASK: DWord;
    SDESC: Pointer;
    LengthOfSDESC: Integer;

    WINIT: DWord;
    SFLAGS: Pointer;
    LengthOfSFLAGS: Integer;

    WMIN: DWord;
    WFUSEADDR: DWord;
    WFUSEMASK: DWord;

    SETTING_Len: Integer; //replaces SETTING array
  end;

  PSerializedFieldInfo = ^TSerializedFieldInfo;


  TSerializedCFGBitInfo = record    //same as TCFGBit, but strings are split into a pointer and a length. Also, the FIELD array is missing.
    SKEY: Pointer;
    LengthOfSKEY: Integer;

    WADDR: DWord;
    WUNUSED: DWord;

    DEFVALUE: Pointer;
    LengthOfDEFVALUE: Integer;

    FIELD_Len: Integer; //replaces FIELD array
  end;

  PSerializedCFGBitInfo = ^TSerializedCFGBitInfo;


  //////////////////////////////////

  TFieldRetRec = record    //(RetRec - returned record) similar to TField, but the SETTING array is replaced with SETTING_Len
    SKEY: string;
    WMASK: DWord;
    SDESC: string;
    WINIT: DWord;
    SFLAGS: string;
    WMIN: DWord;
    WFUSEADDR: DWord;
    WFUSEMASK: DWord;
    SETTING_Len: Integer; //replaces SETTING array
  end;

  TCFGBitRetRec = record    //(RetRec - returned record) similar to TCFGBit, but the FIELD array is replaced with
    SKEY: string;
    WADDR: DWord;
    WUNUSED: DWord;
    DEFVALUE: string;
    FIELD_Len: Integer; //replaces FIELD array
  end;

implementation

end.

