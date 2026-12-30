// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currreport/currreport-language-property
// Scope: in-scope
// Fixtures used: local log codeunit 52440, reports 52427 and 52428
// local object: the report and its log belong to this topic only.
// Facts, for a report without a region:
//   With a Language on the report variable (1031) and SaveAs, Run or Execute, OnInitReport uses the language it sets itself,
//   otherwise the session language. From OnPreReport on the language of the variable holds.
//   A language set in OnInitReport holds in every trigger for Xml, Pdf, Word, Excel and Html.
//   Format(false) is Nein in 3079 and 1031, No in 2057. The long date of 25 March is in March (German) in 3079 and 1031.
//   The caller always has the language of the session again, and the short date never changes.
// The values are language g (GlobalLanguage), short date d, long date d4, and Format of true and false (t, f, t1, f1 with
// format 1). Not measured: a region, the content of the saved output, other session and report languages.

codeunit 52440 "LT RPS Log"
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

    procedure Add(Tag: Text)
    var
        D: Date;
    begin
        D := DMY2Date(25, 3, 2026);
        Entries += '{' + Tag + ' g=' + Format(GlobalLanguage()) + ' d=' + Format(D) + ' d4=' + Format(D, 0, 4) +
            ' t=' + Format(true) + ' f=' + Format(false) + ' t1=' + Format(true, 0, 1) + ' f1=' + Format(false, 0, 1) + '}';
    end;
}

report 52427 "LT RPS Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = StartRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; TextC) { }

            trigger OnAfterGetRecord()
            begin
                SetAt(3);
                Log.Add('get');
                TextC := 'x';
            end;
        }
    }

    rendering
    {
        layout(StartRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/language-start/LtRpsStart.rdlc';
        }
    }

    var
        Log: Codeunit "LT RPS Log";
        TextC: Text;

    trigger OnInitReport()
    begin
        SetAt(1);
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        SetAt(2);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    local procedure SetAt(Here: Integer)
    begin
        if (Log.GetWhere() = Here) and (Log.GetLanguage() <> 0) then
            CurrReport.Language := Log.GetLanguage();
    end;
}

report 52428 "LT RPS Word"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = StartWord;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; TextC) { }

            trigger OnAfterGetRecord()
            begin
                SetAt(3);
                Log.Add('get');
                TextC := 'x';
            end;
        }
    }

    rendering
    {
        layout(StartWord)
        {
            Type = Word;
            LayoutFile = './reports/language-start/LtRpsStart.docx';
        }
    }

    var
        Log: Codeunit "LT RPS Log";
        TextC: Text;

    trigger OnInitReport()
    begin
        SetAt(1);
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        SetAt(2);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    local procedure SetAt(Here: Integer)
    begin
        if (Log.GetWhere() = Here) and (Log.GetLanguage() <> 0) then
            CurrReport.Language := Log.GetLanguage();
    end;
}

codeunit 52429 "Test Report Language Start"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RPS Log";

    // A report variable with Language 1031 in session 1033; OnInitReport sets nothing, 1031, 1033 or 2057.
    [Test]
    procedure SaveAsXmlVariable1031_InitNone_NoRegion()
    begin
        Go(1033, 1031, 1, 0, 1);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsXmlVariable1031_Init1031_NoRegion()
    begin
        Go(1033, 1031, 1, 1031, 1);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsXmlVariable1031_Init1033_NoRegion()
    begin
        Go(1033, 1031, 1, 1033, 1);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsXmlVariable1031_Init2057_NoRegion()
    begin
        Go(1033, 1031, 1, 2057, 1);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure RunVariable1031_InitNone_NoRegion()
    begin
        Go(1033, 1031, 1, 0, 2);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure RunVariable1031_Init1031_NoRegion()
    begin
        Go(1033, 1031, 1, 1031, 2);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure RunVariable1031_Init1033_NoRegion()
    begin
        Go(1033, 1031, 1, 1033, 2);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure RunVariable1031_Init2057_NoRegion()
    begin
        Go(1033, 1031, 1, 2057, 2);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure ExecuteVariable1031_InitNone_NoRegion()
    begin
        Go(1033, 1031, 1, 0, 3);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure ExecuteVariable1031_Init1031_NoRegion()
    begin
        Go(1033, 1031, 1, 1031, 3);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure ExecuteVariable1031_Init1033_NoRegion()
    begin
        Go(1033, 1031, 1, 1033, 3);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure ExecuteVariable1031_Init2057_NoRegion()
    begin
        Go(1033, 1031, 1, 2057, 3);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    // OnInitReport sets a language, saved in each format.
    [Test]
    procedure SaveAsXml_Init1031_Session1033_NoRegion()
    begin
        Go(1033, 0, 1, 1031, 4);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsPdf_Init1031_Session1033_NoRegion()
    begin
        Go(1033, 0, 1, 1031, 5);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsWord_Init1031_Session1033_NoRegion()
    begin
        Go(1033, 0, 1, 1031, 6);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsExcel_Init1031_Session1033_NoRegion()
    begin
        Go(1033, 0, 1, 1031, 7);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsHtmlWordLayout_Init1031_Session1033_NoRegion()
    begin
        Go(1033, 0, 1, 1031, 8);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsWordWordLayout_Init1031_Session1033_NoRegion()
    begin
        Go(1033, 0, 1, 1031, 9);
        AssertLog(German('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsXml_Init1033_Session1031_NoRegion()
    begin
        Go(1031, 0, 1, 1033, 4);
        AssertLog(English('init', '1031') + English('pre', '1031') + English('get', '1031') + English('post', '1031') + German('after', '1031'));
    end;

    [Test]
    procedure SaveAsPdf_Init1033_Session1031_NoRegion()
    begin
        Go(1031, 0, 1, 1033, 5);
        AssertLog(English('init', '1031') + English('pre', '1031') + English('get', '1031') + English('post', '1031') + German('after', '1031'));
    end;

    [Test]
    procedure SaveAsWord_Init1033_Session1031_NoRegion()
    begin
        Go(1031, 0, 1, 1033, 6);
        AssertLog(English('init', '1031') + English('pre', '1031') + English('get', '1031') + English('post', '1031') + German('after', '1031'));
    end;

    [Test]
    procedure SaveAsExcel_Init1033_Session1031_NoRegion()
    begin
        Go(1031, 0, 1, 1033, 7);
        AssertLog(English('init', '1031') + English('pre', '1031') + English('get', '1031') + English('post', '1031') + German('after', '1031'));
    end;

    [Test]
    procedure SaveAsHtmlWordLayout_Init1033_Session1031_NoRegion()
    begin
        Go(1031, 0, 1, 1033, 8);
        AssertLog(English('init', '1031') + English('pre', '1031') + English('get', '1031') + English('post', '1031') + German('after', '1031'));
    end;

    [Test]
    procedure SaveAsWordWordLayout_Init1033_Session1031_NoRegion()
    begin
        Go(1031, 0, 1, 1033, 9);
        AssertLog(English('init', '1031') + English('pre', '1031') + English('get', '1031') + English('post', '1031') + German('after', '1031'));
    end;

    // Boolean texts and long date of a language set in OnPreReport.
    [Test]
    procedure SaveAsXml_PreReport3079_NoRegion()
    begin
        Go(1033, 0, 2, 3079, 4);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsXml_PreReport2057_NoRegion()
    begin
        Go(1033, 0, 2, 2057, 4);
        AssertLog(English('init', '1033') + English('pre', '1033') + English('get', '1033') + English('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure SaveAsXml_PreReport1031_NoRegion()
    begin
        Go(1033, 0, 2, 1031, 4);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure Run_PreReport3079_NoRegion()
    begin
        Go(1033, 0, 2, 3079, 10);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure Run_PreReport2057_NoRegion()
    begin
        Go(1033, 0, 2, 2057, 10);
        AssertLog(English('init', '1033') + English('pre', '1033') + English('get', '1033') + English('post', '1033') + English('after', '1033'));
    end;

    [Test]
    procedure Run_PreReport1031_NoRegion()
    begin
        Go(1033, 0, 2, 1031, 10);
        AssertLog(English('init', '1033') + German('pre', '1033') + German('get', '1033') + German('post', '1033') + English('after', '1033'));
    end;

    local procedure Go(Session: Integer; VarLanguage: Integer; SetWhere: Integer; SetLanguage: Integer; How: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Rdlc: Report "LT RPS Rdlc";
        OutStr: OutStream;
        Previous: Integer;
        Ok: Boolean;
    begin
        Previous := GlobalLanguage();
        GlobalLanguage(Session);
        Log.Reset(SetWhere, SetLanguage);
        TempBlob.CreateOutStream(OutStr);
        Ok := true;
        if VarLanguage <> 0 then
            Rdlc.Language := VarLanguage;
        case How of
            1:
                Ok := Rdlc.SaveAs('', ReportFormat::Xml, OutStr);
            2:
                Rdlc.Run();
            3:
                Rdlc.Execute('');
            4:
                Ok := Report.SaveAs(Report::"LT RPS Rdlc", '', ReportFormat::Xml, OutStr);
            5:
                Ok := Report.SaveAs(Report::"LT RPS Rdlc", '', ReportFormat::Pdf, OutStr);
            6:
                Ok := Report.SaveAs(Report::"LT RPS Rdlc", '', ReportFormat::Word, OutStr);
            7:
                Ok := Report.SaveAs(Report::"LT RPS Rdlc", '', ReportFormat::Excel, OutStr);
            8:
                Ok := Report.SaveAs(Report::"LT RPS Word", '', ReportFormat::Html, OutStr);
            9:
                Ok := Report.SaveAs(Report::"LT RPS Word", '', ReportFormat::Word, OutStr);
            10:
                Report.Run(Report::"LT RPS Rdlc", false);
        end;
        Log.Add('after');
        GlobalLanguage(Previous);
        Assert.IsTrue(Ok, 'the report is saved');
    end;

    local procedure English(Tag: Text; Session: Text): Text
    begin
        exit('{' + Tag + ' g=' + Session + ' d=03/25/26 d4=March 25, 2026 t=Yes f=No t1=Yes f1=No}');
    end;

    local procedure German(Tag: Text; Session: Text): Text
    begin
        exit('{' + Tag + ' g=' + Session + ' d=03/25/26 d4=März 25, 2026 t=Ja f=Nein t1=Ja f1=Nein}');
    end;

    local procedure AssertLog(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'Format results in trigger order');
    end;
}
