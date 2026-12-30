// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currreport/currreport-language-property
// Scope: in-scope
// Fixtures used: local enum, log and report 52335..52337
// Facts: CurrReport.Language changes the language Format uses for dates, Boolean and enum captions from the statement on until the report
//   ends, for every way of starting it. Short date, decimal format and GlobalLanguage() do not change, and the caller keeps its language.
// local object: the report and its log belong to this topic only.

enum 52335 "LT RepLang Enum"
{
    value(0; Alpha)
    {
        CaptionML = ENU = 'First one', DEU = 'Erster';
    }
}

codeunit 52336 "LT RepLang Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        SetWhere: Integer;
        SetLanguage: Integer;

    procedure Reset(NewWhere: Integer; NewLanguage: Integer)
    begin
        Entries := '';
        SetWhere := NewWhere;
        SetLanguage := NewLanguage;
    end;

    procedure GetWhere(): Integer
    begin
        exit(SetWhere);
    end;

    procedure GetLanguage(): Integer
    begin
        exit(SetLanguage);
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Fmt(Tag: Text): Text
    var
        D: Date;
        Dec: Decimal;
        B: Boolean;
        E: Enum "LT RepLang Enum";
        T: Text;
    begin
        D := DMY2Date(25, 3, 2026);
        Dec := 1234567.89;
        B := true;
        T := StrSubstNo('{%1 g=%2 d=%3 d4=%4 mw=%5 n=%6 b=%7 e=%8}', Tag, GlobalLanguage(), Format(D), Format(D, 0, 4),
            Format(D, 0, '<Month Text> <Weekday Text>'), Format(Dec), Format(B), Format(E));
        Entries += T;
        exit(T);
    end;
}

report 52337 "LT RepLang Report"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LangRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(AmNum; Number) { }
            column(AmReq; 'v') { }
            column(AmMark; 'v') { }
            column(TextC; TextC) { }
            column(ColC; Log.Fmt('col')) { }

            trigger OnAfterGetRecord()
            begin
                SetAt(3);
                TextC := Log.Fmt('get');
            end;
        }
    }

    rendering
    {
        layout(LangRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtAmRdlcText.rdlc';
        }
    }

    var
        Log: Codeunit "LT RepLang Log";
        TextC: Text;

    trigger OnInitReport()
    begin
        SetAt(1);
        Log.Fmt('init');
    end;

    trigger OnPreReport()
    begin
        SetAt(2);
        Log.Fmt('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Fmt('post');
    end;

    local procedure SetAt(Here: Integer)
    begin
        if (Log.GetWhere() = Here) and (Log.GetLanguage() <> 0) then
            CurrReport.Language := Log.GetLanguage();
    end;
}

codeunit 52338 "Test Report Language Scope"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        Log: Codeunit "LT RepLang Log";
        Xml: Text;

    // Entry order: init, pre, get, col, post (inside the report), after (the caller).
    [Test]
    procedure SaveAsXml_1033To1031_SetInOnAfterGetRecord()
    begin
        Go(1033, 1031, 3, 1);
        AssertLog(English('init', 1033) + English('pre', 1033) + German('get', 1033) + German('col', 1033) + German('post', 1033) + English('after', 1033));
        AssertDatasetHas(German('get', 1033));
    end;

    [Test]
    procedure SaveAsXml_1031To1033_SetInOnAfterGetRecord()
    begin
        Go(1031, 1033, 3, 1);
        AssertLog(German('init', 1031) + German('pre', 1031) + English('get', 1031) + English('col', 1031) + English('post', 1031) + German('after', 1031));
        AssertDatasetHas(English('get', 1031));
    end;

    [Test]
    procedure SaveAsXml_1033_NotSet()
    begin
        Go(1033, 0, 3, 1);
        AssertLog(English('init', 1033) + English('pre', 1033) + English('get', 1033) + English('col', 1033) + English('post', 1033) + English('after', 1033));
        AssertDatasetHas(English('get', 1033));
    end;

    [Test]
    procedure SaveAsXml_1031_NotSet()
    begin
        Go(1031, 0, 3, 1);
        AssertLog(German('init', 1031) + German('pre', 1031) + German('get', 1031) + German('col', 1031) + German('post', 1031) + German('after', 1031));
        AssertDatasetHas(German('get', 1031));
    end;

    [Test]
    procedure SaveAsXml_1033To1031_SetInOnInitReport()
    begin
        Go(1033, 1031, 1, 1);
        AssertLog(German('init', 1033) + German('pre', 1033) + German('get', 1033) + German('col', 1033) + German('post', 1033) + English('after', 1033));
        AssertDatasetHas(German('get', 1033));
    end;

    [Test]
    procedure SaveAsXml_1033To1031_SetInOnPreReport()
    begin
        Go(1033, 1031, 2, 1);
        AssertLog(English('init', 1033) + German('pre', 1033) + German('get', 1033) + German('col', 1033) + German('post', 1033) + English('after', 1033));
        AssertDatasetHas(German('get', 1033));
    end;

    [Test]
    procedure SaveAsXml_1031To1033_SetInOnPreReport()
    begin
        Go(1031, 1033, 2, 1);
        AssertLog(German('init', 1031) + English('pre', 1031) + English('get', 1031) + English('col', 1031) + English('post', 1031) + German('after', 1031));
        AssertDatasetHas(English('get', 1031));
    end;

    [Test]
    procedure SaveAsPdf_1033To1031_SetInOnAfterGetRecord()
    begin
        Go(1033, 1031, 3, 2);
        AssertLog(English('init', 1033) + English('pre', 1033) + German('get', 1033) + German('col', 1033) + German('post', 1033) + English('after', 1033));
    end;

    [Test]
    procedure SaveAsPdf_1031To1033_SetInOnAfterGetRecord()
    begin
        Go(1031, 1033, 3, 2);
        AssertLog(German('init', 1031) + German('pre', 1031) + English('get', 1031) + English('col', 1031) + English('post', 1031) + German('after', 1031));
    end;

    [Test]
    procedure SaveAsXml_ReportVariable_1033To1031_SetInOnAfterGetRecord()
    begin
        Go(1033, 1031, 3, 3);
        AssertLog(English('init', 1033) + English('pre', 1033) + German('get', 1033) + German('col', 1033) + German('post', 1033) + English('after', 1033));
        AssertDatasetHas(German('get', 1033));
    end;

    [Test]
    procedure Run_1033To1031_SetInOnAfterGetRecord()
    begin
        Go(1033, 1031, 3, 4);
        AssertLog(English('init', 1033) + English('pre', 1033) + German('get', 1033) + German('col', 1033) + German('post', 1033) + English('after', 1033));
    end;

    [Test]
    procedure Run_1031To1033_SetInOnAfterGetRecord()
    begin
        Go(1031, 1033, 3, 4);
        AssertLog(German('init', 1031) + German('pre', 1031) + English('get', 1031) + English('col', 1031) + English('post', 1031) + German('after', 1031));
    end;

    local procedure Go(Session: Integer; ReportLanguageId: Integer; SetWhere: Integer; HowStarted: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Report1: Report "LT RepLang Report";
        OutStr: OutStream;
        InStr: InStream;
        Line: Text;
        Previous: Integer;
    begin
        Previous := GlobalLanguage();
        GlobalLanguage(Session);
        Log.Reset(SetWhere, ReportLanguageId);
        Xml := '';
        TempBlob.CreateOutStream(OutStr);
        case HowStarted of
            1:
                Report.SaveAs(Report::"LT RepLang Report", '', ReportFormat::Xml, OutStr);
            2:
                Report.SaveAs(Report::"LT RepLang Report", '', ReportFormat::Pdf, OutStr);
            3:
                Report1.SaveAs('', ReportFormat::Xml, OutStr);
            4:
                Report.Run(Report::"LT RepLang Report", false);
        end;
        if HowStarted in [1, 3] then begin
            TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
            while not InStr.EOS do begin
                InStr.ReadText(Line);
                Xml += Line;
            end;
        end;
        Log.Fmt('after');
        GlobalLanguage(Previous);
    end;

    local procedure English(Tag: Text; Session: Integer): Text
    begin
        exit(StrSubstNo('{%1 g=%2 d=03/25/26 d4=March 25, 2026 mw=March Wednesday n=1,234,567.89 b=Yes e=First one}', Tag, Session));
    end;

    local procedure German(Tag: Text; Session: Integer): Text
    begin
        exit(StrSubstNo('{%1 g=%2 d=03/25/26 d4=März 25, 2026 mw=März Mittwoch n=1,234,567.89 b=Ja e=Erster}', Tag, Session));
    end;

    local procedure AssertLog(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'Format results in trigger order');
    end;

    local procedure AssertDatasetHas(Expected: Text)
    begin
        Assert.IsTrue(StrPos(Xml, Expected) > 0, 'the Xml dataset holds the same text as the trigger: ' + Expected);
    end;
}
