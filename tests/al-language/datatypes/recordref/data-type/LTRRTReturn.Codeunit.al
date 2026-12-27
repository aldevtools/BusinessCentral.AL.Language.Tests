// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 77750 and 77751 of RecordToRecordRefTemp.al
// Probe: written against BC on Linux 29.0, 28.5 and 27.5 (standalone extension, then this file); every literal asserted below is what BC produced.
//        Runner issue 10180 (round 1 of the review of the runner pull request): a Record converted to a RecordRef at more sites than
//        RecordToRecordRefTemp.al measures: exit(Record) from a procedure that returns a RecordRef, with a var parameter, with a named
//        return value, with a local record, a global record and a by-value parameter, and an element of a RecordRef array. Each for a normal
//        table, a record declared temporary and a TableType = Temporary table.
// Facts: BC compiles all of them. exit(Record) converts as the assignment does: the RecordRef has the table number, is temporary for both
//        temporary kinds, has the record's filters and current row, and shares the table (a row inserted through the RecordRef is found by the
//        record). A local record is converted too (the RecordRef holds its rows after the procedure ended). A by-value record parameter gives a
//        RecordRef without the filters; for a normal table it sees all rows and shares the table, for a temporary record or table the copy is
//        empty and not shared. An element of a RecordRef array behaves as the assignment and as GetTable.
// BC versions: 27, 28, 29

codeunit 77763 "LT RRT Return"
{
    Subtype = Test;


    var
        GlobalNormal: Record "LT RRT Row";


    var
        GlobalTempVar: Record "LT RRT Row" temporary;


    var
        GlobalBuffer: Record "LT RRT Buffer";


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

    local procedure ReturnVarParamNormal(var Rec: Record "LT RRT Row"): RecordRef
    begin
        exit(Rec);
    end;

    local procedure ReturnNamedNormal(var Rec: Record "LT RRT Row") RR: RecordRef
    begin
        exit(Rec);
    end;

    local procedure ReturnLocalNormal(): RecordRef
    var
        Rec: Record "LT RRT Row";
    begin
        SeedNormal(Rec);
        exit(Rec);
    end;

    local procedure ReturnGlobalNormal(): RecordRef
    begin
        exit(GlobalNormal);
    end;

    local procedure ReturnByValueNormal(Rec: Record "LT RRT Row"): RecordRef
    begin
        exit(Rec);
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

    local procedure ReturnVarParamTempVar(var Rec: Record "LT RRT Row" temporary): RecordRef
    begin
        exit(Rec);
    end;

    local procedure ReturnNamedTempVar(var Rec: Record "LT RRT Row" temporary) RR: RecordRef
    begin
        exit(Rec);
    end;

    local procedure ReturnLocalTempVar(): RecordRef
    var
        Rec: Record "LT RRT Row" temporary;
    begin
        SeedTempVar(Rec);
        exit(Rec);
    end;

    local procedure ReturnGlobalTempVar(): RecordRef
    begin
        exit(GlobalTempVar);
    end;

    local procedure ReturnByValueTempVar(Rec: Record "LT RRT Row" temporary): RecordRef
    begin
        exit(Rec);
    end;


    local procedure SeedBuffer(var Rec: Record "LT RRT Buffer")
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

    local procedure ReturnVarParamBuffer(var Rec: Record "LT RRT Buffer"): RecordRef
    begin
        exit(Rec);
    end;

    local procedure ReturnNamedBuffer(var Rec: Record "LT RRT Buffer") RR: RecordRef
    begin
        exit(Rec);
    end;

    local procedure ReturnLocalBuffer(): RecordRef
    var
        Rec: Record "LT RRT Buffer";
    begin
        SeedBuffer(Rec);
        exit(Rec);
    end;

    local procedure ReturnGlobalBuffer(): RecordRef
    begin
        exit(GlobalBuffer);
    end;

    local procedure ReturnByValueBuffer(Rec: Record "LT RRT Buffer"): RecordRef
    begin
        exit(Rec);
    end;


    local procedure Describe(var O: Codeunit "Probe Observer"; Prefix: Text; var RR: RecordRef)
    begin
        O.Observe(Prefix + ' istemporary', Format(RR.IsTemporary()));
        O.Observe(Prefix + ' number', Format(RR.Number()));
        O.Observe(Prefix + ' count', Format(RR.Count()));
        O.Observe(Prefix + ' filters', RR.GetFilters());
        O.Observe(Prefix + ' current id', Format(RR.Field(1).Value));
        O.Observe(Prefix + ' markedonly', Format(RR.MarkedOnly()));
    end;

    local procedure InsertThrough(var O: Codeunit "Probe Observer"; var RR: RecordRef)
    begin
        RR.Init();
        RR.Field(1).Value := 90;
        RR.Field(2).Value := 'ninety';
        RR.Insert();
        O.Observe('ref count after insert', Format(RR.Count()));
    end;


    [Test]
    procedure Return_VarParam_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        SeedNormal(Rec);
        RR := ReturnVarParamNormal(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'No');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via ref', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_Named_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        SeedNormal(Rec);
        RR := ReturnNamedNormal(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'No');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via ref', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_ByValue_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RR: RecordRef;
    begin
        SeedNormal(Rec);
        RR := ReturnByValueNormal(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'No');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '3');
        O.Expect('ref filters', '');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '4');
        O.Expect('record count after insert via ref', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_Local_Normal()
    var
        O: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        RR := ReturnLocalNormal();
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        O.Expect('ref istemporary', 'No');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Verify();
    end;

    [Test]
    procedure Return_Global_Normal()
    var
        O: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        SeedNormal(GlobalNormal);
        RR := ReturnGlobalNormal();
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        GlobalNormal.Reset();
        O.Observe('global count after insert via ref', Format(GlobalNormal.Count()));
        O.Observe('global found 90', Format(GlobalNormal.Get(90)));
        O.Expect('ref istemporary', 'No');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('global count after insert via ref', '4');
        O.Expect('global found 90', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure ArrayElement_Assign_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RRs: array[2] of RecordRef;
    begin
        SeedNormal(Rec);
        RRs[1] := Rec;
        Describe(O, 'element 1', RRs[1]);
        InsertThrough(O, RRs[1]);
        Rec.Reset();
        O.Observe('record count after insert via element', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('element 1 istemporary', 'No');
        O.Expect('element 1 number', '77750');
        O.Expect('element 1 count', '2');
        O.Expect('element 1 filters', 'Id: 2..3');
        O.Expect('element 1 current id', '2');
        O.Expect('element 1 markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via element', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure ArrayElement_GetTable_Normal()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row";
        RRs: array[2] of RecordRef;
    begin
        SeedNormal(Rec);
        RRs[2].GetTable(Rec);
        Describe(O, 'element 2', RRs[2]);
        InsertThrough(O, RRs[2]);
        Rec.Reset();
        O.Observe('record count after insert via element', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('element 2 istemporary', 'No');
        O.Expect('element 2 number', '77750');
        O.Expect('element 2 count', '2');
        O.Expect('element 2 filters', 'Id: 2..3');
        O.Expect('element 2 current id', '2');
        O.Expect('element 2 markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via element', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_VarParam_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        SeedTempVar(Rec);
        RR := ReturnVarParamTempVar(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via ref', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_Named_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        SeedTempVar(Rec);
        RR := ReturnNamedTempVar(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via ref', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_ByValue_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RR: RecordRef;
    begin
        SeedTempVar(Rec);
        RR := ReturnByValueTempVar(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '0');
        O.Expect('ref filters', '');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '1');
        O.Expect('record count after insert via ref', '3');
        O.Expect('record found 90', 'No');
        O.Verify();
    end;


    [Test]
    procedure Return_Local_TempVar()
    var
        O: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        RR := ReturnLocalTempVar();
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Verify();
    end;

    [Test]
    procedure Return_Global_TempVar()
    var
        O: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        SeedTempVar(GlobalTempVar);
        RR := ReturnGlobalTempVar();
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        GlobalTempVar.Reset();
        O.Observe('global count after insert via ref', Format(GlobalTempVar.Count()));
        O.Observe('global found 90', Format(GlobalTempVar.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77750');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('global count after insert via ref', '4');
        O.Expect('global found 90', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure ArrayElement_Assign_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RRs: array[2] of RecordRef;
    begin
        SeedTempVar(Rec);
        RRs[1] := Rec;
        Describe(O, 'element 1', RRs[1]);
        InsertThrough(O, RRs[1]);
        Rec.Reset();
        O.Observe('record count after insert via element', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('element 1 istemporary', 'Yes');
        O.Expect('element 1 number', '77750');
        O.Expect('element 1 count', '2');
        O.Expect('element 1 filters', 'Id: 2..3');
        O.Expect('element 1 current id', '2');
        O.Expect('element 1 markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via element', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure ArrayElement_GetTable_TempVar()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Row" temporary;
        RRs: array[2] of RecordRef;
    begin
        SeedTempVar(Rec);
        RRs[2].GetTable(Rec);
        Describe(O, 'element 2', RRs[2]);
        InsertThrough(O, RRs[2]);
        Rec.Reset();
        O.Observe('record count after insert via element', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('element 2 istemporary', 'Yes');
        O.Expect('element 2 number', '77750');
        O.Expect('element 2 count', '2');
        O.Expect('element 2 filters', 'Id: 2..3');
        O.Expect('element 2 current id', '2');
        O.Expect('element 2 markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via element', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_VarParam_Buffer()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        SeedBuffer(Rec);
        RR := ReturnVarParamBuffer(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77751');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via ref', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_Named_Buffer()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        SeedBuffer(Rec);
        RR := ReturnNamedBuffer(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77751');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via ref', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;


    [Test]
    procedure Return_ByValue_Buffer()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RR: RecordRef;
    begin
        SeedBuffer(Rec);
        RR := ReturnByValueBuffer(Rec);
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        Rec.Reset();
        O.Observe('record count after insert via ref', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77751');
        O.Expect('ref count', '0');
        O.Expect('ref filters', '');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '1');
        O.Expect('record count after insert via ref', '3');
        O.Expect('record found 90', 'No');
        O.Verify();
    end;


    [Test]
    procedure Return_Local_Buffer()
    var
        O: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        RR := ReturnLocalBuffer();
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77751');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Verify();
    end;

    [Test]
    procedure Return_Global_Buffer()
    var
        O: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        SeedBuffer(GlobalBuffer);
        RR := ReturnGlobalBuffer();
        Describe(O, 'ref', RR);
        InsertThrough(O, RR);
        GlobalBuffer.Reset();
        O.Observe('global count after insert via ref', Format(GlobalBuffer.Count()));
        O.Observe('global found 90', Format(GlobalBuffer.Get(90)));
        O.Expect('ref istemporary', 'Yes');
        O.Expect('ref number', '77751');
        O.Expect('ref count', '2');
        O.Expect('ref filters', 'Id: 2..3');
        O.Expect('ref current id', '2');
        O.Expect('ref markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('global count after insert via ref', '4');
        O.Expect('global found 90', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure ArrayElement_Assign_Buffer()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RRs: array[2] of RecordRef;
    begin
        SeedBuffer(Rec);
        RRs[1] := Rec;
        Describe(O, 'element 1', RRs[1]);
        InsertThrough(O, RRs[1]);
        Rec.Reset();
        O.Observe('record count after insert via element', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('element 1 istemporary', 'Yes');
        O.Expect('element 1 number', '77751');
        O.Expect('element 1 count', '2');
        O.Expect('element 1 filters', 'Id: 2..3');
        O.Expect('element 1 current id', '2');
        O.Expect('element 1 markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via element', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure ArrayElement_GetTable_Buffer()
    var
        O: Codeunit "Probe Observer";
        Rec: Record "LT RRT Buffer";
        RRs: array[2] of RecordRef;
    begin
        SeedBuffer(Rec);
        RRs[2].GetTable(Rec);
        Describe(O, 'element 2', RRs[2]);
        InsertThrough(O, RRs[2]);
        Rec.Reset();
        O.Observe('record count after insert via element', Format(Rec.Count()));
        O.Observe('record found 90', Format(Rec.Get(90)));
        O.Expect('element 2 istemporary', 'Yes');
        O.Expect('element 2 number', '77751');
        O.Expect('element 2 count', '2');
        O.Expect('element 2 filters', 'Id: 2..3');
        O.Expect('element 2 current id', '2');
        O.Expect('element 2 markedonly', 'No');
        O.Expect('ref count after insert', '2');
        O.Expect('record count after insert via element', '4');
        O.Expect('record found 90', 'Yes');
        O.Verify();
    end;

}
