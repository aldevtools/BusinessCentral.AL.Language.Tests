// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope
// Fixtures used: Assert; tables 52260 and 52261 of KeyLookupFlowFieldIsolation.al
// Probe (al-runner issue 7427): LockTable and ReadIsolation AFTER a read, on a record whose current key is a Lookup FlowField.
// Matrix: the key (Code, Integer, Text, Decimal, Boolean, DateTime, Date alone, and Date after two stored fields) x the read (FindFirst, FindSet,
//   FindLast, Get) x the call between the read and the step (none, LockTable, ReadIsolation := UpdLock, ReadCommitted, ReadUncommitted, and only
//   reading ReadIsolation) x the step (Next, Next(-1), Find('='), Find('>'), Find('<'), Find()).
// Facts: no call changes the step: return value, row and looked up value are those without a call. The read fills the looked up field and the call
//   keeps it.
// Each cell reads: value after the read, value after the call, then the step's return value, Document No. and looked up value.
// Not measured: a write between the read and the call or the step, a second session, a temporary record, RecordRef, RepeatableRead and Default,
//   SetAutoCalcFields, Ascending(false), two lookup FlowFields in one key.
// BC versions: measured on 28.5; the corpus CI measures 27.5, 28.5 and 29.0

codeunit 52266 "RIF Lock After Read Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LockAfterRead_CodeKey()
    var
        Expected: array[4] of Text;
    begin
        Expected[1] := 'C.C1,C1,1B.C5;C.C1,C1,0C.C1;C.C1,C1,1C.C1;C.C1,C1,1B.C5;C.C1,C1,0C.C1;C.C1,C1,1C.C1';
        Expected[2] := Expected[1];
        Expected[3] := 'A.C9,C9,0A.C9;A.C9,C9,-1B.C5;A.C9,C9,1A.C9;A.C9,C9,0A.C9;A.C9,C9,1B.C5;A.C9,C9,1A.C9';
        Expected[4] := Expected[1];
        CheckKey(1, Expected);
    end;

    [Test]
    procedure LockAfterRead_IntegerKey()
    var
        Expected: array[4] of Text;
    begin
        Expected[1] := 'C.10,10,1A.20;C.10,10,0C.10;C.10,10,1C.10;C.10,10,1A.20;C.10,10,0C.10;C.10,10,1C.10';
        Expected[2] := Expected[1];
        Expected[3] := 'B.30,30,0B.30;B.30,30,-1A.20;B.30,30,1B.30;B.30,30,0B.30;B.30,30,1A.20;B.30,30,1B.30';
        Expected[4] := Expected[1];
        CheckKey(2, Expected);
    end;

    [Test]
    procedure LockAfterRead_TextKey()
    var
        Expected: array[4] of Text;
    begin
        Expected[1] := 'B.a,a,1A.m;B.a,a,0B.a;B.a,a,1B.a;B.a,a,1A.m;B.a,a,0B.a;B.a,a,1B.a';
        Expected[2] := Expected[1];
        Expected[3] := 'C.z,z,0C.z;C.z,z,-1A.m;C.z,z,1C.z;C.z,z,0C.z;C.z,z,1A.m;C.z,z,1C.z';
        Expected[4] := Expected[3];
        CheckKey(3, Expected);
    end;

    [Test]
    procedure LockAfterRead_DecimalKey()
    var
        Expected: array[4] of Text;
    begin
        Expected[1] := 'A.1.5,1.5,1C.2.5;A.1.5,1.5,0A.1.5;A.1.5,1.5,1A.1.5;A.1.5,1.5,1C.2.5;A.1.5,1.5,0A.1.5;A.1.5,1.5,1A.1.5';
        Expected[2] := Expected[1];
        Expected[3] := 'B.3.5,3.5,0B.3.5;B.3.5,3.5,-1C.2.5;B.3.5,3.5,1B.3.5;B.3.5,3.5,0B.3.5;B.3.5,3.5,1C.2.5;B.3.5,3.5,1B.3.5';
        Expected[4] := 'C.2.5,2.5,1B.3.5;C.2.5,2.5,-1A.1.5;C.2.5,2.5,1C.2.5;C.2.5,2.5,1B.3.5;C.2.5,2.5,1A.1.5;C.2.5,2.5,1C.2.5';
        CheckKey(4, Expected);
    end;

    [Test]
    procedure LockAfterRead_BooleanKey()
    var
        Expected: array[4] of Text;
    begin
        Expected[1] := 'B.0,0,1A.1;B.0,0,0B.0;B.0,0,1B.0;B.0,0,1A.1;B.0,0,0B.0;B.0,0,1B.0';
        Expected[2] := Expected[1];
        Expected[3] := 'C.1,1,0C.1;C.1,1,-1A.1;C.1,1,1C.1;C.1,1,0C.1;C.1,1,1A.1;C.1,1,1C.1';
        Expected[4] := Expected[3];
        CheckKey(5, Expected);
    end;

    [Test]
    procedure LockAfterRead_DateTimeKey()
    var
        Expected: array[4] of Text;
    begin
        Expected[1] := 'C.0112,0112,1A.0210;C.0112,0112,0C.0112;C.0112,0112,1C.0112;C.0112,0112,1A.0210;C.0112,0112,0C.0112;C.0112,0112,1C.0112';
        Expected[2] := Expected[1];
        Expected[3] := 'B.0311,0311,0B.0311;B.0311,0311,-1A.0210;B.0311,0311,1B.0311;B.0311,0311,0B.0311;B.0311,0311,1A.0210;B.0311,0311,1B.0311';
        Expected[4] := Expected[1];
        CheckKey(6, Expected);
    end;

    [Test]
    procedure LockAfterRead_DateKey()
    var
        Expected: array[4] of Text;
    begin
        DateExpected(Expected);
        CheckKey(7, Expected);
    end;

    [Test]
    procedure LockAfterRead_StoredThenDateKey()
    var
        Expected: array[4] of Text;
    begin
        DateExpected(Expected);
        CheckKey(8, Expected);
    end;

    local procedure DateExpected(var Expected: array[4] of Text)
    begin
        Expected[1] := 'B.05,05,1C.07;B.05,05,0B.05;B.05,05,1B.05;B.05,05,1C.07;B.05,05,0B.05;B.05,05,1B.05';
        Expected[2] := Expected[1];
        Expected[3] := 'A.10,10,0A.10;A.10,10,-1C.07;A.10,10,1A.10;A.10,10,0A.10;A.10,10,1C.07;A.10,10,1A.10';
        Expected[4] := 'C.07,07,1A.10;C.07,07,-1B.05;C.07,07,1C.07;C.07,07,1A.10;C.07,07,1B.05;C.07,07,1C.07';
    end;

    // Read R: 1 FindFirst, 2 FindSet, 3 FindLast, 4 Get. Call Q: 0 none, 1 LockTable, 2 UpdLock, 3 ReadCommitted, 4 ReadUncommitted,
    // 5 ReadIsolation only read. Call 0 runs first.
    local procedure CheckKey(KeyNo: Integer; Expected: array[4] of Text)
    var
        Actual: Text;
        R: Integer;
        Q: Integer;
        S: Integer;
    begin
        Seed();
        for Q := 0 to 5 do
            for R := 1 to 4 do begin
                Actual := '';
                for S := 1 to 6 do
                    Actual += ';' + OneCell(KeyNo, R, Q, S);
                Assert.AreEqual(Expected[R], CopyStr(Actual, 2), 'read ' + Format(R) + ' call ' + Format(Q));
            end;
    end;

    local procedure OneCell(KeyNo: Integer; R: Integer; Q: Integer; S: Integer) Result: Text
    var
        Line: Record "RIF Line";
        Level: IsolationLevel;
        Ret: Text;
    begin
        // Ends the transaction, so that no lock of an earlier cell stays.
        Commit();
        SetKey(Line, KeyNo);
        Line.SetRange(Type, Line.Type::Normal);
        Line.SetRange("Item No.", 'ITEM');
        case R of
            1:
                Line.FindFirst();
            2:
                Line.FindSet();
            3:
                Line.FindLast();
            4:
                Line.Get('C', 10000);
        end;
        Result := Line."Document No." + '.' + Value(Line, KeyNo);
        case Q of
            1:
                Line.LockTable();
            2:
                Line.ReadIsolation := IsolationLevel::UpdLock;
            3:
                Line.ReadIsolation := IsolationLevel::ReadCommitted;
            4:
                Line.ReadIsolation := IsolationLevel::ReadUncommitted;
            5:
                Level := Line.ReadIsolation;
        end;
        Result += ',' + Value(Line, KeyNo);
        case S of
            1:
                Ret := Format(Line.Next());
            2:
                Ret := Format(Line.Next(-1));
            3:
                Ret := Format(Line.Find('='), 0, 2);
            4:
                Ret := Format(Line.Find('>'), 0, 2);
            5:
                Ret := Format(Line.Find('<'), 0, 2);
            6:
                Ret := Format(Line.Find(), 0, 2);
        end;
        Result += ',' + Ret + Line."Document No." + '.' + Value(Line, KeyNo);
    end;

    local procedure SetKey(var Line: Record "RIF Line"; KeyNo: Integer)
    begin
        case KeyNo of
            1:
                Line.SetCurrentKey("Customer No.");
            2:
                Line.SetCurrentKey(Rank);
            3:
                Line.SetCurrentKey(Name);
            4:
                Line.SetCurrentKey(Amount);
            5:
                Line.SetCurrentKey(Urgent);
            6:
                Line.SetCurrentKey("Posted At");
            7:
                Line.SetCurrentKey("Document Date");
            8:
                Line.SetCurrentKey(Type, "Item No.", "Document Date", "Document No.", "Line No.");
        end;
    end;

    local procedure Value(var Line: Record "RIF Line"; KeyNo: Integer): Text
    begin
        case KeyNo of
            1:
                exit(Line."Customer No.");
            2:
                exit(Format(Line.Rank, 0, 9));
            3:
                exit(Line.Name);
            4:
                exit(Format(Line.Amount, 0, 9));
            5:
                exit(Format(Line.Urgent, 0, 2));
            6:
                exit(Format(Line."Posted At", 0, '<Day,2><Hours24,2>'));
            else
                exit(Format(Line."Document Date", 0, '<Day,2>'));
        end;
    end;

    local procedure Seed()
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        Header.DeleteAll();
        Line.DeleteAll();
        InsertDocument('A', 20260110D, 'C9', 20, 'm', 1.5, true, CreateDateTime(20260102D, 100000T));
        InsertDocument('B', 20260105D, 'C5', 30, 'a', 3.5, false, CreateDateTime(20260103D, 110000T));
        InsertDocument('C', 20260107D, 'C1', 10, 'z', 2.5, true, CreateDateTime(20260101D, 120000T));
        Line."Document No." := 'A';
        Line."Line No." := 20000;
        Line."Item No." := 'OTHER';
        Line.Insert();
    end;

    local procedure InsertDocument(No: Code[20]; DocumentDate: Date; CustomerNo: Code[20]; NewRank: Integer; NewName: Text[30]; NewAmount: Decimal; NewUrgent: Boolean; PostedAt: DateTime)
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        Header."No." := No;
        Header."Document Date" := DocumentDate;
        Header."Customer No." := CustomerNo;
        Header.Rank := NewRank;
        Header.Name := NewName;
        Header.Amount := NewAmount;
        Header.Urgent := NewUrgent;
        Header."Posted At" := PostedAt;
        Header.Insert();
        Line."Document No." := No;
        Line."Line No." := 10000;
        Line."Item No." := 'ITEM';
        Line.Insert();
    end;

    // The current row's lookup source is written after the read. After FindFirst and FindLast, a step without a call can
    // answer from the earlier result. A lock call, a non-default ReadIsolation or SelectLatestVersion makes it answer from
    // the database, as after Get.
    // Q: 0 none, 1 LockTable, 2 UpdLock, 3 RepeatableRead, 4 Default, 5 ReadCommitted, 6 SelectLatestVersion.
    // Step: 1 Next, 2 Find('='), 3 Find('>'), 4 Find('=<'). Documents by date: B, C, A, D.
    [Test]
    procedure LockAfterRead_SourceChanged_AfterFindFirst()
    var
        Q: Integer;
    begin
        for Q := 0 to 6 do begin
            Assert.AreEqual('1B1:06', ChangedCell(1, Q, 1), StrSubstNo('Next, call %1', Q));
            Assert.AreEqual('1B1:06', ChangedCell(1, Q, 3), StrSubstNo('Find(>), call %1', Q));
            if Q in [0, 4] then begin
                Assert.AreEqual('1B1:06', ChangedCell(1, Q, 2), StrSubstNo('Find(=), call %1', Q));
                Assert.AreEqual('1B1:06', ChangedCell(1, Q, 4), StrSubstNo('Find(=<), call %1', Q));
            end else begin
                Assert.AreEqual('0B1:05', ChangedCell(1, Q, 2), StrSubstNo('Find(=), call %1', Q));
                Assert.AreEqual('0B1:05', ChangedCell(1, Q, 4), StrSubstNo('Find(=<), call %1', Q));
            end;
        end;
    end;

    [Test]
    procedure LockAfterRead_SourceChanged_AfterFindLast()
    var
        Q: Integer;
    begin
        for Q := 0 to 6 do
            if Q in [0, 4] then begin
                Assert.AreEqual('0D1:12', ChangedCell(3, Q, 1), StrSubstNo('Next, call %1', Q));
                Assert.AreEqual('1D1:13', ChangedCell(3, Q, 2), StrSubstNo('Find(=), call %1', Q));
                Assert.AreEqual('0D1:12', ChangedCell(3, Q, 3), StrSubstNo('Find(>), call %1', Q));
                Assert.AreEqual('1D1:13', ChangedCell(3, Q, 4), StrSubstNo('Find(=<), call %1', Q));
            end else begin
                Assert.AreEqual('1D1:13', ChangedCell(3, Q, 1), StrSubstNo('Next, call %1', Q));
                Assert.AreEqual('0D1:12', ChangedCell(3, Q, 2), StrSubstNo('Find(=), call %1', Q));
                Assert.AreEqual('1D1:13', ChangedCell(3, Q, 3), StrSubstNo('Find(>), call %1', Q));
                Assert.AreEqual('1A1:10', ChangedCell(3, Q, 4), StrSubstNo('Find(=<), call %1', Q));
            end;
    end;

    [Test]
    procedure LockAfterRead_SourceChanged_AfterGet()
    var
        Q: Integer;
    begin
        for Q := 0 to 6 do begin
            Assert.AreEqual('1B1:06', ChangedCell(4, Q, 1), StrSubstNo('Next, call %1', Q));
            Assert.AreEqual('0B1:05', ChangedCell(4, Q, 2), StrSubstNo('Find(=), call %1', Q));
            Assert.AreEqual('1B1:06', ChangedCell(4, Q, 3), StrSubstNo('Find(>), call %1', Q));
            Assert.AreEqual('0B1:05', ChangedCell(4, Q, 4), StrSubstNo('Find(=<), call %1', Q));
        end;
    end;

    [Test]
    procedure LockAfterRead_RecordRefFindSet()
    var
        Q: Integer;
    begin
        for Q := 0 to 5 do begin
            Assert.AreEqual('1C:07', RefCell(Q, 1), StrSubstNo('Next, call %1', Q));
            Assert.AreEqual('1B:05', RefCell(Q, 2), StrSubstNo('Find(=), call %1', Q));
            Assert.AreEqual('1C:07', RefCell(Q, 3), StrSubstNo('Find(>), call %1', Q));
        end;
    end;

    local procedure SeedFour()
    var
        Line: Record "RIF Line";
    begin
        Commit();
        Seed();
        Line.Get('A', 20000);
        Line.Delete();
        InsertDocument('D', 20260112D, 'C7', 40, 'q', 4.5, true, CreateDateTime(20260104D, 100000T));
        Commit();
    end;

    // Read: 1 FindFirst, 3 FindLast, 4 Get.
    local procedure ChangedCell(Read: Integer; Q: Integer; Step: Integer): Text
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
        Ret: Text;
    begin
        SeedFour();
        Line.SetCurrentKey("Document Date");
        case Read of
            1:
                Line.FindFirst();
            3:
                Line.FindLast();
            4:
                Line.Get('B', 10000);
        end;
        Header.Get(Line."Document No.");
        Header."Document Date" := Header."Document Date" + 1;
        Header.Modify();
        case Q of
            1:
                Line.LockTable();
            2:
                Line.ReadIsolation := IsolationLevel::UpdLock;
            3:
                Line.ReadIsolation := IsolationLevel::RepeatableRead;
            4:
                Line.ReadIsolation := IsolationLevel::Default;
            5:
                Line.ReadIsolation := IsolationLevel::ReadCommitted;
            6:
                SelectLatestVersion();
        end;
        case Step of
            1:
                Ret := Format(Line.Next());
            2:
                Ret := Format(Line.Find('='), 0, 2);
            3:
                Ret := Format(Line.Find('>'), 0, 2);
            4:
                Ret := Format(Line.Find('=<'), 0, 2);
        end;
        exit(Ret + Line."Document No." + Format(Line."Line No." div 10000) + ':' + Format(Line."Document Date", 0, '<Day,2>'));
    end;

    local procedure RefCell(Q: Integer; Step: Integer): Text
    var
        Line: Record "RIF Line";
        Ref: RecordRef;
        Ret: Text;
    begin
        SeedFour();
        Line.SetCurrentKey("Document Date");
        Ref.GetTable(Line);
        Ref.FindSet();
        case Q of
            1:
                Ref.LockTable();
            2:
                Ref.ReadIsolation := IsolationLevel::UpdLock;
            3:
                Ref.ReadIsolation := IsolationLevel::RepeatableRead;
            4:
                Ref.ReadIsolation := IsolationLevel::Default;
            5:
                Ref.ReadIsolation := IsolationLevel::ReadCommitted;
        end;
        case Step of
            1:
                Ret := Format(Ref.Next());
            2:
                Ret := Format(Ref.Find('='), 0, 2);
            3:
                Ret := Format(Ref.Find('>'), 0, 2);
        end;
        exit(Ret + Format(Ref.Field(Line.FieldNo("Document No.")).Value) + ':' + Format(Ref.Field(Line.FieldNo("Document Date")).Value, 0, '<Day,2>'));
    end;
}
