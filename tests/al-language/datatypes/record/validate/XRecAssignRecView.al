// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 97961..97967
// local object: a table procedure that assigns to xRec (a field, the whole record, Init) while a Validate runs, with the view of Rec and xRec shown
// Probe (al-runner issue 6924, runner PR 10963): Validate(Name, 'nv') on a table with a base OnValidate trigger, a table extension with OnBeforeValidate and OnAfterValidate triggers, and OnBefore and OnAfter
//  subscribers (by var). A table procedure assigns to xRec: AssignNm sets xRec.Name, AssignRc does xRec := Rec, AssignIn does xRec.Init(), AssignRcF sets a filter on xRec and then does xRec := Rec.
//  The call sits in the OnBefore subscriber (Bs), the OnAfter subscriber (As), the OnValidate trigger of the table (Tr) or the extension OnBeforeValidate trigger (Eb); the log codeunit says which one calls.
//  Every reader (subscribers, triggers, the procedure before and after the assignment, the caller afterwards) logs the view (filters, key, ascending, marked only, mark, count) and the values Code/Val/Name/Other of
//  xRec and Rec. Rec.Name is the new value 'nv' and xRec.Name the old one, so xRec and Rec differ in a field the log shows. Rec.Val is changed before the Validate; xRec already holds that Val.
//  Record states: Full = stored row A read with Get, then Val changed; Blank = Init, Code N, Val changed; V1 = SetRange(Val) set on the record variable before the Validate.
//  Variables: stored table (Stored), temporary variable of a stored table (Temp), table with TableType = Temporary (TblTemp).
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines.
// Not measured: a procedure that assigns to the xRec of another record, Rec := xRec, assignment from a page, start views other than SetRange(Val), two extensions.
// BC versions: 27, 28, 29

codeunit 97961 "XA Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        ArmProc: Text;
        ArmSite: Text;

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

    procedure Arm(NewProc: Text; NewSite: Text)
    begin
        ArmProc := NewProc;
        ArmSite := NewSite;
    end;

    procedure ProcAt(Site: Text): Text
    begin
        if Site = ArmSite then
            exit(ArmProc);
    end;
}

table 97962 "XA Row"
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
                RunAt('Tr');
            end;
        }
        field(4; Other; Text[30]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    var
        L: Codeunit "XA Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name + '/' + Other);
    end;

    local procedure Flag(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    local procedure Both(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure RunAt(Site: Text)
    begin
        case L.ProcAt(Site) of
            'Nm':
                AssignNm();
            'Rc':
                AssignRc();
            'In':
                AssignIn();
            'RcF':
                AssignRcF();
        end;
    end;

    procedure AssignNm()
    begin
        Both('P Nm pre');
        xRec.Name := 'ASSIGNED';
        Both('P Nm post');
    end;

    procedure AssignRc()
    begin
        Both('P Rc pre');
        xRec := Rec;
        Both('P Rc post');
    end;

    procedure AssignIn()
    begin
        Both('P In pre');
        xRec.Init();
        Both('P In post');
    end;

    procedure AssignRcF()
    begin
        Both('P RcF pre');
        xRec.SetRange(Other, 'q');
        Both('P RcF mid');
        xRec := Rec;
        Both('P RcF post');
    end;
}

table 97963 "XA TRow"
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
                RunAt('Tr');
            end;
        }
        field(4; Other; Text[30]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    var
        L: Codeunit "XA Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name + '/' + Other);
    end;

    local procedure Flag(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    local procedure Both(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure RunAt(Site: Text)
    begin
        case L.ProcAt(Site) of
            'Nm':
                AssignNm();
            'Rc':
                AssignRc();
            'In':
                AssignIn();
            'RcF':
                AssignRcF();
        end;
    end;

    procedure AssignNm()
    begin
        Both('P Nm pre');
        xRec.Name := 'ASSIGNED';
        Both('P Nm post');
    end;

    procedure AssignRc()
    begin
        Both('P Rc pre');
        xRec := Rec;
        Both('P Rc post');
    end;

    procedure AssignIn()
    begin
        Both('P In pre');
        xRec.Init();
        Both('P In post');
    end;

    procedure AssignRcF()
    begin
        Both('P RcF pre');
        xRec.SetRange(Other, 'q');
        Both('P RcF mid');
        xRec := Rec;
        Both('P RcF post');
    end;
}

tableextension 97964 "XA Row Ext" extends "XA Row"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
                RunAt('Eb');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
    }

    var
        L: Codeunit "XA Log";
}

tableextension 97965 "XA TRow Ext" extends "XA TRow"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
                RunAt('Eb');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
    }

    var
        L: Codeunit "XA Log";
}

codeunit 97966 "XA Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XA Row", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BRow(var Rec: Record "XA Row"; var xRec: Record "XA Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XA Log";
    begin
        L.Put('BV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.RunAt('Bs');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure ARow(var Rec: Record "XA Row"; var xRec: Record "XA Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XA Log";
    begin
        L.Put('AV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.RunAt('As');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA TRow", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BTRow(var Rec: Record "XA TRow"; var xRec: Record "XA TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XA Log";
    begin
        L.Put('BV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.RunAt('Bs');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA TRow", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure ATRow(var Rec: Record "XA TRow"; var xRec: Record "XA TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XA Log";
    begin
        L.Put('AV ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.RunAt('As');
    end;
}

codeunit 97967 "XA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XA Log";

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

    local procedure SeedRow(var R: Record "XA Row")
    begin
        R.Reset();
        R.DeleteAll();
        AddRow(R, 'A', 'a');
        AddRow(R, 'B', 'b');
        AddRow(R, 'C', 'a');
        Log.Take();
    end;

    local procedure AddRow(var R: Record "XA Row"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Other := 'o';
        R.Insert();
    end;

    local procedure SeedTRow(var R: Record "XA TRow")
    begin
        R.Reset();
        R.DeleteAll();
        AddTRow(R, 'A', 'a');
        AddTRow(R, 'B', 'b');
        AddTRow(R, 'C', 'a');
        Log.Take();
    end;

    local procedure AddTRow(var R: Record "XA TRow"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Other := 'o';
        R.Insert();
    end;

    [Test]
    procedure XaNm_Bs_Stored_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_Stored_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_Stored_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_Temp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_Temp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_Temp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_TblTemp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_TblTemp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Bs_TblTemp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnBeforeValidate subscriber; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_Stored_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_Stored_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_Stored_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_Temp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_Temp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_Temp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_TblTemp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_TblTemp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_As_TblTemp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the OnAfterValidate subscriber; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_Stored_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_Stored_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_Stored_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_Temp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_Temp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_Temp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_TblTemp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_TblTemp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Tr_TblTemp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the table OnValidate trigger; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_Stored_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_Stored_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_Stored_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_Temp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_Temp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_Temp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_TblTemp_FullV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_TblTemp_FullV1()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Nm post []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/ASSIGNED/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaNm_Eb_TblTemp_BlankV0()
    // CLAIM: the table procedure that sets xRec.Name is called in the extension OnBeforeValidate trigger; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Nm', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Nm post []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/ASSIGNED/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_Stored_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_Stored_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_Temp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_Temp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Bs_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnBeforeValidate subscriber; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_Stored_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_Stored_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_Temp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_Temp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_As_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the OnAfterValidate subscriber; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_Stored_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_Stored_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_Temp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_Temp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Tr_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the table OnValidate trigger; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_Stored_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_Stored_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_Temp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_Temp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P Rc post []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRc_Eb_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec := Rec is called in the extension OnBeforeValidate trigger; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('Rc', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P Rc post []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_Stored_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_Stored_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_Temp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_Temp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Bs_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnBeforeValidate subscriber; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_Stored_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_Stored_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_Temp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_Temp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_As_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the OnAfterValidate subscriber; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'As');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_Stored_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_Stored_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_Temp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_Temp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Tr_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the table OnValidate trigger; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_Stored_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_Stored_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Val: A]Code|YNN|2|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_Stored_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_Temp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_Temp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_Temp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_TblTemp_FullV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## EA []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o ## AV []Code|YNN|3|A/// | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_TblTemp_FullV1()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P In post []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV []Code|YNN|3|A/// | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaIn_Eb_TblTemp_BlankV0()
    // CLAIM: the table procedure that does xRec.Init() is called in the extension OnBeforeValidate trigger; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('In', 'Eb');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P In post []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## EA []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/ ## AV []Code|YNN|3|N/// | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_Stored_FullV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## EB [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## T [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Expect('after', '[Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_Stored_FullV1()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF mid [Val: A, Other: q]Code|YNN|0|A/CHG/x/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## P RcF post [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## EB [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## T [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## EA [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## AV [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A, Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_Stored_BlankV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF mid [Other: q]Code|YNN|0|N/CHG// | [Other: q]Code|YNN|0|N/CHG/nv/ ## P RcF post [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/ ## EB [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/ ## T [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/ ## EA [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/ ## AV [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/');
        Observer.Expect('after', '[Other: q]Code|YNN|0|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_Temp_FullV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EB [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_Temp_FullV1()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_Temp_BlankV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF mid [Other: q]Code|YNN|0|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF post [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EB [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_TblTemp_FullV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EB [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## T [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_TblTemp_FullV1()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Bs_TblTemp_BlankV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the OnBeforeValidate subscriber; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('RcF', 'Bs');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF mid [Other: q]Code|YNN|0|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF post [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EB [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## T [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_Stored_FullV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | [Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Expect('after', '[Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_Stored_FullV1()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF pre [Val: A]Code|YNN|2|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF mid [Val: A, Other: q]Code|YNN|0|A/CHG/x/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## P RcF post [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## EA [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o ## AV [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A, Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A, Other: q]Code|YNN|0|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_Stored_BlankV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row";
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF mid [Other: q]Code|YNN|0|N/CHG// | [Other: q]Code|YNN|0|N/CHG/nv/ ## P RcF post [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/ ## EA [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/ ## AV [Other: q]Code|YNN|0|N/CHG/nv/ | [Other: q]Code|YNN|0|N/CHG/nv/');
        Observer.Expect('after', '[Other: q]Code|YNN|0|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_Temp_FullV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_Temp_FullV1()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; temporary variable of the stored table; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_Temp_BlankV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; temporary variable of the stored table; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA Row" temporary;
    begin
        SeedRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF mid [Other: q]Code|YNN|0|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF post [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_TblTemp_FullV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | []Code|YNN|3|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | []Code|YNN|3|A/CHG/nv/o');
        Observer.Expect('after', '[]Code|YNN|3|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_TblTemp_FullV1()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; table with TableType Temporary; stored row A read with Get under SetRange(Val): what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.SetRange(Val, 'a');
        R.Get('A');
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EB []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## T []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF pre []Code|YNN|3|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF mid [Other: q]Code|YNN|0|A/CHG/x/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## P RcF post [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## EA [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o ## AV [Other: q]Code|YNN|0|A/CHG/nv/o | [Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/CHG/nv/o');
        Observer.Verify();
    end;

    [Test]
    procedure XaRcF_Tr_TblTemp_BlankV0()
    // CLAIM: the table procedure that sets a filter on xRec and then does xRec := Rec is called in the table OnValidate trigger; table with TableType Temporary; Init, Code N, no view: what xRec and Rec show afterwards in every reader
    var
        R: Record "XA TRow";
    begin
        SeedTRow(R);
        R.Init();
        R."Code" := 'N';
        R.Val := 'chg';
        Log.Arm('RcF', 'Tr');
        R.Validate(Name, 'nv');
        Log.Arm('', '');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'BV []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## EB []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## T []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF pre []Code|YNN|3|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF mid [Other: q]Code|YNN|0|N/CHG// | []Code|YNN|3|N/CHG/nv/ ## P RcF post [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## EA [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/ ## AV [Other: q]Code|YNN|0|N/CHG/nv/ | []Code|YNN|3|N/CHG/nv/');
        Observer.Expect('after', '[]Code|YNN|3|N/CHG/nv/');
        Observer.Verify();
    end;
}
