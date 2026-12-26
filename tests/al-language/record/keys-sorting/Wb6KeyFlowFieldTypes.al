// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160).
// Probe (an outside suite, issue 6924): the row order when the current key holds a FlowField: lookups of every sortable type, min and
// max of several types, a FlowField after a stored field, two FlowFields, temporary records, and stored fields of the same types.
// BC versions: 27, 28, 29

enum 70000 "WB6 Kind"
{
    value(0; Zed) { }
    value(1; Mid) { }
    value(2; Alpha) { }
}

table 70016 "WB6 Setup"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; FCode; Code[10]) { }
        field(3; FOption; Option) { OptionMembers = Zed,Mid,Alpha; }
        field(4; FEnum; Enum "WB6 Kind") { }
        field(5; FDateTime; DateTime) { }
        field(6; FTime; Time) { }
        field(7; FBig; BigInteger) { }
        field(8; FDur; Duration) { }
        field(9; FGuid; Guid) { }
        field(10; FFormula; DateFormula) { }
        field(11; FRecId; RecordId) { }
        field(12; FInt; Integer) { }
        field(13; FDec; Decimal) { }
        field(14; FText; Text[20]) { }
        field(30; FBool; Boolean) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 70017 "WB6 Amt"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Row Id"; Integer) { }
        field(3; AInt; Integer) { }
        field(4; ABig; BigInteger) { }
        field(5; ADate; Date) { }
        field(6; ADateTime; DateTime) { }
        field(7; ATime; Time) { }
        field(8; ADur; Duration) { }
        field(9; ADec; Decimal) { }
        field(10; ACode; Code[10]) { }
        field(11; AOption; Option) { OptionMembers = Zed,Mid,Alpha; }
        field(12; AText; Text[10]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 70020 "WB6 Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Setup Code"; Code[10]) { }
        field(3; Grp; Integer) { }
        field(10; LCode; Code[10]) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FCode where("Code" = field("Setup Code"))); }
        field(11; LOption; Option) { OptionMembers = Zed,Mid,Alpha; FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FOption where("Code" = field("Setup Code"))); }
        field(12; LEnum; Enum "WB6 Kind") { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FEnum where("Code" = field("Setup Code"))); }
        field(13; LDateTime; DateTime) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FDateTime where("Code" = field("Setup Code"))); }
        field(14; LTime; Time) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FTime where("Code" = field("Setup Code"))); }
        field(15; LBig; BigInteger) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FBig where("Code" = field("Setup Code"))); }
        field(16; LDur; Duration) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FDur where("Code" = field("Setup Code"))); }
        field(17; LGuid; Guid) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FGuid where("Code" = field("Setup Code"))); }
        field(18; LFormula; DateFormula) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FFormula where("Code" = field("Setup Code"))); }
        field(19; LRecId; RecordId) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FRecId where("Code" = field("Setup Code"))); }
        field(20; LInt; Integer) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FInt where("Code" = field("Setup Code"))); }
        field(21; LDec; Decimal) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FDec where("Code" = field("Setup Code"))); }
        field(22; LText; Text[20]) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FText where("Code" = field("Setup Code"))); }
        field(30; MinInt; Integer) { FieldClass = FlowField; CalcFormula = min("WB6 Amt".AInt where("Row Id" = field(Id))); }
        field(31; MaxInt; Integer) { FieldClass = FlowField; CalcFormula = max("WB6 Amt".AInt where("Row Id" = field(Id))); }
        field(32; AvgInt; Decimal) { FieldClass = FlowField; CalcFormula = average("WB6 Amt".AInt where("Row Id" = field(Id))); }
        field(33; MinBig; BigInteger) { FieldClass = FlowField; CalcFormula = min("WB6 Amt".ABig where("Row Id" = field(Id))); }
        field(34; MaxDate; Date) { FieldClass = FlowField; CalcFormula = max("WB6 Amt".ADate where("Row Id" = field(Id))); }
        field(35; MinDateTime; DateTime) { FieldClass = FlowField; CalcFormula = min("WB6 Amt".ADateTime where("Row Id" = field(Id))); }
        field(36; MaxTime; Time) { FieldClass = FlowField; CalcFormula = max("WB6 Amt".ATime where("Row Id" = field(Id))); }
        field(37; MinDur; Duration) { FieldClass = FlowField; CalcFormula = min("WB6 Amt".ADur where("Row Id" = field(Id))); }
        field(38; MaxCode; Code[10]) { FieldClass = FlowField; CalcFormula = max("WB6 Amt".ACode where("Row Id" = field(Id))); }
        field(39; MinOption; Option) { OptionMembers = Zed,Mid,Alpha; FieldClass = FlowField; CalcFormula = min("WB6 Amt".AOption where("Row Id" = field(Id))); }
        field(40; SumDec; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Amt".ADec where("Row Id" = field(Id))); }
        field(41; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("WB6 Amt" where("Row Id" = field(Id))); }
        field(42; Has; Boolean) { FieldClass = FlowField; CalcFormula = exist("WB6 Amt" where("Row Id" = field(Id))); }
        field(43; MinText; Text[10]) { FieldClass = FlowField; CalcFormula = min("WB6 Amt".AText where("Row Id" = field(Id))); }
        field(45; NegLook; Decimal) { FieldClass = FlowField; CalcFormula = - lookup("WB6 Setup".FDec where("Code" = field("Setup Code"))); }
        field(46; LBool; Boolean) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FBool where("Code" = field("Setup Code"))); }
        field(44; NegSum; Decimal) { FieldClass = FlowField; CalcFormula = - sum("WB6 Amt".ADec where("Row Id" = field(Id))); }
        field(47; NegLInt; Integer) { FieldClass = FlowField; CalcFormula = - lookup("WB6 Setup".FInt where("Code" = field("Setup Code"))); }
        field(61; NegCnt; Integer) { FieldClass = FlowField; CalcFormula = - count("WB6 Amt" where("Row Id" = field(Id))); }
        field(62; NotHas; Boolean) { FieldClass = FlowField; CalcFormula = - exist("WB6 Amt" where("Row Id" = field(Id))); }
        field(63; NegAvg; Decimal) { FieldClass = FlowField; CalcFormula = - average("WB6 Amt".AInt where("Row Id" = field(Id))); }
        field(64; NegMin; Integer) { FieldClass = FlowField; CalcFormula = - min("WB6 Amt".AInt where("Row Id" = field(Id))); }
        field(65; NegMax; Integer) { FieldClass = FlowField; CalcFormula = - max("WB6 Amt".AInt where("Row Id" = field(Id))); }
        field(50; SCode; Code[10]) { }
        field(51; SOption; Option) { OptionMembers = Zed,Mid,Alpha; }
        field(52; SGuid; Guid) { }
        field(53; SFormula; DateFormula) { }
        field(54; SRecId; RecordId) { }
        field(55; SBig; BigInteger) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 70021 "WB6 Temp Row"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Setup Code"; Code[10]) { }
        field(22; LText; Text[20]) { FieldClass = FlowField; CalcFormula = lookup("WB6 Setup".FText where("Code" = field("Setup Code"))); }
        field(40; SumDec; Decimal) { FieldClass = FlowField; CalcFormula = sum("WB6 Amt".ADec where("Row Id" = field(Id))); }
        field(41; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("WB6 Amt" where("Row Id" = field(Id))); }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 70066 "WB6 Temp Row Page"
{
    PageType = Card;
    SourceTable = "WB6 Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(Result; Result) { ApplicationArea = All; }
        }
    }

    var
        Result: Text;

    trigger OnOpenPage()
    var
        P: Record "WB6 Row";
        Ok: Boolean;
    begin
        if P.FindSet() then
            repeat
                Rec := P;
                Rec.Insert();
            until P.Next() = 0;
        Ok := Rec.SetCurrentKey(SumDec);
        Result := Format(Ok, 0, 9) + ' ' + Rec.CurrentKey();
        asserterror begin
            Rec.SetCurrentKey(SumDec);
            Error('NOERR %1', Rec.CurrentKey());
        end;
        Result += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
    end;
}

page 70067 "WB6 View Row Page"
{
    PageType = Card;
    SourceTable = "WB6 Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(SumDec);

    layout
    {
        area(Content)
        {
            field(Result; Result) { ApplicationArea = All; }
        }
    }

    var
        Result: Text;

    trigger OnOpenPage()
    var
        P: Record "WB6 Row";
    begin
        if P.FindSet() then
            repeat
                Rec := P;
                Rec.Insert();
            until P.Next() = 0;
    end;
}

codeunit 70100 "WB6 Key FlowField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(var P: Record "WB6 Row")
    var
        S: Record "WB6 Setup";
        A: Record "WB6 Amt";
    begin
        S.DeleteAll();
        A.DeleteAll();
        P.DeleteAll();
        AddSetup('A', '2', 1, 20260601D, 120000T, 50, 60000, '{00000001-0000-0000-0000-000000000002}', '<1M>', 2);
        AddSetup('B', '9', 2, 20261201D, 230000T, 6000000000L, 90000, '{00000002-0000-0000-0000-000000000003}', '<2D>', 3);
        AddSetup('C', '10', 0, 20260101D, 010000T, -7, 1000, '{00000003-0000-0000-0000-000000000001}', '<1Y>', 1);
        AddRow(1, 'A', 2);
        AddRow(2, 'B', 1);
        AddRow(3, 'C', 2);
        AddRow(4, 'A', 1);
        AddRow(5, 'ZZ', 2);
        // row 1: two children, row 2: one, row 3: three, row 4: none, row 5: one blank child
        AddAmt(1, 1, 5, 500, 20260301D, 080000T, 3000, 1, '2', 1, 'b');
        AddAmt(2, 1, 40, 4000, 20260901D, 200000T, 9000, 2, '9', 2, 'd');
        AddAmt(3, 2, 20, 2000, 20260501D, 100000T, 5000, 3, '10', 2, 'c');
        AddAmt(4, 3, 30, -3000, 20260201D, 230000T, 1000, -4, '5', 0, 'a');
        AddAmt(5, 3, 1, 100, 20261101D, 010000T, 8000, 5, '7', 1, 'e');
        AddAmt(6, 3, 15, 1500, 20260701D, 120000T, 2000, 6, '1', 2, 'f');
        AddAmt(7, 5, 0, 0, 0D, 0T, 0, 0, '', 0, '');
    end;

    local procedure AddSetup(SetupCode: Code[10]; C: Code[10]; O: Integer; D: Date; T: Time; B: BigInteger; Dur: Integer; G: Text; F: Text; N: Integer)
    var
        S: Record "WB6 Setup";
        Other: Record "WB6 Setup";
    begin
        S.Init();
        S."Code" := SetupCode;
        S.FCode := C;
        S.FOption := O;
        S.FEnum := Enum::"WB6 Kind".FromInteger(O);
        S.FDateTime := CreateDateTime(D, 120000T);
        S.FTime := T;
        S.FBig := B;
        S.FDur := Dur;
        Evaluate(S.FGuid, G);
        Evaluate(S.FFormula, F);
        Other."Code" := C;
        S.FRecId := Other.RecordId();
        S.FInt := N;
        S.FDec := N + 0.5;
        S.FText := C;
        S.Insert();
    end;

    local procedure AddRow(Id: Integer; SetupCode: Code[10]; Grp: Integer)
    var
        P: Record "WB6 Row";
    begin
        P.Id := Id;
        P."Setup Code" := SetupCode;
        P.Grp := Grp;
        P.Insert();
    end;

    local procedure AddAmt(EntryNo: Integer; RowId: Integer; I: Integer; B: BigInteger; D: Date; T: Time; Dur: Integer; Dec: Decimal; C: Code[10]; O: Integer; X: Text[10])
    var
        A: Record "WB6 Amt";
    begin
        A."Entry No." := EntryNo;
        A."Row Id" := RowId;
        A.AInt := I;
        A.ABig := B;
        A.ADate := D;
        if D <> 0D then
            A.ADateTime := CreateDateTime(D, T);
        A.ATime := T;
        A.ADur := Dur;
        A.ADec := Dec;
        A.ACode := C;
        A.AOption := O;
        A.AText := X;
        A.Insert();
    end;

    [TryFunction]
    local procedure TryOrder(var P: Record "WB6 Row"; var T: Text)
    begin
        T := '';
        if P.FindSet() then
            repeat
                T += Format(P.Id);
            until P.Next() = 0;
    end;

    local procedure Order(var P: Record "WB6 Row") T: Text
    begin
        if not TryOrder(P, T) then begin
            T := 'ERR ' + GetLastErrorText();
            ClearLastError();
        end;
    end;

    local procedure Ends(var P: Record "WB6 Row") T: Text
    var
        Q: Record "WB6 Row";
    begin
        Q.Copy(P);
        if Q.FindFirst() then
            T := 'f' + Format(Q.Id);
        if Q.FindLast() then begin
            T += ' l' + Format(Q.Id) + ' back=' + Format(Q.Id);
            while Q.Next(-1) <> 0 do
                T += Format(Q.Id);
        end;
    end;

    local procedure Rec(Name: Text; Answer: Boolean; var P: Record "WB6 Row")
    begin
        Observer.Observe(Name, Format(Answer, 0, 9) + ' ' + P.CurrentKey() + ' asc=' + Order(P));
    end;

    // ---- lookup FlowField first, one per value type ----
    [Test]
    procedure Lookup_Code()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LCode), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LCode, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LCode asc=53142');
        Observer.Expect('ends', 'f5 l2 back=24135');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Option()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LOption), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LOption, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LOption asc=35142');
        Observer.Expect('ends', 'f3 l2 back=24153');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Enum()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LEnum), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LEnum, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LEnum asc=35142');
        Observer.Expect('ends', 'f3 l2 back=24153');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_DateTime()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LDateTime), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LDateTime, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LDateTime asc=53142');
        Observer.Expect('ends', 'f5 l2 back=24135');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Time()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LTime), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LTime, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LTime asc=53142');
        Observer.Expect('ends', 'f5 l2 back=24135');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_BigInteger()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LBig), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LBig, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LBig asc=35142');
        Observer.Expect('ends', 'f3 l2 back=24153');
        Observer.Expect('desc', '21453 f2 l3 back=35412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Duration()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LDur), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LDur, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LDur asc=53142');
        Observer.Expect('ends', 'f5 l2 back=24135');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Guid()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LGuid), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LGuid, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LGuid asc=53142');
        Observer.Expect('ends', 'f5 l2 back=24135');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_DateFormula()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LFormula), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LFormula, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LFormula asc=51432');
        Observer.Expect('ends', 'f5 l2 back=23415');
        Observer.Expect('desc', '23145 f2 l5 back=54132');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_RecordId()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LRecId), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LRecId, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LRecId asc=51423');
        Observer.Expect('ends', 'f5 l3 back=32415');
        Observer.Expect('desc', '32145 f3 l5 back=54123');
        Observer.Verify();
    end;

    // ---- aggregate FlowFields first ----
    [Test]
    procedure Min_Integer()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MinInt), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MinInt, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MinInt asc=45312');
        Observer.Expect('ends', 'f4 l2 back=21354');
        Observer.Expect('desc', '21345 f2 l5 back=54312');
        Observer.Verify();
    end;

    [Test]
    procedure Max_Integer()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MaxInt), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MaxInt, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MaxInt asc=45231');
        Observer.Expect('ends', 'f4 l1 back=13254');
        Observer.Expect('desc', '13245 f1 l5 back=54231');
        Observer.Verify();
    end;

    [Test]
    procedure Min_BigInteger()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MinBig), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MinBig, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MinBig asc=34512');
        Observer.Expect('ends', 'f3 l2 back=21543');
        Observer.Expect('desc', '21453 f2 l3 back=35412');
        Observer.Verify();
    end;

    [Test]
    procedure Max_Date()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MaxDate), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MaxDate, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MaxDate asc=45213');
        Observer.Expect('ends', 'f4 l3 back=31254');
        Observer.Expect('desc', '31245 f3 l5 back=54213');
        Observer.Verify();
    end;

    [Test]
    procedure Min_DateTime()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MinDateTime), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MinDateTime, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MinDateTime asc=45312');
        Observer.Expect('ends', 'f4 l2 back=21354');
        Observer.Expect('desc', '21345 f2 l5 back=54312');
        Observer.Verify();
    end;

    [Test]
    procedure Max_Time()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MaxTime), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MaxTime, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MaxTime asc=45213');
        Observer.Expect('ends', 'f4 l3 back=31254');
        Observer.Expect('desc', '31245 f3 l5 back=54213');
        Observer.Verify();
    end;

    [Test]
    procedure Min_Duration()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MinDur), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MinDur, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MinDur asc=45312');
        Observer.Expect('ends', 'f4 l2 back=21354');
        Observer.Expect('desc', '21345 f2 l5 back=54312');
        Observer.Verify();
    end;

    [Test]
    procedure Max_Code()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MaxCode), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MaxCode, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MaxCode asc=45231');
        Observer.Expect('ends', 'f4 l1 back=13254');
        Observer.Expect('desc', '13245 f1 l5 back=54231');
        Observer.Verify();
    end;

    [Test]
    procedure Min_Option()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MinOption), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MinOption, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MinOption asc=34512');
        Observer.Expect('ends', 'f3 l2 back=21543');
        Observer.Expect('desc', '21345 f2 l5 back=54312');
        Observer.Verify();
    end;

    [Test]
    procedure Min_Text()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(MinText), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(MinText, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true MinText asc=45312');
        Observer.Expect('ends', 'f4 l2 back=21354');
        Observer.Expect('desc', '21345 f2 l5 back=54312');
        Observer.Verify();
    end;

    // ---- a stored field first, a FlowField after it ----
    [Test]
    procedure Mixed_Grp_IntegerLookup()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, LInt), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LInt, false);
        Observer.Observe('flow desc', Order(P) + ' ' + Ends(P));
        P.SetAscending(LInt, true);
        P.SetAscending(Grp, false);
        Observer.Observe('grp desc', Order(P));
        P.SetAscending(Grp, true);
        P.Ascending(false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Grp,LInt asc=42531');
        Observer.Expect('ends', 'f4 l1 back=13524');
        Observer.Expect('flow desc', '24135 f2 l5 back=53142');
        Observer.Expect('grp desc', '53142');
        Observer.Expect('desc', '13524 f1 l4 back=42531');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Grp_DateTimeLookup()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, LDateTime), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LDateTime, false);
        Observer.Observe('flow desc', Order(P) + ' ' + Ends(P));
        P.SetAscending(LDateTime, true);
        P.SetAscending(Grp, false);
        Observer.Observe('grp desc', Order(P));
        P.SetAscending(Grp, true);
        P.Ascending(false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Grp,LDateTime asc=42531');
        Observer.Expect('ends', 'f4 l1 back=13524');
        Observer.Expect('flow desc', '24135 f2 l5 back=53142');
        Observer.Expect('grp desc', '53142');
        Observer.Expect('desc', '13524 f1 l4 back=42531');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Grp_Sum()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, SumDec), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(SumDec, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Grp,SumDec asc=42513');
        Observer.Expect('ends', 'f4 l3 back=31524');
        Observer.Expect('desc', '24315 f2 l5 back=51342');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Grp_Count()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, Cnt), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(Cnt, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Grp,Cnt asc=42513');
        Observer.Expect('ends', 'f4 l3 back=31524');
        Observer.Expect('desc', '24315 f2 l5 back=51342');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Grp_Exist()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, Has), P);
        P.SetAscending(Has, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Grp,Has asc=42135');
        Observer.Expect('desc', '24135 f2 l5 back=53142');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Grp_TextLookup()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, LText), P);
        P.SetAscending(LText, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Grp,LText asc=42531');
        Observer.Expect('desc', '24135 f2 l5 back=53142');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFlow_IntegerLookup_DateTimeLookup()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(LInt, LDateTime), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(LDateTime, false);
        Observer.Observe('second desc', Order(P));
        P.SetAscending(LDateTime, true);
        P.SetAscending(LInt, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true LInt,LDateTime asc=53142');
        Observer.Expect('ends', 'f5 l2 back=24135');
        Observer.Expect('second desc', '53142');
        Observer.Expect('desc', '21435 f2 l5 back=53412');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFlow_Exist_Sum()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Has, SumDec), P);
        Observer.Observe('ends', Ends(P));
        P.SetAscending(SumDec, false);
        Observer.Observe('second desc', Order(P));
        P.Ascending(false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Has,SumDec asc=45123');
        Observer.Expect('ends', 'f4 l3 back=32154');
        Observer.Expect('second desc', '43125');
        Observer.Expect('desc', '32154 f3 l4 back=45123');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Grp_Lookup_StoredPrimaryKey()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, LInt, "Setup Code"), P);
        P.SetAscending(LInt, false);
        Observer.Observe('desc', Order(P) + ' ' + Ends(P));
        Observer.Expect('k', 'true Grp,LInt,Setup Code asc=42531');
        Observer.Expect('desc', '24135 f2 l5 back=53142');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Three_Grp_Has_Sum()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        Rec('k', P.SetCurrentKey(Grp, Has, SumDec), P);
        Observer.Observe('ends', Ends(P));
        Observer.Expect('k', 'true Grp,Has,SumDec asc=42513');
        Observer.Expect('ends', 'f4 l3 back=31524');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Grp_IntegerLookup_FilterAutoCalc()
    var
        P: Record "WB6 Row";
        T: Text;
    begin
        Initialize(P);
        P.SetCurrentKey(Grp, LInt);
        P.SetFilter(LInt, '>0');
        Observer.Observe('flow filter', Order(P) + ' ' + Ends(P) + ' count=' + Format(P.Count()));
        P.SetRange(LInt);
        P.SetRange(Grp, 2);
        Observer.Observe('grp filter', Order(P));
        P.Reset();
        P.SetCurrentKey(Grp, LInt);
        P.SetAutoCalcFields(LInt);
        if P.FindSet() then
            repeat
                T += Format(P.Id) + ':' + Format(P.LInt) + ' ';
            until P.Next() = 0;
        Observer.Observe('auto', T);
        P.SetAutoCalcFields();
        P.FindFirst();
        Observer.Observe('no calc value', Format(P.LInt));
        Observer.Expect('flow filter', '4231 f4 l1 back=1324 count=4');
        Observer.Expect('grp filter', '531');
        Observer.Expect('auto', '4:2 2:3 5:0 3:1 1:2 ');
        Observer.Expect('no calc value', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_DateTime_FilterAutoCalc()
    var
        P: Record "WB6 Row";
        T: Text;
    begin
        Initialize(P);
        P.SetCurrentKey(LDateTime);
        P.SetFilter(LDateTime, '>%1', CreateDateTime(20260101D, 120000T));
        Observer.Observe('flow filter', Order(P) + ' ' + Ends(P));
        P.SetRange(LDateTime);
        P.SetAutoCalcFields(LDateTime);
        if P.FindSet() then
            repeat
                T += Format(P.Id) + ':' + Format(P.LDateTime, 0, 9) + ' ';
            until P.Next() = 0;
        Observer.Observe('auto', T);
        P.SetAutoCalcFields();
        P.FindFirst();
        Observer.Observe('no calc value', Format(P.LDateTime, 0, 9));
        Observer.Expect('flow filter', '142 f1 l2 back=241');
        Observer.Expect('auto', '5: 3:2026-01-01T12:00:00Z 1:2026-06-01T12:00:00Z 4:2026-06-01T12:00:00Z 2:2026-12-01T12:00:00Z ');
        Observer.Expect('no calc value', '');
        Observer.Verify();
    end;

    [Test]
    procedure Stored_SameTypes_Order()
    var
        P: Record "WB6 Row";
        S: Record "WB6 Setup";
    begin
        Initialize(P);
        P.FindSet();
        repeat
            if S.Get(P."Setup Code") then begin
                P.SCode := S.FCode;
                P.SOption := S.FOption;
                P.SGuid := S.FGuid;
                P.SFormula := S.FFormula;
                P.SRecId := S.FRecId;
                P.SBig := S.FBig;
                P.Modify();
            end;
        until P.Next() = 0;
        P.SetCurrentKey(SCode);
        Observer.Observe('code', Order(P));
        P.SetCurrentKey(SOption);
        Observer.Observe('option', Order(P));
        P.SetCurrentKey(SGuid);
        Observer.Observe('guid', Order(P));
        P.SetCurrentKey(SFormula);
        Observer.Observe('formula', Order(P));
        P.SetCurrentKey(SRecId);
        Observer.Observe('recid', Order(P));
        P.SetCurrentKey(SBig);
        Observer.Observe('big', Order(P));
        Observer.Expect('code', '53142');
        Observer.Expect('option', '35142');
        Observer.Expect('guid', '53142');
        Observer.Expect('formula', '51432');
        Observer.Expect('recid', '51423');
        Observer.Expect('big', '35142');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AscendingFalseAfterSetAscending()
    var
        P: Record "WB6 Row";
    begin
        Initialize(P);
        P.SetCurrentKey(Grp, LInt);
        P.SetAscending(LInt, false);
        P.Ascending(false);
        Observer.Observe('order', Order(P) + ' asc=' + Format(P.Ascending(), 0, 9) + ' grp=' + Format(P.GetAscending(Grp), 0, 9) + ' flow=' + Format(P.GetAscending(LInt), 0, 9));
        Observer.Expect('order', '13524 asc=false grp=false flow=false');
        Observer.Verify();
    end;

    local procedure CopyToTemp(var P: Record "WB6 Row"; var Tmp: Record "WB6 Row" temporary)
    begin
        P.Reset();
        P.FindSet();
        repeat
            Tmp := P;
            Tmp.Insert();
        until P.Next() = 0;
    end;

    [Test]
    procedure Temporary_Aggregates_AnswerUsed()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(SumDec);
        Rec('sum', Ok, Tmp);
        Ok := Tmp.SetCurrentKey(Cnt);
        Rec('count', Ok, Tmp);
        Ok := Tmp.SetCurrentKey(Has);
        Rec('exist', Ok, Tmp);
        Observer.Expect('sum', 'false Id asc=12345');
        Observer.Expect('count', 'false Id asc=12345');
        Observer.Expect('exist', 'false Id asc=12345');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Sum_Statement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetCurrentKey(SumDec);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.ObserveError('sum');
        Observer.Expect('sum|text', 'Sorting cannot be done based on the SumDec field(s) in the WB6 Row table.');
        Observer.Expect('sum|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_DateTimeLookup_Statement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetCurrentKey(LDateTime);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.ObserveError('datetime');
        asserterror begin
            Tmp.SetCurrentKey(Grp, LInt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.ObserveError('grp int');
        Observer.Expect('datetime|text', 'Sorting cannot be done based on the LDateTime field(s) in the WB6 Row table.');
        Observer.Expect('datetime|code', 'DB:Ok');
        Observer.Expect('grp int|text', 'Sorting cannot be done based on the LInt field(s) in the WB6 Row table.');
        Observer.Expect('grp int|code', 'DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Temporary()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        P.FindSet();
        repeat
            Tmp := P;
            Tmp.Insert();
        until P.Next() = 0;
        Ok := Tmp.SetCurrentKey(Grp, LInt);
        Rec('grp int', Ok, Tmp);
        Tmp.Reset();
        Ok := Tmp.SetCurrentKey(LDateTime);
        Rec('datetime', Ok, Tmp);
        Tmp.Reset();
        Ok := Tmp.SetCurrentKey(MinInt);
        Rec('minint', Ok, Tmp);
        Observer.Expect('grp int', 'false Id asc=12345');
        Observer.Expect('datetime', 'false Id asc=12345');
        Observer.Expect('minint', 'false Id asc=12345');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_AvgInt_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(AvgInt);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(AvgInt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the AvgInt field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_MaxInt_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(MaxInt);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(MaxInt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the MaxInt field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_NegatedSum_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(NegSum);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(NegSum);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the NegSum field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SumDecThenGrp_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(SumDec, Grp);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(SumDec, Grp);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the SumDec field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_GrpThenSumDec_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(Grp, SumDec);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(Grp, SumDec);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the SumDec field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SumDecThenCnt_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(SumDec, Cnt);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(SumDec, Cnt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the SumDec,Cnt field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Count_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(Cnt);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(Cnt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the Cnt field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_Exist_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(Has);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(Has);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the Has field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_MinInt_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(MinInt);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(MinInt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the MinInt field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_CodeLookup_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(LCode);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(LCode);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the LCode field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_NegatedDecimalLookup_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(NegLook);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(NegLook);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the NegLook field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_BooleanLookup_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(LBool);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(LBool);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the LBool field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_TextLookup_UsedAndStatement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
        T: Text;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(LText);
        T := Format(Ok, 0, 9) + ' ' + Tmp.CurrentKey() + ' ' + Order(Tmp);
        asserterror begin
            Tmp.SetCurrentKey(LText);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        T += ' | ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        Observer.Observe('all', T);
        Observer.Expect('all', 'false Id 12345 | Sorting cannot be done based on the LText field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_CodeLookupThenId_Used()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(LCode, Id);
        Rec('k', Ok, Tmp);
        Observer.Expect('k', 'false Id asc=12345');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_CodeLookupThenId_Statement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetCurrentKey(LCode, Id);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('k', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('k', 'Sorting cannot be done based on the LCode field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_NegatedIntegerLookupThenId_Used()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(NegLInt, Id);
        Rec('k', Ok, Tmp);
        Observer.Expect('k', 'false Id asc=12345');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_NegatedIntegerLookupThenId_Statement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetCurrentKey(NegLInt, Id);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('k', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('k', 'Sorting cannot be done based on the NegLInt field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_BooleanLookupThenId_Used()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(LBool, Id);
        Rec('k', Ok, Tmp);
        Observer.Expect('k', 'false Id asc=12345');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_BooleanLookupThenId_Statement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetCurrentKey(LBool, Id);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('k', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('k', 'Sorting cannot be done based on the LBool field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_TextLookupThenId_Used()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(LText, Id);
        Rec('k', Ok, Tmp);
        Observer.Expect('k', 'false Id asc=12345');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_TextLookupThenId_Statement()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetCurrentKey(LText, Id);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('k', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('k', 'Sorting cannot be done based on the LText field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_OtherMethods()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(NegCnt);
        Rec('negcnt', Ok, Tmp);
        Observer.Expect('negcnt', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(NegCnt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('negcnt stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('negcnt stmt', 'Sorting cannot be done based on the NegCnt field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(NotHas);
        Rec('nothas', Ok, Tmp);
        Observer.Expect('nothas', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(NotHas);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('nothas stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('nothas stmt', 'Sorting cannot be done based on the NotHas field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(NegAvg);
        Rec('negavg', Ok, Tmp);
        Observer.Expect('negavg', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(NegAvg);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('negavg stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('negavg stmt', 'Sorting cannot be done based on the NegAvg field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(NegMin);
        Rec('negmin', Ok, Tmp);
        Observer.Expect('negmin', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(NegMin);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('negmin stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('negmin stmt', 'Sorting cannot be done based on the NegMin field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(NegMax);
        Rec('negmax', Ok, Tmp);
        Observer.Expect('negmax', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(NegMax);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('negmax stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('negmax stmt', 'Sorting cannot be done based on the NegMax field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(MaxDate);
        Rec('maxdate', Ok, Tmp);
        Observer.Expect('maxdate', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(MaxDate);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('maxdate stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('maxdate stmt', 'Sorting cannot be done based on the MaxDate field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(LDec);
        Rec('ldec', Ok, Tmp);
        Observer.Expect('ldec', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(LDec);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('ldec stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('ldec stmt', 'Sorting cannot be done based on the LDec field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(LInt);
        Rec('lint', Ok, Tmp);
        Observer.Expect('lint', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(LInt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('lint stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('lint stmt', 'Sorting cannot be done based on the LInt field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(LDateTime);
        Rec('ldatetime', Ok, Tmp);
        Observer.Expect('ldatetime', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(LDateTime);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('ldatetime stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('ldatetime stmt', 'Sorting cannot be done based on the LDateTime field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SeveralFlowFields()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        Ok: Boolean;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        Ok := Tmp.SetCurrentKey(SumDec, Cnt, Has);
        Rec('three', Ok, Tmp);
        Observer.Expect('three', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(SumDec, Cnt, Has);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('three stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('three stmt', 'Sorting cannot be done based on the SumDec,Cnt,Has field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(Has, Cnt, SumDec);
        Rec('three reversed', Ok, Tmp);
        Observer.Expect('three reversed', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(Has, Cnt, SumDec);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('three reversed stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('three reversed stmt', 'Sorting cannot be done based on the Has,Cnt,SumDec field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(SumDec, Grp, Cnt);
        Rec('two apart', Ok, Tmp);
        Observer.Expect('two apart', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(SumDec, Grp, Cnt);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('two apart stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('two apart stmt', 'Sorting cannot be done based on the SumDec,Cnt field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(SumDec, Grp, Cnt, Id, Has);
        Rec('three apart', Ok, Tmp);
        Observer.Expect('three apart', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(SumDec, Grp, Cnt, Id, Has);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('three apart stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('three apart stmt', 'Sorting cannot be done based on the SumDec,Cnt,Has field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(Grp, SumDec, Cnt, Has);
        Rec('stored first', Ok, Tmp);
        Observer.Expect('stored first', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(Grp, SumDec, Cnt, Has);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('stored first stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('stored first stmt', 'Sorting cannot be done based on the SumDec,Cnt,Has field(s) in the WB6 Row table. | DB:Ok');
        Ok := Tmp.SetCurrentKey(LInt, LText);
        Rec('lookups', Ok, Tmp);
        Observer.Expect('lookups', 'false Id asc=12345');
        asserterror begin
            Tmp.SetCurrentKey(LInt, LText);
            Error('NOERR %1 %2', Tmp.CurrentKey(), Order(Tmp));
        end;
        Observer.Observe('lookups stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('lookups stmt', 'Sorting cannot be done based on the LInt,LText field(s) in the WB6 Row table. | DB:Ok');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowPageHandler')]
    procedure Temporary_TableTypeAndPage()
    var
        P: Record "WB6 Row";
        TT: Record "WB6 Temp Row";
        Ok: Boolean;
    begin
        Initialize(P);
        TT.DeleteAll();
        if P.FindSet() then
            repeat
                TT.Init();
                TT.Id := P.Id;
                TT."Setup Code" := P."Setup Code";
                TT.Insert();
            until P.Next() = 0;
        Ok := TT.SetCurrentKey(SumDec);
        Observer.Observe('sum', Format(Ok, 0, 9) + ' ' + TT.CurrentKey());
        Observer.Expect('sum', 'false Id');
        asserterror begin
            TT.SetCurrentKey(SumDec);
            Error('NOERR %1', TT.CurrentKey());
        end;
        Observer.Observe('sum stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('sum stmt', 'Sorting cannot be done based on the SumDec field(s) in the WB6 Temp Row table. | DB:Ok');
        Ok := TT.SetCurrentKey(SumDec, Cnt);
        Observer.Observe('two', Format(Ok, 0, 9) + ' ' + TT.CurrentKey());
        Observer.Expect('two', 'false Id');
        asserterror begin
            TT.SetCurrentKey(SumDec, Cnt);
            Error('NOERR %1', TT.CurrentKey());
        end;
        Observer.Observe('two stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('two stmt', 'Sorting cannot be done based on the SumDec,Cnt field(s) in the WB6 Temp Row table. | DB:Ok');
        Ok := TT.SetCurrentKey(LText);
        Observer.Observe('text', Format(Ok, 0, 9) + ' ' + TT.CurrentKey());
        Observer.Expect('text', 'false Id');
        asserterror begin
            TT.SetCurrentKey(LText);
            Error('NOERR %1', TT.CurrentKey());
        end;
        Observer.Observe('text stmt', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('text stmt', 'Sorting cannot be done based on the LText field(s) in the WB6 Temp Row table. | DB:Ok');
        Commit();
        Page.RunModal(Page::"WB6 Temp Row Page");
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_ViewSorting()
    var
        P: Record "WB6 Row";
        Tmp: Record "WB6 Row" temporary;
        R: RecordRef;
    begin
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetView('SORTING(SumDec) ORDER(Descending) WHERE(Grp=FILTER(>1))');
            Error('NOERR %1', Tmp.CurrentKey());
        end;
        Observer.Observe('view SumDec', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('view SumDec', 'Sorting cannot be done based on the SumDec field(s) in the WB6 Row table. | DB:Ok');
        R.Open(Database::"WB6 Row", true);
        asserterror begin
            R.SetView('SORTING(SumDec)');
            Error('NOERR %1', R.CurrentKeyIndex());
        end;
        Observer.Observe('ref SumDec', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('ref SumDec', 'Sorting cannot be done based on the SumDec field(s) in the WB6 Row table. | DB:Ok');
        R.Close();
        Initialize(P);
        CopyToTemp(P, Tmp);
        asserterror begin
            Tmp.SetView('SORTING(LText) ORDER(Descending) WHERE(Grp=FILTER(>1))');
            Error('NOERR %1', Tmp.CurrentKey());
        end;
        Observer.Observe('view LText', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('view LText', 'Sorting cannot be done based on the LText field(s) in the WB6 Row table. | DB:Ok');
        R.Open(Database::"WB6 Row", true);
        asserterror begin
            R.SetView('SORTING(LText)');
            Error('NOERR %1', R.CurrentKeyIndex());
        end;
        Observer.Observe('ref LText', GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
        Observer.Expect('ref LText', 'Sorting cannot be done based on the LText field(s) in the WB6 Row table. | DB:Ok');
        R.Close();
        Commit();
        asserterror Page.RunModal(Page::"WB6 View Row Page");
        Observer.Observe('page view', GetLastErrorText());
        ClearLastError();
        Observer.Expect('page view', 'Sorting cannot be done based on the SumDec field(s) in the WB6 Row table.');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure TempRowPageHandler(var Pg: TestPage "WB6 Temp Row Page")
    begin
        Observer.Observe('page', Pg.Result.Value());
        Observer.Expect('page', 'false Id | Sorting cannot be done based on the SumDec field(s) in the WB6 Row table. | DB:Ok');
    end;
}
