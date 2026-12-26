// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: tables DKC Pk (Decimal primary key) and DKC Uq (Decimal unique secondary key, Integer primary key) of DecimalKeyCutTables.al, Probe Observer (69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app); every literal asserted below is what those tiers produced.
// Facts: a Decimal key on a TEMPORARY table, with the stored value S of 20, 21 or 28 decimals and the lookup or new value L of 20, 21, 28 decimals or the 28-decimal value with another tail (L28Alt:
//   same first 20 decimals as L28). Values are shown as head+tail as in DecimalKeyCutRefTmp.al. Per cell: the rows after seeding, Get (Pk, on a record with all fields cleared first), Find("="), SetRange and
//   SetFilter("=") with Count and FindFirst, and the Boolean forms of Insert, Modify and Delete (Rename through a TryFunction, Pk only) with the rows left afterwards. The cells of RefTmp (S28, all L) are measured again here with the same steps.
// Results (every cell, all three versions): a Decimal key on a temporary table is compared by its full value. A cell matches (Get, Find("="), SetRange and SetFilter("=") Count 1, Modify and Delete find the
//   row, Insert and Rename onto it raise or return No) only when the lookup has exactly the stored value; with any other lookup, including L28Alt (the same 20 decimals as L28, another tail) and a
//   shorter lookup of a longer stored value, nothing matches (Count 0, Modify and Delete No) and Insert and Rename to the lookup value succeed, so a temporary table keeps a second row that differs only after the
//   20th decimal. Rename of a row onto the identical stored value fails with the already-exists error (seen through a TryFunction). Pk and RecordRef cells agree; for Uq the unique index
//   follows the same rule (Insert, or Modify of another row to the lookup value, returns No only for the identical value and Yes for every other value, so a second row that differs only after the 20th decimal is allowed). Clear(R) on a temporary record keeps the rows and sets the fields to their defaults.
// Version differences: none.
// BC versions: 27, 28, 29
// local object: the probe uses the tables of DecimalKeyCutTables.al.

codeunit 76124 "DKC Tmp Stored Tests"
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
            29:
                V := 0.0000000000123456789188888888;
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

    // ---- Record DKC Pk (temporary) ----

    local procedure PkSeed(var R: Record "DKC Pk" temporary; Stored: Integer)
    begin
        R.Reset();
        R.DeleteAll();
        R.Init();
        R.Dc := Val(20) - 0.00000000000000000001;
        R.Info := 'lo';
        R.Insert();
        R.Init();
        R.Dc := Val(Stored);
        R.Info := 'hit';
        R.Insert();
        R.Init();
        R.Dc := Val(20) + 0.00000000000000000001;
        R.Info := 'hi';
        R.Insert();
    end;

    local procedure PkRows(var R: Record "DKC Pk" temporary): Text
    var
        Result: Text;
    begin
        R.Reset();
        if R.FindSet() then
            repeat
                Result += R.Info + '=' + Scaled(R.Dc) + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure PkSummary(var R: Record "DKC Pk" temporary): Text
    var
        Result: Text;
    begin
        Result := Format(R.Count()) + '|';
        R.Info := 'untouched';
        Result += Format(R.FindFirst()) + '|' + R.Info;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryRename(var R: Record "DKC Pk" temporary; NewValue: Decimal)
    begin
        R.Rename(NewValue);
    end;

    local procedure PkCell(Stored: Integer; Lookup: Integer)
    var
        R: Record "DKC Pk" temporary;
        V: Decimal;
        Ok: Boolean;
    begin
        V := Val(Lookup);
        PkSeed(R, Stored);
        Observer.Observe('rows', PkRows(R));
        R.Init();
        R.Dc := 0;
        R.Info := 'untouched';
        Ok := R.Get(V);
        Observer.Observe('get', Format(Ok) + '|' + R.Info + '|' + Scaled(R.Dc));
        R.Init();
        R.Dc := V;
        R.Info := 'untouched';
        Ok := R.Find('=');
        Observer.Observe('find_eq', Format(Ok) + '|' + R.Info + '|' + Scaled(R.Dc));
        R.Reset();
        R.SetRange(Dc, V);
        Observer.Observe('range', PkSummary(R));
        R.Reset();
        R.SetFilter(Dc, '%1', V);
        Observer.Observe('filter_eq', PkSummary(R));
        PkSeed(R, Stored);
        R.Init();
        R.Dc := V;
        R.Info := 'new';
        Ok := R.Insert();
        Observer.Observe('insert', Format(Ok) + '|' + PkRows(R));
        PkSeed(R, Stored);
        R.Init();
        R.Dc := V;
        R.Info := 'mod';
        Ok := R.Modify();
        Observer.Observe('modify', Format(Ok) + '|' + PkRows(R));
        PkSeed(R, Stored);
        R.Get(Val(20) - 0.00000000000000000001);
        Ok := TryRename(R, V);
        if Ok then
            Observer.Observe('rename', Format(Ok) + '|' + PkRows(R))
        else
            Observer.Observe('rename', Format(Ok) + '|' + GetLastErrorText() + '|' + PkRows(R));
        PkSeed(R, Stored);
        R.Init();
        R.Dc := V;
        Ok := R.Delete();
        Observer.Observe('delete', Format(Ok) + '|' + PkRows(R));
    end;

    // ---- Record DKC Uq (temporary) ----

    local procedure UqSeed(var R: Record "DKC Uq" temporary; Stored: Integer)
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
        R.Dc := Val(Stored);
        R.Info := 'hit';
        R.Insert();
        R.Init();
        R.Id := 3;
        R.Dc := Val(20) + 0.00000000000000000001;
        R.Info := 'hi';
        R.Insert();
    end;

    local procedure UqRows(var R: Record "DKC Uq" temporary): Text
    var
        Result: Text;
    begin
        R.Reset();
        if R.FindSet() then
            repeat
                Result += R.Info + '=' + Scaled(R.Dc) + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure UqSummary(var R: Record "DKC Uq" temporary): Text
    var
        Result: Text;
    begin
        Result := Format(R.Count()) + '|';
        R.Info := 'untouched';
        Result += Format(R.FindFirst()) + '|' + R.Info;
        exit(Result);
    end;

    local procedure UqCell(Stored: Integer; Lookup: Integer)
    var
        R: Record "DKC Uq" temporary;
        V: Decimal;
        Ok: Boolean;
    begin
        V := Val(Lookup);
        UqSeed(R, Stored);
        Observer.Observe('rows', UqRows(R));
        R.Reset();
        R.SetRange(Dc, V);
        Observer.Observe('range', UqSummary(R));
        R.Reset();
        R.SetFilter(Dc, '%1', V);
        Observer.Observe('filter_eq', UqSummary(R));
        UqSeed(R, Stored);
        R.Init();
        R.Id := 4;
        R.Dc := V;
        R.Info := 'new';
        Ok := R.Insert();
        Observer.Observe('insert', Format(Ok) + '|' + UqRows(R));
        UqSeed(R, Stored);
        R.Get(1);
        R.Dc := V;
        R.Info := 'mod';
        Ok := R.Modify();
        Observer.Observe('modify', Format(Ok) + '|' + UqRows(R));
        UqSeed(R, Stored);
        R.Get(3);
        R.Dc := V;
        R.Info := 'mod3';
        Ok := R.Modify();
        Observer.Observe('modify_hi', Format(Ok) + '|' + UqRows(R));
    end;

    // ---- RecordRef on DKC Pk (temporary) ----

    local procedure RefSeedRow(var RR: RecordRef; Dc: Decimal; Info: Text)
    var
        F: FieldRef;
    begin
        RR.Init();
        F := RR.Field(1);
        F.Value := Dc;
        F := RR.Field(2);
        F.Value := Info;
        RR.Insert();
    end;

    local procedure RefSeed(var RR: RecordRef; Stored: Integer)
    begin
        RR.Reset();
        RR.DeleteAll();
        RefSeedRow(RR, Val(20) - 0.00000000000000000001, 'lo');
        RefSeedRow(RR, Val(Stored), 'hit');
        RefSeedRow(RR, Val(20) + 0.00000000000000000001, 'hi');
    end;

    local procedure RefRows(var RR: RecordRef): Text
    var
        Dc: FieldRef;
        Info: FieldRef;
        D: Decimal;
        Result: Text;
    begin
        RR.Reset();
        Dc := RR.Field(1);
        Info := RR.Field(2);
        if RR.FindSet() then
            repeat
                D := Dc.Value;
                Result += Format(Info.Value) + '=' + Scaled(D) + ',';
            until RR.Next() = 0;
        exit(Result);
    end;

    local procedure RefSummary(var RR: RecordRef): Text
    var
        Info: FieldRef;
        Result: Text;
    begin
        Info := RR.Field(2);
        Result := Format(RR.Count()) + '|';
        Info.Value := 'untouched';
        Result += Format(RR.FindFirst()) + '|' + Format(Info.Value);
        exit(Result);
    end;

    local procedure RefCell(Stored: Integer; Lookup: Integer)
    var
        RR: RecordRef;
        Dc: FieldRef;
        Info: FieldRef;
        V: Decimal;
        D: Decimal;
        Ok: Boolean;
    begin
        V := Val(Lookup);
        RR.Open(Database::"DKC Pk", true);
        Dc := RR.Field(1);
        Info := RR.Field(2);
        RefSeed(RR, Stored);
        Observer.Observe('rows', RefRows(RR));
        RR.Init();
        Dc.Value := V;
        Info.Value := 'untouched';
        Ok := RR.Find('=');
        D := Dc.Value;
        Observer.Observe('find_eq', Format(Ok) + '|' + Format(Info.Value) + '|' + Scaled(D));
        RR.Reset();
        Dc.SetRange(V);
        Observer.Observe('range', RefSummary(RR));
        RR.Reset();
        Dc.SetFilter('%1', V);
        Observer.Observe('filter_eq', RefSummary(RR));
        RR.Reset();
        RefSeed(RR, Stored);
        RR.Init();
        Dc.Value := V;
        Info.Value := 'new';
        Ok := RR.Insert();
        Observer.Observe('insert', Format(Ok) + '|' + RefRows(RR));
        RefSeed(RR, Stored);
        RR.Init();
        Dc.Value := V;
        Info.Value := 'mod';
        Ok := RR.Modify();
        Observer.Observe('modify', Format(Ok) + '|' + RefRows(RR));
        RefSeed(RR, Stored);
        RR.Init();
        Dc.Value := V;
        Ok := RR.Delete();
        Observer.Observe('delete', Format(Ok) + '|' + RefRows(RR));
    end;

    // ---- Clear on a temporary record ----

    [Test]
    procedure TmpPk_Clear_KeepsRows()
    var
        R: Record "DKC Pk" temporary;
    begin
        PkSeed(R, 28);
        Observer.Observe('count before', Format(R.Count()));
        Clear(R);
        Observer.Observe('count after Clear', Format(R.Count()));
        Observer.Observe('Dc after Clear', Scaled(R.Dc));
        Observer.Expect('count before', '3');
        Observer.Expect('count after Clear', '3');
        Observer.Expect('Dc after Clear', '0+0e-20');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S20_L20()
    begin
        PkCell(20, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'Yes|lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'No|The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'Yes|lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S20_L21()
    begin
        PkCell(20, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,new=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|hit=0+1234567891e-20,lo=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S20_L28()
    begin
        PkCell(20, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.99999999e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,new=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|hit=0+1234567891e-20,lo=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S20_L28Alt()
    begin
        PkCell(20, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.88888888e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,new=0+1234567891.88888888e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|hit=0+1234567891e-20,lo=0+1234567891.88888888e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S21_L20()
    begin
        PkCell(21, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|lo=0+1234567891e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S21_L21()
    begin
        PkCell(21, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891.9e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.9e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'Yes|lo=0+1234567890e-20,mod=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'No|The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'Yes|lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S21_L28()
    begin
        PkCell(21, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.99999999e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,new=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|hit=0+1234567891.9e-20,lo=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S21_L28Alt()
    begin
        PkCell(21, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.88888888e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891.88888888e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|lo=0+1234567891.88888888e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S28_L20()
    begin
        PkCell(28, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|lo=0+1234567891e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S28_L21()
    begin
        PkCell(28, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891.9e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|lo=0+1234567891.9e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S28_L28()
    begin
        PkCell(28, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'Yes|lo=0+1234567890e-20,mod=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'No|The record in table DKC Pk already exists. Identification fields and values: Dc=''0.000000000012345679''|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'Yes|lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredPk_S28_L28Alt()
    begin
        PkCell(28, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('get', 'No|untouched|0+0e-20');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.88888888e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891.88888888e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('rename', 'Yes|lo=0+1234567891.88888888e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S20_L20()
    begin
        UqCell(20, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S20_L21()
    begin
        UqCell(20, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,new=0+1234567891.9e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891.9e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,mod3=0+1234567891.9e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S20_L28()
    begin
        UqCell(20, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,new=0+1234567891.99999999e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891.99999999e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,mod3=0+1234567891.99999999e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S20_L28Alt()
    begin
        UqCell(20, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,new=0+1234567891.88888888e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891.88888888e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,mod3=0+1234567891.88888888e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S21_L20()
    begin
        UqCell(21, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,new=0+1234567891e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,mod3=0+1234567891e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S21_L21()
    begin
        UqCell(21, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S21_L28()
    begin
        UqCell(21, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,new=0+1234567891.99999999e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891.99999999e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,mod3=0+1234567891.99999999e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S21_L28Alt()
    begin
        UqCell(21, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,new=0+1234567891.88888888e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891.88888888e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,mod3=0+1234567891.88888888e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S28_L20()
    begin
        UqCell(28, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,new=0+1234567891e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,mod3=0+1234567891e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S28_L21()
    begin
        UqCell(28, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,new=0+1234567891.9e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891.9e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,mod3=0+1234567891.9e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S28_L28()
    begin
        UqCell(28, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredUq_S28_L28Alt()
    begin
        UqCell(28, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,new=0+1234567891.88888888e-20,');
        Observer.Expect('modify', 'Yes|mod=0+1234567891.88888888e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify_hi', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,mod3=0+1234567891.88888888e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S20_L20()
    begin
        RefCell(20, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'Yes|lo=0+1234567890e-20,mod=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'Yes|lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S20_L21()
    begin
        RefCell(20, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,new=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S20_L28()
    begin
        RefCell(20, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.99999999e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,new=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S20_L28Alt()
    begin
        RefCell(20, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.88888888e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891e-20,new=0+1234567891.88888888e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S21_L20()
    begin
        RefCell(21, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S21_L21()
    begin
        RefCell(21, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.9e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'Yes|lo=0+1234567890e-20,mod=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'Yes|lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S21_L28()
    begin
        RefCell(21, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.99999999e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,hit=0+1234567891.9e-20,new=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S21_L28Alt()
    begin
        RefCell(21, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.88888888e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891.88888888e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.9e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S28_L20()
    begin
        RefCell(28, 20);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S28_L21()
    begin
        RefCell(28, 21);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.9e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891.9e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S28_L28()
    begin
        RefCell(28, 28);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'Yes|hit|0+1234567891.99999999e-20');
        Observer.Expect('range', '1|Yes|hit');
        Observer.Expect('filter_eq', '1|Yes|hit');
        Observer.Expect('insert', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'Yes|lo=0+1234567890e-20,mod=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'Yes|lo=0+1234567890e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;

    [Test]
    procedure TmpStoredRef_S28_L28Alt()
    begin
        RefCell(28, 29);
        Observer.Expect('rows', 'lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('find_eq', 'No|untouched|0+1234567891.88888888e-20');
        Observer.Expect('range', '0|No|untouched');
        Observer.Expect('filter_eq', '0|No|untouched');
        Observer.Expect('insert', 'Yes|lo=0+1234567890e-20,new=0+1234567891.88888888e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('modify', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Expect('delete', 'No|lo=0+1234567890e-20,hit=0+1234567891.99999999e-20,hi=0+1234567892e-20,');
        Observer.Verify();
    end;
}
