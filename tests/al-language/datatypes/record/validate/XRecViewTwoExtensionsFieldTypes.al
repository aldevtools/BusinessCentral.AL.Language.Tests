// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96813..96836
// local object: two table extensions with validate triggers on an Integer, a DateTime and a Duration field
// Probe (al-runner issue 6924, runner PR 10963): extensions E1 and E2 of one table, each with OnBeforeValidate and OnAfterValidate on FI (Integer), FD (DateTime) and FU (Duration), a base OnValidate, and
//  OnBefore and OnAfter subscribers that call a table procedure reading xRec. Validate with a new value on the stored table, a temporary variable and a temporary table; start views SetRange(Val) and
//  SetCurrentKey+Ascending(false)+Mark+MarkedOnly. Each reader logs view and values (Integer, DateTime and Duration in XML format) of xRec and Rec.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines.
// Not measured: the two extensions in two apps, other field types, a third extension, extension-added fields (every cell uses a base field), Validate of an extension trigger field from a page, extension order inside one app (the extensions E1, E2, E3 differ in object id, name and file order together).
// BC versions: 27, 28, 29

codeunit 96813 "XU Log"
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

table 96814 "XU Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; FI; Integer) { trigger OnValidate() begin L.Put('T FI ' + xRec.Snap() + ' | ' + Snap()); end; }
        field(4; FD; DateTime) { trigger OnValidate() begin L.Put('T FD ' + xRec.Snap() + ' | ' + Snap()); end; }
        field(5; FU; Duration) { trigger OnValidate() begin L.Put('T FU ' + xRec.Snap() + ' | ' + Snap()); end; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XU Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Format(FI) + '/' + Format(FD, 0, 9) + '/' + Format(FU, 0, 9));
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

table 96815 "XU TRow"
{
    TableType = Temporary;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; FI; Integer) { trigger OnValidate() begin L.Put('T FI ' + xRec.Snap() + ' | ' + Snap()); end; }
        field(4; FD; DateTime) { trigger OnValidate() begin L.Put('T FD ' + xRec.Snap() + ' | ' + Snap()); end; }
        field(5; FU; Duration) { trigger OnValidate() begin L.Put('T FU ' + xRec.Snap() + ' | ' + Snap()); end; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XU Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Format(FI) + '/' + Format(FD, 0, 9) + '/' + Format(FU, 0, 9));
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

tableextension 96816 "XU Row E1" extends "XU Row"
{
    fields
    {
        modify(FI)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1BFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BFIX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E1AFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AFIX');
            end;
        }
        modify(FD)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1BFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BFDX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E1AFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AFDX');
            end;
        }
        modify(FU)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1BFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BFUX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E1AFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AFUX');
            end;
        }
    }

    var
        L: Codeunit "XU Log";
}

tableextension 96817 "XU Row E2" extends "XU Row"
{
    fields
    {
        modify(FI)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2BFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BFIX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E2AFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AFIX');
            end;
        }
        modify(FD)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2BFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BFDX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E2AFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AFDX');
            end;
        }
        modify(FU)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2BFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BFUX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E2AFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AFUX');
            end;
        }
    }

    var
        L: Codeunit "XU Log";
}

tableextension 96818 "XU TRow E1" extends "XU TRow"
{
    fields
    {
        modify(FI)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1BFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BFIX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E1AFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AFIX');
            end;
        }
        modify(FD)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1BFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BFDX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E1AFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AFDX');
            end;
        }
        modify(FU)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1BFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BFUX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E1AFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AFUX');
            end;
        }
    }

    var
        L: Codeunit "XU Log";
}

tableextension 96819 "XU TRow E2" extends "XU TRow"
{
    fields
    {
        modify(FI)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2BFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BFIX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E2AFI ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AFIX');
            end;
        }
        modify(FD)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2BFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BFDX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E2AFD ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AFDX');
            end;
        }
        modify(FU)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2BFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BFUX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('E2AFU ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AFUX');
            end;
        }
    }

    var
        L: Codeunit "XU Log";
}

codeunit 96835 "XU Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XU Row", 'OnBeforeValidateEvent', 'FI', false, false)]
    local procedure BRowFI(var Rec: Record "XU Row"; var xRec: Record "XU Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SBFI ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SBFIX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU Row", 'OnAfterValidateEvent', 'FI', false, false)]
    local procedure ARowFI(var Rec: Record "XU Row"; var xRec: Record "XU Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SAFI ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SAFIX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU Row", 'OnBeforeValidateEvent', 'FD', false, false)]
    local procedure BRowFD(var Rec: Record "XU Row"; var xRec: Record "XU Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SBFD ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SBFDX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU Row", 'OnAfterValidateEvent', 'FD', false, false)]
    local procedure ARowFD(var Rec: Record "XU Row"; var xRec: Record "XU Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SAFD ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SAFDX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU Row", 'OnBeforeValidateEvent', 'FU', false, false)]
    local procedure BRowFU(var Rec: Record "XU Row"; var xRec: Record "XU Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SBFU ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SBFUX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU Row", 'OnAfterValidateEvent', 'FU', false, false)]
    local procedure ARowFU(var Rec: Record "XU Row"; var xRec: Record "XU Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SAFU ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SAFUX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU TRow", 'OnBeforeValidateEvent', 'FI', false, false)]
    local procedure BTRowFI(var Rec: Record "XU TRow"; var xRec: Record "XU TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SBFI ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SBFIX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU TRow", 'OnAfterValidateEvent', 'FI', false, false)]
    local procedure ATRowFI(var Rec: Record "XU TRow"; var xRec: Record "XU TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SAFI ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SAFIX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU TRow", 'OnBeforeValidateEvent', 'FD', false, false)]
    local procedure BTRowFD(var Rec: Record "XU TRow"; var xRec: Record "XU TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SBFD ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SBFDX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU TRow", 'OnAfterValidateEvent', 'FD', false, false)]
    local procedure ATRowFD(var Rec: Record "XU TRow"; var xRec: Record "XU TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SAFD ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SAFDX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU TRow", 'OnBeforeValidateEvent', 'FU', false, false)]
    local procedure BTRowFU(var Rec: Record "XU TRow"; var xRec: Record "XU TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SBFU ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SBFUX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XU TRow", 'OnAfterValidateEvent', 'FU', false, false)]
    local procedure ATRowFU(var Rec: Record "XU TRow"; var xRec: Record "XU TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XU Log";
    begin
        L.Put('SAFU ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('SAFUX');
    end;
}

codeunit 96836 "XU Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XU Log";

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

    local procedure SeedRow(var R: Record "XU Row")
    begin
        R.Reset();
        R.DeleteAll();
        AddRow(R, 'A', 'a', 1, 1000);
        AddRow(R, 'B', 'b', 2, 2000);
        AddRow(R, 'C', 'a', 3, 3000);
        Log.Take();
    end;

    local procedure AddRow(var R: Record "XU Row"; C: Code[20]; V: Code[20]; N: Integer; Ms: Integer)
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.FI := N;
        R.FD := CreateDateTime(DMY2Date(1, 1, 2020), 120000T) + Ms;
        R.FU := Ms;
        R.Insert();
    end;

    local procedure SeedTRow(var R: Record "XU TRow")
    begin
        R.Reset();
        R.DeleteAll();
        AddTRow(R, 'A', 'a', 1, 1000);
        AddTRow(R, 'B', 'b', 2, 2000);
        AddTRow(R, 'C', 'a', 3, 3000);
        Log.Take();
    end;

    local procedure AddTRow(var R: Record "XU TRow"; C: Code[20]; V: Code[20]; N: Integer; Ms: Integer)
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.FI := N;
        R.FD := CreateDateTime(DMY2Date(1, 1, 2020), 120000T) + Ms;
        R.FU := Ms;
        R.Insert();
    end;

    [Test]
    procedure ExtFI_Stored_V1()
    // CLAIM: two extensions with validate triggers on a Integer field; stored table; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FI, 7);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFI [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SBFIX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFI [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFIX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFI [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFIX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## T FI [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFI [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1AFIX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFI [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFIX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFI [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFIX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFI_Stored_V2()
    // CLAIM: two extensions with validate triggers on a Integer field; stored table; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FI, 7);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFI [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SBFIX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFI [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFIX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFI [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFIX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## T FI [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFI [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1AFIX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFI [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFIX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFI [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFIX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;





    [Test]
    procedure ExtFD_Stored_V1()
    // CLAIM: two extensions with validate triggers on a DateTime field; stored table; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FD, CreateDateTime(DMY2Date(2, 3, 2021), 080000T));
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFD [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SBFDX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFD [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFDX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFD [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFDX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## T FD [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFD [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1AFDX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFD [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFDX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFD [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFDX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFD_Stored_V2()
    // CLAIM: two extensions with validate triggers on a DateTime field; stored table; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FD, CreateDateTime(DMY2Date(2, 3, 2021), 080000T));
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFD [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SBFDX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFD [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFDX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFD [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFDX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## T FD [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFD [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1AFDX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFD [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFDX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFD [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFDX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;





    [Test]
    procedure ExtFU_Stored_V1()
    // CLAIM: two extensions with validate triggers on a Duration field; stored table; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FU, 9000);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFU [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SBFUX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFU [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFUX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFU [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFUX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## T FU [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('log2', 'E1AFU [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1AFUX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFU [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFUX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFU [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFUX [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFU_Stored_V2()
    // CLAIM: two extensions with validate triggers on a Duration field; stored table; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FU, 9000);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFU [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SBFUX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFU [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFUX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFU [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFUX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## T FU [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('log2', 'E1AFU [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1AFUX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFU [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFUX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFU [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFUX [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Verify();
    end;





    [Test]
    procedure ExtFI_Temp_V1()
    // CLAIM: two extensions with validate triggers on a Integer field; temporary variable of the stored table; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FI, 7);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SBFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## T FI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFI_Temp_V2()
    // CLAIM: two extensions with validate triggers on a Integer field; temporary variable of the stored table; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FI, 7);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SBFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## T FI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFD_Temp_V1()
    // CLAIM: two extensions with validate triggers on a DateTime field; temporary variable of the stored table; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FD, CreateDateTime(DMY2Date(2, 3, 2021), 080000T));
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SBFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## T FD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFD_Temp_V2()
    // CLAIM: two extensions with validate triggers on a DateTime field; temporary variable of the stored table; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FD, CreateDateTime(DMY2Date(2, 3, 2021), 080000T));
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SBFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## T FD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFU_Temp_V1()
    // CLAIM: two extensions with validate triggers on a Duration field; temporary variable of the stored table; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FU, 9000);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SBFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## T FU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('log2', 'E1AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFU_Temp_V2()
    // CLAIM: two extensions with validate triggers on a Duration field; temporary variable of the stored table; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FU, 9000);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SBFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## T FU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('log2', 'E1AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFI_TblTemp_V1()
    // CLAIM: two extensions with validate triggers on a Integer field; table with TableType Temporary; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FI, 7);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SBFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## T FI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFI_TblTemp_V2()
    // CLAIM: two extensions with validate triggers on a Integer field; table with TableType Temporary; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FI, 7);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SBFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2BFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## T FI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E1AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## E2AFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFI []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S ## SAFIX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/7/2020-01-01T12:00:01Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFD_TblTemp_V1()
    // CLAIM: two extensions with validate triggers on a DateTime field; table with TableType Temporary; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FD, CreateDateTime(DMY2Date(2, 3, 2021), 080000T));
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SBFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## T FD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFD_TblTemp_V2()
    // CLAIM: two extensions with validate triggers on a DateTime field; table with TableType Temporary; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FD, CreateDateTime(DMY2Date(2, 3, 2021), 080000T));
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SBFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2BFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## T FD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('log2', 'E1AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E1AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## E2AFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFD []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S ## SAFDX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/1/2021-03-02T08:00:00Z/P0DT0H0M1.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFU_TblTemp_V1()
    // CLAIM: two extensions with validate triggers on a Duration field; table with TableType Temporary; start view SetRange(Val): both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.SetRange(Val, 'a');
        R.Validate(FU, 9000);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SBFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## T FU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('log2', 'E1AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFU_TblTemp_V2()
    // CLAIM: two extensions with validate triggers on a Duration field; table with TableType Temporary; start view key Val descending, marked only: both extension triggers and both subscribers get the one xRec, old values in xRec and new ones in Rec
    var
        R: Record "XU TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
        R.Validate(FU, 9000);
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'SBFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SBFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2BFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## T FU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('log2', 'E1AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E1AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## E2AFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFU []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S ## SAFUX []Code|YNN|3|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M1.0S | [Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/1/2020-01-01T12:00:01Z/P0DT0H0M9.0S');
        Observer.Verify();
    end;
}
