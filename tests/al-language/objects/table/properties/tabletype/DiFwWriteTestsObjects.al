// Split from DiFwWriteTests.al (corpus restructure): the tests of this file that belong to objects/table/properties/tabletype.

codeunit 50114 "LT DI FW Write Tests Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // ---- Writer SF, al-runner issue 5857: a value assigned to a FlowFilter field of a TEMPORARY record, then Insert and a read back
    // (FindFirst, Get, Next), on a TableType = Temporary table (89330, the shape of Base Application table 265 "Document Entry") and on a
    // temporary variable of a normal table (LT DI FW Parent "Date Filter").

    [Test]
    procedure SF_FlowFilter_TemporaryTableType_InsertThenRead()
    var
        Observer: Codeunit "Probe Observer";
        TempBuffer: Record "LT SF FF Temp Buffer";
    begin
        TempBuffer.Init();
        TempBuffer."Entry No." := 1;
        TempBuffer."Document No." := 'DOC-001';
        TempBuffer.Description := 'First';
        TempBuffer.Insert();
        TempBuffer.Init();
        TempBuffer."Entry No." := 2;
        TempBuffer."Document No." := 'DOC-002';
        TempBuffer.Description := 'Second';
        TempBuffer.Insert();
        Observer.Observe('after Init and Insert', TempBuffer."Document No.");
        TempBuffer.FindFirst();
        Observer.Observe('FindFirst', TempBuffer.Description + '|' + TempBuffer."Document No." + '|getfilter=' + TempBuffer.GetFilter("Document No."));
        TempBuffer.Next();
        Observer.Observe('Next', TempBuffer.Description + '|' + TempBuffer."Document No.");
        TempBuffer.Get(1);
        Observer.Observe('Get(1)', TempBuffer.Description + '|' + TempBuffer."Document No.");
        TempBuffer."Document No." := 'DOC-009';
        TempBuffer.Modify();
        TempBuffer.Get(2);
        TempBuffer.Get(1);
        Observer.Observe('Get(1) after Modify', TempBuffer.Description + '|' + TempBuffer."Document No.");
        Observer.Observe('count', Format(TempBuffer.Count()));
        Observer.Expect('after Init and Insert', 'DOC-002');
        Observer.Expect('FindFirst', 'First|DOC-001|getfilter=');
        Observer.Expect('Next', 'Second|DOC-002');
        Observer.Expect('Get(1)', 'First|DOC-001');
        Observer.Expect('Get(1) after Modify', 'First|DOC-001');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;
}
