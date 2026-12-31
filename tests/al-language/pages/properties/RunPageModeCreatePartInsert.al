// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): the insert of a new record opened with RunPageMode = Create writes a line into the part's table.
// Cells <where>_<key>_<rows>: the line is written by the page's OnInsertRecord (Page) or the table's OnInsert (Table). S = the link field
//   has a start value from OnNewRecord, K = the key is blank, KA = the insert assigns the key. rows = the part has a line before.
// Measured on 28.5: the first part access after open inserts the host, then reads the lines the insert code wrote.
// Not measured: RunModal, temporary table, two link fields, a key-field RunPageLink start value (only OnNewRecord).

table 65330 "PB4 Cust"
{
    fields { field(1; "No."; Code[10]) { } field(2; Name; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 65331 "PB4 Doc"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Cust Code"; Code[10]) { }
        field(3; Memo; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "PB4 Log";
    begin
        Log.TableInsert(Rec);
    end;
}

table 65332 "PB4 Line"
{
    fields
    {
        field(1; CK; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Txt; Text[30]) { }
    }
    keys { key(PK; CK, "Line No.") { Clustered = true; } }
}

codeunit 65330 "PB4 Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;
        Where: Text;
        LinkKind: Text;

    procedure Reset(NewWhere: Text; NewLink: Text)
    begin
        Entries.Clear();
        Where := NewWhere;
        LinkKind := NewLink;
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

    procedure Doc(Step: Text; var Rec: Record "PB4 Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4]', Step, Rec."No.", Rec."Cust Code", Rec.Memo));
    end;

    procedure TableInsert(var Rec: Record "PB4 Doc")
    begin
        Doc('tableOnInsert', Rec);
        if Where = 'table' then
            Code(Rec);
    end;

    procedure PageInsert(var Rec: Record "PB4 Doc")
    begin
        Doc('ins', Rec);
        if Where = 'page' then
            Code(Rec);
    end;

    local procedure Code(var Rec: Record "PB4 Doc")
    var
        L: Record "PB4 Line";
        C: Record "PB4 Cust";
    begin
        if LinkKind = 'KA' then
            Rec."No." := 'N1';
        if LinkKind = 'S' then
            L.CK := Rec."Cust Code"
        else
            L.CK := Rec."No.";
        L."Line No." := 90000;
        L.Txt := 'by-insert';
        L.Insert();
        if C.Get('H1') then begin
            C.Name := 'renamed';
            C.Modify();
        end;
    end;

    procedure Rows()
    var
        D: Record "PB4 Doc";
        L: Record "PB4 Line";
    begin
        if D.FindSet() then
            repeat
                Doc('docrow', D);
            until D.Next() = 0;
        if L.FindSet() then
            repeat
                Add(StrSubstNo('linerow [%1,%2,%3]', L.CK, L."Line No.", L.Txt));
            until L.Next() = 0;
    end;
}

page 65330 "PB4 Lines"
{
    PageType = ListPart;
    SourceTable = "PB4 Line";

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord() begin Log.Add('l.get ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('l.cur ' + Rec.Txt); end;

    var
        Log: Codeunit "PB4 Log";
}

page 65331 "PB4 Info"
{
    PageType = CardPart;
    SourceTable = "PB4 Cust";

    layout { area(Content) { field(Name; Rec.Name) { ApplicationArea = All; } } }

    trigger OnAfterGetCurrRecord() begin Log.Add('info.cur ' + Rec.Name); end;

    var
        Log: Codeunit "PB4 Log";
}

page 65332 "PB4 TS"
{
    PageType = Document;
    SourceTable = "PB4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(CustCode; Rec."Cust Code") { ApplicationArea = All; }
            part(Lines; "PB4 Lines") { ApplicationArea = All; SubPageLink = CK = field("Cust Code"); }
        }
        area(FactBoxes)
        {
            part(Info; "PB4 Info") { ApplicationArea = All; SubPageLink = "No." = field("Cust Code"); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Cust Code" := 'H1'; Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.PageInsert(Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB4 Log";
}

page 65333 "PB4 TK"
{
    PageType = Document;
    SourceTable = "PB4 Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Memo; Rec.Memo) { ApplicationArea = All; }
            field(CustCode; Rec."Cust Code") { ApplicationArea = All; }
            part(Lines; "PB4 Lines") { ApplicationArea = All; SubPageLink = CK = field("No."); }
        }
        area(FactBoxes)
        {
            part(Info; "PB4 Info") { ApplicationArea = All; SubPageLink = "No." = field("Cust Code"); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.PageInsert(Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB4 Log";
}

page 65334 "PB4 H"
{
    PageType = Card;
    SourceTable = "PB4 Cust";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(S) { ApplicationArea = All; RunObject = page "PB4 TS"; RunPageLink = "Cust Code" = field("No."); RunPageMode = Create; }
            action(K) { ApplicationArea = All; RunObject = page "PB4 TK"; RunPageLink = "Cust Code" = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 65331 "RPM Create Part Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PB4 Log";

    local procedure Seed(Link: Text; Rows: Boolean)
    var
        C: Record "PB4 Cust";
        D: Record "PB4 Doc";
        L: Record "PB4 Line";
    begin
        C.DeleteAll();
        D.DeleteAll();
        L.DeleteAll();
        C."No." := 'H1';
        C.Name := 'original';
        C.Insert();
        if Rows then begin
            if Link = 'S' then
                L.CK := 'H1';
            L."Line No." := 10000;
            L.Txt := 'before';
            L.Insert();
        end;
    end;

    local procedure Go(Where: Text; Link: Text; Rows: Boolean)
    var
        S: TestPage "PB4 TS";
        K: TestPage "PB4 TK";
        H: TestPage "PB4 H";
    begin
        Log.Reset(Where, Link);
        Seed(Link, Rows);
        asserterror begin
            H.OpenEdit();
            if Link = 'S' then begin
                S.Trap();
                H.S.Invoke();
                Log.Add('OPENED');
                Log.Add(StrSubstNo('lines=%1 info=%2', S.Lines.Txt.Value, S.Info.Name.Value));
                S.Memo.SetValue('m');
                Log.Add('SET');
                Log.Add(StrSubstNo('lines=%1 info=%2', S.Lines.Txt.Value, S.Info.Name.Value));
                Log.Add(StrSubstNo('first=%1 lines=%2', S.Lines.First(), S.Lines.Txt.Value));
                Log.Add(StrSubstNo('next=%1 lines=%2', S.Lines.Next(), S.Lines.Txt.Value));
                S.Close();
            end else begin
                K.Trap();
                H.K.Invoke();
                Log.Add('OPENED');
                Log.Add(StrSubstNo('lines=%1 info=%2', K.Lines.Txt.Value, K.Info.Name.Value));
                K.Memo.SetValue('m');
                Log.Add('SET');
                Log.Add(StrSubstNo('no=%1 lines=%2 info=%3', K."No.".Value, K.Lines.Txt.Value, K.Info.Name.Value));
                Log.Add(StrSubstNo('first=%1 lines=%2', K.Lines.First(), K.Lines.Txt.Value));
                Log.Add(StrSubstNo('next=%1 lines=%2', K.Lines.Next(), K.Lines.Txt.Value));
                K.Close();
            end;
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected(Where, Link, Rows), Log.Get(), Where + '_' + Link);
    end;

    var
        Assert: Codeunit Assert;
        NewH1L: Label 'new [,H1,] | cur [,H1,] | ', Locked = true;
        NewBlankL: Label 'new [,,] | cur [,,] | ', Locked = true;
        EmptyL: Label 'l.cur  | l.cur  | l.cur  | ', Locked = true;
        BeforeL: Label 'l.get before | l.get before | l.cur before | ', Locked = true;
        ByInsertL: Label 'l.get by-insert | l.get by-insert | l.cur by-insert | ', Locked = true;
        MixedL: Label 'l.get before | l.get by-insert | l.get before | l.get before | l.cur before | ', Locked = true;
        OpenH1L: Label 'info.cur original | OPENED | ins [,H1,] | tableOnInsert [,H1,] | ', Locked = true;
        OpenBlankL: Label 'info.cur  | OPENED | ins [,,] | ', Locked = true;
        TableBlankL: Label 'tableOnInsert [,,] | ', Locked = true;
        TableN1L: Label 'tableOnInsert [N1,,] | ', Locked = true;
        InfoBlankL: Label 'info.cur  | ', Locked = true;
        EndL: Label 'END=PBSTOP | ', Locked = true;

    local procedure Expected(Where: Text; Link: Text; Rows: Boolean): Text
    begin
        if Link = 'S' then begin
            if Rows then
                exit(NewH1L + BeforeL + OpenH1L + ByInsertL +
                    'info.cur renamed | lines=before info=renamed | SET | lines=before info=renamed | first=Yes lines=before | ' +
                    'l.get by-insert | l.cur by-insert | next=Yes lines=by-insert | ' +
                    'mod [,H1,m] | docrow [,H1,m] | linerow [H1,10000,before] | linerow [H1,90000,by-insert] | ' + EndL);
            exit(NewH1L + EmptyL + OpenH1L + ByInsertL + 'l.get by-insert | l.cur by-insert | ' +
                'info.cur renamed | lines=by-insert info=renamed | SET | lines=by-insert info=renamed | first=Yes lines=by-insert | ' +
                'l.cur  | next=Yes lines= | mod [,H1,m] | docrow [,H1,m] | linerow [H1,90000,by-insert] | ' + EndL);
        end;
        if Link = 'K' then begin
            if Rows then
                exit(NewBlankL + BeforeL + OpenBlankL + TableBlankL + MixedL +
                    InfoBlankL + 'lines=before info= | ' + MixedL +
                    InfoBlankL + 'SET | no= lines=before info= | first=Yes lines=before | ' + ByInsertL + 'next=Yes lines=by-insert | ' +
                    'mod [,,m] | docrow [,,m] | linerow [,10000,before] | linerow [,90000,by-insert] | ' + EndL);
            exit(NewBlankL + EmptyL + OpenBlankL + TableBlankL + ByInsertL +
                InfoBlankL + 'lines=by-insert info= | ' + ByInsertL +
                InfoBlankL + 'SET | no= lines=by-insert info= | first=Yes lines=by-insert | l.cur  | next=Yes lines= | ' +
                'mod [,,m] | docrow [,,m] | linerow [,90000,by-insert] | ' + EndL);
        end;
        if Rows then
            exit(NewBlankL + BeforeL + OpenBlankL + KeyInsertL(Where) +ByInsertL + InfoBlankL + 'lines=by-insert info= | ' + InfoBlankL +
                'SET | no=N1 lines=by-insert info= | first=Yes lines=by-insert | l.cur  | next=Yes lines= | ' +
                'mod [N1,,m] | docrow [N1,,m] | linerow [,10000,before] | linerow [N1,90000,by-insert] | ' + EndL);
        exit(NewBlankL + EmptyL + OpenBlankL + KeyInsertL(Where) +ByInsertL + InfoBlankL + 'lines=by-insert info= | ' + InfoBlankL +
            'SET | no=N1 lines=by-insert info= | first=Yes lines=by-insert | l.cur  | next=Yes lines= | ' +
            'mod [N1,,m] | docrow [N1,,m] | linerow [N1,90000,by-insert] | ' + EndL);
    end;

    local procedure KeyInsertL(Where: Text): Text
    begin
        // The page's OnInsertRecord assigns the key before the table's OnInsert, the table's OnInsert assigns it after logging.
        if Where = 'page' then
            exit(TableN1L);
        exit(TableBlankL);
    end;

    [Test]
    procedure Page_S_norows() begin Go('page', 'S', false); end;
    [Test]
    procedure Page_S_rows() begin Go('page', 'S', true); end;
    [Test]
    procedure Page_K_norows() begin Go('page', 'K', false); end;
    [Test]
    procedure Page_K_rows() begin Go('page', 'K', true); end;
    [Test]
    procedure Page_KA_norows() begin Go('page', 'KA', false); end;
    [Test]
    procedure Page_KA_rows() begin Go('page', 'KA', true); end;
    [Test]
    procedure Table_S_norows() begin Go('table', 'S', false); end;
    [Test]
    procedure Table_S_rows() begin Go('table', 'S', true); end;
    [Test]
    procedure Table_K_norows() begin Go('table', 'K', false); end;
    [Test]
    procedure Table_K_rows() begin Go('table', 'K', true); end;
    [Test]
    procedure Table_KA_norows() begin Go('table', 'KA', false); end;
    [Test]
    procedure Table_KA_rows() begin Go('table', 'KA', true); end;
}
