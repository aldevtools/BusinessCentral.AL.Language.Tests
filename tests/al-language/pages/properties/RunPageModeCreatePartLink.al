// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): a new record opened with RunPageMode = Create, whose part is linked to a non-key field of it. Each test asserts
//   the whole log of triggers, part rows read and stored rows.
// Cells <opening>_<step>: LC / LI = the value would come from RunPageLink (Code / Integer), NC / NI = from OnNewRecord (Code / Integer).
//   0 = close, F = First, N = Next, L = Last, R = read, S = SetValue on a line, W = New and SetValue, G = filter on the part.
// Measured on 28.5: RunPageLink on a non-key field does not fill the new record (LC, LI show the blank key's rows). With a start value
//   from OnNewRecord the first part call inserts the host and then works on the start value's rows.
// Not measured: two link fields, PopulateAllFields, temporary table, RunModal.

table 94414 "PB2 Host"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "No Int"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94415 "PB2 Doc"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Cust Code"; Code[10]) { }
        field(3; "Cust Int"; Integer) { }
        field(4; Memo; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94416 "PB2 Line"
{
    fields
    {
        field(1; CK; Code[10]) { }
        field(2; IK; Integer) { }
        field(3; "Line No."; Integer) { }
        field(4; Txt; Text[30]) { }
    }
    keys { key(PK; CK, IK, "Line No.") { Clustered = true; } }
}

codeunit 94414 "PB2 Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;

    procedure Reset()
    begin
        Entries.Clear();
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "PB2 Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4,%5]', Step, Rec."No.", Rec."Cust Code", Rec."Cust Int", Rec.Memo));
    end;

    procedure Line(Step: Text; var Rec: Record "PB2 Line")
    var
        F: Text;
    begin
        Rec.FilterGroup(4);
        F := Rec.GetFilters();
        Rec.FilterGroup(0);
        Add(StrSubstNo('%1 [%2,%3,%4,%5] g4{%6}', Step, Rec.CK, Rec.IK, Rec."Line No.", Rec.Txt, F));
    end;

    procedure Rows()
    var
        D: Record "PB2 Doc";
        L: Record "PB2 Line";
    begin
        if D.FindSet() then
            repeat
                Doc('docrow', D);
            until D.Next() = 0;
        if L.FindSet() then
            repeat
                Add(StrSubstNo('linerow [%1,%2,%3,%4]', L.CK, L.IK, L."Line No.", L.Txt));
            until L.Next() = 0;
    end;
}

page 94445 "PB2 Lines"
{
    PageType = ListPart;
    SourceTable = "PB2 Line";
    AutoSplitKey = true;

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord() begin Log.Line('l.get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Line('l.cur', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Line('l.new', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Line('l.ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Line('l.mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB2 Log";
}

page 94446 "PB2 TLC"
{
    PageType = Document;
    SourceTable = "PB2 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(CustC; Rec."Cust Code") { ApplicationArea = All; }
            field(CustI; Rec."Cust Int") { ApplicationArea = All; }
            part(Lines; "PB2 Lines") { ApplicationArea = All; SubPageLink = CK = field("Cust Code"); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB2 Log";
}

page 94447 "PB2 TLI"
{
    PageType = Document;
    SourceTable = "PB2 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(CustC; Rec."Cust Code") { ApplicationArea = All; }
            field(CustI; Rec."Cust Int") { ApplicationArea = All; }
            part(Lines; "PB2 Lines") { ApplicationArea = All; SubPageLink = IK = field("Cust Int"); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB2 Log";
}

page 94448 "PB2 TNC"
{
    PageType = Document;
    SourceTable = "PB2 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(CustC; Rec."Cust Code") { ApplicationArea = All; }
            field(CustI; Rec."Cust Int") { ApplicationArea = All; }
            part(Lines; "PB2 Lines") { ApplicationArea = All; SubPageLink = CK = field("Cust Code"); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Cust Code" := 'H1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB2 Log";
}

page 94449 "PB2 TNI"
{
    PageType = Document;
    SourceTable = "PB2 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(CustC; Rec."Cust Code") { ApplicationArea = All; }
            field(CustI; Rec."Cust Int") { ApplicationArea = All; }
            part(Lines; "PB2 Lines") { ApplicationArea = All; SubPageLink = IK = field("Cust Int"); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Cust Int" := 5; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB2 Log";
}

page 94450 "PB2 H"
{
    PageType = Card;
    SourceTable = "PB2 Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(LC) { ApplicationArea = All; RunObject = page "PB2 TLC"; RunPageLink = "Cust Code" = field("No."); RunPageMode = Create; }
            action(LI) { ApplicationArea = All; RunObject = page "PB2 TLI"; RunPageLink = "Cust Int" = field("No Int"); RunPageMode = Create; }
            action(NC) { ApplicationArea = All; RunObject = page "PB2 TNC"; RunPageMode = Create; }
            action(NI) { ApplicationArea = All; RunObject = page "PB2 TNI"; RunPageMode = Create; }
        }
    }
}

codeunit 65321 "RPM Create Part Link"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PB2 Log";
        // LC / LI: host from RunPageLink on a non-key field
        NewBlankL: Label 'new [,,0,] | cur [,,0,] | ', Locked = true;
        InsBlankL: Label 'ins [,,0,] | ', Locked = true;
        DocBlankL: Label 'CLOSING | docrow [,,0,] | ', Locked = true;
        CkBlankL: Label 'l.get [,0,10000,blank] g4{CK: ''''} | ', Locked = true;
        CkI1L: Label 'l.get [,5,10000,i1] g4{CK: ''''} | ', Locked = true;
        CkI2L: Label 'l.get [,5,20000,i2] g4{CK: ''''} | ', Locked = true;
        CkCurBlankL: Label 'l.cur [,0,10000,blank] g4{CK: ''''} | ', Locked = true;
        CkCurI1L: Label 'l.cur [,5,10000,i1] g4{CK: ''''} | ', Locked = true;
        CkCurI2L: Label 'l.cur [,5,20000,i2] g4{CK: ''''} | ', Locked = true;
        CkNewL: Label 'l.new [,0,0,] g4{CK: ''''} | l.cur [,0,0,] g4{CK: ''''} | ', Locked = true;
        CkModL: Label 'l.mod [,0,10000,x] g4{CK: ''''} | ', Locked = true;
        IkBlankL: Label 'l.get [,0,10000,blank] g4{IK: 0} | ', Locked = true;
        IkC1L: Label 'l.get [H1,0,10000,c1] g4{IK: 0} | ', Locked = true;
        IkC2L: Label 'l.get [H1,0,20000,c2] g4{IK: 0} | ', Locked = true;
        IkCurBlankL: Label 'l.cur [,0,10000,blank] g4{IK: 0} | ', Locked = true;
        IkCurC1L: Label 'l.cur [H1,0,10000,c1] g4{IK: 0} | ', Locked = true;
        IkCurC2L: Label 'l.cur [H1,0,20000,c2] g4{IK: 0} | ', Locked = true;
        IkNewL: Label 'l.new [,0,0,] g4{IK: 0} | l.cur [,0,0,] g4{IK: 0} | ', Locked = true;
        IkModL: Label 'l.mod [,0,10000,x] g4{IK: 0} | ', Locked = true;
        // NC / NI: host from OnNewRecord
        NewH1L: Label 'new [,H1,0,] | cur [,H1,0,] | ', Locked = true;
        InsH1L: Label 'ins [,H1,0,] | ', Locked = true;
        DocH1L: Label 'CLOSING | docrow [,H1,0,] | ', Locked = true;
        H1C1L: Label 'l.get [H1,0,10000,c1] g4{CK: H1} | ', Locked = true;
        H1C2L: Label 'l.get [H1,0,20000,c2] g4{CK: H1} | ', Locked = true;
        H1CurC1L: Label 'l.cur [H1,0,10000,c1] g4{CK: H1} | ', Locked = true;
        H1CurC2L: Label 'l.cur [H1,0,20000,c2] g4{CK: H1} | ', Locked = true;
        H1NewL: Label 'l.new [H1,0,0,] g4{CK: H1} | l.cur [H1,0,0,] g4{CK: H1} | ', Locked = true;
        H1ModL: Label 'l.mod [H1,0,10000,x] g4{CK: H1} | ', Locked = true;
        H1InsL: Label 'l.ins [H1,0,15000,w] g4{CK: H1} | ', Locked = true;
        New5L: Label 'new [,,5,] | cur [,,5,] | ', Locked = true;
        Ins5L: Label 'ins [,,5,] | ', Locked = true;
        Doc5L: Label 'CLOSING | docrow [,,5,] | ', Locked = true;
        I1L: Label 'l.get [,5,10000,i1] g4{IK: 5} | ', Locked = true;
        I2L: Label 'l.get [,5,20000,i2] g4{IK: 5} | ', Locked = true;
        CurI1L: Label 'l.cur [,5,10000,i1] g4{IK: 5} | ', Locked = true;
        CurI2L: Label 'l.cur [,5,20000,i2] g4{IK: 5} | ', Locked = true;
        New5LineL: Label 'l.new [,5,0,] g4{IK: 5} | l.cur [,5,0,] g4{IK: 5} | ', Locked = true;
        Mod5L: Label 'l.mod [,5,10000,x] g4{IK: 5} | ', Locked = true;
        Ins5LineL: Label 'l.ins [,5,15000,w] g4{IK: 5} | ', Locked = true;
        // stored lines
        RowBlankL: Label 'linerow [,0,10000,blank] | ', Locked = true;
        RowBlankXL: Label 'linerow [,0,10000,x] | ', Locked = true;
        RowI1L: Label 'linerow [,5,10000,i1] | ', Locked = true;
        RowI1XL: Label 'linerow [,5,10000,x] | ', Locked = true;
        RowI2L: Label 'linerow [,5,20000,i2] | ', Locked = true;
        RowNewI5L: Label 'linerow [,5,15000,w] | ', Locked = true;
        RowC1L: Label 'linerow [H1,0,10000,c1] | ', Locked = true;
        RowC1XL: Label 'linerow [H1,0,10000,x] | ', Locked = true;
        RowNewH1L: Label 'linerow [H1,0,15000,w] | ', Locked = true;
        RowC2L: Label 'linerow [H1,0,20000,c2] | ', Locked = true;
        StopL: Label 'END=PBSTOP | ', Locked = true;
        SplitL: Label 'END=The line cannot be split. | ', Locked = true;

    local procedure Expected(Cell: Text): Text
    var
        Start: Text;
        Rows: Text;
    begin
        Rows := RowBlankL + RowI1L + RowI2L + RowC1L + RowC2L + StopL;
        case CopyStr(Cell, 1, 2) of
            'LC':
                begin
                    Start := NewBlankL + CkBlankL + CkI1L + CkI2L + CkBlankL + CkBlankL + CkCurBlankL + 'OPENED | ';
                    if Cell = 'LC_0' then
                        exit(Start + 'CLOSING | ' + Rows);
                    Start += InsBlankL + CkBlankL + CkI1L + CkI2L + CkBlankL + CkBlankL + CkCurBlankL;
                    case Cell of
                        'LC_F':
                            exit(Start + 'first=Yes shown=blank | ' + DocBlankL + Rows);
                        'LC_N':
                            exit(Start + CkI1L + CkI1L + CkCurI1L + 'next=Yes shown=i1 | ' + DocBlankL + Rows);
                        'LC_L':
                            exit(Start + CkNewL + CkI2L + CkI2L + CkCurI2L + 'last=Yes shown=i2 | ' + DocBlankL + Rows);
                        'LC_R':
                            exit(Start + 'shown=blank | ' + DocBlankL + Rows);
                        'LC_S':
                            exit(Start + 'shown=x | ' + 'CLOSING | ' + CkModL + 'docrow [,,0,] | ' + RowBlankXL + RowI1L + RowI2L + RowC1L + RowC2L + StopL);
                        'LC_W':
                            exit(Start + CkI1L + CkI1L + CkCurI1L + SplitL);
                        'LC_G':
                            exit(Start + CkI2L + CkI2L + CkCurI2L + 'shown=i2 | ' + DocBlankL + Rows);
                    end;
                end;
            'LI':
                begin
                    Start := NewBlankL + IkBlankL + IkC1L + IkC2L + IkBlankL + IkBlankL + IkCurBlankL + 'OPENED | ';
                    if Cell = 'LI_0' then
                        exit(Start + 'CLOSING | ' + Rows);
                    Start += InsBlankL;
                    case Cell of
                        'LI_F':
                            exit(Start + 'first=Yes shown=blank | ' + DocBlankL + Rows);
                        'LI_N':
                            exit(Start + IkC1L + IkC1L + IkCurC1L + 'next=Yes shown=c1 | ' + DocBlankL + Rows);
                        'LI_L':
                            exit(Start + IkNewL + IkC2L + IkC2L + IkCurC2L + 'last=Yes shown=c2 | ' + DocBlankL + Rows);
                        'LI_R':
                            exit(Start + 'shown=blank | ' + DocBlankL + Rows);
                        'LI_S':
                            exit(Start + 'shown=x | ' + 'CLOSING | ' + IkModL + 'docrow [,,0,] | ' + RowBlankXL + RowI1L + RowI2L + RowC1L + RowC2L + StopL);
                        'LI_W':
                            exit(Start + IkC1L + IkC1L + IkCurC1L + SplitL);
                        'LI_G':
                            exit(Start + IkC2L + IkC2L + IkCurC2L + 'shown=c2 | ' + DocBlankL + Rows);
                    end;
                end;
            'NC':
                begin
                    Start := NewH1L + H1C1L + H1C2L + H1C1L + H1C1L + H1CurC1L + 'OPENED | ';
                    if Cell = 'NC_0' then
                        exit(Start + 'CLOSING | ' + Rows);
                    Start += InsH1L;
                    case Cell of
                        'NC_F':
                            exit(Start + 'first=Yes shown=c1 | ' + DocH1L + Rows);
                        'NC_N':
                            exit(Start + H1C2L + H1C2L + H1CurC2L + 'next=Yes shown=c2 | ' + DocH1L + Rows);
                        'NC_L':
                            exit(Start + H1NewL + H1C2L + H1C2L + H1CurC2L + 'last=Yes shown=c2 | ' + DocH1L + Rows);
                        'NC_R':
                            exit(Start + 'shown=c1 | ' + DocH1L + Rows);
                        'NC_S':
                            exit(Start + 'shown=x | ' + 'CLOSING | ' + H1ModL + 'docrow [,H1,0,] | ' + RowBlankL + RowI1L + RowI2L + RowC1XL + RowC2L + StopL);
                        'NC_W':
                            exit(Start + H1NewL + 'NEW | shown=w | CLOSING | ' + H1InsL + 'docrow [,H1,0,] | ' + RowBlankL + RowI1L + RowI2L + RowC1L + RowNewH1L + RowC2L + StopL);
                        'NC_G':
                            exit(Start + H1C2L + H1C2L + H1CurC2L + 'shown=c2 | ' + DocH1L + Rows);
                    end;
                end;
            'NI':
                begin
                    Start := New5L + I1L + I2L + I1L + I1L + CurI1L + 'OPENED | ';
                    if Cell = 'NI_0' then
                        exit(Start + 'CLOSING | ' + Rows);
                    Start += Ins5L;
                    case Cell of
                        'NI_F':
                            exit(Start + 'first=Yes shown=i1 | ' + Doc5L + Rows);
                        'NI_N':
                            exit(Start + I2L + I2L + CurI2L + 'next=Yes shown=i2 | ' + Doc5L + Rows);
                        'NI_L':
                            exit(Start + New5LineL + I2L + I2L + CurI2L + 'last=Yes shown=i2 | ' + Doc5L + Rows);
                        'NI_R':
                            exit(Start + 'shown=i1 | ' + Doc5L + Rows);
                        'NI_S':
                            exit(Start + 'shown=x | ' + 'CLOSING | ' + Mod5L + 'docrow [,,5,] | ' + RowBlankL + RowI1XL + RowI2L + RowC1L + RowC2L + StopL);
                        'NI_W':
                            exit(Start + New5LineL + 'NEW | shown=w | CLOSING | ' + Ins5LineL + 'docrow [,,5,] | ' + RowBlankL + RowI1L + RowNewI5L + RowI2L + RowC1L + RowC2L + StopL);
                        'NI_G':
                            exit(Start + I2L + I2L + CurI2L + 'shown=i2 | ' + Doc5L + Rows);
                    end;
                end;
        end;
        Error('No expected log for %1', Cell);
    end;

    local procedure Seed()
    var
        H: Record "PB2 Host";
        D: Record "PB2 Doc";
        L: Record "PB2 Line";
    begin
        H.DeleteAll();
        D.DeleteAll();
        L.DeleteAll();
        H."No." := 'H1';
        H."No Int" := 5;
        H.Insert();
        AddLine('', 0, 'blank');
        AddLine('H1', 0, 'c1');
        AddLine('H1', 0, 'c2');
        AddLine('', 5, 'i1');
        AddLine('', 5, 'i2');
    end;

    local procedure AddLine(CK: Code[10]; IK: Integer; Txt: Text[30])
    var
        L: Record "PB2 Line";
        N: Record "PB2 Line";
    begin
        N.SetRange(CK, CK);
        N.SetRange(IK, IK);
        L.CK := CK;
        L.IK := IK;
        if N.FindLast() then
            L."Line No." := N."Line No.";
        L."Line No." += 10000;
        L.Txt := Txt;
        L.Insert();
    end;

    local procedure Go(Opening: Text; Op: Text)
    var
        LC: TestPage "PB2 TLC";
        LI: TestPage "PB2 TLI";
        NC: TestPage "PB2 TNC";
        NI: TestPage "PB2 TNI";
        H: TestPage "PB2 H";
    begin
        Log.Reset();
        Seed();
        asserterror begin
            H.OpenEdit();
            case Opening of
                'LC':
                    begin
                        LC.Trap();
                        H.LC.Invoke();
                        Log.Add('OPENED');
                        case Op of
                            'F': Log.Add(StrSubstNo('first=%1 shown=%2', LC.Lines.First(), LC.Lines.Txt.Value));
                            'N': Log.Add(StrSubstNo('next=%1 shown=%2', LC.Lines.Next(), LC.Lines.Txt.Value));
                            'L': Log.Add(StrSubstNo('last=%1 shown=%2', LC.Lines.Last(), LC.Lines.Txt.Value));
                            'R': Log.Add('shown=' + LC.Lines.Txt.Value);
                            'S': begin LC.Lines.Txt.SetValue('x'); Log.Add('shown=' + LC.Lines.Txt.Value); end;
                            'W': begin LC.Lines.New(); Log.Add('NEW'); LC.Lines.Txt.SetValue('w'); Log.Add('shown=' + LC.Lines.Txt.Value); end;
                            'G': begin LC.Lines.Filter.SetFilter(Txt, 'c2|i2'); Log.Add('shown=' + LC.Lines.Txt.Value); end;
                        end;
                        Log.Add('CLOSING');
                        LC.Close();
                    end;
                'LI':
                    begin
                        LI.Trap();
                        H.LI.Invoke();
                        Log.Add('OPENED');
                        case Op of
                            'F': Log.Add(StrSubstNo('first=%1 shown=%2', LI.Lines.First(), LI.Lines.Txt.Value));
                            'N': Log.Add(StrSubstNo('next=%1 shown=%2', LI.Lines.Next(), LI.Lines.Txt.Value));
                            'L': Log.Add(StrSubstNo('last=%1 shown=%2', LI.Lines.Last(), LI.Lines.Txt.Value));
                            'R': Log.Add('shown=' + LI.Lines.Txt.Value);
                            'S': begin LI.Lines.Txt.SetValue('x'); Log.Add('shown=' + LI.Lines.Txt.Value); end;
                            'W': begin LI.Lines.New(); Log.Add('NEW'); LI.Lines.Txt.SetValue('w'); Log.Add('shown=' + LI.Lines.Txt.Value); end;
                            'G': begin LI.Lines.Filter.SetFilter(Txt, 'c2|i2'); Log.Add('shown=' + LI.Lines.Txt.Value); end;
                        end;
                        Log.Add('CLOSING');
                        LI.Close();
                    end;
                'NC':
                    begin
                        NC.Trap();
                        H.NC.Invoke();
                        Log.Add('OPENED');
                        case Op of
                            'F': Log.Add(StrSubstNo('first=%1 shown=%2', NC.Lines.First(), NC.Lines.Txt.Value));
                            'N': Log.Add(StrSubstNo('next=%1 shown=%2', NC.Lines.Next(), NC.Lines.Txt.Value));
                            'L': Log.Add(StrSubstNo('last=%1 shown=%2', NC.Lines.Last(), NC.Lines.Txt.Value));
                            'R': Log.Add('shown=' + NC.Lines.Txt.Value);
                            'S': begin NC.Lines.Txt.SetValue('x'); Log.Add('shown=' + NC.Lines.Txt.Value); end;
                            'W': begin NC.Lines.New(); Log.Add('NEW'); NC.Lines.Txt.SetValue('w'); Log.Add('shown=' + NC.Lines.Txt.Value); end;
                            'G': begin NC.Lines.Filter.SetFilter(Txt, 'c2|i2'); Log.Add('shown=' + NC.Lines.Txt.Value); end;
                        end;
                        Log.Add('CLOSING');
                        NC.Close();
                    end;
                'NI':
                    begin
                        NI.Trap();
                        H.NI.Invoke();
                        Log.Add('OPENED');
                        case Op of
                            'F': Log.Add(StrSubstNo('first=%1 shown=%2', NI.Lines.First(), NI.Lines.Txt.Value));
                            'N': Log.Add(StrSubstNo('next=%1 shown=%2', NI.Lines.Next(), NI.Lines.Txt.Value));
                            'L': Log.Add(StrSubstNo('last=%1 shown=%2', NI.Lines.Last(), NI.Lines.Txt.Value));
                            'R': Log.Add('shown=' + NI.Lines.Txt.Value);
                            'S': begin NI.Lines.Txt.SetValue('x'); Log.Add('shown=' + NI.Lines.Txt.Value); end;
                            'W': begin NI.Lines.New(); Log.Add('NEW'); NI.Lines.Txt.SetValue('w'); Log.Add('shown=' + NI.Lines.Txt.Value); end;
                            'G': begin NI.Lines.Filter.SetFilter(Txt, 'c2|i2'); Log.Add('shown=' + NI.Lines.Txt.Value); end;
                        end;
                        Log.Add('CLOSING');
                        NI.Close();
                    end;
            end;
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected(Opening + '_' + Op), Log.Get(), Opening + '_' + Op);
    end;

    [Test]
    procedure LC_0() begin Go('LC', '0'); end;
    [Test]
    procedure LC_F() begin Go('LC', 'F'); end;
    [Test]
    procedure LC_N() begin Go('LC', 'N'); end;
    [Test]
    procedure LC_L() begin Go('LC', 'L'); end;
    [Test]
    procedure LC_R() begin Go('LC', 'R'); end;
    [Test]
    procedure LC_S() begin Go('LC', 'S'); end;
    [Test]
    procedure LC_W() begin Go('LC', 'W'); end;
    [Test]
    procedure LC_G() begin Go('LC', 'G'); end;
    [Test]
    procedure LI_0() begin Go('LI', '0'); end;
    [Test]
    procedure LI_F() begin Go('LI', 'F'); end;
    [Test]
    procedure LI_N() begin Go('LI', 'N'); end;
    [Test]
    procedure LI_L() begin Go('LI', 'L'); end;
    [Test]
    procedure LI_R() begin Go('LI', 'R'); end;
    [Test]
    procedure LI_S() begin Go('LI', 'S'); end;
    [Test]
    procedure LI_W() begin Go('LI', 'W'); end;
    [Test]
    procedure LI_G() begin Go('LI', 'G'); end;
    [Test]
    procedure NC_0() begin Go('NC', '0'); end;
    [Test]
    procedure NC_F() begin Go('NC', 'F'); end;
    [Test]
    procedure NC_N() begin Go('NC', 'N'); end;
    [Test]
    procedure NC_L() begin Go('NC', 'L'); end;
    [Test]
    procedure NC_R() begin Go('NC', 'R'); end;
    [Test]
    procedure NC_S() begin Go('NC', 'S'); end;
    [Test]
    procedure NC_W() begin Go('NC', 'W'); end;
    [Test]
    procedure NC_G() begin Go('NC', 'G'); end;
    [Test]
    procedure NI_0() begin Go('NI', '0'); end;
    [Test]
    procedure NI_F() begin Go('NI', 'F'); end;
    [Test]
    procedure NI_N() begin Go('NI', 'N'); end;
    [Test]
    procedure NI_L() begin Go('NI', 'L'); end;
    [Test]
    procedure NI_R() begin Go('NI', 'R'); end;
    [Test]
    procedure NI_S() begin Go('NI', 'S'); end;
    [Test]
    procedure NI_W() begin Go('NI', 'W'); end;
    [Test]
    procedure NI_G() begin Go('NI', 'G'); end;
}
