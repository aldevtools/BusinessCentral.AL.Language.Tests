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


codeunit 76122 "DKC Uq State"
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

codeunit 76118 "DKC Uq Op"
{
    TableNo = "DKC Uq";

    trigger OnRun()
    var
        State: Codeunit "DKC Uq State";
    begin
        case State.Op() of
            'insert':
                Rec.Insert();
            'modify':
                Rec.Modify();
            'delete':
                Rec.Delete();
            'deleteall':
                Rec.DeleteAll();
        end;
    end;
}

codeunit 76120 "DKC Uq Tests"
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
        R: Record "DKC Uq";
    begin
        R.DeleteAll();
        Clear(R);
        R.Id := 1;
        R.Dc := Val(20) - 0.00000000000000000001;
        R.Info := 'lo';
        R.Insert();
        Clear(R);
        R.Id := 2;
        R.Dc := Val(StoredDec);
        R.Info := 'hit';
        R.Insert();
        Clear(R);
        R.Id := 3;
        R.Dc := Val(20) + 0.00000000000000000001;
        R.Info := 'hi';
        R.Insert();
    end;

    local procedure Rows(): Text
    var
        R: Record "DKC Uq";
        Result: Text;
    begin
        R.SetCurrentKey(Id);
        if R.FindSet() then
            repeat
                Result += Format(R.Id) + ':' + R.Info + '=' + Scaled(R.Dc) + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure Summary(var R: Record "DKC Uq"): Text
    var
        Result: Text;
    begin
        Result := Format(R.Count()) + '|';
        R.Info := 'untouched';
        Result += Format(R.FindFirst()) + '|' + R.Info;
        exit(Result);
    end;

    local procedure RunOp(OpName: Text; var R: Record "DKC Uq"): Text
    var
        State: Codeunit "DKC Uq State";
        Ok: Boolean;
    begin
        State.Set(OpName, 0);
        Commit();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"DKC Uq Op", R);
        if Ok then
            exit('ok');
        exit('error: ' + GetLastErrorText());
    end;

    local procedure Observe(NewNeg: Boolean; NewStoredDec: Integer; NewLookupDec: Integer)
    var
        R: Record "DKC Uq";
        V: Decimal;
        Found: Boolean;
    begin
        Setup(NewNeg, NewStoredDec, NewLookupDec);
        V := Val(LookupDec);
        Seed();
        Observer.Observe('value', Scaled(V));
        Observer.Observe('stored', Rows());

        R.SetCurrentKey(Dc);
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('=');
        Observer.Observe('find_eq_noid', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := 2;
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('=');
        Observer.Observe('find_eq', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := 2;
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('>=');
        Observer.Observe('find_ge', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := 2;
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
        R.Id := 99;
        R.Dc := V;
        R.Info := 'new';
        Observer.Observe('insert', RunOp('insert', R));
        Observer.Observe('insert_rows', Rows());

        Seed();
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := 2;
        R.Dc := V;
        Found := R.Find('=');
        Observer.Observe('pre_find', Format(Found));
        R.Info := 'mod';
        Observer.Observe('modify_after_find', RunOp('modify', R));
        Observer.Observe('modify_after_find_rows', Rows());

        Seed();
        Clear(R);
        R.Get(2);
        R.Dc := V;
        R.Info := 'dc_hit';
        Observer.Observe('modify_dc_hit', RunOp('modify', R));
        Observer.Observe('modify_dc_hit_rows', Rows());

        Seed();
        Clear(R);
        R.Get(1);
        R.Dc := V;
        R.Info := 'dc_lo';
        Observer.Observe('modify_dc_lo', RunOp('modify', R));
        Observer.Observe('modify_dc_lo_rows', Rows());

        Seed();
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := 2;
        R.Dc := V;
        Found := R.Find('=');
        Observer.Observe('pre_find', Format(Found));
        Observer.Observe('delete_after_find', RunOp('delete', R));
        Observer.Observe('delete_after_find_rows', Rows());

        Seed();
        Clear(R);
        R.SetRange(Dc, V);
        Observer.Observe('deleteall_range', RunOp('deleteall', R));
        Observer.Observe('deleteall_range_rows', Rows());

        Seed();
        Clear(R);
        R.Id := 98;
        R.Dc := Val(20) + 0.000000000000000000059;
        R.Info := 'long';
        Observer.Observe('insert_long', RunOp('insert', R));
        Observer.Observe('insert_long_rows', Rows());

        Seed();
        Clear(R);
        R.Get(2);
        R.Dc := Val(20) + 0.000000000000000000059;
        R.Info := 'dc_long';
        Observer.Observe('modify_dc_long', RunOp('modify', R));
        Observer.Observe('modify_dc_long_rows', Rows());
        R.Reset();
        R.DeleteAll();
        Commit();
    end;

    [Test]
    procedure Pos_S20_L20()
    begin
        Observe(false, 20, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S20_L21()
    begin
        Observe(false, 20, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S20_L28()
    begin
        Observe(false, 20, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.99999999e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S21_L20()
    begin
        Observe(false, 21, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S21_L21()
    begin
        Observe(false, 21, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S21_L28()
    begin
        Observe(false, 21, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.99999999e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S28_L20()
    begin
        Observe(false, 28, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S28_L21()
    begin
        Observe(false, 28, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Pos_S28_L28()
    begin
        Observe(false, 28, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.99999999e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=0+1234567890e-20,2:mod=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=0+1234567890e-20,2:dc_hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=0+1234567890e-20,3:hi=0+1234567892e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=0+1234567890e-20,2:hit=0+1234567891e-20,3:hi=0+1234567892e-20,98:long=0+1234567896e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=0+1234567890e-20,2:dc_long=0+1234567896e-20,3:hi=0+1234567892e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S20_L20()
    begin
        Observe(true, 20, 20);
        Observer.Expect('value', '-0+1234567891e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S20_L21()
    begin
        Observe(true, 20, 21);
        Observer.Expect('value', '-0+1234567891.9e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891.9e-20');
        Observer.Expect('find_eq', 'No|untouched|-0+1234567891.9e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S20_L28()
    begin
        Observe(true, 20, 28);
        Observer.Expect('value', '-0+1234567891.99999999e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'No|untouched|-0+1234567891.99999999e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S21_L20()
    begin
        Observe(true, 21, 20);
        Observer.Expect('value', '-0+1234567891e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S21_L21()
    begin
        Observe(true, 21, 21);
        Observer.Expect('value', '-0+1234567891.9e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891.9e-20');
        Observer.Expect('find_eq', 'No|untouched|-0+1234567891.9e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S21_L28()
    begin
        Observe(true, 21, 28);
        Observer.Expect('value', '-0+1234567891.99999999e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'No|untouched|-0+1234567891.99999999e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S28_L20()
    begin
        Observe(true, 28, 20);
        Observer.Expect('value', '-0+1234567891e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'Yes');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S28_L21()
    begin
        Observe(true, 28, 21);
        Observer.Expect('value', '-0+1234567891.9e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891.9e-20');
        Observer.Expect('find_eq', 'No|untouched|-0+1234567891.9e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;







    [Test]
    procedure Neg_S28_L28()
    begin
        Observe(true, 28, 28);
        Observer.Expect('value', '-0+1234567891.99999999e-20');
        Observer.Expect('stored', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('find_eq_noid', 'No|untouched|-0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'No|untouched|-0+1234567891.99999999e-20');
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
        Observer.Expect('insert', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('insert_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('modify_after_find', 'ok');
        Observer.Expect('modify_after_find_rows', '1:lo=-0+1234567892e-20,2:mod=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_hit', 'ok');
        Observer.Expect('modify_dc_hit_rows', '1:lo=-0+1234567892e-20,2:dc_hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('modify_dc_lo', 'error: There is already a record in table DKC Uq that has the same values in a unique index for the following fields: Dc=''-0.000000000012345679''');
        Observer.Expect('modify_dc_lo_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('pre_find', 'No');
        Observer.Expect('delete_after_find', 'ok');
        Observer.Expect('delete_after_find_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('deleteall_range', 'ok');
        Observer.Expect('deleteall_range_rows', '1:lo=-0+1234567892e-20,3:hi=-0+1234567890e-20,');
        Observer.Expect('insert_long', 'ok');
        Observer.Expect('insert_long_rows', '1:lo=-0+1234567892e-20,2:hit=-0+1234567891e-20,3:hi=-0+1234567890e-20,98:long=-0+1234567885e-20,');
        Observer.Expect('modify_dc_long', 'ok');
        Observer.Expect('modify_dc_long_rows', '1:lo=-0+1234567892e-20,2:dc_long=-0+1234567885e-20,3:hi=-0+1234567890e-20,');
        Observer.Verify();
    end;






}
