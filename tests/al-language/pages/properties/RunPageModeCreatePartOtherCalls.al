// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages and the log codeunit are the facts the cells flip. The tables are those of "RPM Create Part First Call".
// Probe (al-runner 12785): more first calls on a linked part of a new record whose link value OnNewRecord sets. Each test asserts the
//   whole log of triggers, part rows read, the call result and stored rows.
// Cells <host><call><rows>: D = Document content part, F = Document FactBox; AC = an action, GK = GoToKey, DD = DrillDown,
//   LU = Lookup, AS = AssistEdit, SV = SetValue, FI = First, NX = Next, LA = Last, NW = New; B = lines with the blank key exist,
//   E = none.
// Measured on 28.5: in the content part every call stores the host first. In a FactBox only the action and SetValue store it.
// Not measured: a part that was not loaded at open, a link from RunPageLink alone, CardPart, temporary table, RunModal.

codeunit 94423 "RPM FO Log"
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

    procedure Rows()
    var
        D: Record "RPM FC Doc";
        L: Record "RPM FC Line";
    begin
        if D.FindSet() then
            repeat
                Doc('row', D);
            until D.Next() = 0;
        if L.FindSet() then
            repeat
                Line('line', L);
            until L.Next() = 0;
    end;
}

page 94492 "RPM FO Lines"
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
        Log: Codeunit "RPM FO Log";
}

page 94493 "RPM FO D"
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
            part(Lines; "RPM FO Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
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
        Log: Codeunit "RPM FO Log";
}

page 94494 "RPM FO F"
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
            part(Lines; "RPM FO Lines") { ApplicationArea = All; SubPageLink = CK = field("Sell-to No."); }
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
        Log: Codeunit "RPM FO Log";
}

page 94495 "RPM FO H"
{
    PageType = Card;
    SourceTable = "RPM FC Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(AD) { ApplicationArea = All; RunObject = page "RPM FO D"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(AF) { ApplicationArea = All; RunObject = page "RPM FO F"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 94424 "RPM Create Part Other Calls"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM FO Log";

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
        L."Line No." := 20000;
        L.Txt := 'h1-two';
        L.Insert();
    end;

    // What every test logs up to the open.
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

    local procedure Go_D(Call: Text; NoBlank: Boolean; Middle: Text; FirstLine: Text)
    var
        T: TestPage "RPM FO D";
        H: TestPage "RPM FO H";
    begin
        Log.Reset();
        Seed(NoBlank);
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
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Opened() + Middle + Lines(NoBlank, FirstLine) + 'END=PBSTOP | ', Log.Get(), 'log');
    end;

    local procedure Go_F(Call: Text; NoBlank: Boolean; Middle: Text)
    var
        T: TestPage "RPM FO F";
        H: TestPage "RPM FO H";
    begin
        Log.Reset();
        Seed(NoBlank);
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
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Opened() + Middle + Lines(NoBlank, 'h1-line') + 'END=PBSTOP | ', Log.Get(), 'log');
    end;

    local procedure DAction(NoBlank: Boolean)
    begin
        Go_D('AC', NoBlank, 'ins [,H1,] | l.get h1-line | act [H1,10000,h1-line] | l.get h1-line | l.get h1-line | l.get h1-two | l.get h1-line | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    local procedure FAction(NoBlank: Boolean)
    begin
        Go_F('AC', NoBlank, 'ins [,H1,] | l.get h1-line | act [H1,10000,h1-line] | l.get h1-line | l.get h1-line | l.get h1-two | l.get h1-line | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ');
    end;

    local procedure DMove(Call: Text; NoBlank: Boolean)
    begin
        Go_D(Call, NoBlank, 'ins [,H1,] | l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    local procedure FMove(Call: Text; NoBlank: Boolean)
    begin
        Go_F(Call, NoBlank, 'l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | ');
    end;

    [Test]
    procedure DACB()
    begin
        DAction(false);
    end;

    [Test]
    procedure DACE()
    begin
        DAction(true);
    end;

    [Test]
    procedure DGKB()
    begin
        DMove('GK', false);
    end;

    [Test]
    procedure DGKE()
    begin
        DMove('GK', true);
    end;

    [Test]
    procedure DDDB()
    begin
        Go_D('DD', false, 'ins [,H1,] | dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DDDE()
    begin
        Go_D('DD', true, 'ins [,H1,] | dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DLUB()
    begin
        Go_D('LU', false, 'ins [,H1,] | lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DLUE()
    begin
        Go_D('LU', true, 'ins [,H1,] | lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DASB()
    begin
        Go_D('AS', false, 'ins [,H1,] | ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DASE()
    begin
        Go_D('AS', true, 'ins [,H1,] | ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DSVB()
    begin
        Go_D('SV', false, 'ins [,H1,] | CALLED | second=set | l.mod [H1,10000,set] | CLOSED | row [,H1,] | ', 'set');
    end;

    [Test]
    procedure DSVE()
    begin
        Go_D('SV', true, 'ins [,H1,] | CALLED | second=set | l.mod [H1,10000,set] | CLOSED | row [,H1,] | ', 'set');
    end;

    [Test]
    procedure DFIB()
    begin
        Go_D('FI', false, 'ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DFIE()
    begin
        Go_D('FI', true, 'ins [,H1,] | first=Yes | CALLED | second=h1-line | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DNXB()
    begin
        DMove('NX', false);
    end;

    [Test]
    procedure DNXE()
    begin
        DMove('NX', true);
    end;

    [Test]
    procedure DLAB()
    begin
        Go_D('LA', false, 'ins [,H1,] | l.new [H1,0,] | l.cur  | l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DLAE()
    begin
        Go_D('LA', true, 'ins [,H1,] | l.new [H1,0,] | l.cur  | l.get h1-two | l.get h1-two | l.cur h1-two | first=Yes | CALLED | second=h1-two | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DNWB()
    begin
        Go_D('NW', false, 'ins [,H1,] | l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure DNWE()
    begin
        Go_D('NW', true, 'ins [,H1,] | l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | row [,H1,] | ', 'h1-line');
    end;

    [Test]
    procedure FACB()
    begin
        FAction(false);
    end;

    [Test]
    procedure FACE()
    begin
        FAction(true);
    end;

    [Test]
    procedure FGKB()
    begin
        FMove('GK', false);
    end;

    [Test]
    procedure FGKE()
    begin
        FMove('GK', true);
    end;

    [Test]
    procedure FDDB()
    begin
        Go_F('DD', false, 'dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FDDE()
    begin
        Go_F('DD', true, 'dd [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FLUB()
    begin
        Go_F('LU', false, 'lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FLUE()
    begin
        Go_F('LU', true, 'lu [H1,10000,h1-line] | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FASB()
    begin
        Go_F('AS', false, 'ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FASE()
    begin
        Go_F('AS', true, 'ae [H1,10000,h1-line] | l.get h1-line | l.cur h1-line | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FSVB()
    begin
        Go_F('SV', false, 'ins [,H1,] | CALLED | second=set | CLOSED | row [,H1,] | ');
    end;

    [Test]
    procedure FSVE()
    begin
        Go_F('SV', true, 'ins [,H1,] | CALLED | second=set | CLOSED | row [,H1,] | ');
    end;

    [Test]
    procedure FFIB()
    begin
        Go_F('FI', false, 'first=Yes | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FFIE()
    begin
        Go_F('FI', true, 'first=Yes | CALLED | second=h1-line | CLOSED | ');
    end;

    [Test]
    procedure FNXB()
    begin
        FMove('NX', false);
    end;

    [Test]
    procedure FNXE()
    begin
        FMove('NX', true);
    end;

    [Test]
    procedure FLAB()
    begin
        FMove('LA', false);
    end;

    [Test]
    procedure FLAE()
    begin
        FMove('LA', true);
    end;

    [Test]
    procedure FNWB()
    begin
        Go_F('NW', false, 'l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | ');
    end;

    [Test]
    procedure FNWE()
    begin
        Go_F('NW', true, 'l.new [H1,0,] | l.cur  | CALLED | second= | CLOSED | ');
    end;
}
