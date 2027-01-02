// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setcurrentkey-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); own tables 71460 and 71461, codeunit 71462 and test codeunits 71463 to 71466
// local object: the CalcFormula definitions, the field types and the two table triggers are what the tests measure.
// Probe (al-runner issue 10555): what does a record with a Lookup FlowField in its current key do while the test writes to
//   it, sorts it or hands it to another variable?
// Area:
//   (1) Order: a stored Code or Text field before and after an Integer or DateTime lookup in the key.
//   (2) Cursor: a FindSet, FindSet(true) or FindFirst loop that changes a stored key field, the field the lookup follows,
//       the lookup field itself (Validate) or a field outside the key.
//   (3) Triggers: OnValidate and OnModify of the looping record call Delete, Reset, SetCurrentKey or Next.
//   (4) SetAscending(field, false) on one field of the key, lookup or stored.
//   (5) Transfers: Copy, RecordRef.GetTable, RecordRef.Copy of a Record and of a RecordRef, RecordRef.SetTable, and
//       CopyFilters with SetView, per lookup type.
// Measured: (1) stored Code and Text fields order like a stored key. (2) Next goes to the first row after the key values
//   the record variable holds; the lookup value stays as read after Modify. Validate of the lookup field raises an error.
//   (4) only the named field is reversed. (5) key, direction, filters and row order are kept.
// BC versions: 27.5, 28.5 and 29.0 by CI

table 71460 "REC KLW Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Rank; Integer) { }
        field(3; Due; DateTime) { }
        field(4; Day; Date) { }
        field(5; Amt; Decimal) { }
        field(6; Flag; Boolean) { }
        field(7; Txt; Text[30]) { }
        field(8; Cod; Code[20]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 71461 "REC KLW Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Setup Code"; Code[10]) { }
        field(3; Grp; Integer) { }
        field(4; Seq; Integer) { }
        field(5; Written; Integer)
        {
            trigger OnValidate()
            begin
                case Written of
                    101:
                        Rec.Delete();
                    102:
                        Rec.Reset();
                    103:
                        Rec.SetCurrentKey(Grp);
                    104:
                        Rec.Next();
                end;
            end;
        }
        field(6; ModAct; Integer) { }
        field(7; SC; Code[20]) { }
        field(8; ST; Text[50]) { }
        field(10; Rank; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLW Setup".Rank where("Code" = field("Setup Code")));
            Editable = false;
        }
        field(11; Due; DateTime)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLW Setup".Due where("Code" = field("Setup Code")));
            Editable = false;
        }
        field(12; Day; Date)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLW Setup".Day where("Code" = field("Setup Code")));
            Editable = false;
        }
        field(13; Amt; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLW Setup".Amt where("Code" = field("Setup Code")));
            Editable = false;
        }
        field(14; Flag; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLW Setup".Flag where("Code" = field("Setup Code")));
            Editable = false;
        }
        field(15; Txt; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLW Setup".Txt where("Code" = field("Setup Code")));
            Editable = false;
        }
        field(16; Cod; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLW Setup".Cod where("Code" = field("Setup Code")));
            Editable = false;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    begin
        case ModAct of
            1:
                Rec.Delete();
            2:
                Rec.Reset();
            3:
                Rec.SetCurrentKey(Grp);
            4:
                Rec.Next();
        end;
    end;
}

codeunit 71462 "REC KLW Seed"
{
    procedure Setups()
    var
        S: Record "REC KLW Setup";
        L: Record "REC KLW Line";
    begin
        S.DeleteAll();
        L.DeleteAll();
        // Rank ties: S1 and S5. Due ties: S2 and S3.
        AddSetup('S1', 20, 5, 20.5, true, 'Md', 'C3');
        AddSetup('S2', 30, 3, 30, false, 'Ma', 'C1');
        AddSetup('S3', 40, 3, 40, true, 'Me', 'C5');
        AddSetup('S4', 10, 1, 10, false, 'Mb', 'C2');
        AddSetup('S5', 20, 2, 25, true, 'Mc', 'C4');
    end;

    local procedure AddSetup(SetupCode: Code[10]; Rank: Integer; DayNo: Integer; Amt: Decimal; Flag: Boolean; Txt: Text[30]; Cod: Code[20])
    var
        S: Record "REC KLW Setup";
    begin
        S."Code" := SetupCode;
        S.Rank := Rank;
        S.Day := DMY2Date(DayNo, 1, 2024);
        S.Due := CreateDateTime(S.Day, 120000T);
        S.Amt := Amt;
        S.Flag := Flag;
        S.Txt := Txt;
        S.Cod := Cod;
        S.Insert();
    end;

    procedure Lines()
    begin
        Setups();
        AddLine(1, 'S1', 2, 3);
        AddLine(2, 'S2', 1, 3);
        AddLine(3, 'S3', 2, 2);
        AddLine(4, 'S4', 1, 2);
        AddLine(5, 'S5', 2, 1);
        AddLine(6, 'S2', 2, 1);
        AddLine(7, 'S1', 1, 1);
        AddLine(8, 'S5', 1, 2);
    end;

    local procedure AddLine(Id: Integer; SetupCode: Code[10]; Grp: Integer; Seq: Integer)
    var
        L: Record "REC KLW Line";
    begin
        L.Id := Id;
        L."Setup Code" := SetupCode;
        L.Grp := Grp;
        L.Seq := Seq;
        L.Insert();
    end;

    // Stored Code and Text values with punctuation and lower case. Every line links to one of two setup rows.
    procedure Punctuation()
    var
        L: Record "REC KLW Line";
        Values: List of [Text];
        i: Integer;
    begin
        Setups();
        Values.Add('');
        Values.Add('-1');
        Values.Add('1');
        Values.Add('10');
        Values.Add('9');
        Values.Add('a');
        Values.Add('A');
        Values.Add('a-1');
        Values.Add('A_1');
        Values.Add('A.1');
        Values.Add('a1');
        Values.Add('A1');
        Values.Add('AB');
        Values.Add('ab');
        Values.Add('-A');
        Values.Add('B');
        Values.Add('b');
        Values.Add('A B');
        for i := 1 to Values.Count() do begin
            L.Init();
            L.Id := 100 + i;
            if i mod 2 = 0 then
                L."Setup Code" := 'S4'
            else
                L."Setup Code" := 'S3';
            L.SC := CopyStr(Values.Get(i), 1, MaxStrLen(L.SC));
            L.ST := CopyStr(Values.Get(i), 1, MaxStrLen(L.ST));
            L.Insert();
        end;
    end;
}

codeunit 71463 "REC KLW Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Read(Cell: Integer; Asc: Boolean) Result: Text
    var
        L: Record "REC KLW Line";
    begin
        case Cell of
            1:
                L.SetCurrentKey(SC, Rank);
            2:
                L.SetCurrentKey(ST, Rank);
            3:
                L.SetCurrentKey(SC, Due);
            4:
                L.SetCurrentKey(ST, Due);
            5:
                L.SetCurrentKey(Rank, SC);
            6:
                L.SetCurrentKey(Rank, ST);
            7:
                L.SetCurrentKey(Due, SC);
            8:
                L.SetCurrentKey(Due, ST);
        end;
        L.Ascending(Asc);
        if L.FindSet() then
            repeat
                if Cell in [1, 3, 5, 7] then
                    Result += '[' + L.SC + ']'
                else
                    Result += '[' + L.ST + ']';
            until L.Next() = 0;
    end;

    local procedure CheckOrder(Cell: Integer; Expected: Text)
    var
        Seed: Codeunit "REC KLW Seed";
    begin
        Seed.Punctuation();
        Assert.AreEqual(Expected, StrSubstNo('asc=%1 desc=%2', Read(Cell, true), Read(Cell, false)), 'order in both directions');
    end;

    [Test]
    procedure CodeBeforeIntegerLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(1, 'asc=[][1][-1][10][9][A][A][-A][A B][A.1][A_1][A1][A1][A-1][AB][AB][B][B] desc=[B][B][AB][AB][A-1][A1][A1][A_1][A.1][A B][-A][A][A][9][10][-1][1][]');
    end;

    [Test]
    procedure TextBeforeIntegerLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(2, 'asc=[][1][-1][10][9][a][A][-A][A B][A.1][A_1][a1][a-1][A1][ab][AB][b][B] desc=[B][b][AB][ab][A1][a-1][a1][A_1][A.1][A B][-A][A][a][9][10][-1][1][]');
    end;

    [Test]
    procedure CodeBeforeDateTimeLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(3, 'asc=[][1][-1][10][9][A][A][-A][A B][A.1][A_1][A1][A1][A-1][AB][AB][B][B] desc=[B][B][AB][AB][A-1][A1][A1][A_1][A.1][A B][-A][A][A][9][10][-1][1][]');
    end;

    [Test]
    procedure TextBeforeDateTimeLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(4, 'asc=[][1][-1][10][9][a][A][-A][A B][A.1][A_1][a1][a-1][A1][ab][AB][b][B] desc=[B][b][AB][ab][A1][a-1][a1][A_1][A.1][A B][-A][A][a][9][10][-1][1][]');
    end;

    [Test]
    procedure CodeAfterIntegerLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(5, 'asc=[-1][10][A][A B][A.1][A1][A-1][AB][B][][1][9][A][-A][A_1][A1][AB][B] desc=[B][AB][A1][A_1][-A][A][9][1][][B][AB][A-1][A1][A.1][A B][A][10][-1]');
    end;

    [Test]
    procedure TextAfterIntegerLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(6, 'asc=[-1][10][a][A B][A.1][a-1][A1][ab][B][][1][9][A][-A][A_1][a1][AB][b] desc=[b][AB][a1][A_1][-A][A][9][1][][B][ab][A1][a-1][A.1][A B][a][10][-1]');
    end;

    [Test]
    procedure CodeAfterDateTimeLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(7, 'asc=[-1][10][A][A B][A.1][A1][A-1][AB][B][][1][9][A][-A][A_1][A1][AB][B] desc=[B][AB][A1][A_1][-A][A][9][1][][B][AB][A-1][A1][A.1][A B][A][10][-1]');
    end;

    [Test]
    procedure TextAfterDateTimeLookup_OrdersLikeStoredKey()
    begin
        CheckOrder(8, 'asc=[-1][10][a][A B][A.1][a-1][A1][ab][B][][1][9][A][-A][A_1][a1][AB][b] desc=[b][AB][a1][A_1][-A][A][9][1][][B][ab][A1][a-1][A.1][A B][a][10][-1]');
    end;
}

// Each loop test runs the same loop after FindSet, FindSet(true) and FindFirst. The log holds, per read, the Id of the row
// and the value Next returned; "at" is the Id the variable holds after the loop.
codeunit 71464 "REC KLW Cursor Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        LogText: Text;

    local procedure DayAt(DayNo: Integer): DateTime
    begin
        exit(CreateDateTime(DMY2Date(DayNo, 1, 2024), 180000T));
    end;

    local procedure SetKey(var L: Record "REC KLW Line"; Shape: Integer)
    begin
        case Shape of
            1 .. 3:
                L.SetCurrentKey(Grp, Due);
            4:
                L.SetCurrentKey(Due, Seq);
            14:
                L.SetCurrentKey(Rank);
            16:
                L.SetCurrentKey(Day);
            17, 20 .. 23:
                L.SetCurrentKey(Amt);
            18:
                L.SetCurrentKey(Flag);
            19:
                L.SetCurrentKey(Txt);
            else
                L.SetCurrentKey(Due);
        end;
    end;

    local procedure Write(var L: Record "REC KLW Line"; Shape: Integer; Reads: Integer)
    begin
        case Shape of
            1:
                if Reads = 2 then begin
                    L.Grp := 9;
                    L.Modify(true);
                end;
            2:
                if Reads = 4 then begin
                    L.Grp := 0;
                    L.Modify(true);
                end;
            3:
                if Reads <= 8 then begin
                    L.Grp := L.Grp + 10;
                    L.Modify(true);
                end;
            4:
                if Reads <= 8 then begin
                    L.Seq := L.Seq + 10;
                    L.Modify(true);
                end;
            5:
                if Reads = 2 then begin
                    L.Validate("Setup Code", 'S1');
                    L.Modify(true);
                end;
            6:
                if Reads = 4 then begin
                    L.Validate("Setup Code", 'S4');
                    L.Modify(true);
                end;
            7:
                if Reads <= 8 then begin
                    L.Validate("Setup Code", 'S1');
                    L.Modify(true);
                end;
            8:
                if Reads = 2 then
                    L.Validate("Setup Code", 'S1');
            9:
                if Reads = 4 then
                    L.Validate("Setup Code", 'S4');
            10:
                if Reads = 2 then
                    L.Validate(Due, DayAt(4));
            11:
                if Reads = 4 then
                    L.Validate(Due, DayAt(1));
            12:
                if Reads = 2 then begin
                    L.Validate(Due, DayAt(4));
                    L.Modify(true);
                end;
            13:
                if Reads = 4 then begin
                    L.Validate(Due, DayAt(1));
                    L.Modify(true);
                end;
            14 .. 19:
                begin
                    L.Validate(Written, 1);
                    L.Modify(true);
                end;
            20, 22:
                if Reads = 2 then begin
                    L.Validate(Amt, 35);
                    if Shape = 22 then
                        L.Modify(true);
                end;
            21, 23:
                if Reads = 4 then begin
                    L.Validate(Amt, 5);
                    if Shape = 23 then
                        L.Modify(true);
                end;
            // OnValidate of the row calls Delete, Reset, SetCurrentKey, Next
            101 .. 104:
                if Reads = 2 then begin
                    L.Validate(Written, Shape);
                    LogText += '{key=' + L.CurrentKey() + ' id=' + Format(L.Id) + '} ';
                end;
            // OnModify of the row calls Delete, Reset, SetCurrentKey, Next
            201 .. 204:
                if Reads = 2 then begin
                    L.ModAct := Shape - 200;
                    L.Modify(true);
                    LogText += '{key=' + L.CurrentKey() + ' id=' + Format(L.Id) + '} ';
                end;
        end;
    end;

    local procedure Loop(Shape: Integer; ReadNo: Integer)
    var
        L: Record "REC KLW Line";
        Found: Boolean;
        Reads: Integer;
        Steps: Integer;
    begin
        SetKey(L, Shape);
        case ReadNo of
            1:
                Found := L.FindSet();
            2:
                Found := L.FindSet(true);
            3:
                Found := L.FindFirst();
        end;
        if Found then
            repeat
                Reads += 1;
                LogText += Format(L.Id);
                Write(L, Shape, Reads);
                Steps := L.Next();
                LogText += '>' + Format(Steps) + ' ';
            until (Steps = 0) or (Reads >= 20);
        LogText += 'at=' + Format(L.Id);
    end;

    local procedure CheckLoop(Shape: Integer; Expected: Text)
    var
        Seed: Codeunit "REC KLW Seed";
        ReadNo: Integer;
    begin
        for ReadNo := 1 to 3 do begin
            Seed.Lines();
            LogText := '';
            ClearLastError();
            asserterror
            begin
                Loop(Shape, ReadNo);
                Error('DONE');
            end;
            if GetLastErrorText() <> 'DONE' then
                LogText += ' ERR[' + GetLastErrorCode() + '|' + GetLastErrorText() + ']';
            Assert.AreEqual(Expected, LogText, 'read method ' + Format(ReadNo));
        end;
    end;

    [Test]
    procedure StoredKeyFieldMovesRowAhead_NextPassesTheSkippedRows()
    begin
        CheckLoop(1, '4>1 8>0 at=8');
    end;

    [Test]
    procedure StoredKeyFieldMovesRowBack_RowsAreVisitedAgain()
    begin
        CheckLoop(2, '4>1 8>1 2>1 7>1 4>1 8>1 2>1 5>1 3>1 6>1 1>0 at=1');
    end;

    [Test]
    procedure StoredKeyFieldMovesEveryRowAhead_LoopEndsAfterOneRow()
    begin
        CheckLoop(3, '4>0 at=4');
    end;

    [Test]
    procedure StoredKeyFieldAfterLookupMovesEveryRowAhead()
    begin
        CheckLoop(4, '4>1 5>1 6>1 7>0 at=7');
    end;

    [Test]
    procedure LinkFieldModifyForward_LookupValueStaysAsRead()
    begin
        CheckLoop(5, '4>1 5>1 8>1 2>1 3>1 6>1 1>1 5>1 7>0 at=7');
    end;

    [Test]
    procedure LinkFieldModifyBack_LookupValueStaysAsRead()
    begin
        CheckLoop(6, '4>1 5>1 8>1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;

    [Test]
    procedure LinkFieldModifyEveryRow_LookupValueStaysAsRead()
    begin
        CheckLoop(7, '4>1 5>1 8>1 2>1 3>1 6>1 1>1 2>1 3>1 4>1 5>1 6>1 7>1 8>0 at=8');
    end;

    [Test]
    procedure LinkFieldValidateForwardWithoutModify()
    begin
        CheckLoop(8, '4>1 5>1 8>1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;

    [Test]
    procedure LinkFieldValidateBackWithoutModify()
    begin
        CheckLoop(9, '4>1 5>1 8>1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;

    [Test]
    procedure ValidateDateTimeLookupForward_Errors()
    begin
        CheckLoop(10, '4>1 5 ERR[FlowFieldValidation|The type of the Due FlowField in the REC KLW Line table must be Decimal.]');
    end;

    [Test]
    procedure ValidateDateTimeLookupBack_Errors()
    begin
        CheckLoop(11, '4>1 5>1 8>1 2 ERR[FlowFieldValidation|The type of the Due FlowField in the REC KLW Line table must be Decimal.]');
    end;

    [Test]
    procedure ValidateDateTimeLookupForwardBeforeModify_Errors()
    begin
        CheckLoop(12, '4>1 5 ERR[FlowFieldValidation|The type of the Due FlowField in the REC KLW Line table must be Decimal.]');
    end;

    [Test]
    procedure ValidateDateTimeLookupBackBeforeModify_Errors()
    begin
        CheckLoop(13, '4>1 5>1 8>1 2 ERR[FlowFieldValidation|The type of the Due FlowField in the REC KLW Line table must be Decimal.]');
    end;

    [Test]
    procedure ValidateDecimalLookupForward_Errors()
    begin
        CheckLoop(20, '4>1 1 ERR[FlowFieldValidation|The Calculation formula for the Amt FlowField in the REC KLW Line table must start with ''Sum(...''.]');
    end;

    [Test]
    procedure ValidateDecimalLookupBack_Errors()
    begin
        CheckLoop(21, '4>1 1>1 7>1 5 ERR[FlowFieldValidation|The Calculation formula for the Amt FlowField in the REC KLW Line table must start with ''Sum(...''.]');
    end;

    [Test]
    procedure ValidateDecimalLookupForwardBeforeModify_Errors()
    begin
        CheckLoop(22, '4>1 1 ERR[FlowFieldValidation|The Calculation formula for the Amt FlowField in the REC KLW Line table must start with ''Sum(...''.]');
    end;

    [Test]
    procedure ValidateDecimalLookupBackBeforeModify_Errors()
    begin
        CheckLoop(23, '4>1 1>1 7>1 5 ERR[FlowFieldValidation|The Calculation formula for the Amt FlowField in the REC KLW Line table must start with ''Sum(...''.]');
    end;

    [Test]
    procedure IntegerLookupKey_ModifyOutsideKey()
    begin
        CheckLoop(14, '4>1 1>1 5>1 7>1 8>1 2>1 6>1 3>0 at=3');
    end;

    [Test]
    procedure DateTimeLookupKey_ModifyOutsideKey()
    begin
        CheckLoop(15, '4>1 5>1 8>1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;

    [Test]
    procedure DateLookupKey_ModifyOutsideKey()
    begin
        CheckLoop(16, '4>1 5>1 8>1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;

    [Test]
    procedure DecimalLookupKey_ModifyOutsideKey()
    begin
        CheckLoop(17, '4>1 1>1 7>1 5>1 8>1 2>1 6>1 3>0 at=3');
    end;

    [Test]
    procedure BooleanLookupKey_ModifyOutsideKey()
    begin
        CheckLoop(18, '2>1 4>1 6>1 1>1 3>1 5>1 7>1 8>0 at=8');
    end;

    [Test]
    procedure TextLookupKey_ModifyOutsideKey()
    begin
        CheckLoop(19, '2>1 6>1 4>1 5>1 8>1 1>1 7>1 3>0 at=3');
    end;

    [Test]
    procedure OnValidateDeletes_LoopGoesOn()
    begin
        CheckLoop(101, '4>1 5{key=Due id=5} >1 8>1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;

    [Test]
    procedure OnValidateResets_LoopWalksPrimaryKey()
    begin
        CheckLoop(102, '4>1 5{key=Id id=5} >1 6>1 7>1 8>0 at=8');
    end;

    [Test]
    procedure OnValidateSetsCurrentKey_LoopWalksNewKey()
    begin
        CheckLoop(103, '4>1 5{key=Grp id=5} >1 6>0 at=6');
    end;

    [Test]
    procedure OnValidateCallsNext_LoopGoesOnFromThatRow()
    begin
        CheckLoop(104, '4>1 5{key=Due id=8} >1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;

    [Test]
    procedure OnModifyDeletes_ModifyErrors()
    begin
        CheckLoop(201, '4>1 5 ERR[DB:RecordNotFound|The REC KLW Line does not exist. Identification fields and values: Id=''5'']');
    end;

    [Test]
    procedure OnModifyResets_LoopWalksPrimaryKey()
    begin
        CheckLoop(202, '4>1 5{key=Id id=5} >1 6>1 7>1 8>0 at=8');
    end;

    [Test]
    procedure OnModifySetsCurrentKey_LoopWalksNewKey()
    begin
        CheckLoop(203, '4>1 5{key=Grp id=5} >1 6>0 at=6');
    end;

    [Test]
    procedure OnModifyCallsNext_LoopGoesOnFromThatRow()
    begin
        CheckLoop(204, '4>1 5{key=Due id=8} >1 2>1 3>1 6>1 1>1 7>0 at=7');
    end;
}

codeunit 71465 "REC KLW SetAscending Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure SetKey(var L: Record "REC KLW Line"; Cell: Integer)
    begin
        case Cell of
            1:
                begin
                    L.SetCurrentKey(Rank);
                    L.SetAscending(Rank, false);
                end;
            2:
                begin
                    L.SetCurrentKey(Grp, Rank);
                    L.SetAscending(Grp, false);
                end;
            3:
                begin
                    L.SetCurrentKey(Grp, Rank);
                    L.SetAscending(Rank, false);
                end;
            4:
                begin
                    L.SetCurrentKey(Rank, Seq);
                    L.SetAscending(Rank, false);
                end;
            5:
                begin
                    L.SetCurrentKey(Rank, Seq);
                    L.SetAscending(Seq, false);
                end;
            6:
                begin
                    L.SetCurrentKey(Rank, Due);
                    L.SetAscending(Rank, false);
                end;
            7:
                begin
                    L.SetCurrentKey(Rank, Due);
                    L.SetAscending(Due, false);
                end;
        end;
    end;

    // "back" is the walk from FindLast with Next(-1).
    local procedure CheckDirection(Cell: Integer; Expected: Text)
    var
        L: Record "REC KLW Line";
        Seed: Codeunit "REC KLW Seed";
        Result: Text;
        Steps: Integer;
        Reads: Integer;
    begin
        Seed.Lines();
        SetKey(L, Cell);
        Result := 'asc=' + Format(L.Ascending()) + ' findset=';
        if L.FindSet() then
            repeat
                Result += Format(L.Id);
            until L.Next() = 0;
        L.FindFirst();
        Result += ' first=' + Format(L.Id);
        L.FindLast();
        Result += ' back=';
        repeat
            Result += Format(L.Id);
            Steps := L.Next(-1);
            Reads += 1;
        until (Steps = 0) or (Reads >= 20);
        Assert.AreEqual(Expected, Result, 'SetAscending on one field');
    end;

    [Test]
    procedure OnlyLookupField()
    begin
        CheckDirection(1, 'asc=No findset=32615784 first=3 back=48751623');
    end;

    [Test]
    procedure StoredFieldBeforeLookup_OnStored()
    begin
        CheckDirection(2, 'asc=No findset=15634782 first=1 back=28743651');
    end;

    [Test]
    procedure StoredFieldBeforeLookup_OnLookup()
    begin
        CheckDirection(3, 'asc=No findset=27843615 first=2 back=51634872');
    end;

    [Test]
    procedure StoredFieldAfterLookup_OnLookup()
    begin
        CheckDirection(4, 'asc=No findset=36257814 first=3 back=41875263');
    end;

    [Test]
    procedure StoredFieldAfterLookup_OnStored()
    begin
        CheckDirection(5, 'asc=No findset=41857263 first=4 back=36275814');
    end;

    [Test]
    procedure TwoLookups_OnFirst()
    begin
        CheckDirection(6, 'asc=No findset=32658174 first=3 back=47185623');
    end;

    [Test]
    procedure TwoLookups_OnSecond()
    begin
        CheckDirection(7, 'asc=No findset=41758263 first=4 back=36285714');
    end;
}

// The source has a lookup FlowField as current key, Ascending(false) and SetFilter(Seq, '>1'). Each test reads the target.
// Code Copy and GetTable are in KeyLookupFlowFieldCodeFilter.al.
codeunit 71466 "REC KLW Transfer Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure FieldNoOf(LookupType: Integer): Integer
    var
        L: Record "REC KLW Line";
    begin
        case LookupType of
            1:
                exit(L.FieldNo(Rank));
            2:
                exit(L.FieldNo(Due));
            3:
                exit(L.FieldNo(Day));
            4:
                exit(L.FieldNo(Amt));
            5:
                exit(L.FieldNo(Flag));
            6:
                exit(L.FieldNo(Txt));
            7:
                exit(L.FieldNo(Cod));
        end;
    end;

    local procedure Source(var L: Record "REC KLW Line"; LookupType: Integer)
    begin
        case LookupType of
            1:
                L.SetCurrentKey(Rank);
            2:
                L.SetCurrentKey(Due);
            3:
                L.SetCurrentKey(Day);
            4:
                L.SetCurrentKey(Amt);
            5:
                L.SetCurrentKey(Flag);
            6:
                L.SetCurrentKey(Txt);
            7:
                L.SetCurrentKey(Cod);
        end;
        L.Ascending(false);
        L.SetFilter(Seq, '>1');
    end;

    local procedure ReadRec(var L: Record "REC KLW Line"; LookupType: Integer) Result: Text
    var
        Ref: RecordRef;
    begin
        Result := 'cur=' + L.CurrentKey() + ' asc=' + Format(L.Ascending()) + ' flt=' + L.GetFilters() + ' rows=';
        if L.FindSet() then
            repeat
                Ref.GetTable(L);
                case LookupType of
                    1:
                        Result += Format(L.Id) + ':' + Format(L.Rank) + ' ';
                    2:
                        Result += Format(L.Id) + ':' + Format(L.Due, 0, 9) + ' ';
                    3:
                        Result += Format(L.Id) + ':' + Format(L.Day, 0, 9) + ' ';
                    4:
                        Result += Format(L.Id) + ':' + Format(L.Amt, 0, 9) + ' ';
                    5:
                        Result += Format(L.Id) + ':' + Format(L.Flag, 0, 9) + ' ';
                    6:
                        Result += Format(L.Id) + ':' + L.Txt + ' ';
                    7:
                        Result += Format(L.Id) + ':' + L.Cod + ' ';
                end;
                Ref.Close();
            until L.Next() = 0;
    end;

    local procedure ReadRef(var Ref: RecordRef; LookupType: Integer) Result: Text
    var
        IdRef: FieldRef;
        ValueRef: FieldRef;
    begin
        Result := 'cur=' + Ref.CurrentKey() + ' asc=' + Format(Ref.Ascending()) + ' flt=' + Ref.GetFilters() + ' rows=';
        if Ref.FindSet() then
            repeat
                IdRef := Ref.Field(1);
                ValueRef := Ref.Field(FieldNoOf(LookupType));
                Result += Format(IdRef.Value()) + ':' + Format(ValueRef.Value(), 0, 9) + ' ';
            until Ref.Next() = 0;
    end;

    // Route: 1 Copy, 2 GetTable, 3 RecordRef.Copy(Record), 4 RecordRef.Copy(RecordRef), 5 SetTable, 6 CopyFilters and SetView.
    local procedure CheckTransfer(LookupType: Integer; Route: Integer; Expected: Text)
    var
        L: Record "REC KLW Line";
        L2: Record "REC KLW Line";
        Ref: RecordRef;
        Ref2: RecordRef;
        Seed: Codeunit "REC KLW Seed";
        Result: Text;
    begin
        Seed.Lines();
        Source(L, LookupType);
        case Route of
            1:
                begin
                    L2.Copy(L);
                    Result := ReadRec(L2, LookupType);
                end;
            2:
                begin
                    Ref.GetTable(L);
                    Result := ReadRef(Ref, LookupType);
                end;
            3:
                begin
                    Ref.Open(Database::"REC KLW Line");
                    Ref.Copy(L);
                    Result := ReadRef(Ref, LookupType);
                end;
            4:
                begin
                    Ref.GetTable(L);
                    Ref2.Open(Database::"REC KLW Line");
                    Ref2.Copy(Ref);
                    Result := ReadRef(Ref2, LookupType);
                end;
            5:
                begin
                    Ref.GetTable(L);
                    Ref.SetTable(L2);
                    Result := ReadRec(L2, LookupType);
                end;
            6:
                begin
                    L2.CopyFilters(L);
                    L2.SetView(L.GetView());
                    Result := ReadRec(L2, LookupType) + ' view=' + L.GetView();
                end;
        end;
        Assert.AreEqual(Expected, Result, 'transfer route ' + Format(Route));
    end;

    local procedure IntegerRows(): Text
    begin
        exit('cur=Rank asc=No flt=Seq: >1 rows=3:40 2:30 8:20 1:20 4:10 ');
    end;

    local procedure DateTimeRows(): Text
    begin
        exit('cur=Due asc=No flt=Seq: >1 rows=1:2024-01-05T12:00:00Z 3:2024-01-03T12:00:00Z 2:2024-01-03T12:00:00Z 8:2024-01-02T12:00:00Z 4:2024-01-01T12:00:00Z ');
    end;

    local procedure DateRows(): Text
    begin
        exit('cur=Day asc=No flt=Seq: >1 rows=1:2024-01-05 3:2024-01-03 2:2024-01-03 8:2024-01-02 4:2024-01-01 ');
    end;

    local procedure DecimalRows(): Text
    begin
        exit('cur=Amt asc=No flt=Seq: >1 rows=3:40 2:30 8:25 1:20.5 4:10 ');
    end;

    local procedure BooleanRows(): Text
    begin
        exit('cur=Flag asc=No flt=Seq: >1 rows=8:true 3:true 1:true 4:false 2:false ');
    end;

    local procedure TextRows(): Text
    begin
        exit('cur=Txt asc=No flt=Seq: >1 rows=3:Me 1:Md 8:Mc 4:Mb 2:Ma ');
    end;

    local procedure CodeRows(): Text
    begin
        exit('cur=Cod asc=No flt=Seq: >1 rows=3:C5 8:C4 1:C3 4:C2 2:C1 ');
    end;

    [Test]
    procedure IntegerLookup_Copy()
    begin
        CheckTransfer(1, 1, IntegerRows());
    end;

    [Test]
    procedure IntegerLookup_GetTable()
    begin
        CheckTransfer(1, 2, IntegerRows());
    end;

    [Test]
    procedure IntegerLookup_RecordRefCopyRecord()
    begin
        CheckTransfer(1, 3, IntegerRows());
    end;

    [Test]
    procedure IntegerLookup_RecordRefCopyRecordRef()
    begin
        CheckTransfer(1, 4, IntegerRows());
    end;

    [Test]
    procedure IntegerLookup_SetTable()
    begin
        CheckTransfer(1, 5, IntegerRows());
    end;

    [Test]
    procedure IntegerLookup_CopyFiltersSetView()
    begin
        CheckTransfer(1, 6, IntegerRows() + ' view=VERSION(1) SORTING(Rank) ORDER(Descending) WHERE(Seq=FILTER(>1))');
    end;

    [Test]
    procedure DateTimeLookup_Copy()
    begin
        CheckTransfer(2, 1, DateTimeRows());
    end;

    [Test]
    procedure DateTimeLookup_GetTable()
    begin
        CheckTransfer(2, 2, DateTimeRows());
    end;

    [Test]
    procedure DateTimeLookup_RecordRefCopyRecord()
    begin
        CheckTransfer(2, 3, DateTimeRows());
    end;

    [Test]
    procedure DateTimeLookup_RecordRefCopyRecordRef()
    begin
        CheckTransfer(2, 4, DateTimeRows());
    end;

    [Test]
    procedure DateTimeLookup_SetTable()
    begin
        CheckTransfer(2, 5, DateTimeRows());
    end;

    [Test]
    procedure DateTimeLookup_CopyFiltersSetView()
    begin
        CheckTransfer(2, 6, DateTimeRows() + ' view=VERSION(1) SORTING(Due) ORDER(Descending) WHERE(Seq=FILTER(>1))');
    end;

    [Test]
    procedure DateLookup_Copy()
    begin
        CheckTransfer(3, 1, DateRows());
    end;

    [Test]
    procedure DateLookup_GetTable()
    begin
        CheckTransfer(3, 2, DateRows());
    end;

    [Test]
    procedure DateLookup_RecordRefCopyRecord()
    begin
        CheckTransfer(3, 3, DateRows());
    end;

    [Test]
    procedure DateLookup_RecordRefCopyRecordRef()
    begin
        CheckTransfer(3, 4, DateRows());
    end;

    [Test]
    procedure DateLookup_SetTable()
    begin
        CheckTransfer(3, 5, DateRows());
    end;

    [Test]
    procedure DateLookup_CopyFiltersSetView()
    begin
        CheckTransfer(3, 6, DateRows() + ' view=VERSION(1) SORTING(Day) ORDER(Descending) WHERE(Seq=FILTER(>1))');
    end;

    [Test]
    procedure DecimalLookup_Copy()
    begin
        CheckTransfer(4, 1, DecimalRows());
    end;

    [Test]
    procedure DecimalLookup_GetTable()
    begin
        CheckTransfer(4, 2, DecimalRows());
    end;

    [Test]
    procedure DecimalLookup_RecordRefCopyRecord()
    begin
        CheckTransfer(4, 3, DecimalRows());
    end;

    [Test]
    procedure DecimalLookup_RecordRefCopyRecordRef()
    begin
        CheckTransfer(4, 4, DecimalRows());
    end;

    [Test]
    procedure DecimalLookup_SetTable()
    begin
        CheckTransfer(4, 5, DecimalRows());
    end;

    [Test]
    procedure DecimalLookup_CopyFiltersSetView()
    begin
        CheckTransfer(4, 6, DecimalRows() + ' view=VERSION(1) SORTING(Amt) ORDER(Descending) WHERE(Seq=FILTER(>1))');
    end;

    [Test]
    procedure BooleanLookup_Copy()
    begin
        CheckTransfer(5, 1, BooleanRows());
    end;

    [Test]
    procedure BooleanLookup_GetTable()
    begin
        CheckTransfer(5, 2, BooleanRows());
    end;

    [Test]
    procedure BooleanLookup_RecordRefCopyRecord()
    begin
        CheckTransfer(5, 3, BooleanRows());
    end;

    [Test]
    procedure BooleanLookup_RecordRefCopyRecordRef()
    begin
        CheckTransfer(5, 4, BooleanRows());
    end;

    [Test]
    procedure BooleanLookup_SetTable()
    begin
        CheckTransfer(5, 5, BooleanRows());
    end;

    [Test]
    procedure BooleanLookup_CopyFiltersSetView()
    begin
        CheckTransfer(5, 6, BooleanRows() + ' view=VERSION(1) SORTING(Flag) ORDER(Descending) WHERE(Seq=FILTER(>1))');
    end;

    [Test]
    procedure TextLookup_Copy()
    begin
        CheckTransfer(6, 1, TextRows());
    end;

    [Test]
    procedure TextLookup_GetTable()
    begin
        CheckTransfer(6, 2, TextRows());
    end;

    [Test]
    procedure TextLookup_RecordRefCopyRecord()
    begin
        CheckTransfer(6, 3, TextRows());
    end;

    [Test]
    procedure TextLookup_RecordRefCopyRecordRef()
    begin
        CheckTransfer(6, 4, TextRows());
    end;

    [Test]
    procedure TextLookup_SetTable()
    begin
        CheckTransfer(6, 5, TextRows());
    end;

    [Test]
    procedure TextLookup_CopyFiltersSetView()
    begin
        CheckTransfer(6, 6, TextRows() + ' view=VERSION(1) SORTING(Txt) ORDER(Descending) WHERE(Seq=FILTER(>1))');
    end;

    [Test]
    procedure CodeLookup_RecordRefCopyRecord()
    begin
        CheckTransfer(7, 3, CodeRows());
    end;

    [Test]
    procedure CodeLookup_RecordRefCopyRecordRef()
    begin
        CheckTransfer(7, 4, CodeRows());
    end;

    [Test]
    procedure CodeLookup_SetTable()
    begin
        CheckTransfer(7, 5, CodeRows());
    end;

    [Test]
    procedure CodeLookup_CopyFiltersSetView()
    begin
        CheckTransfer(7, 6, CodeRows() + ' view=VERSION(1) SORTING(Cod) ORDER(Descending) WHERE(Seq=FILTER(>1))');
    end;
}
