// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: tables DKC Pk (Decimal primary key) and DKC Uq (Decimal unique secondary key), Probe Observer (69160, support app)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (all three gave identical values for every test).
// Facts: a Decimal with more than 20 decimals as the value of a primary key field and of a unique secondary key field. The stored row has the value Val(S) (S = 20, 21 or 28
//   decimals; 0.12345678901234567891, 0.123456789012345678919 and 0.1234567890123456789199999999, and the same with a minus sign) and neighbor rows one unit of the 20th decimal below and above.
//   Every operation is called with Val(L) (L = 20, 21 or 28 decimals): Get, Find('='), SetRange and SetFilter (then FindFirst, Count and GetFilter), Insert of the value, Modify of
//   another field and of the key buffer, Rename (primary key), Modify of the unique field, Delete and DeleteAll. Writes run in a guarded Codeunit.Run, so the error text is observed.
// BC versions: 27, 28, 29
// local object: the probe needs its own tables with a Decimal primary key and a unique Decimal key.

table 76114 "DKC Pk"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Dc; Decimal) { }
        field(2; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 76115 "DKC Uq"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc) { Unique = true; }
    }
}

codeunit 76116 "DKC Op State"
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
        State: Codeunit "DKC Op State";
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

codeunit 76118 "DKC Uq Op"
{
    TableNo = "DKC Uq";

    trigger OnRun()
    var
        State: Codeunit "DKC Op State";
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
                V := 0.12345678901234567891;
            21:
                V := 0.123456789012345678919;
            28:
                V := 0.1234567890123456789199999999;
        end;
        if Neg then
            exit(-V);
        exit(V);
    end;

    local procedure Scaled(Amount: Decimal): Text
    begin
        exit(Format((Amount * 100000000000000.0) * 10000.0, 0, 9));
    end;

    local procedure Setup(NewNeg: Boolean; NewStoredDec: Integer; NewLookupDec: Integer)
    begin
        Neg := NewNeg;
        StoredDec := NewStored;
        LookupDec := NewLookup;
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
        State: Codeunit "DKC Op State";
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
        Setup(NewNeg, NewStored, NewLookup);
        V := Val(LookupDec);
        Seed();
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
    end;

    [Test]
    procedure Pos_S20_L20()
    begin
        Observe(false, 20, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S20_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21()
    begin
        Observe(false, 20, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S20_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28()
    begin
        Observe(false, 20, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S20_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20()
    begin
        Observe(false, 21, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S21_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21()
    begin
        Observe(false, 21, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S21_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28()
    begin
        Observe(false, 21, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S21_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20()
    begin
        Observe(false, 28, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S28_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21()
    begin
        Observe(false, 28, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S28_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28()
    begin
        Observe(false, 28, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S28_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20()
    begin
        Observe(true, 20, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S20_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21()
    begin
        Observe(true, 20, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S20_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28()
    begin
        Observe(true, 20, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S20_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20()
    begin
        Observe(true, 21, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S21_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21()
    begin
        Observe(true, 21, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S21_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28()
    begin
        Observe(true, 21, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S21_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20()
    begin
        Observe(true, 28, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S28_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21()
    begin
        Observe(true, 28, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S28_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28()
    begin
        Observe(true, 28, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S28_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28_More4()
    begin
        Observer.More();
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
                V := 0.12345678901234567891;
            21:
                V := 0.123456789012345678919;
            28:
                V := 0.1234567890123456789199999999;
        end;
        if Neg then
            exit(-V);
        exit(V);
    end;

    local procedure Scaled(Amount: Decimal): Text
    begin
        exit(Format((Amount * 100000000000000.0) * 10000.0, 0, 9));
    end;

    local procedure Setup(NewNeg: Boolean; NewStoredDec: Integer; NewLookupDec: Integer)
    begin
        Neg := NewNeg;
        StoredDec := NewStored;
        LookupDec := NewLookup;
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
        State: Codeunit "DKC Op State";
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
        Setup(NewNeg, NewStored, NewLookup);
        V := Val(LookupDec);
        Seed();
        Observer.Observe('stored', Rows());

        R.SetCurrentKey(Dc);
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('=');
        Observer.Observe('find_eq', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('>=');
        Observer.Observe('find_ge', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Dc := V;
        R.Info := 'untouched';
        Found := R.Find('<=');
        Observer.Observe('find_le', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));

        Clear(R);
        R.SetRange(Dc, V);
        Observer.Observe('range', Summary(R));
        Observer.Observe('range_text', R.GetFilter(Dc));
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
        R.Dc := V;
        R.Find('=');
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
        R.Dc := V;
        R.Find('=');
        Observer.Observe('delete_after_find', RunOp('delete', R));
        Observer.Observe('delete_after_find_rows', Rows());

        Seed();
        Clear(R);
        R.SetRange(Dc, V);
        Observer.Observe('deleteall_range', RunOp('deleteall', R));
        Observer.Observe('deleteall_range_rows', Rows());
    end;

    [Test]
    procedure Pos_S20_L20()
    begin
        Observe(false, 20, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S20_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21()
    begin
        Observe(false, 20, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S20_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28()
    begin
        Observe(false, 20, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S20_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S20_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20()
    begin
        Observe(false, 21, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S21_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21()
    begin
        Observe(false, 21, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S21_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28()
    begin
        Observe(false, 21, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S21_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S21_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20()
    begin
        Observe(false, 28, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S28_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21()
    begin
        Observe(false, 28, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S28_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28()
    begin
        Observe(false, 28, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Pos_S28_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Pos_S28_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20()
    begin
        Observe(true, 20, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S20_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21()
    begin
        Observe(true, 20, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S20_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28()
    begin
        Observe(true, 20, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S20_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S20_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20()
    begin
        Observe(true, 21, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S21_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21()
    begin
        Observe(true, 21, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S21_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28()
    begin
        Observe(true, 21, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S21_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S21_L28_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20()
    begin
        Observe(true, 28, 20);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S28_L20_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L20_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21()
    begin
        Observe(true, 28, 21);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S28_L21_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L21_More4()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28()
    begin
        Observe(true, 28, 28);
        Observer.Finish();
    end;

    [Test]
    procedure Neg_S28_L28_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28_More3()
    begin
        Observer.More();
    end;

    [Test]
    procedure Neg_S28_L28_More4()
    begin
        Observer.More();
    end;
}
