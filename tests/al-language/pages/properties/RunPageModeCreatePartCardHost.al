// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages and the log codeunit are the facts the cells flip. The tables are those of "RPM Create Part First Call".
// Probe (al-runner 12785): the cells of "RPM Create Part First Call" and "RPM Create Part Other Calls" with PageType = Card instead
//   of Document on the target page, every other object alike. Each test asserts the whole log of triggers, part rows read, the
//   call result and stored rows.
// Cells <host><call><rows>: D = content part of the Card, F = FactBox of the Card; AE = AssertEquals, VA = Value, CA = Caption,
//   PR = Previous, VI = Visible, EN = Enabled, ED = Editable, AC = an action, GK = GoToKey, DD = DrillDown, LU = Lookup,
//   AS = AssistEdit, SV = SetValue, FI = First, NX = Next, LA = Last, NW = New; B = lines with the blank key exist, E = none.
// Measured on 28.5: every cell gives the log of its Document cell.
// The List FactBox cells are not repeated here: "RPM Create Part First Call" holds them.
// Not measured: a part that was not loaded at open, a link from RunPageLink alone, CardPart, temporary table, RunModal.

codeunit 94511 "RPM CC Log"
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

    procedure Line(Step: Text; var Rec: Record "RPM FC Line")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4]', Step, Rec.CK, Rec."Line No.", Rec.Txt));
    end;

    // The stored rows with the number of lines.
    procedure RowsCounted()
    var
        L: Record "RPM FC Line";
    begin
        DocRows();
        Add(StrSubstNo('lines=%1', L.Count()));
    end;

    // The stored rows with every line.
    procedure RowsListed()
    var
        L: Record "RPM FC Line";
    begin
        DocRows();
        if L.FindSet() then
            repeat
                Line('line', L);
            until L.Next() = 0;
    end;

    local procedure DocRows()
    var
        D: Record "RPM FC Doc";
    begin
        if D.FindSet() then
            repeat
                Doc('row', D);
            until D.Next() = 0;
    end;
}

page 94511 "RPM CC First Lines"
{
    PageType = ListPart;
    SourceTable = "RPM FC Line";

    layout { area(Content) { repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord() begin Log.Add('l.get ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('l.cur ' + Rec.Txt); end;

    var
        Log: Codeunit "RPM CC Log";
}

page 94513 "RPM CC First D"
{
    PageType = Card;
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
            part(Lines; "RPM CC First Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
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
        Log: Codeunit "RPM CC Log";
}

page 94514 "RPM CC First F"
{
    PageType = Card;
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
            part(Lines; "RPM CC First Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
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
        Log: Codeunit "RPM CC Log";
}

page 94517 "RPM CC First H"
{
    PageType = Card;
    SourceTable = "RPM FC Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(AD) { ApplicationArea = All; RunObject = page "RPM CC First D"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AF) { ApplicationArea = All; RunObject = page "RPM CC First F"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

page 94512 "RPM CC Other Lines"
{
    PageType = ListPart;
    SourceTable = "RPM FC Line";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Txt; Rec.Txt)
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Log.Line('dd', Rec);
                    end;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Log.Line('lu', Rec);
                        exit(false);
                    end;

                    trigger OnAssistEdit()
                    begin
                        Log.Line('ae', Rec);
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Line('act', Rec);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Line('l.new', Rec); end;
    trigger OnAfterGetRecord() begin Log.Add('l.get ' + Rec.Txt); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('l.cur ' + Rec.Txt); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Line('l.ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Line('l.mod', Rec); exit(true); end;

    var
        Log: Codeunit "RPM CC Log";
}

page 94515 "RPM CC Other D"
{
    PageType = Card;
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
            part(Lines; "RPM CC Other Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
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
        Log: Codeunit "RPM CC Log";
}

page 94516 "RPM CC Other F"
{
    PageType = Card;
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
            part(Lines; "RPM CC Other Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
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
        Log: Codeunit "RPM CC Log";
}

page 94518 "RPM CC Other H"
{
    PageType = Card;
    SourceTable = "RPM FC Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(AD) { ApplicationArea = All; RunObject = page "RPM CC Other D"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AF) { ApplicationArea = All; RunObject = page "RPM CC Other F"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 94512 "RPM Create Part Card Host"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM CC Log";

    local procedure Seed(NoBlank: Boolean; TwoLines: Boolean)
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
        if TwoLines then begin
            L."Line No." := 20000;
            L.Txt := 'h1-two';
            L.Insert();
        end;
    end;

    local procedure FirstD(Call: Text; NoBlank: Boolean; Expected: Text)
    var
        T: TestPage "RPM CC First D";
        H: TestPage "RPM CC First H";
    begin
        Log.Reset();
        Seed(NoBlank, false);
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
                    Log.Add('first=' + T.Lines.Txt.Value);
                'CA':
                    Log.Add('first=' + T.Lines.Txt.Caption());
                'PR':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Previous()));
                'VI':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Visible()));
                'EN':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Enabled()));
                'ED':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Editable()));
            end;
            Log.Add('CALLED');
            Log.Add('second=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.RowsCounted();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    local procedure FirstF(Call: Text; NoBlank: Boolean; Expected: Text)
    var
        T: TestPage "RPM CC First F";
        H: TestPage "RPM CC First H";
    begin
        Log.Reset();
        Seed(NoBlank, false);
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
                    Log.Add('first=' + T.Lines.Txt.Value);
                'CA':
                    Log.Add('first=' + T.Lines.Txt.Caption());
                'PR':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Previous()));
                'VI':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Visible()));
                'EN':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Enabled()));
                'ED':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Txt.Editable()));
            end;
            Log.Add('CALLED');
            Log.Add('second=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.RowsCounted();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected, Log.Get(), 'log');
    end;

    // What every test of the other calls logs up to the open.
    local procedure Opened(): Text
    begin
        exit('new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-two | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ');
    end;

    // The stored lines after the close; FirstLine is the text of the first line of key H1.
    local procedure Lines(NoBlank: Boolean; FirstLine: Text): Text
    var
        Blank: Text;
    begin
        if not NoBlank then
            Blank := 'line [,10000,blank-line] | ';
        exit(Blank + 'line [H1,10000,' + FirstLine + '] | line [H1,20000,h1-two] | ');
    end;

    local procedure OtherD(Call: Text; NoBlank: Boolean; Middle: Text; FirstLine: Text)
    var
        T: TestPage "RPM CC Other D";
        H: TestPage "RPM CC Other H";
    begin
        Log.Reset();
        Seed(NoBlank, true);
        asserterror begin
            H.OpenEdit();
            T.Trap();
            H.AD.Invoke();
            Log.Add('OPENED');
            case Call of
                'AC':
                    T.Lines.Act.Invoke();
                'GK':
                    Log.Add(StrSubstNo('first=%1', T.Lines.GoToKey('H1', 20000)));
                'DD':
                    T.Lines.Txt.Drilldown();
                'LU':
                    T.Lines.Txt.Lookup();
                'AS':
                    T.Lines.Txt.AssistEdit();
                'SV':
                    T.Lines.Txt.SetValue('set');
                'FI':
                    Log.Add(StrSubstNo('first=%1', T.Lines.First()));
                'NX':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Next()));
                'LA':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Last()));
                'NW':
                    T.Lines.New();
            end;
            Log.Add('CALLED');
            Log.Add('second=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.RowsListed();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Opened() + Middle + Lines(NoBlank, FirstLine) + 'END=PBSTOP | ', Log.Get(), 'log');
    end;

    local procedure OtherF(Call: Text; NoBlank: Boolean; Middle: Text)
    var
        T: TestPage "RPM CC Other F";
        H: TestPage "RPM CC Other H";
    begin
        Log.Reset();
        Seed(NoBlank, true);
        asserterror begin
            H.OpenEdit();
            T.Trap();
            H.AF.Invoke();
            Log.Add('OPENED');
            case Call of
                'AC':
                    T.Lines.Act.Invoke();
                'GK':
                    Log.Add(StrSubstNo('first=%1', T.Lines.GoToKey('H1', 20000)));
                'DD':
                    T.Lines.Txt.Drilldown();
                'LU':
                    T.Lines.Txt.Lookup();
                'AS':
                    T.Lines.Txt.AssistEdit();
                'SV':
                    T.Lines.Txt.SetValue('set');
                'FI':
                    Log.Add(StrSubstNo('first=%1', T.Lines.First()));
                'NX':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Next()));
                'LA':
                    Log.Add(StrSubstNo('first=%1', T.Lines.Last()));
                'NW':
                    T.Lines.New();
            end;
            Log.Add('CALLED');
            Log.Add('second=' + T.Lines.Txt.Value);
            T.Close();
            Log.Add('CLOSED');
            Log.RowsListed();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Opened() + Middle + Lines(NoBlank, 'h1-line') + 'END=PBSTOP | ', Log.Get(), 'log');
    end;

    local procedure DAction(NoBlank: Boolean)
    begin
        OtherD('AC', NoBlank, 'ins [,H1,] | l.get h1-line | act [H1,10000,h1-line] | l.get h1-line | l.get h1-line | l.get h1-two | l.get h1-line | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    local procedure FAction(NoBlank: Boolean)
    begin
        OtherF('AC', NoBlank, 'ins [,H1,] | l.get h1-line | act [H1,10000,h1-line] | l.get h1-line | l.get h1-line | l.get h1-two | l.get h1-line | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ');
    end;

    local procedure DMove(Call: Text; NoBlank: Boolean)
    begin
        OtherD(Call, NoBlank, 'ins [,H1,] | l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    local procedure FMove(Call: Text; NoBlank: Boolean)
    begin
        OtherF(Call, NoBlank, 'l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | ');
    end;

    [Test] procedure DAEB() begin FirstD('AE', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first ok | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | '); end;
    [Test] procedure DAEE() begin FirstD('AE', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first ok | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | '); end;
    [Test] procedure DVAB() begin FirstD('VA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | '); end;
    [Test] procedure DVAE() begin FirstD('VA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | '); end;
    [Test] procedure DCAB() begin FirstD('CA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Txt | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | '); end;
    [Test] procedure DCAE() begin FirstD('CA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Txt | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | '); end;
    [Test] procedure DPRB() begin FirstD('PR', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=No | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | '); end;
    [Test] procedure DPRE() begin FirstD('PR', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=No | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | '); end;
    [Test] procedure DVIB() begin FirstD('VI', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | '); end;
    [Test] procedure DVIE() begin FirstD('VI', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | '); end;
    [Test] procedure DENB() begin FirstD('EN', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | '); end;
    [Test] procedure DENE() begin FirstD('EN', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | '); end;
    [Test] procedure DEDB() begin FirstD('ED', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=2 | END=PBSTOP | '); end;
    [Test] procedure DEDE() begin FirstD('ED', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | lines=1 | END=PBSTOP | '); end;
    [Test] procedure FAEB() begin FirstF('AE', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first ok | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | '); end;
    [Test] procedure FAEE() begin FirstF('AE', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first ok | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | '); end;
    [Test] procedure FVAB() begin FirstF('VA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=h1-line | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | '); end;
    [Test] procedure FVAE() begin FirstF('VA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=h1-line | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | '); end;
    [Test] procedure FCAB() begin FirstF('CA', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Txt | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | '); end;
    [Test] procedure FCAE() begin FirstF('CA', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Txt | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | '); end;
    [Test] procedure FPRB() begin FirstF('PR', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | '); end;
    [Test] procedure FPRE() begin FirstF('PR', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | '); end;
    [Test] procedure FVIB() begin FirstF('VI', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | '); end;
    [Test] procedure FVIE() begin FirstF('VI', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | '); end;
    [Test] procedure FENB() begin FirstF('EN', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | '); end;
    [Test] procedure FENE() begin FirstF('EN', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=Yes | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | '); end;
    [Test] procedure FEDB() begin FirstF('ED', false, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=2 | END=PBSTOP | '); end;
    [Test] procedure FEDE() begin FirstF('ED', true, 'new [,H1,] | cur [,H1,] | l.get h1-line | l.get h1-line | l.cur h1-line | OPENED | first=No | CALLED | second=h1-line | CLOSED | lines=1 | END=PBSTOP | '); end;

    [Test] procedure DACB() begin DAction(false); end;
    [Test] procedure DACE() begin DAction(true); end;
    [Test] procedure DGKB() begin DMove('GK', false); end;
    [Test] procedure DGKE() begin DMove('GK', true); end;
    [Test] procedure DDDB() begin OtherD('DD', false, 'ins [,H1,] | dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DDDE() begin OtherD('DD', true, 'ins [,H1,] | dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DLUB() begin OtherD('LU', false, 'ins [,H1,] | lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DLUE() begin OtherD('LU', true, 'ins [,H1,] | lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DASB() begin OtherD('AS', false, 'ins [,H1,] | ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DASE() begin OtherD('AS', true, 'ins [,H1,] | ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DSVB() begin OtherD('SV', false, 'ins [,H1,] | CALLED | second=set | l.mod [H1,10000,set] | CLOSED | row [,H1,] | ', 'set'); end;
    [Test] procedure DSVE() begin OtherD('SV', true, 'ins [,H1,] | CALLED | second=set | l.mod [H1,10000,set] | CLOSED | row [,H1,] | ', 'set'); end;
    [Test] procedure DFIB() begin OtherD('FI', false, 'ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DFIE() begin OtherD('FI', true, 'ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DNXB() begin DMove('NX', false); end;
    [Test] procedure DNXE() begin DMove('NX', true); end;
    [Test] procedure DLAB() begin OtherD('LA', false, 'ins [,H1,] | l.new [H1,0,] | l.cur  | l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DLAE() begin OtherD('LA', true, 'ins [,H1,] | l.new [H1,0,] | l.cur  | l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DNWB() begin OtherD('NW', false, 'ins [,H1,] | l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure DNWE() begin OtherD('NW', true, 'ins [,H1,] | l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | row [,H1,] | ', 'h1-line'); end;
    [Test] procedure FACB() begin FAction(false); end;
    [Test] procedure FACE() begin FAction(true); end;
    [Test] procedure FGKB() begin FMove('GK', false); end;
    [Test] procedure FGKE() begin FMove('GK', true); end;
    [Test] procedure FDDB() begin OtherF('DD', false, 'dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FDDE() begin OtherF('DD', true, 'dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FLUB() begin OtherF('LU', false, 'lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FLUE() begin OtherF('LU', true, 'lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FASB() begin OtherF('AS', false, 'ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FASE() begin OtherF('AS', true, 'ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FSVB() begin OtherF('SV', false, 'ins [,H1,] | CALLED | second=set | CLOSED | row [,H1,] | '); end;
    [Test] procedure FSVE() begin OtherF('SV', true, 'ins [,H1,] | CALLED | second=set | CLOSED | row [,H1,] | '); end;
    [Test] procedure FFIB() begin OtherF('FI', false, 'first=Yes | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FFIE() begin OtherF('FI', true, 'first=Yes | CALLED | second=h1-line | CLOSED | '); end;
    [Test] procedure FNXB() begin FMove('NX', false); end;
    [Test] procedure FNXE() begin FMove('NX', true); end;
    [Test] procedure FLAB() begin FMove('LA', false); end;
    [Test] procedure FLAE() begin FMove('LA', true); end;
    [Test] procedure FNWB() begin OtherF('NW', false, 'l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | '); end;
    [Test] procedure FNWE() begin OtherF('NW', true, 'l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | '); end;
}
