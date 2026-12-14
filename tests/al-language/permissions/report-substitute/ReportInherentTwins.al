// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 64104-64128: log codeunit 64104, permission set 64106, warm-up report 64107, table 64128, main reports 64108-64111, Word reports, Excel reports, body reports and their helper codeunits, test codeunit 64105.
// Fixtures used: Probe Observer (69160); Permissions Mock (131006) from the dependency; the layout files reports/LtSrsRdlc.rdlc, LtSrsWord.docx and LtSrsExcel.xlsx.
// Probe: runner PR 10501 (Report InherentPermissions). The question: in an UNRESTRICTED session (no SetExactPermissionSet, no permissions mock), does a report
//   that declares InherentPermissions = X, InherentEntitlements = X or both behave exactly like an identical twin without the property? Every cell runs one
//   call on the twin (name suffix N) and on the declaring report (X InherentPermissions, E InherentEntitlements, B both) and records the outcome: ok or the
//   error code (and which of our objects the error text names), the log of the report triggers (init, request page, pre, rec, post), and what the call
//   returned (booleans and lengths, never a stream content or an id). A cell asserts both outcomes and that they are equal. The reports of a pair have the
//   same dataset, request page, triggers and layouts and differ in the property only.
//   Calls: Report.Run and RunModal (static with a request page handler or a report handler; variable), Execute, Print, SaveAs in Xml, Pdf, Html (the main
//   report), Word and Excel (reports with that default layout), static and variable, RunRequestPage; SetTableView, ObjectId, UseRequestPage, WordXmlPart,
//   RdlcLayout, WordLayout, ExcelLayout, DefaultLayout, GetSubstituteReportId, Language and FormatRegion. The property variants X, E and B are measured for Run,
//   RunModal, SaveAs Xml and SaveAs Pdf; the other calls use X only. Body reports (A: OnPreReport calls a codeunit, reads another table and the dataitem
//   skips a record; C, T, S: one of the three) are run under a set that grants Execute on the body reports and on the log codeunit and nothing else (a
//   SingleInstance codeunit is the log, because an asserterror rolls a table log back), then unrestricted.
// Facts: measured on BC 29.0, see the Expect lines (the 27.5 and 28.5 legs come from the CI run of this pull request).
// BC versions: 29.0 measured locally; 27.5 and 28.5 by the CI of this pull request

// local object: the log of the reports below; a SingleInstance codeunit survives the rollback of an asserterror
codeunit 64104 "LT RIT Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Tag: Text)
    begin
        Entries += Tag + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// local object: main report, the twin without Inherent properties
report 64108 "LT RIT Main N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtSrsRdlc.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtSrsExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: main report, RDLC default; twin N has no Inherent property
report 64109 "LT RIT Main X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtSrsRdlc.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtSrsExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: main report, RDLC default; twin N has no Inherent property
report 64110 "LT RIT Main E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtSrsRdlc.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtSrsExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: main report, RDLC default; twin N has no Inherent property
report 64111 "LT RIT Main B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtSrsRdlc.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtSrsExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: Word layout report, the twin without Inherent properties
report 64112 "LT RIT Word N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitWord;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: Excel layout report, the twin without Inherent properties
report 64113 "LT RIT Excel N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitExcel;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtSrsExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: Word layout report, twin N has no Inherent property
report 64114 "LT RIT Word X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitWord;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: Excel layout report, twin N has no Inherent property
report 64115 "LT RIT Excel X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultRenderingLayout = LtRitExcel;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    rendering
    {
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtSrsExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: a processing report that warms up the session (Run loads platform objects before the permissions are lowered)
report 64107 "LT RIT Warm"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Log.Add('warm');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: a table that the body reports read; the test inserts one row
table 64128 "LT RIT Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: body report, OnPreReport calls a codeunit and reads another table, the dataitem skips a record; twin without Inherent properties
report 64116 "LT RIT Body A N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Helper: Codeunit "LT RIT Helper AN";
        Other: Record "LT RIT Other";
    begin
        Helper.Mark();
        if Other.FindFirst() then
            Log.Add('other ' + Format(Other.Id))
        else
            Log.Add('other none');
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: the codeunit that the body report LT RIT Body A N calls (one per report: Execute is checked when a session loads an object)
codeunit 64117 "LT RIT Helper AN"
{
    procedure Mark()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('helper');
    end;
}

// local object: body report, OnPreReport calls a codeunit and reads another table, the dataitem skips a record; InherentPermissions = X
report 64118 "LT RIT Body A X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Helper: Codeunit "LT RIT Helper AX";
        Other: Record "LT RIT Other";
    begin
        Helper.Mark();
        if Other.FindFirst() then
            Log.Add('other ' + Format(Other.Id))
        else
            Log.Add('other none');
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: the codeunit that the body report LT RIT Body A X calls (one per report: Execute is checked when a session loads an object)
codeunit 64119 "LT RIT Helper AX"
{
    procedure Mark()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('helper');
    end;
}

// local object: body report, OnPreReport calls a codeunit; twin without Inherent properties
report 64120 "LT RIT Body C N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Helper: Codeunit "LT RIT Helper CN";
    begin
        Helper.Mark();
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: the codeunit that the body report LT RIT Body C N calls (one per report: Execute is checked when a session loads an object)
codeunit 64121 "LT RIT Helper CN"
{
    procedure Mark()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('helper');
    end;
}

// local object: body report, OnPreReport calls a codeunit; InherentPermissions = X
report 64122 "LT RIT Body C X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Helper: Codeunit "LT RIT Helper CX";
    begin
        Helper.Mark();
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: the codeunit that the body report LT RIT Body C X calls (one per report: Execute is checked when a session loads an object)
codeunit 64123 "LT RIT Helper CX"
{
    procedure Mark()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('helper');
    end;
}

// local object: body report, OnPreReport reads another table; twin without Inherent properties
report 64124 "LT RIT Body T N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Other: Record "LT RIT Other";
    begin
        if Other.FindFirst() then
            Log.Add('other ' + Format(Other.Id))
        else
            Log.Add('other none');
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: body report, OnPreReport reads another table; InherentPermissions = X
report 64125 "LT RIT Body T X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Other: Record "LT RIT Other";
    begin
        if Other.FindFirst() then
            Log.Add('other ' + Format(Other.Id))
        else
            Log.Add('other none');
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: body report, the dataitem skips a record with CurrReport.Skip(); twin without Inherent properties
report 64126 "LT RIT Body S N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: body report, the dataitem skips a record with CurrReport.Skip(); InherentPermissions = X
report 64127 "LT RIT Body S X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Item; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: Execute on the body reports and on the log codeunit, nothing else (no helper codeunit, no tabledata)
permissionset 64106 "LT RIT Restricted"
{
    Assignable = true;
    Permissions =
        report "LT RIT Body A N" = X,
        report "LT RIT Body A X" = X,
        report "LT RIT Body C N" = X,
        report "LT RIT Body C X" = X,
        report "LT RIT Body T N" = X,
        report "LT RIT Body T X" = X,
        report "LT RIT Body S N" = X,
        report "LT RIT Body S X" = X,
        codeunit "LT RIT Log" = X;
}

#pragma warning disable AL0667
codeunit 64105 "LT RIT Twin Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";
        Log: Codeunit "LT RIT Log";
        Blob: Codeunit "Temp Blob";
        OpResult: Text;

    local procedure Res(What: Text)
    begin
        OpResult := What;
    end;

    // The outcome of one call: ok or the error code, the object names the error text mentions, the log of the reports, what the call returned.
    local procedure Outcome(OpName: Text; V: Text) Result: Text
    var
        Verdict: Text;
        ErrText: Text;
        Mentions: Text;
    begin
        Log.Take();
        OpResult := '';
        ClearLastError();
        asserterror Dispatch(OpName, V);
        ErrText := GetLastErrorText();
        if ErrText = 'LT RIT no error' then
            Verdict := 'ok'
        else begin
            Verdict := 'error ' + GetLastErrorCode();
            if ErrText.Contains('LT RIT Helper') then
                Mentions += ' Helper';
            if ErrText.Contains('LT RIT Other') then
                Mentions += ' Other';
            if ErrText.Contains('LT RIT Body') then
                Mentions += ' Body';
            if ErrText.Contains('LT RIT Main') then
                Mentions += ' Main';
            Verdict += Mentions;
        end;
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    // Runs the call on the twin without Inherent properties (A) and on the declaring report (B) and compares the outcomes.
    local procedure Twin(OpName: Text; A: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome(OpName, A);
        OutcomeB := Outcome(OpName, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch(OpName: Text; V: Text)
    begin
        case OpName of
            'RunStatic':
                OpRunStatic(V);
            'RunVarNoPage':
                OpRunVarNoPage(V);
            'RunVarPage':
                OpRunVarPage(V);
            'RunModalStatic':
                OpRunModalStatic(V);
            'RunModalVar':
                OpRunModalVar(V);
            'ExecuteStatic':
                OpExecuteStatic(V);
            'PrintStatic':
                OpPrintStatic(V);
            'SaveAsStaticXml':
                OpSaveAsStaticXml(V);
            'SaveAsVarXml':
                OpSaveAsVarXml(V);
            'SaveAsStaticPdf':
                OpSaveAsStaticPdf(V);
            'SaveAsVarPdf':
                OpSaveAsVarPdf(V);
            'SaveAsStaticHtml':
                OpSaveAsStaticHtml(V);
            'SaveAsVarHtml':
                OpSaveAsVarHtml(V);
            'SaveAsStaticWord':
                OpSaveAsStaticWord(V);
            'SaveAsVarWord':
                OpSaveAsVarWord(V);
            'SaveAsStaticExcel':
                OpSaveAsStaticExcel(V);
            'SaveAsVarExcel':
                OpSaveAsVarExcel(V);
            'RunRequestPageStatic':
                OpRunRequestPageStatic(V);
            'RunRequestPageVar':
                OpRunRequestPageVar(V);
            'RunRequestPageVarParams':
                OpRunRequestPageVarParams(V);
            'SetTableView':
                OpSetTableView(V);
            'SetTableViewRun':
                OpSetTableViewRun(V);
            'ObjectId':
                OpObjectId(V);
            'UseRequestPageGetSet':
                OpUseRequestPageGetSet(V);
            'WordXmlPartStatic':
                OpWordXmlPartStatic(V);
            'WordXmlPartVar':
                OpWordXmlPartVar(V);
            'RdlcLayoutStatic':
                OpRdlcLayoutStatic(V);
            'WordLayoutStatic':
                OpWordLayoutStatic(V);
            'ExcelLayoutStatic':
                OpExcelLayoutStatic(V);
            'RdlcLayoutVar':
                OpRdlcLayoutVar(V);
            'WordLayoutVar':
                OpWordLayoutVar(V);
            'ExcelLayoutVar':
                OpExcelLayoutVar(V);
            'DefaultLayoutStatic':
                OpDefaultLayoutStatic(V);
            'GetSubstituteStatic':
                OpGetSubstituteStatic(V);
            'LanguageFormatRegion':
                OpLanguageFormatRegion(V);
            'BodyA':
                OpBody('A', V);
            'BodyC':
                OpBody('C', V);
            'BodyT':
                OpBody('T', V);
            'BodyS':
                OpBody('S', V);
        end;
    end;

    local procedure OpRunStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT Main N");
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT Main X");
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT Main E");
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT Main B");
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunVarNoPage(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepRN.UseRequestPage(false);
                    RepRN.Run();
                end;
            'X':
                begin
                    RepRX.UseRequestPage(false);
                    RepRX.Run();
                end;
            'E':
                begin
                    RepRE.UseRequestPage(false);
                    RepRE.Run();
                end;
            'B':
                begin
                    RepRB.UseRequestPage(false);
                    RepRB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunVarPage(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepRN.Run();
                end;
            'X':
                begin
                    RepRX.Run();
                end;
            'E':
                begin
                    RepRE.Run();
                end;
            'B':
                begin
                    RepRB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunModalStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.RunModal(Report::"LT RIT Main N");
                end;
            'X':
                begin
                    Report.RunModal(Report::"LT RIT Main X");
                end;
            'E':
                begin
                    Report.RunModal(Report::"LT RIT Main E");
                end;
            'B':
                begin
                    Report.RunModal(Report::"LT RIT Main B");
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunModalVar(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepRN.RunModal();
                end;
            'X':
                begin
                    RepRX.RunModal();
                end;
            'E':
                begin
                    RepRE.RunModal();
                end;
            'B':
                begin
                    RepRB.RunModal();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpExecuteStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.Execute(Report::"LT RIT Main N", '');
                end;
            'X':
                begin
                    Report.Execute(Report::"LT RIT Main X", '');
                end;
            'E':
                begin
                    Report.Execute(Report::"LT RIT Main E", '');
                end;
            'B':
                begin
                    Report.Execute(Report::"LT RIT Main B", '');
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPrintStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.Print(Report::"LT RIT Main N", '');
                end;
            'X':
                begin
                    Report.Print(Report::"LT RIT Main X", '');
                end;
            'E':
                begin
                    Report.Print(Report::"LT RIT Main E", '');
                end;
            'B':
                begin
                    Report.Print(Report::"LT RIT Main B", '');
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsStaticXml(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsVarXml(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRN.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRX.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRE.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRB.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsStaticPdf(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main N", '', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main X", '', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main E", '', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main B", '', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsVarPdf(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRN.SaveAs('', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRX.SaveAs('', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRE.SaveAs('', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRB.SaveAs('', ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsStaticHtml(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main N", '', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main X", '', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main E", '', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main B", '', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsVarHtml(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRN.SaveAs('', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRX.SaveAs('', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRE.SaveAs('', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepRB.SaveAs('', ReportFormat::Html, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsStaticWord(V: Text)
    var
        RepWN: Report "LT RIT Word N";
        RepWX: Report "LT RIT Word X";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Word N", '', ReportFormat::Word, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Word X", '', ReportFormat::Word, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsVarWord(V: Text)
    var
        RepWN: Report "LT RIT Word N";
        RepWX: Report "LT RIT Word X";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepWN.SaveAs('', ReportFormat::Word, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepWX.SaveAs('', ReportFormat::Word, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsStaticExcel(V: Text)
    var
        RepLN: Report "LT RIT Excel N";
        RepLX: Report "LT RIT Excel X";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Excel N", '', ReportFormat::Excel, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Excel X", '', ReportFormat::Excel, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsVarExcel(V: Text)
    var
        RepLN: Report "LT RIT Excel N";
        RepLX: Report "LT RIT Excel X";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepLN.SaveAs('', ReportFormat::Excel, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := RepLX.SaveAs('', ReportFormat::Excel, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunRequestPageStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT Main N");
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'X':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT Main X");
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'E':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT Main E");
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'B':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT Main B");
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunRequestPageVar(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Txt := RepRN.RunRequestPage();
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'X':
                begin
                    Txt := RepRX.RunRequestPage();
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'E':
                begin
                    Txt := RepRE.RunRequestPage();
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'B':
                begin
                    Txt := RepRB.RunRequestPage();
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunRequestPageVarParams(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Txt := RepRN.RunRequestPage('');
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'X':
                begin
                    Txt := RepRX.RunRequestPage('');
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'E':
                begin
                    Txt := RepRE.RunRequestPage('');
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
            'B':
                begin
                    Txt := RepRB.RunRequestPage('');
                    Res('has ReqText=' + Format(Txt.Contains('ReqText')) + ' has H=' + Format(Txt.Contains('>H<')));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSetTableView(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRN.SetTableView(IntRec);
                    Res('set');
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRX.SetTableView(IntRec);
                    Res('set');
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRE.SetTableView(IntRec);
                    Res('set');
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRB.SetTableView(IntRec);
                    Res('set');
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSetTableViewRun(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRN.SetTableView(IntRec);
                    RepRN.UseRequestPage(false);
                    RepRN.Run();
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRX.SetTableView(IntRec);
                    RepRX.UseRequestPage(false);
                    RepRX.Run();
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRE.SetTableView(IntRec);
                    RepRE.UseRequestPage(false);
                    RepRE.Run();
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    RepRB.SetTableView(IntRec);
                    RepRB.UseRequestPage(false);
                    RepRB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpObjectId(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Txt := RepRN.ObjectId(false);
                    Res('starts Report=' + Format(Txt.StartsWith('Report')) + ' has id=' + Format(Txt.Contains(Format(Report::"LT RIT Main N"))));
                end;
            'X':
                begin
                    Txt := RepRX.ObjectId(false);
                    Res('starts Report=' + Format(Txt.StartsWith('Report')) + ' has id=' + Format(Txt.Contains(Format(Report::"LT RIT Main X"))));
                end;
            'E':
                begin
                    Txt := RepRE.ObjectId(false);
                    Res('starts Report=' + Format(Txt.StartsWith('Report')) + ' has id=' + Format(Txt.Contains(Format(Report::"LT RIT Main E"))));
                end;
            'B':
                begin
                    Txt := RepRB.ObjectId(false);
                    Res('starts Report=' + Format(Txt.StartsWith('Report')) + ' has id=' + Format(Txt.Contains(Format(Report::"LT RIT Main B"))));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpUseRequestPageGetSet(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Bln := RepRN.UseRequestPage();
                    RepRN.UseRequestPage(false);
                    Res('initial=' + Format(Bln) + ' after set false=' + Format(RepRN.UseRequestPage()));
                end;
            'X':
                begin
                    Bln := RepRX.UseRequestPage();
                    RepRX.UseRequestPage(false);
                    Res('initial=' + Format(Bln) + ' after set false=' + Format(RepRX.UseRequestPage()));
                end;
            'E':
                begin
                    Bln := RepRE.UseRequestPage();
                    RepRE.UseRequestPage(false);
                    Res('initial=' + Format(Bln) + ' after set false=' + Format(RepRE.UseRequestPage()));
                end;
            'B':
                begin
                    Bln := RepRB.UseRequestPage();
                    RepRB.UseRequestPage(false);
                    Res('initial=' + Format(Bln) + ' after set false=' + Format(RepRB.UseRequestPage()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpWordXmlPartStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Txt := Report.WordXmlPart(Report::"LT RIT Main N");
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
            'X':
                begin
                    Txt := Report.WordXmlPart(Report::"LT RIT Main X");
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
            'E':
                begin
                    Txt := Report.WordXmlPart(Report::"LT RIT Main E");
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
            'B':
                begin
                    Txt := Report.WordXmlPart(Report::"LT RIT Main B");
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpWordXmlPartVar(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Txt := RepRN.WordXmlPart(false);
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
            'X':
                begin
                    Txt := RepRX.WordXmlPart(false);
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
            'E':
                begin
                    Txt := RepRE.WordXmlPart(false);
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
            'B':
                begin
                    Txt := RepRB.WordXmlPart(false);
                    Res('length>0=' + Format(StrLen(Txt) > 0) + ' has AmNum=' + Format(Txt.Contains('AmNum')));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRdlcLayoutStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Bln := Report.RdlcLayout(Report::"LT RIT Main N", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'X':
                begin
                    Bln := Report.RdlcLayout(Report::"LT RIT Main X", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'E':
                begin
                    Bln := Report.RdlcLayout(Report::"LT RIT Main E", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'B':
                begin
                    Bln := Report.RdlcLayout(Report::"LT RIT Main B", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpWordLayoutStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Bln := Report.WordLayout(Report::"LT RIT Main N", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'X':
                begin
                    Bln := Report.WordLayout(Report::"LT RIT Main X", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'E':
                begin
                    Bln := Report.WordLayout(Report::"LT RIT Main E", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'B':
                begin
                    Bln := Report.WordLayout(Report::"LT RIT Main B", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpExcelLayoutStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Bln := Report.ExcelLayout(Report::"LT RIT Main N", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'X':
                begin
                    Bln := Report.ExcelLayout(Report::"LT RIT Main X", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'E':
                begin
                    Bln := Report.ExcelLayout(Report::"LT RIT Main E", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
            'B':
                begin
                    Bln := Report.ExcelLayout(Report::"LT RIT Main B", InS);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(not InS.EOS()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRdlcLayoutVar(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepRN.RdlcLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'X':
                begin
                    RepRX.RdlcLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'E':
                begin
                    RepRE.RdlcLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'B':
                begin
                    RepRB.RdlcLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpWordLayoutVar(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepRN.WordLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'X':
                begin
                    RepRX.WordLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'E':
                begin
                    RepRE.WordLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'B':
                begin
                    RepRB.WordLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpExcelLayoutVar(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepRN.ExcelLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'X':
                begin
                    RepRX.ExcelLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'E':
                begin
                    RepRE.ExcelLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
            'B':
                begin
                    RepRB.ExcelLayout(InS);
                    Res('len>0=' + Format(not InS.EOS()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpDefaultLayoutStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Res(Format(Report.DefaultLayout(Report::"LT RIT Main N")));
                end;
            'X':
                begin
                    Res(Format(Report.DefaultLayout(Report::"LT RIT Main X")));
                end;
            'E':
                begin
                    Res(Format(Report.DefaultLayout(Report::"LT RIT Main E")));
                end;
            'B':
                begin
                    Res(Format(Report.DefaultLayout(Report::"LT RIT Main B")));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpGetSubstituteStatic(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Res('same id=' + Format(Report.GetSubstituteReportId(Report::"LT RIT Main N") = Report::"LT RIT Main N"));
                end;
            'X':
                begin
                    Res('same id=' + Format(Report.GetSubstituteReportId(Report::"LT RIT Main X") = Report::"LT RIT Main X"));
                end;
            'E':
                begin
                    Res('same id=' + Format(Report.GetSubstituteReportId(Report::"LT RIT Main E") = Report::"LT RIT Main E"));
                end;
            'B':
                begin
                    Res('same id=' + Format(Report.GetSubstituteReportId(Report::"LT RIT Main B") = Report::"LT RIT Main B"));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpLanguageFormatRegion(V: Text)
    var
        RepRN: Report "LT RIT Main N";
        RepRX: Report "LT RIT Main X";
        RepRE: Report "LT RIT Main E";
        RepRB: Report "LT RIT Main B";
        Out: OutStream;
        InS: InStream;
        IntRec: Record Integer;
        Txt: Text;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepRN.Language(1031);
                    RepRN.FormatRegion('de-DE');
                    Res('language=' + Format(RepRN.Language()) + ' region=' + RepRN.FormatRegion());
                end;
            'X':
                begin
                    RepRX.Language(1031);
                    RepRX.FormatRegion('de-DE');
                    Res('language=' + Format(RepRX.Language()) + ' region=' + RepRX.FormatRegion());
                end;
            'E':
                begin
                    RepRE.Language(1031);
                    RepRE.FormatRegion('de-DE');
                    Res('language=' + Format(RepRE.Language()) + ' region=' + RepRE.FormatRegion());
                end;
            'B':
                begin
                    RepRB.Language(1031);
                    RepRB.FormatRegion('de-DE');
                    Res('language=' + Format(RepRB.Language()) + ' region=' + RepRB.FormatRegion());
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpBody(K: Text; V: Text)
    begin
        case K + V of
            'AN':
                Report.Run(Report::"LT RIT Body A N");
            'AX':
                Report.Run(Report::"LT RIT Body A X");
            'CN':
                Report.Run(Report::"LT RIT Body C N");
            'CX':
                Report.Run(Report::"LT RIT Body C X");
            'TN':
                Report.Run(Report::"LT RIT Body T N");
            'TX':
                Report.Run(Report::"LT RIT Body T X");
            'SN':
                Report.Run(Report::"LT RIT Body S N");
            'SX':
                Report.Run(Report::"LT RIT Body S X");
        end;
        Error('LT RIT no error');
    end;

    [RequestPageHandler]
    procedure ReqN(var Req: TestRequestPage "LT RIT Main N")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CanN(var Req: TestRequestPage "LT RIT Main N")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PrvN(var Req: TestRequestPage "LT RIT Main N")
    begin
        Log.Add('request page preview');
        Req.ReqText.SetValue('H');
        Req.Preview().Invoke();
    end;

    [ReportHandler]
    procedure RhN(var Rep: Report "LT RIT Main N")
    begin
        Log.Add('report handler');
    end;

    [RequestPageHandler]
    procedure ReqX(var Req: TestRequestPage "LT RIT Main X")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CanX(var Req: TestRequestPage "LT RIT Main X")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PrvX(var Req: TestRequestPage "LT RIT Main X")
    begin
        Log.Add('request page preview');
        Req.ReqText.SetValue('H');
        Req.Preview().Invoke();
    end;

    [ReportHandler]
    procedure RhX(var Rep: Report "LT RIT Main X")
    begin
        Log.Add('report handler');
    end;

    [RequestPageHandler]
    procedure ReqE(var Req: TestRequestPage "LT RIT Main E")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CanE(var Req: TestRequestPage "LT RIT Main E")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PrvE(var Req: TestRequestPage "LT RIT Main E")
    begin
        Log.Add('request page preview');
        Req.ReqText.SetValue('H');
        Req.Preview().Invoke();
    end;

    [ReportHandler]
    procedure RhE(var Rep: Report "LT RIT Main E")
    begin
        Log.Add('report handler');
    end;

    [RequestPageHandler]
    procedure ReqB(var Req: TestRequestPage "LT RIT Main B")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CanB(var Req: TestRequestPage "LT RIT Main B")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PrvB(var Req: TestRequestPage "LT RIT Main B")
    begin
        Log.Add('request page preview');
        Req.ReqText.SetValue('H');
        Req.Preview().Invoke();
    end;

    [ReportHandler]
    procedure RhB(var Rep: Report "LT RIT Main B")
    begin
        Log.Add('report handler');
    end;

    local procedure StartMock() WasStarted: Boolean
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
    end;

    local procedure RestoreMock(WasStarted: Boolean)
    begin
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
    end;

    [Test]
    [HandlerFunctions('CanN,CanX')]
    procedure Run_Static_RequestPageCancel_X_vs_N()
    begin
        Twin('RunStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanE')]
    procedure Run_Static_RequestPageCancel_E_vs_N()
    begin
        Twin('RunStatic', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring E', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanB')]
    procedure Run_Static_RequestPageCancel_B_vs_N()
    begin
        Twin('RunStatic', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring B', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PrvN,PrvX')]
    procedure Run_Static_RequestPagePreview_X_vs_N()
    begin
        Twin('RunStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page preview;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page preview;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RhN,RhX')]
    procedure Run_Static_ReportHandler_X_vs_N()
    begin
        Twin('RunStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;report handler; | ');
        Observer.Expect('declaring X', 'ok | log=init;report handler; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Var_NoRequestPage_X_vs_N()
    begin
        Twin('RunVarNoPage', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Var_NoRequestPage_E_vs_N()
    begin
        Twin('RunVarNoPage', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Var_NoRequestPage_B_vs_N()
    begin
        Twin('RunVarNoPage', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanX')]
    procedure Run_Var_RequestPageCancel_X_vs_N()
    begin
        Twin('RunVarPage', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanX')]
    procedure RunModal_Static_RequestPageCancel_X_vs_N()
    begin
        Twin('RunModalStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanE')]
    procedure RunModal_Static_RequestPageCancel_E_vs_N()
    begin
        Twin('RunModalStatic', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring E', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanB')]
    procedure RunModal_Static_RequestPageCancel_B_vs_N()
    begin
        Twin('RunModalStatic', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring B', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PrvN,PrvX')]
    procedure RunModal_Static_RequestPagePreview_X_vs_N()
    begin
        Twin('RunModalStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page preview;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page preview;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RhN,RhX')]
    procedure RunModal_Static_ReportHandler_X_vs_N()
    begin
        Twin('RunModalStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;report handler; | ');
        Observer.Expect('declaring X', 'ok | log=init;report handler; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanX')]
    procedure RunModal_Var_RequestPageCancel_X_vs_N()
    begin
        Twin('RunModalVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanE')]
    procedure RunModal_Var_RequestPageCancel_E_vs_N()
    begin
        Twin('RunModalVar', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring E', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CanN,CanB')]
    procedure RunModal_Var_RequestPageCancel_B_vs_N()
    begin
        Twin('RunModalVar', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring B', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_Static_X_vs_N()
    begin
        Twin('ExecuteStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Print_Static_X_vs_N()
    begin
        Twin('PrintStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Static_X_vs_N()
    begin
        Twin('SaveAsStaticXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Static_E_vs_N()
    begin
        Twin('SaveAsStaticXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Static_B_vs_N()
    begin
        Twin('SaveAsStaticXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Var_X_vs_N()
    begin
        Twin('SaveAsVarXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Var_E_vs_N()
    begin
        Twin('SaveAsVarXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Var_B_vs_N()
    begin
        Twin('SaveAsVarXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_Static_X_vs_N()
    begin
        Twin('SaveAsStaticPdf', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_Static_E_vs_N()
    begin
        Twin('SaveAsStaticPdf', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_Static_B_vs_N()
    begin
        Twin('SaveAsStaticPdf', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_Var_X_vs_N()
    begin
        Twin('SaveAsVarPdf', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_Var_E_vs_N()
    begin
        Twin('SaveAsVarPdf', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_Var_B_vs_N()
    begin
        Twin('SaveAsVarPdf', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_Static_X_vs_N()
    begin
        Twin('SaveAsStaticHtml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | ret=No len>0=No');
        Observer.Expect('declaring X', 'ok | log=init; | ret=No len>0=No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsHtml_Var_X_vs_N()
    begin
        Twin('SaveAsVarHtml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | ret=No len>0=No');
        Observer.Expect('declaring X', 'ok | log=init; | ret=No len>0=No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_Static_X_vs_N()
    begin
        Twin('SaveAsStaticWord', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsWord_Var_X_vs_N()
    begin
        Twin('SaveAsVarWord', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsExcel_Static_X_vs_N()
    begin
        Twin('SaveAsStaticExcel', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsExcel_Var_X_vs_N()
    begin
        Twin('SaveAsVarExcel', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqN,ReqX')]
    procedure RunRequestPage_Static_X_vs_N()
    begin
        Twin('RunRequestPageStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page; | has ReqText=Yes has H=Yes');
        Observer.Expect('declaring X', 'ok | log=init;request page; | has ReqText=Yes has H=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqN,ReqX')]
    procedure RunRequestPage_Var_X_vs_N()
    begin
        Twin('RunRequestPageVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page; | has ReqText=Yes has H=Yes');
        Observer.Expect('declaring X', 'ok | log=init;request page; | has ReqText=Yes has H=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqN,ReqX')]
    procedure RunRequestPage_VarParams_X_vs_N()
    begin
        Twin('RunRequestPageVarParams', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page; | has ReqText=Yes has H=Yes');
        Observer.Expect('declaring X', 'ok | log=init;request page; | has ReqText=Yes has H=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_Var_X_vs_N()
    begin
        Twin('SetTableView', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | set');
        Observer.Expect('declaring X', 'ok | log=init; | set');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_Var_ThenRun_X_vs_N()
    begin
        Twin('SetTableViewRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectId_Var_X_vs_N()
    begin
        Twin('ObjectId', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | starts Report=Yes has id=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | starts Report=Yes has id=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UseRequestPage_Var_GetSet_X_vs_N()
    begin
        Twin('UseRequestPageGetSet', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | initial=Yes after set false=No');
        Observer.Expect('declaring X', 'ok | log=init; | initial=Yes after set false=No');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WordXmlPart_Static_X_vs_N()
    begin
        Twin('WordXmlPartStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | length>0=Yes has AmNum=Yes');
        Observer.Expect('declaring X', 'ok | log= | length>0=Yes has AmNum=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WordXmlPart_Var_X_vs_N()
    begin
        Twin('WordXmlPartVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | length>0=Yes has AmNum=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | length>0=Yes has AmNum=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcLayout_Static_X_vs_N()
    begin
        Twin('RdlcLayoutStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WordLayout_Static_X_vs_N()
    begin
        Twin('WordLayoutStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ExcelLayout_Static_X_vs_N()
    begin
        Twin('ExcelLayoutStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RdlcLayout_Var_X_vs_N()
    begin
        Twin('RdlcLayoutVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure WordLayout_Var_X_vs_N()
    begin
        Twin('WordLayoutVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ExcelLayout_Var_X_vs_N()
    begin
        Twin('ExcelLayoutVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultLayout_Static_X_vs_N()
    begin
        Twin('DefaultLayoutStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | RDLC');
        Observer.Expect('declaring X', 'ok | log= | RDLC');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubstituteReportId_Static_X_vs_N()
    begin
        Twin('GetSubstituteStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | same id=Yes');
        Observer.Expect('declaring X', 'ok | log= | same id=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Language_FormatRegion_Var_X_vs_N()
    begin
        Twin('LanguageFormatRegion', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | language=1031 region=de-DE');
        Observer.Expect('declaring X', 'ok | log=init; | language=1031 region=de-DE');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Body_A_RestrictedThenUnrestricted_X_vs_N()
    var
        Other: Record "LT RIT Other";
        WasStarted: Boolean;
        RestrictedN: Text;
        RestrictedX: Text;
        UnrestrictedN: Text;
        UnrestrictedX: Text;
    begin
        Report.Run(Report::"LT RIT Warm");
        Log.Take();
        Other.DeleteAll();
        Other.Id := 7;
        Other.Insert();
        Commit();
        WasStarted := StartMock();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedN := Outcome('BodyA', 'N');
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedX := Outcome('BodyA', 'X');
        RestoreMock(WasStarted);
        UnrestrictedN := Outcome('BodyA', 'N');
        UnrestrictedX := Outcome('BodyA', 'X');
        Observer.Observe('restricted N', RestrictedN);
        Observer.Observe('restricted X', RestrictedX);
        Observer.Observe('restricted equal', Format(RestrictedN = RestrictedX));
        Observer.Observe('unrestricted N', UnrestrictedN);
        Observer.Observe('unrestricted X', UnrestrictedX);
        Observer.Observe('unrestricted equal', Format(UnrestrictedN = UnrestrictedX));
        Observer.Expect('restricted N', 'error DB:ExecuteObjDenied Helper | log=init; | ');
        Observer.Expect('restricted X', 'error DB:ExecuteObjDenied Helper | log=init; | ');
        Observer.Expect('restricted equal', 'Yes');
        Observer.Expect('unrestricted N', 'ok | log=init;helper;other 7;pre;rec 1;rec 3;post; | ');
        Observer.Expect('unrestricted X', 'ok | log=init;helper;other 7;pre;rec 1;rec 3;post; | ');
        Observer.Expect('unrestricted equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Body_C_RestrictedThenUnrestricted_X_vs_N()
    var
        Other: Record "LT RIT Other";
        WasStarted: Boolean;
        RestrictedN: Text;
        RestrictedX: Text;
        UnrestrictedN: Text;
        UnrestrictedX: Text;
    begin
        Report.Run(Report::"LT RIT Warm");
        Log.Take();
        Other.DeleteAll();
        Other.Id := 7;
        Other.Insert();
        Commit();
        WasStarted := StartMock();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedN := Outcome('BodyC', 'N');
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedX := Outcome('BodyC', 'X');
        RestoreMock(WasStarted);
        UnrestrictedN := Outcome('BodyC', 'N');
        UnrestrictedX := Outcome('BodyC', 'X');
        Observer.Observe('restricted N', RestrictedN);
        Observer.Observe('restricted X', RestrictedX);
        Observer.Observe('restricted equal', Format(RestrictedN = RestrictedX));
        Observer.Observe('unrestricted N', UnrestrictedN);
        Observer.Observe('unrestricted X', UnrestrictedX);
        Observer.Observe('unrestricted equal', Format(UnrestrictedN = UnrestrictedX));
        Observer.Expect('restricted N', 'error DB:ExecuteObjDenied Helper | log=init; | ');
        Observer.Expect('restricted X', 'error DB:ExecuteObjDenied Helper | log=init; | ');
        Observer.Expect('restricted equal', 'Yes');
        Observer.Expect('unrestricted N', 'ok | log=init;helper;pre;post; | ');
        Observer.Expect('unrestricted X', 'ok | log=init;helper;pre;post; | ');
        Observer.Expect('unrestricted equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Body_T_RestrictedThenUnrestricted_X_vs_N()
    var
        Other: Record "LT RIT Other";
        WasStarted: Boolean;
        RestrictedN: Text;
        RestrictedX: Text;
        UnrestrictedN: Text;
        UnrestrictedX: Text;
    begin
        Report.Run(Report::"LT RIT Warm");
        Log.Take();
        Other.DeleteAll();
        Other.Id := 7;
        Other.Insert();
        Commit();
        WasStarted := StartMock();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedN := Outcome('BodyT', 'N');
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedX := Outcome('BodyT', 'X');
        RestoreMock(WasStarted);
        UnrestrictedN := Outcome('BodyT', 'N');
        UnrestrictedX := Outcome('BodyT', 'X');
        Observer.Observe('restricted N', RestrictedN);
        Observer.Observe('restricted X', RestrictedX);
        Observer.Observe('restricted equal', Format(RestrictedN = RestrictedX));
        Observer.Observe('unrestricted N', UnrestrictedN);
        Observer.Observe('unrestricted X', UnrestrictedX);
        Observer.Observe('unrestricted equal', Format(UnrestrictedN = UnrestrictedX));
        Observer.Expect('restricted N', 'error DB:ClientReadDenied Other | log=init; | ');
        Observer.Expect('restricted X', 'error DB:ClientReadDenied Other | log=init; | ');
        Observer.Expect('restricted equal', 'Yes');
        Observer.Expect('unrestricted N', 'ok | log=init;other 7;pre;post; | ');
        Observer.Expect('unrestricted X', 'ok | log=init;other 7;pre;post; | ');
        Observer.Expect('unrestricted equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Body_S_RestrictedThenUnrestricted_X_vs_N()
    var
        Other: Record "LT RIT Other";
        WasStarted: Boolean;
        RestrictedN: Text;
        RestrictedX: Text;
        UnrestrictedN: Text;
        UnrestrictedX: Text;
    begin
        Report.Run(Report::"LT RIT Warm");
        Log.Take();
        Other.DeleteAll();
        Other.Id := 7;
        Other.Insert();
        Commit();
        WasStarted := StartMock();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedN := Outcome('BodyS', 'N');
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('LT RIT Restricted');
        RestrictedX := Outcome('BodyS', 'X');
        RestoreMock(WasStarted);
        UnrestrictedN := Outcome('BodyS', 'N');
        UnrestrictedX := Outcome('BodyS', 'X');
        Observer.Observe('restricted N', RestrictedN);
        Observer.Observe('restricted X', RestrictedX);
        Observer.Observe('restricted equal', Format(RestrictedN = RestrictedX));
        Observer.Observe('unrestricted N', UnrestrictedN);
        Observer.Observe('unrestricted X', UnrestrictedX);
        Observer.Observe('unrestricted equal', Format(UnrestrictedN = UnrestrictedX));
        Observer.Expect('restricted N', 'ok | log=init;pre;rec 1;rec 3;post; | ');
        Observer.Expect('restricted X', 'ok | log=init;pre;rec 1;rec 3;post; | ');
        Observer.Expect('restricted equal', 'Yes');
        Observer.Expect('unrestricted N', 'ok | log=init;pre;rec 1;rec 3;post; | ');
        Observer.Expect('unrestricted X', 'ok | log=init;pre;rec 1;rec 3;post; | ');
        Observer.Expect('unrestricted equal', 'Yes');
        Observer.Verify();
    end;

    // ---- Round 3: calls with arguments (the same twin design; Outcome2, Twin2 and Dispatch2 repeat Outcome, Twin and Dispatch so that no line above moves).

    local procedure ParamsXml(ReportName: Text; ReportId: Integer): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + ReportName + '" id="' + Format(ReportId) + '"><Options><Field name="ReqText">PARAM</Field></Options><DataItems><DataItem name="AmRow">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
    end;

    local procedure Outcome2(OpName: Text; V: Text) Result: Text
    var
        Verdict: Text;
    begin
        Log.Take();
        OpResult := '';
        ClearLastError();
        asserterror Dispatch2(OpName, V);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    local procedure Twin2(OpName: Text; A: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome2(OpName, A);
        OutcomeB := Outcome2(OpName, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch2(OpName: Text; V: Text)
    begin
        case OpName of
            'RunIdFalse':
                OpRunIdFalse(V);
            'RunIdFalseFalse':
                OpRunIdFalseFalse(V);
            'RunIdFalseFalseRec':
                OpRunIdFalseFalseRec(V);
            'RunModalIdFalse':
                OpRunModalIdFalse(V);
            'RunModalIdFalseFalse':
                OpRunModalIdFalseFalse(V);
            'RunModalIdFalseFalseRec':
                OpRunModalIdFalseFalseRec(V);
            'VarSetTableViewRunModal':
                OpVarSetTableViewRunModal(V);
            'ExecuteStaticParams':
                OpExecuteStaticParams(V);
            'ExecuteVarParams':
                OpExecuteVarParams(V);
            'PrintStaticParams':
                OpPrintStaticParams(V);
            'PrintVarParams':
                OpPrintVarParams(V);
            'SaveAsPdfStaticParams':
                OpSaveAsPdfStaticParams(V);
            'SaveAsXmlStaticRecRef':
                OpSaveAsXmlStaticRecRef(V);
            'SaveAsXmlStaticParamsRecRef':
                OpSaveAsXmlStaticParamsRecRef(V);
            'DefaultLayoutVar':
                OpDefaultLayoutVar(V);
            'SetTableViewRun':
                OpSetTableViewRun(V);
        end;
    end;

    local procedure OpRunIdFalse(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT Main N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT Main X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT Main E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT Main B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunIdFalseFalse(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT Main N", false, false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT Main X", false, false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT Main E", false, false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT Main B", false, false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunIdFalseFalseRec(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT Main N", false, false, IntRec);
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT Main X", false, false, IntRec);
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT Main E", false, false, IntRec);
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT Main B", false, false, IntRec);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunModalIdFalse(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.RunModal(Report::"LT RIT Main N", false);
                end;
            'X':
                begin
                    Report.RunModal(Report::"LT RIT Main X", false);
                end;
            'E':
                begin
                    Report.RunModal(Report::"LT RIT Main E", false);
                end;
            'B':
                begin
                    Report.RunModal(Report::"LT RIT Main B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunModalIdFalseFalse(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.RunModal(Report::"LT RIT Main N", false, false);
                end;
            'X':
                begin
                    Report.RunModal(Report::"LT RIT Main X", false, false);
                end;
            'E':
                begin
                    Report.RunModal(Report::"LT RIT Main E", false, false);
                end;
            'B':
                begin
                    Report.RunModal(Report::"LT RIT Main B", false, false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpRunModalIdFalseFalseRec(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT Main N", false, false, IntRec);
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT Main X", false, false, IntRec);
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT Main E", false, false, IntRec);
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT Main B", false, false, IntRec);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpVarSetTableViewRunModal(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    RepN.SetTableView(IntRec);
                    RepN.UseRequestPage(false);
                    RepN.RunModal();
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    RepX.SetTableView(IntRec);
                    RepX.UseRequestPage(false);
                    RepX.RunModal();
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    RepE.SetTableView(IntRec);
                    RepE.UseRequestPage(false);
                    RepE.RunModal();
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    RepB.SetTableView(IntRec);
                    RepB.UseRequestPage(false);
                    RepB.RunModal();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpExecuteStaticParams(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.Execute(Report::"LT RIT Main N", ParamsXml('LT RIT Main N', 64108));
                end;
            'X':
                begin
                    Report.Execute(Report::"LT RIT Main X", ParamsXml('LT RIT Main X', 64109));
                end;
            'E':
                begin
                    Report.Execute(Report::"LT RIT Main E", ParamsXml('LT RIT Main E', 64110));
                end;
            'B':
                begin
                    Report.Execute(Report::"LT RIT Main B", ParamsXml('LT RIT Main B', 64111));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpExecuteVarParams(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepN.Execute(ParamsXml('LT RIT Main N', 64108));
                end;
            'X':
                begin
                    RepX.Execute(ParamsXml('LT RIT Main X', 64109));
                end;
            'E':
                begin
                    RepE.Execute(ParamsXml('LT RIT Main E', 64110));
                end;
            'B':
                begin
                    RepB.Execute(ParamsXml('LT RIT Main B', 64111));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPrintStaticParams(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Report.Print(Report::"LT RIT Main N", ParamsXml('LT RIT Main N', 64108));
                end;
            'X':
                begin
                    Report.Print(Report::"LT RIT Main X", ParamsXml('LT RIT Main X', 64109));
                end;
            'E':
                begin
                    Report.Print(Report::"LT RIT Main E", ParamsXml('LT RIT Main E', 64110));
                end;
            'B':
                begin
                    Report.Print(Report::"LT RIT Main B", ParamsXml('LT RIT Main B', 64111));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPrintVarParams(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    RepN.Print(ParamsXml('LT RIT Main N', 64108));
                end;
            'X':
                begin
                    RepX.Print(ParamsXml('LT RIT Main X', 64109));
                end;
            'E':
                begin
                    RepE.Print(ParamsXml('LT RIT Main E', 64110));
                end;
            'B':
                begin
                    RepB.Print(ParamsXml('LT RIT Main B', 64111));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsPdfStaticParams(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main N", ParamsXml('LT RIT Main N', 64108), ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main X", ParamsXml('LT RIT Main X', 64109), ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main E", ParamsXml('LT RIT Main E', 64110), ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT Main B", ParamsXml('LT RIT Main B', 64111), ReportFormat::Pdf, Out);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsXmlStaticRecRef(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT Main N", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT Main X", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT Main E", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT Main B", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpSaveAsXmlStaticParamsRecRef(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Bln := Report.SaveAs(Report::"LT RIT Main N", ParamsXml('LT RIT Main N', 64108), ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Bln := Report.SaveAs(Report::"LT RIT Main X", ParamsXml('LT RIT Main X', 64109), ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Bln := Report.SaveAs(Report::"LT RIT Main E", ParamsXml('LT RIT Main E', 64110), ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Bln := Report.SaveAs(Report::"LT RIT Main B", ParamsXml('LT RIT Main B', 64111), ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' len>0=' + Format(Blob.Length() > 0));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpDefaultLayoutVar(V: Text)
    var
        RepN: Report "LT RIT Main N";
        RepX: Report "LT RIT Main X";
        RepE: Report "LT RIT Main E";
        RepB: Report "LT RIT Main B";
        Out: OutStream;
        IntRec: Record Integer;
        Ref: RecordRef;
        Bln: Boolean;
    begin
        case V of
            'N':
                begin
                    Res(Format(RepN.DefaultLayout()));
                end;
            'X':
                begin
                    Res(Format(RepX.DefaultLayout()));
                end;
            'E':
                begin
                    Res(Format(RepE.DefaultLayout()));
                end;
            'B':
                begin
                    Res(Format(RepB.DefaultLayout()));
                end;
        end;
        Error('LT RIT no error');
    end;

    [Test]
    procedure Run_Static_IdFalse_X_vs_N()
    begin
        Twin2('RunIdFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalse_E_vs_N()
    begin
        Twin2('RunIdFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalse_B_vs_N()
    begin
        Twin2('RunIdFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalseFalse_X_vs_N()
    begin
        Twin2('RunIdFalseFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalseFalse_E_vs_N()
    begin
        Twin2('RunIdFalseFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalseFalse_B_vs_N()
    begin
        Twin2('RunIdFalseFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalseFalseRecord_X_vs_N()
    begin
        Twin2('RunIdFalseFalseRec', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalseFalseRecord_E_vs_N()
    begin
        Twin2('RunIdFalseFalseRec', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Static_IdFalseFalseRecord_B_vs_N()
    begin
        Twin2('RunIdFalseFalseRec', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalse_X_vs_N()
    begin
        Twin2('RunModalIdFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalse_E_vs_N()
    begin
        Twin2('RunModalIdFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalse_B_vs_N()
    begin
        Twin2('RunModalIdFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalseFalse_X_vs_N()
    begin
        Twin2('RunModalIdFalseFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalseFalse_E_vs_N()
    begin
        Twin2('RunModalIdFalseFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalseFalse_B_vs_N()
    begin
        Twin2('RunModalIdFalseFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalseFalseRecord_X_vs_N()
    begin
        Twin2('RunModalIdFalseFalseRec', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalseFalseRecord_E_vs_N()
    begin
        Twin2('RunModalIdFalseFalseRec', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Static_IdFalseFalseRecord_B_vs_N()
    begin
        Twin2('RunModalIdFalseFalseRec', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Var_SetTableView_NoRequestPage_E_vs_N()
    begin
        Twin2('SetTableViewRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Var_SetTableView_NoRequestPage_B_vs_N()
    begin
        Twin2('SetTableViewRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Var_SetTableView_NoRequestPage_X_vs_N()
    begin
        Twin2('VarSetTableViewRunModal', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Var_SetTableView_NoRequestPage_E_vs_N()
    begin
        Twin2('VarSetTableViewRunModal', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_Var_SetTableView_NoRequestPage_B_vs_N()
    begin
        Twin2('VarSetTableViewRunModal', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_Static_Parameters_X_vs_N()
    begin
        Twin2('ExecuteStaticParams', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_Var_Parameters_X_vs_N()
    begin
        Twin2('ExecuteVarParams', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Print_Static_Parameters_X_vs_N()
    begin
        Twin2('PrintStaticParams', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Print_Var_Parameters_X_vs_N()
    begin
        Twin2('PrintVarParams', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsPdf_Static_Parameters_X_vs_N()
    begin
        Twin2('SaveAsPdfStaticParams', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 2;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Static_RecordRef_X_vs_N()
    begin
        Twin2('SaveAsXmlStaticRecRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_Static_ParametersRecordRef_X_vs_N()
    begin
        Twin2('SaveAsXmlStaticParamsRecRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ret=Yes len>0=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultLayout_Var_X_vs_N()
    begin
        Twin2('DefaultLayoutVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | RDLC');
        Observer.Expect('declaring X', 'ok | log=init; | RDLC');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    // ---- Round 4: ProcessingOnly reports. LT RIT PO N/X/E/B have a dataset, a request page and OnInitReport, OnPreReport, OnAfterGetRecord and OnPostReport logs;
    // LT RIT Pin N/X/E/B have no dataset, no request page and an OnPreReport log only (the shape of Report_InherentPermissions_Runs,
    // Report_InherentEntitlements_Runs and Report_Both_RunModal of the runner neighbor 8080). N declares nothing, X InherentPermissions = X,
    // E InherentEntitlements = X, B both. Unrestricted session. Outcome3, Twin3 and Dispatch3 repeat Outcome, Twin and Dispatch so that no line above moves.

    local procedure Outcome3(OpName: Text; V: Text) Result: Text
    var
        Verdict: Text;
    begin
        Log.Take();
        OpResult := '';
        ClearLastError();
        asserterror Dispatch3(OpName, V);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    local procedure Twin3(OpName: Text; A: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome3(OpName, A);
        OutcomeB := Outcome3(OpName, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch3(OpName: Text; V: Text)
    begin
        case OpName of
            'PoRunReq':
                OpPoRunReq(V);
            'PoRunModalReq':
                OpPoRunModalReq(V);
            'PoRunIdFalse':
                OpPoRunIdFalse(V);
            'PoRunIdFalseRec':
                OpPoRunIdFalseRec(V);
            'PoRunModalIdFalse':
                OpPoRunModalIdFalse(V);
            'PoRunModalIdFalseRec':
                OpPoRunModalIdFalseRec(V);
            'PoVarRun':
                OpPoVarRun(V);
            'PoVarRunModal':
                OpPoVarRunModal(V);
            'PoExecute':
                OpPoExecute(V);
            'PinRun':
                OpPinRun(V);
            'PinRunModal':
                OpPinRunModal(V);
        end;
    end;

    local procedure OpPoRunReq(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT PO N");
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT PO X");
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT PO E");
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT PO B");
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoRunModalReq(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.RunModal(Report::"LT RIT PO N");
                end;
            'X':
                begin
                    Report.RunModal(Report::"LT RIT PO X");
                end;
            'E':
                begin
                    Report.RunModal(Report::"LT RIT PO E");
                end;
            'B':
                begin
                    Report.RunModal(Report::"LT RIT PO B");
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoRunIdFalse(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT PO N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT PO X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT PO E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT PO B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoRunIdFalseRec(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT PO N", false, false, IntRec);
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT PO X", false, false, IntRec);
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT PO E", false, false, IntRec);
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.Run(Report::"LT RIT PO B", false, false, IntRec);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoRunModalIdFalse(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.RunModal(Report::"LT RIT PO N", false);
                end;
            'X':
                begin
                    Report.RunModal(Report::"LT RIT PO X", false);
                end;
            'E':
                begin
                    Report.RunModal(Report::"LT RIT PO E", false);
                end;
            'B':
                begin
                    Report.RunModal(Report::"LT RIT PO B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoRunModalIdFalseRec(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT PO N", false, false, IntRec);
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT PO X", false, false, IntRec);
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT PO E", false, false, IntRec);
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    Report.RunModal(Report::"LT RIT PO B", false, false, IntRec);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoVarRun(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    RepN.SetTableView(IntRec);
                    RepN.UseRequestPage(false);
                    RepN.Run();
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    RepX.SetTableView(IntRec);
                    RepX.UseRequestPage(false);
                    RepX.Run();
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    RepE.SetTableView(IntRec);
                    RepE.UseRequestPage(false);
                    RepE.Run();
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    RepB.SetTableView(IntRec);
                    RepB.UseRequestPage(false);
                    RepB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoVarRunModal(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    IntRec.SetRange(Number, 2);
                    RepN.SetTableView(IntRec);
                    RepN.UseRequestPage(false);
                    RepN.RunModal();
                end;
            'X':
                begin
                    IntRec.SetRange(Number, 2);
                    RepX.SetTableView(IntRec);
                    RepX.UseRequestPage(false);
                    RepX.RunModal();
                end;
            'E':
                begin
                    IntRec.SetRange(Number, 2);
                    RepE.SetTableView(IntRec);
                    RepE.UseRequestPage(false);
                    RepE.RunModal();
                end;
            'B':
                begin
                    IntRec.SetRange(Number, 2);
                    RepB.SetTableView(IntRec);
                    RepB.UseRequestPage(false);
                    RepB.RunModal();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPoExecute(V: Text)
    var
        RepN: Report "LT RIT PO N";
        RepX: Report "LT RIT PO X";
        RepE: Report "LT RIT PO E";
        RepB: Report "LT RIT PO B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Execute(Report::"LT RIT PO N", ParamsXml('LT RIT PO N', 64164));
                end;
            'X':
                begin
                    Report.Execute(Report::"LT RIT PO X", ParamsXml('LT RIT PO X', 64165));
                end;
            'E':
                begin
                    Report.Execute(Report::"LT RIT PO E", ParamsXml('LT RIT PO E', 64166));
                end;
            'B':
                begin
                    Report.Execute(Report::"LT RIT PO B", ParamsXml('LT RIT PO B', 64167));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPinRun(V: Text)
    var
        RepN: Report "LT RIT Pin N";
        RepX: Report "LT RIT Pin X";
        RepE: Report "LT RIT Pin E";
        RepB: Report "LT RIT Pin B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT Pin N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT Pin X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT Pin E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT Pin B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpPinRunModal(V: Text)
    var
        RepN: Report "LT RIT Pin N";
        RepX: Report "LT RIT Pin X";
        RepE: Report "LT RIT Pin E";
        RepB: Report "LT RIT Pin B";
        Out: OutStream;
        IntRec: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.RunModal(Report::"LT RIT Pin N", false);
                end;
            'X':
                begin
                    Report.RunModal(Report::"LT RIT Pin X", false);
                end;
            'E':
                begin
                    Report.RunModal(Report::"LT RIT Pin E", false);
                end;
            'B':
                begin
                    Report.RunModal(Report::"LT RIT Pin B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    [RequestPageHandler]
    procedure PoOkN(var Req: TestRequestPage "LT RIT PO N")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PoCanN(var Req: TestRequestPage "LT RIT PO N")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PoOkX(var Req: TestRequestPage "LT RIT PO X")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PoCanX(var Req: TestRequestPage "LT RIT PO X")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PoOkE(var Req: TestRequestPage "LT RIT PO E")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PoCanE(var Req: TestRequestPage "LT RIT PO E")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure PoOkB(var Req: TestRequestPage "LT RIT PO B")
    begin
        Log.Add('request page');
        Req.ReqText.SetValue('H');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PoCanB(var Req: TestRequestPage "LT RIT PO B")
    begin
        Log.Add('request page cancel');
        Req.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('PoOkN,PoOkX')]
    procedure PoRunStatic_RequestPageOk_X_vs_N()
    begin
        Twin3('PoRunReq', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoOkN,PoOkE')]
    procedure PoRunStatic_RequestPageOk_E_vs_N()
    begin
        Twin3('PoRunReq', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoOkN,PoOkB')]
    procedure PoRunStatic_RequestPageOk_B_vs_N()
    begin
        Twin3('PoRunReq', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoCanN,PoCanX')]
    procedure PoRunStatic_RequestPageCancel_X_vs_N()
    begin
        Twin3('PoRunReq', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoCanN,PoCanE')]
    procedure PoRunStatic_RequestPageCancel_E_vs_N()
    begin
        Twin3('PoRunReq', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring E', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoCanN,PoCanB')]
    procedure PoRunStatic_RequestPageCancel_B_vs_N()
    begin
        Twin3('PoRunReq', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring B', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoOkN,PoOkX')]
    procedure PoRunModalStatic_RequestPageOk_X_vs_N()
    begin
        Twin3('PoRunModalReq', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoOkN,PoOkE')]
    procedure PoRunModalStatic_RequestPageOk_E_vs_N()
    begin
        Twin3('PoRunModalReq', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoOkN,PoOkB')]
    procedure PoRunModalStatic_RequestPageOk_B_vs_N()
    begin
        Twin3('PoRunModalReq', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;request page;pre H;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoCanN,PoCanX')]
    procedure PoRunModalStatic_RequestPageCancel_X_vs_N()
    begin
        Twin3('PoRunModalReq', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring X', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoCanN,PoCanE')]
    procedure PoRunModalStatic_RequestPageCancel_E_vs_N()
    begin
        Twin3('PoRunModalReq', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring E', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PoCanN,PoCanB')]
    procedure PoRunModalStatic_RequestPageCancel_B_vs_N()
    begin
        Twin3('PoRunModalReq', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;request page cancel; | ');
        Observer.Expect('declaring B', 'ok | log=init;request page cancel; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Static_IdFalse_X_vs_N()
    begin
        Twin3('PoRunIdFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Static_IdFalse_E_vs_N()
    begin
        Twin3('PoRunIdFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Static_IdFalse_B_vs_N()
    begin
        Twin3('PoRunIdFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Static_IdFalseFalseRecord_X_vs_N()
    begin
        Twin3('PoRunIdFalseRec', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Static_IdFalseFalseRecord_E_vs_N()
    begin
        Twin3('PoRunIdFalseRec', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Static_IdFalseFalseRecord_B_vs_N()
    begin
        Twin3('PoRunIdFalseRec', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Static_IdFalse_X_vs_N()
    begin
        Twin3('PoRunModalIdFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Static_IdFalse_E_vs_N()
    begin
        Twin3('PoRunModalIdFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Static_IdFalse_B_vs_N()
    begin
        Twin3('PoRunModalIdFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Static_IdFalseFalseRecord_X_vs_N()
    begin
        Twin3('PoRunModalIdFalseRec', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Static_IdFalseFalseRecord_E_vs_N()
    begin
        Twin3('PoRunModalIdFalseRec', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Static_IdFalseFalseRecord_B_vs_N()
    begin
        Twin3('PoRunModalIdFalseRec', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Var_SetTableView_NoRequestPage_X_vs_N()
    begin
        Twin3('PoVarRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Var_SetTableView_NoRequestPage_E_vs_N()
    begin
        Twin3('PoVarRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRun_Var_SetTableView_NoRequestPage_B_vs_N()
    begin
        Twin3('PoVarRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Var_SetTableView_NoRequestPage_X_vs_N()
    begin
        Twin3('PoVarRunModal', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Var_SetTableView_NoRequestPage_E_vs_N()
    begin
        Twin3('PoVarRunModal', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoRunModal_Var_SetTableView_NoRequestPage_B_vs_N()
    begin
        Twin3('PoVarRunModal', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoExecute_Static_Parameters_X_vs_N()
    begin
        Twin3('PoExecute', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoExecute_Static_Parameters_E_vs_N()
    begin
        Twin3('PoExecute', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PoExecute_Static_Parameters_B_vs_N()
    begin
        Twin3('PoExecute', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PinRun_Static_IdFalse_X_vs_N()
    begin
        Twin3('PinRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring X', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PinRun_Static_IdFalse_E_vs_N()
    begin
        Twin3('PinRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring E', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PinRun_Static_IdFalse_B_vs_N()
    begin
        Twin3('PinRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring B', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PinRunModal_Static_IdFalse_X_vs_N()
    begin
        Twin3('PinRunModal', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring X', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PinRunModal_Static_IdFalse_E_vs_N()
    begin
        Twin3('PinRunModal', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring E', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PinRunModal_Static_IdFalse_B_vs_N()
    begin
        Twin3('PinRunModal', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring B', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;
}
#pragma warning restore AL0667

// local object: ProcessingOnly report with a dataset and a request page; the twin without Inherent properties
report 64164 "LT RIT PO N"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly report with a dataset and a request page; InherentPermissions = X
report 64165 "LT RIT PO X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly report with a dataset and a request page; InherentEntitlements = X
report 64166 "LT RIT PO E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly report with a dataset and a request page; both properties
report 64167 "LT RIT PO B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqText);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        ReqText: Text[50];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly report without dataset and request page, OnPreReport log only; the twin without Inherent properties
report 64168 "LT RIT Pin N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('pre');
    end;
}

// local object: ProcessingOnly report without dataset and request page, OnPreReport log only; InherentPermissions = X
report 64169 "LT RIT Pin X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;

    trigger OnPreReport()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('pre');
    end;
}

// local object: ProcessingOnly report without dataset and request page, OnPreReport log only; InherentEntitlements = X
report 64170 "LT RIT Pin E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentEntitlements = X;

    trigger OnPreReport()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('pre');
    end;
}

// local object: ProcessingOnly report without dataset and request page, OnPreReport log only; both properties
report 64171 "LT RIT Pin B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnPreReport()
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('pre');
    end;
}
