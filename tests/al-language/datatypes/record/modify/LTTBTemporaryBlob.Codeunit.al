// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setautocalcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67159 "LT TB Row"
// Probe: temporary records with a Blob field. (1) SetAutoCalcFields(Blob) on a temporary record, then Find, FindFirst, Get and FindSet: is the Blob loaded or empty,
// its Length and HasValue; (2) the Blob Length after a temporary Insert, after a Modify, and after Get without and with CalcFields; (3) the same on a real table
// row for comparison. Object ids 67159 - 67160.

table 67159 "LT TB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
        field(3; Note; Text[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 67160 "LT TB Temporary Blob"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Put(var Row: Record "LT TB Row"; Value: Text)
    var
        OutS: OutStream;
    begin
        Row.Data.CreateOutStream(OutS);
        OutS.WriteText(Value);
    end;

    local procedure Shown(var Row: Record "LT TB Row"): Text
    begin
        exit('len=' + Format(Row.Data.Length()) + '|has=' + Format(Row.Data.HasValue()));
    end;

    local procedure ShownAfterCalc(var Row: Record "LT TB Row"): Text
    begin
        Row.CalcFields(Data);
        exit('len=' + Format(Row.Data.Length()) + '|has=' + Format(Row.Data.HasValue()));
    end;

    [Test]
    procedure Temporary_ModifyThenGet()
    var
        Row: Record "LT TB Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Row.Init();
        Row.Id := 1;
        Put(Row, 'first');
        Row.Insert();
        Row.Get(1);
        Observer.Observe('get_without_calc', Shown(Row));
        Observer.Observe('get_with_calc', ShownAfterCalc(Row));
        Put(Row, 'second value');
        Row.Modify();
        Observer.Observe('after_modify', Shown(Row));
        Row.Get(1);
        Observer.Observe('modify_then_get', Shown(Row));
        Observer.Observe('modify_then_get_calc', ShownAfterCalc(Row));
        Row.Note := 'n';
        Row.Modify();
        Row.Get(1);
        Observer.Observe('plain_modify_then_get', Shown(Row));
        Observer.Observe('plain_modify_then_get_calc', ShownAfterCalc(Row));
        Observer.Expect('get_without_calc', 'len=5|has=Yes');
        Observer.Expect('get_with_calc', 'len=5|has=Yes');
        Observer.Expect('after_modify', 'len=12|has=Yes');
        Observer.Expect('modify_then_get', 'len=12|has=Yes');
        Observer.Expect('modify_then_get_calc', 'len=12|has=Yes');
        Observer.Expect('plain_modify_then_get', 'len=12|has=Yes');
        Observer.Expect('plain_modify_then_get_calc', 'len=12|has=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RealTable_ModifyThenGet()
    var
        Row: Record "LT TB Row";
        Fresh: Record "LT TB Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Put(Row, 'first');
        Row.Insert();
        Row.Get(1);
        Observer.Observe('get_without_calc', Shown(Row));
        Observer.Observe('get_with_calc', ShownAfterCalc(Row));
        Put(Row, 'second value');
        Row.Modify();
        Row.Get(1);
        Observer.Observe('modify_then_get', Shown(Row));
        Observer.Observe('modify_then_get_calc', ShownAfterCalc(Row));
        Fresh.SetAutoCalcFields(Data);
        Observer.Observe('autocalc_find', Format(Fresh.FindFirst()) + '|' + Shown(Fresh));
        Observer.Expect('get_without_calc', 'len=11|has=Yes');
        Observer.Expect('get_with_calc', 'len=5|has=Yes');
        Observer.Expect('modify_then_get', 'len=18|has=Yes');
        Observer.Expect('modify_then_get_calc', 'len=12|has=Yes');
        Observer.Expect('autocalc_find', 'Yes|len=12|has=Yes');
        Observer.Verify();
    end;
}
