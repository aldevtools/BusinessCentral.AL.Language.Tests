// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file; Variant_Normal in its current order: a local BC 28.5 leg of the corpus app, CI for 27.5 and 29.0); every literal asserted below is what BC produced.
//        Runner issue 10180: implicit conversion of a Record to a RecordRef (RecordRef := Record, and a Record passed to a by-value
//        RecordRef parameter) for a normal table, a record declared temporary and a TableType = Temporary table, next to RecordRef.GetTable.
// Facts: all three shapes give the same result for each kind. The RecordRef is temporary for both temporary kinds, has the table's number,
//        the record's filters, current row, key, sort order and marks (MarkedOnly). It shares the record's temporary table: a row inserted,
//        modified or deleted through the RecordRef is seen by the record and the reverse, as for a database table. The record's buffer and
//        filters are copied, not shared: a field set through the RecordRef does not change the record's variable, and a filter set on the
//        record later does not change the RecordRef. A Variant that holds a Record does not convert to a RecordRef (TypeConversion error);
//        a Variant that holds the converted RecordRef does, and still shares the temporary table. In Variant_Normal the failing conversion
//        comes before the seed: an asserterror after the seed rolls the test's uncommitted rows back, and the table then holds what the
//        earlier tests of the codeunit left (the standalone app read 0 rows there, the corpus app 2 rows in the corpus PR CI).
// BC versions: 27, 28, 29

table 77750 "LT RRT Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }
}

table 77751 "LT RRT Buffer"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }
}

codeunit 77752 "LT RRT Implicit"
{
    Subtype = Test;

    local procedure SeedNormal(var Rec: Record "LT RRT Row")
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Id := 1;
        Rec.Name := 'one';
        Rec.Insert();
        Rec.Id := 2;
        Rec.Name := 'two';
        Rec.Insert();
        Rec.Id := 3;
        Rec.Name := 'three';
        Rec.Insert();
        Rec.SetRange(Id, 2, 3);
        Rec.FindFirst();
    end;

    local procedure ParamStepsNormal(var O: Codeunit "Probe Observer"; RR: RecordRef; var Rec: Record "LT RRT Row")
    begin
        StepsNormal(O, RR, Rec);
    end;

    local procedure StepsNormal(var O: Codeunit "Probe Observer"; var RR: RecordRef; var Rec: Record "LT RRT Row")
    var
        Ids: Text;
    begin
        O.Observe('istemporary', Format(RR.IsTemporary()));
        O.Observe('number', Format(RR.Number()));
        O.Observe('count', Format(RR.Count()));
        O.Observe('filters', RR.GetFilters());
        O.Observe('current id', Format(RR.Field(1).Value));
        O.Observe('current name', Format(RR.Field(2).Value));
        if RR.FindSet() then
            repeat
                Ids += Format(RR.Field(1).Value) + ',';
            until RR.Next() = 0;
        O.Observe('findset ids', Ids);
        Rec.SetRange(Id, 3);
        O.Observe('ref filters after record setrange', RR.GetFilters());
        Rec.SetRange(Id, 2, 3);
        RR.FindFirst();
        RR.Field(2).Value := 'changed';
        O.Observe('record name after ref field set', Rec.Name);
        RR.Modify();
        O.Observe('record name after ref modify', Rec.Name);
        Rec.Get(2);
        O.Observe('record get after ref modify', Rec.Name);
        RR.Init();
        RR.Field(1).Value := 10;
        RR.Field(2).Value := 'ten';
        RR.Insert();
        Rec.Reset();
        O.Observe('record count after ref insert', Format(Rec.Count()));
        Rec.Init();
        Rec.Id := 20;
        Rec.Insert();
        RR.Reset();
        O.Observe('ref count after record insert', Format(RR.Count()));
        RR.Field(1).SetRange(1);
        RR.FindFirst();
        RR.Delete();
        O.Observe('record count after ref delete', Format(Rec.Count()));
        RR.Reset();
        RR.DeleteAll();
        O.Observe('record count after ref deleteall', Format(Rec.Count()));
        O.Observe('ref count after ref deleteall', Format(RR.Count()));
        O.Observe('ref istemporary at end', Format(RR.IsTemporary()));
    end;

    local procedure SeedTempVar(var Rec: Record "LT RRT Row" temporary)
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Id := 1;
        Rec.Name := 'one';
        Rec.Insert();
        Rec.Id := 2;
        Rec.Name := 'two';
        Rec.Insert();
        Rec.Id := 3;
        Rec.Name := 'three';
        Rec.Insert();
        Rec.SetRange(Id, 2, 3);
        Rec.FindFirst();
    end;

    local procedure ParamStepsTempVar(var O: Codeunit "Probe Observer"; RR: RecordRef; var Rec: Record "LT RRT Row" temporary)
    begin
        StepsTempVar(O, RR, Rec);
    end;

    local procedure StepsTempVar(var O: Codeunit "Probe Observer"; var RR: RecordRef; var Rec: Record "LT RRT Row" temporary)
    var
        Ids: Text;
    begin
        O.Observe('istemporary', Format(RR.IsTemporary()));
        O.Observe('number', Format(RR.Number()));
        O.Observe('count', Format(RR.Count()));
        O.Observe('filters', RR.GetFilters());
        O.Observe('current id', Format(RR.Field(1).Value));
        O.Observe('current name', Format(RR.Field(2).Value));
        if RR.FindSet() then
            repeat
                Ids += Format(RR.Field(1).Value) + ',';
            until RR.Next() = 0;
        O.Observe('findset ids', Ids);
        Rec.SetRange(Id, 3);
        O.Observe('ref filters after record setrange', RR.GetFilters());
        Rec.SetRange(Id, 2, 3);
        RR.FindFirst();
        RR.Field(2).Value := 'changed';
        O.Observe('record name after ref field set', Rec.Name);
        RR.Modify();
        O.Observe('record name after ref modify', Rec.Name);
        Rec.Get(2);
        O.Observe('record get after ref modify', Rec.Name);
        RR.Init();
        RR.Field(1).Value := 10;
        RR.Field(2).Value := 'ten';
        RR.Insert();
        Rec.Reset();
        O.Observe('record count after ref insert', Format(Rec.Count()));
        Rec.Init();
        Rec.Id := 20;
        Rec.Insert();
        RR.Reset();
        O.Observe('ref count after record insert', Format(RR.Count()));
        RR.Field(1).SetRange(1);
        RR.FindFirst();
        RR.Delete();
        O.Observe('record count after ref delete', Format(Rec.Count()));
        RR.Reset();
        RR.DeleteAll();
        O.Observe('record count after ref deleteall', Format(Rec.Count()));
        O.Observe('ref count after ref deleteall', Format(RR.Count()));
        O.Observe('ref istemporary at end', Format(RR.IsTemporary()));
    end;

    local procedure SeedTempTable(var Rec: Record "LT RRT Buffer")
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Id := 1;
        Rec.Name := 'one';
        Rec.Insert();
        Rec.Id := 2;
        Rec.Name := 'two';
        Rec.Insert();
        Rec.Id := 3;
        Rec.Name := 'three';
        Rec.Insert();
        Rec.SetRange(Id, 2, 3);
        Rec.FindFirst();
    end;

    local procedure ParamStepsTempTable(var O: Codeunit "Probe Observer"; RR: RecordRef; var Rec: Record "LT RRT Buffer")
    begin
        StepsTempTable(O, RR, Rec);
    end;

    local procedure StepsTempTable(var O: Codeunit "Probe Observer"; var RR: RecordRef; var Rec: Record "LT RRT Buffer")
    var
        Ids: Text;
    begin
        O.Observe('istemporary', Format(RR.IsTemporary()));
        O.Observe('number', Format(RR.Number()));
        O.Observe('count', Format(RR.Count()));
        O.Observe('filters', RR.GetFilters());
        O.Observe('current id', Format(RR.Field(1).Value));
        O.Observe('current name', Format(RR.Field(2).Value));
        if RR.FindSet() then
            repeat
                Ids += Format(RR.Field(1).Value) + ',';
            until RR.Next() = 0;
        O.Observe('findset ids', Ids);
        Rec.SetRange(Id, 3);
        O.Observe('ref filters after record setrange', RR.GetFilters());
        Rec.SetRange(Id, 2, 3);
        RR.FindFirst();
        RR.Field(2).Value := 'changed';
        O.Observe('record name after ref field set', Rec.Name);
        RR.Modify();
        O.Observe('record name after ref modify', Rec.Name);
        Rec.Get(2);
        O.Observe('record get after ref modify', Rec.Name);
        RR.Init();
        RR.Field(1).Value := 10;
        RR.Field(2).Value := 'ten';
        RR.Insert();
        Rec.Reset();
        O.Observe('record count after ref insert', Format(Rec.Count()));
        Rec.Init();
        Rec.Id := 20;
        Rec.Insert();
        RR.Reset();
        O.Observe('ref count after record insert', Format(RR.Count()));
        RR.Field(1).SetRange(1);
        RR.FindFirst();
        RR.Delete();
        O.Observe('record count after ref delete', Format(Rec.Count()));
        RR.Reset();
        RR.DeleteAll();
        O.Observe('record count after ref deleteall', Format(Rec.Count()));
        O.Observe('ref count after ref deleteall', Format(RR.Count()));
        O.Observe('ref istemporary at end', Format(RR.IsTemporary()));
    end;

    [Test]
    procedure Assign_Normal_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        SeedNormal(Rec);
        RR := Rec;
        StepsNormal(O, RR, Rec);
        O.Expect('istemporary', 'No');
        O.Expect('number', '77750');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'No');
        O.Verify();
    end;

    [Test]
    procedure Param_Normal_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        SeedNormal(Rec);
        ParamStepsNormal(O, Rec, Rec);
        O.Expect('istemporary', 'No');
        O.Expect('number', '77750');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'No');
        O.Verify();
    end;

    [Test]
    procedure GetTable_Normal_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        SeedNormal(Rec);
        RR.GetTable(Rec);
        StepsNormal(O, RR, Rec);
        O.Expect('istemporary', 'No');
        O.Expect('number', '77750');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'No');
        O.Verify();
    end;

    [Test]
    procedure Assign_TempVar_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        SeedTempVar(Rec);
        RR := Rec;
        StepsTempVar(O, RR, Rec);
        O.Expect('istemporary', 'Yes');
        O.Expect('number', '77750');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure Param_TempVar_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        SeedTempVar(Rec);
        ParamStepsTempVar(O, Rec, Rec);
        O.Expect('istemporary', 'Yes');
        O.Expect('number', '77750');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure GetTable_TempVar_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        SeedTempVar(Rec);
        RR.GetTable(Rec);
        StepsTempVar(O, RR, Rec);
        O.Expect('istemporary', 'Yes');
        O.Expect('number', '77750');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure Assign_TempTable_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        SeedTempTable(Rec);
        RR := Rec;
        StepsTempTable(O, RR, Rec);
        O.Expect('istemporary', 'Yes');
        O.Expect('number', '77751');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure Param_TempTable_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        SeedTempTable(Rec);
        ParamStepsTempTable(O, Rec, Rec);
        O.Expect('istemporary', 'Yes');
        O.Expect('number', '77751');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure GetTable_TempTable_Steps()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        SeedTempTable(Rec);
        RR.GetTable(Rec);
        StepsTempTable(O, RR, Rec);
        O.Expect('istemporary', 'Yes');
        O.Expect('number', '77751');
        O.Expect('count', '2');
        O.Expect('filters', 'Id: 2..3');
        O.Expect('current id', '2');
        O.Expect('current name', 'two');
        O.Expect('findset ids', '2,3,');
        O.Expect('ref filters after record setrange', 'Id: 2..3');
        O.Expect('record name after ref field set', 'two');
        O.Expect('record name after ref modify', 'two');
        O.Expect('record get after ref modify', 'changed');
        O.Expect('record count after ref insert', '4');
        O.Expect('ref count after record insert', '5');
        O.Expect('record count after ref delete', '4');
        O.Expect('record count after ref deleteall', '0');
        O.Expect('ref count after ref deleteall', '0');
        O.Expect('ref istemporary at end', 'Yes');
        O.Verify();
    end;

    local procedure EmptyParamNormal(var O: Codeunit "Probe Observer"; RR: RecordRef; var Rec: Record "LT RRT Row")
    begin
        O.Observe('param istemporary', Format(RR.IsTemporary()));
        O.Observe('param isempty', Format(RR.IsEmpty()));
        RR.Init();
        RR.Field(1).Value := 5;
        RR.Insert();
        O.Observe('record count after param insert', Format(Rec.Count()));
    end;

    [Test]
    procedure Empty_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        RR := Rec;
        O.Observe('assign istemporary', Format(RR.IsTemporary()));
        O.Observe('assign count', Format(RR.Count()));
        O.Observe('assign isempty', Format(RR.IsEmpty()));
        O.Observe('assign findfirst', Format(RR.FindFirst()));
        RR.Init();
        RR.Field(1).Value := 4;
        RR.Insert();
        O.Observe('record count after assign insert', Format(Rec.Count()));
        EmptyParamNormal(O, Rec, Rec);
        O.Observe('record count after both', Format(Rec.Count()));
        O.Expect('assign istemporary', 'No');
        O.Expect('assign count', '0');
        O.Expect('assign isempty', 'Yes');
        O.Expect('assign findfirst', 'No');
        O.Expect('record count after assign insert', '1');
        O.Expect('param istemporary', 'No');
        O.Expect('param isempty', 'No');
        O.Expect('record count after param insert', '2');
        O.Expect('record count after both', '2');
        O.Verify();
    end;

    [Test]
    procedure KeyMarks_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        SeedNormal(Rec);
        Rec.Reset();
        Rec.SetCurrentKey(Name);
        Rec.Ascending(false);
        Rec.FindFirst();
        RR := Rec;
        O.Observe('key index', Format(RR.CurrentKeyIndex()));
        O.Observe('ascending', Format(RR.Ascending()));
        O.Observe('current id', Format(RR.Field(1).Value));
        RR.FindFirst();
        O.Observe('findfirst id', Format(RR.Field(1).Value));
        Rec.Get(1);
        Rec.Mark(true);
        Rec.Get(3);
        Rec.Mark(true);
        Rec.MarkedOnly(true);
        O.Observe('record marked count', Format(Rec.Count()));
        RR := Rec;
        O.Observe('ref markedonly', Format(RR.MarkedOnly()));
        O.Observe('ref count', Format(RR.Count()));
        O.Expect('key index', '2');
        O.Expect('ascending', 'No');
        O.Expect('current id', '2');
        O.Expect('findfirst id', '2');
        O.Expect('record marked count', '2');
        O.Expect('ref markedonly', 'Yes');
        O.Expect('ref count', '2');
        O.Verify();
    end;

    local procedure EmptyParamTempVar(var O: Codeunit "Probe Observer"; RR: RecordRef; var Rec: Record "LT RRT Row" temporary)
    begin
        O.Observe('param istemporary', Format(RR.IsTemporary()));
        O.Observe('param isempty', Format(RR.IsEmpty()));
        RR.Init();
        RR.Field(1).Value := 5;
        RR.Insert();
        O.Observe('record count after param insert', Format(Rec.Count()));
    end;

    [Test]
    procedure Empty_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        RR := Rec;
        O.Observe('assign istemporary', Format(RR.IsTemporary()));
        O.Observe('assign count', Format(RR.Count()));
        O.Observe('assign isempty', Format(RR.IsEmpty()));
        O.Observe('assign findfirst', Format(RR.FindFirst()));
        RR.Init();
        RR.Field(1).Value := 4;
        RR.Insert();
        O.Observe('record count after assign insert', Format(Rec.Count()));
        EmptyParamTempVar(O, Rec, Rec);
        O.Observe('record count after both', Format(Rec.Count()));
        O.Expect('assign istemporary', 'Yes');
        O.Expect('assign count', '0');
        O.Expect('assign isempty', 'Yes');
        O.Expect('assign findfirst', 'No');
        O.Expect('record count after assign insert', '1');
        O.Expect('param istemporary', 'Yes');
        O.Expect('param isempty', 'No');
        O.Expect('record count after param insert', '2');
        O.Expect('record count after both', '2');
        O.Verify();
    end;

    [Test]
    procedure KeyMarks_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        SeedTempVar(Rec);
        Rec.Reset();
        Rec.SetCurrentKey(Name);
        Rec.Ascending(false);
        Rec.FindFirst();
        RR := Rec;
        O.Observe('key index', Format(RR.CurrentKeyIndex()));
        O.Observe('ascending', Format(RR.Ascending()));
        O.Observe('current id', Format(RR.Field(1).Value));
        RR.FindFirst();
        O.Observe('findfirst id', Format(RR.Field(1).Value));
        Rec.Get(1);
        Rec.Mark(true);
        Rec.Get(3);
        Rec.Mark(true);
        Rec.MarkedOnly(true);
        O.Observe('record marked count', Format(Rec.Count()));
        RR := Rec;
        O.Observe('ref markedonly', Format(RR.MarkedOnly()));
        O.Observe('ref count', Format(RR.Count()));
        O.Expect('key index', '2');
        O.Expect('ascending', 'No');
        O.Expect('current id', '2');
        O.Expect('findfirst id', '2');
        O.Expect('record marked count', '2');
        O.Expect('ref markedonly', 'Yes');
        O.Expect('ref count', '2');
        O.Verify();
    end;

    local procedure EmptyParamTempTable(var O: Codeunit "Probe Observer"; RR: RecordRef; var Rec: Record "LT RRT Buffer")
    begin
        O.Observe('param istemporary', Format(RR.IsTemporary()));
        O.Observe('param isempty', Format(RR.IsEmpty()));
        RR.Init();
        RR.Field(1).Value := 5;
        RR.Insert();
        O.Observe('record count after param insert', Format(Rec.Count()));
    end;

    [Test]
    procedure Empty_TempTable()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        RR := Rec;
        O.Observe('assign istemporary', Format(RR.IsTemporary()));
        O.Observe('assign count', Format(RR.Count()));
        O.Observe('assign isempty', Format(RR.IsEmpty()));
        O.Observe('assign findfirst', Format(RR.FindFirst()));
        RR.Init();
        RR.Field(1).Value := 4;
        RR.Insert();
        O.Observe('record count after assign insert', Format(Rec.Count()));
        EmptyParamTempTable(O, Rec, Rec);
        O.Observe('record count after both', Format(Rec.Count()));
        O.Expect('assign istemporary', 'Yes');
        O.Expect('assign count', '0');
        O.Expect('assign isempty', 'Yes');
        O.Expect('assign findfirst', 'No');
        O.Expect('record count after assign insert', '1');
        O.Expect('param istemporary', 'Yes');
        O.Expect('param isempty', 'No');
        O.Expect('record count after param insert', '2');
        O.Expect('record count after both', '2');
        O.Verify();
    end;

    [Test]
    procedure KeyMarks_TempTable()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        SeedTempTable(Rec);
        Rec.Reset();
        Rec.SetCurrentKey(Name);
        Rec.Ascending(false);
        Rec.FindFirst();
        RR := Rec;
        O.Observe('key index', Format(RR.CurrentKeyIndex()));
        O.Observe('ascending', Format(RR.Ascending()));
        O.Observe('current id', Format(RR.Field(1).Value));
        RR.FindFirst();
        O.Observe('findfirst id', Format(RR.Field(1).Value));
        Rec.Get(1);
        Rec.Mark(true);
        Rec.Get(3);
        Rec.Mark(true);
        Rec.MarkedOnly(true);
        O.Observe('record marked count', Format(Rec.Count()));
        RR := Rec;
        O.Observe('ref markedonly', Format(RR.MarkedOnly()));
        O.Observe('ref count', Format(RR.Count()));
        O.Expect('key index', '2');
        O.Expect('ascending', 'No');
        O.Expect('current id', '2');
        O.Expect('findfirst id', '2');
        O.Expect('record marked count', '2');
        O.Expect('ref markedonly', 'Yes');
        O.Expect('ref count', '2');
        O.Verify();
    end;

    [Test]
    procedure Variant_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
        RR2: RecordRef;
        V: Variant;
    begin
        // The failing conversion comes before the seed: the asserterror rolls back every uncommitted write of the test, so after a
        // seed it would leave the rows the earlier tests of this codeunit left behind.
        V := Rec;
        O.Observe('variant isrecord', Format(V.IsRecord()));
        asserterror RR := V;
        O.ObserveError('record in variant to recordref');
        SeedNormal(Rec);
        RR := Rec;
        V := RR;
        O.Observe('variant isrecordref', Format(V.IsRecordRef()));
        RR2 := V;
        O.Observe('ref via variant istemporary', Format(RR2.IsTemporary()));
        O.Observe('ref via variant count', Format(RR2.Count()));
        RR2.Init();
        RR2.Field(1).Value := 30;
        RR2.Insert();
        Rec.Reset();
        O.Observe('record count after insert via variant ref', Format(Rec.Count()));
        O.Expect('variant isrecord', 'Yes');
        O.Expect('record in variant to recordref|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        O.Expect('record in variant to recordref|code', 'TypeConversion');
        O.Expect('variant isrecordref', 'Yes');
        O.Expect('ref via variant istemporary', 'No');
        O.Expect('ref via variant count', '2');
        O.Expect('record count after insert via variant ref', '4');
        O.Verify();
    end;

    [Test]
    procedure Variant_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
        RR2: RecordRef;
        V: Variant;
    begin
        SeedTempVar(Rec);
        V := Rec;
        O.Observe('variant isrecord', Format(V.IsRecord()));
        asserterror RR := V;
        O.ObserveError('record in variant to recordref');
        RR := Rec;
        V := RR;
        O.Observe('variant isrecordref', Format(V.IsRecordRef()));
        RR2 := V;
        O.Observe('ref via variant istemporary', Format(RR2.IsTemporary()));
        O.Observe('ref via variant count', Format(RR2.Count()));
        RR2.Init();
        RR2.Field(1).Value := 30;
        RR2.Insert();
        Rec.Reset();
        O.Observe('record count after insert via variant ref', Format(Rec.Count()));
        O.Expect('variant isrecord', 'Yes');
        O.Expect('record in variant to recordref|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        O.Expect('record in variant to recordref|code', 'TypeConversion');
        O.Expect('variant isrecordref', 'Yes');
        O.Expect('ref via variant istemporary', 'Yes');
        O.Expect('ref via variant count', '2');
        O.Expect('record count after insert via variant ref', '4');
        O.Verify();
    end;

    [Test]
    procedure Variant_TempTable()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
        RR2: RecordRef;
        V: Variant;
    begin
        SeedTempTable(Rec);
        V := Rec;
        O.Observe('variant isrecord', Format(V.IsRecord()));
        asserterror RR := V;
        O.ObserveError('record in variant to recordref');
        RR := Rec;
        V := RR;
        O.Observe('variant isrecordref', Format(V.IsRecordRef()));
        RR2 := V;
        O.Observe('ref via variant istemporary', Format(RR2.IsTemporary()));
        O.Observe('ref via variant count', Format(RR2.Count()));
        RR2.Init();
        RR2.Field(1).Value := 30;
        RR2.Insert();
        Rec.Reset();
        O.Observe('record count after insert via variant ref', Format(Rec.Count()));
        O.Expect('variant isrecord', 'Yes');
        O.Expect('record in variant to recordref|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavRecordRef value.');
        O.Expect('record in variant to recordref|code', 'TypeConversion');
        O.Expect('variant isrecordref', 'Yes');
        O.Expect('ref via variant istemporary', 'Yes');
        O.Expect('ref via variant count', '2');
        O.Expect('record count after insert via variant ref', '4');
        O.Verify();
    end;
}
