// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: tables DKC Pk (Decimal primary key) and DKC Uq (Decimal unique secondary key, Integer primary key), Probe Observer (69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app); every literal asserted below is what those tiers produced, all three gave identical values.
// Facts: the same Decimal key cut seen through RecordRef and FieldRef, and on a temporary table (Record and RecordRef): Find, SetRange and SetFilter with a lookup value of 20, 21 and 28 decimals against rows stored with 28 decimals.
//   - RecordRef and FieldRef on the stored tables (DKC Pk, DKC Uq) give what Record gives: Find, SetRange and SetFilter see a row stored with 28 decimals cut to 20 decimals; with a lookup of 21 or 28 decimals
//     Pk SetRange and SetFilter("=") count 1 but FindFirst, FindLast and FindSet find nothing; Uq Find("=") with the Id filled finds nothing for 21 or 28 decimals.
//   - A temporary table does not cut: a row keeps all its decimals (Pk and Uq alike, Record and RecordRef), "=" matches only the identical value, and a lookup of any other length finds
//     nothing with Get, Find("=") and SetRange/SetFilter("=") (Count 0). The other filters compare the full value. This file stores 28 decimals; DecimalKeyCutTmpStored.al measures stored 20 and 21 decimals,
//     the same lookups, and Insert, Modify, Rename and Delete on the temporary record. A failed Get on a cleared temporary record leaves the record as it was (Dc stays 0).
// Version differences: none.
// BC versions: 27, 28, 29
// local object: the probe uses the tables of DecimalKeyCutTables.al.



codeunit 76123 "DKC Ref Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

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

    local procedure DecOf(F: FieldRef): Decimal
    var
        D: Decimal;
    begin
        D := F.Value;
        exit(D);
    end;

    // ---- RecordRef and FieldRef (also on a temporary RecordRef) ----

    local procedure RefSeedRow(var RR: RecordRef; UseId: Boolean; Id: Integer; Dc: Decimal; Info: Text)
    var
        F: FieldRef;
    begin
        RR.Init();
        if UseId then begin
            F := RR.Field(1);
            F.Value := Id;
            F := RR.Field(2);
            F.Value := Dc;
            F := RR.Field(3);
            F.Value := Info;
        end else begin
            F := RR.Field(1);
            F.Value := Dc;
            F := RR.Field(2);
            F.Value := Info;
        end;
        RR.Insert();
    end;

    local procedure RefSeed(var RR: RecordRef; UseId: Boolean)
    begin
        RR.Reset();
        RR.DeleteAll();
        RefSeedRow(RR, UseId, 1, Val(20) - 0.00000000000000000001, 'lo');
        RefSeedRow(RR, UseId, 2, Val(28), 'hit');
        RefSeedRow(RR, UseId, 3, Val(20) + 0.00000000000000000001, 'hi');
    end;

    local procedure RefRows(var RR: RecordRef; UseId: Boolean): Text
    var
        Dc: FieldRef;
        Info: FieldRef;
        Result: Text;
    begin
        RR.Reset();
        if UseId then begin
            Dc := RR.Field(2);
            Info := RR.Field(3);
        end else begin
            Dc := RR.Field(1);
            Info := RR.Field(2);
        end;
        if RR.FindSet() then
            repeat
                Result += Format(Info.Value) + '=' + Scaled(DecOf(Dc)) + ',';
            until RR.Next() = 0;
        exit(Result);
    end;

    local procedure RefSummary(var RR: RecordRef; Info: FieldRef): Text
    var
        Result: Text;
    begin
        Result := Format(RR.Count()) + '|';
        Info.Value := 'untouched';
        Result += Format(RR.FindFirst()) + '|' + Format(Info.Value);
        exit(Result);
    end;

    local procedure RefFind(var RR: RecordRef; UseId: Boolean; Mode: Text; V: Decimal): Text
    var
        Dc: FieldRef;
        Info: FieldRef;
        Id: FieldRef;
        Found: Boolean;
    begin
        RR.Reset();
        RR.Init();
        if UseId then begin
            RR.CurrentKeyIndex(2);
            Id := RR.Field(1);
            Id.Value := 2;
            Dc := RR.Field(2);
            Info := RR.Field(3);
        end else begin
            Dc := RR.Field(1);
            Info := RR.Field(2);
        end;
        Dc.Value := V;
        Info.Value := 'untouched';
        Found := RR.Find(Mode);
        exit(Format(Found) + '|' + Format(Info.Value) + '|' + Scaled(DecOf(Dc)));
    end;

    local procedure RefObserve(TableNo: Integer; Temp: Boolean; UseId: Boolean; LookupDec: Integer)
    var
        RR: RecordRef;
        Dc: FieldRef;
        Info: FieldRef;
        V: Decimal;
    begin
        V := Val(LookupDec);
        RR.Open(TableNo, Temp);
        RefSeed(RR, UseId);
        Observer.Observe('value', Scaled(V));
        Observer.Observe('stored', RefRows(RR, UseId));
        Observer.Observe('find_eq', RefFind(RR, UseId, '=', V));
        Observer.Observe('find_ge', RefFind(RR, UseId, '>=', V));
        Observer.Observe('find_le', RefFind(RR, UseId, '<=', V));

        RR.Reset();
        if UseId then begin
            RR.CurrentKeyIndex(1);
            Dc := RR.Field(2);
            Info := RR.Field(3);
        end else begin
            Dc := RR.Field(1);
            Info := RR.Field(2);
        end;
        Dc.SetRange(V);
        Observer.Observe('range', RefSummary(RR, Info));
        Observer.Observe('range_text', Dc.GetFilter());
        Observer.Observe('range_isempty', Format(RR.IsEmpty()));
        Info.Value := 'untouched';
        Observer.Observe('range_findlast', Format(RR.FindLast()) + '|' + Format(Info.Value));
        Info.Value := 'untouched';
        Observer.Observe('range_findset', Format(RR.FindSet()) + '|' + Format(Info.Value));
        RR.Reset();
        Dc.SetFilter('%1', V);
        Observer.Observe('filter_eq', RefSummary(RR, Info));
        Observer.Observe('filter_eq_text', Dc.GetFilter());
        Dc.SetFilter('<%1', V);
        Observer.Observe('filter_lt', RefSummary(RR, Info));
        Dc.SetFilter('>%1', V);
        Observer.Observe('filter_gt', RefSummary(RR, Info));
        Dc.SetFilter('<=%1', V);
        Observer.Observe('filter_le', RefSummary(RR, Info));
        Dc.SetFilter('>=%1', V);
        Observer.Observe('filter_ge', RefSummary(RR, Info));
        Dc.SetFilter('<>%1', V);
        Observer.Observe('filter_ne', RefSummary(RR, Info));
    end;

    // ---- Record on a temporary table ----

    local procedure TmpPkSeed(var R: Record "DKC Pk" temporary)
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R.Dc := Val(20) - 0.00000000000000000001;
        R.Info := 'lo';
        R.Insert();
        R.Init();
        R.Dc := Val(28);
        R.Info := 'hit';
        R.Insert();
        R.Init();
        R.Dc := Val(20) + 0.00000000000000000001;
        R.Info := 'hi';
        R.Insert();
    end;

    local procedure TmpPkSummary(var R: Record "DKC Pk" temporary): Text
    var
        Result: Text;
    begin
        Result := Format(R.Count()) + '|';
        R.Info := 'untouched';
        Result += Format(R.FindFirst()) + '|' + R.Info;
        exit(Result);
    end;

    local procedure TmpPkFind(Mode: Text; V: Decimal): Text
    var
        R: Record "DKC Pk" temporary;
        Found: Boolean;
    begin
        TmpPkSeed(R);
        R.Init();
        R.Dc := V;
        R.Info := 'untouched';
        case Mode of
            '=':
                Found := R.Find('=');
            '>=':
                Found := R.Find('>=');
            '<=':
                Found := R.Find('<=');
        end;
        exit(Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
    end;

    local procedure TmpPkObserve(LookupDec: Integer)
    var
        R: Record "DKC Pk" temporary;
        V: Decimal;
        Found: Boolean;
    begin
        V := Val(LookupDec);
        TmpPkSeed(R);
        Observer.Observe('value', Scaled(V));
        R.Init();
        R.Dc := 0;
        R.Info := 'untouched';
        Found := R.Get(V);
        Observer.Observe('get', Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
        Observer.Observe('find_eq', TmpPkFind('=', V));
        Observer.Observe('find_ge', TmpPkFind('>=', V));
        Observer.Observe('find_le', TmpPkFind('<=', V));
        TmpPkSeed(R);
        R.Init();
        R.SetRange(Dc, V);
        Observer.Observe('range', TmpPkSummary(R));
        Observer.Observe('range_text', R.GetFilter(Dc));
        Observer.Observe('range_isempty', Format(R.IsEmpty()));
        R.Info := 'untouched';
        Observer.Observe('range_findlast', Format(R.FindLast()) + '|' + R.Info);
        R.Info := 'untouched';
        Observer.Observe('range_findset', Format(R.FindSet()) + '|' + R.Info);
        R.Reset();
        R.SetFilter(Dc, '%1', V);
        Observer.Observe('filter_eq', TmpPkSummary(R));
        Observer.Observe('filter_eq_text', R.GetFilter(Dc));
        R.SetFilter(Dc, '<%1', V);
        Observer.Observe('filter_lt', TmpPkSummary(R));
        R.SetFilter(Dc, '>%1', V);
        Observer.Observe('filter_gt', TmpPkSummary(R));
        R.SetFilter(Dc, '<=%1', V);
        Observer.Observe('filter_le', TmpPkSummary(R));
        R.SetFilter(Dc, '>=%1', V);
        Observer.Observe('filter_ge', TmpPkSummary(R));
        R.SetFilter(Dc, '<>%1', V);
        Observer.Observe('filter_ne', TmpPkSummary(R));
    end;

    local procedure TmpUqSeed(var R: Record "DKC Uq" temporary)
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R.Id := 1;
        R.Dc := Val(20) - 0.00000000000000000001;
        R.Info := 'lo';
        R.Insert();
        R.Init();
        R.Id := 2;
        R.Dc := Val(28);
        R.Info := 'hit';
        R.Insert();
        R.Init();
        R.Id := 3;
        R.Dc := Val(20) + 0.00000000000000000001;
        R.Info := 'hi';
        R.Insert();
    end;

    local procedure TmpUqSummary(var R: Record "DKC Uq" temporary): Text
    var
        Result: Text;
    begin
        Result := Format(R.Count()) + '|';
        R.Info := 'untouched';
        Result += Format(R.FindFirst()) + '|' + R.Info;
        exit(Result);
    end;

    local procedure TmpUqFind(Mode: Text; V: Decimal): Text
    var
        R: Record "DKC Uq" temporary;
        Found: Boolean;
    begin
        TmpUqSeed(R);
        R.Init();
        R.SetCurrentKey(Dc);
        R.Id := 2;
        R.Dc := V;
        R.Info := 'untouched';
        case Mode of
            '=':
                Found := R.Find('=');
            '>=':
                Found := R.Find('>=');
            '<=':
                Found := R.Find('<=');
        end;
        exit(Format(Found) + '|' + R.Info + '|' + Scaled(R.Dc));
    end;

    local procedure TmpUqObserve(LookupDec: Integer)
    var
        R: Record "DKC Uq" temporary;
        V: Decimal;
    begin
        V := Val(LookupDec);
        TmpUqSeed(R);
        Observer.Observe('value', Scaled(V));
        Observer.Observe('find_eq', TmpUqFind('=', V));
        Observer.Observe('find_ge', TmpUqFind('>=', V));
        Observer.Observe('find_le', TmpUqFind('<=', V));
        TmpUqSeed(R);
        R.Init();
        R.SetRange(Dc, V);
        Observer.Observe('range', TmpUqSummary(R));
        Observer.Observe('range_text', R.GetFilter(Dc));
        Observer.Observe('range_isempty', Format(R.IsEmpty()));
        R.Info := 'untouched';
        Observer.Observe('range_findlast', Format(R.FindLast()) + '|' + R.Info);
        R.Info := 'untouched';
        Observer.Observe('range_findset', Format(R.FindSet()) + '|' + R.Info);
        R.Reset();
        R.SetFilter(Dc, '%1', V);
        Observer.Observe('filter_eq', TmpUqSummary(R));
        Observer.Observe('filter_eq_text', R.GetFilter(Dc));
        R.SetFilter(Dc, '<%1', V);
        Observer.Observe('filter_lt', TmpUqSummary(R));
        R.SetFilter(Dc, '>%1', V);
        Observer.Observe('filter_gt', TmpUqSummary(R));
        R.SetFilter(Dc, '<=%1', V);
        Observer.Observe('filter_le', TmpUqSummary(R));
        R.SetFilter(Dc, '>=%1', V);
        Observer.Observe('filter_ge', TmpUqSummary(R));
        R.SetFilter(Dc, '<>%1', V);
        Observer.Observe('filter_ne', TmpUqSummary(R));
    end;

    [Test]
    procedure RefPk_S28_L20()
    begin
        RefObserve(Database::"DKC Pk", false, false, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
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
        Observer.Verify();
    end;

    [Test]
    procedure RefPk_S28_L21()
    begin
        RefObserve(Database::"DKC Pk", false, false, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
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
        Observer.Verify();
    end;

    [Test]
    procedure RefPk_S28_L28()
    begin
        RefObserve(Database::"DKC Pk", false, false, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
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
        Observer.Verify();
    end;

    [Test]
    procedure RefUq_S28_L20()
    begin
        RefObserve(Database::"DKC Uq", false, true, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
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
        Observer.Verify();
    end;

    [Test]
    procedure RefUq_S28_L21()
    begin
        RefObserve(Database::"DKC Uq", false, true, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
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
        Observer.Verify();
    end;

    [Test]
    procedure RefUq_S28_L28()
    begin
        RefObserve(Database::"DKC Uq", false, true, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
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
        Observer.Verify();
    end;

    [Test]
    procedure TmpRefPk_S28_L20()
    begin
        RefObserve(Database::"DKC Pk", true, false, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpRefPk_S28_L21()
    begin
        RefObserve(Database::"DKC Pk", true, false, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpRefPk_S28_L28()
    begin
        RefObserve(Database::"DKC Pk", true, false, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.99999999e-20');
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
        Observer.Verify();
    end;

    [Test]
    procedure TmpRefUq_S28_L20()
    begin
        RefObserve(Database::"DKC Uq", true, true, 20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpRefUq_S28_L21()
    begin
        RefObserve(Database::"DKC Uq", true, true, 21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpRefUq_S28_L28()
    begin
        RefObserve(Database::"DKC Uq", true, true, 28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('stored', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.99999999e-20');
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
        Observer.Verify();
    end;

    [Test]
    procedure TmpPk_S28_L20()
    begin
        TmpPkObserve(20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpPk_S28_L21()
    begin
        TmpPkObserve(21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpPk_S28_L28()
    begin
        TmpPkObserve(28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('get', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.99999999e-20');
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
        Observer.Verify();
    end;

    [Test]
    procedure TmpUq_S28_L20()
    begin
        TmpUqObserve(20);
        Observer.Expect('value', '0+1234567891e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpUq_S28_L21()
    begin
        TmpUqObserve(21);
        Observer.Expect('value', '0+1234567891.9e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('find_ge', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_le', 'Yes|lo|0+1234567890e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('range_text', '0.000000000012345679');
        Observer.Expect('range_isempty', 'Yes');
        Observer.Expect('range_findlast', 'No|untouched');
        Observer.Expect('range_findset', 'No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('filter_eq_text', '0.000000000012345679');
        Observer.Expect('filter_lt', '1|Yes|lo');
        Observer.Expect('filter_gt', '2|Yes|hit');
        Observer.Expect('filter_le', '1|Yes|lo');
        Observer.Expect('filter_ge', '2|Yes|hit');
        Observer.Expect('filter_ne', '3|Yes|lo');
        Observer.Verify();
    end;

    [Test]
    procedure TmpUq_S28_L28()
    begin
        TmpUqObserve(28);
        Observer.Expect('value', '0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.99999999e-20');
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
        Observer.Verify();
    end;
}
