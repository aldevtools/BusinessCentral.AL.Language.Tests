// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 80571-80576 (tables, step codeunits), test codeunits 80578-80580
// local object: the narrow and wide batch tables, the template row and their triggers are the shape under test.
// Probe: AL Runner issue 10600, journal shape: a journal batch table (OnInsert reads the template row; 22 fields = narrow, buffer of 5; 50
// fields = wide, buffer of 4) is Inserted; what SystemRowVersion of the Insert's record, of a re-read and of other rows shows, and how it relates
// to the template row, to journal lines written between the Insert and the read, and to Database.LastUsedRowVersion(). Values are relations
// (greater, same, less), never raw numbers. Names: Journal_<prelude>_<ahead>_<read>_<Before|NoBefore>.
// - Prelude: Tmplwait = template Inserted without Commit, batch Insert(true) (OnInsert Gets the template); Tmplsent = template committed first;
//   Notrig = batch Insert(false), no OnInsert, template keeps waiting. Ahead = what runs between the batch Insert and the read: None, Lineget (line
//   Insert + Get), Linemodify (line Insert + Get + Modify), Line5 (five line Inserts), Commit, Linemodcommit, BatchN (N batch rows in all).
//   Read = the Insert's own record, Get, FindFirst, FindSet, RecordRef FindFirst with Field(0). Before = SystemRowVersion of the Insert's record
//   is read right after the Insert, before Ahead.
// - A waiting row has no version of its own. Reading SystemRowVersion of the Insert's record sends the batch table's waiting rows: the value is
//   above 0 and the same on a re-read. With Before, that send happens before the lines, so the batch version is below the lines written after it;
//   without Before, the first read after the lines comes later and the version is above them.
// - Every read form (own, Get, FindFirst, FindSet, RecordRef) gives the same relations for one row, narrow and wide alike.
// - With OnInsert reading the template, the template row is sent before the batch row (v/tmpl greater). With Insert(false) the template keeps
//   waiting and is sent by its own later read, so the batch row is below it (Notrig, v/tmpl less).
// - Several batch rows waiting: the Insert's own record shows the version of the LAST row inserted (v/batch2 same, or below the last row of a
//   larger batch); a Get of the first row afterwards gives a lower one (again/v less). A full buffer (5 rows narrow, 4 wide, see
//   RowVersionInsertBuffer.al) sends by itself.
// - Commit() ahead of the read sends the waiting rows without a line (LastUsedRowVersion equals the batch version).
// Measured on BC 27.5, 28.5 and 29.0 on Linux (standalone app): the same on all three versions, no version guard. Every test runs up to four
// times, because another session's write can add one to a rise; a difference that is the same on every attempt fails.
// Not measured: more than 6 batch rows on the narrow table, more than 5 on the wide one, journal tables with table extensions, two companies.
// BC versions: 27+


table 80571 "RVJ Template"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Code[10]) { }
        field(2; Description; Text[80]) { }
    }

    keys
    {
        key(PK; Name) { Clustered = true; }
    }
}

table 80572 "RVJ Batch"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Journal Template Name"; Code[10]) { TableRelation = "RVJ Template"; }
        field(2; Name; Code[10]) { }
        field(3; Description; Text[100]) { }
        field(4; "Filler 04"; Decimal) { }
        field(5; "Filler 05"; Code[10]) { }
        field(6; "Filler 06"; Integer) { }
        field(7; "Filler 07"; Text[30]) { }
        field(8; "Filler 08"; Boolean) { }
        field(9; "Filler 09"; Decimal) { }
        field(10; "Filler 10"; Code[10]) { }
        field(11; "Filler 11"; Integer) { }
        field(12; "Filler 12"; Text[30]) { }
        field(13; "Filler 13"; Boolean) { }
        field(14; "Filler 14"; Decimal) { }
        field(15; "Filler 15"; Code[10]) { }
        field(16; "Filler 16"; Integer) { }
        field(17; "Filler 17"; Text[30]) { }
        field(18; "Filler 18"; Boolean) { }
        field(19; "Filler 19"; Decimal) { }
        field(20; "Filler 20"; Code[10]) { }
        field(21; "Filler 21"; Integer) { }
        field(22; "Filler 22"; Text[30]) { }
    }

    keys
    {
        key(PK; "Journal Template Name", Name) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Template: Record "RVJ Template";
    begin
        LockTable();
        Template.Get("Journal Template Name");
    end;
}

table 80573 "RVJ Batch Wide"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Journal Template Name"; Code[10]) { TableRelation = "RVJ Template"; }
        field(2; Name; Code[10]) { }
        field(3; Description; Text[100]) { }
        field(4; "Filler 04"; Decimal) { }
        field(5; "Filler 05"; Code[10]) { }
        field(6; "Filler 06"; Integer) { }
        field(7; "Filler 07"; Text[30]) { }
        field(8; "Filler 08"; Boolean) { }
        field(9; "Filler 09"; Decimal) { }
        field(10; "Filler 10"; Code[10]) { }
        field(11; "Filler 11"; Integer) { }
        field(12; "Filler 12"; Text[30]) { }
        field(13; "Filler 13"; Boolean) { }
        field(14; "Filler 14"; Decimal) { }
        field(15; "Filler 15"; Code[10]) { }
        field(16; "Filler 16"; Integer) { }
        field(17; "Filler 17"; Text[30]) { }
        field(18; "Filler 18"; Boolean) { }
        field(19; "Filler 19"; Decimal) { }
        field(20; "Filler 20"; Code[10]) { }
        field(21; "Filler 21"; Integer) { }
        field(22; "Filler 22"; Text[30]) { }
        field(23; "Filler 23"; Boolean) { }
        field(24; "Filler 24"; Decimal) { }
        field(25; "Filler 25"; Code[10]) { }
        field(26; "Filler 26"; Integer) { }
        field(27; "Filler 27"; Text[30]) { }
        field(28; "Filler 28"; Boolean) { }
        field(29; "Filler 29"; Decimal) { }
        field(30; "Filler 30"; Code[10]) { }
        field(31; "Filler 31"; Integer) { }
        field(32; "Filler 32"; Text[30]) { }
        field(33; "Filler 33"; Boolean) { }
        field(34; "Filler 34"; Decimal) { }
        field(35; "Filler 35"; Code[10]) { }
        field(36; "Filler 36"; Integer) { }
        field(37; "Filler 37"; Text[30]) { }
        field(38; "Filler 38"; Boolean) { }
        field(39; "Filler 39"; Decimal) { }
        field(40; "Filler 40"; Code[10]) { }
        field(41; "Filler 41"; Integer) { }
        field(42; "Filler 42"; Text[30]) { }
        field(43; "Filler 43"; Boolean) { }
        field(44; "Filler 44"; Decimal) { }
        field(45; "Filler 45"; Code[10]) { }
        field(46; "Filler 46"; Integer) { }
        field(47; "Filler 47"; Text[30]) { }
        field(48; "Filler 48"; Boolean) { }
        field(49; "Filler 49"; Decimal) { }
        field(50; "Filler 50"; Code[10]) { }
    }

    keys
    {
        key(PK; "Journal Template Name", Name) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Template: Record "RVJ Template";
    begin
        LockTable();
        Template.Get("Journal Template Name");
    end;
}

table 80574 "RVJ Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Journal Template Name"; Code[10]) { }
        field(2; "Journal Batch Name"; Code[10]) { }
        field(3; "Line No."; Integer) { }
        field(4; Description; Text[100]) { }
    }

    keys
    {
        key(PK; "Journal Template Name", "Journal Batch Name", "Line No.") { Clustered = true; }
    }
}

codeunit 80575 "RVJ Steps"
{
    procedure Rel(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    procedure Clean()
    var
        Template: Record "RVJ Template";
        Batch: Record "RVJ Batch";
        Line: Record "RVJ Line";
    begin
        Line.DeleteAll();
        Batch.DeleteAll();
        Template.DeleteAll();
        Commit();
    end;

    local procedure InsertLine(No: Integer)
    var
        Line: Record "RVJ Line";
    begin
        Line.Init();
        Line."Journal Template Name" := 'T1';
        Line."Journal Batch Name" := 'B1';
        Line."Line No." := No;
        Line.Insert();
    end;

    // Prelude: tmplwait = the template row waits and the batch's OnInsert (Get of the template) sends it; tmplsent = the template was
    // committed before; notrig = Insert(false), no OnInsert, the template row keeps waiting.
    // Ahead: what happens after the batch Insert and before the read: none, lineget (Insert + Get of a line), linemodify (Insert +
    // Modify of a line), line5 (five line Inserts), commit, linemodcommit (Insert + Modify + Commit), batchN (N batch rows in all, B2 to BN inserted after B1).
    // Read: own (the Insert's record variable), get, findfirst, findset (a fresh variable), recref (RecordRef FindFirst, Field(0)).
    procedure Run(var Observer: Codeunit "Probe Observer"; Prelude: Text; Ahead: Text; Read: Text; BeforeRead: Boolean)
    var
        Template: Record "RVJ Template";
        Batch: Record "RVJ Batch";
        Batch2: Record "RVJ Batch";
        Fresh: Record "RVJ Batch";
        Again: Record "RVJ Batch";
        Line: Record "RVJ Line";
        Tmpl: Record "RVJ Template";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Before: BigInteger;
        V: BigInteger;
        I: Integer;
        Count: Integer;
    begin
        Clean();
        Template.Init();
        Template.Name := 'T1';
        Template.Insert();
        if Prelude = 'tmplsent' then
            Commit();
        Batch.Init();
        Batch."Journal Template Name" := 'T1';
        Batch.Name := 'B1';
        Batch.Insert(Prelude <> 'notrig');
        if BeforeRead then begin
            Before := Batch.SystemRowVersion;
            Observer.Observe('before/0', Rel(Before, 0));
        end;
        case Ahead of
            'lineget':
                begin
                    InsertLine(1);
                    Line.Get('T1', 'B1', 1);
                end;
            'linemodify', 'linemodcommit':
                begin
                    InsertLine(1);
                    Line.Get('T1', 'B1', 1);
                    Line.Description := 'changed';
                    Line.Modify();
                    if Ahead = 'linemodcommit' then
                        Commit();
                end;
            'line5':
                for I := 1 to 5 do
                    InsertLine(I);
            'commit':
                Commit();
        end;
        if Ahead.StartsWith('batch') then begin
            Evaluate(Count, Ahead.Substring(6));
            for I := 2 to Count do begin
                Batch2.Init();
                Batch2."Journal Template Name" := 'T1';
                Batch2.Name := 'B' + Format(I);
                Batch2.Insert(Prelude <> 'notrig');
            end;
        end;
        case Read of
            'own':
                V := Batch.SystemRowVersion;
            'get':
                begin
                    Fresh.Get('T1', 'B1');
                    V := Fresh.SystemRowVersion;
                end;
            'findfirst':
                begin
                    Fresh.FindFirst();
                    V := Fresh.SystemRowVersion;
                end;
            'findset':
                begin
                    Fresh.SetRange("Journal Template Name", 'T1');
                    Fresh.SetRange(Name, 'B1');
                    Fresh.FindSet();
                    V := Fresh.SystemRowVersion;
                end;
            'recref':
                begin
                    RecRef.Open(Database::"RVJ Batch");
                    RecRef.FindFirst();
                    FldRef := RecRef.Field(0);
                    V := FldRef.Value();
                end;
        end;
        Observer.Observe('v/0', Rel(V, 0));
        if BeforeRead then
            Observer.Observe('v/before', Rel(V, Before));
        Observer.Observe('lur/v', Rel(Database.LastUsedRowVersion(), V));
        Tmpl.Get('T1');
        Observer.Observe('v/tmpl', Rel(V, Tmpl.SystemRowVersion));
        if Ahead in ['lineget', 'linemodify', 'linemodcommit'] then begin
            Line.Get('T1', 'B1', 1);
            Observer.Observe('v/line', Rel(V, Line.SystemRowVersion));
            Observer.Observe('tmpl/line', Rel(Tmpl.SystemRowVersion, Line.SystemRowVersion));
        end;
        if Ahead = 'line5' then begin
            Line.Get('T1', 'B1', 1);
            Observer.Observe('v/line1', Rel(V, Line.SystemRowVersion));
            Line.Get('T1', 'B1', 5);
            Observer.Observe('v/line5', Rel(V, Line.SystemRowVersion));
        end;
        if Ahead.StartsWith('batch') then begin
            Batch2.Get('T1', 'B2');
            Observer.Observe('v/batch2', Rel(V, Batch2.SystemRowVersion));
            if Count > 2 then begin
                Batch2.Get('T1', 'B' + Format(Count));
                Observer.Observe('v/batchlast', Rel(V, Batch2.SystemRowVersion));
            end;
        end;
        Again.Get('T1', 'B1');
        Observer.Observe('again/v', Rel(Again.SystemRowVersion, V));
        Clean();
    end;
}

codeunit 80576 "RVJ Steps Wide"
{
    procedure Rel(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    procedure Clean()
    var
        Template: Record "RVJ Template";
        Batch: Record "RVJ Batch Wide";
        Line: Record "RVJ Line";
    begin
        Line.DeleteAll();
        Batch.DeleteAll();
        Template.DeleteAll();
        Commit();
    end;

    local procedure InsertLine(No: Integer)
    var
        Line: Record "RVJ Line";
    begin
        Line.Init();
        Line."Journal Template Name" := 'T1';
        Line."Journal Batch Name" := 'B1';
        Line."Line No." := No;
        Line.Insert();
    end;

    // Prelude: tmplwait = the template row waits and the batch's OnInsert (Get of the template) sends it; tmplsent = the template was
    // committed before; notrig = Insert(false), no OnInsert, the template row keeps waiting.
    // Ahead: what happens after the batch Insert and before the read: none, lineget (Insert + Get of a line), linemodify (Insert +
    // Modify of a line), line5 (five line Inserts), commit, linemodcommit (Insert + Modify + Commit), batchN (N batch rows in all, B2 to BN inserted after B1).
    // Read: own (the Insert's record variable), get, findfirst, findset (a fresh variable), recref (RecordRef FindFirst, Field(0)).
    procedure Run(var Observer: Codeunit "Probe Observer"; Prelude: Text; Ahead: Text; Read: Text; BeforeRead: Boolean)
    var
        Template: Record "RVJ Template";
        Batch: Record "RVJ Batch Wide";
        Batch2: Record "RVJ Batch Wide";
        Fresh: Record "RVJ Batch Wide";
        Again: Record "RVJ Batch Wide";
        Line: Record "RVJ Line";
        Tmpl: Record "RVJ Template";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Before: BigInteger;
        V: BigInteger;
        I: Integer;
        Count: Integer;
    begin
        Clean();
        Template.Init();
        Template.Name := 'T1';
        Template.Insert();
        if Prelude = 'tmplsent' then
            Commit();
        Batch.Init();
        Batch."Journal Template Name" := 'T1';
        Batch.Name := 'B1';
        Batch.Insert(Prelude <> 'notrig');
        if BeforeRead then begin
            Before := Batch.SystemRowVersion;
            Observer.Observe('before/0', Rel(Before, 0));
        end;
        case Ahead of
            'lineget':
                begin
                    InsertLine(1);
                    Line.Get('T1', 'B1', 1);
                end;
            'linemodify', 'linemodcommit':
                begin
                    InsertLine(1);
                    Line.Get('T1', 'B1', 1);
                    Line.Description := 'changed';
                    Line.Modify();
                    if Ahead = 'linemodcommit' then
                        Commit();
                end;
            'line5':
                for I := 1 to 5 do
                    InsertLine(I);
            'commit':
                Commit();
        end;
        if Ahead.StartsWith('batch') then begin
            Evaluate(Count, Ahead.Substring(6));
            for I := 2 to Count do begin
                Batch2.Init();
                Batch2."Journal Template Name" := 'T1';
                Batch2.Name := 'B' + Format(I);
                Batch2.Insert(Prelude <> 'notrig');
            end;
        end;
        case Read of
            'own':
                V := Batch.SystemRowVersion;
            'get':
                begin
                    Fresh.Get('T1', 'B1');
                    V := Fresh.SystemRowVersion;
                end;
            'findfirst':
                begin
                    Fresh.FindFirst();
                    V := Fresh.SystemRowVersion;
                end;
            'findset':
                begin
                    Fresh.SetRange("Journal Template Name", 'T1');
                    Fresh.SetRange(Name, 'B1');
                    Fresh.FindSet();
                    V := Fresh.SystemRowVersion;
                end;
            'recref':
                begin
                    RecRef.Open(Database::"RVJ Batch Wide");
                    RecRef.FindFirst();
                    FldRef := RecRef.Field(0);
                    V := FldRef.Value();
                end;
        end;
        Observer.Observe('v/0', Rel(V, 0));
        if BeforeRead then
            Observer.Observe('v/before', Rel(V, Before));
        Observer.Observe('lur/v', Rel(Database.LastUsedRowVersion(), V));
        Tmpl.Get('T1');
        Observer.Observe('v/tmpl', Rel(V, Tmpl.SystemRowVersion));
        if Ahead in ['lineget', 'linemodify', 'linemodcommit'] then begin
            Line.Get('T1', 'B1', 1);
            Observer.Observe('v/line', Rel(V, Line.SystemRowVersion));
            Observer.Observe('tmpl/line', Rel(Tmpl.SystemRowVersion, Line.SystemRowVersion));
        end;
        if Ahead = 'line5' then begin
            Line.Get('T1', 'B1', 1);
            Observer.Observe('v/line1', Rel(V, Line.SystemRowVersion));
            Line.Get('T1', 'B1', 5);
            Observer.Observe('v/line5', Rel(V, Line.SystemRowVersion));
        end;
        if Ahead.StartsWith('batch') then begin
            Batch2.Get('T1', 'B2');
            Observer.Observe('v/batch2', Rel(V, Batch2.SystemRowVersion));
            if Count > 2 then begin
                Batch2.Get('T1', 'B' + Format(Count));
                Observer.Observe('v/batchlast', Rel(V, Batch2.SystemRowVersion));
            end;
        end;
        Again.Get('T1', 'B1');
        Observer.Observe('again/v', Rel(Again.SystemRowVersion, V));
        Clean();
    end;
}

codeunit 80578 "RVJ Narrow Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure Journal_Tmplwait_None_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Findset_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Findset_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Findset_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Findset_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'findset', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Findset_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Findset_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Findset_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Findset_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'findset', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Recref_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Recref_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Recref_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Recref_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'recref', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Recref_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Recref_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Recref_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Recref_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'recref', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Findset_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Findset_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Findset_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Findset_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'findset', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Findset_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Findset_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Findset_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Findset_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'findset', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Recref_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Recref_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Recref_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Recref_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'recref', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Recref_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Recref_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Recref_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Recref_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'recref', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Findset_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Findset_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Findset_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Findset_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'findset', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Findset_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Findset_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Findset_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Findset_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'findset', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Recref_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Recref_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Recref_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Recref_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'recref', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Recref_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Recref_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Recref_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Recref_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'recref', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'greater');
        Observer.Expect('v/line5', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'less');
        Observer.Expect('v/line5', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'greater');
        Observer.Expect('v/line5', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'less');
        Observer.Expect('v/line5', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'greater');
        Observer.Expect('v/line5', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'less');
        Observer.Expect('v/line5', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Findset_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Findset_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Findset_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Findset_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'findset', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'greater');
        Observer.Expect('v/line5', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Findset_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Findset_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Findset_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Findset_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'findset', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'less');
        Observer.Expect('v/line5', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Recref_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Recref_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Recref_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Recref_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'recref', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'greater');
        Observer.Expect('v/line5', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Line5_Recref_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Line5_Recref_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Line5_Recref_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Line5_Recref_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'line5', 'recref', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line1', 'less');
        Observer.Expect('v/line5', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Findset_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Findset_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Findset_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Findset_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'findset', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Findset_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Findset_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Findset_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Findset_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'findset', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Recref_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Recref_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Recref_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Recref_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'recref', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Commit_Recref_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Commit_Recref_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Commit_Recref_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Commit_Recref_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'commit', 'recref', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Findset_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Findset_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Findset_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Findset_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'findset', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Findset_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Findset_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Findset_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Findset_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'findset', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Recref_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Recref_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Recref_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Recref_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'recref', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodcommit_Recref_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodcommit_Recref_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodcommit_Recref_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodcommit_Recref_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodcommit', 'recref', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'same');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Findset_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Findset_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Findset_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Findset_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'findset', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Findset_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Findset_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Findset_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Findset_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'findset', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Recref_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Recref_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Recref_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Recref_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'recref', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Recref_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Recref_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Recref_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Recref_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'recref', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'greater');
        Observer.Expect('v/batchlast', 'same');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'greater');
        Observer.Expect('v/batchlast', 'same');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'greater');
        Observer.Expect('v/batchlast', 'same');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch6_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch6_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch6_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch6_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch6', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'greater');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch6_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch6_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch6_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch6_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch6', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch6_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch6_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch6_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch6_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch6', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch6_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch6_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch6_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch6_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch6', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

}

codeunit 80579 "RVJ Prelude Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure Journal_Tmplsent_Lineget_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Lineget_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Lineget_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Lineget_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'lineget', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Lineget_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Lineget_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Lineget_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Lineget_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'lineget', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Lineget_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Lineget_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Lineget_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Lineget_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'lineget', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Lineget_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Lineget_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Lineget_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Lineget_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'lineget', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Linemodify_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Linemodify_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Linemodify_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Linemodify_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'linemodify', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Linemodify_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Linemodify_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Linemodify_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Linemodify_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'linemodify', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Linemodify_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Linemodify_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Linemodify_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Linemodify_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'linemodify', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Linemodify_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Linemodify_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Linemodify_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Linemodify_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'linemodify', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Commit_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Commit_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Commit_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Commit_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'commit', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Commit_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Commit_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Commit_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Commit_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'commit', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Commit_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Commit_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Commit_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Commit_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'commit', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplsent_Commit_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplsent_Commit_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplsent_Commit_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplsent_Commit_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'tmplsent', 'commit', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Lineget_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Lineget_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Lineget_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Lineget_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'lineget', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Lineget_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Lineget_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Lineget_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Lineget_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'lineget', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Lineget_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Lineget_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Lineget_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Lineget_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'lineget', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Lineget_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Lineget_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Lineget_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Lineget_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'lineget', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Linemodify_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Linemodify_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Linemodify_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Linemodify_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'linemodify', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Linemodify_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Linemodify_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Linemodify_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Linemodify_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'linemodify', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Linemodify_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Linemodify_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Linemodify_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Linemodify_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'linemodify', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Linemodify_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Linemodify_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Linemodify_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Linemodify_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'linemodify', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Commit_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Commit_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Commit_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Commit_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'commit', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Commit_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Commit_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Commit_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Commit_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'commit', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Commit_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Commit_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Commit_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Commit_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'commit', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Notrig_Commit_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Notrig_Commit_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Notrig_Commit_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Notrig_Commit_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps";
    begin
        Steps.Run(Observer, 'notrig', 'commit', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'less');
        Observer.Expect('again/v', 'same');
    end;

}

codeunit 80580 "RVJ Wide Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure Journal_Tmplwait_None_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_None_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_None_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_None_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_None_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'none', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Lineget_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Lineget_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Lineget_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Lineget_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'lineget', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Findfirst_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Findfirst_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Findfirst_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Findfirst_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'findfirst', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'greater');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Linemodify_Findfirst_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Linemodify_Findfirst_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Linemodify_Findfirst_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Linemodify_Findfirst_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'linemodify', 'findfirst', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/line', 'less');
        Observer.Expect('tmpl/line', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'same');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch2_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch2_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch2_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch2_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch2', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'greater');
        Observer.Expect('v/batchlast', 'same');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch3_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch3_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch3_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch3_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch3', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'greater');
        Observer.Expect('v/batchlast', 'same');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch4_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch4_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch4_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch4_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch4', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Own_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Own_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Own_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Own_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'own', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'same');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'greater');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'less');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Own_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Own_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Own_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Own_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'own', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Get_NoBefore()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Get_NoBefore_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Get_NoBefore_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Get_NoBefore_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'get', false);
        Observer.Expect('v/0', 'greater');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

    [Test]
    procedure Journal_Tmplwait_Batch5_Get_Before()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails.
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Journal_Tmplwait_Batch5_Get_Before_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Journal_Tmplwait_Batch5_Get_Before_Body(Observer);
        Observer.Verify();
    end;

    local procedure Journal_Tmplwait_Batch5_Get_Before_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVJ Steps Wide";
    begin
        Steps.Run(Observer, 'tmplwait', 'batch5', 'get', true);
        Observer.Expect('before/0', 'greater');
        Observer.Expect('v/0', 'greater');
        Observer.Expect('v/before', 'same');
        Observer.Expect('lur/v', 'greater');
        Observer.Expect('v/tmpl', 'greater');
        Observer.Expect('v/batch2', 'less');
        Observer.Expect('v/batchlast', 'less');
        Observer.Expect('again/v', 'same');
    end;

}
