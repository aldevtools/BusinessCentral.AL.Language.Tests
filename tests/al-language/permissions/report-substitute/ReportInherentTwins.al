// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Object ids 64104-64128: log codeunit 64104, permission set 64106, warm-up report 64107, table 64128, main reports 64108-64111, Word reports, Excel reports, body reports and their helper codeunits, test codeunit 64105.
// Fixtures used: Probe Observer (69160); Permissions Mock (131006) from the dependency; copies of reports/LtSrsRdlc.rdlc, LtSrsWord.docx and LtSrsExcel.xlsx, one per layout (the compiler updates a layout file; a shared one fails with AL0445).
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
// BC versions: 27, 28, 29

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
            LayoutFile = './reports/LtRitSRdlc64108.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtRitSWord64108.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtRitSExcel64108.xlsx';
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
            LayoutFile = './reports/LtRitSRdlc64109.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtRitSWord64109.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtRitSExcel64109.xlsx';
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
            LayoutFile = './reports/LtRitSRdlc64110.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtRitSWord64110.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtRitSExcel64110.xlsx';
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
            LayoutFile = './reports/LtRitSRdlc64111.rdlc';
        }
        layout(LtRitWord)
        {
            Type = Word;
            LayoutFile = './reports/LtRitSWord64111.docx';
        }
        layout(LtRitExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtRitSExcel64111.xlsx';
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
            LayoutFile = './reports/LtRitSWord64112.docx';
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
            LayoutFile = './reports/LtRitSExcel64113.xlsx';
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
            LayoutFile = './reports/LtRitSWord64114.docx';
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
            LayoutFile = './reports/LtRitSExcel64115.xlsx';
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

    // ---- Round 5: evidence per report feature (reports LT RIT F<code> N/X/E/B, started with Report.Run(Id, false) and SaveAs Xml; unrestricted), static Execute with
    // parameters and a RecordRef on the main reports, and a second report variable of an already loaded report, created before and after the permissions are lowered. Outcome4, Twin4 and Dispatch4 repeat
    // Outcome, Twin and Dispatch so that no line above moves. Codes: IA no OnInitReport, IM empty, IL logging, IQ logging then CurrReport.Quit; CU a codeunit that writes
    // another table in OnPreReport and OnPostReport; DP OnPreDataItem filter; DG OnAfterGetRecord skip and global; DD OnPostDataItem; ND nested data item with DataItemLink;
    // CO columns (field, expression, codeunit result, literal); RP request page with OnOpenPage and two fields; RX reportextension with OnPreReport and an added column; CB combined.
    // Facts (BC 29.0; BC 27.5 and 28.5 in the CI run):
    //   - Every cell equals its twin: the declaring reports (X, E, B) give the outcome of N in all features, the four Execute argument forms and all variable births.
    //   - A CurrReport.Quit in OnInitReport ends Run, Execute and SaveAs Xml with no OnPreReport; SaveAs returns false and writes no data. Without an OnInitReport, with an empty one and with a logging one, the same data and the same triggers run.
    //   - Execute with a RecordRef: the RecordRef filter replaces the data item view of the report; with parameters the request page values (ReqText) reach OnPreReport, and a dataitem filter in the parameters is replaced by the RecordRef filter.
    //   - The H5 cells use a second variable of a report that an earlier variable already loaded (Execute is checked when the session loads an object, so they do not measure a first load; see round 5b).

    local procedure ClearTab()
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.DeleteAll();
    end;

    local procedure TabCount(): Integer
    var
        Tab: Record "LT RIT F Tab";
    begin
        exit(Tab.Count());
    end;

    // Reduces the data XML to its data items and columns: (D)ata item name, (C)olumn name and value, brackets for nested items. The header with the report name,
    // id and language is dropped.
    local procedure XmlText(ReportName: Text): Text
    var
        InS: InStream;
        Line: Text;
        Txt: Text;
        Result: Text;
        P: Integer;
        PDi: Integer;
        PCo: Integer;
        POpen: Integer;
        PClose: Integer;
        Best: Integer;
        Q1: Integer;
        Q2: Integer;
        E1: Integer;
    begin
        Blob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Txt += Line;
        end;
        P := 1;
        repeat
            PDi := Txt.IndexOf('<DataItem ', P);
            PCo := Txt.IndexOf('<Column name="', P);
            POpen := Txt.IndexOf('<DataItems>', P);
            PClose := Txt.IndexOf('</DataItems>', P);
            Best := 0;
            if (PDi > 0) and ((Best = 0) or (PDi < Best)) then
                Best := PDi;
            if (PCo > 0) and ((Best = 0) or (PCo < Best)) then
                Best := PCo;
            if (POpen > 0) and ((Best = 0) or (POpen < Best)) then
                Best := POpen;
            if (PClose > 0) and ((Best = 0) or (PClose < Best)) then
                Best := PClose;
            if Best > 0 then begin
                case Best of
                    PDi:
                        begin
                            Q1 := Txt.IndexOf('name="', Best);
                            Q2 := Txt.IndexOf('"', Q1 + 6);
                            Result += 'D:' + CopyStr(Txt, Q1 + 6, Q2 - Q1 - 6) + ' ';
                            P := Best + 10;
                        end;
                    PCo:
                        begin
                            Q1 := Best + 14;
                            Q2 := Txt.IndexOf('"', Q1);
                            E1 := Txt.IndexOf('</Column>', Q2);
                            Result += 'C:' + CopyStr(Txt, Q1, Q2 - Q1) + '=' + CopyStr(Txt, Q2 + 2, E1 - Q2 - 2) + ' ';
                            P := E1 + 9;
                        end;
                    POpen:
                        begin
                            Result += '( ';
                            P := Best + 11;
                        end;
                    PClose:
                        begin
                            Result += ') ';
                            P := Best + 12;
                        end;
                end;
            end;
        until Best = 0;
        exit(Result);
    end;

    local procedure NoFilterXml(ReportName: Text; ReportId: Integer): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + ReportName + '" id="' + Format(ReportId) + '"><Options><Field name="ReqText">PARAM</Field></Options></ReportParameters>');
    end;

    local procedure Outcome4(OpName: Text; V: Text) Result: Text
    var
        Verdict: Text;
    begin
        Log.Take();
        OpResult := '';
        ClearLastError();
        asserterror Dispatch4(OpName, V);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    local procedure Twin4(OpName: Text; A: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome4(OpName, A);
        OutcomeB := Outcome4(OpName, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch4(OpName: Text; V: Text)
    begin
        case OpName of
            'FIARun':
                OpFIARun(V);
            'FIAXml':
                OpFIAXml(V);
            'FIMRun':
                OpFIMRun(V);
            'FIMXml':
                OpFIMXml(V);
            'FILRun':
                OpFILRun(V);
            'FILXml':
                OpFILXml(V);
            'FIQRun':
                OpFIQRun(V);
            'FIQXml':
                OpFIQXml(V);
            'FCURun':
                OpFCURun(V);
            'FCUXml':
                OpFCUXml(V);
            'FDPRun':
                OpFDPRun(V);
            'FDPXml':
                OpFDPXml(V);
            'FDGRun':
                OpFDGRun(V);
            'FDGXml':
                OpFDGXml(V);
            'FDDRun':
                OpFDDRun(V);
            'FDDXml':
                OpFDDXml(V);
            'FNDRun':
                OpFNDRun(V);
            'FNDXml':
                OpFNDXml(V);
            'FCORun':
                OpFCORun(V);
            'FCOXml':
                OpFCOXml(V);
            'FRPRun':
                OpFRPRun(V);
            'FRPXml':
                OpFRPXml(V);
            'FRXRun':
                OpFRXRun(V);
            'FRXXml':
                OpFRXXml(V);
            'FCBRun':
                OpFCBRun(V);
            'FCBXml':
                OpFCBXml(V);
            'FIQExecute':
                OpFIQExecute(V);
            'FRPRunStatic':
                OpFRPRunStatic(V);
            'FRPRunRequestPage':
                OpFRPRunRequestPage(V);
            'H3ExecEmptyRef':
                OpH3ExecEmptyRef(V);
            'H3ExecParams':
                OpH3ExecParams(V);
            'H3ExecParamsRef':
                OpH3ExecParamsRef(V);
            'H3ExecParamsFilterRef':
                OpH3ExecParamsFilterRef(V);
        end;
    end;

    local procedure OpFIARun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FIA N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FIA X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FIA E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FIA B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFIAXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIA N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIA N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIA X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIA X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIA E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIA E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIA B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIA B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFIMRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FIM N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FIM X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FIM E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FIM B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFIMXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIM N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIM N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIM X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIM X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIM E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIM E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIM B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIM B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFILRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FIL N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FIL X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FIL E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FIL B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFILXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIL N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIL N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIL X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIL X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIL E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIL E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIL B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIL B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFIQRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FIQ N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FIQ X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FIQ E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FIQ B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFIQXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIQ N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIQ N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIQ X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIQ X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIQ E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIQ E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FIQ B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FIQ B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFCURun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCU N", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'X':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCU X", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'E':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCU E", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'B':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCU B", false);
                    Res('rows=' + Format(TabCount()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFCUXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCU N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCU N') + ' rows=' + Format(TabCount()));
                end;
            'X':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCU X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCU X') + ' rows=' + Format(TabCount()));
                end;
            'E':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCU E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCU E') + ' rows=' + Format(TabCount()));
                end;
            'B':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCU B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCU B') + ' rows=' + Format(TabCount()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFDPRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FDP N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FDP X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FDP E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FDP B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFDPXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDP N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDP N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDP X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDP X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDP E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDP E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDP B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDP B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFDGRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FDG N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FDG X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FDG E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FDG B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFDGXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDG N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDG N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDG X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDG X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDG E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDG E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDG B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDG B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFDDRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FDD N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FDD X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FDD E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FDD B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFDDXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDD N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDD N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDD X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDD X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDD E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDD E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FDD B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FDD B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFNDRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FND N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FND X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FND E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FND B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFNDXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FND N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FND N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FND X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FND X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FND E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FND E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FND B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FND B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFCORun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FCO N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FCO X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FCO E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FCO B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFCOXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCO N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCO N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCO X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCO X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCO E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCO E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCO B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCO B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFRPRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FRP N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FRP X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FRP E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FRP B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFRPXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRP N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRP N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRP X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRP X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRP E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRP E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRP B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRP B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFRXRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FRX N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FRX X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FRX E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FRX B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFRXXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRX N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRX N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRX X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRX X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRX E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRX E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FRX B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FRX B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFCBRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCB N", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'X':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCB X", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'E':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCB E", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'B':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT FCB B", false);
                    Res('rows=' + Format(TabCount()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFCBXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCB N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCB N') + ' rows=' + Format(TabCount()));
                end;
            'X':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCB X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCB X') + ' rows=' + Format(TabCount()));
                end;
            'E':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCB E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCB E') + ' rows=' + Format(TabCount()));
                end;
            'B':
                begin
                    ClearTab();
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT FCB B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText('LT RIT FCB B') + ' rows=' + Format(TabCount()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFIQExecute(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Execute(Report::"LT RIT FIQ N", '');
                end;
            'X':
                begin
                    Report.Execute(Report::"LT RIT FIQ X", '');
                end;
            'E':
                begin
                    Report.Execute(Report::"LT RIT FIQ E", '');
                end;
            'B':
                begin
                    Report.Execute(Report::"LT RIT FIQ B", '');
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFRPRunStatic(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT FRP N");
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT FRP X");
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT FRP E");
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT FRP B");
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpFRPRunRequestPage(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT FRP N");
                    Res('has OPEN=' + Format(Txt.Contains('OPEN')) + ' has B0=' + Format(Txt.Contains('B0')) + ' has ReqA=' + Format(Txt.Contains('ReqA')));
                end;
            'X':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT FRP X");
                    Res('has OPEN=' + Format(Txt.Contains('OPEN')) + ' has B0=' + Format(Txt.Contains('B0')) + ' has ReqA=' + Format(Txt.Contains('ReqA')));
                end;
            'E':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT FRP E");
                    Res('has OPEN=' + Format(Txt.Contains('OPEN')) + ' has B0=' + Format(Txt.Contains('B0')) + ' has ReqA=' + Format(Txt.Contains('ReqA')));
                end;
            'B':
                begin
                    Txt := Report.RunRequestPage(Report::"LT RIT FRP B");
                    Res('has OPEN=' + Format(Txt.Contains('OPEN')) + ' has B0=' + Format(Txt.Contains('B0')) + ' has ReqA=' + Format(Txt.Contains('ReqA')));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpH3ExecEmptyRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main N", '', Ref);
                end;
            'X':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main X", '', Ref);
                end;
            'E':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main E", '', Ref);
                end;
            'B':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main B", '', Ref);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpH3ExecParams(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Report.Execute(Report::"LT RIT Main N", NoFilterXml('LT RIT Main N', 64108));
                end;
            'X':
                begin
                    Report.Execute(Report::"LT RIT Main X", NoFilterXml('LT RIT Main X', 64109));
                end;
            'E':
                begin
                    Report.Execute(Report::"LT RIT Main E", NoFilterXml('LT RIT Main E', 64110));
                end;
            'B':
                begin
                    Report.Execute(Report::"LT RIT Main B", NoFilterXml('LT RIT Main B', 64111));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpH3ExecParamsRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main N", NoFilterXml('LT RIT Main N', 64108), Ref);
                end;
            'X':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main X", NoFilterXml('LT RIT Main X', 64109), Ref);
                end;
            'E':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main E", NoFilterXml('LT RIT Main E', 64110), Ref);
                end;
            'B':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Report.Execute(Report::"LT RIT Main B", NoFilterXml('LT RIT Main B', 64111), Ref);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpH3ExecParamsFilterRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Txt: Text;
    begin
        case V of
            'N':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(3);
                    Report.Execute(Report::"LT RIT Main N", ParamsXml('LT RIT Main N', 64108), Ref);
                end;
            'X':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(3);
                    Report.Execute(Report::"LT RIT Main X", ParamsXml('LT RIT Main X', 64109), Ref);
                end;
            'E':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(3);
                    Report.Execute(Report::"LT RIT Main E", ParamsXml('LT RIT Main E', 64110), Ref);
                end;
            'B':
                begin
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(3);
                    Report.Execute(Report::"LT RIT Main B", ParamsXml('LT RIT Main B', 64111), Ref);
                end;
        end;
        Error('LT RIT no error');
    end;

    [RequestPageHandler]
    procedure RpCanN(var Req: TestRequestPage "LT RIT FRP N")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure RpPrvN(var Req: TestRequestPage "LT RIT FRP N")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.ReqB.SetValue('B1');
        Req.Preview().Invoke();
    end;

    [RequestPageHandler]
    procedure RpOkN(var Req: TestRequestPage "LT RIT FRP N")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RpCanX(var Req: TestRequestPage "LT RIT FRP X")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure RpPrvX(var Req: TestRequestPage "LT RIT FRP X")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.ReqB.SetValue('B1');
        Req.Preview().Invoke();
    end;

    [RequestPageHandler]
    procedure RpOkX(var Req: TestRequestPage "LT RIT FRP X")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RpCanE(var Req: TestRequestPage "LT RIT FRP E")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure RpPrvE(var Req: TestRequestPage "LT RIT FRP E")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.ReqB.SetValue('B1');
        Req.Preview().Invoke();
    end;

    [RequestPageHandler]
    procedure RpOkE(var Req: TestRequestPage "LT RIT FRP E")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RpCanB(var Req: TestRequestPage "LT RIT FRP B")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure RpPrvB(var Req: TestRequestPage "LT RIT FRP B")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.ReqB.SetValue('B1');
        Req.Preview().Invoke();
    end;

    [RequestPageHandler]
    procedure RpOkB(var Req: TestRequestPage "LT RIT FRP B")
    begin
        Log.Add('page ' + Req.ReqA.Value + ',' + Req.ReqB.Value);
        Req.OK().Invoke();
    end;

    [Test]
    procedure FIA_RunIdFalse_X_vs_N()
    begin
        Twin4('FIARun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIA_RunIdFalse_E_vs_N()
    begin
        Twin4('FIARun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIA_RunIdFalse_B_vs_N()
    begin
        Twin4('FIARun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIA_SaveAsXml_X_vs_N()
    begin
        Twin4('FIAXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIA_SaveAsXml_E_vs_N()
    begin
        Twin4('FIAXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIA_SaveAsXml_B_vs_N()
    begin
        Twin4('FIAXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIM_RunIdFalse_X_vs_N()
    begin
        Twin4('FIMRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIM_RunIdFalse_E_vs_N()
    begin
        Twin4('FIMRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIM_RunIdFalse_B_vs_N()
    begin
        Twin4('FIMRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIM_SaveAsXml_X_vs_N()
    begin
        Twin4('FIMXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIM_SaveAsXml_E_vs_N()
    begin
        Twin4('FIMXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIM_SaveAsXml_B_vs_N()
    begin
        Twin4('FIMXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIL_RunIdFalse_X_vs_N()
    begin
        Twin4('FILRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIL_RunIdFalse_E_vs_N()
    begin
        Twin4('FILRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIL_RunIdFalse_B_vs_N()
    begin
        Twin4('FILRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIL_SaveAsXml_X_vs_N()
    begin
        Twin4('FILXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIL_SaveAsXml_E_vs_N()
    begin
        Twin4('FILXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIL_SaveAsXml_B_vs_N()
    begin
        Twin4('FILXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_RunIdFalse_X_vs_N()
    begin
        Twin4('FIQRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | ');
        Observer.Expect('declaring X', 'ok | log=init; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_RunIdFalse_E_vs_N()
    begin
        Twin4('FIQRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init; | ');
        Observer.Expect('declaring E', 'ok | log=init; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_RunIdFalse_B_vs_N()
    begin
        Twin4('FIQRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init; | ');
        Observer.Expect('declaring B', 'ok | log=init; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_SaveAsXml_X_vs_N()
    begin
        Twin4('FIQXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | ret=No xml=');
        Observer.Expect('declaring X', 'ok | log=init; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_SaveAsXml_E_vs_N()
    begin
        Twin4('FIQXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init; | ret=No xml=');
        Observer.Expect('declaring E', 'ok | log=init; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_SaveAsXml_B_vs_N()
    begin
        Twin4('FIQXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init; | ret=No xml=');
        Observer.Expect('declaring B', 'ok | log=init; | ret=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCU_RunIdFalse_X_vs_N()
    begin
        Twin4('FCURun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | rows=2');
        Observer.Expect('declaring X', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCU_RunIdFalse_E_vs_N()
    begin
        Twin4('FCURun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | rows=2');
        Observer.Expect('declaring E', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCU_RunIdFalse_B_vs_N()
    begin
        Twin4('FCURun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | rows=2');
        Observer.Expect('declaring B', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCU_SaveAsXml_X_vs_N()
    begin
        Twin4('FCUXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 )  rows=2');
        Observer.Expect('declaring X', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 )  rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCU_SaveAsXml_E_vs_N()
    begin
        Twin4('FCUXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 )  rows=2');
        Observer.Expect('declaring E', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 )  rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCU_SaveAsXml_B_vs_N()
    begin
        Twin4('FCUXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 )  rows=2');
        Observer.Expect('declaring B', 'ok | log=helper 1;pre;rec 1;rec 2;rec 3;helper 2;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 )  rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDP_RunIdFalse_X_vs_N()
    begin
        Twin4('FDPRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;predi;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;predi;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDP_RunIdFalse_E_vs_N()
    begin
        Twin4('FDPRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;predi;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;predi;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDP_RunIdFalse_B_vs_N()
    begin
        Twin4('FDPRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;predi;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;predi;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDP_SaveAsXml_X_vs_N()
    begin
        Twin4('FDPXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;predi;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;predi;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDP_SaveAsXml_E_vs_N()
    begin
        Twin4('FDPXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;predi;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;predi;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDP_SaveAsXml_B_vs_N()
    begin
        Twin4('FDPXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;predi;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;predi;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDG_RunIdFalse_X_vs_N()
    begin
        Twin4('FDGRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDG_RunIdFalse_E_vs_N()
    begin
        Twin4('FDGRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDG_RunIdFalse_B_vs_N()
    begin
        Twin4('FDGRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDG_SaveAsXml_X_vs_N()
    begin
        Twin4('FDGXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ret=Yes xml=( D:Row C:Num=1 C:TotalCol=1 D:Row C:Num=3 C:TotalCol=4 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ret=Yes xml=( D:Row C:Num=1 C:TotalCol=1 D:Row C:Num=3 C:TotalCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDG_SaveAsXml_E_vs_N()
    begin
        Twin4('FDGXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ret=Yes xml=( D:Row C:Num=1 C:TotalCol=1 D:Row C:Num=3 C:TotalCol=4 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ret=Yes xml=( D:Row C:Num=1 C:TotalCol=1 D:Row C:Num=3 C:TotalCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDG_SaveAsXml_B_vs_N()
    begin
        Twin4('FDGXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ret=Yes xml=( D:Row C:Num=1 C:TotalCol=1 D:Row C:Num=3 C:TotalCol=4 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1 total 1;rec 3 total 4;post; | ret=Yes xml=( D:Row C:Num=1 C:TotalCol=1 D:Row C:Num=3 C:TotalCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDD_RunIdFalse_X_vs_N()
    begin
        Twin4('FDDRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDD_RunIdFalse_E_vs_N()
    begin
        Twin4('FDDRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDD_RunIdFalse_B_vs_N()
    begin
        Twin4('FDDRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDD_SaveAsXml_X_vs_N()
    begin
        Twin4('FDDXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDD_SaveAsXml_E_vs_N()
    begin
        Twin4('FDDXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FDD_SaveAsXml_B_vs_N()
    begin
        Twin4('FDDXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;postdi;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FND_RunIdFalse_X_vs_N()
    begin
        Twin4('FNDRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FND_RunIdFalse_E_vs_N()
    begin
        Twin4('FNDRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FND_RunIdFalse_B_vs_N()
    begin
        Twin4('FNDRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FND_SaveAsXml_X_vs_N()
    begin
        Twin4('FNDXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ret=Yes xml=( D:Row C:Num=1 ( D:Inner C:InNum=1 ) D:Row C:Num=2 ( D:Inner C:InNum=2 ) ) ');
        Observer.Expect('declaring X', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ret=Yes xml=( D:Row C:Num=1 ( D:Inner C:InNum=1 ) D:Row C:Num=2 ( D:Inner C:InNum=2 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FND_SaveAsXml_E_vs_N()
    begin
        Twin4('FNDXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ret=Yes xml=( D:Row C:Num=1 ( D:Inner C:InNum=1 ) D:Row C:Num=2 ( D:Inner C:InNum=2 ) ) ');
        Observer.Expect('declaring E', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ret=Yes xml=( D:Row C:Num=1 ( D:Inner C:InNum=1 ) D:Row C:Num=2 ( D:Inner C:InNum=2 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FND_SaveAsXml_B_vs_N()
    begin
        Twin4('FNDXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ret=Yes xml=( D:Row C:Num=1 ( D:Inner C:InNum=1 ) D:Row C:Num=2 ( D:Inner C:InNum=2 ) ) ');
        Observer.Expect('declaring B', 'ok | log=pre;out 1;in 1;out 2;in 2;post; | ret=Yes xml=( D:Row C:Num=1 ( D:Inner C:InNum=1 ) D:Row C:Num=2 ( D:Inner C:InNum=2 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCO_RunIdFalse_X_vs_N()
    begin
        Twin4('FCORun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCO_RunIdFalse_E_vs_N()
    begin
        Twin4('FCORun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCO_RunIdFalse_B_vs_N()
    begin
        Twin4('FCORun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCO_SaveAsXml_X_vs_N()
    begin
        Twin4('FCOXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ret=Yes xml=( D:Row C:Num=1 C:CompCol=10 C:DblCol=2 C:LitCol=LIT D:Row C:Num=2 C:CompCol=20 C:DblCol=4 C:LitCol=LIT D:Row C:Num=3 C:CompCol=30 C:DblCol=6 C:LitCol=LIT ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ret=Yes xml=( D:Row C:Num=1 C:CompCol=10 C:DblCol=2 C:LitCol=LIT D:Row C:Num=2 C:CompCol=20 C:DblCol=4 C:LitCol=LIT D:Row C:Num=3 C:CompCol=30 C:DblCol=6 C:LitCol=LIT ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCO_SaveAsXml_E_vs_N()
    begin
        Twin4('FCOXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ret=Yes xml=( D:Row C:Num=1 C:CompCol=10 C:DblCol=2 C:LitCol=LIT D:Row C:Num=2 C:CompCol=20 C:DblCol=4 C:LitCol=LIT D:Row C:Num=3 C:CompCol=30 C:DblCol=6 C:LitCol=LIT ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ret=Yes xml=( D:Row C:Num=1 C:CompCol=10 C:DblCol=2 C:LitCol=LIT D:Row C:Num=2 C:CompCol=20 C:DblCol=4 C:LitCol=LIT D:Row C:Num=3 C:CompCol=30 C:DblCol=6 C:LitCol=LIT ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCO_SaveAsXml_B_vs_N()
    begin
        Twin4('FCOXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ret=Yes xml=( D:Row C:Num=1 C:CompCol=10 C:DblCol=2 C:LitCol=LIT D:Row C:Num=2 C:CompCol=20 C:DblCol=4 C:LitCol=LIT D:Row C:Num=3 C:CompCol=30 C:DblCol=6 C:LitCol=LIT ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1 10 2;rec 2 20 4;rec 3 30 6;post; | ret=Yes xml=( D:Row C:Num=1 C:CompCol=10 C:DblCol=2 C:LitCol=LIT D:Row C:Num=2 C:CompCol=20 C:DblCol=4 C:LitCol=LIT D:Row C:Num=3 C:CompCol=30 C:DblCol=6 C:LitCol=LIT ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRP_RunIdFalse_X_vs_N()
    begin
        Twin4('FRPRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRP_RunIdFalse_E_vs_N()
    begin
        Twin4('FRPRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRP_RunIdFalse_B_vs_N()
    begin
        Twin4('FRPRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRP_SaveAsXml_X_vs_N()
    begin
        Twin4('FRPXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRP_SaveAsXml_E_vs_N()
    begin
        Twin4('FRPXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRP_SaveAsXml_B_vs_N()
    begin
        Twin4('FRPXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre ,;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRX_RunIdFalse_X_vs_N()
    begin
        Twin4('FRXRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRX_RunIdFalse_E_vs_N()
    begin
        Twin4('FRXRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRX_RunIdFalse_B_vs_N()
    begin
        Twin4('FRXRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRX_SaveAsXml_X_vs_N()
    begin
        Twin4('FRXXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 C:ExtCol=EXT D:Row C:Num=2 C:ExtCol=EXT D:Row C:Num=3 C:ExtCol=EXT ) ');
        Observer.Expect('declaring X', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 C:ExtCol=EXT D:Row C:Num=2 C:ExtCol=EXT D:Row C:Num=3 C:ExtCol=EXT ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRX_SaveAsXml_E_vs_N()
    begin
        Twin4('FRXXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 C:ExtCol=EXT D:Row C:Num=2 C:ExtCol=EXT D:Row C:Num=3 C:ExtCol=EXT ) ');
        Observer.Expect('declaring E', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 C:ExtCol=EXT D:Row C:Num=2 C:ExtCol=EXT D:Row C:Num=3 C:ExtCol=EXT ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FRX_SaveAsXml_B_vs_N()
    begin
        Twin4('FRXXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 C:ExtCol=EXT D:Row C:Num=2 C:ExtCol=EXT D:Row C:Num=3 C:ExtCol=EXT ) ');
        Observer.Expect('declaring B', 'ok | log=pre;ext pre;rec 1;rec 2;rec 3;post; | ret=Yes xml=( D:Row C:Num=1 C:ExtCol=EXT D:Row C:Num=2 C:ExtCol=EXT D:Row C:Num=3 C:ExtCol=EXT ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCB_RunIdFalse_X_vs_N()
    begin
        Twin4('FCBRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | rows=2');
        Observer.Expect('declaring X', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCB_RunIdFalse_E_vs_N()
    begin
        Twin4('FCBRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | rows=2');
        Observer.Expect('declaring E', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCB_RunIdFalse_B_vs_N()
    begin
        Twin4('FCBRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | rows=2');
        Observer.Expect('declaring B', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCB_SaveAsXml_X_vs_N()
    begin
        Twin4('FCBXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | ret=Yes xml=( D:Row C:Num=2 C:TotalCol=2 ( D:Inner C:InNum=2 ) D:Row C:Num=4 C:TotalCol=6 ( D:Inner C:InNum=4 ) )  rows=2');
        Observer.Expect('declaring X', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | ret=Yes xml=( D:Row C:Num=2 C:TotalCol=2 ( D:Inner C:InNum=2 ) D:Row C:Num=4 C:TotalCol=6 ( D:Inner C:InNum=4 ) )  rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCB_SaveAsXml_E_vs_N()
    begin
        Twin4('FCBXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | ret=Yes xml=( D:Row C:Num=2 C:TotalCol=2 ( D:Inner C:InNum=2 ) D:Row C:Num=4 C:TotalCol=6 ( D:Inner C:InNum=4 ) )  rows=2');
        Observer.Expect('declaring E', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | ret=Yes xml=( D:Row C:Num=2 C:TotalCol=2 ( D:Inner C:InNum=2 ) D:Row C:Num=4 C:TotalCol=6 ( D:Inner C:InNum=4 ) )  rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FCB_SaveAsXml_B_vs_N()
    begin
        Twin4('FCBXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | ret=Yes xml=( D:Row C:Num=2 C:TotalCol=2 ( D:Inner C:InNum=2 ) D:Row C:Num=4 C:TotalCol=6 ( D:Inner C:InNum=4 ) )  rows=2');
        Observer.Expect('declaring B', 'ok | log=init;helper 1;pre;predi;rec 2 total 2;in 2;rec 4 total 6;in 4;postdi;helper 2;post; | ret=Yes xml=( D:Row C:Num=2 C:TotalCol=2 ( D:Inner C:InNum=2 ) D:Row C:Num=4 C:TotalCol=6 ( D:Inner C:InNum=4 ) )  rows=2');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_Execute_Static_X_vs_N()
    begin
        Twin4('FIQExecute', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init; | ');
        Observer.Expect('declaring X', 'ok | log=init; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_Execute_Static_E_vs_N()
    begin
        Twin4('FIQExecute', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init; | ');
        Observer.Expect('declaring E', 'ok | log=init; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FIQ_Execute_Static_B_vs_N()
    begin
        Twin4('FIQExecute', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init; | ');
        Observer.Expect('declaring B', 'ok | log=init; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpCanN,RpCanX')]
    procedure FRP_Run_Static_PageCancel_X_vs_N()
    begin
        Twin4('FRPRunStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0; | ');
        Observer.Expect('declaring X', 'ok | log=page OPEN,B0; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpCanN,RpCanE')]
    procedure FRP_Run_Static_PageCancel_E_vs_N()
    begin
        Twin4('FRPRunStatic', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0; | ');
        Observer.Expect('declaring E', 'ok | log=page OPEN,B0; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpCanN,RpCanB')]
    procedure FRP_Run_Static_PageCancel_B_vs_N()
    begin
        Twin4('FRPRunStatic', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0; | ');
        Observer.Expect('declaring B', 'ok | log=page OPEN,B0; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpPrvN,RpPrvX')]
    procedure FRP_Run_Static_PagePreview_X_vs_N()
    begin
        Twin4('FRPRunStatic', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0;pre OPEN,B1;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=page OPEN,B0;pre OPEN,B1;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpPrvN,RpPrvE')]
    procedure FRP_Run_Static_PagePreview_E_vs_N()
    begin
        Twin4('FRPRunStatic', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0;pre OPEN,B1;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=page OPEN,B0;pre OPEN,B1;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpPrvN,RpPrvB')]
    procedure FRP_Run_Static_PagePreview_B_vs_N()
    begin
        Twin4('FRPRunStatic', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0;pre OPEN,B1;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=page OPEN,B0;pre OPEN,B1;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpOkN,RpOkX')]
    procedure FRP_RunRequestPage_Static_X_vs_N()
    begin
        Twin4('FRPRunRequestPage', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0; | has OPEN=Yes has B0=Yes has ReqA=Yes');
        Observer.Expect('declaring X', 'ok | log=page OPEN,B0; | has OPEN=Yes has B0=Yes has ReqA=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpOkN,RpOkE')]
    procedure FRP_RunRequestPage_Static_E_vs_N()
    begin
        Twin4('FRPRunRequestPage', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0; | has OPEN=Yes has B0=Yes has ReqA=Yes');
        Observer.Expect('declaring E', 'ok | log=page OPEN,B0; | has OPEN=Yes has B0=Yes has ReqA=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpOkN,RpOkB')]
    procedure FRP_RunRequestPage_Static_B_vs_N()
    begin
        Twin4('FRPRunRequestPage', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=page OPEN,B0; | has OPEN=Yes has B0=Yes has ReqA=Yes');
        Observer.Expect('declaring B', 'ok | log=page OPEN,B0; | has OPEN=Yes has B0=Yes has ReqA=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecEmptyRef_X_vs_N()
    begin
        Twin4('H3ExecEmptyRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecEmptyRef_E_vs_N()
    begin
        Twin4('H3ExecEmptyRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecEmptyRef_B_vs_N()
    begin
        Twin4('H3ExecEmptyRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre ;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParams_X_vs_N()
    begin
        Twin4('H3ExecParams', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParams_E_vs_N()
    begin
        Twin4('H3ExecParams', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParams_B_vs_N()
    begin
        Twin4('H3ExecParams', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre PARAM;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParamsRef_X_vs_N()
    begin
        Twin4('H3ExecParamsRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParamsRef_E_vs_N()
    begin
        Twin4('H3ExecParamsRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParamsRef_B_vs_N()
    begin
        Twin4('H3ExecParamsRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre PARAM;rec 2;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParamsFilterRef_X_vs_N()
    begin
        Twin4('H3ExecParamsFilterRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre PARAM;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParamsFilterRef_E_vs_N()
    begin
        Twin4('H3ExecParamsFilterRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre PARAM;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H3_ExecParamsFilterRef_B_vs_N()
    begin
        Twin4('H3ExecParamsFilterRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre PARAM;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre PARAM;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    local procedure Lower5(Cond: Text)
    begin
        Mock.ClearAssignments();
        case Cond of
            'E':
                Mock.SetExactPermissionSet('LT RIT F Exec');
            'N':
                Mock.SetExactPermissionSet('LT RIT F NoExec');
        end;
    end;

    local procedure Inner5ROF(V: Text)
    var
        RepN: Report "LT RIT FROF N";
        RepX: Report "LT RIT FROF X";
        RepE: Report "LT RIT FROF E";
        RepB: Report "LT RIT FROF B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('F');
                    Res('id set=' + Format(RepN.ObjectId(false) <> ''));
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('F');
                    Res('id set=' + Format(RepX.ObjectId(false) <> ''));
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('F');
                    Res('id set=' + Format(RepE.ObjectId(false) <> ''));
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('F');
                    Res('id set=' + Format(RepB.ObjectId(false) <> ''));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Inner5ROE(V: Text)
    var
        RepN: Report "LT RIT FROE N";
        RepX: Report "LT RIT FROE X";
        RepE: Report "LT RIT FROE E";
        RepB: Report "LT RIT FROE B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('E');
                    Res('id set=' + Format(RepN.ObjectId(false) <> ''));
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('E');
                    Res('id set=' + Format(RepX.ObjectId(false) <> ''));
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('E');
                    Res('id set=' + Format(RepE.ObjectId(false) <> ''));
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('E');
                    Res('id set=' + Format(RepB.ObjectId(false) <> ''));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Inner5RON(V: Text)
    var
        RepN: Report "LT RIT FRON N";
        RepX: Report "LT RIT FRON X";
        RepE: Report "LT RIT FRON E";
        RepB: Report "LT RIT FRON B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('N');
                    Res('id set=' + Format(RepN.ObjectId(false) <> ''));
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('N');
                    Res('id set=' + Format(RepX.ObjectId(false) <> ''));
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('N');
                    Res('id set=' + Format(RepE.ObjectId(false) <> ''));
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('N');
                    Res('id set=' + Format(RepB.ObjectId(false) <> ''));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Inner5RRF(V: Text)
    var
        RepN: Report "LT RIT FRRF N";
        RepX: Report "LT RIT FRRF X";
        RepE: Report "LT RIT FRRF E";
        RepB: Report "LT RIT FRRF B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('F');
                    RepN.UseRequestPage(false);
                    RepN.Run();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('F');
                    RepX.UseRequestPage(false);
                    RepX.Run();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('F');
                    RepE.UseRequestPage(false);
                    RepE.Run();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('F');
                    RepB.UseRequestPage(false);
                    RepB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Inner5RRE(V: Text)
    var
        RepN: Report "LT RIT FRRE N";
        RepX: Report "LT RIT FRRE X";
        RepE: Report "LT RIT FRRE E";
        RepB: Report "LT RIT FRRE B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('E');
                    RepN.UseRequestPage(false);
                    RepN.Run();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('E');
                    RepX.UseRequestPage(false);
                    RepX.Run();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('E');
                    RepE.UseRequestPage(false);
                    RepE.Run();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('E');
                    RepB.UseRequestPage(false);
                    RepB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Inner5RRN(V: Text)
    var
        RepN: Report "LT RIT FRRN N";
        RepX: Report "LT RIT FRRN X";
        RepE: Report "LT RIT FRRN E";
        RepB: Report "LT RIT FRRN B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('N');
                    RepN.UseRequestPage(false);
                    RepN.Run();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('N');
                    RepX.UseRequestPage(false);
                    RepX.Run();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('N');
                    RepE.UseRequestPage(false);
                    RepE.Run();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('N');
                    RepB.UseRequestPage(false);
                    RepB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Fresh5FOFN()
    var
        Rep: Report "LT RIT FFOF N";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FOFX()
    var
        Rep: Report "LT RIT FFOF X";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FOFE()
    var
        Rep: Report "LT RIT FFOF E";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FOFB()
    var
        Rep: Report "LT RIT FFOF B";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Inner5FOF(V: Text)
    var
        RepN: Report "LT RIT FFOF N";
        RepX: Report "LT RIT FFOF X";
        RepE: Report "LT RIT FFOF E";
        RepB: Report "LT RIT FFOF B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FOFN();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FOFX();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FOFE();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FOFB();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Fresh5FOEN()
    var
        Rep: Report "LT RIT FFOE N";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FOEX()
    var
        Rep: Report "LT RIT FFOE X";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FOEE()
    var
        Rep: Report "LT RIT FFOE E";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FOEB()
    var
        Rep: Report "LT RIT FFOE B";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Inner5FOE(V: Text)
    var
        RepN: Report "LT RIT FFOE N";
        RepX: Report "LT RIT FFOE X";
        RepE: Report "LT RIT FFOE E";
        RepB: Report "LT RIT FFOE B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FOEN();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FOEX();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FOEE();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FOEB();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Fresh5FONN()
    var
        Rep: Report "LT RIT FFON N";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FONX()
    var
        Rep: Report "LT RIT FFON X";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FONE()
    var
        Rep: Report "LT RIT FFON E";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Fresh5FONB()
    var
        Rep: Report "LT RIT FFON B";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Inner5FON(V: Text)
    var
        RepN: Report "LT RIT FFON N";
        RepX: Report "LT RIT FFON X";
        RepE: Report "LT RIT FFON E";
        RepB: Report "LT RIT FFON B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FONN();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FONX();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FONE();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FONB();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Fresh5FRFN()
    var
        Rep: Report "LT RIT FFRF N";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FRFX()
    var
        Rep: Report "LT RIT FFRF X";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FRFE()
    var
        Rep: Report "LT RIT FFRF E";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FRFB()
    var
        Rep: Report "LT RIT FFRF B";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Inner5FRF(V: Text)
    var
        RepN: Report "LT RIT FFRF N";
        RepX: Report "LT RIT FFRF X";
        RepE: Report "LT RIT FFRF E";
        RepB: Report "LT RIT FFRF B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FRFN();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FRFX();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FRFE();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('F');
                    Fresh5FRFB();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Fresh5FREN()
    var
        Rep: Report "LT RIT FFRE N";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FREX()
    var
        Rep: Report "LT RIT FFRE X";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FREE()
    var
        Rep: Report "LT RIT FFRE E";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FREB()
    var
        Rep: Report "LT RIT FFRE B";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Inner5FRE(V: Text)
    var
        RepN: Report "LT RIT FFRE N";
        RepX: Report "LT RIT FFRE X";
        RepE: Report "LT RIT FFRE E";
        RepB: Report "LT RIT FFRE B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FREN();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FREX();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FREE();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('E');
                    Fresh5FREB();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Fresh5FRNN()
    var
        Rep: Report "LT RIT FFRN N";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FRNX()
    var
        Rep: Report "LT RIT FFRN X";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FRNE()
    var
        Rep: Report "LT RIT FFRN E";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Fresh5FRNB()
    var
        Rep: Report "LT RIT FFRN B";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Inner5FRN(V: Text)
    var
        RepN: Report "LT RIT FFRN N";
        RepX: Report "LT RIT FFRN X";
        RepE: Report "LT RIT FFRN E";
        RepB: Report "LT RIT FFRN B";
    begin
        case V of
            'N':
                begin
                    RepN.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FRNN();
                end;
            'X':
                begin
                    RepX.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FRNX();
                end;
            'E':
                begin
                    RepE.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FRNE();
                end;
            'B':
                begin
                    RepB.UseRequestPage(false);
                    Lower5('N');
                    Fresh5FRNB();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure Outcome5(Combo: Text; V: Text) Result: Text
    var
        WasStarted: Boolean;
        Verdict: Text;
    begin
        Report.Run(Report::"LT RIT Warm");
        Log.Take();
        OpResult := '';
        ClearLastError();
        if Combo[3] <> 'F' then
            WasStarted := StartMock();
        case Combo of
            'ROF':
                begin
                    asserterror Inner5ROF(V);
                end;
            'ROE':
                begin
                    asserterror Inner5ROE(V);
                end;
            'RON':
                begin
                    asserterror Inner5RON(V);
                end;
            'RRF':
                begin
                    asserterror Inner5RRF(V);
                end;
            'RRE':
                begin
                    asserterror Inner5RRE(V);
                end;
            'RRN':
                begin
                    asserterror Inner5RRN(V);
                end;
            'FOF':
                begin
                    asserterror Inner5FOF(V);
                end;
            'FOE':
                begin
                    asserterror Inner5FOE(V);
                end;
            'FON':
                begin
                    asserterror Inner5FON(V);
                end;
            'FRF':
                begin
                    asserterror Inner5FRF(V);
                end;
            'FRE':
                begin
                    asserterror Inner5FRE(V);
                end;
            'FRN':
                begin
                    asserterror Inner5FRN(V);
                end;
        end;
        if Combo[3] <> 'F' then
            RestoreMock(WasStarted);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    local procedure Twin5(Combo: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome5(Combo, 'N');
        OutcomeB := Outcome5(Combo, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    [Test]
    procedure H5_Retained_ObjectId_Free_X_vs_N()
    begin
        Twin5('ROF', 'X');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_Free_E_vs_N()
    begin
        Twin5('ROF', 'E');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring E', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_Free_B_vs_N()
    begin
        Twin5('ROF', 'B');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring B', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_Exec_X_vs_N()
    begin
        Twin5('ROE', 'X');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_Exec_E_vs_N()
    begin
        Twin5('ROE', 'E');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring E', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_Exec_B_vs_N()
    begin
        Twin5('ROE', 'B');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring B', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_NoExec_X_vs_N()
    begin
        Twin5('RON', 'X');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_NoExec_E_vs_N()
    begin
        Twin5('RON', 'E');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring E', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_ObjectId_NoExec_B_vs_N()
    begin
        Twin5('RON', 'B');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring B', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_Free_X_vs_N()
    begin
        Twin5('RRF', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_Free_E_vs_N()
    begin
        Twin5('RRF', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_Free_B_vs_N()
    begin
        Twin5('RRF', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_Exec_X_vs_N()
    begin
        Twin5('RRE', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_Exec_E_vs_N()
    begin
        Twin5('RRE', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_Exec_B_vs_N()
    begin
        Twin5('RRE', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_NoExec_X_vs_N()
    begin
        Twin5('RRN', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_NoExec_E_vs_N()
    begin
        Twin5('RRN', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Retained_Run_NoExec_B_vs_N()
    begin
        Twin5('RRN', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_Free_X_vs_N()
    begin
        Twin5('FOF', 'X');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring X', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_Free_E_vs_N()
    begin
        Twin5('FOF', 'E');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring E', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_Free_B_vs_N()
    begin
        Twin5('FOF', 'B');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring B', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_Exec_X_vs_N()
    begin
        Twin5('FOE', 'X');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring X', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_Exec_E_vs_N()
    begin
        Twin5('FOE', 'E');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring E', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_Exec_B_vs_N()
    begin
        Twin5('FOE', 'B');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring B', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_NoExec_X_vs_N()
    begin
        Twin5('FON', 'X');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring X', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_NoExec_E_vs_N()
    begin
        Twin5('FON', 'E');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring E', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_ObjectId_NoExec_B_vs_N()
    begin
        Twin5('FON', 'B');
        Observer.Expect('twin N', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('declaring B', 'ok | log=init;init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_Free_X_vs_N()
    begin
        Twin5('FRF', 'X');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_Free_E_vs_N()
    begin
        Twin5('FRF', 'E');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_Free_B_vs_N()
    begin
        Twin5('FRF', 'B');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_Exec_X_vs_N()
    begin
        Twin5('FRE', 'X');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_Exec_E_vs_N()
    begin
        Twin5('FRE', 'E');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_Exec_B_vs_N()
    begin
        Twin5('FRE', 'B');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_NoExec_X_vs_N()
    begin
        Twin5('FRN', 'X');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_NoExec_E_vs_N()
    begin
        Twin5('FRN', 'E');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5_Fresh_Run_NoExec_B_vs_N()
    begin
        Twin5('FRN', 'B');
        Observer.Expect('twin N', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    // ---- Round 5b: first load. In these cells nothing touches the report before the permission set is assigned (the unused reports LT RIT FU<cell> N/X/E/B; only the
    // warm-up report runs first), then ObjectId or Run on a variable declared after the assignment, or a static Report.Run(Id, false) (the control), under the set with
    // Execute on the report (E) and under the set with Execute on the log codeunit only (N). The cells "H5_*" above use a second variable of a report that an earlier
    // variable has already loaded.
    // Facts (BC 29.0; BC 27.5 and 28.5 in the CI run): under the set without Execute on the report, the first load is denied (DB:ExecuteObjDenied) for the report
    // without Inherent properties and for InherentEntitlements = X only; it runs for InherentPermissions = X and for both properties. This holds for ObjectId on a
    // variable, Run on a variable and a static Report.Run(Id, false). Under the set with Execute on the report all four reports run alike.

    local procedure Lower6(Cond: Text)
    begin
        Mock.ClearAssignments();
        if Cond = 'E' then
            Mock.SetExactPermissionSet('LT RIT F Exec First')
        else
            Mock.SetExactPermissionSet('LT RIT F NoExec');
    end;

    local procedure Do6OEN()
    var
        Rep: Report "LT RIT FUOE N";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Do6OEX()
    var
        Rep: Report "LT RIT FUOE X";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Do6OEE()
    var
        Rep: Report "LT RIT FUOE E";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Do6OEB()
    var
        Rep: Report "LT RIT FUOE B";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Inner6OE(V: Text)
    begin
        Lower6('E');
        case V of
            'N':
                Do6OEN();
            'X':
                Do6OEX();
            'E':
                Do6OEE();
            'B':
                Do6OEB();
        end;
        Error('LT RIT no error');
    end;

    local procedure Do6ONN()
    var
        Rep: Report "LT RIT FUON N";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Do6ONX()
    var
        Rep: Report "LT RIT FUON X";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Do6ONE()
    var
        Rep: Report "LT RIT FUON E";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Do6ONB()
    var
        Rep: Report "LT RIT FUON B";
    begin
        Res('id set=' + Format(Rep.ObjectId(false) <> ''));
    end;

    local procedure Inner6ON(V: Text)
    begin
        Lower6('N');
        case V of
            'N':
                Do6ONN();
            'X':
                Do6ONX();
            'E':
                Do6ONE();
            'B':
                Do6ONB();
        end;
        Error('LT RIT no error');
    end;

    local procedure Do6REN()
    var
        Rep: Report "LT RIT FURE N";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Do6REX()
    var
        Rep: Report "LT RIT FURE X";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Do6REE()
    var
        Rep: Report "LT RIT FURE E";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Do6REB()
    var
        Rep: Report "LT RIT FURE B";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Inner6RE(V: Text)
    begin
        Lower6('E');
        case V of
            'N':
                Do6REN();
            'X':
                Do6REX();
            'E':
                Do6REE();
            'B':
                Do6REB();
        end;
        Error('LT RIT no error');
    end;

    local procedure Do6RNN()
    var
        Rep: Report "LT RIT FURN N";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Do6RNX()
    var
        Rep: Report "LT RIT FURN X";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Do6RNE()
    var
        Rep: Report "LT RIT FURN E";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Do6RNB()
    var
        Rep: Report "LT RIT FURN B";
    begin
        Rep.UseRequestPage(false);
        Rep.Run();
    end;

    local procedure Inner6RN(V: Text)
    begin
        Lower6('N');
        case V of
            'N':
                Do6RNN();
            'X':
                Do6RNX();
            'E':
                Do6RNE();
            'B':
                Do6RNB();
        end;
        Error('LT RIT no error');
    end;

    local procedure Do6SEN()
    begin
        Report.Run(Report::"LT RIT FUSE N", false);
    end;

    local procedure Do6SEX()
    begin
        Report.Run(Report::"LT RIT FUSE X", false);
    end;

    local procedure Do6SEE()
    begin
        Report.Run(Report::"LT RIT FUSE E", false);
    end;

    local procedure Do6SEB()
    begin
        Report.Run(Report::"LT RIT FUSE B", false);
    end;

    local procedure Inner6SE(V: Text)
    begin
        Lower6('E');
        case V of
            'N':
                Do6SEN();
            'X':
                Do6SEX();
            'E':
                Do6SEE();
            'B':
                Do6SEB();
        end;
        Error('LT RIT no error');
    end;

    local procedure Do6SNN()
    begin
        Report.Run(Report::"LT RIT FUSN N", false);
    end;

    local procedure Do6SNX()
    begin
        Report.Run(Report::"LT RIT FUSN X", false);
    end;

    local procedure Do6SNE()
    begin
        Report.Run(Report::"LT RIT FUSN E", false);
    end;

    local procedure Do6SNB()
    begin
        Report.Run(Report::"LT RIT FUSN B", false);
    end;

    local procedure Inner6SN(V: Text)
    begin
        Lower6('N');
        case V of
            'N':
                Do6SNN();
            'X':
                Do6SNX();
            'E':
                Do6SNE();
            'B':
                Do6SNB();
        end;
        Error('LT RIT no error');
    end;

    local procedure Outcome6(Cell: Text; V: Text) Result: Text
    var
        WasStarted: Boolean;
        Verdict: Text;
    begin
        Report.Run(Report::"LT RIT Warm");
        Log.Take();
        OpResult := '';
        ClearLastError();
        WasStarted := StartMock();
        case Cell of
            'OE':
                asserterror Inner6OE(V);
            'ON':
                asserterror Inner6ON(V);
            'RE':
                asserterror Inner6RE(V);
            'RN':
                asserterror Inner6RN(V);
            'SE':
                asserterror Inner6SE(V);
            'SN':
                asserterror Inner6SN(V);
        end;
        RestoreMock(WasStarted);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    local procedure Twin6(Cell: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome6(Cell, 'N');
        OutcomeB := Outcome6(Cell, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    [Test]
    procedure H5b_FirstLoad_ObjectId_Var_Exec_X_vs_N()
    begin
        Twin6('OE', 'X');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring X', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_ObjectId_Var_Exec_E_vs_N()
    begin
        Twin6('OE', 'E');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring E', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_ObjectId_Var_Exec_B_vs_N()
    begin
        Twin6('OE', 'B');
        Observer.Expect('twin N', 'ok | log=init; | id set=Yes');
        Observer.Expect('declaring B', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_ObjectId_Var_NoExec_X_vs_N()
    begin
        Twin6('ON', 'X');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring X', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_ObjectId_Var_NoExec_E_vs_N()
    begin
        Twin6('ON', 'E');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring E', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_ObjectId_Var_NoExec_B_vs_N()
    begin
        Twin6('ON', 'B');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring B', 'ok | log=init; | id set=Yes');
        Observer.Expect('equal', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Var_Exec_X_vs_N()
    begin
        Twin6('RE', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Var_Exec_E_vs_N()
    begin
        Twin6('RE', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Var_Exec_B_vs_N()
    begin
        Twin6('RE', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Var_NoExec_X_vs_N()
    begin
        Twin6('RN', 'X');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Var_NoExec_E_vs_N()
    begin
        Twin6('RN', 'E');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring E', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Var_NoExec_B_vs_N()
    begin
        Twin6('RN', 'B');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Static_IdFalse_Exec_X_vs_N()
    begin
        Twin6('SE', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Static_IdFalse_Exec_E_vs_N()
    begin
        Twin6('SE', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Static_IdFalse_Exec_B_vs_N()
    begin
        Twin6('SE', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Static_IdFalse_NoExec_X_vs_N()
    begin
        Twin6('SN', 'X');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Static_IdFalse_NoExec_E_vs_N()
    begin
        Twin6('SN', 'E');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring E', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_FirstLoad_Run_Static_IdFalse_NoExec_B_vs_N()
    begin
        Twin6('SN', 'B');
        Observer.Expect('twin N', 'error DB:ExecuteObjDenied | log= | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;rec 1;rec 2;rec 3;post; | ');
        Observer.Expect('equal', 'No');
        Observer.Verify();
    end;

    // ---- Round 6: reports of the shapes that ordinary test code runs. P1..P5 are ProcessingOnly (no layout): P1 no data item, local procedures in OnPreReport and
    // OnPostReport (one writes a table), a Permissions property, a request page field without trigger; P2 a public procedure sets a global, then UseRequestPage(false) and
    // Run on a variable; P3 OnPreReport asks Confirm and quits on no, OnPostReport shows a Message; P4 a data item with RequestFilterFields, OnAfterGetRecord,
    // OnPostDataItem and a request page with OnQueryClosePage; P5 four sibling data items. R1..R4 are RDLC reports, started with SaveAs Xml with and without a filtered
    // RecordRef, directly and through a helper codeunit: R1 DefaultLayout and RDLCLayout instead of a rendering section; R2 a nested temporary data item without
    // DataItemLink that a local procedure fills, DataItemTableView, RequestFilterFields and a Permissions property; R3 columns from a local procedure, a caption,
    // IncludeCaption and a labels section; R4 R1 to R3 combined. Outcome7, Twin7 and Dispatch7 repeat Outcome, Twin and Dispatch so that no line above moves.
    // Facts (BC 29.0; BC 27.5 and 28.5 in the CI run):
    //   - Every cell equals its twin (X, E and B against N), in all P and R shapes, with and without the RecordRef, directly and through the helper codeunit.
    //   - P1 runs the local procedures (log prep, store) and the post procedure writes one row; P2 the global set before UseRequestPage(false) and Run arrives in OnPreReport.
    //   - P3: Confirm answered yes runs OnPreReport to the end, the Message and OnPostReport; answered no ends the run at CurrReport.Quit (no Message, no OnPostReport).
    //   - P4: OnQueryClosePage runs when the request page is closed with OK and with Cancel; with Report.Run(Id, false) it does not run. P5: the four sibling data items run one after the other.
    //   - R1 to R4: SaveAs Xml with a RecordRef filtered to 2 yields one data item row; without it all rows; a nested temporary data item shows its rows under each outer row; the column from a local procedure, the captions and labels are in the data.

    local procedure XmlText3(ReportName: Text): Text
    var
        InS: InStream;
        Line: Text;
        Txt: Text;
        Result: Text;
        P: Integer;
        PTok: array[7] of Integer;
        Best: Integer;
        Which: Integer;
        I: Integer;
        Q1: Integer;
        Q2: Integer;
        E1: Integer;
        Tok: array[7] of Text;
    begin
        Blob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Txt += Line;
        end;
        Tok[1] := '<DataItem ';
        Tok[2] := '<Column name="';
        Tok[3] := '<DataItems>';
        Tok[4] := '</DataItems>';
        Tok[5] := '<Label name="';
        Tok[6] := '<Labels>';
        Tok[7] := '</Labels>';
        P := 1;
        repeat
            Best := 0;
            Which := 0;
            for I := 1 to 7 do begin
                PTok[I] := Txt.IndexOf(Tok[I], P);
                if (PTok[I] > 0) and ((Best = 0) or (PTok[I] < Best)) then begin
                    Best := PTok[I];
                    Which := I;
                end;
            end;
            if Best > 0 then
                case Which of
                    1:
                        begin
                            Q1 := Txt.IndexOf('name="', Best);
                            Q2 := Txt.IndexOf('"', Q1 + 6);
                            Result += 'D:' + CopyStr(Txt, Q1 + 6, Q2 - Q1 - 6) + ' ';
                            P := Best + 10;
                        end;
                    2:
                        begin
                            Q1 := Best + 14;
                            Q2 := Txt.IndexOf('"', Q1);
                            E1 := Txt.IndexOf('</Column>', Q2);
                            Result += 'C:' + CopyStr(Txt, Q1, Q2 - Q1) + '=' + CopyStr(Txt, Q2 + 2, E1 - Q2 - 2) + ' ';
                            P := E1 + 9;
                        end;
                    3:
                        begin
                            Result += '( ';
                            P := Best + 11;
                        end;
                    4:
                        begin
                            Result += ') ';
                            P := Best + 12;
                        end;
                    5:
                        begin
                            Q1 := Best + 13;
                            Q2 := Txt.IndexOf('"', Q1);
                            E1 := Txt.IndexOf('</Label>', Q2);
                            Result += 'L:' + CopyStr(Txt, Q1, Q2 - Q1) + '=' + CopyStr(Txt, Q2 + 2, E1 - Q2 - 2) + ' ';
                            P := E1 + 8;
                        end;
                    6:
                        begin
                            Result += '[ ';
                            P := Best + 8;
                        end;
                    7:
                        begin
                            Result += '] ';
                            P := Best + 9;
                        end;
                end;
        until Best = 0;
        exit(Result);
    end;

    local procedure Outcome7(OpName: Text; V: Text) Result: Text
    var
        Verdict: Text;
    begin
        Log.Take();
        OpResult := '';
        ClearLastError();
        asserterror Dispatch7(OpName, V);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    local procedure Twin7(OpName: Text; A: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome7(OpName, A);
        OutcomeB := Outcome7(OpName, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch7(OpName: Text; V: Text)
    begin
        case OpName of
            'R1XmlRef':
                OpR1XmlRef(V);
            'R1XmlNoRef':
                OpR1XmlNoRef(V);
            'R1HelperRef':
                OpR1HelperRef(V);
            'R1HelperNoRef':
                OpR1HelperNoRef(V);
            'R2XmlRef':
                OpR2XmlRef(V);
            'R2XmlNoRef':
                OpR2XmlNoRef(V);
            'R2HelperRef':
                OpR2HelperRef(V);
            'R2HelperNoRef':
                OpR2HelperNoRef(V);
            'R3XmlRef':
                OpR3XmlRef(V);
            'R3XmlNoRef':
                OpR3XmlNoRef(V);
            'R3HelperRef':
                OpR3HelperRef(V);
            'R3HelperNoRef':
                OpR3HelperNoRef(V);
            'R4XmlRef':
                OpR4XmlRef(V);
            'R4XmlNoRef':
                OpR4XmlNoRef(V);
            'R4HelperRef':
                OpR4HelperRef(V);
            'R4HelperNoRef':
                OpR4HelperNoRef(V);
            'P1Run':
                OpP1Run(V);
            'P2Var':
                OpP2Var(V);
            'P3Run':
                OpP3Run(V);
            'P4RunPage':
                OpP4RunPage(V);
            'P4RunIdFalse':
                OpP4RunIdFalse(V);
            'P5Run':
                OpP5Run(V);
        end;
    end;

    local procedure OpR1XmlRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R1 N", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R1 X", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R1 E", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R1 B", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR1XmlNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R1 N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R1 X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R1 E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R1 B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR1HelperRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 N", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 X", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 E", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 B", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR1HelperNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 N", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 X", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 E", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R1 B", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR2XmlRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R2 N", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R2 X", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R2 E", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R2 B", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR2XmlNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R2 N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R2 X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R2 E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R2 B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR2HelperRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 N", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 X", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 E", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 B", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR2HelperNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 N", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 X", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 E", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R2 B", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR3XmlRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R3 N", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R3 X", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R3 E", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R3 B", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR3XmlNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R3 N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R3 X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R3 E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R3 B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR3HelperRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 N", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 X", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 E", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 B", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR3HelperNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 N", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 X", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 E", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R3 B", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R3 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR4XmlRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R4 N", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R4 X", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R4 E", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT R4 B", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR4XmlNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R4 N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R4 X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R4 E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT R4 B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR4HelperRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 N", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 X", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 E", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 B", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpR4HelperNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 N", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 X", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 E", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT R4 B", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT R4 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpP1Run(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT P1 N", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'X':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT P1 X", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'E':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT P1 E", false);
                    Res('rows=' + Format(TabCount()));
                end;
            'B':
                begin
                    ClearTab();
                    Report.Run(Report::"LT RIT P1 B", false);
                    Res('rows=' + Format(TabCount()));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpP2Var(V: Text)
    var
        RepN: Report "LT RIT P2 N";
        RepX: Report "LT RIT P2 X";
        RepE: Report "LT RIT P2 E";
        RepB: Report "LT RIT P2 B";
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    RepN.SetGlobal('G');
                    RepN.UseRequestPage(false);
                    RepN.Run();
                end;
            'X':
                begin
                    RepX.SetGlobal('G');
                    RepX.UseRequestPage(false);
                    RepX.Run();
                end;
            'E':
                begin
                    RepE.SetGlobal('G');
                    RepE.UseRequestPage(false);
                    RepE.Run();
                end;
            'B':
                begin
                    RepB.SetGlobal('G');
                    RepB.UseRequestPage(false);
                    RepB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpP3Run(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT P3 N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT P3 X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT P3 E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT P3 B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpP4RunPage(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT P4 N");
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT P4 X");
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT P4 E");
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT P4 B");
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpP4RunIdFalse(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT P4 N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT P4 X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT P4 E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT P4 B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpP5Run(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT P5 N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT P5 X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT P5 E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT P5 B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    [ConfirmHandler]
    procedure CfYes(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('confirm');
        Reply := true;
    end;

    [ConfirmHandler]
    procedure CfNo(Question: Text[1024]; var Reply: Boolean)
    begin
        Log.Add('confirm');
        Reply := false;
    end;

    [MessageHandler]
    procedure MsgH(Msg: Text[1024])
    begin
        Log.Add('message');
    end;

    [RequestPageHandler]
    procedure P4OkN(var Req: TestRequestPage "LT RIT P4 N")
    begin
        Log.Add('page');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure P4CanN(var Req: TestRequestPage "LT RIT P4 N")
    begin
        Log.Add('page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure P4OkX(var Req: TestRequestPage "LT RIT P4 X")
    begin
        Log.Add('page');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure P4CanX(var Req: TestRequestPage "LT RIT P4 X")
    begin
        Log.Add('page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure P4OkE(var Req: TestRequestPage "LT RIT P4 E")
    begin
        Log.Add('page');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure P4CanE(var Req: TestRequestPage "LT RIT P4 E")
    begin
        Log.Add('page cancel');
        Req.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure P4OkB(var Req: TestRequestPage "LT RIT P4 B")
    begin
        Log.Add('page');
        Req.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure P4CanB(var Req: TestRequestPage "LT RIT P4 B")
    begin
        Log.Add('page cancel');
        Req.Cancel().Invoke();
    end;

    [Test]
    procedure R1_SaveAs_XmlRef_X_vs_N()
    begin
        Twin7('R1XmlRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_XmlRef_E_vs_N()
    begin
        Twin7('R1XmlRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_XmlRef_B_vs_N()
    begin
        Twin7('R1XmlRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_XmlNoRef_X_vs_N()
    begin
        Twin7('R1XmlNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_XmlNoRef_E_vs_N()
    begin
        Twin7('R1XmlNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_XmlNoRef_B_vs_N()
    begin
        Twin7('R1XmlNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_HelperRef_X_vs_N()
    begin
        Twin7('R1HelperRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_HelperRef_E_vs_N()
    begin
        Twin7('R1HelperRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_HelperRef_B_vs_N()
    begin
        Twin7('R1HelperRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_HelperNoRef_X_vs_N()
    begin
        Twin7('R1HelperNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_HelperNoRef_E_vs_N()
    begin
        Twin7('R1HelperNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R1_SaveAs_HelperNoRef_B_vs_N()
    begin
        Twin7('R1HelperNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_XmlRef_X_vs_N()
    begin
        Twin7('R2XmlRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_XmlRef_E_vs_N()
    begin
        Twin7('R2XmlRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_XmlRef_B_vs_N()
    begin
        Twin7('R2XmlRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_XmlNoRef_X_vs_N()
    begin
        Twin7('R2XmlNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_XmlNoRef_E_vs_N()
    begin
        Twin7('R2XmlNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_XmlNoRef_B_vs_N()
    begin
        Twin7('R2XmlNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_HelperRef_X_vs_N()
    begin
        Twin7('R2HelperRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_HelperRef_E_vs_N()
    begin
        Twin7('R2HelperRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_HelperRef_B_vs_N()
    begin
        Twin7('R2HelperRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_HelperNoRef_X_vs_N()
    begin
        Twin7('R2HelperNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_HelperNoRef_E_vs_N()
    begin
        Twin7('R2HelperNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R2_SaveAs_HelperNoRef_B_vs_N()
    begin
        Twin7('R2HelperNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=( D:Row C:Num=1 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_XmlRef_X_vs_N()
    begin
        Twin7('R3XmlRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_XmlRef_E_vs_N()
    begin
        Twin7('R3XmlRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_XmlRef_B_vs_N()
    begin
        Twin7('R3XmlRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_XmlNoRef_X_vs_N()
    begin
        Twin7('R3XmlNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_XmlNoRef_E_vs_N()
    begin
        Twin7('R3XmlNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_XmlNoRef_B_vs_N()
    begin
        Twin7('R3XmlNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_HelperRef_X_vs_N()
    begin
        Twin7('R3HelperRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_HelperRef_E_vs_N()
    begin
        Twin7('R3HelperRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_HelperRef_B_vs_N()
    begin
        Twin7('R3HelperRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_HelperNoRef_X_vs_N()
    begin
        Twin7('R3HelperNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_HelperNoRef_E_vs_N()
    begin
        Twin7('R3HelperNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R3_SaveAs_HelperNoRef_B_vs_N()
    begin
        Twin7('R3HelperNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 D:Row C:Num=2 C:LocCol=4 D:Row C:Num=3 C:LocCol=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_XmlRef_X_vs_N()
    begin
        Twin7('R4XmlRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_XmlRef_E_vs_N()
    begin
        Twin7('R4XmlRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_XmlRef_B_vs_N()
    begin
        Twin7('R4XmlRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_XmlNoRef_X_vs_N()
    begin
        Twin7('R4XmlNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_XmlNoRef_E_vs_N()
    begin
        Twin7('R4XmlNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_XmlNoRef_B_vs_N()
    begin
        Twin7('R4XmlNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_HelperRef_X_vs_N()
    begin
        Twin7('R4HelperRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_HelperRef_E_vs_N()
    begin
        Twin7('R4HelperRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_HelperRef_B_vs_N()
    begin
        Twin7('R4HelperRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_HelperNoRef_X_vs_N()
    begin
        Twin7('R4HelperNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring X', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_HelperNoRef_E_vs_N()
    begin
        Twin7('R4HelperNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring E', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R4_SaveAs_HelperNoRef_B_vs_N()
    begin
        Twin7('R4HelperNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('declaring B', 'ok | log=fill 1;rec 1;fill 2;rec 2; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:LblHello=Hello L:LblBye=Bye ] ( D:Row C:Num=1 C:LocCol=2 ( D:Tmp C:TmpId=10 D:Tmp C:TmpId=11 ) D:Row C:Num=2 C:LocCol=4 ( D:Tmp C:TmpId=20 D:Tmp C:TmpId=21 ) ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P1_RunIdFalse_X_vs_N()
    begin
        Twin7('P1Run', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=prep ;store; | rows=1');
        Observer.Expect('declaring X', 'ok | log=prep ;store; | rows=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P1_RunIdFalse_E_vs_N()
    begin
        Twin7('P1Run', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=prep ;store; | rows=1');
        Observer.Expect('declaring E', 'ok | log=prep ;store; | rows=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P1_RunIdFalse_B_vs_N()
    begin
        Twin7('P1Run', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=prep ;store; | rows=1');
        Observer.Expect('declaring B', 'ok | log=prep ;store; | rows=1');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P2_Var_SetGlobal_Run_X_vs_N()
    begin
        Twin7('P2Var', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre G; | ');
        Observer.Expect('declaring X', 'ok | log=pre G; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P2_Var_SetGlobal_Run_E_vs_N()
    begin
        Twin7('P2Var', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre G; | ');
        Observer.Expect('declaring E', 'ok | log=pre G; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P2_Var_SetGlobal_Run_B_vs_N()
    begin
        Twin7('P2Var', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre G; | ');
        Observer.Expect('declaring B', 'ok | log=pre G; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfYes,MsgH')]
    procedure P3_Run_ConfirmYes_X_vs_N()
    begin
        Twin7('P3Run', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=confirm;go;message;post; | ');
        Observer.Expect('declaring X', 'ok | log=confirm;go;message;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfYes,MsgH')]
    procedure P3_Run_ConfirmYes_E_vs_N()
    begin
        Twin7('P3Run', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=confirm;go;message;post; | ');
        Observer.Expect('declaring E', 'ok | log=confirm;go;message;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfYes,MsgH')]
    procedure P3_Run_ConfirmYes_B_vs_N()
    begin
        Twin7('P3Run', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=confirm;go;message;post; | ');
        Observer.Expect('declaring B', 'ok | log=confirm;go;message;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfNo')]
    procedure P3_Run_ConfirmNo_X_vs_N()
    begin
        Twin7('P3Run', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=confirm; | ');
        Observer.Expect('declaring X', 'ok | log=confirm; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfNo')]
    procedure P3_Run_ConfirmNo_E_vs_N()
    begin
        Twin7('P3Run', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=confirm; | ');
        Observer.Expect('declaring E', 'ok | log=confirm; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfNo')]
    procedure P3_Run_ConfirmNo_B_vs_N()
    begin
        Twin7('P3Run', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=confirm; | ');
        Observer.Expect('declaring B', 'ok | log=confirm; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('P4OkN,P4OkX')]
    procedure P4_Run_Static_PageOk_X_vs_N()
    begin
        Twin7('P4RunPage', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=page;close;pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('declaring X', 'ok | log=page;close;pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('P4OkN,P4OkE')]
    procedure P4_Run_Static_PageOk_E_vs_N()
    begin
        Twin7('P4RunPage', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=page;close;pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('declaring E', 'ok | log=page;close;pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('P4OkN,P4OkB')]
    procedure P4_Run_Static_PageOk_B_vs_N()
    begin
        Twin7('P4RunPage', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=page;close;pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('declaring B', 'ok | log=page;close;pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('P4CanN,P4CanX')]
    procedure P4_Run_Static_PageCancel_X_vs_N()
    begin
        Twin7('P4RunPage', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=page cancel;close; | ');
        Observer.Expect('declaring X', 'ok | log=page cancel;close; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('P4CanN,P4CanE')]
    procedure P4_Run_Static_PageCancel_E_vs_N()
    begin
        Twin7('P4RunPage', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=page cancel;close; | ');
        Observer.Expect('declaring E', 'ok | log=page cancel;close; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('P4CanN,P4CanB')]
    procedure P4_Run_Static_PageCancel_B_vs_N()
    begin
        Twin7('P4RunPage', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=page cancel;close; | ');
        Observer.Expect('declaring B', 'ok | log=page cancel;close; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P4_Run_Static_IdFalse_X_vs_N()
    begin
        Twin7('P4RunIdFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P4_Run_Static_IdFalse_E_vs_N()
    begin
        Twin7('P4RunIdFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P4_Run_Static_IdFalse_B_vs_N()
    begin
        Twin7('P4RunIdFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;postdi; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P5_Run_IdFalse_X_vs_N()
    begin
        Twin7('P5Run', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=d1 1;d1 2;d2 1;d2 2;d3 1;d3 2;d4 1;d4 2; | ');
        Observer.Expect('declaring X', 'ok | log=d1 1;d1 2;d2 1;d2 2;d3 1;d3 2;d4 1;d4 2; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P5_Run_IdFalse_E_vs_N()
    begin
        Twin7('P5Run', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=d1 1;d1 2;d2 1;d2 2;d3 1;d3 2;d4 1;d4 2; | ');
        Observer.Expect('declaring E', 'ok | log=d1 1;d1 2;d2 1;d2 2;d3 1;d3 2;d4 1;d4 2; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P5_Run_IdFalse_B_vs_N()
    begin
        Twin7('P5Run', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=d1 1;d1 2;d2 1;d2 2;d3 1;d3 2;d4 1;d4 2; | ');
        Observer.Expect('declaring B', 'ok | log=d1 1;d1 2;d2 1;d2 2;d3 1;d3 2;d4 1;d4 2; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    // ---- Round 7: whole reports as ordinary code writes them. C1 is a ProcessingOnly batch job (request page group, Permissions with four grants, a public procedure that
    // sets a global, Confirm and Quit, a query, an interface from a codeunit, local procedures, a Message); C2 an RDLC document report (R4's shape, nine Permissions grants, local
    // procedures, many column sources, a Blob column, a codeunit call); C3A to C3G vary one fact alone: Permissions on a ProcessingOnly and on an RDLC report, a public
    // procedure uncalled and called through a variable, an internal procedure, a request page with three fields with OnValidate and OnAssistEdit (not shown),
    // OnInitReport with OnPreReport and OnPostReport, 60 columns. Outcome8, Twin8 and Dispatch8 repeat Outcome, Twin and Dispatch so that no line above moves.
    // Facts (BC 29.0; BC 27.5 and 28.5 in the CI run):
    //   - Every cell equals its twin (X, E and B against N). C1: with Guard unset the run adds one row; with Confirm yes the rows are deleted first; with no, CurrReport.Quit ends the run with the rows kept; the temporary records, interface variable, foreach over Ordinals, Label globals with Comment and DeleteAll(false), Insert(true) and Get on a standard table all run.
    //   - C2: two data items (an Integer item with a nested temporary item named like its table, and a Sales Header item with a where-clause on an option constant and three RequestFilterFields), a standard codeunit with an array parameter, CompressArray, a Blob read, 13 labels (two Locked, one with a placeholder text), Permissions with nine grants r, UseRequestPage not stated; with a RecordRef only row 2 of the Integer item is written.
    //   - C3: Permissions grants, a public procedure, an internal procedure, a request page with triggers not shown, a Boolean field in a group with Caption, ToolTip and ApplicationArea, a report without any report-level trigger, RequestFilterFields with UseRequestPage not stated, nine grants r, ApplicationArea, Caption and UsageCategory, 60 columns, all behave alike.
    //   - S1: SaveAs through a helper codeunit with the RecordRef from a Variant: with the result dropped or used the same Xml; under an exact permission set (with and without Execute on the report) the cells are equal to their twin and do not isolate the Execute check (see the Expect lines).

    local procedure SeedTab()
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 1;
        Tab.Insert();
        Tab.Id := 2;
        Tab.Insert();
    end;

    local procedure TabIds(): Text
    var
        Tab: Record "LT RIT F Tab";
        Result: Text;
    begin
        if Tab.FindSet() then
            repeat
                Result += Format(Tab.Id) + ',';
            until Tab.Next() = 0;
        exit(Result);
    end;

    local procedure CountCols(Txt: Text): Integer
    begin
        exit((StrLen(Txt) - StrLen(Txt.Replace('C:', ''))) div 2);
    end;

    local procedure SeedHdr()
    var
        Hdr: Record "Sales Header";
    begin
        if Hdr.Get(Hdr."Document Type"::Order, 'ZZLTRIT1') then
            exit;
        Hdr."Document Type" := Hdr."Document Type"::Order;
        Hdr."No." := 'ZZLTRIT1';
        Hdr."Sell-to Customer Name" := 'Name';
        Hdr."Sell-to Address" := 'Street 1';
        Hdr."Sell-to City" := 'Town';
        Hdr.Insert(false);
    end;

    local procedure Outcome8(OpName: Text; V: Text) Result: Text
    var
        WasStarted: Boolean;
        Verdict: Text;
    begin
        Log.Take();
        OpResult := '';
        ClearLastError();
        if OpName.StartsWith('C2') then
            SeedHdr();
        if OpName.EndsWith('Exec') then begin
            WasStarted := StartMock();
            Mock.ClearAssignments();
            if OpName.EndsWith('NoExec') then
                Mock.SetExactPermissionSet('LT RIT S1 NoExec')
            else
                Mock.SetExactPermissionSet('LT RIT S1 Exec');
        end;
        asserterror Dispatch8(OpName, V);
        if OpName.EndsWith('Exec') then
            RestoreMock(WasStarted);
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    // S1 under the exact permission sets: the sets grant no tabledata Integer. BC 27.5 and 28.5 still read table Integer,
    // BC 29.0 denies the read.
    local procedure S1DroppedExpected(): Text
    begin
#if BC29PLUS
        exit('error DB:ClientReadDenied | log= | ');
#else
        exit('ok | log= | ret=No xml=( D:Row C:Num=2 ) ');
#endif
    end;

    local procedure S1UsedExpected(): Text
    begin
#if BC29PLUS
        exit('ok | log= | ret=No xml=');
#else
        exit('ok | log= | ret=Yes xml=( D:Row C:Num=2 ) ');
#endif
    end;

    local procedure Twin8(OpName: Text; A: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome8(OpName, A);
        OutcomeB := Outcome8(OpName, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch8(OpName: Text; V: Text)
    begin
        case OpName of
            'C1RunIdFalse':
                OpC1RunIdFalse(V);
            'C1VarYes':
                OpC1VarYes(V);
            'C1VarNo':
                OpC1VarNo(V);
            'C2XmlNoRef':
                OpC2XmlNoRef(V);
            'C2XmlRef':
                OpC2XmlRef(V);
            'C2HelperRef':
                OpC2HelperRef(V);
            'C2HelperNoRef':
                OpC2HelperNoRef(V);
            'S1Drop':
                OpS1Drop(V);
            'S1Used':
                OpS1Used(V);
            'S1DropExec':
                OpS1DropExec(V);
            'S1DropNoExec':
                OpS1DropNoExec(V);
            'S1UsedExec':
                OpS1UsedExec(V);
            'S1UsedNoExec':
                OpS1UsedNoExec(V);
            'C3HRun':
                OpC3HRun(V);
            'C3IXml':
                OpC3IXml(V);
            'C3JXml':
                OpC3JXml(V);
            'C3KXml':
                OpC3KXml(V);
            'C3MRun':
                OpC3MRun(V);
            'C3ARun':
                OpC3ARun(V);
            'C3BXmlNoRef':
                OpC3BXmlNoRef(V);
            'C3BXmlRef':
                OpC3BXmlRef(V);
            'C3CUncalled':
                OpC3CUncalled(V);
            'C3CCalled':
                OpC3CCalled(V);
            'C3DVar':
                OpC3DVar(V);
            'C3ERun':
                OpC3ERun(V);
            'C3FRun':
                OpC3FRun(V);
            'C3GXml':
                OpC3GXml(V);
        end;
    end;

    local procedure OpC1RunIdFalse(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    SeedTab();
                    Report.Run(Report::"LT RIT C1 N", false);
                    Res('ids=' + TabIds());
                end;
            'X':
                begin
                    ClearTab();
                    SeedTab();
                    Report.Run(Report::"LT RIT C1 X", false);
                    Res('ids=' + TabIds());
                end;
            'E':
                begin
                    ClearTab();
                    SeedTab();
                    Report.Run(Report::"LT RIT C1 E", false);
                    Res('ids=' + TabIds());
                end;
            'B':
                begin
                    ClearTab();
                    SeedTab();
                    Report.Run(Report::"LT RIT C1 B", false);
                    Res('ids=' + TabIds());
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC1VarYes(V: Text)
    var
        RepN: Report "LT RIT C1 N";
        RepX: Report "LT RIT C1 X";
        RepE: Report "LT RIT C1 E";
        RepB: Report "LT RIT C1 B";
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    SeedTab();
                    RepN.SetGuard(true);
                    RepN.UseRequestPage(false);
                    RepN.Run();
                    Res('ids=' + TabIds());
                end;
            'X':
                begin
                    ClearTab();
                    SeedTab();
                    RepX.SetGuard(true);
                    RepX.UseRequestPage(false);
                    RepX.Run();
                    Res('ids=' + TabIds());
                end;
            'E':
                begin
                    ClearTab();
                    SeedTab();
                    RepE.SetGuard(true);
                    RepE.UseRequestPage(false);
                    RepE.Run();
                    Res('ids=' + TabIds());
                end;
            'B':
                begin
                    ClearTab();
                    SeedTab();
                    RepB.SetGuard(true);
                    RepB.UseRequestPage(false);
                    RepB.Run();
                    Res('ids=' + TabIds());
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC1VarNo(V: Text)
    var
        RepN: Report "LT RIT C1 N";
        RepX: Report "LT RIT C1 X";
        RepE: Report "LT RIT C1 E";
        RepB: Report "LT RIT C1 B";
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    ClearTab();
                    SeedTab();
                    RepN.SetGuard(true);
                    RepN.UseRequestPage(false);
                    RepN.Run();
                    Res('ids=' + TabIds());
                end;
            'X':
                begin
                    ClearTab();
                    SeedTab();
                    RepX.SetGuard(true);
                    RepX.UseRequestPage(false);
                    RepX.Run();
                    Res('ids=' + TabIds());
                end;
            'E':
                begin
                    ClearTab();
                    SeedTab();
                    RepE.SetGuard(true);
                    RepE.UseRequestPage(false);
                    RepE.Run();
                    Res('ids=' + TabIds());
                end;
            'B':
                begin
                    ClearTab();
                    SeedTab();
                    RepB.SetGuard(true);
                    RepB.UseRequestPage(false);
                    RepB.Run();
                    Res('ids=' + TabIds());
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC2XmlNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C2 N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C2 X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C2 E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C2 B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC2XmlRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C2 N", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C2 X", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C2 E", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C2 B", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC2HelperRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 N", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 X", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 E", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 B", Out, true);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC2HelperNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 N", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 X", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 E", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Saver.SaveXml(Report::"LT RIT C2 B", Out, false);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C2 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpS1Drop(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 N", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 X", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 E", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 B", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpS1Used(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 N", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 X", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 E", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 B", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpS1DropExec(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 N", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 X", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 E", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 B", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpS1DropNoExec(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 N", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 X", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 E", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := false;
                    Saver2.SaveDropped(Report::"LT RIT S1 B", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpS1UsedExec(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 N", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 X", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 E", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 B", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpS1UsedNoExec(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 N", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 X", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 E", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Bln := Saver2.SaveUsed(Report::"LT RIT S1 B", Out, Ri);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT S1 B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3HRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT C3H N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT C3H X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT C3H E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT C3H B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3IXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3I N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3I N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3I X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3I X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3I E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3I E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3I B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3I B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3JXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3J N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3J N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3J X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3J X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3J E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3J E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3J B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3J B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3KXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3K N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3K N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3K X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3K X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3K E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3K E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3K B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3K B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3MRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT C3M N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT C3M X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT C3M E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT C3M B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3ARun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT C3A N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT C3A X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT C3A E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT C3A B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3BXmlNoRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3B N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3B X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3B E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3B B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3BXmlRef(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C3B N", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C3B X", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C3B E", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Ref.Open(Database::Integer);
                    Ref.Field(1).SetRange(2);
                    Bln := Report.SaveAs(Report::"LT RIT C3B B", '', ReportFormat::Xml, Out, Ref);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3B B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3CUncalled(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3C N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3C X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3C E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3C B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3CCalled(V: Text)
    var
        RepN: Report "LT RIT C3C N";
        RepX: Report "LT RIT C3C X";
        RepE: Report "LT RIT C3C E";
        RepB: Report "LT RIT C3C B";
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    RepN.SetMark('Z');
                    Bln := RepN.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C N'));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    RepX.SetMark('Z');
                    Bln := RepX.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C X'));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    RepE.SetMark('Z');
                    Bln := RepE.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C E'));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    RepB.SetMark('Z');
                    Bln := RepB.SaveAs('', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' xml=' + XmlText3('LT RIT C3C B'));
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3DVar(V: Text)
    var
        RepN: Report "LT RIT C3D N";
        RepX: Report "LT RIT C3D X";
        RepE: Report "LT RIT C3D E";
        RepB: Report "LT RIT C3D B";
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    RepN.Bump();
                    RepN.UseRequestPage(false);
                    RepN.Run();
                end;
            'X':
                begin
                    RepX.Bump();
                    RepX.UseRequestPage(false);
                    RepX.Run();
                end;
            'E':
                begin
                    RepE.Bump();
                    RepE.UseRequestPage(false);
                    RepE.Run();
                end;
            'B':
                begin
                    RepB.Bump();
                    RepB.UseRequestPage(false);
                    RepB.Run();
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3ERun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT C3E N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT C3E X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT C3E E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT C3E B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3FRun(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Report.Run(Report::"LT RIT C3F N", false);
                end;
            'X':
                begin
                    Report.Run(Report::"LT RIT C3F X", false);
                end;
            'E':
                begin
                    Report.Run(Report::"LT RIT C3F E", false);
                end;
            'B':
                begin
                    Report.Run(Report::"LT RIT C3F B", false);
                end;
        end;
        Error('LT RIT no error');
    end;

    local procedure OpC3GXml(V: Text)
    var
        Out: OutStream;
        Ref: RecordRef;
        Bln: Boolean;
        Saver: Codeunit "LT RIT F Saver";
        Saver2: Codeunit "LT RIT F Saver2";
        Ri: Record Integer;
    begin
        case V of
            'N':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3G N", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' cols=' + Format(CountCols(XmlText3('LT RIT C3G N'))));
                end;
            'X':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3G X", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' cols=' + Format(CountCols(XmlText3('LT RIT C3G X'))));
                end;
            'E':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3G E", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' cols=' + Format(CountCols(XmlText3('LT RIT C3G E'))));
                end;
            'B':
                begin
                    Clear(Blob);
                    Blob.CreateOutStream(Out);
                    Bln := Report.SaveAs(Report::"LT RIT C3G B", '', ReportFormat::Xml, Out);
                    Res('ret=' + Format(Bln) + ' cols=' + Format(CountCols(XmlText3('LT RIT C3G B'))));
                end;
        end;
        Error('LT RIT no error');
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure C1_RunIdFalse_X_vs_N()
    begin
        Twin8('C1RunIdFalse', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=prepared;add 113x;message;finished 2 ord 15 tmp 11 rc x note; | ids=1,2,113,');
        Observer.Expect('declaring X', 'ok | log=prepared;add 113x;message;finished 2 ord 15 tmp 11 rc x note; | ids=1,2,113,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure C1_RunIdFalse_E_vs_N()
    begin
        Twin8('C1RunIdFalse', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=prepared;add 113x;message;finished 2 ord 15 tmp 11 rc x note; | ids=1,2,113,');
        Observer.Expect('declaring E', 'ok | log=prepared;add 113x;message;finished 2 ord 15 tmp 11 rc x note; | ids=1,2,113,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure C1_RunIdFalse_B_vs_N()
    begin
        Twin8('C1RunIdFalse', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=prepared;add 113x;message;finished 2 ord 15 tmp 11 rc x note; | ids=1,2,113,');
        Observer.Expect('declaring B', 'ok | log=prepared;add 113x;message;finished 2 ord 15 tmp 11 rc x note; | ids=1,2,113,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfYes,MsgH')]
    procedure C1_Var_ConfirmYes_X_vs_N()
    begin
        Twin8('C1VarYes', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=confirm;deleted;prepared;add 107x;message;finished 0 ord 15 tmp 11 rc x note; | ids=107,');
        Observer.Expect('declaring X', 'ok | log=confirm;deleted;prepared;add 107x;message;finished 0 ord 15 tmp 11 rc x note; | ids=107,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfYes,MsgH')]
    procedure C1_Var_ConfirmYes_E_vs_N()
    begin
        Twin8('C1VarYes', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=confirm;deleted;prepared;add 107x;message;finished 0 ord 15 tmp 11 rc x note; | ids=107,');
        Observer.Expect('declaring E', 'ok | log=confirm;deleted;prepared;add 107x;message;finished 0 ord 15 tmp 11 rc x note; | ids=107,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfYes,MsgH')]
    procedure C1_Var_ConfirmYes_B_vs_N()
    begin
        Twin8('C1VarYes', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=confirm;deleted;prepared;add 107x;message;finished 0 ord 15 tmp 11 rc x note; | ids=107,');
        Observer.Expect('declaring B', 'ok | log=confirm;deleted;prepared;add 107x;message;finished 0 ord 15 tmp 11 rc x note; | ids=107,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfNo')]
    procedure C1_Var_ConfirmNo_X_vs_N()
    begin
        Twin8('C1VarNo', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=confirm; | ids=1,2,');
        Observer.Expect('declaring X', 'ok | log=confirm; | ids=1,2,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfNo')]
    procedure C1_Var_ConfirmNo_E_vs_N()
    begin
        Twin8('C1VarNo', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=confirm; | ids=1,2,');
        Observer.Expect('declaring E', 'ok | log=confirm; | ids=1,2,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CfNo')]
    procedure C1_Var_ConfirmNo_B_vs_N()
    begin
        Twin8('C1VarNo', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=confirm; | ids=1,2,');
        Observer.Expect('declaring B', 'ok | log=confirm; | ids=1,2,');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_XmlNoRef_X_vs_N()
    begin
        Twin8('C2XmlNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_XmlNoRef_E_vs_N()
    begin
        Twin8('C2XmlNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_XmlNoRef_B_vs_N()
    begin
        Twin8('C2XmlNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_XmlRef_X_vs_N()
    begin
        Twin8('C2XmlRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_XmlRef_E_vs_N()
    begin
        Twin8('C2XmlRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_XmlRef_B_vs_N()
    begin
        Twin8('C2XmlRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_HelperRef_X_vs_N()
    begin
        Twin8('C2HelperRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_HelperRef_E_vs_N()
    begin
        Twin8('C2HelperRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_HelperRef_B_vs_N()
    begin
        Twin8('C2HelperRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_HelperNoRef_X_vs_N()
    begin
        Twin8('C2HelperNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_HelperNoRef_E_vs_N()
    begin
        Twin8('C2HelperNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C2_SaveAs_HelperNoRef_B_vs_N()
    begin
        Twin8('C2HelperNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | ret=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain_ResultDropped_X_vs_N()
    begin
        Twin8('S1Drop', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=No xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=No xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain_ResultDropped_E_vs_N()
    begin
        Twin8('S1Drop', 'N', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=No xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=No xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain_ResultDropped_B_vs_N()
    begin
        Twin8('S1Drop', 'N', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=No xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=No xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain_ResultUsed_X_vs_N()
    begin
        Twin8('S1Used', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain_ResultUsed_E_vs_N()
    begin
        Twin8('S1Used', 'N', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Plain_ResultUsed_B_vs_N()
    begin
        Twin8('S1Used', 'N', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Exec_ResultDropped_X_vs_N()
    begin
        Twin8('S1DropExec', 'N', 'X');
        Observer.Expect('twin N', S1DroppedExpected());
        Observer.Expect('declaring X', S1DroppedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Exec_ResultDropped_E_vs_N()
    begin
        Twin8('S1DropExec', 'N', 'E');
        Observer.Expect('twin N', S1DroppedExpected());
        Observer.Expect('declaring E', S1DroppedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Exec_ResultDropped_B_vs_N()
    begin
        Twin8('S1DropExec', 'N', 'B');
        Observer.Expect('twin N', S1DroppedExpected());
        Observer.Expect('declaring B', S1DroppedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_NoExec_ResultDropped_X_vs_N()
    begin
        Twin8('S1DropNoExec', 'N', 'X');
        Observer.Expect('twin N', S1DroppedExpected());
        Observer.Expect('declaring X', S1DroppedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_NoExec_ResultDropped_E_vs_N()
    begin
        Twin8('S1DropNoExec', 'N', 'E');
        Observer.Expect('twin N', S1DroppedExpected());
        Observer.Expect('declaring E', S1DroppedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_NoExec_ResultDropped_B_vs_N()
    begin
        Twin8('S1DropNoExec', 'N', 'B');
        Observer.Expect('twin N', S1DroppedExpected());
        Observer.Expect('declaring B', S1DroppedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Exec_ResultUsed_X_vs_N()
    begin
        Twin8('S1UsedExec', 'N', 'X');
        Observer.Expect('twin N', S1UsedExpected());
        Observer.Expect('declaring X', S1UsedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Exec_ResultUsed_E_vs_N()
    begin
        Twin8('S1UsedExec', 'N', 'E');
        Observer.Expect('twin N', S1UsedExpected());
        Observer.Expect('declaring E', S1UsedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_Exec_ResultUsed_B_vs_N()
    begin
        Twin8('S1UsedExec', 'N', 'B');
        Observer.Expect('twin N', S1UsedExpected());
        Observer.Expect('declaring B', S1UsedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_NoExec_ResultUsed_X_vs_N()
    begin
        Twin8('S1UsedNoExec', 'N', 'X');
        Observer.Expect('twin N', S1UsedExpected());
        Observer.Expect('declaring X', S1UsedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_NoExec_ResultUsed_E_vs_N()
    begin
        Twin8('S1UsedNoExec', 'N', 'E');
        Observer.Expect('twin N', S1UsedExpected());
        Observer.Expect('declaring E', S1UsedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S1_NoExec_ResultUsed_B_vs_N()
    begin
        Twin8('S1UsedNoExec', 'N', 'B');
        Observer.Expect('twin N', S1UsedExpected());
        Observer.Expect('declaring B', S1UsedExpected());
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3H_Run_BooleanInGroup_X_vs_N()
    begin
        Twin8('C3HRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre No; | ');
        Observer.Expect('declaring X', 'ok | log=pre No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3H_Run_BooleanInGroup_E_vs_N()
    begin
        Twin8('C3HRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre No; | ');
        Observer.Expect('declaring E', 'ok | log=pre No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3H_Run_BooleanInGroup_B_vs_N()
    begin
        Twin8('C3HRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre No; | ');
        Observer.Expect('declaring B', 'ok | log=pre No; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3I_SaveAs_NoReportTrigger_X_vs_N()
    begin
        Twin8('C3IXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3I_SaveAs_NoReportTrigger_E_vs_N()
    begin
        Twin8('C3IXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3I_SaveAs_NoReportTrigger_B_vs_N()
    begin
        Twin8('C3IXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3J_SaveAs_RequestFilterFields_NoUseRequestPage_X_vs_N()
    begin
        Twin8('C3JXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3J_SaveAs_RequestFilterFields_NoUseRequestPage_E_vs_N()
    begin
        Twin8('C3JXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3J_SaveAs_RequestFilterFields_NoUseRequestPage_B_vs_N()
    begin
        Twin8('C3JXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3K_SaveAs_NineGrants_X_vs_N()
    begin
        Twin8('C3KXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log= | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3K_SaveAs_NineGrants_E_vs_N()
    begin
        Twin8('C3KXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log= | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3K_SaveAs_NineGrants_B_vs_N()
    begin
        Twin8('C3KXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log= | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log= | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3M_Run_AppAreaCaptionUsageCategory_X_vs_N()
    begin
        Twin8('C3MRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring X', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3M_Run_AppAreaCaptionUsageCategory_E_vs_N()
    begin
        Twin8('C3MRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring E', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3M_Run_AppAreaCaptionUsageCategory_B_vs_N()
    begin
        Twin8('C3MRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring B', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3A_Run_IdFalse_X_vs_N()
    begin
        Twin8('C3ARun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring X', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3A_Run_IdFalse_E_vs_N()
    begin
        Twin8('C3ARun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring E', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3A_Run_IdFalse_B_vs_N()
    begin
        Twin8('C3ARun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | ');
        Observer.Expect('declaring B', 'ok | log=pre; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3B_SaveAs_XmlNoRef_X_vs_N()
    begin
        Twin8('C3BXmlNoRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3B_SaveAs_XmlNoRef_E_vs_N()
    begin
        Twin8('C3BXmlNoRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3B_SaveAs_XmlNoRef_B_vs_N()
    begin
        Twin8('C3BXmlNoRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2;rec 3; | ret=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3B_SaveAs_XmlRef_X_vs_N()
    begin
        Twin8('C3BXmlRef', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3B_SaveAs_XmlRef_E_vs_N()
    begin
        Twin8('C3BXmlRef', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3B_SaveAs_XmlRef_B_vs_N()
    begin
        Twin8('C3BXmlRef', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log=rec 2; | ret=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3C_SaveAs_PublicProcUncalled_X_vs_N()
    begin
        Twin8('C3CUncalled', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1 ;rec 2 ;rec 3 ; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol= D:Row C:Num=2 C:MarkCol= D:Row C:Num=3 C:MarkCol= ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1 ;rec 2 ;rec 3 ; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol= D:Row C:Num=2 C:MarkCol= D:Row C:Num=3 C:MarkCol= ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3C_SaveAs_PublicProcUncalled_E_vs_N()
    begin
        Twin8('C3CUncalled', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1 ;rec 2 ;rec 3 ; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol= D:Row C:Num=2 C:MarkCol= D:Row C:Num=3 C:MarkCol= ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1 ;rec 2 ;rec 3 ; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol= D:Row C:Num=2 C:MarkCol= D:Row C:Num=3 C:MarkCol= ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3C_SaveAs_PublicProcUncalled_B_vs_N()
    begin
        Twin8('C3CUncalled', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1 ;rec 2 ;rec 3 ; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol= D:Row C:Num=2 C:MarkCol= D:Row C:Num=3 C:MarkCol= ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1 ;rec 2 ;rec 3 ; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol= D:Row C:Num=2 C:MarkCol= D:Row C:Num=3 C:MarkCol= ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3C_Var_SaveAs_PublicProcCalled_X_vs_N()
    begin
        Twin8('C3CCalled', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1 Z;rec 2 Z;rec 3 Z; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol=Z D:Row C:Num=2 C:MarkCol=Z D:Row C:Num=3 C:MarkCol=Z ) ');
        Observer.Expect('declaring X', 'ok | log=rec 1 Z;rec 2 Z;rec 3 Z; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol=Z D:Row C:Num=2 C:MarkCol=Z D:Row C:Num=3 C:MarkCol=Z ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3C_Var_SaveAs_PublicProcCalled_E_vs_N()
    begin
        Twin8('C3CCalled', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1 Z;rec 2 Z;rec 3 Z; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol=Z D:Row C:Num=2 C:MarkCol=Z D:Row C:Num=3 C:MarkCol=Z ) ');
        Observer.Expect('declaring E', 'ok | log=rec 1 Z;rec 2 Z;rec 3 Z; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol=Z D:Row C:Num=2 C:MarkCol=Z D:Row C:Num=3 C:MarkCol=Z ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3C_Var_SaveAs_PublicProcCalled_B_vs_N()
    begin
        Twin8('C3CCalled', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1 Z;rec 2 Z;rec 3 Z; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol=Z D:Row C:Num=2 C:MarkCol=Z D:Row C:Num=3 C:MarkCol=Z ) ');
        Observer.Expect('declaring B', 'ok | log=rec 1 Z;rec 2 Z;rec 3 Z; | ret=Yes xml=( D:Row C:Num=1 C:MarkCol=Z D:Row C:Num=2 C:MarkCol=Z D:Row C:Num=3 C:MarkCol=Z ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3D_Var_InternalProc_X_vs_N()
    begin
        Twin8('C3DVar', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=bump 1;bump 2;bump 3; | ');
        Observer.Expect('declaring X', 'ok | log=bump 1;bump 2;bump 3; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3D_Var_InternalProc_E_vs_N()
    begin
        Twin8('C3DVar', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=bump 1;bump 2;bump 3; | ');
        Observer.Expect('declaring E', 'ok | log=bump 1;bump 2;bump 3; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3D_Var_InternalProc_B_vs_N()
    begin
        Twin8('C3DVar', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=bump 1;bump 2;bump 3; | ');
        Observer.Expect('declaring B', 'ok | log=bump 1;bump 2;bump 3; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3E_Run_IdFalse_PageNotShown_X_vs_N()
    begin
        Twin8('C3ERun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre ; | ');
        Observer.Expect('declaring X', 'ok | log=pre ; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3E_Run_IdFalse_PageNotShown_E_vs_N()
    begin
        Twin8('C3ERun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre ; | ');
        Observer.Expect('declaring E', 'ok | log=pre ; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3E_Run_IdFalse_PageNotShown_B_vs_N()
    begin
        Twin8('C3ERun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre ; | ');
        Observer.Expect('declaring B', 'ok | log=pre ; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3F_Run_Init_Pre_Post_X_vs_N()
    begin
        Twin8('C3FRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=init;pre;post; | ');
        Observer.Expect('declaring X', 'ok | log=init;pre;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3F_Run_Init_Pre_Post_E_vs_N()
    begin
        Twin8('C3FRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=init;pre;post; | ');
        Observer.Expect('declaring E', 'ok | log=init;pre;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3F_Run_Init_Pre_Post_B_vs_N()
    begin
        Twin8('C3FRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=init;pre;post; | ');
        Observer.Expect('declaring B', 'ok | log=init;pre;post; | ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3G_SaveAs_60Columns_X_vs_N()
    begin
        Twin8('C3GXml', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2; | ret=Yes cols=120');
        Observer.Expect('declaring X', 'ok | log=rec 1;rec 2; | ret=Yes cols=120');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3G_SaveAs_60Columns_E_vs_N()
    begin
        Twin8('C3GXml', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2; | ret=Yes cols=120');
        Observer.Expect('declaring E', 'ok | log=rec 1;rec 2; | ret=Yes cols=120');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure C3G_SaveAs_60Columns_B_vs_N()
    begin
        Twin8('C3GXml', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=rec 1;rec 2; | ret=Yes cols=120');
        Observer.Expect('declaring B', 'ok | log=rec 1;rec 2; | ret=Yes cols=120');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    // ---- Round 8: SaveAs to Xml with the result dropped or used through a helper in the form of a test library (the RecordRef taken from a Variant, an if-else between
    // the form with and without it), over the real shapes: C2 (with a Sales Header, an Integer and a Customer record in the Variant), a report with OnPreReport (R9) and a report with
    // two data items, one temporary, RequestFilterFields and local procedures (R8). The fail cells raise an error inside the report (OnPreReport of R9, OnAfterGetRecord of R8).
    // The call runs in a TryFunction so that the cell records whether the error came out of the call, its code, and what the stream holds afterwards.
    // Facts (BC 29.0; BC 27.5 and 28.5 in the CI run):
    //   - Every cell equals its twin (X, E and B against N).
    //   - Without an error the dropped and the used call write the same Xml; the used call returns true. C2 with a Sales Header in the Variant: both data items run (the filter reaches the Sales Header item only);
    //     with an Integer: the Integer item runs for the one filtered row. R9 runs OnPreReport, then the rows of the filtered item. R8 runs OnPreReport (fills the temporary item), the Sales Header item, then the temporary one.
    //   - An error raised inside the report (OnPreReport of R9, OnAfterGetRecord of R8) comes out of the call with the result dropped (error code Dialog, the report's own text), and nothing is written to the stream;
    //     with the result used it does not come out: the call returns false and the stream is empty.
    //   - A Variant with a record of a table that no data item of the report has (Customer for C2): dropped, the call raises ReportNoDataItem; used, it returns false; nothing is written either way.

    local procedure Outcome9(OpName: Text; V: Text) Result: Text
    var
        Verdict: Text;
    begin
        Log.Take();
        OpResult := '';
        ClearLastError();
        BindFor9(OpName);
        asserterror Dispatch9(OpName, V);
        UnbindAll9();
        if GetLastErrorText() = 'LT RIT no error' then
            Verdict := 'ok'
        else
            Verdict := 'error ' + GetLastErrorCode();
        ClearLastError();
        Result := Verdict + ' | log=' + Log.Take() + ' | ' + OpResult;
    end;

    local procedure Twin9(OpName: Text; A: Text; B: Text)
    var
        OutcomeA: Text;
        OutcomeB: Text;
    begin
        OutcomeA := Outcome9(OpName, A);
        OutcomeB := Outcome9(OpName, B);
        Observer.Observe('twin N', OutcomeA);
        Observer.Observe('declaring ' + B, OutcomeB);
        Observer.Observe('equal', Format(OutcomeA = OutcomeB));
    end;

    local procedure Dispatch9(OpName: Text; V: Text)
    begin
        Dispatch10(OpName, V);
        case OpName of
            'C2R8Drop':
                OpR8('C2', V, false, false);
            'C2R8Used':
                OpR8('C2', V, false, true);
            'C2R8IDrop':
                OpR8('C2I', V, false, false);
            'C2R8IUsed':
                OpR8('C2I', V, false, true);
            'C2R8WDrop':
                OpR8('C2W', V, false, false);
            'C2R8WUsed':
                OpR8('C2W', V, false, true);
            'R9Drop':
                OpR8('R9', V, false, false);
            'R9Used':
                OpR8('R9', V, false, true);
            'R9DropFail':
                OpR8('R9', V, true, false);
            'R9UsedFail':
                OpR8('R9', V, true, true);
            'R8Drop':
                OpR8('R8', V, false, false);
            'R8Used':
                OpR8('R8', V, false, true);
            'R8DropFail':
                OpR8('R8', V, true, false);
            'R8UsedFail':
                OpR8('R8', V, true, true);
        end;
    end;

    local procedure R8Id(Kind: Text; V: Text): Integer
    begin
        case Kind of
            'C2', 'C2I', 'C2W':
                case V of
                    'N':
                        exit(Report::"LT RIT C2 N");
                    'X':
                        exit(Report::"LT RIT C2 X");
                    'E':
                        exit(Report::"LT RIT C2 E");
                    'B':
                        exit(Report::"LT RIT C2 B");
                end;
            'R9':
                case V of
                    'N':
                        exit(Report::"LT RIT R9 N");
                    'X':
                        exit(Report::"LT RIT R9 X");
                    'E':
                        exit(Report::"LT RIT R9 E");
                    'B':
                        exit(Report::"LT RIT R9 B");
                end;
            'R8':
                case V of
                    'N':
                        exit(Report::"LT RIT R8 N");
                    'X':
                        exit(Report::"LT RIT R8 X");
                    'E':
                        exit(Report::"LT RIT R8 E");
                    'B':
                        exit(Report::"LT RIT R8 B");
                end;
        end;
    end;

    [TryFunction]
    local procedure TrySave9(ReportId: Integer; RecVar: Variant; Used: Boolean; var Bln: Boolean)
    var
        Saver: Codeunit "LT RIT R8 Saver";
    begin
        if Used then
            Bln := Saver.RunReportAndLoadUsed(ReportId, RecVar, '', Blob)
        else
            Saver.RunReportAndLoad(ReportId, RecVar, '', Blob);
    end;

    // One cell: the helper in the form of a test library over the report of the kind and the variant; the error (if any) is caught by a TryFunction.
    local procedure OpR8(Kind: Text; V: Text; Fail: Boolean; Used: Boolean)
    var
        Switch: Codeunit "LT RIT R8 Switch";
        Hdr: Record "Sales Header";
        Ri: Record Integer;
        Cu: Record Customer;
        Ok: Boolean;
        Bln: Boolean;
        ErrCode: Text;
        Raised: Text;
    begin
        SeedHdr();
        Switch.SetFail(Fail);
        Clear(Blob);
        case Kind of
            'C2', 'R8':
                begin
                    Hdr.Get(Hdr."Document Type"::Order, 'ZZLTRIT1');
                    Hdr.SetRecFilter();
                    Ok := TrySave9(R8Id(Kind, V), Hdr, Used, Bln);
                end;
            'C2I', 'R9':
                begin
                    Ri.Get(2);
                    Ri.SetRecFilter();
                    Ok := TrySave9(R8Id(Kind, V), Ri, Used, Bln);
                end;
            'C2W':
                begin
                    Cu.SetFilter("No.", 'ZZLTRITNONE');
                    Ok := TrySave9(R8Id(Kind, V), Cu, Used, Bln);
                end;
        end;
        if not Ok then begin
            ErrCode := GetLastErrorCode();
            Raised := ' own=' + Format(StrPos(GetLastErrorText(), 'LT RIT R8 boom') > 0);
        end;
        Switch.SetFail(false);
        Res('raised=' + Format(not Ok) + ' code=' + ErrCode + Raised + ' ret=' + Format(Bln) + ' written=' + Format(Blob.Length() > 0) + ' xml=' + XmlText3('R8'));
        Error('LT RIT no error');
    end;

    [Test]
    procedure R8_C2R8Drop_X_vs_N()
    begin
        Twin9('C2R8Drop', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8Drop_E_vs_N()
    begin
        Twin9('C2R8Drop', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8Drop_B_vs_N()
    begin
        Twin9('C2R8Drop', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8Used_X_vs_N()
    begin
        Twin9('C2R8Used', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8Used_E_vs_N()
    begin
        Twin9('C2R8Used', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8Used_B_vs_N()
    begin
        Twin9('C2R8Used', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 2;rec 1 No;tmp 2;fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=1 C:LocCol=2 C:ArrCol=L1 C:BoolCol=False C:FmtCol=001 C:GlobCol=100 ( D:LT_RIT_F_T8 C:TmpId=2 C:TmpBlob=YmxvYjI= C:OuterNum=1 ) D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8IDrop_X_vs_N()
    begin
        Twin9('C2R8IDrop', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8IDrop_E_vs_N()
    begin
        Twin9('C2R8IDrop', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8IDrop_B_vs_N()
    begin
        Twin9('C2R8IDrop', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=No written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8IUsed_X_vs_N()
    begin
        Twin9('C2R8IUsed', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring X', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8IUsed_E_vs_N()
    begin
        Twin9('C2R8IUsed', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring E', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8IUsed_B_vs_N()
    begin
        Twin9('C2R8IUsed', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('declaring B', 'ok | log=fill 4;rec 2 Yes;tmp 4;hdr ZZLTRIT1 Name|Street 1 6; | raised=No code= ret=Yes written=Yes xml=[ L:NumCaption=NumCap L:LocColCaption=Doubled L:Lbl1=Label 1 L:Lbl2=Label 2 L:Lbl3=Label 3 L:Lbl4=Label 4 L:Lbl5=Label 5 L:Lbl6=Label 6 L:Lbl7=Label 7 L:Lbl8=Label 8 L:Lbl9=Label 9 L:Lbl10=Label 10 L:Lbl11=Label 11 L:Lbl12=Label 12 L:Lbl13=Label 13 L:LblPlace=Total {0} ] ( D:Row C:Num=2 C:LocCol=4 C:ArrCol=L2 C:BoolCol=True C:FmtCol=002 C:GlobCol=200 ( D:LT_RIT_F_T8 C:TmpId=4 C:TmpBlob=YmxvYjQ= C:OuterNum=2 ) D:Hdr C:HdrNo=ZZLTRIT1 C:HdrType=1 C:HdrTypeText=Order C:HdrAddr1=Name C:HdrAddr2=Street 1 C:HdrFee=0 C:HdrBlobLen=6 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8WDrop_X_vs_N()
    begin
        Twin9('C2R8WDrop', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | raised=Yes code=ReportNoDataItem own=No ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log= | raised=Yes code=ReportNoDataItem own=No ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8WDrop_E_vs_N()
    begin
        Twin9('C2R8WDrop', 'N', 'E');
        Observer.Expect('twin N', 'ok | log= | raised=Yes code=ReportNoDataItem own=No ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log= | raised=Yes code=ReportNoDataItem own=No ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8WDrop_B_vs_N()
    begin
        Twin9('C2R8WDrop', 'N', 'B');
        Observer.Expect('twin N', 'ok | log= | raised=Yes code=ReportNoDataItem own=No ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log= | raised=Yes code=ReportNoDataItem own=No ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8WUsed_X_vs_N()
    begin
        Twin9('C2R8WUsed', 'N', 'X');
        Observer.Expect('twin N', 'ok | log= | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log= | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8WUsed_E_vs_N()
    begin
        Twin9('C2R8WUsed', 'N', 'E');
        Observer.Expect('twin N', 'ok | log= | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log= | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_C2R8WUsed_B_vs_N()
    begin
        Twin9('C2R8WUsed', 'N', 'B');
        Observer.Expect('twin N', 'ok | log= | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log= | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9Drop_X_vs_N()
    begin
        Twin9('R9Drop', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 2; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9Drop_E_vs_N()
    begin
        Twin9('R9Drop', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 2; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9Drop_B_vs_N()
    begin
        Twin9('R9Drop', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 2; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9Used_X_vs_N()
    begin
        Twin9('R9Used', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 2; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9Used_E_vs_N()
    begin
        Twin9('R9Used', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 2; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9Used_B_vs_N()
    begin
        Twin9('R9Used', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 2; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 2; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9DropFail_X_vs_N()
    begin
        Twin9('R9DropFail', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9DropFail_E_vs_N()
    begin
        Twin9('R9DropFail', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9DropFail_B_vs_N()
    begin
        Twin9('R9DropFail', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9UsedFail_X_vs_N()
    begin
        Twin9('R9UsedFail', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9UsedFail_E_vs_N()
    begin
        Twin9('R9UsedFail', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R9UsedFail_B_vs_N()
    begin
        Twin9('R9UsedFail', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8Drop_X_vs_N()
    begin
        Twin9('R8Drop', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=No written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=No written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8Drop_E_vs_N()
    begin
        Twin9('R8Drop', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=No written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=No written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8Drop_B_vs_N()
    begin
        Twin9('R8Drop', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=No written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=No written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8Used_X_vs_N()
    begin
        Twin9('R8Used', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=Yes written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=Yes written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8Used_E_vs_N()
    begin
        Twin9('R8Used', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=Yes written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=Yes written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8Used_B_vs_N()
    begin
        Twin9('R8Used', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=Yes written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;hdr ZZLTRIT1;line 1;line 2; | raised=No code= ret=Yes written=Yes xml=( D:Hdr C:HdrNo=ZZLTRIT1 C:HdrText=D2 D:Lines C:LineId=1 D:Lines C:LineId=2 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8DropFail_X_vs_N()
    begin
        Twin9('R8DropFail', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre;hdr ZZLTRIT1; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8DropFail_E_vs_N()
    begin
        Twin9('R8DropFail', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre;hdr ZZLTRIT1; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8DropFail_B_vs_N()
    begin
        Twin9('R8DropFail', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre;hdr ZZLTRIT1; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8UsedFail_X_vs_N()
    begin
        Twin9('R8UsedFail', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre;hdr ZZLTRIT1; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8UsedFail_E_vs_N()
    begin
        Twin9('R8UsedFail', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre;hdr ZZLTRIT1; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R8_R8UsedFail_B_vs_N()
    begin
        Twin9('R8UsedFail', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;hdr ZZLTRIT1; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre;hdr ZZLTRIT1; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    // ---- Round 9: SaveAs to Xml without a RecordRef (the empty Variant of the helper) over R9 with the error raised in OnPreReport, result used or dropped; a subscriber of the test app to
    // OnAfterSubstituteReport that leaves the id unchanged (it only logs, or it assigns the id it was given); a subscriber of the test app to the events that the start raises (it only logs).
    // The subscribers are manual: a cell binds one with BindSubscription for its own call and unbinds it after, so that no other test sees it.
    // Facts (BC 29.0; BC 27.5 and 28.5 in the CI run): every cell equals its twin (X, E and B against N).
    //   - SaveAs without a RecordRef over R9: no error: dropped and used write the same Xml (all three rows), the used call returns true. With the error raised in OnPreReport the dropped call raises it
    //     (code Dialog, the report's own text), nothing is written and OnAfterGetRecord does not run; the used call raises nothing, returns false and writes nothing.
    //   - OnAfterSubstituteReport is raised by Report.Run(Id, false) (RunMode Normal) and by SaveAs (RunMode SaveAs), before OnPreReport; NewReportId is 0 when it arrives and no RecordRef is open (Number 0).
    //     A subscriber that only logs, and one that assigns the id it was given, leave the run and the Xml as without a subscriber.
    //   - Events the static start raises, in order (Report.Run): OnSelectReportLayoutCode, OnAfterHasCustomLayout, OnAfterGetPrinterName, OnAfterGetPaperTrayForReport, OnAfterSetupPrinters, OnGetFilename,
    //     then the report (OnPreReport and the rows), then OnAfterDocumentReady and OnAfterDocumentDownload. SaveAs to Xml raises only OnAfterDocumentReady, after the report.
    //     OnAfterIntermediateDocumentReady, OnAfterDocumentPrintReady, OnAfterSelectReportLayoutUI, OnCustomDocumentMergerEx and OnFetchReportLayoutByCode are not raised by either.

    var
        SubLog9: Codeunit "LT RIT R9 SubLog";
        SubSame9: Codeunit "LT RIT R9 SubSame";
        EvLog9: Codeunit "LT RIT R9 EvLog";

    local procedure BindFor9(OpName: Text)
    begin
        case OpName of
            'SLRun', 'SLSave':
                BindSubscription(SubLog9);
            'SSRun', 'SSSave':
                BindSubscription(SubSame9);
            'ERun', 'ESave':
                BindSubscription(EvLog9);
        end;
    end;

    local procedure UnbindAll9()
    begin
        UnbindSubscription(SubLog9);
        UnbindSubscription(SubSame9);
        UnbindSubscription(EvLog9);
    end;

    [TryFunction]
    local procedure TrySaveNoRecord9(ReportId: Integer; Used: Boolean; var Bln: Boolean)
    var
        Saver: Codeunit "LT RIT R8 Saver";
        NoRecord: Variant;
    begin
        if Used then
            Bln := Saver.RunReportAndLoadUsed(ReportId, NoRecord, '', Blob)
        else
            Saver.RunReportAndLoad(ReportId, NoRecord, '', Blob);
    end;

    [TryFunction]
    local procedure TryRun9(ReportId: Integer)
    begin
        Report.Run(ReportId, false);
    end;

    local procedure OpNoRecord9(V: Text; Fail: Boolean; Used: Boolean)
    var
        Switch: Codeunit "LT RIT R8 Switch";
        Ok: Boolean;
        Bln: Boolean;
        ErrCode: Text;
        Raised: Text;
    begin
        Switch.SetFail(Fail);
        Clear(Blob);
        Ok := TrySaveNoRecord9(R8Id('R9', V), Used, Bln);
        if not Ok then begin
            ErrCode := GetLastErrorCode();
            Raised := ' own=' + Format(StrPos(GetLastErrorText(), 'LT RIT R8 boom') > 0);
        end;
        Switch.SetFail(false);
        Res('raised=' + Format(not Ok) + ' code=' + ErrCode + Raised + ' ret=' + Format(Bln) + ' written=' + Format(Blob.Length() > 0) + ' xml=' + XmlText3('R8'));
        Error('LT RIT no error');
    end;

    local procedure OpRun9(V: Text)
    var
        Ok: Boolean;
        ErrCode: Text;
    begin
        Ok := TryRun9(R8Id('R9', V));
        if not Ok then
            ErrCode := GetLastErrorCode();
        Res('raised=' + Format(not Ok) + ' code=' + ErrCode);
        Error('LT RIT no error');
    end;

    local procedure Dispatch10(OpName: Text; V: Text)
    begin
        case OpName of
            'R9NRDrop':
                OpNoRecord9(V, false, false);
            'R9NRUsed':
                OpNoRecord9(V, false, true);
            'R9NRDropFail':
                OpNoRecord9(V, true, false);
            'R9NRUsedFail':
                OpNoRecord9(V, true, true);
            'R9Run', 'SLRun', 'SSRun', 'ERun':
                OpRun9(V);
            'SLSave', 'SSSave', 'ESave':
                OpNoRecord9(V, false, false);
        end;
    end;

    [Test]
    procedure R9_R9NRDrop_X_vs_N()
    begin
        Twin9('R9NRDrop', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRDrop_E_vs_N()
    begin
        Twin9('R9NRDrop', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRDrop_B_vs_N()
    begin
        Twin9('R9NRDrop', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRUsed_X_vs_N()
    begin
        Twin9('R9NRUsed', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRUsed_E_vs_N()
    begin
        Twin9('R9NRUsed', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRUsed_B_vs_N()
    begin
        Twin9('R9NRUsed', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code= ret=Yes written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRDropFail_X_vs_N()
    begin
        Twin9('R9NRDropFail', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRDropFail_E_vs_N()
    begin
        Twin9('R9NRDropFail', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRDropFail_B_vs_N()
    begin
        Twin9('R9NRDropFail', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre; | raised=Yes code=Dialog own=Yes ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRUsedFail_X_vs_N()
    begin
        Twin9('R9NRUsedFail', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring X', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRUsedFail_E_vs_N()
    begin
        Twin9('R9NRUsedFail', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring E', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9NRUsedFail_B_vs_N()
    begin
        Twin9('R9NRUsedFail', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('declaring B', 'ok | log=pre; | raised=No code= ret=No written=No xml=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9Run_X_vs_N()
    begin
        Twin9('R9Run', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9Run_E_vs_N()
    begin
        Twin9('R9Run', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_R9Run_B_vs_N()
    begin
        Twin9('R9Run', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SLRun_X_vs_N()
    begin
        Twin9('SLRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=subst mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring X', 'ok | log=subst mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SLRun_E_vs_N()
    begin
        Twin9('SLRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=subst mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring E', 'ok | log=subst mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SLRun_B_vs_N()
    begin
        Twin9('SLRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=subst mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring B', 'ok | log=subst mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SLSave_X_vs_N()
    begin
        Twin9('SLSave', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=subst mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=subst mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SLSave_E_vs_N()
    begin
        Twin9('SLSave', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=subst mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=subst mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SLSave_B_vs_N()
    begin
        Twin9('SLSave', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=subst mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=subst mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SSRun_X_vs_N()
    begin
        Twin9('SSRun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=subst assign mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring X', 'ok | log=subst assign mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SSRun_E_vs_N()
    begin
        Twin9('SSRun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=subst assign mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring E', 'ok | log=subst assign mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SSRun_B_vs_N()
    begin
        Twin9('SSRun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=subst assign mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('declaring B', 'ok | log=subst assign mode=Normal same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SSSave_X_vs_N()
    begin
        Twin9('SSSave', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=subst assign mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=subst assign mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SSSave_E_vs_N()
    begin
        Twin9('SSSave', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=subst assign mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=subst assign mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_SSSave_B_vs_N()
    begin
        Twin9('SSSave', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=subst assign mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=subst assign mode=SaveAs same=No rec=0;pre;rec 1;rec 2;rec 3; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_ERun_X_vs_N()
    begin
        Twin9('ERun', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=event OnSelectReportLayoutCode;event OnAfterHasCustomLayout;event OnAfterGetPrinterName;event OnAfterGetPaperTrayForReport;event OnAfterSetupPrinters;event OnGetFilename;pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady;event OnAfterDocumentDownload; | raised=No code=');
        Observer.Expect('declaring X', 'ok | log=event OnSelectReportLayoutCode;event OnAfterHasCustomLayout;event OnAfterGetPrinterName;event OnAfterGetPaperTrayForReport;event OnAfterSetupPrinters;event OnGetFilename;pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady;event OnAfterDocumentDownload; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_ERun_E_vs_N()
    begin
        Twin9('ERun', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=event OnSelectReportLayoutCode;event OnAfterHasCustomLayout;event OnAfterGetPrinterName;event OnAfterGetPaperTrayForReport;event OnAfterSetupPrinters;event OnGetFilename;pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady;event OnAfterDocumentDownload; | raised=No code=');
        Observer.Expect('declaring E', 'ok | log=event OnSelectReportLayoutCode;event OnAfterHasCustomLayout;event OnAfterGetPrinterName;event OnAfterGetPaperTrayForReport;event OnAfterSetupPrinters;event OnGetFilename;pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady;event OnAfterDocumentDownload; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_ERun_B_vs_N()
    begin
        Twin9('ERun', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=event OnSelectReportLayoutCode;event OnAfterHasCustomLayout;event OnAfterGetPrinterName;event OnAfterGetPaperTrayForReport;event OnAfterSetupPrinters;event OnGetFilename;pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady;event OnAfterDocumentDownload; | raised=No code=');
        Observer.Expect('declaring B', 'ok | log=event OnSelectReportLayoutCode;event OnAfterHasCustomLayout;event OnAfterGetPrinterName;event OnAfterGetPaperTrayForReport;event OnAfterSetupPrinters;event OnGetFilename;pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady;event OnAfterDocumentDownload; | raised=No code=');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_ESave_X_vs_N()
    begin
        Twin9('ESave', 'N', 'X');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring X', 'ok | log=pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_ESave_E_vs_N()
    begin
        Twin9('ESave', 'N', 'E');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring E', 'ok | log=pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure R9_ESave_B_vs_N()
    begin
        Twin9('ESave', 'N', 'B');
        Observer.Expect('twin N', 'ok | log=pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
        Observer.Expect('declaring B', 'ok | log=pre;rec 1;rec 2;rec 3;event OnAfterDocumentReady; | raised=No code= ret=No written=Yes xml=( D:Row C:Num=1 D:Row C:Num=2 D:Row C:Num=3 ) ');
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

// local object: the table that the report codeunit calls write
table 64172 "LT RIT F Tab"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: helper that the report triggers and columns call
codeunit 64173 "LT RIT F Helper"
{
    procedure Work(N: Integer)
    var
        Tab: Record "LT RIT F Tab";
        Log: Codeunit "LT RIT Log";
    begin
        Tab.Id := N;
        Tab.Insert();
        Log.Add('helper ' + Format(N));
    end;

    procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;
}

// local object: permission set with Execute on the log codeunit and on the four main reports
permissionset 64174 "LT RIT F Exec"
{
    Assignable = true;
    Permissions =
        codeunit "LT RIT Log" = X,
        report "LT RIT Main N" = X,
        report "LT RIT Main X" = X,
        report "LT RIT Main E" = X,
        report "LT RIT Main B" = X,
        report "LT RIT FROE N" = X,
        report "LT RIT FROE X" = X,
        report "LT RIT FROE E" = X,
        report "LT RIT FROE B" = X,
        report "LT RIT FRRE N" = X,
        report "LT RIT FRRE X" = X,
        report "LT RIT FRRE E" = X,
        report "LT RIT FRRE B" = X,
        report "LT RIT FFOE N" = X,
        report "LT RIT FFOE X" = X,
        report "LT RIT FFOE E" = X,
        report "LT RIT FFOE B" = X,
        report "LT RIT FFRE N" = X,
        report "LT RIT FFRE X" = X,
        report "LT RIT FFRE E" = X,
        report "LT RIT FFRE B" = X;
}

// local object: permission set with Execute on the log codeunit only
permissionset 64175 "LT RIT F NoExec"
{
    Assignable = true;
    Permissions =
        codeunit "LT RIT Log" = X;
}

// local object: report: no OnInitReport; twin without Inherent properties
report 64176 "LT RIT FIA N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64176.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: no OnInitReport; InherentPermissions = X
report 64177 "LT RIT FIA X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64177.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: no OnInitReport; InherentEntitlements = X
report 64178 "LT RIT FIA E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64178.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: no OnInitReport; both properties
report 64179 "LT RIT FIA B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64179.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: empty OnInitReport; twin without Inherent properties
report 64180 "LT RIT FIM N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64180.rdlc';
        }
    }

    trigger OnInitReport()
    begin
    end;

    trigger OnPreReport()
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

// local object: report: empty OnInitReport; InherentPermissions = X
report 64181 "LT RIT FIM X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64181.rdlc';
        }
    }

    trigger OnInitReport()
    begin
    end;

    trigger OnPreReport()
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

// local object: report: empty OnInitReport; InherentEntitlements = X
report 64182 "LT RIT FIM E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64182.rdlc';
        }
    }

    trigger OnInitReport()
    begin
    end;

    trigger OnPreReport()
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

// local object: report: empty OnInitReport; both properties
report 64183 "LT RIT FIM B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64183.rdlc';
        }
    }

    trigger OnInitReport()
    begin
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs; twin without Inherent properties
report 64184 "LT RIT FIL N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64184.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs; InherentPermissions = X
report 64185 "LT RIT FIL X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64185.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs; InherentEntitlements = X
report 64186 "LT RIT FIL E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64186.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs; both properties
report 64187 "LT RIT FIL B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64187.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs and calls CurrReport.Quit; twin without Inherent properties
report 64188 "LT RIT FIQ N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64188.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
        CurrReport.Quit();
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs and calls CurrReport.Quit; InherentPermissions = X
report 64189 "LT RIT FIQ X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64189.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
        CurrReport.Quit();
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs and calls CurrReport.Quit; InherentEntitlements = X
report 64190 "LT RIT FIQ E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64190.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
        CurrReport.Quit();
    end;

    trigger OnPreReport()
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

// local object: report: OnInitReport logs and calls CurrReport.Quit; both properties
report 64191 "LT RIT FIQ B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64191.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
        CurrReport.Quit();
    end;

    trigger OnPreReport()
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

// local object: report: OnPreReport and OnPostReport call a codeunit that writes another table; twin without Inherent properties
report 64192 "LT RIT FCU N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64192.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: OnPreReport and OnPostReport call a codeunit that writes another table; InherentPermissions = X
report 64193 "LT RIT FCU X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64193.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: OnPreReport and OnPostReport call a codeunit that writes another table; InherentEntitlements = X
report 64194 "LT RIT FCU E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64194.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: OnPreReport and OnPostReport call a codeunit that writes another table; both properties
report 64195 "LT RIT FCU B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64195.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: OnPreDataItem sets a filter; twin without Inherent properties
report 64196 "LT RIT FDP N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 3);
                Log.Add('predi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64196.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: OnPreDataItem sets a filter; InherentPermissions = X
report 64197 "LT RIT FDP X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 3);
                Log.Add('predi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64197.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: OnPreDataItem sets a filter; InherentEntitlements = X
report 64198 "LT RIT FDP E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 3);
                Log.Add('predi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64198.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: OnPreDataItem sets a filter; both properties
report 64199 "LT RIT FDP B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 3);
                Log.Add('predi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64199.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: OnAfterGetRecord skips and computes a global; twin without Inherent properties
report 64204 "LT RIT FDG N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(TotalCol; Total) { }

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64204.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Total: Integer;
}

// local object: report: OnAfterGetRecord skips and computes a global; InherentPermissions = X
report 64205 "LT RIT FDG X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(TotalCol; Total) { }

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64205.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Total: Integer;
}

// local object: report: OnAfterGetRecord skips and computes a global; InherentEntitlements = X
report 64206 "LT RIT FDG E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(TotalCol; Total) { }

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64206.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Total: Integer;
}

// local object: report: OnAfterGetRecord skips and computes a global; both properties
report 64207 "LT RIT FDG B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(TotalCol; Total) { }

            trigger OnAfterGetRecord()
            begin
                if Number = 2 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64207.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Total: Integer;
}

// local object: report: OnPostDataItem logs; twin without Inherent properties
report 64208 "LT RIT FDD N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64208.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: OnPostDataItem logs; InherentPermissions = X
report 64209 "LT RIT FDD X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64209.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: OnPostDataItem logs; InherentEntitlements = X
report 64267 "LT RIT FDD E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64267.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: OnPostDataItem logs; both properties
report 64268 "LT RIT FDD B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64268.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: nested data item with DataItemLink; twin without Inherent properties
report 64269 "LT RIT FND N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(Num; Number) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Log.Add('out ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64269.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: nested data item with DataItemLink; InherentPermissions = X
report 64270 "LT RIT FND X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(Num; Number) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Log.Add('out ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64270.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: nested data item with DataItemLink; InherentEntitlements = X
report 64271 "LT RIT FND E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(Num; Number) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Log.Add('out ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64271.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: nested data item with DataItemLink; both properties
report 64272 "LT RIT FND B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(Num; Number) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Log.Add('out ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64272.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: columns: a field, an expression and a codeunit result; twin without Inherent properties
report 64273 "LT RIT FCO N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(CompCol; Comp) { }
            column(DblCol; Dbl) { }
            column(LitCol; 'LIT') { }

            trigger OnAfterGetRecord()
            begin
                Comp := Number * 10;
                Dbl := Helper.Twice(Number);
                Log.Add('rec ' + Format(Number) + ' ' + Format(Comp) + ' ' + Format(Dbl));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64273.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Comp: Integer;
        Dbl: Integer;
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: columns: a field, an expression and a codeunit result; InherentPermissions = X
report 64274 "LT RIT FCO X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(CompCol; Comp) { }
            column(DblCol; Dbl) { }
            column(LitCol; 'LIT') { }

            trigger OnAfterGetRecord()
            begin
                Comp := Number * 10;
                Dbl := Helper.Twice(Number);
                Log.Add('rec ' + Format(Number) + ' ' + Format(Comp) + ' ' + Format(Dbl));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64274.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Comp: Integer;
        Dbl: Integer;
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: columns: a field, an expression and a codeunit result; InherentEntitlements = X
report 64275 "LT RIT FCO E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(CompCol; Comp) { }
            column(DblCol; Dbl) { }
            column(LitCol; 'LIT') { }

            trigger OnAfterGetRecord()
            begin
                Comp := Number * 10;
                Dbl := Helper.Twice(Number);
                Log.Add('rec ' + Format(Number) + ' ' + Format(Comp) + ' ' + Format(Dbl));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64275.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Comp: Integer;
        Dbl: Integer;
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: columns: a field, an expression and a codeunit result; both properties
report 64276 "LT RIT FCO B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(CompCol; Comp) { }
            column(DblCol; Dbl) { }
            column(LitCol; 'LIT') { }

            trigger OnAfterGetRecord()
            begin
                Comp := Number * 10;
                Dbl := Helper.Twice(Number);
                Log.Add('rec ' + Format(Number) + ' ' + Format(Comp) + ' ' + Format(Dbl));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64276.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Comp: Integer;
        Dbl: Integer;
        Helper: Codeunit "LT RIT F Helper";
}

// local object: report: request page with OnOpenPage and two fields; twin without Inherent properties
report 64277 "LT RIT FRP N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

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
                field(ReqA; ReqA) { ApplicationArea = All; Caption = 'A'; }
                field(ReqB; ReqB) { ApplicationArea = All; Caption = 'B'; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'OPEN';
            ReqB := 'B0';
        end;
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64277.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqA + ',' + ReqB);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        ReqA: Text[30];
        ReqB: Text[30];
}

// local object: report: request page with OnOpenPage and two fields; InherentPermissions = X
report 64278 "LT RIT FRP X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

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
                field(ReqA; ReqA) { ApplicationArea = All; Caption = 'A'; }
                field(ReqB; ReqB) { ApplicationArea = All; Caption = 'B'; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'OPEN';
            ReqB := 'B0';
        end;
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64278.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqA + ',' + ReqB);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        ReqA: Text[30];
        ReqB: Text[30];
}

// local object: report: request page with OnOpenPage and two fields; InherentEntitlements = X
report 64279 "LT RIT FRP E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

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
                field(ReqA; ReqA) { ApplicationArea = All; Caption = 'A'; }
                field(ReqB; ReqB) { ApplicationArea = All; Caption = 'B'; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'OPEN';
            ReqB := 'B0';
        end;
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64279.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqA + ',' + ReqB);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        ReqA: Text[30];
        ReqB: Text[30];
}

// local object: report: request page with OnOpenPage and two fields; both properties
report 64280 "LT RIT FRP B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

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
                field(ReqA; ReqA) { ApplicationArea = All; Caption = 'A'; }
                field(ReqB; ReqB) { ApplicationArea = All; Caption = 'B'; }
            }
        }

        trigger OnOpenPage()
        begin
            ReqA := 'OPEN';
            ReqB := 'B0';
        end;
    }

    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64280.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ReqA + ',' + ReqB);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        ReqA: Text[30];
        ReqB: Text[30];
}

// local object: base report: reportextension with its own OnPreReport and an added column; twin without Inherent properties
report 64281 "LT RIT FRX N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64281.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: base report: reportextension with its own OnPreReport and an added column; InherentPermissions = X
report 64282 "LT RIT FRX X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64282.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: base report: reportextension with its own OnPreReport and an added column; InherentEntitlements = X
report 64283 "LT RIT FRX E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64283.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: base report: reportextension with its own OnPreReport and an added column; both properties
report 64284 "LT RIT FRX B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64284.rdlc';
        }
    }

    trigger OnPreReport()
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

// local object: report: several features combined; twin without Inherent properties
report 64285 "LT RIT FCB N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 4));
            column(Num; Number) { }
            column(TotalCol; Total) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 4);
                Log.Add('predi');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                if Number = 3 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64285.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
        Total: Integer;
}

// local object: report: several features combined; InherentPermissions = X
report 64286 "LT RIT FCB X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 4));
            column(Num; Number) { }
            column(TotalCol; Total) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 4);
                Log.Add('predi');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                if Number = 3 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64286.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
        Total: Integer;
}

// local object: report: several features combined; InherentEntitlements = X
report 64287 "LT RIT FCB E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 4));
            column(Num; Number) { }
            column(TotalCol; Total) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 4);
                Log.Add('predi');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                if Number = 3 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64287.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
        Total: Integer;
}

// local object: report: several features combined; both properties
report 64288 "LT RIT FCB B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 4));
            column(Num; Number) { }
            column(TotalCol; Total) { }


            dataitem(Inner; Integer)
            {
                DataItemLink = Number = field(Number);
                column(InNum; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('in ' + Format(Number));
                end;
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 2, 4);
                Log.Add('predi');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;

            trigger OnAfterGetRecord()
            begin
                if Number = 3 then
                    CurrReport.Skip();
                Total += Number;
                Log.Add('rec ' + Format(Number) + ' total ' + Format(Total));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64288.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Helper.Work(1);
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Helper.Work(2);
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Helper: Codeunit "LT RIT F Helper";
        Total: Integer;
}

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64293 "LT RIT FROF N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64293.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64294 "LT RIT FROF X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64294.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64295 "LT RIT FROF E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64295.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64296 "LT RIT FROF B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64296.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64297 "LT RIT FROE N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64297.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64298 "LT RIT FROE X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64298.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64299 "LT RIT FROE E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64299.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64304 "LT RIT FROE B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64304.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64305 "LT RIT FRON N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64305.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64306 "LT RIT FRON X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64306.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64307 "LT RIT FRON E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64307.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64308 "LT RIT FRON B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64308.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64309 "LT RIT FRRF N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64309.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64310 "LT RIT FRRF X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64310.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64311 "LT RIT FRRF E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64311.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64312 "LT RIT FRRF B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64312.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64313 "LT RIT FRRE N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64313.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64314 "LT RIT FRRE X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64314.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64315 "LT RIT FRRE E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64315.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64316 "LT RIT FRRE B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64316.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64317 "LT RIT FRRN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64317.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64318 "LT RIT FRRN X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64318.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64319 "LT RIT FRRN E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64319.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64320 "LT RIT FRRN B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64320.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64321 "LT RIT FFOF N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64321.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64322 "LT RIT FFOF X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64322.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64323 "LT RIT FFOF E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64323.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64324 "LT RIT FFOF B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64324.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64325 "LT RIT FFOE N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64325.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64326 "LT RIT FFOE X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64326.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64327 "LT RIT FFOE E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64327.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64328 "LT RIT FFOE B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64328.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64329 "LT RIT FFON N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64329.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64330 "LT RIT FFON X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64330.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64331 "LT RIT FFON E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64331.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64332 "LT RIT FFON B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64332.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64333 "LT RIT FFRF N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64333.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64334 "LT RIT FFRF X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64334.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64335 "LT RIT FFRF E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64335.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64336 "LT RIT FFRF B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64336.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64337 "LT RIT FFRE N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64337.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64338 "LT RIT FFRE X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64338.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64339 "LT RIT FFRE E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64339.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64340 "LT RIT FFRE B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64340.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; twin without Inherent properties
report 64341 "LT RIT FFRN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64341.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentPermissions = X
report 64342 "LT RIT FFRN X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64342.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; InherentEntitlements = X
report 64343 "LT RIT FFRN E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64343.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: report of one cell: R retained variable or F second variable of a loaded report, O ObjectId or R Run, F free, E Execute or N no Execute; OnInitReport logs; both properties
report 64344 "LT RIT FFRN B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64344.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: reportextension of the base report LT RIT FRX N: its own OnPreReport and an added column
reportextension 64289 "LT RIT FRX Ext N" extends "LT RIT FRX N"
{
    dataset
    {
        add(Row)
        {
            column(ExtCol; ExtVar) { }
        }
    }

    trigger OnPreReport()
    begin
        ExtVar := 'EXT';
        Log.Add('ext pre');
    end;

    var
        ExtVar: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: reportextension of the base report LT RIT FRX X: its own OnPreReport and an added column
reportextension 64290 "LT RIT FRX Ext X" extends "LT RIT FRX X"
{
    dataset
    {
        add(Row)
        {
            column(ExtCol; ExtVar) { }
        }
    }

    trigger OnPreReport()
    begin
        ExtVar := 'EXT';
        Log.Add('ext pre');
    end;

    var
        ExtVar: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: reportextension of the base report LT RIT FRX E: its own OnPreReport and an added column
reportextension 64291 "LT RIT FRX Ext E" extends "LT RIT FRX E"
{
    dataset
    {
        add(Row)
        {
            column(ExtCol; ExtVar) { }
        }
    }

    trigger OnPreReport()
    begin
        ExtVar := 'EXT';
        Log.Add('ext pre');
    end;

    var
        ExtVar: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: reportextension of the base report LT RIT FRX B: its own OnPreReport and an added column
reportextension 64292 "LT RIT FRX Ext B" extends "LT RIT FRX B"
{
    dataset
    {
        add(Row)
        {
            column(ExtCol; ExtVar) { }
        }
    }

    trigger OnPreReport()
    begin
        ExtVar := 'EXT';
        Log.Add('ext pre');
    end;

    var
        ExtVar: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: permission set with Execute on the log codeunit and on the unused reports of the first-load cells under Execute
permissionset 64345 "LT RIT F Exec First"
{
    Assignable = true;
    Permissions =
        codeunit "LT RIT Log" = X,
        report "LT RIT FUOE N" = X,
        report "LT RIT FUOE X" = X,
        report "LT RIT FUOE E" = X,
        report "LT RIT FUOE B" = X,
        report "LT RIT FURE N" = X,
        report "LT RIT FURE X" = X,
        report "LT RIT FURE E" = X,
        report "LT RIT FURE B" = X,
        report "LT RIT FUSE N" = X,
        report "LT RIT FUSE X" = X,
        report "LT RIT FUSE E" = X,
        report "LT RIT FUSE B" = X;
}

// local object: report: unused report of one first-load cell: ObjectId on a variable; twin without Inherent properties
report 64346 "LT RIT FUOE N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64346.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: ObjectId on a variable; InherentPermissions = X
report 64347 "LT RIT FUOE X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64347.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: ObjectId on a variable; InherentEntitlements = X
report 64348 "LT RIT FUOE E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64348.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: ObjectId on a variable; both properties
report 64349 "LT RIT FUOE B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64349.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: ObjectId on a variable; twin without Inherent properties
report 64350 "LT RIT FUON N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64350.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: ObjectId on a variable; InherentPermissions = X
report 64351 "LT RIT FUON X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64351.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: ObjectId on a variable; InherentEntitlements = X
report 64352 "LT RIT FUON E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64352.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: ObjectId on a variable; both properties
report 64353 "LT RIT FUON B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64353.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; twin without Inherent properties
report 64354 "LT RIT FURE N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64354.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; InherentPermissions = X
report 64355 "LT RIT FURE X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64355.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; InherentEntitlements = X
report 64356 "LT RIT FURE E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64356.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; both properties
report 64357 "LT RIT FURE B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64357.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; twin without Inherent properties
report 64358 "LT RIT FURN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64358.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; InherentPermissions = X
report 64359 "LT RIT FURN X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64359.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; InherentEntitlements = X
report 64360 "LT RIT FURN E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64360.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: Run on a variable; both properties
report 64361 "LT RIT FURN B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64361.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); twin without Inherent properties
report 64362 "LT RIT FUSE N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64362.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); InherentPermissions = X
report 64363 "LT RIT FUSE X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64363.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); InherentEntitlements = X
report 64364 "LT RIT FUSE E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64364.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); both properties
report 64365 "LT RIT FUSE B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64365.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); twin without Inherent properties
report 64366 "LT RIT FUSN N"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64366.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); InherentPermissions = X
report 64367 "LT RIT FUSN X"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64367.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); InherentEntitlements = X
report 64368 "LT RIT FUSN E"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64368.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: report: unused report of one first-load cell: static Report.Run(Id, false); both properties
report 64369 "LT RIT FUSN B"
{
    UsageCategory = None;
    DefaultRenderingLayout = LtRitRdlc;
    UseRequestPage = false;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }
    rendering
    {
        layout(LtRitRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitF64369.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: helper codeunit that calls SaveAs with a report id, as a test library does
codeunit 64370 "LT RIT F Saver"
{
    procedure SaveXml(ReportId: Integer; var Out: OutStream; WithRef: Boolean): Boolean
    var
        Ref: RecordRef;
    begin
        if WithRef then begin
            Ref.Open(Database::Integer);
            Ref.Field(1).SetRange(2);
            exit(Report.SaveAs(ReportId, '', ReportFormat::Xml, Out, Ref));
        end;
        exit(Report.SaveAs(ReportId, '', ReportFormat::Xml, Out));
    end;
}

// local object: ProcessingOnly, no data item, local procedures in OnPreReport and OnPostReport (one writes a table), Permissions property, request page without trigger; twin without Inherent properties
report 64371 "LT RIT P1 N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIT F Tab" = rimd;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Store();
    end;

    local procedure Prepare()
    begin
        Log.Add('prep ' + ReqNote);
    end;

    local procedure Store()
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 5;
        Tab.Insert();
        Log.Add('store');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, no data item, local procedures in OnPreReport and OnPostReport (one writes a table), Permissions property, request page without trigger; InherentPermissions = X
report 64372 "LT RIT P1 X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    Permissions = tabledata "LT RIT F Tab" = rimd;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Store();
    end;

    local procedure Prepare()
    begin
        Log.Add('prep ' + ReqNote);
    end;

    local procedure Store()
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 5;
        Tab.Insert();
        Log.Add('store');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, no data item, local procedures in OnPreReport and OnPostReport (one writes a table), Permissions property, request page without trigger; InherentEntitlements = X
report 64373 "LT RIT P1 E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT F Tab" = rimd;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Store();
    end;

    local procedure Prepare()
    begin
        Log.Add('prep ' + ReqNote);
    end;

    local procedure Store()
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 5;
        Tab.Insert();
        Log.Add('store');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, no data item, local procedures in OnPreReport and OnPostReport (one writes a table), Permissions property, request page without trigger; both properties
report 64374 "LT RIT P1 B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT F Tab" = rimd;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Store();
    end;

    local procedure Prepare()
    begin
        Log.Add('prep ' + ReqNote);
    end;

    local procedure Store()
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 5;
        Tab.Insert();
        Log.Add('store');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, public procedure sets a global before UseRequestPage(false) and Run; twin without Inherent properties
report 64375 "LT RIT P2 N"
{
    UsageCategory = None;
    ProcessingOnly = true;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    var
        Gl: Text;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, public procedure sets a global before UseRequestPage(false) and Run; InherentPermissions = X
report 64376 "LT RIT P2 X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    var
        Gl: Text;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, public procedure sets a global before UseRequestPage(false) and Run; InherentEntitlements = X
report 64377 "LT RIT P2 E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    var
        Gl: Text;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, public procedure sets a global before UseRequestPage(false) and Run; both properties
report 64378 "LT RIT P2 B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Gl);
    end;

    procedure SetGlobal(NewValue: Text)
    begin
        Gl := NewValue;
    end;

    var
        Gl: Text;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, OnPreReport asks Confirm and quits on no, OnPostReport shows a Message; twin without Inherent properties
report 64379 "LT RIT P3 N"
{
    UsageCategory = None;
    ProcessingOnly = true;

    trigger OnPreReport()
    begin
        Ask();
    end;

    trigger OnPostReport()
    begin
        Message('done');
        Log.Add('post');
    end;

    local procedure Ask()
    begin
        if not Confirm('Proceed?') then
            CurrReport.Quit();
        Log.Add('go');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, OnPreReport asks Confirm and quits on no, OnPostReport shows a Message; InherentPermissions = X
report 64380 "LT RIT P3 X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;

    trigger OnPreReport()
    begin
        Ask();
    end;

    trigger OnPostReport()
    begin
        Message('done');
        Log.Add('post');
    end;

    local procedure Ask()
    begin
        if not Confirm('Proceed?') then
            CurrReport.Quit();
        Log.Add('go');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, OnPreReport asks Confirm and quits on no, OnPostReport shows a Message; InherentEntitlements = X
report 64381 "LT RIT P3 E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;

    trigger OnPreReport()
    begin
        Ask();
    end;

    trigger OnPostReport()
    begin
        Message('done');
        Log.Add('post');
    end;

    local procedure Ask()
    begin
        if not Confirm('Proceed?') then
            CurrReport.Quit();
        Log.Add('go');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, OnPreReport asks Confirm and quits on no, OnPostReport shows a Message; both properties
report 64382 "LT RIT P3 B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnPreReport()
    begin
        Ask();
    end;

    trigger OnPostReport()
    begin
        Message('done');
        Log.Add('post');
    end;

    local procedure Ask()
    begin
        if not Confirm('Proceed?') then
            CurrReport.Quit();
        Log.Add('go');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, data item with RequestFilterFields, OnAfterGetRecord, OnPostDataItem, request page with OnQueryClosePage; twin without Inherent properties
report 64383 "LT RIT P4 N"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('close');
            exit(true);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, data item with RequestFilterFields, OnAfterGetRecord, OnPostDataItem, request page with OnQueryClosePage; InherentPermissions = X
report 64384 "LT RIT P4 X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('close');
            exit(true);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, data item with RequestFilterFields, OnAfterGetRecord, OnPostDataItem, request page with OnQueryClosePage; InherentEntitlements = X
report 64385 "LT RIT P4 E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('close');
            exit(true);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, data item with RequestFilterFields, OnAfterGetRecord, OnPostDataItem, request page with OnQueryClosePage; both properties
report 64386 "LT RIT P4 B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postdi');
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqNote; ReqNote) { ApplicationArea = All; Caption = 'Note'; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('close');
            exit(true);
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        ReqNote: Text[30];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, four sibling data items; twin without Inherent properties
report 64387 "LT RIT P5 N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(D1; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d1 ' + Format(Number));
            end;
        }
        dataitem(D2; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d2 ' + Format(Number));
            end;
        }
        dataitem(D3; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d3 ' + Format(Number));
            end;
        }
        dataitem(D4; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d4 ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, four sibling data items; InherentPermissions = X
report 64388 "LT RIT P5 X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    UseRequestPage = false;

    dataset
    {
        dataitem(D1; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d1 ' + Format(Number));
            end;
        }
        dataitem(D2; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d2 ' + Format(Number));
            end;
        }
        dataitem(D3; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d3 ' + Format(Number));
            end;
        }
        dataitem(D4; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d4 ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, four sibling data items; InherentEntitlements = X
report 64389 "LT RIT P5 E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;
    UseRequestPage = false;

    dataset
    {
        dataitem(D1; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d1 ' + Format(Number));
            end;
        }
        dataitem(D2; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d2 ' + Format(Number));
            end;
        }
        dataitem(D3; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d3 ' + Format(Number));
            end;
        }
        dataitem(D4; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d4 ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, four sibling data items; both properties
report 64390 "LT RIT P5 B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;

    dataset
    {
        dataitem(D1; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d1 ' + Format(Number));
            end;
        }
        dataitem(D2; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d2 ' + Format(Number));
            end;
        }
        dataitem(D3; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d3 ' + Format(Number));
            end;
        }
        dataitem(D4; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));

            trigger OnAfterGetRecord()
            begin
                Log.Add('d4 ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with the DefaultLayout and RDLCLayout properties and no rendering section; twin without Inherent properties
report 64391 "LT RIT R1 N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64391.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with the DefaultLayout and RDLCLayout properties and no rendering section; InherentPermissions = X
report 64392 "LT RIT R1 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64392.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with the DefaultLayout and RDLCLayout properties and no rendering section; InherentEntitlements = X
report 64393 "LT RIT R1 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64393.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with the DefaultLayout and RDLCLayout properties and no rendering section; both properties
report 64394 "LT RIT R1 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64394.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, nested temporary data item without DataItemLink filled by a local procedure, DataItemTableView, RequestFilterFields, Permissions; twin without Inherent properties
report 64395 "LT RIT R2 N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64395.rdlc';
        }
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, nested temporary data item without DataItemLink filled by a local procedure, DataItemTableView, RequestFilterFields, Permissions; InherentPermissions = X
report 64396 "LT RIT R2 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64396.rdlc';
        }
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, nested temporary data item without DataItemLink filled by a local procedure, DataItemTableView, RequestFilterFields, Permissions; InherentEntitlements = X
report 64397 "LT RIT R2 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64397.rdlc';
        }
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, nested temporary data item without DataItemLink filled by a local procedure, DataItemTableView, RequestFilterFields, Permissions; both properties
report 64398 "LT RIT R2 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64398.rdlc';
        }
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, columns from a local procedure, a caption and IncludeCaption, a labels section; twin without Inherent properties
report 64399 "LT RIT R3 N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64399.rdlc';
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, columns from a local procedure, a caption and IncludeCaption, a labels section; InherentPermissions = X
report 64404 "LT RIT R3 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64404.rdlc';
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, columns from a local procedure, a caption and IncludeCaption, a labels section; InherentEntitlements = X
report 64405 "LT RIT R3 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64405.rdlc';
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, columns from a local procedure, a caption and IncludeCaption, a labels section; both properties
report 64406 "LT RIT R3 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultRenderingLayout = LtRitR;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    rendering
    {
        layout(LtRitR)
        {
            Type = RDLC;
            LayoutFile = './reports/LtRitR64406.rdlc';
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, R1 to R3 combined; twin without Inherent properties
report 64407 "LT RIT R4 N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64407.rdlc';

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, R1 to R3 combined; InherentPermissions = X
report 64408 "LT RIT R4 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64408.rdlc';

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, R1 to R3 combined; InherentEntitlements = X
report 64409 "LT RIT R4 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64409.rdlc';

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC, R1 to R3 combined; both properties
report 64410 "LT RIT R4 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64410.rdlc';

    Permissions = tabledata "LT RIT F Tab" = rimd;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }

            dataitem(Tmp; "LT RIT F Tab")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
            }

            trigger OnAfterGetRecord()
            begin
                Fill(Number);
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    labels
    {
        LblHello = 'Hello';
        LblBye = 'Bye';
    }


    local procedure Fill(N: Integer)
    begin
        Tmp.DeleteAll();
        Tmp.Id := N * 10;
        Tmp.Insert();
        Tmp.Id := N * 10 + 1;
        Tmp.Insert();
        Log.Add('fill ' + Format(N));
    end;

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: query over the helper table
query 64411 "LT RIT F Qry"
{
    elements
    {
        dataitem(T; "LT RIT F Tab")
        {
            column(Id; Id) { }
        }
    }
}

// local object: interface that the batch report gets from a codeunit
interface "LT RIT F Iface"
{
    procedure Compute(N: Integer): Integer;
}

// local object: implementation of the interface
codeunit 64412 "LT RIT F Impl" implements "LT RIT F Iface"
{
    procedure Compute(N: Integer): Integer
    begin
        exit(N * 3 + 7);
    end;
}

// local object: provider that returns the implementation
codeunit 64413 "LT RIT F Prov"
{
    procedure Get(): Interface "LT RIT F Iface"
    var
        Impl: Codeunit "LT RIT F Impl";
    begin
        exit(Impl);
    end;
}

// local object: plain table, a Permissions target
table 64414 "LT RIT F T1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: plain table, a Permissions target
table 64415 "LT RIT F T2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: plain table, a Permissions target
table 64416 "LT RIT F T3"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: plain table, a Permissions target
table 64417 "LT RIT F T4"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: plain table, a Permissions target
table 64418 "LT RIT F T5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: plain table, a Permissions target
table 64419 "LT RIT F T6"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: plain table, a Permissions target
table 64420 "LT RIT F T7"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: table with a Blob field, filled as a temporary data item
table 64421 "LT RIT F T8"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: saves a report to Xml from a record in a Variant, the result of one form dropped
codeunit 64422 "LT RIT F Saver2"
{
    procedure SaveDropped(ReportId: Integer; var Out: OutStream; RecVar: Variant)
    var
        DataTypeMgt: Codeunit "Data Type Management";
        RecRef: RecordRef;
    begin
        DataTypeMgt.GetRecordRef(RecVar, RecRef);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, Out, RecRef);
    end;

    procedure SaveUsed(ReportId: Integer; var Out: OutStream; RecVar: Variant): Boolean
    var
        DataTypeMgt: Codeunit "Data Type Management";
        RecRef: RecordRef;
    begin
        DataTypeMgt.GetRecordRef(RecVar, RecRef);
        exit(Report.SaveAs(ReportId, '', ReportFormat::Xml, Out, RecRef));
    end;
}

// local object: permission set with Execute on the four S1 reports
permissionset 64423 "LT RIT S1 Exec"
{
    Assignable = true;
    Permissions =
        report "LT RIT S1 N" = X,
        report "LT RIT S1 X" = X,
        report "LT RIT S1 E" = X,
        report "LT RIT S1 B" = X,
        codeunit "LT RIT Log" = X,
        codeunit "LT RIT F Saver2" = X,
        codeunit "Data Type Management" = X,
        codeunit "Temp Blob" = X;
}

// local object: permission set without Execute on the S1 reports
permissionset 64424 "LT RIT S1 NoExec"
{
    Assignable = true;
    Permissions =
        codeunit "LT RIT Log" = X,
        codeunit "LT RIT F Saver2" = X,
        codeunit "Data Type Management" = X,
        codeunit "Temp Blob" = X;
}

// local object: ProcessingOnly batch job combining a request page group, Permissions, a public procedure, Confirm, Quit, a query, an interface, local procedures and a Message; twin without Inherent properties
report 64425 "LT RIT C1 N"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C1 N';
    ProcessingOnly = true;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Verbose; Verbose)
                    {
                        ApplicationArea = All;
                        Caption = 'Verbose';
                        ToolTip = 'Shows more detail.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Finish();
    end;

    procedure SetGuard(NewValue: Boolean)
    begin
        Guard := NewValue;
    end;

    local procedure Prepare()
    var
        Tab: Record "LT RIT F Tab";
    begin
        if Guard then begin
            if not Confirm('Replace the rows?') then
                CurrReport.Quit();
            Tab.DeleteAll();
            Log.Add('deleted');
        end;
        Log.Add('prepared');
    end;

    local procedure Finish()
    var
        Qry: Query "LT RIT F Qry";
        Prov: Codeunit "LT RIT F Prov";
        RC: Record "Reason Code";
        DocType: Enum "Sales Document Type";
        Ord: Integer;
        OrdSum: Integer;
        N: Integer;
    begin
        Qry.Open();
        while Qry.Read() do
            N += 1;
        Qry.Close();
        Calc := Prov.Get();
        AddRow(Calc.Compute(N), 'x');
        TempTab.Id := 1;
        TempTab.Insert();
        PTerms.Code := 'T1';
        PTerms.Insert();
        foreach Ord in DocType.Ordinals() do
            if Ord < 100 then // another object of this app extends the enum with the value 96160
                OrdSum += Ord;
        RC.DeleteAll(false);
        RC.Code := 'LTRIT';
        RC.Description := 'x';
        RC.Insert(true);
        RC.Get('LTRIT');
        Message(LblDone, Format(Verbose));
        Log.Add('finished ' + Format(N) + ' ord ' + Format(OrdSum) + ' tmp ' + Format(TempTab.Count()) + Format(PTerms.Count()) + ' rc ' + RC.Description + ' ' + LblNote);
    end;

    local procedure AddRow(Base: Integer; Tag: Text)
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 100 + Base;
        Tab.Insert();
        Log.Add('add ' + Format(Tab.Id) + Tag);
    end;

    var
        Guard: Boolean;
        Verbose: Boolean;
        Calc: Interface "LT RIT F Iface";
        TempTab: Record "LT RIT F Tab" temporary;
        PTerms: Record "Payment Terms" temporary;
        LblDone: Label 'done %1', Comment = '%1 = the option';
        LblNote: Label 'note', Comment = 'Written to the log';
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly batch job combining a request page group, Permissions, a public procedure, Confirm, Quit, a query, an interface, local procedures and a Message; InherentPermissions = X
report 64426 "LT RIT C1 X"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C1 X';
    ProcessingOnly = true;
    InherentPermissions = X;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Verbose; Verbose)
                    {
                        ApplicationArea = All;
                        Caption = 'Verbose';
                        ToolTip = 'Shows more detail.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Finish();
    end;

    procedure SetGuard(NewValue: Boolean)
    begin
        Guard := NewValue;
    end;

    local procedure Prepare()
    var
        Tab: Record "LT RIT F Tab";
    begin
        if Guard then begin
            if not Confirm('Replace the rows?') then
                CurrReport.Quit();
            Tab.DeleteAll();
            Log.Add('deleted');
        end;
        Log.Add('prepared');
    end;

    local procedure Finish()
    var
        Qry: Query "LT RIT F Qry";
        Prov: Codeunit "LT RIT F Prov";
        RC: Record "Reason Code";
        DocType: Enum "Sales Document Type";
        Ord: Integer;
        OrdSum: Integer;
        N: Integer;
    begin
        Qry.Open();
        while Qry.Read() do
            N += 1;
        Qry.Close();
        Calc := Prov.Get();
        AddRow(Calc.Compute(N), 'x');
        TempTab.Id := 1;
        TempTab.Insert();
        PTerms.Code := 'T1';
        PTerms.Insert();
        foreach Ord in DocType.Ordinals() do
            if Ord < 100 then // another object of this app extends the enum with the value 96160
                OrdSum += Ord;
        RC.DeleteAll(false);
        RC.Code := 'LTRIT';
        RC.Description := 'x';
        RC.Insert(true);
        RC.Get('LTRIT');
        Message(LblDone, Format(Verbose));
        Log.Add('finished ' + Format(N) + ' ord ' + Format(OrdSum) + ' tmp ' + Format(TempTab.Count()) + Format(PTerms.Count()) + ' rc ' + RC.Description + ' ' + LblNote);
    end;

    local procedure AddRow(Base: Integer; Tag: Text)
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 100 + Base;
        Tab.Insert();
        Log.Add('add ' + Format(Tab.Id) + Tag);
    end;

    var
        Guard: Boolean;
        Verbose: Boolean;
        Calc: Interface "LT RIT F Iface";
        TempTab: Record "LT RIT F Tab" temporary;
        PTerms: Record "Payment Terms" temporary;
        LblDone: Label 'done %1', Comment = '%1 = the option';
        LblNote: Label 'note', Comment = 'Written to the log';
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly batch job combining a request page group, Permissions, a public procedure, Confirm, Quit, a query, an interface, local procedures and a Message; InherentEntitlements = X
report 64427 "LT RIT C1 E"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C1 E';
    ProcessingOnly = true;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Verbose; Verbose)
                    {
                        ApplicationArea = All;
                        Caption = 'Verbose';
                        ToolTip = 'Shows more detail.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Finish();
    end;

    procedure SetGuard(NewValue: Boolean)
    begin
        Guard := NewValue;
    end;

    local procedure Prepare()
    var
        Tab: Record "LT RIT F Tab";
    begin
        if Guard then begin
            if not Confirm('Replace the rows?') then
                CurrReport.Quit();
            Tab.DeleteAll();
            Log.Add('deleted');
        end;
        Log.Add('prepared');
    end;

    local procedure Finish()
    var
        Qry: Query "LT RIT F Qry";
        Prov: Codeunit "LT RIT F Prov";
        RC: Record "Reason Code";
        DocType: Enum "Sales Document Type";
        Ord: Integer;
        OrdSum: Integer;
        N: Integer;
    begin
        Qry.Open();
        while Qry.Read() do
            N += 1;
        Qry.Close();
        Calc := Prov.Get();
        AddRow(Calc.Compute(N), 'x');
        TempTab.Id := 1;
        TempTab.Insert();
        PTerms.Code := 'T1';
        PTerms.Insert();
        foreach Ord in DocType.Ordinals() do
            if Ord < 100 then // another object of this app extends the enum with the value 96160
                OrdSum += Ord;
        RC.DeleteAll(false);
        RC.Code := 'LTRIT';
        RC.Description := 'x';
        RC.Insert(true);
        RC.Get('LTRIT');
        Message(LblDone, Format(Verbose));
        Log.Add('finished ' + Format(N) + ' ord ' + Format(OrdSum) + ' tmp ' + Format(TempTab.Count()) + Format(PTerms.Count()) + ' rc ' + RC.Description + ' ' + LblNote);
    end;

    local procedure AddRow(Base: Integer; Tag: Text)
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 100 + Base;
        Tab.Insert();
        Log.Add('add ' + Format(Tab.Id) + Tag);
    end;

    var
        Guard: Boolean;
        Verbose: Boolean;
        Calc: Interface "LT RIT F Iface";
        TempTab: Record "LT RIT F Tab" temporary;
        PTerms: Record "Payment Terms" temporary;
        LblDone: Label 'done %1', Comment = '%1 = the option';
        LblNote: Label 'note', Comment = 'Written to the log';
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly batch job combining a request page group, Permissions, a public procedure, Confirm, Quit, a query, an interface, local procedures and a Message; both properties
report 64428 "LT RIT C1 B"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C1 B';
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Verbose; Verbose)
                    {
                        ApplicationArea = All;
                        Caption = 'Verbose';
                        ToolTip = 'Shows more detail.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Prepare();
    end;

    trigger OnPostReport()
    begin
        Finish();
    end;

    procedure SetGuard(NewValue: Boolean)
    begin
        Guard := NewValue;
    end;

    local procedure Prepare()
    var
        Tab: Record "LT RIT F Tab";
    begin
        if Guard then begin
            if not Confirm('Replace the rows?') then
                CurrReport.Quit();
            Tab.DeleteAll();
            Log.Add('deleted');
        end;
        Log.Add('prepared');
    end;

    local procedure Finish()
    var
        Qry: Query "LT RIT F Qry";
        Prov: Codeunit "LT RIT F Prov";
        RC: Record "Reason Code";
        DocType: Enum "Sales Document Type";
        Ord: Integer;
        OrdSum: Integer;
        N: Integer;
    begin
        Qry.Open();
        while Qry.Read() do
            N += 1;
        Qry.Close();
        Calc := Prov.Get();
        AddRow(Calc.Compute(N), 'x');
        TempTab.Id := 1;
        TempTab.Insert();
        PTerms.Code := 'T1';
        PTerms.Insert();
        foreach Ord in DocType.Ordinals() do
            if Ord < 100 then // another object of this app extends the enum with the value 96160
                OrdSum += Ord;
        RC.DeleteAll(false);
        RC.Code := 'LTRIT';
        RC.Description := 'x';
        RC.Insert(true);
        RC.Get('LTRIT');
        Message(LblDone, Format(Verbose));
        Log.Add('finished ' + Format(N) + ' ord ' + Format(OrdSum) + ' tmp ' + Format(TempTab.Count()) + Format(PTerms.Count()) + ' rc ' + RC.Description + ' ' + LblNote);
    end;

    local procedure AddRow(Base: Integer; Tag: Text)
    var
        Tab: Record "LT RIT F Tab";
    begin
        Tab.Id := 100 + Base;
        Tab.Insert();
        Log.Add('add ' + Format(Tab.Id) + Tag);
    end;

    var
        Guard: Boolean;
        Verbose: Boolean;
        Calc: Interface "LT RIT F Iface";
        TempTab: Record "LT RIT F Tab" temporary;
        PTerms: Record "Payment Terms" temporary;
        LblDone: Label 'done %1', Comment = '%1 = the option';
        LblNote: Label 'note', Comment = 'Written to the log';
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC document report combining nested data items, Permissions, local procedures, many column sources and a codeunit call; twin without Inherent properties
report 64429 "LT RIT C2 N"
{
    UsageCategory = Documents;
    ApplicationArea = All;
    Caption = 'LT RIT C2 N';
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64429.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }
            column(ArrCol; Arr[2]) { }
            column(BoolCol; Number > 1) { }
            column(FmtCol; Format(Number, 0, '<Integer,3><Filler Character,0>')) { }
            column(GlobCol; GlobRec.Id) { }

            dataitem("LT RIT F T8"; "LT RIT F T8")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
                column(TmpBlob; Data) { }
                column(OuterNum; Row.Number) { }

                trigger OnAfterGetRecord()
                begin
                    Touch();
                    Log.Add('tmp ' + Format(Id));
                end;
            }

            trigger OnAfterGetRecord()
            var
                Help: Codeunit "LT RIT F Helper";
            begin
                Fill(Help.Twice(Number));
                Arr[2] := LabelFor(Number);
                GlobRec.Id := Number * 100;
                Log.Add('rec ' + Format(Number) + ' ' + Format(IsBig(GlobRec)));
            end;
        }

        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Order Date", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrType; "Document Type".AsInteger()) { }
            column(HdrTypeText; Format("Document Type")) { }
            column(HdrAddr1; Addr[1]) { }
            column(HdrAddr2; Addr[2]) { }
            column(HdrFee; SumFee(GlobRec)) { }
            column(HdrBlobLen; BlobLen) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            var
                FormatAddr: Codeunit "Format Address";
            begin
                FormatAddr.FormatAddr(Addr, "Sell-to Customer Name", "Sell-to Customer Name 2", "Sell-to Contact", "Sell-to Address", "Sell-to Address 2", "Sell-to City", "Sell-to Post Code", "Sell-to County", "Sell-to Country/Region Code");
                CompressArray(Addr);
                ReadBlob();
                Log.Add('hdr ' + "No." + ' ' + Addr[1] + '|' + Addr[2] + ' ' + Format(BlobLen));
            end;
        }
    }

    labels
    {
        Lbl1 = 'Label 1';
        Lbl2 = 'Label 2';
        Lbl3 = 'Label 3', Locked = true;
        Lbl4 = 'Label 4';
        Lbl5 = 'Label 5';
        Lbl6 = 'Label 6';
        Lbl7 = 'Label 7';
        Lbl8 = 'Label 8';
        Lbl9 = 'Label 9', Locked = true;
        Lbl10 = 'Label 10';
        Lbl11 = 'Label 11';
        Lbl12 = 'Label 12';
        Lbl13 = 'Label 13';
        LblPlace = 'Total {0}';
    }

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    local procedure LabelFor(N: Integer): Text
    begin
        exit('L' + Format(N));
    end;

    local procedure IsBig(R: Record "LT RIT F Tab"): Boolean
    begin
        exit(R.Id > 100);
    end;

    local procedure SumFee(R: Record "LT RIT F Tab") TotalFee: Integer
    var
        Cur: Record "LT RIT F Tab";
    begin
        Cur.SetLoadFields(Id);
        Cur.SetCurrentKey(Id);
        if Cur.FindSet() then
            repeat
                if Cur.Id = R.Id then
                    continue;
                TotalFee += Cur.Id;
            until Cur.Next() = 0;
    end;

    local procedure ReadBlob()
    var
        BlobRec: Record "LT RIT F T8";
        OutS: OutStream;
    begin
        BlobRec.Id := 7;
        BlobRec.Data.CreateOutStream(OutS);
        OutS.WriteText('blobby');
        if not BlobRec.Insert() then
            BlobRec.Modify();
        BlobRec.Get(7);
        BlobRec.CalcFields(Data);
        BlobLen := BlobRec.Data.Length();
    end;

    local procedure Touch()
    begin
        if G1.Get(1) then
            Log.Add('g1');
        G2.Init();
        G3.Init();
    end;

    local procedure Fill(N: Integer)
    var
        OutS: OutStream;
    begin
        "LT RIT F T8".DeleteAll();
        "LT RIT F T8".Id := N;
        "LT RIT F T8".Data.CreateOutStream(OutS);
        OutS.WriteText('blob' + Format(N));
        "LT RIT F T8".Insert();
        if G1.Get(N) then;
        Log.Add('fill ' + Format(N));
    end;

    var
        Arr: array[3] of Text[10];
        Addr: array[8] of Text[100];
        BlobLen: Integer;
        GlobRec: Record "LT RIT F Tab";
        G1: Record "LT RIT F T1";
        G2: Record "LT RIT F T2";
        G3: Record "LT RIT F T3";
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC document report combining nested data items, Permissions, local procedures, many column sources and a codeunit call; InherentPermissions = X
report 64430 "LT RIT C2 X"
{
    UsageCategory = Documents;
    ApplicationArea = All;
    Caption = 'LT RIT C2 X';
    InherentPermissions = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64430.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }
            column(ArrCol; Arr[2]) { }
            column(BoolCol; Number > 1) { }
            column(FmtCol; Format(Number, 0, '<Integer,3><Filler Character,0>')) { }
            column(GlobCol; GlobRec.Id) { }

            dataitem("LT RIT F T8"; "LT RIT F T8")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
                column(TmpBlob; Data) { }
                column(OuterNum; Row.Number) { }

                trigger OnAfterGetRecord()
                begin
                    Touch();
                    Log.Add('tmp ' + Format(Id));
                end;
            }

            trigger OnAfterGetRecord()
            var
                Help: Codeunit "LT RIT F Helper";
            begin
                Fill(Help.Twice(Number));
                Arr[2] := LabelFor(Number);
                GlobRec.Id := Number * 100;
                Log.Add('rec ' + Format(Number) + ' ' + Format(IsBig(GlobRec)));
            end;
        }

        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Order Date", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrType; "Document Type".AsInteger()) { }
            column(HdrTypeText; Format("Document Type")) { }
            column(HdrAddr1; Addr[1]) { }
            column(HdrAddr2; Addr[2]) { }
            column(HdrFee; SumFee(GlobRec)) { }
            column(HdrBlobLen; BlobLen) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            var
                FormatAddr: Codeunit "Format Address";
            begin
                FormatAddr.FormatAddr(Addr, "Sell-to Customer Name", "Sell-to Customer Name 2", "Sell-to Contact", "Sell-to Address", "Sell-to Address 2", "Sell-to City", "Sell-to Post Code", "Sell-to County", "Sell-to Country/Region Code");
                CompressArray(Addr);
                ReadBlob();
                Log.Add('hdr ' + "No." + ' ' + Addr[1] + '|' + Addr[2] + ' ' + Format(BlobLen));
            end;
        }
    }

    labels
    {
        Lbl1 = 'Label 1';
        Lbl2 = 'Label 2';
        Lbl3 = 'Label 3', Locked = true;
        Lbl4 = 'Label 4';
        Lbl5 = 'Label 5';
        Lbl6 = 'Label 6';
        Lbl7 = 'Label 7';
        Lbl8 = 'Label 8';
        Lbl9 = 'Label 9', Locked = true;
        Lbl10 = 'Label 10';
        Lbl11 = 'Label 11';
        Lbl12 = 'Label 12';
        Lbl13 = 'Label 13';
        LblPlace = 'Total {0}';
    }

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    local procedure LabelFor(N: Integer): Text
    begin
        exit('L' + Format(N));
    end;

    local procedure IsBig(R: Record "LT RIT F Tab"): Boolean
    begin
        exit(R.Id > 100);
    end;

    local procedure SumFee(R: Record "LT RIT F Tab") TotalFee: Integer
    var
        Cur: Record "LT RIT F Tab";
    begin
        Cur.SetLoadFields(Id);
        Cur.SetCurrentKey(Id);
        if Cur.FindSet() then
            repeat
                if Cur.Id = R.Id then
                    continue;
                TotalFee += Cur.Id;
            until Cur.Next() = 0;
    end;

    local procedure ReadBlob()
    var
        BlobRec: Record "LT RIT F T8";
        OutS: OutStream;
    begin
        BlobRec.Id := 7;
        BlobRec.Data.CreateOutStream(OutS);
        OutS.WriteText('blobby');
        if not BlobRec.Insert() then
            BlobRec.Modify();
        BlobRec.Get(7);
        BlobRec.CalcFields(Data);
        BlobLen := BlobRec.Data.Length();
    end;

    local procedure Touch()
    begin
        if G1.Get(1) then
            Log.Add('g1');
        G2.Init();
        G3.Init();
    end;

    local procedure Fill(N: Integer)
    var
        OutS: OutStream;
    begin
        "LT RIT F T8".DeleteAll();
        "LT RIT F T8".Id := N;
        "LT RIT F T8".Data.CreateOutStream(OutS);
        OutS.WriteText('blob' + Format(N));
        "LT RIT F T8".Insert();
        if G1.Get(N) then;
        Log.Add('fill ' + Format(N));
    end;

    var
        Arr: array[3] of Text[10];
        Addr: array[8] of Text[100];
        BlobLen: Integer;
        GlobRec: Record "LT RIT F Tab";
        G1: Record "LT RIT F T1";
        G2: Record "LT RIT F T2";
        G3: Record "LT RIT F T3";
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC document report combining nested data items, Permissions, local procedures, many column sources and a codeunit call; InherentEntitlements = X
report 64431 "LT RIT C2 E"
{
    UsageCategory = Documents;
    ApplicationArea = All;
    Caption = 'LT RIT C2 E';
    InherentEntitlements = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64431.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }
            column(ArrCol; Arr[2]) { }
            column(BoolCol; Number > 1) { }
            column(FmtCol; Format(Number, 0, '<Integer,3><Filler Character,0>')) { }
            column(GlobCol; GlobRec.Id) { }

            dataitem("LT RIT F T8"; "LT RIT F T8")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
                column(TmpBlob; Data) { }
                column(OuterNum; Row.Number) { }

                trigger OnAfterGetRecord()
                begin
                    Touch();
                    Log.Add('tmp ' + Format(Id));
                end;
            }

            trigger OnAfterGetRecord()
            var
                Help: Codeunit "LT RIT F Helper";
            begin
                Fill(Help.Twice(Number));
                Arr[2] := LabelFor(Number);
                GlobRec.Id := Number * 100;
                Log.Add('rec ' + Format(Number) + ' ' + Format(IsBig(GlobRec)));
            end;
        }

        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Order Date", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrType; "Document Type".AsInteger()) { }
            column(HdrTypeText; Format("Document Type")) { }
            column(HdrAddr1; Addr[1]) { }
            column(HdrAddr2; Addr[2]) { }
            column(HdrFee; SumFee(GlobRec)) { }
            column(HdrBlobLen; BlobLen) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            var
                FormatAddr: Codeunit "Format Address";
            begin
                FormatAddr.FormatAddr(Addr, "Sell-to Customer Name", "Sell-to Customer Name 2", "Sell-to Contact", "Sell-to Address", "Sell-to Address 2", "Sell-to City", "Sell-to Post Code", "Sell-to County", "Sell-to Country/Region Code");
                CompressArray(Addr);
                ReadBlob();
                Log.Add('hdr ' + "No." + ' ' + Addr[1] + '|' + Addr[2] + ' ' + Format(BlobLen));
            end;
        }
    }

    labels
    {
        Lbl1 = 'Label 1';
        Lbl2 = 'Label 2';
        Lbl3 = 'Label 3', Locked = true;
        Lbl4 = 'Label 4';
        Lbl5 = 'Label 5';
        Lbl6 = 'Label 6';
        Lbl7 = 'Label 7';
        Lbl8 = 'Label 8';
        Lbl9 = 'Label 9', Locked = true;
        Lbl10 = 'Label 10';
        Lbl11 = 'Label 11';
        Lbl12 = 'Label 12';
        Lbl13 = 'Label 13';
        LblPlace = 'Total {0}';
    }

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    local procedure LabelFor(N: Integer): Text
    begin
        exit('L' + Format(N));
    end;

    local procedure IsBig(R: Record "LT RIT F Tab"): Boolean
    begin
        exit(R.Id > 100);
    end;

    local procedure SumFee(R: Record "LT RIT F Tab") TotalFee: Integer
    var
        Cur: Record "LT RIT F Tab";
    begin
        Cur.SetLoadFields(Id);
        Cur.SetCurrentKey(Id);
        if Cur.FindSet() then
            repeat
                if Cur.Id = R.Id then
                    continue;
                TotalFee += Cur.Id;
            until Cur.Next() = 0;
    end;

    local procedure ReadBlob()
    var
        BlobRec: Record "LT RIT F T8";
        OutS: OutStream;
    begin
        BlobRec.Id := 7;
        BlobRec.Data.CreateOutStream(OutS);
        OutS.WriteText('blobby');
        if not BlobRec.Insert() then
            BlobRec.Modify();
        BlobRec.Get(7);
        BlobRec.CalcFields(Data);
        BlobLen := BlobRec.Data.Length();
    end;

    local procedure Touch()
    begin
        if G1.Get(1) then
            Log.Add('g1');
        G2.Init();
        G3.Init();
    end;

    local procedure Fill(N: Integer)
    var
        OutS: OutStream;
    begin
        "LT RIT F T8".DeleteAll();
        "LT RIT F T8".Id := N;
        "LT RIT F T8".Data.CreateOutStream(OutS);
        OutS.WriteText('blob' + Format(N));
        "LT RIT F T8".Insert();
        if G1.Get(N) then;
        Log.Add('fill ' + Format(N));
    end;

    var
        Arr: array[3] of Text[10];
        Addr: array[8] of Text[100];
        BlobLen: Integer;
        GlobRec: Record "LT RIT F Tab";
        G1: Record "LT RIT F T1";
        G2: Record "LT RIT F T2";
        G3: Record "LT RIT F T3";
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC document report combining nested data items, Permissions, local procedures, many column sources and a codeunit call; both properties
report 64432 "LT RIT C2 B"
{
    UsageCategory = Documents;
    ApplicationArea = All;
    Caption = 'LT RIT C2 B';
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64432.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            RequestFilterFields = Number;
            column(Num; Number) { IncludeCaption = true; Caption = 'NumCap'; }
            column(LocCol; Twice(Number)) { Caption = 'Doubled'; }
            column(ArrCol; Arr[2]) { }
            column(BoolCol; Number > 1) { }
            column(FmtCol; Format(Number, 0, '<Integer,3><Filler Character,0>')) { }
            column(GlobCol; GlobRec.Id) { }

            dataitem("LT RIT F T8"; "LT RIT F T8")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                column(TmpId; Id) { }
                column(TmpBlob; Data) { }
                column(OuterNum; Row.Number) { }

                trigger OnAfterGetRecord()
                begin
                    Touch();
                    Log.Add('tmp ' + Format(Id));
                end;
            }

            trigger OnAfterGetRecord()
            var
                Help: Codeunit "LT RIT F Helper";
            begin
                Fill(Help.Twice(Number));
                Arr[2] := LabelFor(Number);
                GlobRec.Id := Number * 100;
                Log.Add('rec ' + Format(Number) + ' ' + Format(IsBig(GlobRec)));
            end;
        }

        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Order Date", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrType; "Document Type".AsInteger()) { }
            column(HdrTypeText; Format("Document Type")) { }
            column(HdrAddr1; Addr[1]) { }
            column(HdrAddr2; Addr[2]) { }
            column(HdrFee; SumFee(GlobRec)) { }
            column(HdrBlobLen; BlobLen) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            var
                FormatAddr: Codeunit "Format Address";
            begin
                FormatAddr.FormatAddr(Addr, "Sell-to Customer Name", "Sell-to Customer Name 2", "Sell-to Contact", "Sell-to Address", "Sell-to Address 2", "Sell-to City", "Sell-to Post Code", "Sell-to County", "Sell-to Country/Region Code");
                CompressArray(Addr);
                ReadBlob();
                Log.Add('hdr ' + "No." + ' ' + Addr[1] + '|' + Addr[2] + ' ' + Format(BlobLen));
            end;
        }
    }

    labels
    {
        Lbl1 = 'Label 1';
        Lbl2 = 'Label 2';
        Lbl3 = 'Label 3', Locked = true;
        Lbl4 = 'Label 4';
        Lbl5 = 'Label 5';
        Lbl6 = 'Label 6';
        Lbl7 = 'Label 7';
        Lbl8 = 'Label 8';
        Lbl9 = 'Label 9', Locked = true;
        Lbl10 = 'Label 10';
        Lbl11 = 'Label 11';
        Lbl12 = 'Label 12';
        Lbl13 = 'Label 13';
        LblPlace = 'Total {0}';
    }

    local procedure Twice(N: Integer): Integer
    begin
        exit(N * 2);
    end;

    local procedure LabelFor(N: Integer): Text
    begin
        exit('L' + Format(N));
    end;

    local procedure IsBig(R: Record "LT RIT F Tab"): Boolean
    begin
        exit(R.Id > 100);
    end;

    local procedure SumFee(R: Record "LT RIT F Tab") TotalFee: Integer
    var
        Cur: Record "LT RIT F Tab";
    begin
        Cur.SetLoadFields(Id);
        Cur.SetCurrentKey(Id);
        if Cur.FindSet() then
            repeat
                if Cur.Id = R.Id then
                    continue;
                TotalFee += Cur.Id;
            until Cur.Next() = 0;
    end;

    local procedure ReadBlob()
    var
        BlobRec: Record "LT RIT F T8";
        OutS: OutStream;
    begin
        BlobRec.Id := 7;
        BlobRec.Data.CreateOutStream(OutS);
        OutS.WriteText('blobby');
        if not BlobRec.Insert() then
            BlobRec.Modify();
        BlobRec.Get(7);
        BlobRec.CalcFields(Data);
        BlobLen := BlobRec.Data.Length();
    end;

    local procedure Touch()
    begin
        if G1.Get(1) then
            Log.Add('g1');
        G2.Init();
        G3.Init();
    end;

    local procedure Fill(N: Integer)
    var
        OutS: OutStream;
    begin
        "LT RIT F T8".DeleteAll();
        "LT RIT F T8".Id := N;
        "LT RIT F T8".Data.CreateOutStream(OutS);
        OutS.WriteText('blob' + Format(N));
        "LT RIT F T8".Insert();
        if G1.Get(N) then;
        Log.Add('fill ' + Format(N));
    end;

    var
        Arr: array[3] of Text[10];
        Addr: array[8] of Text[100];
        BlobLen: Integer;
        GlobRec: Record "LT RIT F Tab";
        G1: Record "LT RIT F T1";
        G2: Record "LT RIT F T2";
        G3: Record "LT RIT F T3";
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with a Permissions property of four grants; twin without Inherent properties
report 64433 "LT RIT C3A N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with a Permissions property of four grants; InherentPermissions = X
report 64434 "LT RIT C3A X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with a Permissions property of four grants; InherentEntitlements = X
report 64435 "LT RIT C3A E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with a Permissions property of four grants; both properties
report 64436 "LT RIT C3A B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a Permissions property of four grants; twin without Inherent properties
report 64437 "LT RIT C3B N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64437.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a Permissions property of four grants; InherentPermissions = X
report 64438 "LT RIT C3B X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64438.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a Permissions property of four grants; InherentEntitlements = X
report 64439 "LT RIT C3B E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64439.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a Permissions property of four grants; both properties
report 64440 "LT RIT C3B B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64440.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F Tab" = rid,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a public procedure; twin without Inherent properties
report 64441 "LT RIT C3C N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64441.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(MarkCol; MarkText) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number) + ' ' + MarkText);
            end;
        }
    }

    procedure SetMark(NewMark: Text)
    begin
        MarkText := NewMark;
    end;

    var
        MarkText: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a public procedure; InherentPermissions = X
report 64442 "LT RIT C3C X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64442.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(MarkCol; MarkText) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number) + ' ' + MarkText);
            end;
        }
    }

    procedure SetMark(NewMark: Text)
    begin
        MarkText := NewMark;
    end;

    var
        MarkText: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a public procedure; InherentEntitlements = X
report 64443 "LT RIT C3C E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64443.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(MarkCol; MarkText) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number) + ' ' + MarkText);
            end;
        }
    }

    procedure SetMark(NewMark: Text)
    begin
        MarkText := NewMark;
    end;

    var
        MarkText: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a public procedure; both properties
report 64444 "LT RIT C3C B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64444.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
            column(MarkCol; MarkText) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number) + ' ' + MarkText);
            end;
        }
    }

    procedure SetMark(NewMark: Text)
    begin
        MarkText := NewMark;
    end;

    var
        MarkText: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with an internal procedure; twin without Inherent properties
report 64445 "LT RIT C3D N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Bump();
        Bump();
    end;

    internal procedure Bump()
    begin
        Counter += 1;
        Log.Add('bump ' + Format(Counter));
    end;

    var
        Counter: Integer;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with an internal procedure; InherentPermissions = X
report 64446 "LT RIT C3D X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Bump();
        Bump();
    end;

    internal procedure Bump()
    begin
        Counter += 1;
        Log.Add('bump ' + Format(Counter));
    end;

    var
        Counter: Integer;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with an internal procedure; InherentEntitlements = X
report 64447 "LT RIT C3D E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Bump();
        Bump();
    end;

    internal procedure Bump()
    begin
        Counter += 1;
        Log.Add('bump ' + Format(Counter));
    end;

    var
        Counter: Integer;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with an internal procedure; both properties
report 64448 "LT RIT C3D B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Bump();
        Bump();
    end;

    internal procedure Bump()
    begin
        Counter += 1;
        Log.Add('bump ' + Format(Counter));
    end;

    var
        Counter: Integer;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with three fields with OnValidate and OnAssistEdit; twin without Inherent properties
report 64449 "LT RIT C3E N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; F1)
                {
                    ApplicationArea = All;
                    Caption = 'F1';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F1');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F1');
                    end;
                }
                field(F2; F2)
                {
                    ApplicationArea = All;
                    Caption = 'F2';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F2');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F2');
                    end;
                }
                field(F3; F3)
                {
                    ApplicationArea = All;
                    Caption = 'F3';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F3');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F3');
                    end;
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + F1 + F2 + F3);
    end;

    var
        F1: Text[10];
        F2: Text[10];
        F3: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with three fields with OnValidate and OnAssistEdit; InherentPermissions = X
report 64450 "LT RIT C3E X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; F1)
                {
                    ApplicationArea = All;
                    Caption = 'F1';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F1');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F1');
                    end;
                }
                field(F2; F2)
                {
                    ApplicationArea = All;
                    Caption = 'F2';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F2');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F2');
                    end;
                }
                field(F3; F3)
                {
                    ApplicationArea = All;
                    Caption = 'F3';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F3');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F3');
                    end;
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + F1 + F2 + F3);
    end;

    var
        F1: Text[10];
        F2: Text[10];
        F3: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with three fields with OnValidate and OnAssistEdit; InherentEntitlements = X
report 64451 "LT RIT C3E E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; F1)
                {
                    ApplicationArea = All;
                    Caption = 'F1';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F1');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F1');
                    end;
                }
                field(F2; F2)
                {
                    ApplicationArea = All;
                    Caption = 'F2';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F2');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F2');
                    end;
                }
                field(F3; F3)
                {
                    ApplicationArea = All;
                    Caption = 'F3';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F3');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F3');
                    end;
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + F1 + F2 + F3);
    end;

    var
        F1: Text[10];
        F2: Text[10];
        F3: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with three fields with OnValidate and OnAssistEdit; both properties
report 64452 "LT RIT C3E B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; F1)
                {
                    ApplicationArea = All;
                    Caption = 'F1';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F1');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F1');
                    end;
                }
                field(F2; F2)
                {
                    ApplicationArea = All;
                    Caption = 'F2';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F2');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F2');
                    end;
                }
                field(F3; F3)
                {
                    ApplicationArea = All;
                    Caption = 'F3';

                    trigger OnValidate()
                    begin
                        Log.Add('validate F3');
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Add('assist F3');
                    end;
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + F1 + F2 + F3);
    end;

    var
        F1: Text[10];
        F2: Text[10];
        F3: Text[10];
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with OnInitReport, OnPreReport and OnPostReport; twin without Inherent properties
report 64453 "LT RIT C3F N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: ProcessingOnly with OnInitReport, OnPreReport and OnPostReport; InherentPermissions = X
report 64454 "LT RIT C3F X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: ProcessingOnly with OnInitReport, OnPreReport and OnPostReport; InherentEntitlements = X
report 64455 "LT RIT C3F E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: ProcessingOnly with OnInitReport, OnPreReport and OnPostReport; both properties
report 64456 "LT RIT C3F B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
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

// local object: RDLC with 60 columns; twin without Inherent properties
report 64457 "LT RIT C3G N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64457.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(C1; Number) { }
            column(C2; Number) { }
            column(C3; Number) { }
            column(C4; Number) { }
            column(C5; Number) { }
            column(C6; Number) { }
            column(C7; Number) { }
            column(C8; Number) { }
            column(C9; Number) { }
            column(C10; Number) { }
            column(C11; Number) { }
            column(C12; Number) { }
            column(C13; Number) { }
            column(C14; Number) { }
            column(C15; Number) { }
            column(C16; Number) { }
            column(C17; Number) { }
            column(C18; Number) { }
            column(C19; Number) { }
            column(C20; Number) { }
            column(C21; Number) { }
            column(C22; Number) { }
            column(C23; Number) { }
            column(C24; Number) { }
            column(C25; Number) { }
            column(C26; Number) { }
            column(C27; Number) { }
            column(C28; Number) { }
            column(C29; Number) { }
            column(C30; Number) { }
            column(C31; Number) { }
            column(C32; Number) { }
            column(C33; Number) { }
            column(C34; Number) { }
            column(C35; Number) { }
            column(C36; Number) { }
            column(C37; Number) { }
            column(C38; Number) { }
            column(C39; Number) { }
            column(C40; Number) { }
            column(C41; Number) { }
            column(C42; Number) { }
            column(C43; Number) { }
            column(C44; Number) { }
            column(C45; Number) { }
            column(C46; Number) { }
            column(C47; Number) { }
            column(C48; Number) { }
            column(C49; Number) { }
            column(C50; Number) { }
            column(C51; Number) { }
            column(C52; Number) { }
            column(C53; Number) { }
            column(C54; Number) { }
            column(C55; Number) { }
            column(C56; Number) { }
            column(C57; Number) { }
            column(C58; Number) { }
            column(C59; Number) { }
            column(C60; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with 60 columns; InherentPermissions = X
report 64458 "LT RIT C3G X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64458.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(C1; Number) { }
            column(C2; Number) { }
            column(C3; Number) { }
            column(C4; Number) { }
            column(C5; Number) { }
            column(C6; Number) { }
            column(C7; Number) { }
            column(C8; Number) { }
            column(C9; Number) { }
            column(C10; Number) { }
            column(C11; Number) { }
            column(C12; Number) { }
            column(C13; Number) { }
            column(C14; Number) { }
            column(C15; Number) { }
            column(C16; Number) { }
            column(C17; Number) { }
            column(C18; Number) { }
            column(C19; Number) { }
            column(C20; Number) { }
            column(C21; Number) { }
            column(C22; Number) { }
            column(C23; Number) { }
            column(C24; Number) { }
            column(C25; Number) { }
            column(C26; Number) { }
            column(C27; Number) { }
            column(C28; Number) { }
            column(C29; Number) { }
            column(C30; Number) { }
            column(C31; Number) { }
            column(C32; Number) { }
            column(C33; Number) { }
            column(C34; Number) { }
            column(C35; Number) { }
            column(C36; Number) { }
            column(C37; Number) { }
            column(C38; Number) { }
            column(C39; Number) { }
            column(C40; Number) { }
            column(C41; Number) { }
            column(C42; Number) { }
            column(C43; Number) { }
            column(C44; Number) { }
            column(C45; Number) { }
            column(C46; Number) { }
            column(C47; Number) { }
            column(C48; Number) { }
            column(C49; Number) { }
            column(C50; Number) { }
            column(C51; Number) { }
            column(C52; Number) { }
            column(C53; Number) { }
            column(C54; Number) { }
            column(C55; Number) { }
            column(C56; Number) { }
            column(C57; Number) { }
            column(C58; Number) { }
            column(C59; Number) { }
            column(C60; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with 60 columns; InherentEntitlements = X
report 64459 "LT RIT C3G E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64459.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(C1; Number) { }
            column(C2; Number) { }
            column(C3; Number) { }
            column(C4; Number) { }
            column(C5; Number) { }
            column(C6; Number) { }
            column(C7; Number) { }
            column(C8; Number) { }
            column(C9; Number) { }
            column(C10; Number) { }
            column(C11; Number) { }
            column(C12; Number) { }
            column(C13; Number) { }
            column(C14; Number) { }
            column(C15; Number) { }
            column(C16; Number) { }
            column(C17; Number) { }
            column(C18; Number) { }
            column(C19; Number) { }
            column(C20; Number) { }
            column(C21; Number) { }
            column(C22; Number) { }
            column(C23; Number) { }
            column(C24; Number) { }
            column(C25; Number) { }
            column(C26; Number) { }
            column(C27; Number) { }
            column(C28; Number) { }
            column(C29; Number) { }
            column(C30; Number) { }
            column(C31; Number) { }
            column(C32; Number) { }
            column(C33; Number) { }
            column(C34; Number) { }
            column(C35; Number) { }
            column(C36; Number) { }
            column(C37; Number) { }
            column(C38; Number) { }
            column(C39; Number) { }
            column(C40; Number) { }
            column(C41; Number) { }
            column(C42; Number) { }
            column(C43; Number) { }
            column(C44; Number) { }
            column(C45; Number) { }
            column(C46; Number) { }
            column(C47; Number) { }
            column(C48; Number) { }
            column(C49; Number) { }
            column(C50; Number) { }
            column(C51; Number) { }
            column(C52; Number) { }
            column(C53; Number) { }
            column(C54; Number) { }
            column(C55; Number) { }
            column(C56; Number) { }
            column(C57; Number) { }
            column(C58; Number) { }
            column(C59; Number) { }
            column(C60; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with 60 columns; both properties
report 64460 "LT RIT C3G B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64460.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(C1; Number) { }
            column(C2; Number) { }
            column(C3; Number) { }
            column(C4; Number) { }
            column(C5; Number) { }
            column(C6; Number) { }
            column(C7; Number) { }
            column(C8; Number) { }
            column(C9; Number) { }
            column(C10; Number) { }
            column(C11; Number) { }
            column(C12; Number) { }
            column(C13; Number) { }
            column(C14; Number) { }
            column(C15; Number) { }
            column(C16; Number) { }
            column(C17; Number) { }
            column(C18; Number) { }
            column(C19; Number) { }
            column(C20; Number) { }
            column(C21; Number) { }
            column(C22; Number) { }
            column(C23; Number) { }
            column(C24; Number) { }
            column(C25; Number) { }
            column(C26; Number) { }
            column(C27; Number) { }
            column(C28; Number) { }
            column(C29; Number) { }
            column(C30; Number) { }
            column(C31; Number) { }
            column(C32; Number) { }
            column(C33; Number) { }
            column(C34; Number) { }
            column(C35; Number) { }
            column(C36; Number) { }
            column(C37; Number) { }
            column(C38; Number) { }
            column(C39; Number) { }
            column(C40; Number) { }
            column(C41; Number) { }
            column(C42; Number) { }
            column(C43; Number) { }
            column(C44; Number) { }
            column(C45; Number) { }
            column(C46; Number) { }
            column(C47; Number) { }
            column(C48; Number) { }
            column(C49; Number) { }
            column(C50; Number) { }
            column(C51; Number) { }
            column(C52; Number) { }
            column(C53; Number) { }
            column(C54; Number) { }
            column(C55; Number) { }
            column(C56; Number) { }
            column(C57; Number) { }
            column(C58; Number) { }
            column(C59; Number) { }
            column(C60; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with a Boolean field in a group with Caption, ToolTip and ApplicationArea; twin without Inherent properties
report 64461 "LT RIT C3H N"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Flag; Flag)
                    {
                        ApplicationArea = All;
                        Caption = 'Flag';
                        ToolTip = 'A flag.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Format(Flag));
    end;

    var
        Flag: Boolean;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with a Boolean field in a group with Caption, ToolTip and ApplicationArea; InherentPermissions = X
report 64462 "LT RIT C3H X"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Flag; Flag)
                    {
                        ApplicationArea = All;
                        Caption = 'Flag';
                        ToolTip = 'A flag.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Format(Flag));
    end;

    var
        Flag: Boolean;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with a Boolean field in a group with Caption, ToolTip and ApplicationArea; InherentEntitlements = X
report 64463 "LT RIT C3H E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentEntitlements = X;
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Flag; Flag)
                    {
                        ApplicationArea = All;
                        Caption = 'Flag';
                        ToolTip = 'A flag.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Format(Flag));
    end;

    var
        Flag: Boolean;
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly, request page with a Boolean field in a group with Caption, ToolTip and ApplicationArea; both properties
report 64464 "LT RIT C3H B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(Flag; Flag)
                    {
                        ApplicationArea = All;
                        Caption = 'Flag';
                        ToolTip = 'A flag.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + Format(Flag));
    end;

    var
        Flag: Boolean;
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC without any report-level trigger, local procedure in an item trigger; twin without Inherent properties
report 64465 "LT RIT C3I N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64465.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Note(Number);
            end;
        }
    }

    local procedure Note(N: Integer)
    begin
        Log.Add('rec ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC without any report-level trigger, local procedure in an item trigger; InherentPermissions = X
report 64466 "LT RIT C3I X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64466.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Note(Number);
            end;
        }
    }

    local procedure Note(N: Integer)
    begin
        Log.Add('rec ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC without any report-level trigger, local procedure in an item trigger; InherentEntitlements = X
report 64467 "LT RIT C3I E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64467.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Note(Number);
            end;
        }
    }

    local procedure Note(N: Integer)
    begin
        Log.Add('rec ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC without any report-level trigger, local procedure in an item trigger; both properties
report 64468 "LT RIT C3I B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64468.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Note(Number);
            end;
        }
    }

    local procedure Note(N: Integer)
    begin
        Log.Add('rec ' + Format(N));
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with RequestFilterFields and UseRequestPage not stated; twin without Inherent properties
report 64469 "LT RIT C3J N"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64469.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with RequestFilterFields and UseRequestPage not stated; InherentPermissions = X
report 64470 "LT RIT C3J X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64470.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with RequestFilterFields and UseRequestPage not stated; InherentEntitlements = X
report 64471 "LT RIT C3J E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64471.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with RequestFilterFields and UseRequestPage not stated; both properties
report 64472 "LT RIT C3J B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64472.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            RequestFilterFields = Number;
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC with a Permissions property of nine grants r; twin without Inherent properties
report 64473 "LT RIT C3K N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64473.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
        }
    }
}

// local object: RDLC with a Permissions property of nine grants r; InherentPermissions = X
report 64474 "LT RIT C3K X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64474.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
        }
    }
}

// local object: RDLC with a Permissions property of nine grants r; InherentEntitlements = X
report 64475 "LT RIT C3K E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64475.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
        }
    }
}

// local object: RDLC with a Permissions property of nine grants r; both properties
report 64476 "LT RIT C3K B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64476.rdlc';
    Permissions = tabledata "LT RIT F T1" = r,
                  tabledata "LT RIT F T2" = r,
                  tabledata "LT RIT F T3" = r,
                  tabledata "LT RIT F T4" = r,
                  tabledata "LT RIT F T5" = r,
                  tabledata "LT RIT F T6" = r,
                  tabledata "LT RIT F T7" = r,
                  tabledata "LT RIT F Tab" = r,
                  tabledata "LT RIT Other" = r;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }
        }
    }
}

// local object: ProcessingOnly with ApplicationArea, Caption and UsageCategory Tasks; twin without Inherent properties
report 64477 "LT RIT C3M N"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C3M N';
    ProcessingOnly = true;
    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with ApplicationArea, Caption and UsageCategory Tasks; InherentPermissions = X
report 64478 "LT RIT C3M X"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C3M X';
    ProcessingOnly = true;
    InherentPermissions = X;
    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with ApplicationArea, Caption and UsageCategory Tasks; InherentEntitlements = X
report 64479 "LT RIT C3M E"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C3M E';
    ProcessingOnly = true;
    InherentEntitlements = X;
    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: ProcessingOnly with ApplicationArea, Caption and UsageCategory Tasks; both properties
report 64480 "LT RIT C3M B"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    Caption = 'LT RIT C3M B';
    ProcessingOnly = true;
    InherentPermissions = X;
    InherentEntitlements = X;
    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "LT RIT Log";
}

// local object: RDLC over Sales Header started with the result of SaveAs dropped or used, RecordRef from a Variant; twin without Inherent properties
report 64481 "LT RIT S1 N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64481.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

        }
    }
}

// local object: RDLC over Sales Header started with the result of SaveAs dropped or used, RecordRef from a Variant; InherentPermissions = X
report 64482 "LT RIT S1 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64482.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

        }
    }
}

// local object: RDLC over Sales Header started with the result of SaveAs dropped or used, RecordRef from a Variant; InherentEntitlements = X
report 64483 "LT RIT S1 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64483.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

        }
    }
}

// local object: RDLC over Sales Header started with the result of SaveAs dropped or used, RecordRef from a Variant; both properties
report 64484 "LT RIT S1 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64484.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

        }
    }
}

// local object: helper codeunit in the form of Microsoft's test library "Library - Report Dataset" RunReportAndLoad: a Temp Blob out stream, the RecordRef from a Variant, SaveAs to Xml with or without the record
codeunit 64620 "LT RIT R8 Saver"
{
    procedure RunReportAndLoad(ReportID: Integer; RecordVariant: Variant; RequestPageParametersXML: Text; var TempBlob: Codeunit "Temp Blob")
    var
        DataTypeManagement: Codeunit "Data Type Management";
        ReportRecordRef: RecordRef;
        ReportOutStream: OutStream;
    begin
        TempBlob.CreateOutStream(ReportOutStream);

        if DataTypeManagement.GetRecordRef(RecordVariant, ReportRecordRef) then
            REPORT.SaveAs(ReportID, RequestPageParametersXML, REPORTFORMAT::Xml, ReportOutStream, ReportRecordRef)
        else
            REPORT.SaveAs(ReportID, RequestPageParametersXML, REPORTFORMAT::Xml, ReportOutStream);
    end;

    procedure RunReportAndLoadUsed(ReportID: Integer; RecordVariant: Variant; RequestPageParametersXML: Text; var TempBlob: Codeunit "Temp Blob"): Boolean
    var
        DataTypeManagement: Codeunit "Data Type Management";
        ReportRecordRef: RecordRef;
        ReportOutStream: OutStream;
        Result: Boolean;
    begin
        TempBlob.CreateOutStream(ReportOutStream);

        if DataTypeManagement.GetRecordRef(RecordVariant, ReportRecordRef) then
            Result := REPORT.SaveAs(ReportID, RequestPageParametersXML, REPORTFORMAT::Xml, ReportOutStream, ReportRecordRef)
        else
            Result := REPORT.SaveAs(ReportID, RequestPageParametersXML, REPORTFORMAT::Xml, ReportOutStream);
        exit(Result);
    end;
}

// local object: the switch that makes the round 8 reports raise an error (a SingleInstance codeunit, so that it survives an asserterror)
codeunit 64621 "LT RIT R8 Switch"
{
    SingleInstance = true;

    var
        FailNow: Boolean;

    procedure SetFail(Value: Boolean)
    begin
        FailNow := Value;
    end;

    procedure Fail(): Boolean
    begin
        exit(FailNow);
    end;
}

// local object: RDLC report with OnPreReport and OnAfterGetRecord over an Integer data item, the result of SaveAs dropped or used; twin without Inherent properties
report 64487 "LT RIT R9 N"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64487.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT R8 boom');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: RDLC report with OnPreReport and OnAfterGetRecord over an Integer data item, the result of SaveAs dropped or used; InherentPermissions = X
report 64488 "LT RIT R9 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64488.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT R8 boom');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: RDLC report with OnPreReport and OnAfterGetRecord over an Integer data item, the result of SaveAs dropped or used; InherentEntitlements = X
report 64489 "LT RIT R9 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64489.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT R8 boom');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: RDLC report with OnPreReport and OnAfterGetRecord over an Integer data item, the result of SaveAs dropped or used; both properties
report 64490 "LT RIT R9 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64490.rdlc';
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('rec ' + Format(Number));
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        if Switch.Fail() then
            Error('LT RIT R8 boom');
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: RDLC report with two data items (Sales Header with RequestFilterFields, and a UseTemporary item), OnPreReport, OnAfterGetRecord and local procedures, the result of SaveAs dropped or used; twin without Inherent properties
report 64491 "LT RIT R8 N"
{
    UsageCategory = None;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64491.rdlc';
    dataset
    {
        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrText; Describe()) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            begin
                Note("No.");
                if Switch.Fail() then
                    Error('LT RIT R8 boom');
            end;
        }
        dataitem(Lines; "LT RIT F T1")
        {
            UseTemporary = true;
            DataItemTableView = sorting(Id);
            column(LineId; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('line ' + Format(Id));
            end;
        }
    }

    trigger OnPreReport()
    begin
        FillLines();
        Log.Add('pre');
    end;

    local procedure FillLines()
    begin
        Lines.Id := 1;
        Lines.Insert();
        Lines.Id := 2;
        Lines.Insert();
    end;

    local procedure Describe(): Text
    begin
        exit('D' + Format(Lines.Count()));
    end;

    local procedure Note(No: Code[20])
    begin
        Log.Add('hdr ' + No);
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: RDLC report with two data items (Sales Header with RequestFilterFields, and a UseTemporary item), OnPreReport, OnAfterGetRecord and local procedures, the result of SaveAs dropped or used; InherentPermissions = X
report 64492 "LT RIT R8 X"
{
    UsageCategory = None;
    InherentPermissions = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64492.rdlc';
    dataset
    {
        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrText; Describe()) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            begin
                Note("No.");
                if Switch.Fail() then
                    Error('LT RIT R8 boom');
            end;
        }
        dataitem(Lines; "LT RIT F T1")
        {
            UseTemporary = true;
            DataItemTableView = sorting(Id);
            column(LineId; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('line ' + Format(Id));
            end;
        }
    }

    trigger OnPreReport()
    begin
        FillLines();
        Log.Add('pre');
    end;

    local procedure FillLines()
    begin
        Lines.Id := 1;
        Lines.Insert();
        Lines.Id := 2;
        Lines.Insert();
    end;

    local procedure Describe(): Text
    begin
        exit('D' + Format(Lines.Count()));
    end;

    local procedure Note(No: Code[20])
    begin
        Log.Add('hdr ' + No);
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: RDLC report with two data items (Sales Header with RequestFilterFields, and a UseTemporary item), OnPreReport, OnAfterGetRecord and local procedures, the result of SaveAs dropped or used; InherentEntitlements = X
report 64493 "LT RIT R8 E"
{
    UsageCategory = None;
    InherentEntitlements = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64493.rdlc';
    dataset
    {
        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrText; Describe()) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            begin
                Note("No.");
                if Switch.Fail() then
                    Error('LT RIT R8 boom');
            end;
        }
        dataitem(Lines; "LT RIT F T1")
        {
            UseTemporary = true;
            DataItemTableView = sorting(Id);
            column(LineId; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('line ' + Format(Id));
            end;
        }
    }

    trigger OnPreReport()
    begin
        FillLines();
        Log.Add('pre');
    end;

    local procedure FillLines()
    begin
        Lines.Id := 1;
        Lines.Insert();
        Lines.Id := 2;
        Lines.Insert();
    end;

    local procedure Describe(): Text
    begin
        exit('D' + Format(Lines.Count()));
    end;

    local procedure Note(No: Code[20])
    begin
        Log.Add('hdr ' + No);
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: RDLC report with two data items (Sales Header with RequestFilterFields, and a UseTemporary item), OnPreReport, OnAfterGetRecord and local procedures, the result of SaveAs dropped or used; both properties
report 64494 "LT RIT R8 B"
{
    UsageCategory = None;
    InherentPermissions = X;
    InherentEntitlements = X;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/LtRitR64494.rdlc';
    dataset
    {
        dataitem(Hdr; "Sales Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.", "Sell-to Customer No.";
            column(HdrNo; "No.") { }
            column(HdrText; Describe()) { }

            trigger OnPreDataItem()
            begin
                SetFilter("No.", 'ZZLTRIT*');
            end;

            trigger OnAfterGetRecord()
            begin
                Note("No.");
                if Switch.Fail() then
                    Error('LT RIT R8 boom');
            end;
        }
        dataitem(Lines; "LT RIT F T1")
        {
            UseTemporary = true;
            DataItemTableView = sorting(Id);
            column(LineId; Id) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('line ' + Format(Id));
            end;
        }
    }

    trigger OnPreReport()
    begin
        FillLines();
        Log.Add('pre');
    end;

    local procedure FillLines()
    begin
        Lines.Id := 1;
        Lines.Insert();
        Lines.Id := 2;
        Lines.Insert();
    end;

    local procedure Describe(): Text
    begin
        exit('D' + Format(Lines.Count()));
    end;

    local procedure Note(No: Code[20])
    begin
        Log.Add('hdr ' + No);
    end;

    var
        Log: Codeunit "LT RIT Log";
        Switch: Codeunit "LT RIT R8 Switch";
}

// local object: a subscriber of the test app to OnAfterSubstituteReport that only logs (bound by a test with BindSubscription, and only for its own cells)
codeunit 64622 "LT RIT R9 SubLog"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSubstituteReport', '', false, false)]
    local procedure SubstituteReport(ReportId: Integer; RunMode: Option Normal,ParametersOnly,Execute,Print,SaveAs,RunModal; RequestPageXml: Text; RecordRef: RecordRef; var NewReportId: Integer)
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('subst mode=' + Format(RunMode) + ' same=' + Format(NewReportId = ReportId) + ' rec=' + Format(RecordRef.Number));
    end;
}

// local object: a subscriber of the test app to OnAfterSubstituteReport that assigns the id it was given (bound by a test with BindSubscription, and only for its own cells)
codeunit 64623 "LT RIT R9 SubSame"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSubstituteReport', '', false, false)]
    local procedure SubstituteReport(ReportId: Integer; RunMode: Option Normal,ParametersOnly,Execute,Print,SaveAs,RunModal; RequestPageXml: Text; RecordRef: RecordRef; var NewReportId: Integer)
    var
        Log: Codeunit "LT RIT Log";
    begin
        Log.Add('subst assign mode=' + Format(RunMode) + ' same=' + Format(NewReportId = ReportId) + ' rec=' + Format(RecordRef.Number));
        NewReportId := ReportId;
    end;
}

// local object: a subscriber of the test app to the events that a report start raises and that only logs (bound by a test with BindSubscription, and only for its own cells)
codeunit 64624 "LT RIT R9 EvLog"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RIT Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnSelectReportLayoutCode', '', false, false)]
    local procedure OnOnSelectReportLayoutCode(ObjectId: Integer; var LayoutCode: Text; var LayoutType: Option "None",RDLC,Word,Excel,Custom; var IsHandled: Boolean)
    begin
        Log.Add('event OnSelectReportLayoutCode');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterHasCustomLayout', '', false, false)]
    local procedure OnOnAfterHasCustomLayout(ObjectType: Option "Report","Page"; ObjectID: Integer; var LayoutType: Option "None",RDLC,Word,Excel,Custom)
    begin
        Log.Add('event OnAfterHasCustomLayout');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnOnAfterGetPrinterName(ReportID: Integer; var PrinterName: Text[250]; PrinterSelection: Record "Printer Selection")
    begin
        Log.Add('event OnAfterGetPrinterName');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnOnAfterGetPaperTrayForReport(ReportID: Integer; var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    begin
        Log.Add('event OnAfterGetPaperTrayForReport');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure OnOnAfterSetupPrinters(var Printers: Dictionary of [Text[250], JsonObject])
    begin
        Log.Add('event OnAfterSetupPrinters');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure OnOnGetFilename(ReportID: Integer; Caption: Text[250]; ObjectPayload: JsonObject; FileExtension: Text[30]; ReportRecordRef: RecordRef; var Filename: Text; var Success: Boolean)
    begin
        Log.Add('event OnGetFilename');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnOnAfterDocumentReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    begin
        Log.Add('event OnAfterDocumentReady');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure OnOnAfterDocumentDownload(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var Success: Boolean)
    begin
        Log.Add('event OnAfterDocumentDownload');
    end;
}
