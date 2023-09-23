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

unit MikDefGenOutPreviewForm;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls,
  SynHighlighterPas, SynHighlighterVB, SynHighlighterCpp, SynHighlighterXML,
  SynEdit, SynHighlighterIni, PluginUtils;

type

  { TfrmMikDefGenOutPreview }

  TfrmMikDefGenOutPreview = class(TForm)
    PageControl1: TPageControl;
    SynCppSyn1: TSynCppSyn;
    synedtGeneratedBas: TSynEdit;
    synedtGeneratedC: TSynEdit;
    synedtGeneratedMlkPas: TSynEdit;
    synedtGeneratedMlkBas: TSynEdit;
    synedtGeneratedMlkC: TSynEdit;
    synedtGeneratedStat: TSynEdit;
    synedtGeneratedPas: TSynEdit;
    SynIniSyn1: TSynIniSyn;
    SynPasSyn1: TSynPasSyn;
    SynVBSyn1: TSynVBSyn;
    SynXMLSyn1: TSynXMLSyn;
    tsStat: TTabSheet;
    tsMlkBas: TTabSheet;
    tsMlkC: TTabSheet;
    tsMpas: TTabSheet;
    tsMBas: TTabSheet;
    tsC: TTabSheet;
    tsMlkPas: TTabSheet;
  private

  public

  end;

var
  frmMikDefGenOutPreview: TfrmMikDefGenOutPreview;

procedure PreviewGeneratedPas(AStringList: TStringList);
procedure PreviewGeneratedBas(AStringList: TStringList);
procedure PreviewGeneratedC(AStringList: TStringList);
procedure PreviewGeneratedMlk(AStringList: TStringList; ALanguage: TOutputLanguage);
procedure PreviewGeneratedStat(AStringList: TStringList);


implementation

{$R *.frm}

procedure PreviewContent(AStringList: TStringList; ASynEdit: TSynEdit); overload;
begin
  {$IFNDEF OutPreview}
    MessageDlg('Content preview is not available in this applicaiton.', mtInformation, [mbOK], 0);
    Exit;
  {$ENDIF}

  ASynEdit.BeginUpdate;
  try
    ASynEdit.Clear;
    ASynEdit.Lines.AddStrings(AStringList);
  finally
    ASynEdit.EndUpdate;
  end;
end;


procedure PreviewGeneratedPas(AStringList: TStringList);
begin
  PreviewContent(AStringList, frmMikDefGenOutPreview.synedtGeneratedPas);
  frmMikDefGenOutPreview.Show;
end;


procedure PreviewGeneratedBas(AStringList: TStringList);
begin
  PreviewContent(AStringList, frmMikDefGenOutPreview.synedtGeneratedBas);
  frmMikDefGenOutPreview.Show;
end;


procedure PreviewGeneratedC(AStringList: TStringList);
begin
  PreviewContent(AStringList, frmMikDefGenOutPreview.synedtGeneratedC);
  frmMikDefGenOutPreview.Show;
end;


procedure PreviewGeneratedMlk(AStringList: TStringList; ALanguage: TOutputLanguage);
{const
  CMlkSynEdits: array[TOutputLanguage] of ^TSynEdit =
    (@frmMikDefGenOutPreview.synedtGeneratedMlkPas,
     @frmMikDefGenOutPreview.synedtGeneratedMlkBas,
     @frmMikDefGenOutPreview.synedtGeneratedMlkC); }
var
  CMlkSynEdits: array[TOutputLanguage] of ^TSynEdit;
begin
  CMlkSynEdits[olPas] := @frmMikDefGenOutPreview.synedtGeneratedMlkPas;
  CMlkSynEdits[olBas] := @frmMikDefGenOutPreview.synedtGeneratedMlkBas;
  CMlkSynEdits[olC] := @frmMikDefGenOutPreview.synedtGeneratedMlkC;

  PreviewContent(AStringList, CMlkSynEdits[ALanguage]^);
  frmMikDefGenOutPreview.Show;
end;


procedure PreviewGeneratedStat(AStringList: TStringList);
begin
  PreviewContent(AStringList, frmMikDefGenOutPreview.synedtGeneratedStat);
  frmMikDefGenOutPreview.Show;
end;

end.

