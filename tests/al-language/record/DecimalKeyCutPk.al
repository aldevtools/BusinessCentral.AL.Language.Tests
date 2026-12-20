// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: tables DKC Pk (Decimal primary key) and DKC Uq (Decimal unique secondary key, Integer primary key), Probe Observer (69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app); every literal asserted below is what those tiers produced, all three gave identical values.
// Facts: a Decimal with more than 20 decimals used as a primary key field (Pk) and as a unique secondary key field (Uq).
//   Stored row values S have 20, 21 or 28 decimals, both signs; neighbour rows lo and hi lie one unit of the 20th decimal below and above. Lookup values L have 20, 21 or 28 decimals.
//   Values are shown as head+tail: head is the value cut at 10 decimals, tail the rest in units of 1e-20 (the AL Decimal keeps 18 significant digits, and Format shows 18 decimals).
//   - A key value is stored cut to 20 decimals toward zero, not rounded; S20, S21 and S28 store the same row (insert of a longer new value too).
//   - Get, Modify, Delete, Rename, Insert and every filter that needs more than "=" use the cut value for any L.
//   - Pk: SetRange or SetFilter with "=" and L21 or L28 has Count 1, but FindFirst, FindLast and FindSet find nothing; Uq finds the row. Uq Find("=") with the Id filled
//     does not find the row for L21 and L28 either; Pk Find("=") does. Find(">=") and Find("<=") skip an equal row for every precision;
//     this is not Decimal-specific: RcAGetFind.al Find_SearchStrings_Neighbours pins it for an Integer key (geExact: Find(">=") on key 40 gives 50), Control.al has it at 2 decimals.
//   - The duplicate-key errors of Insert, Rename and Modify show the value rounded at 18 decimals.
// Version differences: none.
// BC versions: 27, 28, 29
// local object: the probe needs its own tables with a Decimal primary key and a unique Decimal key.


codeunit 76116 "DKC Pk State"
{
    SingleInstance = true;

    var
        OpName: Text;
        NewValue: Decimal;

    procedure Set(NewOp: Text; NewDc: Decimal)
    begin
        OpName := NewOp;
        NewValue := NewDc;
    end;

    procedure Op(): Text
    begin
        exit(OpName);
    end;

    procedure NewDc(): Decimal
    begin
        exit(NewValue);
    end;
}

codeunit 76117 "DKC Pk Op"
{
    TableNo = "DKC Pk";

    trigger OnRun()
    var
        State: Codeunit "DKC Pk State";
    begin
        case State.Op() of
            'insert':
                Rec.Insert();
            'modify':
                Rec.Modify();
            'delete':
                Rec.Delete();
            'rename':
                Rec.Rename(State.NewDc());
            'deleteall':
                Rec.DeleteAll();
        end;
    end;
}

codeunit 76119 "DKC Pk Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Neg: Boolean;
        StoredDec: Integer;
        LookupDec: Integer;

    local procedure Val(Decimals: Integer): Decimal
    var
        V: Decimal;
    begin
        case Decimals of
            20:
                V := 0.00000000001234567891;
            21:
                V := 0.000000000012345678919;
            28:
                V := 0.0000000000123456789199999999;
        end;
        if Neg then
            exit(-V);
        exit(V);
    end;

    local procedure Scaled(Amount: Decimal): Text
    var
        H: Decimal;
    begin
        if Amount < 0 then
            exit('-' + Scaled(-Amount));
        H := Round(Amount, 0.0000000001, '<');
        exit(Format(H, 0, 9) + '+' + Format((Amount - H) * 10000000000.0 * 10000000000.0, 0, 9) + 'e-20');
    end;

    local procedure Setup(NewNeg: Boolean; NewStoredDec: Integer; NewLookupDec: Integer)
    begin
        Neg := NewNeg;
        StoredDec := NewStoredDec;
        LookupDec := NewLookupDec;
    end;

    local procedure Seed()
    var
        R: Record "DKC Pk";
    begin
        R.DeleteAll();
        Clear(R);
        R.Dc := Val(20) - 0.00000000000000000001;
        R.Info := 'lo';
        R.Insert();
        Clear(R);
        R.Dc := Val(StoredDec);
        R.Info := 'hit';
        R.Insert();
        Clear(R);
        R.Dc := Val(20) + 0.00000000000000000001;
        R.Info := 'hi';
        R.Insert();
    end;

    local procedure Rows(): Text
    var
        R: Record "DKC Pk";
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += R.Info + '=' + Scaled(R.Dc) + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure Summary(var R: Record "DKC Pk"): Text
    var
        Result: Text;
    begin
        Result := Format(R.Count()) + '|';
        R.Info := 'untouched';
        Result += Format(R.FindFirst()) + '|' + R.Info;
        exit(Result);
    end;

    local procedure RunOp(OpName: Text; var R: Record "DKC Pk"; NewDc: Decimal): Text
    var
        State: Codeunit "DKC Pk State";
        Ok: Boolean;
    begin
        State.Set(OpName, NewDc);
        Commit();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"DKC Pk Op", R);
        if Ok then
            exit('ok');
        exit('error: ' + GetLastErrorText());
    end;

    local procedure Observe(NewNeg: Boolean; NewStoredDec: Integer; NewLookupDec: Integer)
    var
        R: Record "DKC Pk";
        V: Decimal;
        Found: Boolean;
    begin
        Setup(NewNeg, NewStoredDec, NewLookupDec);
        V := Val(LookupDec);
        Seed();
        Observer.Observe('value', Scaled(V));
        Observer.Observe('stored', Rows());

        R.Info := 'untouched';
        Found := R.Get(V);
        Observer.Observe('get', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('=');
        Observer.Observe('find_eq', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('>=');
        Observer.Observe('find_ge', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('<=');
        Observer.Observe('find_le', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));

        Clear(R);
        R.SetRange(Dc, V);
        Observer.Observe('range', Summary(R));
        Observer.Observe('range_text', R.GetFilter(Dc));
        Observer.Observe('range_isempty', Format(R.IsEmpty()));
        R.Info := 'untouched';
        Observer.Observe('range_findlast', Format(R.FindLast()) + '|' + R.Info);
        R.Info := 'untouched';
        Observer.Observe('range_findset', Format(R.FindSet()) + '|' + R.Info);
        R.Reset();
        R.SetFilter(Dc, '%1', V);
        Observer.Observe('filter_eq', Summary(R));
        Observer.Observe('filter_eq_text', R.GetFilter(Dc));
        R.SetFilter(Dc, '<%1', V);
        Observer.Observe('filter_lt', Summary(R));
        R.SetFilter(Dc, '>%1', V);
        Observer.Observe('filter_gt', Summary(R));
        R.SetFilter(Dc, '<=%1', V);
        Observer.Observe('filter_le', Summary(R));
        R.SetFilter(Dc, '>=%1', V);
        Observer.Observe('filter_ge', Summary(R));
        R.SetFilter(Dc, '<>%1', V);
        Observer.Observe('filter_ne', Summary(R));

        Clear(R);
        R.Dc := V;
        R.Info := 'new';
        Observer.Observe('insert', RunOp('insert', R, 0));
        Observer.Observe('insert_rows', Rows());

        Seed();
        Clear(R);
        R.Get(V);
        R.Info := 'mod';
        Observer.Observe('modify_after_get', RunOp('modify', R, 0));
        Observer.Observe('modify_after_get_rows', Rows());

        Seed();
        Clear(R);
        R.Dc := V;
        R.Info := 'blind';
        Observer.Observe('modify_blind', RunOp('modify', R, 0));
        Observer.Observe('modify_blind_rows', Rows());

        Seed();
        Clear(R);
        R.Dc := V;
        Observer.Observe('delete_blind', RunOp('delete', R, 0));
        Observer.Observe('delete_blind_rows', Rows());

        Seed();
        Clear(R);
        R.Get(V);
        Observer.Observe('delete_after_get', RunOp('delete', R, 0));
        Observer.Observe('delete_after_get_rows', Rows());

        Seed();
        Clear(R);
        R.SetRange(Dc, V);
        Observer.Observe('deleteall_range', RunOp('deleteall', R, 0));
        Observer.Observe('deleteall_range_rows', Rows());

        Seed();
        Clear(R);
        R.Get(Val(20));
        Observer.Observe('rename_hit', RunOp('rename', R, V));
        Observer.Observe('rename_hit_rows', Rows());

        Seed();
        Clear(R);
        R.Get(Val(20) - 0.00000000000000000001);
        Observer.Observe('rename_lo', RunOp('rename', R, V));
        Observer.Observe('rename_lo_rows', Rows());

        Seed();
        Clear(R);
        R.Get(Val(20));
        Observer.Observe('rename_hit_to_other', RunOp('rename', R, Val(20) + 0.00000000000000000005));
        Observer.Observe('rename_hit_to_other_rows', Rows());
        Seed();
        Clear(R);
        R.Dc := Val(20) + 0.000000000000000000059;
        R.Info := 'long';
        Observer.Observe('insert_long', RunOp('insert', R, 0));
        Observer.Observe('insert_long_rows', Rows());

        Seed();
        Clear(R);
        R.Get(Val(20));
        Observer.Observe('rename_long', RunOp('rename', R, Val(20) + 0.000000000000000000059));
        Observer.Observe('rename_long_rows', Rows());
        R.Reset();
        R.DeleteAll();
        Commit();
    end;

    [Test]
    procedure Pos_S20_L20()
    begin
        Observe(false, 20, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'Yes|hit');
        Observer.Expect('range_findset', 'Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S20_L21()
    begin
        Observe(false, 20, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S20_L28()
    begin
        Observe(false, 20, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S21_L20()
    begin
        Observe(false, 21, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'Yes|hit');
        Observer.Expect('range_findset', 'Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S21_L21()
    begin
        Observe(false, 21, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S21_L28()
    begin
        Observe(false, 21, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S28_L20()
    begin
        Observe(false, 28, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'Yes|hit');
        Observer.Expect('range_findset', 'Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S28_L21()
    begin
        Observe(false, 28, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S28_L28()
    begin
        Observe(false, 28, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|0+1234567892e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=0+1234567890e-20,blind=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,long=0+1234567896e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=0+1234567890e-20,hi=0+1234567892e-20,hit=0+1234567896e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S20_L20()
    begin
        Observe(true, 20, 20);
        Observer.Expect('value', '-0+1234567891e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'Yes|hit');
        Observer.Expect('range_findset', 'Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S20_L21()
    begin
        Observe(true, 20, 21);
        Observer.Expect('value', '-0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S20_L28()
    begin
        Observe(true, 20, 28);
        Observer.Expect('value', '-0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S21_L20()
    begin
        Observe(true, 21, 20);
        Observer.Expect('value', '-0+1234567891e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'Yes|hit');
        Observer.Expect('range_findset', 'Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S21_L21()
    begin
        Observe(true, 21, 21);
        Observer.Expect('value', '-0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S21_L28()
    begin
        Observe(true, 21, 28);
        Observer.Expect('value', '-0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S28_L20()
    begin
        Observe(true, 28, 20);
        Observer.Expect('value', '-0+1234567891e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'Yes|hit');
        Observer.Expect('range_findset', 'Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S28_L21()
    begin
        Observe(true, 28, 21);
        Observer.Expect('value', '-0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S28_L28()
    begin
        Observe(true, 28, 28);
        Observer.Expect('value', '-0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('get', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|-0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hi|-0+1234567890e-20');
        Observer.Expect('find_le', 'Yes|lo|-0+1234567892e-20');
        Observer.Expect('range', '1|No|untouched');
        Observer.Expect('range_text', '-0.000000000012345679');
        Observer.Expect('range_isempty', 'No');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '1|No|untouched');
        Observer.Expect('filter_eq_text', '-0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '1|Yes|hi');
        Observer.Expect('filter_le', '2|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '2|Yes|lo');
        Observer.Expect('insert', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_after_get', 'ok');
        Observer.Expect('modify_after_get_rows', 'lo=-0+1234567892e-20,mod=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('modify_blind', 'ok');
        Observer.Expect('modify_blind_rows', 'lo=-0+1234567892e-20,blind=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_blind', 'ok');
        Observer.Expect('delete_blind_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('delete_after_get', 'ok');
        Observer.Expect('delete_after_get_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit', 'ok');
        Observer.Expect('rename_hit_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_lo', 'error: The record in table DKC Pk already exists. Identification fields and values: Dc=''-0.000000000012345679''');
        Observer.Expect('rename_lo_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,');
        Observer.Expect('rename_hit_to_other', 'ok');
        Observer.Expect('rename_hit_to_other_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567886e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', 'lo=-0+1234567892e-20,hit=-0+1234567891e-20,hi=-0+1234567890e-20,long=-0+1234567885e-20,');
        Observer.Expect('rename_long', 'ok');
        Observer.Expect('rename_long_rows', 'lo=-0+1234567892e-20,hi=-0+1234567890e-20,hit=-0+1234567885e-20,');
        Observer.Verify();
    end;






}
