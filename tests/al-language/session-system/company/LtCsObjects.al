// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: none (objects of this file only); the Probe Observer (codeunit 69160) is used by the test files
// Probe: objects for LtCsCombinedTests.al and LtCsModeTests.al (al-runner issue 9687): which table insert subscribers Database.CopyCompany raises.
//   "LT CS Row" is a per company table copied with the company; "LT CS Table Log" is one table for all companies.
//   "LT CS Event Log" (SingleInstance) collects what the static and the manual subscribers saw, in call order.
//   "LT CS Static Subs" subscribes without a binding to the Company and "LT CS Row" insert events in the shapes no parameter, Rec, Rec and RunTrigger.
//   "LT CS Manual A", "B" and "C" are the same events bound by the test around the copy; "LT CS Mode Subs" is one bound subscriber pair whose mode
//   says what it does besides logging (set a field, raise an error, read a table, write a table, commit, insert a company).
// BC versions: 27 - 29
// singleinstance-shared-on-purpose: one log, read by the scenarios of LtCsCombinedTests.al; every scenario starts it with Start() and reads it only after its own copy.

table 80250 "LT CS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

table 80251 "LT CS Table Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Entry No"; Integer) { AutoIncrement = true; }
        field(2; Line; Text[250]) { }
    }

    keys
    {
        key(PK; "Entry No") { Clustered = true; }
    }
}

codeunit 80252 "LT CS Event Log"
{
    SingleInstance = true;

    var
        Session: Text;
        Lines: Text;

    // Start a log: Name is the company the test runs in.
    procedure Start(SessionCompany: Text)
    begin
        Session := SessionCompany;
        Lines := '';
    end;

    procedure Add(Who: Text; Rec: Record Company; HasRec: Boolean; HasRunTrigger: Boolean; RunTrigger: Boolean)
    var
        Line: Text;
    begin
        Line := Who + ' cn=' + Place(CompanyName());
        if HasRec then
            Line += ' rec=' + Place(Rec.Name) + ' id=' + Format(IsNullGuid(Rec.Id));
        if HasRunTrigger then
            Line += ' rt=' + Format(RunTrigger);
        Lines += Line + ';';
    end;

    procedure AddRow(Who: Text; HasRec: Boolean; Rec: Record "LT CS Row"; HasRunTrigger: Boolean; RunTrigger: Boolean)
    var
        Line: Text;
    begin
        Line := Who + ' cn=' + Place(CompanyName());
        if HasRec then
            Line += ' no=' + Format(Rec.No);
        if HasRunTrigger then
            Line += ' rt=' + Format(RunTrigger);
        Lines += Line + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;

    procedure Place(Name: Text): Text
    begin
        if Name = Session then
            exit('session');
        exit(Name);
    end;
}

// Subscribers without a binding: they run for every insert of a Company or an LT CS Row of any test of the app.
codeunit 80253 "LT CS Static Subs"
{
    var
        Log: Codeunit "LT CS Event Log";
        NoRec: Record Company;
        NoRow: Record "LT CS Row";

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore0()
    begin
        Log.Add('static before0', NoRec, false, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore1(var Rec: Record Company)
    begin
        Log.Add('static before1', Rec, true, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('static before2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter0()
    begin
        Log.Add('static after0', NoRec, false, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter1(var Rec: Record Company)
    begin
        Log.Add('static after1', Rec, true, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('static after2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore0()
    begin
        Log.AddRow('static row before0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore1(var Rec: Record "LT CS Row")
    begin
        Log.AddRow('static row before1', true, Rec, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('static row before2', true, Rec, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter0()
    begin
        Log.AddRow('static row after0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter1(var Rec: Record "LT CS Row")
    begin
        Log.AddRow('static row after1', true, Rec, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('static row after2', true, Rec, true, RunTrigger);
    end;
}

// Manual, bound by the test around the copy. A has every shape (and two subscribers for one event); B and C one pair each, to see the order of several.
codeunit 80254 "LT CS Manual A"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT CS Event Log";
        NoRec: Record Company;
        NoRow: Record "LT CS Row";

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore0()
    begin
        Log.Add('manualA before0', NoRec, false, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore1(var Rec: Record Company)
    begin
        Log.Add('manualA before1', Rec, true, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA before2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2Again(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA before2 again', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter0()
    begin
        Log.Add('manualA after0', NoRec, false, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter1(var Rec: Record Company)
    begin
        Log.Add('manualA after1', Rec, true, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA after2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2Again(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA after2 again', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore0()
    begin
        Log.AddRow('manualA row before0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('manualA row before2', true, Rec, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter0()
    begin
        Log.AddRow('manualA row after0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('manualA row after2', true, Rec, true, RunTrigger);
    end;
}

codeunit 80255 "LT CS Manual B"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT CS Event Log";

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualB before2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualB after2', Rec, true, true, RunTrigger);
    end;
}

codeunit 80256 "LT CS Manual C"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT CS Event Log";

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualC before2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualC after2', Rec, true, true, RunTrigger);
    end;
}

// Bound around the copy only; keeps its own log (a plain variable). Mode: what the subscriber does besides logging.
codeunit 80257 "LT CS Mode Subs"
{
    EventSubscriberInstance = Manual;

    var
        BeforeMode: Text;
        AfterMode: Text;
        EventLog: Text;

    procedure SetModes(NewBeforeMode: Text; NewAfterMode: Text)
    begin
        BeforeMode := NewBeforeMode;
        AfterMode := NewAfterMode;
    end;

    procedure GetLog(): Text
    begin
        exit(EventLog);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert(var Rec: Record Company; RunTrigger: Boolean)
    var
        Row: Record "LT CS Row";
        Log: Record "LT CS Table Log";
        Other: Record Company;
    begin
        EventLog += 'before ' + Rec.Name + ';';
        if Has(BeforeMode, 'set display name') then
            Rec."Display Name" := 'LT CS set in before';
        if Has(BeforeMode, 'error') then
            Error('LT CS before error');
        if Has(BeforeMode, 'read rows') then
            EventLog += 'rows ' + Format(Row.Count()) + ' in ' + Rec.Name + ' ' + Format(RowsOf(Rec.Name)) + ';';
        if Has(BeforeMode, 'read company') then
            EventLog += 'company get ' + Format(Other.Get(Rec.Name)) + ';';
        if Has(BeforeMode, 'write table') then begin
            Log.Line := 'before';
            Log.Insert();
        end;
        if Has(BeforeMode, 'commit') then
            Commit();
        if Has(BeforeMode, 'set profile') then
            Rec."Business Profile Id" := 'LT CS profile';
        if Has(BeforeMode, 'set name') then
            Rec.Name := 'LT CS Renamed';
        if Has(BeforeMode, 'set evaluation') then
            Rec."Evaluation Company" := not Rec."Evaluation Company";
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter0()
    begin
        Log.Add('static after0', NoRec, false, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter1(var Rec: Record Company)
    begin
        Log.Add('static after1', Rec, true, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('static after2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore0()
    begin
        Log.AddRow('static row before0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore1(var Rec: Record "LT CS Row")
    begin
        Log.AddRow('static row before1', true, Rec, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('static row before2', true, Rec, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter0()
    begin
        Log.AddRow('static row after0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter1(var Rec: Record "LT CS Row")
    begin
        Log.AddRow('static row after1', true, Rec, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('static row after2', true, Rec, true, RunTrigger);
    end;
}

// Manual, bound by the test around the copy. A has every shape (and two subscribers for one event); B and C one pair each, to see the order of several.
codeunit 80254 "LT CS Manual A"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT CS Event Log";
        NoRec: Record Company;
        NoRow: Record "LT CS Row";

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore0()
    begin
        Log.Add('manualA before0', NoRec, false, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore1(var Rec: Record Company)
    begin
        Log.Add('manualA before1', Rec, true, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA before2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2Again(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA before2 again', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter0()
    begin
        Log.Add('manualA after0', NoRec, false, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter1(var Rec: Record Company)
    begin
        Log.Add('manualA after1', Rec, true, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA after2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2Again(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualA after2 again', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore0()
    begin
        Log.AddRow('manualA row before0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBefore2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('manualA row before2', true, Rec, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter0()
    begin
        Log.AddRow('manualA row after0', false, NoRow, false, false);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfter2(var Rec: Record "LT CS Row"; RunTrigger: Boolean)
    begin
        Log.AddRow('manualA row after2', true, Rec, true, RunTrigger);
    end;
}

codeunit 80255 "LT CS Manual B"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT CS Event Log";

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualB before2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualB after2', Rec, true, true, RunTrigger);
    end;
}

codeunit 80256 "LT CS Manual C"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT CS Event Log";

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBefore2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualC before2', Rec, true, true, RunTrigger);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfter2(var Rec: Record Company; RunTrigger: Boolean)
    begin
        Log.Add('manualC after2', Rec, true, true, RunTrigger);
    end;
}

// Bound around the copy only; keeps its own log (a plain variable). Mode: what the subscriber does besides logging.
codeunit 80257 "LT CS Mode Subs"
{
    EventSubscriberInstance = Manual;

    var
        BeforeMode: Text;
        AfterMode: Text;
        EventLog: Text;

    procedure SetModes(NewBeforeMode: Text; NewAfterMode: Text)
    begin
        BeforeMode := NewBeforeMode;
        AfterMode := NewAfterMode;
    end;

    procedure GetLog(): Text
    begin
        exit(EventLog);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert(var Rec: Record Company; RunTrigger: Boolean)
    var
        Row: Record "LT CS Row";
        Log: Record "LT CS Table Log";
        Other: Record Company;
    begin
        EventLog += 'before ' + Rec.Name + ';';
        case BeforeMode of
            'set display name':
                Rec."Display Name" := 'LT CS set in before';
            'error':
                Error('LT CS before error');
            'read rows':
                EventLog += 'rows ' + Format(Row.Count()) + ' in ' + Rec.Name + ' ' + Format(RowsOf(Rec.Name)) + ';';
            'read company':
                EventLog += 'company get ' + Format(Other.Get(Rec.Name)) + ';';
            'write table':
                begin
                    Log.Line := 'before';
                    Log.Insert();
                end;
            'commit':
                Commit();
            'set profile':
                Rec."Business Profile Id" := 'LT CS profile';
            'set name':
                Rec.Name := 'LT CS Renamed';
            'set evaluation':
                Rec."Evaluation Company" := not Rec."Evaluation Company";
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsert(var Rec: Record Company; RunTrigger: Boolean)
    var
        Log: Record "LT CS Table Log";
        Other: Record Company;
        Nested: Record Company;
    begin
        EventLog += 'after ' + Rec.Name + ';';
        if Has(AfterMode, 'error') then
            Error('LT CS after error');
        if Has(AfterMode, 'read rows') then
            EventLog += 'rows in ' + Rec.Name + ' ' + Format(RowsOf(Rec.Name)) + ';';
        if Has(AfterMode, 'read company') then
            EventLog += 'company get ' + Format(Other.Get(Rec.Name)) + ' ' + Other."Display Name" + ';';
        if Has(AfterMode, 'write table') then begin
            Log.Line := 'after';
            Log.Insert();
        end;
        if Has(AfterMode, 'commit') then
            Commit();
        if Has(AfterMode, 'modify') then begin
            Rec."Display Name" := 'LT CS set in after';
            EventLog += 'modify ' + Format(Rec.Modify()) + ';';
        end;
        if Has(AfterMode, 'nested') then
            if Rec.Name <> 'LT CS Nested' then begin
                Nested.Init();
                Nested.Name := 'LT CS Nested';
                Nested.Insert();
            end else
                EventLog += 'nested ' + Format(RunTrigger) + ';';
    end;

    // The modes of one event are a list separated by semicolons.
    local procedure Has(Modes: Text; Mode: Text): Boolean
    begin
        exit((';' + Modes + ';').Contains(';' + Mode + ';'));
    end;

    local procedure RowsOf(CompanyToRead: Text): Integer
    var
        Row: Record "LT CS Row";
    begin
        Row.ChangeCompany(CompanyToRead);
        exit(Row.Count());
    end;
}

codeunit 80258 "LT CS Copy Runner"
{
    var
        SourceName: Text;
        DestinationName: Text;

    procedure Setup(Source: Text; Destination: Text)
    begin
        SourceName := Source;
        DestinationName := Destination;
    end;

    trigger OnRun()
    begin
        Database.CopyCompany(SourceName, DestinationName);
    end;
}

codeunit 80259 "LT CS Helper"
{
    procedure DropCompany(Name: Text)
    var
        Company: Record Company;
    begin
        if Company.Get(Name) then
            Company.Delete(true);
    end;

    // A source company with one LT CS Row row.
    procedure MakeSource(Name: Text)
    var
        Company: Record Company;
        Row: Record "LT CS Row";
    begin
        Company.Init();
        Company.Name := CopyStr(Name, 1, MaxStrLen(Company.Name));
        Company."Display Name" := 'LT CS Source Display';
        Company."Evaluation Company" := true;
        Company.Insert();
        Row.ChangeCompany(Name);
        Row.Init();
        Row.No := 1;
        Row.Name := 'row 1';
        Row.Insert();
    end;

    // Database.CopyCompany in a codeunit run, so an error becomes the return value.
    procedure CopyIt(Source: Text; Destination: Text): Boolean
    var
        Runner: Codeunit "LT CS Copy Runner";
    begin
        Runner.Setup(Source, Destination);
        exit(Runner.Run());
    end;

    // The number of LT CS Row rows of the company, -1 when there is no such company.
    procedure RowsOf(CompanyToRead: Text): Integer
    var
        Company: Record Company;
        Row: Record "LT CS Row";
    begin
        if not Company.Get(CompanyToRead) then
            exit(-1);
        Row.ChangeCompany(CompanyToRead);
        exit(Row.Count());
    end;
}

// The steps of one scenario of LtCsModeTests.al: a copy with the Before and After modes bound; observes the subscriber's log, the result and the new company.
codeunit 80282 "LT CS Mode Steps"
{
    var
        Helper: Codeunit "LT CS Helper";

    procedure CopyWith(var Observer: Codeunit "Probe Observer"; N: Integer; BeforeMode: Text; AfterMode: Text)
    var
        Subs: Codeunit "LT CS Mode Subs";
        Company: Record Company;
        TableLog: Record "LT CS Table Log";
        Source: Text;
        Destination: Text;
        Lines: Text;
    begin
        Source := 'LT CS M' + Format(N) + ' Src';
        Destination := 'LT CS M' + Format(N) + ' Dst';
        Helper.DropCompany(Source);
        Helper.DropCompany(Destination);
        Helper.DropCompany('LT CS Renamed');
        Helper.DropCompany('LT CS Nested');
        TableLog.DeleteAll();
        Helper.MakeSource(Source);
        Commit();
        Subs.SetModes(BeforeMode, AfterMode);
        BindSubscription(Subs);
        if Helper.CopyIt(Source, Destination) then
            Observer.Observe('copy', 'no error')
        else
            Observer.ObserveError('copy');
        UnbindSubscription(Subs);
        Observer.Observe('log', Subs.GetLog());
        Observer.Observe('destination exists', Format(Company.Get(Destination)));
        if Company.Get(Destination) then begin
            Observer.Observe('destination display name', Company."Display Name");
            Observer.Observe('destination business profile id', Company."Business Profile Id");
            Observer.Observe('destination evaluation', Format(Company."Evaluation Company"));
        end;
        Observer.Observe('destination rows', Format(Helper.RowsOf(Destination)));
        Observer.Observe('renamed exists', Format(Company.Get('LT CS Renamed')));
        Observer.Observe('nested exists', Format(Company.Get('LT CS Nested')));
        Observer.Observe('table log rows', Format(TableLog.Count()));
        TableLog.SetCurrentKey("Entry No");
        if TableLog.FindSet() then
            repeat
                Lines += TableLog.Line + ';';
            until TableLog.Next() = 0;
        Observer.Observe('table log lines', Lines);
        Helper.DropCompany(Source);
        Helper.DropCompany(Destination);
        Helper.DropCompany('LT CS Renamed');
        Helper.DropCompany('LT CS Nested');
        TableLog.DeleteAll();
        Commit();
    end;
}
