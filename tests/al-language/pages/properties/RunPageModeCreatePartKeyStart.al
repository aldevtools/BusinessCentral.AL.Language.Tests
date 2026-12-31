// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): OnNewRecord sets the key of a new record opened with RunPageMode = Create, and the page has a part on that key.
// Cells <key>_<step>: C = Code key, I = Integer key, K = two-field key, d = DelayedInsert. R = read, T = type another key, S = type the
//   same key.
// Measured on 28.5: without DelayedInsert the part shows the blank key's lines at open and the first part access inserts. With
//   DelayedInsert the part shows the start key's lines at open and nothing is inserted until a key is typed.
// Not measured: DelayedInsert with a two-field key, S with another key type than Code, RunModal, temporary table.

table 94421 "PB6 DocC"
{
    fields { field(1; "No."; Code[10]) { } field(2; Memo; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94422 "PB6 DocI"
{
    fields { field(1; "No."; Integer) { } field(2; Memo; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 65343 "PB6 DocK"
{
    fields { field(1; "No."; Code[10]) { } field(2; Sub; Code[10]) { } field(3; Memo; Text[30]) { } }
    keys { key(PK; "No.", Sub) { Clustered = true; } }
}

table 65344 "PB6 LineC"
{
    fields { field(1; DocNo; Code[10]) { } field(2; "Line No."; Integer) { } field(3; Txt; Text[30]) { } }
    keys { key(PK; DocNo, "Line No.") { Clustered = true; } }
}

table 94423 "PB6 LineI"
{
    fields { field(1; DocNo; Integer) { } field(2; "Line No."; Integer) { } field(3; Txt; Text[30]) { } }
    keys { key(PK; DocNo, "Line No.") { Clustered = true; } }
}

codeunit 94417 "PB6 Log"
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

    procedure Rows()
    var
        C: Record "PB6 DocC";
        I: Record "PB6 DocI";
        K: Record "PB6 DocK";
    begin
        if C.FindSet() then
            repeat
                Add(StrSubstNo('rowC [%1,%2]', C."No.", C.Memo));
            until C.Next() = 0;
        if I.FindSet() then
            repeat
                Add(StrSubstNo('rowI [%1,%2]', I."No.", I.Memo));
            until I.Next() = 0;
        if K.FindSet() then
            repeat
                Add(StrSubstNo('rowK [%1,%2,%3]', K."No.", K.Sub, K.Memo));
            until K.Next() = 0;
    end;
}

page 94465 "PB6 LinesC"
{
    PageType = ListPart;
    SourceTable = "PB6 LineC";

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord() begin Log.Add('l.get ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('l.cur ' + Rec.Txt); end;

    var
        Log: Codeunit "PB6 Log";
}

page 65342 "PB6 LinesI"
{
    PageType = ListPart;
    SourceTable = "PB6 LineI";

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord() begin Log.Add('l.get ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('l.cur ' + Rec.Txt); end;

    var
        Log: Codeunit "PB6 Log";
}

page 65343 "PB6 TC"
{
    PageType = Document;
    SourceTable = "PB6 DocC";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PB6 LinesC") { ApplicationArea = All; SubPageLink = DocNo = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."No." := 'K1'; Log.Add('new ' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('cur ' + Rec."No."); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('ins ' + Rec."No."); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('mod ' + Rec."No."); exit(true); end;

    var
        Log: Codeunit "PB6 Log";
}

page 94466 "PB6 TCd"
{
    PageType = Document;
    SourceTable = "PB6 DocC";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PB6 LinesC") { ApplicationArea = All; SubPageLink = DocNo = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."No." := 'K1'; Log.Add('new ' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('cur ' + Rec."No."); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('ins ' + Rec."No."); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('mod ' + Rec."No."); exit(true); end;

    var
        Log: Codeunit "PB6 Log";
}

page 65345 "PB6 TI"
{
    PageType = Document;
    SourceTable = "PB6 DocI";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PB6 LinesI") { ApplicationArea = All; SubPageLink = DocNo = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."No." := 1; Log.Add(StrSubstNo('new %1', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('cur %1', Rec."No.")); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add(StrSubstNo('ins %1', Rec."No.")); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add(StrSubstNo('mod %1', Rec."No.")); exit(true); end;

    var
        Log: Codeunit "PB6 Log";
}

page 65346 "PB6 TId"
{
    PageType = Document;
    SourceTable = "PB6 DocI";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PB6 LinesI") { ApplicationArea = All; SubPageLink = DocNo = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."No." := 1; Log.Add(StrSubstNo('new %1', Rec."No.")); end;
    trigger OnAfterGetCurrRecord() begin Log.Add(StrSubstNo('cur %1', Rec."No.")); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add(StrSubstNo('ins %1', Rec."No.")); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add(StrSubstNo('mod %1', Rec."No.")); exit(true); end;

    var
        Log: Codeunit "PB6 Log";
}

page 94467 "PB6 TK"
{
    PageType = Document;
    SourceTable = "PB6 DocK";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sub; Rec.Sub) { ApplicationArea = All; }
            part(Lines; "PB6 LinesC") { ApplicationArea = All; SubPageLink = DocNo = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."No." := 'K1'; Log.Add('new ' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('cur ' + Rec."No."); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('ins ' + Rec."No."); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('mod ' + Rec."No."); exit(true); end;

    var
        Log: Codeunit "PB6 Log";
}

page 65348 "PB6 H"
{
    PageType = Card;
    SourceTable = "PB6 DocC";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(C) { ApplicationArea = All; RunObject = page "PB6 TC"; RunPageMode = Create; }
            action(Cd) { ApplicationArea = All; RunObject = page "PB6 TCd"; RunPageMode = Create; }
            action(I) { ApplicationArea = All; RunObject = page "PB6 TI"; RunPageMode = Create; }
            action(Id) { ApplicationArea = All; RunObject = page "PB6 TId"; RunPageMode = Create; }
            action(K) { ApplicationArea = All; RunObject = page "PB6 TK"; RunPageMode = Create; }
        }
    }
}

// Op: R read the part only; T type another key, read the part; S type the same key, read the part.
codeunit 94418 "RPM Create Part Key Start"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PB6 Log";

    local procedure Seed()
    var
        C: Record "PB6 DocC";
        I: Record "PB6 DocI";
        K: Record "PB6 DocK";
        LC: Record "PB6 LineC";
        LI: Record "PB6 LineI";
        N: Integer;
    begin
        C.DeleteAll();
        I.DeleteAll();
        K.DeleteAll();
        LC.DeleteAll();
        LI.DeleteAll();
        LC."Line No." := 10000;
        LC.Txt := 'blank-line';
        LC.Insert();
        LC.DocNo := 'K1';
        LC.Txt := 'k1-line';
        LC.Insert();
        LC.DocNo := 'K2';
        LC.Txt := 'k2-line';
        LC.Insert();
        for N := 0 to 2 do begin
            LI.DocNo := N;
            LI."Line No." := 10000;
            LI.Txt := Format(N) + '-line';
            LI.Insert();
        end;
    end;

    local procedure Go(Target: Text; Op: Text)
    var
        C: TestPage "PB6 TC";
        Cd: TestPage "PB6 TCd";
        I: TestPage "PB6 TI";
        Id: TestPage "PB6 TId";
        K: TestPage "PB6 TK";
        H: TestPage "PB6 H";
    begin
        Log.Reset();
        Seed();
        asserterror begin
            H.OpenEdit();
            case Target of
                'C':
                    begin
                        C.Trap();
                        H.C.Invoke();
                        Log.Add('OPENED');
                        if Op = 'T' then C."No.".SetValue('K2');
                        if Op = 'S' then C."No.".SetValue('K1');
                        Log.Add(StrSubstNo('shown no=%1 lines=%2', C."No.".Value, C.Lines.Txt.Value));
                        Log.Add(StrSubstNo('first=%1 lines=%2', C.Lines.First(), C.Lines.Txt.Value));
                        Log.Rows();
                        Log.Add('CLOSING');
                        C.Close();
                    end;
                'Cd':
                    begin
                        Cd.Trap();
                        H.Cd.Invoke();
                        Log.Add('OPENED');
                        if Op = 'T' then Cd."No.".SetValue('K2');
                        if Op = 'S' then Cd."No.".SetValue('K1');
                        Log.Add(StrSubstNo('shown no=%1 lines=%2', Cd."No.".Value, Cd.Lines.Txt.Value));
                        Log.Add(StrSubstNo('first=%1 lines=%2', Cd.Lines.First(), Cd.Lines.Txt.Value));
                        Log.Rows();
                        Log.Add('CLOSING');
                        Cd.Close();
                    end;
                'I':
                    begin
                        I.Trap();
                        H.I.Invoke();
                        Log.Add('OPENED');
                        if Op = 'T' then I."No.".SetValue(2);
                        if Op = 'S' then I."No.".SetValue(1);
                        Log.Add(StrSubstNo('shown no=%1 lines=%2', I."No.".Value, I.Lines.Txt.Value));
                        Log.Add(StrSubstNo('first=%1 lines=%2', I.Lines.First(), I.Lines.Txt.Value));
                        Log.Rows();
                        Log.Add('CLOSING');
                        I.Close();
                    end;
                'Id':
                    begin
                        Id.Trap();
                        H.Id.Invoke();
                        Log.Add('OPENED');
                        if Op = 'T' then Id."No.".SetValue(2);
                        if Op = 'S' then Id."No.".SetValue(1);
                        Log.Add(StrSubstNo('shown no=%1 lines=%2', Id."No.".Value, Id.Lines.Txt.Value));
                        Log.Add(StrSubstNo('first=%1 lines=%2', Id.Lines.First(), Id.Lines.Txt.Value));
                        Log.Rows();
                        Log.Add('CLOSING');
                        Id.Close();
                    end;
                'K':
                    begin
                        K.Trap();
                        H.K.Invoke();
                        Log.Add('OPENED');
                        if Op = 'T' then K."No.".SetValue('K2');
                        if Op = 'S' then K."No.".SetValue('K1');
                        Log.Add(StrSubstNo('shown no=%1 lines=%2', K."No.".Value, K.Lines.Txt.Value));
                        Log.Add(StrSubstNo('first=%1 lines=%2', K.Lines.First(), K.Lines.Txt.Value));
                        Log.Rows();
                        Log.Add('CLOSING');
                        K.Close();
                    end;
            end;
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected(Target, Op), Log.Get(), Target + '_' + Op);
    end;

    var
        Assert: Codeunit Assert;
        CodeOpenL: Label 'new K1 | cur K1 | ', Locked = true;
        CodeBlankL: Label 'l.get blank-line | l.get blank-line | l.cur blank-line | ', Locked = true;
        K1L: Label 'l.get k1-line | l.get k1-line | l.cur k1-line | ', Locked = true;
        K2L: Label 'l.get k2-line | l.get k2-line | l.cur k2-line | ', Locked = true;
        ShownK1L: Label 'shown no=K1 lines=k1-line | first=Yes lines=k1-line | ', Locked = true;
        ShownK2L: Label 'shown no=K2 lines=k2-line | first=Yes lines=k2-line | ', Locked = true;
        IntOpenL: Label 'new 1 | cur 1 | ', Locked = true;
        One1L: Label 'l.get 1-line | l.get 1-line | l.cur 1-line | ', Locked = true;
        Two2L: Label 'l.get 2-line | l.get 2-line | l.cur 2-line | ', Locked = true;
        Shown1L: Label 'shown no=1 lines=1-line | first=Yes lines=1-line | ', Locked = true;
        Shown2L: Label 'shown no=2 lines=2-line | first=Yes lines=2-line | ', Locked = true;
        OpenedL: Label 'OPENED | ', Locked = true;

    local procedure Stored(Row: Text): Text
    begin
        exit(Row + ' | CLOSING | ' + Row + ' | END=PBSTOP | ');
    end;

    local procedure Expected(Target: Text; Op: Text): Text
    var
        CodeStart: Text;
    begin
        case Target of
            'C', 'K':
                begin
                    CodeStart := CodeOpenL + CodeBlankL + OpenedL;
                    if Op = 'T' then begin
                        if Target = 'C' then
                            exit(CodeStart + CodeBlankL + 'ins K2 | ' + K2L + ShownK2L + Stored('rowC [K2,]'));
                        exit(CodeStart + CodeBlankL + 'ins K2 | ' + K2L + ShownK2L + Stored('rowK [K2,,]'));
                    end;
                    if Target = 'C' then
                        exit(CodeStart + 'ins K1 | ' + K1L + ShownK1L + Stored('rowC [K1,]'));
                    exit(CodeStart + 'ins K1 | ' + K1L + ShownK1L + Stored('rowK [K1,,]'));
                end;
            'Cd':
                begin
                    if Op = 'T' then
                        exit(CodeOpenL + K1L + OpenedL + K2L + 'ins K2 | ' + ShownK2L + Stored('rowC [K2,]'));
                    exit(CodeOpenL + K1L + OpenedL + ShownK1L + 'CLOSING | END=PBSTOP | ');
                end;
            'I', 'Id':
                begin
                    if Op = 'T' then
                        exit(IntOpenL + 'l.get 1-line | l.get 1-line | l.cur 1-line | ' + OpenedL + Two2L + 'ins 2 | ' + Shown2L + Stored('rowI [2,]'))
                        ;
                    if Target = 'I' then
                        exit(IntOpenL + One1L + OpenedL + 'ins 1 | ' + Shown1L + Stored('rowI [1,]'));
                    exit(IntOpenL + One1L + OpenedL + Shown1L + 'CLOSING | END=PBSTOP | ');
                end;
        end;
        Error('No expected log for %1_%2', Target, Op);
    end;

    [Test]
    procedure C_R() begin Go('C', 'R'); end;
    [Test]
    procedure C_T() begin Go('C', 'T'); end;
    [Test]
    procedure C_S() begin Go('C', 'S'); end;
    [Test]
    procedure Cd_R() begin Go('Cd', 'R'); end;
    [Test]
    procedure Cd_T() begin Go('Cd', 'T'); end;
    [Test]
    procedure I_R() begin Go('I', 'R'); end;
    [Test]
    procedure I_T() begin Go('I', 'T'); end;
    [Test]
    procedure Id_R() begin Go('Id', 'R'); end;
    [Test]
    procedure Id_T() begin Go('Id', 'T'); end;
    [Test]
    procedure K_R() begin Go('K', 'R'); end;
    [Test]
    procedure K_T() begin Go('K', 'T'); end;
}
