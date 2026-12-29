// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: codeunits 98366-98368, reports 98366-98369 and extensions 98366-98370 below; layout files in ./xlpr.
// Probe: measured with standalone apps on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Facts: the request page routes of a report that has report extensions: a layout from an extension, and extensions without a layout
// property of which only the first adds to the request page. In the OnPrem app because the request page file names come from
// TemporaryPath and the dataset file of SaveAsXml is read with File.
// Signature per mode (1 SaveAsXml, 2 Cancel, 3 OK, 4 SaveAsPdf, 5 SaveAsWord, 6 SaveAsExcel): ok or error code, whether the dataset
// file holds the column of the extension (mode 1), and the trigger log.
// local object: the report and report extension definitions are under test.
// Not measured: SaveAsXml in the request page of RunRequestPage; OK on the request page of a report without a layout.

codeunit 98367 "XLP RP Log"
{
    SingleInstance = true;

    var
        Items: Text;
        ReportNo: Integer;

    procedure A(Item: Text)
    begin
        if Items <> '' then
            Items += ',';
        Items += Item;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Items;
        Items := '';
        exit(Result);
    end;

    procedure SetReport(Id: Integer)
    begin
        ReportNo := Id;
    end;

    procedure GetReport(): Integer
    begin
        exit(ReportNo);
    end;
}

codeunit 98368 "XLP RP Runner"
{
    trigger OnRun()
    var
        L: Codeunit "XLP RP Log";
    begin
        Report.Run(L.GetReport());
    end;
}

report 98366 "XLP RPxR"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP RP Log";
}
reportextension 98366 "XLP x RPxR" extends "XLP RPxR"
{
    RDLCLayout = './reports/layouts-saveas/xlpr/x60.rdlc';
    dataset { add(Row) { column(XCol; Number * 10) { } } modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP RP Log";
}

report 98367 "XLP RPSWxRW"
{
    DefaultRenderingLayout = Wd;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Wd) { Type = Word; LayoutFile = './reports/layouts-saveas/xlpr/b65.docx'; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP RP Log";
}
reportextension 98367 "XLP x RPSWxRW" extends "XLP RPSWxRW"
{
    RDLCLayout = './reports/layouts-saveas/xlpr/x65.rdlc';
    WordLayout = './reports/layouts-saveas/xlpr/x65.docx';
    dataset { add(Row) { column(XCol; Number * 10) { } } modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP RP Log";
}

report 98368 "XLP RPNxW"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    var L: Codeunit "XLP RP Log";
}
reportextension 98368 "XLP x RPNxW" extends "XLP RPNxW"
{
    WordLayout = './reports/layouts-saveas/xlpr/xc.docx';
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP RP Log";
}

report 98369 "XLP RPTwo"
{
    DefaultLayout = RDLC;
    RDLCLayout = './reports/layouts-saveas/xlpr/b69.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    requestpage { layout { area(Content) { field(Opt; Opt) { ApplicationArea = All; } } } }
    trigger OnPreReport() begin L.A('Pre' + Format(Opt, 0, 9)); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP RP Log"; Opt: Integer;
}
reportextension 98369 "XLP x RPTwo" extends "XLP RPTwo"
{
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    requestpage { layout { addlast(Content) { field(XOpt; XOpt) { ApplicationArea = All; } } } }
    trigger OnPreReport() begin M.A('XPre' + Format(XOpt, 0, 9)); end;
    trigger OnPostReport() begin M.A('XPost'); end;
    var M: Codeunit "XLP RP Log"; XOpt: Integer;
}
reportextension 98370 "XLP y RPTwo" extends "XLP RPTwo"
{
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('YRow'); end; } }
    trigger OnPreReport() begin M.A('YPre'); end;
    trigger OnPostReport() begin M.A('YPost'); end;
    var M: Codeunit "XLP RP Log";
}

codeunit 98366 "XLP Request Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        L: Codeunit "XLP RP Log";
        Mode: Integer;
        DataFile: Text;

    local procedure NewFile(): Text
    begin
        exit(TemporaryPath() + DelChr(Format(CreateGuid()), '=', '{}-'));
    end;

    local procedure XColumn(): Text
    var
        DataSet: File;
        InS: InStream;
        Line: Text;
        Found: Text;
    begin
        if not File.Exists(DataFile) then
            exit('nofile');
        DataSet.Open(DataFile, TextEncoding::UTF8);
        DataSet.CreateInStream(InS);
        Found := 'noXCol';
        while not InS.EOS() do begin
            InS.ReadText(Line);
            if StrPos(Line, '<XCol>10</XCol>') > 0 then
                Found := 'XCol';
        end;
        DataSet.Close();
        exit(Found);
    end;

    local procedure Outcome(Id: Integer; NewMode: Integer): Text
    var
        Result: Text;
    begin
        Mode := NewMode;
        DataFile := '';
        L.SetReport(Id);
        if L.Take() <> '' then;
        Commit();
        ClearLastError();
        if Codeunit.Run(Codeunit::"XLP RP Runner") then
            Result := Format(Mode) + ':ok'
        else
            Result := Format(Mode) + ':' + GetLastErrorCode();
        if (Mode = 1) and (DataFile <> '') then
            Result += ' ' + XColumn();
        exit(Result + ' ' + L.Take() + ';');
    end;

    [Test]
    [HandlerFunctions('HandleExtRdlc')]
    procedure RequestPage_ExtRdlcOnly_EverySaveRuns()
    var
        Id: Integer;
    begin
        Id := Report::"XLP RPxR";
        Assert.AreEqual(
          '1:ok XCol Pre,XPre,Row,XRow,Row,XRow,Post;2:ok ;3:TestActionNotFound ;4:ok Pre,XPre,Row,XRow,Row,XRow,Post;' +
          '5:ok Pre,XPre,Row,XRow,Row,XRow,Post;6:ok Pre,XPre,Row,XRow,Row,XRow,Post;',
          Outcome(Id, 1) + Outcome(Id, 2) + Outcome(Id, 3) + Outcome(Id, 4) + Outcome(Id, 5) + Outcome(Id, 6), 'RPxR');
    end;

    [Test]
    [HandlerFunctions('HandleRenderingWord')]
    procedure RequestPage_BaseRenderingWord_ExtRdlcAndWord_ExcelFails()
    var
        Id: Integer;
    begin
        Id := Report::"XLP RPSWxRW";
        Assert.AreEqual(
          '1:ok XCol Pre,XPre,Row,XRow,Row,XRow,Post;2:ok ;3:TestActionNotFound ;4:ok Pre,XPre,Row,XRow,Row,XRow,Post;' +
          '5:ok Pre,XPre,Row,XRow,Row,XRow,Post;6:ReportUnsupportedFormat ;',
          Outcome(Id, 1) + Outcome(Id, 2) + Outcome(Id, 3) + Outcome(Id, 4) + Outcome(Id, 5) + Outcome(Id, 6), 'RPSWxRW');
    end;

    [Test]
    [HandlerFunctions('HandleExtWord')]
    procedure RequestPage_ExtWordOnly_OnlyXmlRuns()
    var
        Id: Integer;
    begin
        Id := Report::"XLP RPNxW";
        Assert.AreEqual(
          '1:ok noXCol Pre,XPre,Row,Row;2:ok ;4:ReportNoLayout ;5:ReportNoLayout ;6:ReportNoLayout ;',
          Outcome(Id, 1) + Outcome(Id, 2) + Outcome(Id, 4) + Outcome(Id, 5) + Outcome(Id, 6), 'RPNxW');
    end;

    [Test]
    [HandlerFunctions('HandleTwo')]
    procedure RequestPage_TwoExtensionsWithoutALayout_OneAddsAField_TriggersOfBothRun()
    var
        Id: Integer;
    begin
        Id := Report::"XLP RPTwo";
        Assert.AreEqual(
          '1:ok Pre1,XPre8,YPre,Row,XRow,YRow,Row,XRow,YRow,Post,XPost,YPost;2:ok ;' +
          '4:ok Pre3,XPre8,YPre,Row,XRow,YRow,Row,XRow,YRow,Post,XPost,YPost;' +
          '5:ok Pre4,XPre8,YPre,Row,XRow,YRow,Row,XRow,YRow,Post,XPost,YPost;' +
          '6:ok Pre5,XPre8,YPre,Row,XRow,YRow,Row,XRow,YRow,Post,XPost,YPost;',
          Outcome(Id, 1) + Outcome(Id, 2) + Outcome(Id, 4) + Outcome(Id, 5) + Outcome(Id, 6), 'RPTwo');
    end;

    [RequestPageHandler]
    procedure HandleExtRdlc(var RequestPage: TestRequestPage "XLP RPxR")
    begin
        case Mode of
            1:
                begin
                    DataFile := NewFile();
                    RequestPage.SaveAsXml(NewFile(), DataFile);
                end;
            2:
                RequestPage.Cancel().Invoke();
            3:
                RequestPage.OK().Invoke();
            4:
                RequestPage.SaveAsPdf(NewFile());
            5:
                RequestPage.SaveAsWord(NewFile());
            6:
                RequestPage.SaveAsExcel(NewFile());
        end;
    end;

    [RequestPageHandler]
    procedure HandleRenderingWord(var RequestPage: TestRequestPage "XLP RPSWxRW")
    begin
        case Mode of
            1:
                begin
                    DataFile := NewFile();
                    RequestPage.SaveAsXml(NewFile(), DataFile);
                end;
            2:
                RequestPage.Cancel().Invoke();
            3:
                RequestPage.OK().Invoke();
            4:
                RequestPage.SaveAsPdf(NewFile());
            5:
                RequestPage.SaveAsWord(NewFile());
            6:
                RequestPage.SaveAsExcel(NewFile());
        end;
    end;

    [RequestPageHandler]
    procedure HandleExtWord(var RequestPage: TestRequestPage "XLP RPNxW")
    begin
        case Mode of
            1:
                begin
                    DataFile := NewFile();
                    RequestPage.SaveAsXml(NewFile(), DataFile);
                end;
            2:
                RequestPage.Cancel().Invoke();
            4:
                RequestPage.SaveAsPdf(NewFile());
            5:
                RequestPage.SaveAsWord(NewFile());
            6:
                RequestPage.SaveAsExcel(NewFile());
        end;
    end;

    [RequestPageHandler]
    procedure HandleTwo(var RequestPage: TestRequestPage "XLP RPTwo")
    begin
        // Opt holds the value of the measuring run: 1, 2, 3 (Pdf), 4 (Word), 5 (Excel).
        if Mode > 2 then
            RequestPage.Opt.SetValue(Mode - 1)
        else
            RequestPage.Opt.SetValue(Mode);
        RequestPage.XOpt.SetValue(8);
        case Mode of
            1:
                RequestPage.SaveAsXml(NewFile(), NewFile());
            2:
                RequestPage.Cancel().Invoke();
            4:
                RequestPage.SaveAsPdf(NewFile());
            5:
                RequestPage.SaveAsWord(NewFile());
            6:
                RequestPage.SaveAsExcel(NewFile());
        end;
    end;
}
