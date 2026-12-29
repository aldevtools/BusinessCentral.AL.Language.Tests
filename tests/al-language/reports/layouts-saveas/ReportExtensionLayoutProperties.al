// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: codeunits 98351-98353 and reports/extensions 98351-98365 and 98374-98376 below; layout files in ./xlp (files with the marker <!--x--> belong to an extension).
// Probe: measured with standalone apps on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Facts: the layout properties (RDLCLayout, WordLayout, ExcelLayout) of a report extension. Per report the signature is:
//   Report.DefaultLayout [Report Layout List rows] Run,Execute,SaveAs Xml,Pdf,Word,Excel,Html (ok or error code) trigger log of the routes that run,
//   Report.RdlcLayout (which side's file)/WordLayout/ExcelLayout.
// Rule seen: the default kind is the type of DefaultRenderingLayout, else DefaultLayout, else RDLC; no extension changes it. The report has a layout
// when the base or a layout property (or rendering section) of an extension gives that kind.
// local object: the report and report extension definitions are under test.
// Not measured: DefaultLayout = Excel; a rendering section without DefaultRenderingLayout (does not compile); which file a Word stream holds.

codeunit 98351 "XLP Log"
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

codeunit 98352 "XLP Runner"
{
    trigger OnRun()
    var
        L: Codeunit "XLP Log";
    begin
        Report.Run(L.GetReport());
    end;
}

report 98351 "XLP NxRW"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98351 "XLP x NxRW" extends "XLP NxRW"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x10.rdlc';
    WordLayout = './reports/layouts-saveas/xlp/x10.docx';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98352 "XLP NxRE"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98352 "XLP x NxRE" extends "XLP NxRE"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x11.rdlc';
    ExcelLayout = './reports/layouts-saveas/xlp/x11.xlsx';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98353 "XLP NxWE"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98353 "XLP x NxWE" extends "XLP NxWE"
{
    WordLayout = './reports/layouts-saveas/xlp/x12.docx';
    ExcelLayout = './reports/layouts-saveas/xlp/x12.xlsx';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

// The extension has a layout property and nothing else.
report 98354 "XLP NxqR"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98354 "XLP x NxqR" extends "XLP NxqR"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x14.rdlc';
}

// The extension has a rendering section (Word) and no layout property.
report 98355 "XLP NxSW"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98355 "XLP x NxSW" extends "XLP NxSW"
{
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    rendering { layout(XWd) { Type = Word; LayoutFile = './reports/layouts-saveas/xlp/x16.docx'; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98356 "XLP WxR"
{
    UseRequestPage = false;
    WordLayout = './reports/layouts-saveas/xlp/b24.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98356 "XLP x WxR" extends "XLP WxR"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x24.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

// No extension.
report 98357 "XLP Wx0"
{
    UseRequestPage = false;
    WordLayout = './reports/layouts-saveas/xlp/b23.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}

report 98358 "XLP ExR"
{
    UseRequestPage = false;
    ExcelLayout = './reports/layouts-saveas/xlp/b29.xlsx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98358 "XLP x ExR" extends "XLP ExR"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x29.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98359 "XLP DWxR"
{
    UseRequestPage = false;
    DefaultLayout = Word;
    RDLCLayout = './reports/layouts-saveas/xlp/b35.rdlc';
    WordLayout = './reports/layouts-saveas/xlp/b35.docx';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98359 "XLP x DWxR" extends "XLP DWxR"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x35.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98360 "XLP SWxR"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Wd;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Wd) { Type = Word; LayoutFile = './reports/layouts-saveas/xlp/b43.docx'; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98360 "XLP x SWxR" extends "XLP SWxR"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x43.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98361 "XLP SExRW"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Xl;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering { layout(Xl) { Type = Excel; LayoutFile = './reports/layouts-saveas/xlp/b46.xlsx'; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98361 "XLP x SExRW" extends "XLP SExRW"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x46.rdlc';
    WordLayout = './reports/layouts-saveas/xlp/x46.docx';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98362 "XLP PxRW"
{
    UseRequestPage = false;
    ProcessingOnly = true;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98362 "XLP x PxRW" extends "XLP PxRW"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x51.rdlc';
    WordLayout = './reports/layouts-saveas/xlp/x51.docx';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

// Three extensions, each with an RDLCLayout.
report 98363 "XLP NxR,R,R"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98363 "XLP x NxR,R,R" extends "XLP NxR,R,R"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x56.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}
reportextension 98387 "XLP y NxR,R,R" extends "XLP NxR,R,R"
{
    RDLCLayout = './reports/layouts-saveas/xlp/y56.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin Y.A('YRow'); end; } }
    trigger OnPreReport() begin Y.A('YPre'); end;
    var Y: Codeunit "XLP Log";
}
reportextension 98388 "XLP z NxR,R,R" extends "XLP NxR,R,R"
{
    RDLCLayout = './reports/layouts-saveas/xlp/z56.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin Z.A('ZRow'); end; } }
    trigger OnPreReport() begin Z.A('ZPre'); end;
    var Z: Codeunit "XLP Log";
}

report 98364 "XLP RxRW"
{
    UseRequestPage = false;
    RDLCLayout = './reports/layouts-saveas/xlp/b19.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98364 "XLP x RxRW" extends "XLP RxRW"
{
    WordLayout = './reports/layouts-saveas/xlp/x19.docx';
    RDLCLayout = './reports/layouts-saveas/xlp/x19.rdlc';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

report 98365 "XLP SMxRW"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Wd;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    rendering
    {
        layout(Rd) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlp/b47.rdlc'; }
        layout(Wd) { Type = Word; LayoutFile = './reports/layouts-saveas/xlp/b47.docx'; }
    }
    trigger OnPreReport() begin L.A('Pre'); end;
    trigger OnPostReport() begin L.A('Post'); end;
    var L: Codeunit "XLP Log";
}
reportextension 98365 "XLP x SMxRW" extends "XLP SMxRW"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x47.rdlc';
    WordLayout = './reports/layouts-saveas/xlp/x47.docx';
    dataset { modify(Row) { trigger OnAfterAfterGetRecord() begin M.A('XRow'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

// DefaultLayout = Word with an RDLC file only, extension RDLC file only: no side has a Word layout.
report 98374 "XLP DRxR"
{
    UseRequestPage = false;
    DefaultLayout = Word;
    RDLCLayout = './reports/layouts-saveas/xlp/b19.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    var L: Codeunit "XLP Log";
}
reportextension 98374 "XLP x DRxR" extends "XLP DRxR"
{
    RDLCLayout = './reports/layouts-saveas/xlp/x19.rdlc';
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

// As above, the extension gives the Word layout.
report 98375 "XLP DRxW"
{
    UseRequestPage = false;
    DefaultLayout = Word;
    RDLCLayout = './reports/layouts-saveas/xlp/b19.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    var L: Codeunit "XLP Log";
}
reportextension 98375 "XLP x DRxW" extends "XLP DRxW"
{
    WordLayout = './reports/layouts-saveas/xlp/x19.docx';
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

// The extension has a rendering section (RDLC) and no layout property; the base report has no layout.
report 98376 "XLP NxSR"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = filter(1 .. 2)); column(Number; Number) { } trigger OnAfterGetRecord() begin L.A('Row'); end; } }
    var L: Codeunit "XLP Log";
}
reportextension 98376 "XLP x NxSR" extends "XLP NxSR"
{
    rendering { layout(XR) { Type = RDLC; LayoutFile = './reports/layouts-saveas/xlp/x19.rdlc'; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    var M: Codeunit "XLP Log";
}

codeunit 98353 "XLP Layout Property Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        L: Codeunit "XLP Log";

    [TryFunction]
    local procedure TryRoute(Id: Integer; Route: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Route of
            2:
                Report.Execute(Id, '');
            3:
                Report.SaveAs(Id, '', ReportFormat::Xml, OutS);
            4:
                Report.SaveAs(Id, '', ReportFormat::Pdf, OutS);
            5:
                Report.SaveAs(Id, '', ReportFormat::Word, OutS);
            6:
                Report.SaveAs(Id, '', ReportFormat::Excel, OutS);
            7:
                Report.SaveAs(Id, '', ReportFormat::Html, OutS);
        end;
    end;

    // Which side's RDLC file the stream holds: the extension files carry the comment <!--x-->.
    local procedure RdlcSide(Id: Integer): Text
    var
        InS: InStream;
        Line: Text;
    begin
        if not Report.RdlcLayout(Id, InS) then
            exit('no');
        if InS.EOS() then
            exit('empty');
        while not InS.EOS() do begin
            InS.ReadText(Line);
            if StrPos(Line, '<!--x-->') > 0 then
                exit('ext');
        end;
        exit('base');
    end;

    local procedure Rows(Id: Integer): Text
    var
        Layout: Record "Report Layout List";
        Me: ModuleInfo;
        Result: Text;
    begin
        NavApp.GetCurrentModuleInfo(Me);
        Layout.SetRange("Report ID", Id);
        if Layout.FindSet() then
            repeat
                Result += Layout.Name.Replace('./reports/layouts-saveas/xlp/', '') + ':' + Format(Layout."Layout Format");
                if (Layout.Caption <> Layout.Name) or (Format(Layout.ExcelLayoutMultipleDataSheets, 0, 9) <> '0') or (Layout."Application ID" <> Me.Id) or
                   (Layout."Layout Publisher" <> Me.Name + ' by ' + Me.Publisher)
                then
                    Result += '!';
                Result += ';';
            until Layout.Next() = 0;
        exit(Result);
    end;

    local procedure Signature(Id: Integer; WithRdlcSide: Boolean): Text
    var
        Result: Text;
        Outcomes: Text;
        Log: Text;
        RanLog: Text;
        Route: Integer;
        Ok: Boolean;
    begin
        L.SetReport(Id);
        Result := Format(Report.DefaultLayout(Id)) + ' [' + Rows(Id) + '] ';
        Commit();
        for Route := 1 to 7 do begin
            ClearLastError();
            if L.Take() <> '' then;
            if Route = 1 then
                Ok := Codeunit.Run(Codeunit::"XLP Runner")
            else
                Ok := TryRoute(Id, Route);
            Log := L.Take();
            if Ok then begin
                Outcomes += 'ok,';
                if RanLog = '' then
                    RanLog := Log;
                Assert.AreEqual(RanLog, Log, 'the routes that run share one trigger log, route ' + Format(Route));
            end else begin
                Outcomes += GetLastErrorCode() + ',';
                Assert.AreEqual('', Log, 'a route that fails runs no trigger, route ' + Format(Route));
            end;
        end;
        exit(Result + Outcomes + ' log=' + RanLog);
    end;

    local procedure WordAndExcelStreams(Id: Integer): Text
    var
        InS: InStream;
        Result: Text;
    begin
        Result := ' word=' + Format(Report.WordLayout(Id, InS), 0, 2);
        Result += ' excel=' + Format(Report.ExcelLayout(Id, InS), 0, 2);
        exit(Result);
    end;

    // As Signature, but the RDLC stream as answer only: which side's file it holds was not measured for these reports.
    local procedure ShortSignature(Id: Integer): Text
    var
        InS: InStream;
        Result: Text;
    begin
        Result := Signature(Id, false);
        Result += ' rdlc=' + Format(Report.RdlcLayout(Id, InS), 0, 2);
        exit(Result + WordAndExcelStreams(Id));
    end;

    local procedure Signature(Id: Integer): Text
    begin
        exit(Signature(Id, true) + WordAndExcelStreams(Id));
    end;

    [Test]
    procedure NoBaseLayout_ExtRdlcAndWord_IsRdlcReport()
    begin
        Assert.AreEqual(
          'RDLC [x10.docx:Word;x10.rdlc:RDLC;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=1 excel=0',
          Signature(Report::"XLP NxRW"), 'NxRW');
    end;

    [Test]
    procedure NoBaseLayout_ExtRdlcAndExcel_IsRdlcReport()
    begin
        Assert.AreEqual(
          'RDLC [x11.rdlc:RDLC;x11.xlsx:Excel;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=0 excel=1',
          Signature(Report::"XLP NxRE"), 'NxRE');
    end;

    [Test]
    procedure NoBaseLayout_ExtWordAndExcel_HasNoLayout()
    begin
        Assert.AreEqual(
          'RDLC [x12.docx:Word;x12.xlsx:Excel;] ReportNoLayout,ReportNoLayout,ok,ReportNoLayout,ReportNoLayout,ReportNoLayout,ReportNoLayout, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=empty word=1 excel=1',
          Signature(Report::"XLP NxWE"), 'NxWE');
    end;

    [Test]
    procedure ExtensionWithOnlyALayoutProperty_GivesTheLayout()
    begin
        Assert.AreEqual(
          'RDLC [x14.rdlc:RDLC;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=Pre,Row,Row,Post rdlc=ext word=0 excel=0',
          Signature(Report::"XLP NxqR"), 'NxqR');
    end;

    [Test]
    procedure ExtensionRenderingWord_RdlcReportHasNoLayout()
    begin
        Assert.AreEqual(
          'RDLC [XWd:Word;] ReportNoLayout,ReportNoLayout,ok,ReportNoLayout,ReportNoLayout,ReportNoLayout,ReportNoLayout, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=empty word=1 excel=0',
          Signature(Report::"XLP NxSW"), 'NxSW');
    end;

    [Test]
    procedure BaseWordOnly_NoExtension_HasNoLayout()
    begin
        Assert.AreEqual(
          'RDLC [b23.docx:Word;] ReportNoLayout,ReportNoLayout,ok,ReportNoLayout,ReportNoLayout,ReportNoLayout,ReportNoLayout, log=Pre,Row,Row,Post rdlc=no word=1 excel=0',
          Signature(Report::"XLP Wx0"), 'Wx0');
    end;

    [Test]
    procedure BaseWord_ExtRdlc_IsRdlcReport()
    begin
        Assert.AreEqual(
          'RDLC [b24.docx:Word;x24.rdlc:RDLC;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=1 excel=0',
          Signature(Report::"XLP WxR"), 'WxR');
    end;

    [Test]
    procedure BaseExcelProperty_ExtRdlc_IsRdlcReport()
    begin
        Assert.AreEqual(
          'RDLC [b29.xlsx:Excel;x29.rdlc:RDLC;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=0 excel=1',
          Signature(Report::"XLP ExR"), 'ExR');
    end;

    [Test]
    procedure BaseDefaultLayoutWord_ExtRdlc_StaysWord()
    begin
        Assert.AreEqual(
          'Word [b35.docx:Word;b35.rdlc:RDLC;x35.rdlc:RDLC;] ok,ok,ok,ok,ok,ReportUnsupportedFormat,ok, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=base word=1 excel=0',
          Signature(Report::"XLP DWxR"), 'DWxR');
    end;

    [Test]
    procedure BaseRenderingWord_ExtRdlc_StaysWord()
    begin
        Assert.AreEqual(
          'Word [x43.rdlc:RDLC;Wd:Word;] ok,ok,ok,ok,ok,ReportUnsupportedFormat,ok, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=1 excel=0',
          Signature(Report::"XLP SWxR"), 'SWxR');
    end;

    [Test]
    procedure BaseRenderingExcel_ExtRdlcAndWord_StaysExcel()
    begin
        Assert.AreEqual(
          'Excel [x46.docx:Word;x46.rdlc:RDLC;Xl:Excel;] ReportUnsupportedOperation,ReportUnsupportedOperation,ok,ReportUnsupportedFormat,ReportUnsupportedFormat,ok,ReportUnsupportedFormat, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=1 excel=1',
          Signature(Report::"XLP SExRW"), 'SExRW');
    end;

    [Test]
    procedure ProcessingOnly_ExtLayoutsChangeNothing()
    begin
        Assert.AreEqual(
          'None [x51.docx:Word;x51.rdlc:RDLC;] ok,ok,ReportProcessingOnly,ReportProcessingOnly,ReportProcessingOnly,ReportProcessingOnly,ReportProcessingOnly, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=1 excel=0',
          Signature(Report::"XLP PxRW"), 'PxRW');
    end;

    [Test]
    procedure ThreeExtensions_AllListed_TriggersInOrder()
    begin
        Assert.AreEqual(
          'RDLC [x56.rdlc:RDLC;y56.rdlc:RDLC;z56.rdlc:RDLC;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=Pre,XPre,YPre,ZPre,Row,XRow,YRow,ZRow,Row,XRow,YRow,ZRow,Post rdlc=ext word=0 excel=0',
          Signature(Report::"XLP NxR,R,R"), 'NxR,R,R');
    end;

    [Test]
    procedure BaseRdlcProperty_ExtRdlc_StreamIsTheBaseFile()
    begin
        Assert.AreEqual(
          'RDLC [b19.rdlc:RDLC;x19.docx:Word;x19.rdlc:RDLC;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=base word=1 excel=0',
          Signature(Report::"XLP RxRW"), 'RxRW');
    end;

    [Test]
    procedure RenderingDefaultWord_ExtRdlc_StreamIsTheExtensionFile()
    begin
        Assert.AreEqual(
          'Word [x47.docx:Word;x47.rdlc:RDLC;Rd:RDLC;Wd:Word;] ok,ok,ok,ok,ok,ReportUnsupportedFormat,ok, log=Pre,XPre,Row,XRow,Row,XRow,Post rdlc=ext word=1 excel=0',
          Signature(Report::"XLP SMxRW"), 'SMxRW');
    end;

    [Test]
    procedure ErrorTexts()
    var
        NoLayoutErr: Label 'Report %1 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.', Comment = '%1 = report id';
        ProcessingOnlyErr: Label 'Report %1 is a processing-only report. Output cannot be rendered and saved to a file.', Comment = '%1 = report id';
    begin
        Commit();
        Assert.IsFalse(TryRoute(Report::"XLP Wx0", 4), 'no layout');
        Assert.AreEqual(StrSubstNo(NoLayoutErr, Format(Report::"XLP Wx0", 0, 9)), GetLastErrorText(), 'ReportNoLayout text');
        Assert.IsFalse(TryRoute(Report::"XLP PxRW", 3), 'processing only');
        Assert.AreEqual(StrSubstNo(ProcessingOnlyErr, Format(Report::"XLP PxRW", 0, 9)), GetLastErrorText(), 'ReportProcessingOnly text');
        Assert.IsFalse(TryRoute(Report::"XLP SExRW", 2), 'Execute of an Excel report');
        Assert.ExpectedError('The current report operation is not supported for Excel Layout reports.');
        Assert.IsFalse(TryRoute(Report::"XLP SExRW", 4), 'Pdf of an Excel report');
        Assert.ExpectedError('The Pdf output format is not supported by the current report layout format.');
        Assert.IsFalse(TryRoute(Report::"XLP SExRW", 5), 'Word of an Excel report');
        Assert.ExpectedError('The Word output format is not supported by the current report layout format.');
        Assert.IsFalse(TryRoute(Report::"XLP SWxR", 6), 'Excel of a Word report');
        Assert.ExpectedError('The Excel output format is not supported by the current report layout format.');
        Assert.IsFalse(TryRoute(Report::"XLP NxRW", 7), 'Html of an RDLC report');
        Assert.ExpectedError('The Html output format is not supported by the current report layout format.');
    end;

    [Test]
    procedure BaseDefaultLayoutWord_NoWordLayoutAnywhere_HasNoLayout()
    begin
        Assert.AreEqual(
          'Word [b19.rdlc:RDLC;x19.rdlc:RDLC;] ReportNoLayout,ReportNoLayout,ok,ReportNoLayout,ReportNoLayout,ReportNoLayout,ReportNoLayout, log=XPre,Row,Row rdlc=1 word=0 excel=0',
          ShortSignature(Report::"XLP DRxR"), 'DRxR');
    end;

    [Test]
    procedure BaseDefaultLayoutWord_ExtWord_IsWordReport()
    begin
        Assert.AreEqual(
          'Word [b19.rdlc:RDLC;x19.docx:Word;] ok,ok,ok,ok,ok,ReportUnsupportedFormat,ok, log=XPre,Row,Row rdlc=1 word=1 excel=0',
          ShortSignature(Report::"XLP DRxW"), 'DRxW');
    end;

    [Test]
    procedure NoBaseLayout_ExtensionRenderingRdlc_IsRdlcReport()
    begin
        Assert.AreEqual(
          'RDLC [XR:RDLC;] ok,ok,ok,ok,ok,ok,ReportUnsupportedFormat, log=XPre,Row,Row rdlc=1 word=0 excel=0',
          ShortSignature(Report::"XLP NxSR"), 'NxSR');
    end;
}
