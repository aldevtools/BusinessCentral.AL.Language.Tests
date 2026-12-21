// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96808..96812
// local object: Validate called from the OnInsert, OnModify, OnRename and OnDelete trigger of the table itself
// Probe (al-runner issue 6924, runner PR 10963): the table trigger calls Validate(Name, ...); the OnBefore and OnAfter subscribers of Name take Rec and xRec by var (V) and by value (W); each logs view and
//  values of xRec and Rec and calls a table procedure that reads xRec (VX, WX). Insert (new row), Modify, Rename and Delete, on a stored table, a temporary variable and a temporary table, with the start views
//  none, SetRange(Val) and SetCurrentKey+Ascending(false)+Mark+MarkedOnly (marked only). Records A, B, C stored or in the temporary table.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines. A subscriber that takes Rec and xRec by value gets a record with the default view; its Count is the stored table
//  for a stored record, the rows of the STORED table for a temporary variable of a stored table (TrgXxx_TempStored2_*: 2 stored rows, 3 buffer rows: by-value Count 2, by-var Count 3; the older Temp cells empty
//  the stored table first and show 0) and 0 for a table with TableType = Temporary.
// Not measured: Validate called from OnInsert of a table extension, other fields, a record that is not the one the trigger runs for, a temporary variable whose stored table has rows under a filter.
// BC versions: 27, 28, 29

codeunit 96808 "XT Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Put(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ## ';
        Lines += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;
}

table 96809 "XT Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TX');
            end;
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XT Log";

    trigger OnInsert()
    begin
        L.Put('I pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vI');
        L.Put('I post ' + xRec.Snap() + ' | ' + Snap());
    end;

    trigger OnModify()
    begin
        L.Put('M pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vM');
        L.Put('M post ' + xRec.Snap() + ' | ' + Snap());
    end;

    trigger OnRename()
    begin
        L.Put('R pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vR');
        L.Put('R post ' + xRec.Snap() + ' | ' + Snap());
    end;

    trigger OnDelete()
    begin
        L.Put('D pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vD');
        L.Put('D post ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name);
    end;

    local procedure Flag(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;
}

table 96810 "XT TRow"
{
    TableType = Temporary;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TX');
            end;
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XT Log";

    trigger OnInsert()
    begin
        L.Put('I pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vI');
        L.Put('I post ' + xRec.Snap() + ' | ' + Snap());
    end;

    trigger OnModify()
    begin
        L.Put('M pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vM');
        L.Put('M post ' + xRec.Snap() + ' | ' + Snap());
    end;

    trigger OnRename()
    begin
        L.Put('R pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vR');
        L.Put('R post ' + xRec.Snap() + ' | ' + Snap());
    end;

    trigger OnDelete()
    begin
        L.Put('D pre ' + xRec.Snap() + ' | ' + Snap());
        Validate(Name, 'vD');
        L.Put('D post ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name);
    end;

    local procedure Flag(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;
}

codeunit 96811 "XT Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XT Row", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BVarRow(var Rec: Record "XT Row"; var xRec: Record "XT Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('BV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BVX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XT Row", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BValRow(Rec: Record "XT Row"; xRec: Record "XT Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('BW ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BWX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XT Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AVarRow(var Rec: Record "XT Row"; var xRec: Record "XT Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('AV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AVX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XT Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AValRow(Rec: Record "XT Row"; xRec: Record "XT Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('AW ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AWX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XT TRow", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BVarTRow(var Rec: Record "XT TRow"; var xRec: Record "XT TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('BV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BVX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XT TRow", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BValTRow(Rec: Record "XT TRow"; xRec: Record "XT TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('BW ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BWX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XT TRow", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AVarTRow(var Rec: Record "XT TRow"; var xRec: Record "XT TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('AV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AVX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XT TRow", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AValTRow(Rec: Record "XT TRow"; xRec: Record "XT TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XT Log";
    begin
        L.Put('AW ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AWX');
    end;
}

codeunit 96812 "XT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XT Log";

    local procedure ObserveLog(Text: Text)
    var
        Piece: Text;
        Line: Text;
        Part: Integer;
        Pos: Integer;
    begin
        // pieces of at most about 1000 characters, cut between log lines, so that every piece is asserted
        while Text <> '' do begin
            Pos := StrPos(Text, ' ## ');
            if Pos = 0 then begin
                Line := Text;
                Text := '';
            end else begin
                Line := CopyStr(Text, 1, Pos - 1);
                Text := CopyStr(Text, Pos + 4);
            end;
            if (Piece <> '') and (StrLen(Piece) + StrLen(Line) > 1000) then begin
                Part += 1;
                Observer.Observe('log' + Format(Part), Piece);
                Piece := '';
            end;
            if Piece <> '' then
                Piece += ' ## ';
            Piece += Line;
        end;
        Part += 1;
        Observer.Observe('log' + Format(Part), Piece);
    end;

    local procedure EmptyStoredRows()
    var
        Stored: Record "XT Row";
    begin
        // The by-value subscriber of a temporary variable gets a record of the stored table: its Count is the stored rows.
        Stored.DeleteAll();
    end;

    local procedure SeedStoredTwo()
    var
        Stored: Record "XT Row";
    begin
        // The stored table holds 2 rows (S1, S2), the temporary variable 3 (A, B, C): the by-value Count tells which one it counts.
        Stored.DeleteAll();
        AddRow(Stored, 'S1', 'a');
        AddRow(Stored, 'S2', 'b');
    end;

    local procedure SeedRow(var R: Record "XT Row")
    begin
        R.Reset();
        R.DeleteAll();
        AddRow(R, 'A', 'a');
        AddRow(R, 'B', 'b');
        AddRow(R, 'C', 'a');
        Log.Take();
    end;

    local procedure AddRow(var R: Record "XT Row"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Insert();
    end;

    local procedure SeedTRow(var R: Record "XT TRow")
    begin
        R.Reset();
        R.DeleteAll();
        AddTRow(R, 'A', 'a');
        AddTRow(R, 'B', 'b');
        AddTRow(R, 'C', 'a');
        Log.Take();
    end;

    local procedure AddTRow(var R: Record "XT TRow"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Insert();
    end;

    [Test]
    procedure TrgIns_Stored_V0()
    // CLAIM: Validate called from the table OnInsert trigger; stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/ ## BW []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## BWX []Code|YNN|3|// | []Code|YNN|3|N/A/vI ## BV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## BVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## T []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## TX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AW []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AWX []Code|YNN|3|// | []Code|YNN|3|N/A/vI ## AV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## I post []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI');
        Observer.Expect('after', '[]Code|YNN|4|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_Stored_V1()
    // CLAIM: Validate called from the table OnInsert trigger; stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/ ## BW []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## BWX []Code|YNN|3|// | []Code|YNN|3|N/A/vI ## BV [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## BVX [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## T [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## TX [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AW []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AWX []Code|YNN|3|// | []Code|YNN|3|N/A/vI ## AV [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AVX [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## I post [Val: A]Code|YNN|2|N/A/ | [Val: A]Code|YNN|2|N/A/vI');
        Observer.Expect('after', '[Val: A]Code|YNN|3|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_Stored_V2()
    // CLAIM: Validate called from the table OnInsert trigger; stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/ ## BW []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## BWX []Code|YNN|3|// | []Code|YNN|3|N/A/vI ## BV [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## BVX [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## T [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## TX [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AW []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AWX []Code|YNN|3|// | []Code|YNN|3|N/A/vI ## AV [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AVX [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## I post [Marked: Yes]Val|NYN|1|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_Stored_V0()
    // CLAIM: Validate called from the table OnModify trigger; stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/n ## BW []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## BWX []Code|YNN|3|// | []Code|YNN|3|A/A/vM ## BV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## BVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## T []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## TX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AW []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AWX []Code|YNN|3|// | []Code|YNN|3|A/A/vM ## AV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## M post []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM');
        Observer.Expect('after', '[]Code|YNN|3|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_Stored_V1()
    // CLAIM: Validate called from the table OnModify trigger; stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/n ## BW []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## BWX []Code|YNN|3|// | []Code|YNN|3|A/A/vM ## BV [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## BVX [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## T [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## TX [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AW []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AWX []Code|YNN|3|// | []Code|YNN|3|A/A/vM ## AV [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AVX [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## M post [Val: A]Code|YNN|2|A/A/n | [Val: A]Code|YNN|2|A/A/vM');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_Stored_V2()
    // CLAIM: Validate called from the table OnModify trigger; stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/n ## BW []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## BWX []Code|YNN|3|// | []Code|YNN|3|A/A/vM ## BV [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## BVX [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## T [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## TX [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AW []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AWX []Code|YNN|3|// | []Code|YNN|3|A/A/vM ## AV [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AVX [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## M post [Marked: Yes]Val|NYN|1|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_Stored_V0()
    // CLAIM: Validate called from the table OnRename trigger; stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/x ## BW []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## BWX []Code|YNN|3|// | []Code|YNN|3|Z/A/vR ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## T []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AW []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AWX []Code|YNN|3|// | []Code|YNN|3|Z/A/vR ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## R post []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR');
        Observer.Expect('after', '[]Code|YNN|3|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_Stored_V1()
    // CLAIM: Validate called from the table OnRename trigger; stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/x ## BW []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## BWX []Code|YNN|3|// | []Code|YNN|3|Z/A/vR ## BV [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## BVX [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## T [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## TX [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AW []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AWX []Code|YNN|3|// | []Code|YNN|3|Z/A/vR ## AV [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AVX [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## R post [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|Z/A/vR');
        Observer.Expect('after', '[Val: A]Code|YNN|2|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_Stored_V2()
    // CLAIM: Validate called from the table OnRename trigger; stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/x ## BW []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## BWX []Code|YNN|3|// | []Code|YNN|3|Z/A/vR ## BV [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## BVX [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## T [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## TX [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AW []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AWX []Code|YNN|3|// | []Code|YNN|3|Z/A/vR ## AV [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AVX [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## R post [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_Stored_V0()
    // CLAIM: Validate called from the table OnDelete trigger; stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/x ## BW []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## BWX []Code|YNN|3|// | []Code|YNN|3|A/A/vD ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## T []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AW []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AWX []Code|YNN|3|// | []Code|YNN|3|A/A/vD ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## D post []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD');
        Observer.Expect('after', '[]Code|YNN|2|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_Stored_V1()
    // CLAIM: Validate called from the table OnDelete trigger; stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/x ## BW []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## BWX []Code|YNN|3|// | []Code|YNN|3|A/A/vD ## BV [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## BVX [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## T [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## TX [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AW []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AWX []Code|YNN|3|// | []Code|YNN|3|A/A/vD ## AV [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AVX [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## D post [Val: A]Code|YNN|2|A/A/x | [Val: A]Code|YNN|2|A/A/vD');
        Observer.Expect('after', '[Val: A]Code|YNN|1|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_Stored_V2()
    // CLAIM: Validate called from the table OnDelete trigger; stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row";
    begin
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/x ## BW []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## BWX []Code|YNN|3|// | []Code|YNN|3|A/A/vD ## BV [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## BVX [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## T [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## TX [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AW []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AWX []Code|YNN|3|// | []Code|YNN|3|A/A/vD ## AV [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AVX [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## D post [Marked: Yes]Val|NYN|1|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_Temp_V0()
    // CLAIM: Validate called from the table OnInsert trigger; temporary variable of the stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/ ## BW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## BWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## BV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## BVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## T []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## TX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## AWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## AV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## I post []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI');
        Observer.Expect('after', '[]Code|YNN|4|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_Temp_V1()
    // CLAIM: Validate called from the table OnInsert trigger; temporary variable of the stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/ ## BW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## BWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## BV []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## BVX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## T []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## TX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## AWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## AV []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AVX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## I post []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI');
        Observer.Expect('after', '[Val: A]Code|YNN|3|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_Temp_V2()
    // CLAIM: Validate called from the table OnInsert trigger; temporary variable of the stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/ ## BW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## BWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## BV []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## BVX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## T []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## TX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## AWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## AV []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AVX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## I post []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_Temp_V0()
    // CLAIM: Validate called from the table OnModify trigger; temporary variable of the stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/n ## BW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## BV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## BVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## T []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## TX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## AV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## M post []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM');
        Observer.Expect('after', '[]Code|YNN|3|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_Temp_V1()
    // CLAIM: Validate called from the table OnModify trigger; temporary variable of the stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/n ## BW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## BV []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## BVX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## T []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## TX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## AV []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AVX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## M post []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_Temp_V2()
    // CLAIM: Validate called from the table OnModify trigger; temporary variable of the stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/n ## BW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## BV []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## BVX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## T []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## TX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## AV []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AVX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## M post []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_Temp_V0()
    // CLAIM: Validate called from the table OnRename trigger; temporary variable of the stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## BWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## T []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## AWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## R post []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR');
        Observer.Expect('after', '[]Code|YNN|3|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_Temp_V1()
    // CLAIM: Validate called from the table OnRename trigger; temporary variable of the stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## BWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## BV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## BVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## T []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## TX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## AWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## AV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## R post []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR');
        Observer.Expect('after', '[Val: A]Code|YNN|2|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_Temp_V2()
    // CLAIM: Validate called from the table OnRename trigger; temporary variable of the stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## BWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## BV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## BVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## T []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## TX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## AWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## AV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## R post []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_Temp_V0()
    // CLAIM: Validate called from the table OnDelete trigger; temporary variable of the stored table; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## T []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## D post []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD');
        Observer.Expect('after', '[]Code|YNN|2|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_Temp_V1()
    // CLAIM: Validate called from the table OnDelete trigger; temporary variable of the stored table; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## BV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## BVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## T []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## TX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## AV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## D post []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD');
        Observer.Expect('after', '[Val: A]Code|YNN|1|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_Temp_V2()
    // CLAIM: Validate called from the table OnDelete trigger; temporary variable of the stored table; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT Row" temporary;
    begin
        EmptyStoredRows();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## BV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## BVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## T []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## TX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## AV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## D post []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_TblTemp_V0()
    // CLAIM: Validate called from the table OnInsert trigger; table with TableType Temporary; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/ ## BW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## BWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## BV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## BVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## T []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## TX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## AWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## AV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## I post []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI');
        Observer.Expect('after', '[]Code|YNN|4|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_TblTemp_V1()
    // CLAIM: Validate called from the table OnInsert trigger; table with TableType Temporary; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/ ## BW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## BWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## BV []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## BVX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## T []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## TX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## AWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## AV []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AVX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## I post []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI');
        Observer.Expect('after', '[Val: A]Code|YNN|3|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_TblTemp_V2()
    // CLAIM: Validate called from the table OnInsert trigger; table with TableType Temporary; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/ ## BW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## BWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## BV []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## BVX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## T []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## TX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AW []Code|YNN|0|N/A/ | []Code|YNN|0|N/A/vI ## AWX []Code|YNN|0|// | []Code|YNN|0|N/A/vI ## AV []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AVX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## I post []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_TblTemp_V0()
    // CLAIM: Validate called from the table OnModify trigger; table with TableType Temporary; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/n ## BW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## BV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## BVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## T []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## TX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## AV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## M post []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM');
        Observer.Expect('after', '[]Code|YNN|3|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_TblTemp_V1()
    // CLAIM: Validate called from the table OnModify trigger; table with TableType Temporary; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/n ## BW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## BV []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## BVX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## T []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## TX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## AV []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AVX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## M post []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_TblTemp_V2()
    // CLAIM: Validate called from the table OnModify trigger; table with TableType Temporary; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/n ## BW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## BV []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## BVX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## T []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## TX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AW []Code|YNN|0|A/A/n | []Code|YNN|0|A/A/vM ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vM ## AV []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AVX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## M post []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_TblTemp_V0()
    // CLAIM: Validate called from the table OnRename trigger; table with TableType Temporary; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## BWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## T []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## AWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## R post []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR');
        Observer.Expect('after', '[]Code|YNN|3|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_TblTemp_V1()
    // CLAIM: Validate called from the table OnRename trigger; table with TableType Temporary; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## BWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## BV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## BVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## T []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## TX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## AWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## AV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## R post []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR');
        Observer.Expect('after', '[Val: A]Code|YNN|2|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_TblTemp_V2()
    // CLAIM: Validate called from the table OnRename trigger; table with TableType Temporary; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## BWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## BV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## BVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## T []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## TX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|Z/A/vR ## AWX []Code|YNN|0|// | []Code|YNN|0|Z/A/vR ## AV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## R post []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_TblTemp_V0()
    // CLAIM: Validate called from the table OnDelete trigger; table with TableType Temporary; no start view: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## T []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## D post []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD');
        Observer.Expect('after', '[]Code|YNN|2|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_TblTemp_V1()
    // CLAIM: Validate called from the table OnDelete trigger; table with TableType Temporary; start view SetRange(Val): the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## BV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## BVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## T []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## TX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## AV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## D post []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD');
        Observer.Expect('after', '[Val: A]Code|YNN|1|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_TblTemp_V2()
    // CLAIM: Validate called from the table OnDelete trigger; table with TableType Temporary; start view key Val descending, marked only: the by-var and the by-value subscribers and the table procedures they call see in xRec and Rec
    var
        R: Record "XT TRow";
    begin
        SeedTRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/x ## BW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## BWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## BV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## BVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## T []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## TX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AW []Code|YNN|0|A/A/x | []Code|YNN|0|A/A/vD ## AWX []Code|YNN|0|// | []Code|YNN|0|A/A/vD ## AV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## D post []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_TempStored2_V0()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/ ## BW []Code|YNN|2|N/A/ | []Code|YNN|2|N/A/vI ## BWX []Code|YNN|2|// | []Code|YNN|2|N/A/vI ## BV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## BVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## T []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## TX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AW []Code|YNN|2|N/A/ | []Code|YNN|2|N/A/vI ## AWX []Code|YNN|2|// | []Code|YNN|2|N/A/vI ## AV []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## AVX []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI ## I post []Code|YNN|3|N/A/ | []Code|YNN|3|N/A/vI');
        Observer.Expect('after', '[]Code|YNN|4|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_TempStored2_V1()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/ ## BW []Code|YNN|2|N/A/ | []Code|YNN|2|N/A/vI ## BWX []Code|YNN|2|// | []Code|YNN|2|N/A/vI ## BV []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## BVX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## T []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## TX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AW []Code|YNN|2|N/A/ | []Code|YNN|2|N/A/vI ## AWX []Code|YNN|2|// | []Code|YNN|2|N/A/vI ## AV []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## AVX []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI ## I post []Code|YNN|3|N/A/ | [Val: A]Code|YNN|2|N/A/vI');
        Observer.Expect('after', '[Val: A]Code|YNN|3|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgIns_TempStored2_V2()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Init();
        R."Code" := 'N';
        R.Val := 'a';
        R.Insert(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'I pre []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/ ## BW []Code|YNN|2|N/A/ | []Code|YNN|2|N/A/vI ## BWX []Code|YNN|2|// | []Code|YNN|2|N/A/vI ## BV []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## BVX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## T []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## TX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AW []Code|YNN|2|N/A/ | []Code|YNN|2|N/A/vI ## AWX []Code|YNN|2|// | []Code|YNN|2|N/A/vI ## AV []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## AVX []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI ## I post []Code|YNN|3|N/A/ | [Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|N/A/vI');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_TempStored2_V0()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/n ## BW []Code|YNN|2|A/A/n | []Code|YNN|2|A/A/vM ## BWX []Code|YNN|2|// | []Code|YNN|2|A/A/vM ## BV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## BVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## T []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## TX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AW []Code|YNN|2|A/A/n | []Code|YNN|2|A/A/vM ## AWX []Code|YNN|2|// | []Code|YNN|2|A/A/vM ## AV []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## AVX []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM ## M post []Code|YNN|3|A/A/n | []Code|YNN|3|A/A/vM');
        Observer.Expect('after', '[]Code|YNN|3|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_TempStored2_V1()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/n ## BW []Code|YNN|2|A/A/n | []Code|YNN|2|A/A/vM ## BWX []Code|YNN|2|// | []Code|YNN|2|A/A/vM ## BV []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## BVX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## T []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## TX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AW []Code|YNN|2|A/A/n | []Code|YNN|2|A/A/vM ## AWX []Code|YNN|2|// | []Code|YNN|2|A/A/vM ## AV []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## AVX []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM ## M post []Code|YNN|3|A/A/n | [Val: A]Code|YNN|2|A/A/vM');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgMod_TempStored2_V2()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Name := 'n';
        R.Modify(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'M pre []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/n ## BW []Code|YNN|2|A/A/n | []Code|YNN|2|A/A/vM ## BWX []Code|YNN|2|// | []Code|YNN|2|A/A/vM ## BV []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## BVX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## T []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## TX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AW []Code|YNN|2|A/A/n | []Code|YNN|2|A/A/vM ## AWX []Code|YNN|2|// | []Code|YNN|2|A/A/vM ## AV []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## AVX []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM ## M post []Code|YNN|3|A/A/n | [Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vM');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_TempStored2_V0()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/x ## BW []Code|YNN|2|A/A/x | []Code|YNN|2|Z/A/vR ## BWX []Code|YNN|2|// | []Code|YNN|2|Z/A/vR ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## T []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AW []Code|YNN|2|A/A/x | []Code|YNN|2|Z/A/vR ## AWX []Code|YNN|2|// | []Code|YNN|2|Z/A/vR ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR ## R post []Code|YNN|3|A/A/x | []Code|YNN|3|Z/A/vR');
        Observer.Expect('after', '[]Code|YNN|3|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_TempStored2_V1()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/x ## BW []Code|YNN|2|A/A/x | []Code|YNN|2|Z/A/vR ## BWX []Code|YNN|2|// | []Code|YNN|2|Z/A/vR ## BV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## BVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## T []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## TX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AW []Code|YNN|2|A/A/x | []Code|YNN|2|Z/A/vR ## AWX []Code|YNN|2|// | []Code|YNN|2|Z/A/vR ## AV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## AVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR ## R post []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|Z/A/vR');
        Observer.Expect('after', '[Val: A]Code|YNN|2|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgRen_TempStored2_V2()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Rename('Z');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'R pre []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/x ## BW []Code|YNN|2|A/A/x | []Code|YNN|2|Z/A/vR ## BWX []Code|YNN|2|// | []Code|YNN|2|Z/A/vR ## BV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## BVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## T []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## TX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AW []Code|YNN|2|A/A/x | []Code|YNN|2|Z/A/vR ## AWX []Code|YNN|2|// | []Code|YNN|2|Z/A/vR ## AV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## AVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR ## R post []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|Z/A/vR');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_TempStored2_V0()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/x ## BW []Code|YNN|2|A/A/x | []Code|YNN|2|A/A/vD ## BWX []Code|YNN|2|// | []Code|YNN|2|A/A/vD ## BV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## BVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## T []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## TX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AW []Code|YNN|2|A/A/x | []Code|YNN|2|A/A/vD ## AWX []Code|YNN|2|// | []Code|YNN|2|A/A/vD ## AV []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## AVX []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD ## D post []Code|YNN|3|A/A/x | []Code|YNN|3|A/A/vD');
        Observer.Expect('after', '[]Code|YNN|2|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_TempStored2_V1()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/x ## BW []Code|YNN|2|A/A/x | []Code|YNN|2|A/A/vD ## BWX []Code|YNN|2|// | []Code|YNN|2|A/A/vD ## BV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## BVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## T []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## TX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AW []Code|YNN|2|A/A/x | []Code|YNN|2|A/A/vD ## AWX []Code|YNN|2|// | []Code|YNN|2|A/A/vD ## AV []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## AVX []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD ## D post []Code|YNN|3|A/A/x | [Val: A]Code|YNN|2|A/A/vD');
        Observer.Expect('after', '[Val: A]Code|YNN|1|A/A/vD');
        Observer.Verify();
    end;

    [Test]
    procedure TrgDel_TempStored2_V2()
    // CLAIM: temporary variable, 2 stored rows and 3 buffer rows: by-value Count shows which rows it counts
    var
        R: Record "XT Row" temporary;
    begin
        SeedStoredTwo();
        SeedRow(R);
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Get('A');
        R.Delete(true);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'D pre []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/x ## BW []Code|YNN|2|A/A/x | []Code|YNN|2|A/A/vD ## BWX []Code|YNN|2|// | []Code|YNN|2|A/A/vD ## BV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## BVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## T []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## TX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AW []Code|YNN|2|A/A/x | []Code|YNN|2|A/A/vD ## AWX []Code|YNN|2|// | []Code|YNN|2|A/A/vD ## AV []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## AVX []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD ## D post []Code|YNN|3|A/A/x | [Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Expect('after', '[Marked: Yes]Val|NYN|1|A/A/vD');
        Observer.Verify();
    end;
}
