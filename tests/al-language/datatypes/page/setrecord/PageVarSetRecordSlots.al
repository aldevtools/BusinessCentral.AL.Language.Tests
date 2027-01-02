// Facts: SetRecord on a Page variable that never ran copies slot n to slot n. A table's slots are its stored fields in
// order, then its fields that are not stored, in order. A target slot with no source slot reads its own InitValue; a
// FlowField there reads 0 up to BC 28 and raises on BC 29. A stored slot against a slot that is not stored copies the value
// up to BC 28 and gives the field's own default on BC 29. FlowField to FlowField copies on all versions.
// Measured on BC 27.5, 28.5 and 29.0.
// Not measured here: slots of different types (BC raises CLR, format or overflow errors), a source FlowFilter that
// holds a value, a table with both a FlowField and a FlowFilter, a FlowFilter with no source slot on BC 29.
table 99752 "LT NVS Plain"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { InitValue = 'iv'; }
        field(3; C; Integer) { InitValue = 4; }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99753 "LT NVS Six"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { InitValue = 'iv'; }
        field(3; C; Integer) { InitValue = 4; }
        field(4; D; Decimal) { InitValue = 1.5; }
        field(5; E; Option) { OptionMembers = x,y,z; InitValue = y; }
        field(6; F; Boolean) { InitValue = true; }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99754 "LT NVS Flow"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Integer) { FieldClass = FlowField; CalcFormula = count("LT NVS Plain"); }
        field(3; C; Text[30]) { InitValue = 'iv'; }
        field(4; D; Integer) { InitValue = 4; }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99755 "LT NVS Filter"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Integer) { FieldClass = FlowFilter; }
        field(3; C; Text[30]) { InitValue = 'iv'; }
        field(4; D; Integer) { InitValue = 4; }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99756 "LT NVS Late"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { InitValue = 'iv'; }
        field(3; C; Integer) { FieldClass = FlowField; CalcFormula = count("LT NVS Plain"); }
        field(4; D; Integer) { InitValue = 4; }
        field(5; E; Integer) { FieldClass = FlowField; CalcFormula = count("LT NVS Plain"); }
        field(6; F; Integer) { FieldClass = FlowField; CalcFormula = count("LT NVS Plain"); }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99757 "LT NVS Src1"
{
    fields { field(1; A; Code[20]) { } }
    keys { key(PK; A) { Clustered = true; } }
}

table 99758 "LT NVS Src2"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99759 "LT NVS Src3"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
        field(3; C; Integer) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99760 "LT NVS Src3Flow"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
        field(3; C; Integer) { FieldClass = FlowField; CalcFormula = count("LT NVS Plain"); }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99761 "LT NVS Src5"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
        field(3; C; Integer) { }
        field(4; D; Integer) { }
        field(5; E; Integer) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99762 "LT NVS Src5Flow"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
        field(3; C; Integer) { }
        field(4; D; Integer) { }
        field(5; E; Integer) { FieldClass = FlowField; CalcFormula = count("LT NVS Plain"); }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99763 "LT NVS SrcSame"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
        field(3; C; Integer) { }
        field(4; D; Decimal) { }
        field(5; E; Option) { OptionMembers = x,y,z; }
        field(6; F; Boolean) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99764 "LT NVS SrcFlow"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Integer) { FieldClass = FlowField; CalcFormula = count("LT NVS Plain"); }
        field(3; C; Text[30]) { }
        field(4; D; Integer) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99765 "LT NVS SrcFilter"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Integer) { FieldClass = FlowFilter; }
        field(3; C; Text[30]) { }
        field(4; D; Integer) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

// Every field is read in its own try function, so one failing read does not hide the others.
codeunit 99842 "LT NVS Read"
{
    procedure Short(S: Text): Text
    begin
        exit('!' + CopyStr(S, 1, 90));
    end;

    [TryFunction]
    local procedure LateSlot(var R: Record "LT NVS Late"; I: Integer; var V: Text)
    begin
        case I of
            1: V := R.A;
            2: V := R.B;
            3: V := Format(R.C);
            4: V := Format(R.D);
            5: V := Format(R.E);
            6: V := Format(R.F);
        end;
    end;

    procedure Late(var R: Record "LT NVS Late") Res: Text
    var
        I: Integer;
        V: Text;
    begin
        for I := 1 to 6 do
            if LateSlot(R, I, V) then Res += V + '|' else Res += Short(GetLastErrorText()) + '|';
    end;

    [TryFunction]
    local procedure SixSlot(var R: Record "LT NVS Six"; I: Integer; var V: Text)
    begin
        case I of
            1: V := R.A;
            2: V := R.B;
            3: V := Format(R.C);
            4: V := Format(R.D, 0, 9);
            5: V := Format(R.E);
            6: V := Format(R.F, 0, 9);
        end;
    end;

    procedure Six(var R: Record "LT NVS Six") Res: Text
    var
        I: Integer;
        V: Text;
    begin
        for I := 1 to 6 do
            if SixSlot(R, I, V) then Res += V + '|' else Res += Short(GetLastErrorText()) + '|';
    end;
}

page 99946 "LT NVS Six Card"
{
    PageType = Card;
    SourceTable = "LT NVS Six";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    [TryFunction]
    local procedure Slot(I: Integer; var V: Text)
    begin
        case I of
            1: V := Rec.A;
            2: V := Rec.B;
            3: V := Format(Rec.C);
            4: V := Format(Rec.D, 0, 9);
            5: V := Format(Rec.E);
            6: V := Format(Rec.F, 0, 9);
        end;
    end;

    procedure Scan() Res: Text
    var
        Reader: Codeunit "LT NVS Read";
        I: Integer;
        V: Text;
    begin
        for I := 1 to 6 do
            if Slot(I, V) then Res += V + '|' else Res += Reader.Short(GetLastErrorText()) + '|';
    end;
}

page 99947 "LT NVS Flow Card"
{
    PageType = Card;
    SourceTable = "LT NVS Flow";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    procedure Scan(): Text
    begin
        exit(Rec.A + '|' + Format(Rec.B) + '|' + Rec.C + '|' + Format(Rec.D) + '|');
    end;
}

page 99948 "LT NVS Filter Card"
{
    PageType = Card;
    SourceTable = "LT NVS Filter";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    procedure Scan(): Text
    begin
        exit(Rec.A + '|' + Format(Rec.B) + '|' + Rec.C + '|' + Format(Rec.D) + '|');
    end;
}

page 99949 "LT NVS Late Card"
{
    PageType = Card;
    SourceTable = "LT NVS Late";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    [TryFunction]
    local procedure Slot(I: Integer; var V: Text)
    begin
        case I of
            1: V := Rec.A;
            2: V := Rec.B;
            3: V := Format(Rec.C);
            4: V := Format(Rec.D);
            5: V := Format(Rec.E);
            6: V := Format(Rec.F);
        end;
    end;

    procedure Scan() Res: Text
    var
        Reader: Codeunit "LT NVS Read";
        I: Integer;
        V: Text;
    begin
        for I := 1 to 6 do
            if Slot(I, V) then Res += V + '|' else Res += Reader.Short(GetLastErrorText()) + '|';
    end;

    procedure PassScan(): Text
    var
        Reader: Codeunit "LT NVS Read";
    begin
        exit(Reader.Late(Rec));
    end;

    [TryFunction]
    local procedure Put(I: Integer)
    begin
        case I of
            2: Rec.B := 'w';
            3: Rec.C := 7;
            4: Rec.D := 8;
        end;
    end;

    procedure Write(I: Integer): Text
    var
        Reader: Codeunit "LT NVS Read";
    begin
        if not Put(I) then
            exit('W' + Reader.Short(GetLastErrorText()) + ' ');
        exit('W ');
    end;

    procedure CopyScan(): Text
    var
        X: Record "LT NVS Late";
        Reader: Codeunit "LT NVS Read";
    begin
        X := Rec;
        exit(Reader.Late(X));
    end;

    procedure ReadE(): Text
    begin
        exit(Format(Rec.E));
    end;
}

page 99950 "LT NVS Plain Card"
{
    PageType = Card;
    SourceTable = "LT NVS Plain";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    procedure Scan(): Text
    begin
        exit(Rec.A + '|' + Rec.B + '|' + Format(Rec.C) + '|');
    end;
}

codeunit 99843 "LT NVS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SrcSame: Record "LT NVS SrcSame";
        SrcFlow: Record "LT NVS SrcFlow";
        SrcFilter: Record "LT NVS SrcFilter";
        IndexErr: Label 'Index was outside the bounds of the array.', Locked = true;

    // '#' in From29 stands for the index error of one field read.
    local procedure ByVersion(UpTo28: Text; From29: Text): Text
    begin
#if BC29PLUS
        exit(From29.Replace('#', '!' + IndexErr));
#else
        exit(UpTo28);
#endif
    end;

    local procedure Fill()
    begin
        Clear(SrcSame);
        SrcFlow.Init();
        SrcFilter.Init();
        SrcFlow.A := 'K';
        SrcFlow.B := 77;
        SrcFlow.C := 'txt';
        SrcFlow.D := 11;
        SrcFilter.A := 'K';
        SrcFilter.C := 'txt';
        SrcFilter.D := 11;
    end;

    // Source: 1 "LT NVS SrcFlow", 2 "LT NVS SrcFilter".
    local procedure Six(Source: Integer; Get: Boolean): Text
    var
        P: Page "LT NVS Six Card";
        G: Record "LT NVS Six";
        Reader: Codeunit "LT NVS Read";
    begin
        Fill();
        case Source of
            1: P.SetRecord(SrcFlow);
            2: P.SetRecord(SrcFilter);
        end;
        if not Get then
            exit(P.Scan());
        P.GetRecord(G);
        exit('got ' + Reader.Six(G));
    end;

    local procedure Flow(Source: Integer; Get: Boolean): Text
    var
        P: Page "LT NVS Flow Card";
        G: Record "LT NVS Flow";
    begin
        Fill();
        case Source of
            1: P.SetRecord(SrcFlow);
            2: P.SetRecord(SrcFilter);
        end;
        if not Get then
            exit(P.Scan());
        P.GetRecord(G);
        exit('got ' + G.A + '|' + Format(G.B) + '|' + G.C + '|' + Format(G.D));
    end;

    local procedure Filtered(Source: Integer; Get: Boolean): Text
    var
        P: Page "LT NVS Filter Card";
        G: Record "LT NVS Filter";
    begin
        Fill();
        case Source of
            1: P.SetRecord(SrcFlow);
            2: P.SetRecord(SrcFilter);
        end;
        if not Get then
            exit(P.Scan());
        P.GetRecord(G);
        exit('got ' + G.A + '|' + Format(G.B) + '|' + G.C + '|' + Format(G.D));
    end;

    // K: the source table by field count, 4 = three with a FlowField, 6 = five with a FlowField.
    // How: D read all, 2..4 write that field then read all, c copy of Rec, p Rec by reference, E read field E,
    // G GetRecord, g GetRecord then write B, h GetRecord then write E.
    local procedure Late(K: Integer; How: Char): Text
    var
        P: Page "LT NVS Late Card";
        G: Record "LT NVS Late";
        F1: Record "LT NVS Src1";
        F2: Record "LT NVS Src2";
        F3: Record "LT NVS Src3";
        F4: Record "LT NVS Src3Flow";
        F5: Record "LT NVS Src5";
        F6: Record "LT NVS Src5Flow";
        Reader: Codeunit "LT NVS Read";
    begin
        F1.A := 'K';
        F2.A := 'K';
        F2.B := 'txt';
        F3.A := 'K';
        F3.B := 'txt';
        F3.C := 33;
        F4.A := 'K';
        F4.B := 'txt';
        F4.C := 34;
        F5.A := 'K';
        F5.B := 'txt';
        F5.C := 51;
        F5.D := 52;
        F5.E := 53;
        F6.A := 'K';
        F6.B := 'txt';
        F6.C := 61;
        F6.D := 62;
        F6.E := 63;
        case K of
            1: P.SetRecord(F1);
            2: P.SetRecord(F2);
            3: P.SetRecord(F3);
            4: P.SetRecord(F4);
            5: P.SetRecord(F5);
            6: P.SetRecord(F6);
        end;
        case How of
            'D': exit(P.Scan());
            '2': exit(P.Write(2) + P.Scan());
            '3': exit(P.Write(3) + P.Scan());
            '4': exit(P.Write(4) + P.Scan());
            'c': exit(P.CopyScan());
            'p': exit(P.PassScan());
            'E': exit(P.ReadE());
        end;
        P.GetRecord(G);
        if How = 'g' then
            G.B := 'w';
        if How = 'h' then
            G.E := 9;
        exit('got ' + Reader.Late(G));
    end;

    [Test]
    procedure FlowSourceIntoStoredField()
    begin
        Assert.AreEqual(ByVersion('K|txt|11|77|y|true|', 'K|txt|11|1.5|y|true|'), Six(1, false), 'Rec');
    end;

    [Test]
    procedure FlowSourceIntoStoredField_GetRecord()
    begin
        Assert.AreEqual(ByVersion('got K|txt|11|77|y|true|', 'got K|txt|11|1.5|y|true|'), Six(1, true), 'GetRecord');
    end;

    [Test]
    procedure FlowFilterSource_NotCopied()
    begin
        Assert.AreEqual('K|txt|11|1.5|y|true|', Six(2, false), 'Rec');
    end;

    [Test]
    procedure FlowSourceIntoFlowField()
    begin
        Assert.AreEqual('K|77|txt|11|', Flow(1, false), 'Rec');
    end;

    [Test]
    procedure FlowFilterSourceIntoFlowField()
    begin
        Assert.AreEqual('K|0|txt|11|', Flow(2, false), 'Rec');
    end;

    [Test]
    procedure FlowSourceIntoFlowFilter()
    begin
        Assert.AreEqual('K|77|txt|11|', Filtered(1, false), 'Rec');
    end;

    [Test]
    procedure FlowSourceIntoFlowField_GetRecord()
    begin
        Assert.AreEqual('got K|77|txt|11', Flow(1, true), 'GetRecord');
    end;

    [Test]
    procedure FlowSourceIntoFlowFilter_GetRecord()
    begin
        Assert.AreEqual('got K|77|txt|11', Filtered(1, true), 'GetRecord');
    end;

    [Test]
    procedure SlotOrder_StoredFieldsFirst()
    begin
        Assert.AreEqual(ByVersion('K|txt|0|33|0|0|', 'K|txt|#|33|#|#|'), Late(3, 'D'), 'Rec');
    end;

    [Test]
    procedure FlowSourceLandsInStoredField()
    begin
        Assert.AreEqual(ByVersion('K|txt|0|34|0|0|', 'K|txt|#|4|#|#|'), Late(4, 'D'), 'Rec');
    end;

    [Test]
    procedure StoredSourceLandsInFlowFields()
    begin
        Assert.AreEqual(ByVersion('K|txt|52|51|53|0|', 'K|txt|0|51|0|#|'), Late(5, 'D'), 'Rec');
    end;

    [Test]
    procedure StoredSourceInFlowField_OneRead()
    begin
        Assert.AreEqual(ByVersion('53', '0'), Late(5, 'E'), 'Rec.E');
    end;

    [Test]
    procedure FlowSourceLandsInFlowField()
    begin
        Assert.AreEqual(ByVersion('K|txt|62|61|63|0|', 'K|txt|0|61|63|#|'), Late(6, 'D'), 'Rec');
    end;

    [Test]
    procedure NoSourceSlot_OwnInitValue()
    begin
        Assert.AreEqual(ByVersion('K|iv|0|4|0|0|', 'K|iv|#|4|#|#|'), Late(1, 'D'), 'Rec');
    end;

    [Test]
    procedure NoSourceSlot_WriteOtherField()
    begin
        Assert.AreEqual(ByVersion('W K|w|0|4|0|0|', 'W K|w|#|4|#|#|'), Late(2, '2'), 'Rec');
    end;

    [Test]
    procedure NoSourceSlot_WriteFlowField()
    begin
        Assert.AreEqual(ByVersion('W K|txt|7|4|0|0|', 'W# K|txt|#|4|#|#|'), Late(2, '3'), 'Rec');
    end;

    [Test]
    procedure NoSourceSlot_WriteStoredField()
    begin
        Assert.AreEqual(ByVersion('W K|txt|0|8|0|0|', 'W K|txt|#|8|#|#|'), Late(2, '4'), 'Rec');
    end;

    [Test]
    procedure NoSourceSlot_CopyOfRec()
    begin
        Assert.AreEqual(ByVersion('K|txt|0|4|0|0|', 'K|txt|#|4|#|#|'), Late(2, 'c'), 'copy of Rec');
    end;

    [Test]
    procedure NoSourceSlot_RecByVar()
    begin
        Assert.AreEqual(ByVersion('K|txt|0|4|0|0|', 'K|txt|#|4|#|#|'), Late(2, 'p'), 'Rec by reference');
    end;

    [Test]
    procedure NoSourceSlot_GetRecordThenWrite()
    begin
        Assert.AreEqual(ByVersion('got K|w|0|4|0|0|', 'got K|w|#|4|#|#|'), Late(2, 'g'), 'GetRecord');
    end;

    [Test]
    procedure NoSourceSlot_GetRecordWriteFlow()
    var
        Result: Text;
    begin
#if BC29PLUS
        asserterror Result := Late(2, 'h');
        Assert.ExpectedError(IndexErr);
#else
        Result := Late(2, 'h');
        Assert.AreEqual('got K|txt|0|4|9|0|', Result, 'GetRecord');
#endif
    end;

    [Test]
    procedure SourceNeverAssigned_OtherTable()
    var
        P: Page "LT NVS Six Card";
        G: Record "LT NVS Six";
        Reader: Codeunit "LT NVS Read";
    begin
        Clear(SrcSame);
        SrcSame.A := 'K';
        P.SetRecord(SrcSame);
        Assert.AreEqual('K|iv|4|1.5|y|true|', P.Scan(), 'Rec');
        P.GetRecord(G);
        Assert.AreEqual('K|iv|4|1.5|y|true|', Reader.Six(G), 'GetRecord');
    end;

    [Test]
    procedure SourceNeverAssigned_OwnTable()
    var
        P: Page "LT NVS Plain Card";
        Source: Record "LT NVS Plain";
        G: Record "LT NVS Plain";
    begin
        Source.A := 'N';
        P.SetRecord(Source);
        Assert.AreEqual('N|iv|4|', P.Scan(), 'Rec');
        P.GetRecord(G);
        Assert.AreEqual('N|iv|4', G.A + '|' + G.B + '|' + Format(G.C), 'GetRecord');
    end;
}
