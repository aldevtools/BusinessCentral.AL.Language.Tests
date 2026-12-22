// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 97960, 96012..96015
// local object: the view of the xRec that a nested Validate shares with the outer Validate of the same record
// Probe (al-runner issue 6924, runner PR 10963): table with fields FA, FB, FC; the OnValidate of FA validates FB, the OnValidate of FB validates FC (S4 to S6: two levels). Stored table, temporary table and
//  temporary variable. Readers: the OnValidate triggers, the OnBefore and OnAfter subscribers (by var) and the table procedure they call, each logging view and values of xRec and Rec.
//  Start views: SetRange(Val) and SetCurrentKey+Ascending(false)+Mark+MarkedOnly. Cells S1 to S6: a view change (range, key, mark, reset or none) made by the OnBefore subscriber of FA, FB or FC, or by the
//  trigger of FA before it validates FB; the readers in the nested Validate and in the OnAfter events of the outer ones log the view afterwards.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines. The nested Validates use the one xRec of the outer Validate: a view change made by any reader is seen
//  by every later reader of the chain, also by the OnAfter events of the outer Validates. On a stored record Rec shares the change, on a temporary record Rec keeps its own view.
// Not measured: Validate of another record inside the trigger, a nested Validate from a page, a table extension trigger in the chain, extension-added fields, an xRec that a reader assigns to inside the chain (see XRecAssignRecView.al for one Validate).
// BC versions: 27, 28, 29

codeunit 97960 "XN Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Modes: Dictionary of [Text, Text];
        Deep: Boolean;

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

    procedure Setup(NewDeep: Boolean)
    begin
        Clear(Modes);
        Deep := NewDeep;
        Lines := '';
    end;

    procedure SetMode(Slot: Text; Mode: Text)
    begin
        Modes.Set(Slot, Mode);
    end;

    procedure GetMode(Slot: Text): Text
    var
        Result: Text;
    begin
        if Modes.Get(Slot, Result) then
            exit(Result);
        exit('');
    end;

    procedure GetDeep(): Boolean
    begin
        exit(Deep);
    end;
}

table 96012 "XN Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; FA; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TAX');
                xRec.Chg(L.GetMode('pre'));
                L.Put('T A pre ' + xRec.Snap() + ' | ' + Snap());
                Validate(FB, 'fromA');
            end;
        }
        field(5; FB; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TBX');
                if L.GetDeep() then
                    Validate(FC, 'fromB');
            end;
        }
        field(6; FC; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T C ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TCX');
            end;
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XN Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name + '/' + FA + '/' + FB + '/' + FC);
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

    procedure Chg(Mode: Text)
    begin
        case Mode of
            'range':
                SetRange(Val, 'z');
            'key':
                begin
                    SetCurrentKey(Val);
                    Ascending(false);
                end;
            'mark':
                begin
                    Mark(true);
                    MarkedOnly(true);
                end;
            'reset':
                Reset();
        end;
    end;
}

table 96013 "XN TRow"
{
    TableType = Temporary;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; FA; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TAX');
                xRec.Chg(L.GetMode('pre'));
                L.Put('T A pre ' + xRec.Snap() + ' | ' + Snap());
                Validate(FB, 'fromA');
            end;
        }
        field(5; FB; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TBX');
                if L.GetDeep() then
                    Validate(FC, 'fromB');
            end;
        }
        field(6; FC; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T C ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TCX');
            end;
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XN Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name + '/' + FA + '/' + FB + '/' + FC);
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

    procedure Chg(Mode: Text)
    begin
        case Mode of
            'range':
                SetRange(Val, 'z');
            'key':
                begin
                    SetCurrentKey(Val);
                    Ascending(false);
                end;
            'mark':
                begin
                    Mark(true);
                    MarkedOnly(true);
                end;
            'reset':
                Reset();
        end;
    end;
}

codeunit 96014 "XN Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XN Row", 'OnBeforeValidateEvent', 'FA', false, false)]
    local procedure BRowA(var Rec: Record "XN Row"; var xRec: Record "XN Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('BA ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BAX');
        xRec.Chg(L.GetMode('subA'));
        L.Put('BA out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN Row", 'OnAfterValidateEvent', 'FA', false, false)]
    local procedure ARowA(var Rec: Record "XN Row"; var xRec: Record "XN Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('AA ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AAX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN Row", 'OnBeforeValidateEvent', 'FB', false, false)]
    local procedure BRowB(var Rec: Record "XN Row"; var xRec: Record "XN Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('BB ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BBX');
        xRec.Chg(L.GetMode('subB'));
        L.Put('BB out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN Row", 'OnAfterValidateEvent', 'FB', false, false)]
    local procedure ARowB(var Rec: Record "XN Row"; var xRec: Record "XN Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('AB ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('ABX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN Row", 'OnBeforeValidateEvent', 'FC', false, false)]
    local procedure BRowC(var Rec: Record "XN Row"; var xRec: Record "XN Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('BC ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BCX');
        xRec.Chg(L.GetMode('subC'));
        L.Put('BC out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN Row", 'OnAfterValidateEvent', 'FC', false, false)]
    local procedure ARowC(var Rec: Record "XN Row"; var xRec: Record "XN Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('AC ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('ACX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN TRow", 'OnBeforeValidateEvent', 'FA', false, false)]
    local procedure BTRowA(var Rec: Record "XN TRow"; var xRec: Record "XN TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('BA ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BAX');
        xRec.Chg(L.GetMode('subA'));
        L.Put('BA out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN TRow", 'OnAfterValidateEvent', 'FA', false, false)]
    local procedure ATRowA(var Rec: Record "XN TRow"; var xRec: Record "XN TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('AA ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AAX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN TRow", 'OnBeforeValidateEvent', 'FB', false, false)]
    local procedure BTRowB(var Rec: Record "XN TRow"; var xRec: Record "XN TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('BB ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BBX');
        xRec.Chg(L.GetMode('subB'));
        L.Put('BB out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN TRow", 'OnAfterValidateEvent', 'FB', false, false)]
    local procedure ATRowB(var Rec: Record "XN TRow"; var xRec: Record "XN TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('AB ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('ABX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN TRow", 'OnBeforeValidateEvent', 'FC', false, false)]
    local procedure BTRowC(var Rec: Record "XN TRow"; var xRec: Record "XN TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('BC ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BCX');
        xRec.Chg(L.GetMode('subC'));
        L.Put('BC out ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XN TRow", 'OnAfterValidateEvent', 'FC', false, false)]
    local procedure ATRowC(var Rec: Record "XN TRow"; var xRec: Record "XN TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XN Log";
    begin
        L.Put('AC ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('ACX');
    end;
}

codeunit 96015 "XN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XN Log";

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

    local procedure SeedRow(var R: Record "XN Row")
    begin
        R.Reset();
        R.DeleteAll();
        AddRow(R, 'A', 'a');
        AddRow(R, 'B', 'b');
        AddRow(R, 'C', 'a');
        Log.Take();
    end;

    local procedure AddRow(var R: Record "XN Row"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Insert();
    end;

    local procedure V1Row(var R: Record "XN Row")
    begin
        R.SetRange(Val, 'a');
    end;

    local procedure V2Row(var R: Record "XN Row")
    begin
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
    end;

    local procedure SeedTRow(var R: Record "XN TRow")
    begin
        R.Reset();
        R.DeleteAll();
        AddTRow(R, 'A', 'a');
        AddTRow(R, 'B', 'b');
        AddTRow(R, 'C', 'a');
        Log.Take();
    end;

    local procedure AddTRow(var R: Record "XN TRow"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Insert();
    end;

    local procedure V1TRow(var R: Record "XN TRow")
    begin
        R.SetRange(Val, 'a');
    end;

    local procedure V2TRow(var R: Record "XN TRow")
    begin
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
    end;

    [Test]
    procedure NestS1_Stored_none_V1()
    // CLAIM: nested Validate (A validates B); no reader changes the view; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_none_V2()
    // CLAIM: nested Validate (A validates B); no reader changes the view; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_range_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetRange; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_range_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## T A [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## TAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## T A pre [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## BB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## BBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## ABX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## AA [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## AAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_key_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## T A [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## TAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## T A pre [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## BB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## T B [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## AB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## ABX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## AA [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_key_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## T A [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## TAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## T A pre [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## BB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## AA [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Reset; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Stored_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Reset; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_range_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetRange; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_range_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## AB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Expect('log2', 'ABX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## AA [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## AAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_key_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## T B [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## AB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## ABX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## AA [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_key_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'ABX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## AA [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Reset; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Stored_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Reset; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_range_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetRange; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: Z]Code|YNN|0|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_range_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## BB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## BBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## ABX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## AA [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## AAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_key_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## BB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## T B [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## AB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## ABX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## AA [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_key_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## BB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## AA [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Reset; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Stored_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Reset; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Stored_none_V1()
    // CLAIM: nested Validate (A validates B validates C); no reader changes the view; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Stored_none_V2()
    // CLAIM: nested Validate (A validates B validates C); no reader changes the view; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS4_Stored_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetRange; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Stored_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## T A [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## TAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## T A pre [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x// ## BB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## BBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/');
        Observer.Expect('log2', 'BC [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## BCX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## BC out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## T C [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## TCX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AC [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## ACX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## ABX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AA [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Expect('log3', 'AAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS4_Stored_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## T A [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## TAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## T A pre [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x// ## BB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## T B [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BC [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## BCX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## BC out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## TCX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AC [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## ACX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## ABX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AA [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Stored_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS4_Stored_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## T A [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## TAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## T A pre [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x// ## BB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'BC [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## BCX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log3', 'AA [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS4_Stored_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS4_Stored_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Reset; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'AC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Stored_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Reset; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'AC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Stored_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetRange; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Stored_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/ ## BC [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## BC out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## T C [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## TCX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AC [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## ACX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## ABX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AA [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS5_Stored_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## T B [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/ ## BC [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## BCX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## BC out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## TCX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AC [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## ACX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## ABX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AA [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Stored_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS5_Stored_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log3', 'AAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS5_Stored_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS5_Stored_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Reset; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Stored_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Reset; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Stored_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetRange; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: Z]Code|YNN|0|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Stored_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## T C [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## TCX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AC [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## ACX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AB [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## ABX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AA [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB ## AAX [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/// | [Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes, Val: Z]Val|NYY|0|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS6_Stored_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## TCX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AC [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## ACX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AB [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## ABX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AA [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB ## AAX [Val: A]Val|NNN|2|A/A/x/// | [Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Stored_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS6_Stored_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes, Val: A]Code|YYY|1|A/A/x/// | [Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS6_Stored_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS6_Stored_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Reset; stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: A]Code|YNN|2|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Stored_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Reset; stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BCX [Marked: Yes]Val|NYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | []Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_none_V1()
    // CLAIM: nested Validate (A validates B); no reader changes the view; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_none_V2()
    // CLAIM: nested Validate (A validates B); no reader changes the view; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_range_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_range_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_key_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_key_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_Temp_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_range_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_range_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_key_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_key_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_Temp_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_range_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_range_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_key_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_key_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_Temp_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(false);
        Log.SetMode('pre', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_none_V1()
    // CLAIM: nested Validate (A validates B validates C); no reader changes the view; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_none_V2()
    // CLAIM: nested Validate (A validates B validates C); no reader changes the view; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS4_Temp_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_Temp_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_Temp_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_Temp_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.Setup(true);
        Log.SetMode('subC', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_none_V1()
    // CLAIM: nested Validate (A validates B); no reader changes the view; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_none_V2()
    // CLAIM: nested Validate (A validates B); no reader changes the view; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_range_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_range_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_key_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_key_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS1_TblTemp_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FA changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_range_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_range_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_key_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_key_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS2_TblTemp_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnBefore subscriber of FB changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_range_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_range_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_key_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_key_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_mark_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_mark_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_reset_V1()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS3_TblTemp_reset_V2()
    // CLAIM: nested Validate (A validates B); the OnValidate trigger of FA before it validates FB changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(false);
        Log.SetMode('pre', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('log2', 'AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_none_V1()
    // CLAIM: nested Validate (A validates B validates C); no reader changes the view; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_none_V2()
    // CLAIM: nested Validate (A validates B validates C); no reader changes the view; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', '');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;








    [Test]
    procedure NestS4_TblTemp_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS4_TblTemp_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FA changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subA', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS5_TblTemp_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FB changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subB', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_range_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_range_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'range');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Val: Z]Code|YNN|0|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_key_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_key_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'key');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Val|NNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_mark_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_mark_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'mark');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX [Marked: Yes]Code|YYY|1|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_reset_V1()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## T C []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'TCX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;

    [Test]
    procedure NestS6_TblTemp_reset_V2()
    // CLAIM: nested Validate (A validates B validates C); the OnBefore subscriber of FC changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: the view and values every reader of the whole chain sees in xRec and Rec
    var
        R: Record "XN TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.Setup(true);
        Log.SetMode('subC', 'reset');
        R.Validate(FA, 'x');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BA out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## TAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## T A pre []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x// ## BB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BB out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## T B []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## TBX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/ ## BC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## BC out []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('log2', 'T C []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## TCX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AC []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ACX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AB []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## ABX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AA []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB ## AAX []Code|YNN|3|A/A/x/// | [Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x/x/fromA/fromB');
        Observer.Verify();
    end;
}
