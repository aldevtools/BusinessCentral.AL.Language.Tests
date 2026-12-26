// What the request page of a SaveValues report keeps (the Object Options row) after a run that ended in an error.
// Before each case 7/x are stored; the page of the case takes 'c' and is closed. S = a report with its own request page
// fields, X = one field comes from a report extension, L = a report that is not processing-only, G = a plain page.
// Test names: start (Run, Modal, SRun/SModal static), close, place of the error (I OnInitReport, H page handler,
// D OnPreDataItem, A OnAfterGetRecord, T OnPostDataItem, E OnPreReport, P OnPostReport, N after the run).
// Log: H[..] the page, r[..] OnPreReport, !error/, then H[..] of a new run's page, which is cancelled.
// The B2 cases read what the B1 case before them left behind.
table 95545 "RKE Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}


report 95546 "RKE Own Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RKE Row")
        {
            trigger OnPreDataItem()
            begin
                Log.FailAt('D');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.FailAt('A');
            end;

            trigger OnPostDataItem()
            begin
                Log.FailAt('T');
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Base; Base) { ApplicationArea = All; }
                field(Note; Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.FailAt('I');
    end;

    trigger OnPreReport()
    begin
        Log.Add('r' + BaseValues());
        Log.FailAt('E');
    end;

    trigger OnPostReport()
    begin
        Log.FailAt('P');
    end;

    var
        Base: Integer;
        Note: Text[30];
        Log: Codeunit "RKE Log S";

    procedure BaseValues(): Text
    begin
        exit('[' + Format(Base) + ';' + Note + ']');
    end;
}

report 95547 "RKE Ext Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RKE Row")
        {
            trigger OnPreDataItem()
            begin
                Log.FailAt('D');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.FailAt('A');
            end;

            trigger OnPostDataItem()
            begin
                Log.FailAt('T');
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Base; Base) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.FailAt('I');
    end;

    trigger OnPreReport()
    begin
        Log.Add('r' + BaseValues());
        Log.FailAt('E');
    end;

    trigger OnPostReport()
    begin
        Log.FailAt('P');
    end;

    var
        Base: Integer;
        Log: Codeunit "RKE Log X";

    procedure BaseValues(): Text
    begin
        exit('[' + Format(Base) + ']');
    end;
}

reportextension 95547 "RKE Ext Report Ext" extends "RKE Ext Report"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Note; Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('[' + Note + ']');
    end;

    var
        Note: Text[30];
        Log: Codeunit "RKE Log X";
}

report 95548 "RKE Print Report"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RKE Row")
        {
            column(Id; Id) { }
            trigger OnPreDataItem()
            begin
                Log.FailAt('D');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.FailAt('A');
            end;

            trigger OnPostDataItem()
            begin
                Log.FailAt('T');
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Base; Base) { ApplicationArea = All; }
                field(Note; Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.FailAt('I');
    end;

    trigger OnPreReport()
    begin
        Log.Add('r' + BaseValues());
        Log.FailAt('E');
    end;

    trigger OnPostReport()
    begin
        Log.FailAt('P');
    end;

    var
        Base: Integer;
        Note: Text[30];
        Log: Codeunit "RKE Log L";

    procedure BaseValues(): Text
    begin
        exit('[' + Format(Base) + ';' + Note + ']');
    end;
}

codeunit 95545 "RKE Log S"
{
    SingleInstance = true;

    var
        Seen: Text;
        Fail: Text;
        Close: Text;
        NewNote: Text;

    procedure Start(NewFail: Text; NewClose: Text)
    begin
        Seen := '';
        Start2(NewFail, NewClose, 'c');
    end;

    procedure Start2(NewFail: Text; NewClose: Text; NewValue: Text)
    begin
        Fail := NewFail;
        Close := NewClose;
        NewNote := NewValue;
    end;

    procedure Reads()
    begin
        Fail := '';
        Close := '';
    end;

    procedure ClosesWith(): Text
    begin
        exit(Close);
    end;

    procedure Value(): Text
    begin
        exit(NewNote);
    end;

    procedure Add(Entry: Text)
    begin
        if Close <> 'S' then
            Seen += Entry;
    end;

    procedure AddError()
    begin
        Seen += '!' + CopyStr(GetLastErrorText(), 1, 70) + '/';
    end;

    procedure Take(): Text
    begin
        exit(Seen);
    end;

    procedure FailAt(Place: Text)
    var
        Row: Record "RKE Row";
    begin
        if (Place = 'E') and (Fail = 'W') then begin
            Row.Id := 99;
            Row.Insert();
            Place := 'W';
        end;
        if Fail <> Place then
            exit;
        Fail := '';
        Error('at %1', Place);
    end;
}

codeunit 95552 "RKE Log X"
{
    SingleInstance = true;

    var
        Seen: Text;
        Fail: Text;
        Close: Text;
        NewNote: Text;

    procedure Start(NewFail: Text; NewClose: Text)
    begin
        Seen := '';
        Start2(NewFail, NewClose, 'c');
    end;

    procedure Start2(NewFail: Text; NewClose: Text; NewValue: Text)
    begin
        Fail := NewFail;
        Close := NewClose;
        NewNote := NewValue;
    end;

    procedure Reads()
    begin
        Fail := '';
        Close := '';
    end;

    procedure ClosesWith(): Text
    begin
        exit(Close);
    end;

    procedure Value(): Text
    begin
        exit(NewNote);
    end;

    procedure Add(Entry: Text)
    begin
        if Close <> 'S' then
            Seen += Entry;
    end;

    procedure AddError()
    begin
        Seen += '!' + CopyStr(GetLastErrorText(), 1, 70) + '/';
    end;

    procedure Take(): Text
    begin
        exit(Seen);
    end;

    procedure FailAt(Place: Text)
    var
        Row: Record "RKE Row";
    begin
        if (Place = 'E') and (Fail = 'W') then begin
            Row.Id := 99;
            Row.Insert();
            Place := 'W';
        end;
        if Fail <> Place then
            exit;
        Fail := '';
        Error('at %1', Place);
    end;
}

codeunit 95553 "RKE Log L"
{
    SingleInstance = true;

    var
        Seen: Text;
        Fail: Text;
        Close: Text;
        NewNote: Text;

    procedure Start(NewFail: Text; NewClose: Text)
    begin
        Seen := '';
        Start2(NewFail, NewClose, 'c');
    end;

    procedure Start2(NewFail: Text; NewClose: Text; NewValue: Text)
    begin
        Fail := NewFail;
        Close := NewClose;
        NewNote := NewValue;
    end;

    procedure Reads()
    begin
        Fail := '';
        Close := '';
    end;

    procedure ClosesWith(): Text
    begin
        exit(Close);
    end;

    procedure Value(): Text
    begin
        exit(NewNote);
    end;

    procedure Add(Entry: Text)
    begin
        if Close <> 'S' then
            Seen += Entry;
    end;

    procedure AddError()
    begin
        Seen += '!' + CopyStr(GetLastErrorText(), 1, 70) + '/';
    end;

    procedure Take(): Text
    begin
        exit(Seen);
    end;

    procedure FailAt(Place: Text)
    var
        Row: Record "RKE Row";
    begin
        if (Place = 'E') and (Fail = 'W') then begin
            Row.Id := 99;
            Row.Insert();
            Place := 'W';
        end;
        if Fail <> Place then
            exit;
        Fail := '';
        Error('at %1', Place);
    end;
}

codeunit 95554 "RKE Log P"
{
    SingleInstance = true;

    var
        Seen: Text;
        Fail: Text;
        Close: Text;
        NewNote: Text;

    procedure Start(NewFail: Text; NewClose: Text)
    begin
        Seen := '';
        Start2(NewFail, NewClose, 'c');
    end;

    procedure Start2(NewFail: Text; NewClose: Text; NewValue: Text)
    begin
        Fail := NewFail;
        Close := NewClose;
        NewNote := NewValue;
    end;

    procedure Reads()
    begin
        Fail := '';
        Close := '';
    end;

    procedure ClosesWith(): Text
    begin
        exit(Close);
    end;

    procedure Value(): Text
    begin
        exit(NewNote);
    end;

    procedure Add(Entry: Text)
    begin
        if Close <> 'S' then
            Seen += Entry;
    end;

    procedure AddError()
    begin
        Seen += '!' + CopyStr(GetLastErrorText(), 1, 70) + '/';
    end;

    procedure Take(): Text
    begin
        exit(Seen);
    end;

    procedure FailAt(Place: Text)
    var
        Row: Record "RKE Row";
    begin
        if (Place = 'E') and (Fail = 'W') then begin
            Row.Id := 99;
            Row.Insert();
            Place := 'W';
        end;
        if Fail <> Place then
            exit;
        Fail := '';
        Error('at %1', Place);
    end;
}

codeunit 95549 "RKE Runner S"
{
    trigger OnRun()
    begin
        Report.RunModal(Report::"RKE Own Report");
    end;
}

codeunit 95546 "RKE Tests S"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RKE Log S";

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_E()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_D()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_A()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_T()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_P()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_N()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('N', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_E()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_D()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_A()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_T()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_P()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_N()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('N', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SRun_Ok_E()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin Report.Run(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SRun_Ok_D()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin Report.Run(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SRun_Ok_A()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin Report.Run(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SRun_Ok_T()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin Report.Run(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SRun_Ok_P()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin Report.Run(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SRun_Ok_N()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('N', 'O'); asserterror begin Report.Run(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SModal_Ok_E()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin Report.RunModal(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SModal_Ok_D()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin Report.RunModal(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SModal_Ok_A()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin Report.RunModal(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SModal_Ok_T()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin Report.RunModal(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SModal_Ok_P()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin Report.RunModal(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_SModal_Ok_N()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('N', 'O'); asserterror begin Report.RunModal(Report::"RKE Own Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_I()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('I', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('!at I/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_I()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('I', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('!at I/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Ok_H()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('H', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Cancel_H()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('H', 'C'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Left_H()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('H', 'L'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Ok_H()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('H', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Cancel_H()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('H', 'C'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Left_H()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('H', 'L'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Run_Cancel_N()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('N', 'C'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_Modal_Cancel_N()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('N', 'C'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_NothingStored_Modal()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); DeleteRows(); asserterror V.RunModal(); Log.AddError(); ReadPage();
        Check('H[0;]r[0;c]!at E/H[0;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_NothingStored_Run()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); DeleteRows(); asserterror V.Run(); Log.AddError(); ReadPage();
        Check('H[0;]r[0;c]!at E/H[0;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_WriteInPre_Modal()
    var
        V: Report "RKE Own Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('W', 'O'); asserterror V.RunModal(); Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(99)));
        Check('H[7;x]r[7;c]!at W/H[7;c]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_PendingWrite_Run()
    var
        V: Report "RKE Own Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin InsertRow(98); V.Run(); Error('done'); end; Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(98)));
        Check('!An error occurred and the transaction is stopped. Contact your adminis/H[7;x]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_PendingWrite_RunNoError()
    var
        V: Report "RKE Own Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('', 'O'); asserterror begin InsertRow(98); V.Run(); Error('done'); end; Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(98)));
        Check('!An error occurred and the transaction is stopped. Contact your adminis/H[7;x]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_PendingWrite_Modal()
    var
        V: Report "RKE Own Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin InsertRow(98); V.RunModal(); Error('done'); end; Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(98)));
        Check('!An error occurred and the transaction is stopped. Contact your adminis/H[7;x]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_TryFunction_Fails()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); Log.Add(Format(TryRun())); Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]No!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_CodeunitRun_Fails()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); Log.Add(Format(Codeunit.Run(Codeunit::"RKE Runner S"))); Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]No!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_DeleteThenError()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('', ''); asserterror begin DeleteOnly(); Error('done'); end; Log.AddError(); ReadPage();
        Check('!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_OkDeleteThenError()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('', 'O'); V.RunModal(); asserterror begin DeleteOnly(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_FailedRunThenDelete()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.AddError(); DeleteRows(); ReadPage();
        Check('H[7;x]r[7;c]!at E/H[0;]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_TwoFailedRuns()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.Start2('E', 'O', 'd'); asserterror V.RunModal(); Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]H[7;c]r[7;d]!at E/H[7;d]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_FailedThenOkRun()
    var
        V: Report "RKE Own Report";
        V2: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.Start2('', 'O', 'd'); V2.RunModal(); ReadPage();
        Check('H[7;x]r[7;c]H[7;c]r[7;d]H[7;d]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_RequestOnly_ThenError()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('', 'O'); asserterror begin if V.RunRequestPage() <> '' then; Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_B1_FailedRun_LastOfTheTest()
    var
        V: Report "RKE Own Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.AddError();
        Check('H[7;x]r[7;c]!at E/');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure S_B2_FailedRun_NextTest()
    var
        V: Report "RKE Own Report";
    begin
        Log.Start('', ''); ReadPage();
        Check('H[7;c]');
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.RunModal(Report::"RKE Own Report");
    end;

    local procedure Prepare()
    var
        Row: Record "RKE Row";
    begin
        Row.DeleteAll();
        InsertRow(1);
        DeleteRows();
        Log.Start2('', 'S', 'x');
        Report.RunModal(Report::"RKE Own Report");
        Commit();
    end;

    local procedure InsertRow(Id: Integer)
    var
        Row: Record "RKE Row";
    begin
        Row.Id := Id;
        Row.Insert();
    end;

    local procedure DeleteRows()
    begin
        DeleteOnly();
        Commit();
    end;

    local procedure DeleteOnly()
    var
        ObjectOptions: Record "Object Options";
    begin
        SetFilters(ObjectOptions);
        ObjectOptions.DeleteAll();
    end;

    local procedure RowCount(): Integer
    var
        ObjectOptions: Record "Object Options";
    begin
        SetFilters(ObjectOptions);
        exit(ObjectOptions.Count());
    end;

    local procedure SetFilters(var ObjectOptions: Record "Object Options")
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RKE Own Report");
    end;

    local procedure ReadPage()
    begin
        Log.Reads();
        asserterror begin
            Report.RunModal(Report::"RKE Own Report");
            Error('end');
        end;
        if GetLastErrorText() <> 'end' then
            Log.AddError();
    end;

    local procedure Check(Expected: Text)
    var
        Got: Text;
    begin
        Got := Log.Take();
        if Got <> Expected then
            Error('[[%1]]', Got);
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "RKE Own Report")
    begin
        Log.Add('H[' + RequestPage.Base.Value() + ';' + RequestPage.Note.Value() + ']');
        if Log.ClosesWith() <> '' then
            RequestPage.Note.SetValue(Log.Value());
        case Log.ClosesWith() of
            '',
            'C':
                RequestPage.Cancel().Invoke();
            'S':
                begin
                    RequestPage.Base.SetValue(7);
                    RequestPage.OK().Invoke();
                end;
            'O':
                RequestPage.OK().Invoke();
        end;
        Log.FailAt('H');
    end;
}

codeunit 95550 "RKE Runner X"
{
    trigger OnRun()
    begin
        Report.RunModal(Report::"RKE Ext Report");
    end;
}

codeunit 95547 "RKE Tests X"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RKE Log X";

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_E()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_D()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_A()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_T()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_P()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_N()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('N', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Ok_E()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Ok_D()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Ok_A()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Ok_T()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Ok_P()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SRun_Ok_E()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin Report.Run(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SRun_Ok_D()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin Report.Run(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SRun_Ok_A()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin Report.Run(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SRun_Ok_T()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin Report.Run(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SRun_Ok_P()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin Report.Run(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SRun_Ok_N()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('N', 'O'); asserterror begin Report.Run(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SModal_Ok_E()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin Report.RunModal(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7]!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SModal_Ok_D()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('D', 'O'); asserterror begin Report.RunModal(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at D/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SModal_Ok_A()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('A', 'O'); asserterror begin Report.RunModal(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at A/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SModal_Ok_T()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('T', 'O'); asserterror begin Report.RunModal(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at T/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_SModal_Ok_P()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('P', 'O'); asserterror begin Report.RunModal(Report::"RKE Ext Report"); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!at P/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_I()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('I', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('!at I/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Ok_I()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('I', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('!at I/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Ok_H()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('H', 'O'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Cancel_H()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('H', 'C'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Left_H()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('H', 'L'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Ok_H()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('H', 'O'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Cancel_H()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('H', 'C'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!at H/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Run_Cancel_N()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('N', 'C'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_Modal_Cancel_N()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('N', 'C'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_NothingStored_Modal()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); DeleteRows(); asserterror V.RunModal(); Log.AddError(); ReadPage();
        Check('H[0;]r[0]!at E/H[0;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_NothingStored_Run()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); DeleteRows(); asserterror V.Run(); Log.AddError(); ReadPage();
        Check('H[0;]r[0]!at E/H[0;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_WriteInPre_Modal()
    var
        V: Report "RKE Ext Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('W', 'O'); asserterror V.RunModal(); Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(99)));
        Check('H[7;x]r[7]!at W/H[7;c]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_PendingWrite_Run()
    var
        V: Report "RKE Ext Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin InsertRow(98); V.Run(); Error('done'); end; Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(98)));
        Check('!An error occurred and the transaction is stopped. Contact your adminis/H[7;x]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_PendingWrite_RunNoError()
    var
        V: Report "RKE Ext Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('', 'O'); asserterror begin InsertRow(98); V.Run(); Error('done'); end; Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(98)));
        Check('!An error occurred and the transaction is stopped. Contact your adminis/H[7;x]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_PendingWrite_Modal()
    var
        V: Report "RKE Ext Report";
        Row: Record "RKE Row";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror begin InsertRow(98); V.RunModal(); Error('done'); end; Log.AddError(); ReadPage(); Log.Add(Format(Row.Get(98)));
        Check('!An error occurred and the transaction is stopped. Contact your adminis/H[7;x]No');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_TryFunction_Fails()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); Log.Add(Format(TryRun())); Log.AddError(); ReadPage();
        Check('H[7;x]r[7]No!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_CodeunitRun_Fails()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); Log.Add(Format(Codeunit.Run(Codeunit::"RKE Runner X"))); Log.AddError(); ReadPage();
        Check('H[7;x]r[7]No!at E/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_DeleteThenError()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('', ''); asserterror begin DeleteOnly(); Error('done'); end; Log.AddError(); ReadPage();
        Check('!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_OkDeleteThenError()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('', 'O'); V.RunModal(); asserterror begin DeleteOnly(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7][c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_FailedRunThenDelete()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.AddError(); DeleteRows(); ReadPage();
        Check('H[7;x]r[7]!at E/H[0;]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_TwoFailedRuns()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.Start2('E', 'O', 'd'); asserterror V.RunModal(); Log.AddError(); ReadPage();
        Check('H[7;x]r[7]H[7;c]r[7]!at E/H[7;d]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_FailedThenOkRun()
    var
        V: Report "RKE Ext Report";
        V2: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.Start2('', 'O', 'd'); V2.RunModal(); ReadPage();
        Check('H[7;x]r[7]H[7;c]r[7][d]H[7;d]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_RequestOnly_ThenError()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('', 'O'); asserterror begin if V.RunRequestPage() <> '' then; Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]!done/H[7;x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_B1_FailedRun_LastOfTheTest()
    var
        V: Report "RKE Ext Report";
    begin
        Prepare(); Log.Start('E', 'O'); asserterror V.RunModal(); Log.AddError();
        Check('H[7;x]r[7]!at E/');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure X_B2_FailedRun_NextTest()
    var
        V: Report "RKE Ext Report";
    begin
        Log.Start('', ''); ReadPage();
        Check('H[7;c]');
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.RunModal(Report::"RKE Ext Report");
    end;

    local procedure Prepare()
    var
        Row: Record "RKE Row";
    begin
        Row.DeleteAll();
        InsertRow(1);
        DeleteRows();
        Log.Start2('', 'S', 'x');
        Report.RunModal(Report::"RKE Ext Report");
        Commit();
    end;

    local procedure InsertRow(Id: Integer)
    var
        Row: Record "RKE Row";
    begin
        Row.Id := Id;
        Row.Insert();
    end;

    local procedure DeleteRows()
    begin
        DeleteOnly();
        Commit();
    end;

    local procedure DeleteOnly()
    var
        ObjectOptions: Record "Object Options";
    begin
        SetFilters(ObjectOptions);
        ObjectOptions.DeleteAll();
    end;

    local procedure RowCount(): Integer
    var
        ObjectOptions: Record "Object Options";
    begin
        SetFilters(ObjectOptions);
        exit(ObjectOptions.Count());
    end;

    local procedure SetFilters(var ObjectOptions: Record "Object Options")
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RKE Ext Report");
    end;

    local procedure ReadPage()
    begin
        Log.Reads();
        asserterror begin
            Report.RunModal(Report::"RKE Ext Report");
            Error('end');
        end;
        if GetLastErrorText() <> 'end' then
            Log.AddError();
    end;

    local procedure Check(Expected: Text)
    var
        Got: Text;
    begin
        Got := Log.Take();
        if Got <> Expected then
            Error('[[%1]]', Got);
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "RKE Ext Report")
    begin
        Log.Add('H[' + RequestPage.Base.Value() + ';' + RequestPage.Note.Value() + ']');
        if Log.ClosesWith() <> '' then
            RequestPage.Note.SetValue(Log.Value());
        case Log.ClosesWith() of
            '',
            'C':
                RequestPage.Cancel().Invoke();
            'S':
                begin
                    RequestPage.Base.SetValue(7);
                    RequestPage.OK().Invoke();
                end;
            'O':
                RequestPage.OK().Invoke();
        end;
        Log.FailAt('H');
    end;
}

codeunit 95548 "RKE Tests L"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RKE Log L";

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure L_Run_Xml_N()
    var
        V: Report "RKE Print Report";
    begin
        Prepare(); Log.Start('N', 'X'); asserterror begin V.Run(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!done/H[7;c]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure L_Modal_Xml_N()
    var
        V: Report "RKE Print Report";
    begin
        Prepare(); Log.Start('N', 'X'); asserterror begin V.RunModal(); Error('done'); end; Log.AddError(); ReadPage();
        Check('H[7;x]r[7;c]!done/H[7;c]');
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.RunModal(Report::"RKE Print Report");
    end;

    local procedure Prepare()
    var
        Row: Record "RKE Row";
    begin
        Row.DeleteAll();
        InsertRow(1);
        DeleteRows();
        Log.Start2('', 'S', 'x');
        Report.RunModal(Report::"RKE Print Report");
        Commit();
    end;

    local procedure InsertRow(Id: Integer)
    var
        Row: Record "RKE Row";
    begin
        Row.Id := Id;
        Row.Insert();
    end;

    local procedure DeleteRows()
    begin
        DeleteOnly();
        Commit();
    end;

    local procedure DeleteOnly()
    var
        ObjectOptions: Record "Object Options";
    begin
        SetFilters(ObjectOptions);
        ObjectOptions.DeleteAll();
    end;

    local procedure RowCount(): Integer
    var
        ObjectOptions: Record "Object Options";
    begin
        SetFilters(ObjectOptions);
        exit(ObjectOptions.Count());
    end;

    local procedure SetFilters(var ObjectOptions: Record "Object Options")
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RKE Print Report");
    end;

    local procedure ReadPage()
    begin
        Log.Reads();
        asserterror begin
            Report.RunModal(Report::"RKE Print Report");
            Error('end');
        end;
        if GetLastErrorText() <> 'end' then
            Log.AddError();
    end;

    local procedure Check(Expected: Text)
    var
        Got: Text;
    begin
        Got := Log.Take();
        if Got <> Expected then
            Error('[[%1]]', Got);
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "RKE Print Report")
    begin
        Log.Add('H[' + RequestPage.Base.Value() + ';' + RequestPage.Note.Value() + ']');
        if Log.ClosesWith() <> '' then
            RequestPage.Note.SetValue(Log.Value());
        case Log.ClosesWith() of
            '',
            'C':
                RequestPage.Cancel().Invoke();
            'S':
                begin
                    RequestPage.Base.SetValue(7);
                    RequestPage.SaveAsXml('erp-parameters.xml', 'erp-data.xml');
                end;
            'V':
                RequestPage.Preview().Invoke();
            'R':
                RequestPage.Print().Invoke();
            'X':
                RequestPage.SaveAsXml('erp-parameters.xml', 'erp-data.xml');
            'P':
                RequestPage.SaveAsPdf('erp.pdf');
        end;
        Log.FailAt('H');
    end;
}

page 95545 "RKE Page"
{
    PageType = StandardDialog;
    SaveValues = true;
    layout
    {
        area(Content)
        {
            field(Note; Note) { ApplicationArea = All; }
        }
    }

    var
        Note: Text[30];
}

codeunit 95551 "RKE Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RKE Log P";

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure G_Page_OkThenError()
    begin
        Prepare();
        Log.Start('', 'O');
        asserterror begin
            Page.RunModal(Page::"RKE Page");
            Error('done');
        end;
        ReadPage();
        Check('H[x]H[x]');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure G_Page_OkCommitThenError()
    begin
        Prepare();
        Log.Start('', 'O');
        asserterror begin
            Page.RunModal(Page::"RKE Page");
            Commit();
            Error('done');
        end;
        ReadPage();
        Check('H[x]H[c]');
    end;

    local procedure Prepare()
    begin
        Log.Start2('', 'S', 'x');
        Page.RunModal(Page::"RKE Page");
        Commit();
    end;

    local procedure ReadPage()
    begin
        Log.Reads();
        Page.RunModal(Page::"RKE Page");
    end;

    local procedure Check(Expected: Text)
    var
        Got: Text;
    begin
        Got := Log.Take();
        if Got <> Expected then
            Error('[[%1]]', Got);
    end;

    [ModalPageHandler]
    procedure PageHandler(var TestDialog: TestPage "RKE Page")
    begin
        Log.Add('H[' + TestDialog.Note.Value() + ']');
        if Log.ClosesWith() = '' then
            TestDialog.Cancel().Invoke()
        else begin
            TestDialog.Note.SetValue(Log.Value());
            TestDialog.OK().Invoke();
        end;
    end;
}
