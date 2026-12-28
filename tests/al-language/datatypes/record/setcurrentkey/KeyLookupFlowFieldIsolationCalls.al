// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope
// Fixtures used: Library Assert; tables 52260 and 52261 of KeyLookupFlowFieldIsolation.al; test codeunit 52263
// Probe (al-runner issue 7427): where ReadIsolation stands in the call sequence, LockTable, the assignment form, Copy, RecordRef, and a write
//   between two reads, on a record whose current key holds a Lookup FlowField after two stored fields.
// Facts: the rows and their order do not depend on the level, on where it is set or on LockTable. LockTable leaves ReadIsolation() at Default.
//   Reset returns it to Default; SetCurrentKey keeps it. A loop whose first row gets a later looked up date reads that row again at its new place.
//   Next after such a change continues from the values the row was read with.
// Not measured: a temporary record, a second session that holds a lock, a write through RecordRef, two lookup FlowFields in one key.
// BC versions: measured on 28.5; the corpus CI measures 27.5, 28.5 and 29.0

codeunit 52263 "RIF Call Order Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";

    // ReadIsolation before SetCurrentKey, between the key and the filters, after a read.
    [Test]
    procedure IsolationBeforeSetCurrentKey()
    var
        Line: Record "RIF Line";
    begin
        Seed();
        Line.ReadIsolation(IsolationLevel::UpdLock);
        SetKey(Line);
        SetFilters(Line);
        Check('set=BCA first=Yes:B last=Yes:A iso=UpdLock', Ends(Line));
    end;

    [Test]
    procedure IsolationBetweenKeyAndFilters()
    var
        Line: Record "RIF Line";
    begin
        Seed();
        SetKey(Line);
        Line.ReadIsolation(IsolationLevel::UpdLock);
        SetFilters(Line);
        Check('set=BCA first=Yes:B last=Yes:A iso=UpdLock', Ends(Line));
    end;

    [Test]
    procedure IsolationAfterFindFirst_ThenNext()
    var
        Line: Record "RIF Line";
        Result: Text;
    begin
        Prepare(Line);
        Line.FindFirst();
        Line.ReadIsolation(IsolationLevel::UpdLock);
        Result := Row(Line) + ' next=' + Format(Line.Next()) + ':' + Line."Document No.";
        Check('B/10000/ITEM/2026-01-05 next=1:C set=BCA first=Yes:B last=Yes:A iso=UpdLock', Result + ' ' + Ends(Line));
    end;

    [Test]
    procedure IsolationChangedInsideFindSetLoop()
    var
        Line: Record "RIF Line";
        Result: Text;
    begin
        Prepare(Line);
        Line.ReadIsolation(IsolationLevel::ReadUncommitted);
        Line.FindSet();
        Result := Line."Document No.";
        Line.ReadIsolation(IsolationLevel::UpdLock);
        while Line.Next() <> 0 do
            Result += Line."Document No.";
        Check('BCA iso=UpdLock', Result + ' iso=' + Format(Line.ReadIsolation()));
    end;

    [Test]
    procedure SetCurrentKeyAgainAfterIsolation()
    var
        Line: Record "RIF Line";
        Result: Text;
    begin
        Prepare(Line);
        Line.ReadIsolation(IsolationLevel::RepeatableRead);
        Line.SetCurrentKey(Type, "Item No.", "Customer No.", "Document No.", "Line No.");
        Result := Ends(Line);
        Line.SetCurrentKey("Document No.", "Line No.");
        Check('set=CBA first=Yes:C last=Yes:A iso=RepeatableRead pk: set=ABC first=Yes:A last=Yes:C iso=RepeatableRead', Result + ' pk: ' + Ends(Line));
    end;

    [Test]
    procedure ResetAfterIsolation()
    var
        Line: Record "RIF Line";
        Result: Text;
    begin
        Prepare(Line);
        Line.ReadIsolation(IsolationLevel::UpdLock);
        Line.FindFirst();
        Line.Reset();
        Result := 'iso=' + Format(Line.ReadIsolation());
        SetKey(Line);
        SetFilters(Line);
        Check('iso=Default set=BCA first=Yes:B last=Yes:A iso=Default', Result + ' ' + Ends(Line));
    end;

    // LockTable, the assignment form, Copy and RecordRef.
    [Test]
    procedure LockTableBeforeKey()
    var
        Line: Record "RIF Line";
    begin
        Seed();
        Line.LockTable();
        SetKey(Line);
        SetFilters(Line);
        Check('set=BCA first=Yes:B last=Yes:A iso=Default', Ends(Line));
    end;

    [Test]
    procedure LockTableAfterKey()
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line);
        Line.LockTable();
        Check('set=BCA first=Yes:B last=Yes:A iso=Default', Ends(Line));
    end;

    [Test]
    procedure IsolationAssigned()
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line);
        Line.ReadIsolation := IsolationLevel::UpdLock;
        Check('set=BCA first=Yes:B last=Yes:A iso=UpdLock', Ends(Line));
    end;

    [Test]
    procedure CopyOfRecordWithIsolation()
    var
        Line: Record "RIF Line";
        Line2: Record "RIF Line";
    begin
        Prepare(Line);
        Line.ReadIsolation(IsolationLevel::UpdLock);
        Line2.Copy(Line);
        Check('set=BCA first=Yes:B last=Yes:A iso=UpdLock', Ends(Line2));
    end;

    [Test]
    procedure RecordRefIsolationAfterGetTable()
    var
        Line: Record "RIF Line";
        Ref: RecordRef;
        Result: Text;
    begin
        Prepare(Line);
        Ref.GetTable(Line);
        Ref.ReadIsolation(IsolationLevel::UpdLock);
        if Ref.FindSet() then
            repeat
                Result += Format(Ref.Field(1).Value());
            until Ref.Next() = 0;
        Ref.FindLast();
        Result += ' last=' + Format(Ref.Field(1).Value()) + ' iso=' + Format(Ref.ReadIsolation());
        Check('BCA last=A iso=UpdLock', Result);
    end;

    [Test]
    procedure CommitAfterSeed_UpdLock()
    var
        Line: Record "RIF Line";
    begin
        Seed();
        Commit();
        SetKey(Line);
        SetFilters(Line);
        Line.ReadIsolation(IsolationLevel::UpdLock);
        Check('set=BCA first=Yes:B last=Yes:A iso=UpdLock', Ends(Line));
    end;

    [Test]
    procedure AutoCalcFields_ReadCommitted()
    var
        Line: Record "RIF Line";
        Result: Text;
    begin
        Prepare(Line);
        Line.SetAutoCalcFields("Document Date");
        Line.ReadIsolation(IsolationLevel::ReadCommitted);
        if Line.FindSet() then
            repeat
                Result += Row(Line) + ' ';
            until Line.Next() = 0;
        Check('B/10000/ITEM/2026-01-05 C/10000/ITEM/2026-01-07 A/10000/ITEM/2026-01-10', Result.TrimEnd());
    end;

    [Test]
    procedure FilterOnLookupField_ReadCommitted()
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line);
        Line.SetRange("Document Date", 20260106D, 20260131D);
        Line.ReadIsolation(IsolationLevel::ReadCommitted);
        Check('set=CA first=Yes:C last=Yes:A iso=ReadCommitted count=2', Ends(Line) + ' count=' + Format(Line.Count()));
    end;

    // A write that changes the lookup source, then the next read.
    [Test]
    procedure NoIsolation_HeaderModifiedInLoop()
    begin
        Check('BCAB again=CAB', HeaderInLoop(0));
    end;

    [Test]
    procedure ReadCommitted_HeaderModifiedInLoop()
    begin
        Check('BCAB again=CAB', HeaderInLoop(1));
    end;

    [Test]
    procedure UpdLock_HeaderModifiedInLoop()
    begin
        Check('BCAB again=CAB', HeaderInLoop(4));
    end;

    [Test]
    procedure NoIsolation_HeaderModifiedAfterFindFirst()
    begin
        Check('B next=1:C next=1:B last=A', HeaderAfterFirst(0));
    end;

    [Test]
    procedure ReadCommitted_HeaderModifiedAfterFindFirst()
    begin
        Check('B next=1:C next=1:B last=A', HeaderAfterFirst(1));
    end;

    [Test]
    procedure UpdLock_HeaderModifiedAfterFindFirst()
    begin
        Check('B next=1:C next=1:B last=A', HeaderAfterFirst(4));
    end;

    [Test]
    procedure ReadCommitted_LineModifiedInLoop()
    begin
        Check('B1C1A1 again=BCA iso=ReadCommitted', LineInLoop(1));
    end;

    [Test]
    procedure UpdLock_LineModifiedInLoop()
    begin
        Check('B1C1A1 again=BCA iso=UpdLock', LineInLoop(4));
    end;

    [Test]
    procedure ReadCommitted_HeaderModifiedThenReadAgain()
    begin
        Check('BCA after=ABC last=C', ReadAgain(1));
    end;

    [Test]
    procedure UpdLock_HeaderModifiedThenReadAgain()
    begin
        Check('BCA after=ABC last=C', ReadAgain(4));
    end;

    local procedure SetLevel(var Line: Record "RIF Line"; Level: Integer)
    begin
        case Level of
            1:
                Line.ReadIsolation(IsolationLevel::ReadCommitted);
            4:
                Line.ReadIsolation(IsolationLevel::UpdLock);
        end;
    end;

    local procedure SetDate(No: Code[20]; NewDate: Date)
    var
        Header: Record "RIF Header";
    begin
        Header.Get(No);
        Header."Document Date" := NewDate;
        Header.Modify();
    end;

    // B is read first (earliest date); its date becomes the latest while the loop runs.
    local procedure HeaderInLoop(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
        Steps: Integer;
    begin
        Prepare(Line);
        SetLevel(Line, Level);
        Line.FindSet();
        repeat
            Result += Line."Document No.";
            if Steps = 0 then
                SetDate('B', 20260120D);
            Steps += 1;
        until (Line.Next() = 0) or (Steps > 8);
        Result += ' again=' + Order(Line);
    end;

    local procedure HeaderAfterFirst(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line);
        SetLevel(Line, Level);
        Line.FindFirst();
        Result := Line."Document No.";
        SetDate('B', 20260108D);
        Result += ' next=' + Format(Line.Next()) + ':' + Line."Document No.";
        Result += ' next=' + Format(Line.Next()) + ':' + Line."Document No.";
        Line.FindLast();
        Result += ' last=' + Line."Document No.";
    end;

    local procedure LineInLoop(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
        Steps: Integer;
    begin
        Prepare(Line);
        SetLevel(Line, Level);
        Line.FindSet();
        repeat
            Line.Note += 1;
            Line.Modify();
            Result += Line."Document No." + Format(Line.Note);
            Steps += 1;
        until (Line.Next() = 0) or (Steps > 8);
        Result += ' again=' + Order(Line) + ' iso=' + Format(Line.ReadIsolation());
    end;

    local procedure ReadAgain(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line);
        SetLevel(Line, Level);
        Result := Order(Line);
        Line.FindLast();
        SetDate('A', 20260101D);
        Result += ' after=' + Order(Line);
        Line.FindLast();
        Result += ' last=' + Line."Document No.";
    end;

    local procedure Ends(var Line: Record "RIF Line") Result: Text
    begin
        Result := 'set=' + Order(Line);
        Result += ' first=' + Format(Line.FindFirst()) + ':' + Line."Document No.";
        Result += ' last=' + Format(Line.FindLast()) + ':' + Line."Document No.";
        Result += ' iso=' + Format(Line.ReadIsolation());
    end;

    local procedure Prepare(var Line: Record "RIF Line")
    begin
        Seed();
        SetKey(Line);
        SetFilters(Line);
    end;

    local procedure SetKey(var Line: Record "RIF Line")
    begin
        Line.SetCurrentKey(Type, "Item No.", "Document Date", "Document No.", "Line No.");
    end;

    local procedure SetFilters(var Line: Record "RIF Line")
    begin
        Line.SetRange(Type, Line.Type::Normal);
        Line.SetRange("Item No.", 'ITEM');
    end;

    local procedure Seed()
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        // By number: A, B, C. Date: B, C, A. Code: C, B, A.
        Header.DeleteAll();
        Line.DeleteAll();
        InsertDocument('A', 20260110D, 'C9');
        InsertDocument('B', 20260105D, 'C5');
        InsertDocument('C', 20260107D, 'C1');
        Line."Document No." := 'A';
        Line."Line No." := 20000;
        Line."Item No." := 'OTHER';
        Line.Insert();
    end;

    local procedure InsertDocument(No: Code[20]; DocumentDate: Date; CustomerNo: Code[20])
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        Header."No." := No;
        Header."Document Date" := DocumentDate;
        Header."Customer No." := CustomerNo;
        Header.Insert();
        Line."Document No." := No;
        Line."Line No." := 10000;
        Line."Item No." := 'ITEM';
        Line.Insert();
    end;

    local procedure Order(var Line: Record "RIF Line") Result: Text
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Document No.";
            until Line.Next() = 0;
    end;

    local procedure Row(var Line: Record "RIF Line"): Text
    begin
        exit(Line."Document No." + '/' + Format(Line."Line No.", 0, 9) + '/' + Line."Item No." + '/' + Format(Line."Document Date", 0, 9));
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'BC result');
    end;
}
