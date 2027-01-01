// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): the first call on a linked part of a new record whose link value OnNewRecord sets. Each test asserts the
//   whole log of triggers, part rows read, the call result and stored rows.
// Cells <host><call><rows>: D = Document content part, F = Document FactBox, L = List FactBox; AE = AssertEquals, VA = Value,
//   CA = Caption, PR = Previous, VI = Visible, EN = Enabled, ED = Editable; B = lines with the blank key exist, E = none.
// Measured on 28.5: every first call works on the linked key's lines. In the content part it inserts the host, in a FactBox it does not.
// Not measured: a part that was not loaded at open, a link from RunPageLink alone, CardPart, temporary table, RunModal.

table 94426 "RPM FC Host"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94427 "RPM FC Doc"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Sell-to No."; Code[10]) { }
        field(3; Memo; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94428 "RPM FC Line"
{
    fields
    {
        field(1; CK; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Txt; Text[30]) { }
    }
    keys { key(PK; CK, "Line No.") { Clustered = true; } }
}

codeunit 94421 "RPM FC Log"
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

    procedure Doc(Step: Text; var Rec: Record "RPM FC Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4]', Step, Rec."No.", Rec."Sell-to No.", Rec.Memo));
    end;

    procedure Rows()
    var
        D: Record "RPM FC Doc";
        L: Record "RPM FC Line";
    begin
        if D.FindSet() then
            repeat
                Doc('row', D);
            until D.Next() = 0;
        Add(StrSubstNo('lines=%1', L.Count()));
    end;
}

page 94487 "RPM FC Lines"
{
    PageType = ListPart;
    SourceTable = "RPM FC Line";

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord() begin Log.Add('l.get ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('l.cur ' + Rec.Txt); end;

    var
        Log: Codeunit "RPM FC Log";
}

page 94488 "RPM FC D"
{
    PageType = Document;
    SourceTable = "RPM FC Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
            }
            part(Lines; "RPM FC Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM FC Log";
}

page 94489 "RPM FC F"
{
    PageType = Document;
    SourceTable = "RPM FC Doc";

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "RPM FC Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM FC Log";
}

page 94490 "RPM FC L"
{
    PageType = List;
    SourceTable = "RPM FC Doc";

    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
                field(Memo; Rec.Memo) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "RPM FC Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Sell-to No." := 'H1';
        Log.Doc('new', Rec);
    end;

    trigger OnAfterGetRecord() begin Log.Doc('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM FC Log";
}

page 94491 "RPM FC H"
{
    PageType = Card;
    SourceTable = "RPM FC Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(AD) { ApplicationArea = All; RunObject = page "RPM FC D"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AF) { ApplicationArea = All; RunObject = page "RPM FC F"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AL) { ApplicationArea = All; RunObject = page "RPM FC L"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 94422 "RPM Create Part First Call"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM FC Log";

    local procedure Seed(NoBlank: Boolean)
    var
        H: Record "RPM FC Host";
        D: Record "RPM FC Doc";
        L: Record "RPM FC Line";
    begin
        H.DeleteAll();
        D.DeleteAll();
        L.DeleteAll();
        H."No." := 'H1';
        H.Insert();
        L."Line No." := 10000;
        if not NoBlank then begin
            L.Txt := 'blank-line';
            L.Insert();
        end;
        L.CK := 'H1';
        L.Txt := 'h1-line';
        L.Insert();
    end;

    local procedure Go_D(Call: Text; NoBlank: Boolean; Expected: Text)
    var
        T: TestPage "RPM FC D";
        H: TestPage "RPM FC H";
    begin
        Log.Reset();
        Seed(NoBlank);
        asserterror begin
            H.OpenEdit();
            T.Trap();
            H.AD.Invoke();
            Log.Add('OPENED');
            case Call of
                'AE':
                    begin
                        T.Lines.Txt.AssertEquals('h1-line');
                        Log.Add('first ok');
                    end;
                'VA':
                    begin
                        Log.Add('first=' + T.Lines.Txt.Value);
                    end;
                'CA':
                    begin
                        Log.Add('first=' + T.Lines.Txt.Caption());
                    end;
                'PR':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Previous()));
                    end;
                'VI':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Visible()));
                    end;
                'EN':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Enabled()));
                    end;
                'ED':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Editable()));
                    end;
            end;
            Log.Add('CALLED');
            Log.Add('second=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_F(Call: Text; NoBlank: Boolean; Expected: Text)
    var
        T: TestPage "RPM FC F";
        H: TestPage "RPM FC H";
    begin
        Log.Reset();
        Seed(NoBlank);
        asserterror begin
            H.OpenEdit();
            T.Trap();
            H.AF.Invoke();
            Log.Add('OPENED');
            case Call of
                'AE':
                    begin
                        T.Lines.Txt.AssertEquals('h1-line');
                        Log.Add('first ok');
                    end;
                'VA':
                    begin
                        Log.Add('first=' + T.Lines.Txt.Value);
                    end;
                'CA':
                    begin
                        Log.Add('first=' + T.Lines.Txt.Caption());
                    end;
                'PR':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Previous()));
                    end;
                'VI':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Visible()));
                    end;
                'EN':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Enabled()));
                    end;
                'ED':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Editable()));
                    end;
            end;
            Log.Add('CALLED');
            Log.Add('second=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure Go_L(Call: Text; NoBlank: Boolean; Expected: Text)
    var
        T: TestPage "RPM FC L";
        H: TestPage "RPM FC H";
    begin
        Log.Reset();
        Seed(NoBlank);
        asserterror begin
            H.OpenEdit();
            T.Trap();
            H.AL.Invoke();
            Log.Add('OPENED');
            case Call of
                'AE':
                    begin
                        T.Lines.Txt.AssertEquals('h1-line');
                        Log.Add('first ok');
                    end;
                'VA':
                    begin
                        Log.Add('first=' + T.Lines.Txt.Value);
                    end;
                'CA':
                    begin
                        Log.Add('first=' + T.Lines.Txt.Caption());
                    end;
                'PR':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Previous()));
                    end;
                'VI':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Visible()));
                    end;
                'EN':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Enabled()));
                    end;
                'ED':
                    begin
                        Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Editable()));
                    end;
            end;
            Log.Add('CALLED');
            Log.Add('second=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    [Test]
    procedure DAEB()
    begin
        Go_D('AE', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first ok | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure DAEE()
    begin
        Go_D('AE', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first ok | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure DVAB()
    begin
        Go_D('VA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure DVAE()
    begin
        Go_D('VA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure DCAB()
    begin
        Go_D('CA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Txt | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure DCAE()
    begin
        Go_D('CA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Txt | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure DPRB()
    begin
        Go_D('PR', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=No | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure DPRE()
    begin
        Go_D('PR', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=No | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure DVIB()
    begin
        Go_D('VI', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure DVIE()
    begin
        Go_D('VI', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure DENB()
    begin
        Go_D('EN', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure DENE()
    begin
        Go_D('EN', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure DEDB()
    begin
        Go_D('ED', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure DEDE()
    begin
        Go_D('ED', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure FAEB()
    begin
        Go_F('AE', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first ok | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure FAEE()
    begin
        Go_F('AE', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first ok | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure FVAB()
    begin
        Go_F('VA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=h1-line | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure FVAE()
    begin
        Go_F('VA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=h1-line | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure FCAB()
    begin
        Go_F('CA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Txt | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure FCAE()
    begin
        Go_F('CA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Txt | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure FPRB()
    begin
        Go_F('PR', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure FPRE()
    begin
        Go_F('PR', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure FVIB()
    begin
        Go_F('VI', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure FVIE()
    begin
        Go_F('VI', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure FENB()
    begin
        Go_F('EN', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure FENE()
    begin
        Go_F('EN', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure FEDB()
    begin
        Go_F('ED', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure FEDE()
    begin
        Go_F('ED', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure LAEB()
    begin
        Go_L('AE', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first ok | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure LAEE()
    begin
        Go_L('AE', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first ok | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure LVAB()
    begin
        Go_L('VA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=h1-line | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure LVAE()
    begin
        Go_L('VA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=h1-line | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure LCAB()
    begin
        Go_L('CA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Txt | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure LCAE()
    begin
        Go_L('CA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Txt | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure LPRB()
    begin
        Go_L('PR', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure LPRE()
    begin
        Go_L('PR', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure LVIB()
    begin
        Go_L('VI', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure LVIE()
    begin
        Go_L('VI', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure LENB()
    begin
        Go_L('EN', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure LENE()
    begin
        Go_L('EN', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

    [Test]
    procedure LEDB()
    begin
        Go_L('ED', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | ');
    end;

    [Test]
    procedure LEDE()
    begin
        Go_L('ED', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | ');
    end;

}
