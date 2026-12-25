// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/decimal/decimal-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 83400-83402
// local object: own tables with a Decimal primary key and a unique Decimal key.
// Probe: written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: every stored Decimal column, also one in no key, keeps 20 decimals (ModifyAll, RecordRef, FieldRef, Validate, TransferFields
// and record assignment included); a temporary table keeps all. The variable keeps the long value.
// Version differences: none measured (27 and 29 by the CI of the pull request).
// BC versions: 27+

table 83401 "BV2 Dec Pk"
{
    fields { field(1; Dc; Decimal) { } field(2; Info; Text[30]) { } field(3; Other; Decimal) { } }
    keys { key(PK; Dc) { Clustered = true; } }
}

table 83402 "BV2 Dec Uq"
{
    fields { field(1; Id; Integer) { } field(2; Dc; Decimal) { } field(3; Other; Decimal) { } }
    keys { key(PK; Id) { Clustered = true; } key(Uq; Dc) { Unique = true; } }
}

codeunit 83400 "BV2 Decimal Write Routes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Hit, Long: Decimal;

    [Test]
    procedure NonKey_Insert_Get()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Id := 1; U.Dc := 1; U.Other := Long; U.Insert();
        Observer.Observe('variable', Val(U.Other));
        Clear(U); U.Get(1);
        Observer.Observe('stored', Val(U.Other));
        U.SetRange(Other, Long); Observer.Observe('eq long', Format(U.Count()));
        U.SetRange(Other, Hit); Observer.Observe('eq hit', Format(U.Count()));
        Observer.Expect('variable', 'long');
        Observer.Expect('stored', 'hit');
        Observer.Expect('eq long', '1');
        Observer.Expect('eq hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure NonKey_Modify_Get()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := 1; U.Other := 0; U.Insert();
        U.Other := Long; U.Modify();
        Clear(U); U.Get(1);
        Observer.Observe('stored', Val(U.Other));
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure NonKey_ModifyAll_Get()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := 1; U.Other := 0; U.Insert();
        U.ModifyAll(Other, Long);
        Clear(U); U.Get(1);
        Observer.Observe('stored', Val(U.Other));
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure NonKeyOfPkTable_Insert_Get()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        R.Dc := 1; R.Other := Long; R.Insert();
        Clear(R); R.Get(1);
        Observer.Observe('stored', Val(R.Other));
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure NonKey_Temporary_Insert_Get()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        TU.Id := 1; TU.Dc := 1; TU.Other := Long; TU.Insert();
        Clear(TU); TU.Get(1);
        Observer.Observe('stored', Val(TU.Other));
        Observer.Expect('stored', 'long');
        Observer.Verify();
    end;

    [Test]
    procedure Uq_ModifyAll_Stores()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := 1; U.Other := 0; U.Insert();
        U.ModifyAll(Dc, Long);
        Clear(U); U.Get(1);
        Observer.Observe('stored', Val(U.Dc));
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure Uq_ModifyAll_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := Hit; U.Other := 0; U.Insert();
        U.Init(); U.Id := 2; U.Dc := 1; U.Other := 0; U.Insert();
        Commit();
        U.SetRange(Id, 2);
        asserterror U.ModifyAll(Dc, Long);
        Observer.ObserveError('err');
        U.Reset(); U.Get(2);
        Observer.Observe('stored', Val(U.Dc));
        Observer.Expect('err|text', 'There is already a record in table BV2 Dec Uq that has the same values in a unique index for the following fields: Dc=''1''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Uq_ModifyAll_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := 1; U.Other := 0; U.Insert();
        U.Init(); U.Id := 2; U.Dc := 2; U.Other := 0; U.Insert();
        Commit();
        asserterror U.ModifyAll(Dc, Long);
        Observer.ObserveError('err');
        U.Reset();
        Observer.Observe('count', Format(U.Count()));
        Observer.Expect('err|text', 'There is already a record in table BV2 Dec Uq that has the same values in a unique index for the following fields: Dc=''2''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Insert_Uq_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := Hit; U.Other := 0; U.Insert();
        RR.Open(Database::"BV2 Dec Uq");
        FR := RR.Field(1); FR.Value := 2;
        FR := RR.Field(2); FR.Value := Long;
        Observer.Observe('insert', Format(RR.Insert()));
        Observer.Observe('count', Format(U.Count()));
        Observer.Expect('insert', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Insert_Pk_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        R.Dc := Hit; R.Insert();
        RR.Open(Database::"BV2 Dec Pk");
        FR := RR.Field(1); FR.Value := Long;
        Observer.Observe('insert', Format(RR.Insert()));
        Observer.Observe('count', Format(R.Count()));
        Observer.Expect('insert', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Insert_Uq_Stores()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        RR.Open(Database::"BV2 Dec Uq");
        FR := RR.Field(1); FR.Value := 2;
        FR := RR.Field(2); FR.Value := Long;
        RR.Insert();
        FR := RR.Field(2);
        Observer.Observe('fieldref after', Val(FR.Value));
        U.Get(2);
        Observer.Observe('stored', Val(U.Dc));
        Observer.Expect('fieldref after', 'long');
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Insert_Pk_Stores()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        RR.Open(Database::"BV2 Dec Pk");
        FR := RR.Field(1); FR.Value := Long;
        RR.Insert();
        R.FindFirst();
        Observer.Observe('stored', Val(R.Dc));
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Modify_Uq_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := Hit; U.Other := 0; U.Insert();
        U.Init(); U.Id := 2; U.Dc := 1; U.Other := 0; U.Insert();
        RR.Open(Database::"BV2 Dec Uq");
        U.Get(2);
        RR.GetTable(U);
        FR := RR.Field(2); FR.Value := Long;
        Observer.Observe('modify', Format(RR.Modify()));
        U.Get(2);
        Observer.Observe('stored', Val(U.Dc));
        Observer.Expect('modify', 'No');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Rename_Pk_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        R.Dc := Hit; R.Insert();
        R.Dc := 1; R.Insert();
        Commit();
        R.Get(1);
        RR.GetTable(R);
        asserterror RR.Rename(Long);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The record in table BV2 Dec Pk already exists. Identification fields and values: Dc=''0.000000000012345679''');
        Observer.Expect('err|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Rename_Pk_Stores()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        R.Dc := 1; R.Insert();
        RR.GetTable(R);
        RR.Rename(Long);
        R.FindFirst();
        Observer.Observe('stored', Val(R.Dc));
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Validate_Uq_Stores()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        RR.Open(Database::"BV2 Dec Uq");
        FR := RR.Field(1); FR.Value := 2;
        FR := RR.Field(2); FR.Validate(Long);
        Observer.Observe('fieldref', Val(FR.Value));
        RR.Insert();
        U.Get(2);
        Observer.Observe('stored', Val(U.Dc));
        Observer.Expect('fieldref', 'long');
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Uq_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := Hit; U.Other := 0; U.Insert();
        U.Init(); U.Id := 2; U.Validate(Dc, Long);
        Observer.Observe('variable', Val(U.Dc));
        Observer.Observe('insert', Format(U.Insert()));
        Observer.Expect('variable', 'long');
        Observer.Expect('insert', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_Uq_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := Hit; U.Other := 0; U.Insert();
        TU.Id := 2; TU.Dc := Long; TU.Insert();
        U.Init(); U.TransferFields(TU);
        Observer.Observe('variable', Val(U.Dc));
        Observer.Observe('insert', Format(U.Insert()));
        Observer.Expect('variable', 'long');
        Observer.Expect('insert', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RecordAssign_Uq_Stores()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
    begin
        Init();
        TU.Id := 2; TU.Dc := Long; TU.Insert();
        U := TU;
        Observer.Observe('variable', Val(U.Dc));
        U.Insert();
        Clear(U); U.Get(2);
        Observer.Observe('stored', Val(U.Dc));
        Observer.Expect('variable', 'long');
        Observer.Expect('stored', 'hit');
        Observer.Verify();
    end;

    [Test]
    procedure RecRefSetTable_Uq_Collides()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
        TR: Record "BV2 Dec Pk" temporary;
        TU: Record "BV2 Dec Uq" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Init();
        U.Init(); U.Id := 1; U.Dc := Hit; U.Other := 0; U.Insert();
        TU.Id := 2; TU.Dc := Long; TU.Insert();
        RR.GetTable(TU);
        RR.SetTable(U);
        Observer.Observe('variable', Val(U.Dc));
        Observer.Observe('insert', Format(U.Insert()));
        Observer.Expect('variable', 'long');
        Observer.Expect('insert', 'No');
        Observer.Verify();
    end;

    local procedure Init()
    var
        R: Record "BV2 Dec Pk";
        U: Record "BV2 Dec Uq";
    begin
        R.DeleteAll();
        U.DeleteAll();
        Hit := 0.00000000001234567891;
        Long := 0.0000000000123456789199999999;
    end;

    local procedure Val(D: Variant): Text
    var
        X: Decimal;
    begin
        X := D;
        if X = Long then
            exit('long');
        if X = Hit then
            exit('hit');
        exit(Format(X, 0, 9));
    end;
}
