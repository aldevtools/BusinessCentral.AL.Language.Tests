// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// local object: the page "NLM LI List" and its table are what is under test
// Fixtures used: own objects below (table 85123, log codeunit 85124, page 85125, test codeunit 85126); Assert
// Probe (al-runner issues 11431 and 11425): what a move off the line TestPage.New() started does on a List page.
// Reading of one cell: N = after New(): the row the TestPage shows (No./Note/Oth). S = after the typing on the line: result, shown row,
//   rows changed. M = after the move: its result, shown row, rows changed. C = after Close(): result, rows changed. "rows changed" is the
//   difference to the rows before New(): +Doc/No(Note,Oth) added, ~No changed, cntN = N of the old rows left. In the trigger tests each
//   letter holds the page and table triggers of that step (NRt/NRf = OnNewRecord with BelowxRec, R = OnAfterGetRecord,
//   C = OnAfterGetCurrRecord, IR/MR = OnInsertRecord/OnModifyRecord, INS/MOD/V = table OnInsert/OnModify/OnValidate).
// Label of a cell: move@<rows><cursor><line>. rows = 0..3 rows before New() (B, D, F, Note = n). cursor: F = the row
//   OpenEdit() shows first, M = after one Next(), L = after Last(), G / H = filter No. <> D on the open page, cursor on the first / second shown row. line: U = nothing
//   typed, N = Note typed, K = the key typed.
// Test name: <move>_Untouched or <move>_Typed; Triggers_* and *_Triggers hold the trigger order, apart from the values.
// Facts, page with a repeater: the line New() starts stands below the row the cursor was on. Off an untouched line, Next() answers
//   false and Previous() goes to that row. A typed line is saved by the move.
// Result: measured on a local BC 28.5 (the pull request CI run is the evidence for every version).
table 85123 "NLM LI Row"
{
    fields
    {
        field(1; Doc; Code[10]) { }
        field(2; "No."; Code[10]) { }
        field(3; Note; Text[20]) { trigger OnValidate() var Log: Codeunit "NLM LI Log"; begin Log.Add('V:' + Note); end; }
        field(4; Oth; Text[20]) { }
        field(5; Chk; Text[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
    trigger OnInsert() var Log: Codeunit "NLM LI Log"; begin Log.Add('INS:' + K()); end;
    trigger OnModify() var Log: Codeunit "NLM LI Log"; begin Log.Add('MOD:' + K()); end;
    procedure K(): Text begin exit(Format("No.")); end;
}

codeunit 85124 "NLM LI Log"
{
    SingleInstance = true;
    var
        Entries: Text;

    procedure Add(E: Text) begin Entries += E + ' '; end;
    procedure Take() R: Text begin R := DelChr(Entries, '>', ' '); Entries := ''; end;
}

page 85125 "NLM LI List"
{
    PageType = List;
    SourceTable = "NLM LI Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
                field(Oth; Rec.Oth) { ApplicationArea = All; }
                field(Chk; Rec.Chk) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) var Log: Codeunit "NLM LI Log"; begin Log.Add('NR' + Format(BelowxRec, 0, 9).Substring(1, 1)); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean var Log: Codeunit "NLM LI Log"; begin Log.Add('IR:' + Rec.K()); exit(true); end;
    trigger OnModifyRecord(): Boolean var Log: Codeunit "NLM LI Log"; begin Log.Add('MR:' + Rec.K()); exit(true); end;
    trigger OnAfterGetRecord() var Log: Codeunit "NLM LI Log"; begin Log.Add('R:' + Rec.K()); end;
    trigger OnAfterGetCurrRecord() var Log: Codeunit "NLM LI Log"; begin Log.Add('C:' + Rec.K()); end;
}

codeunit 85126 "NLM LI Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "NLM LI Log";

    [Test]
    procedure Next_Untouched()
    begin
        Assert.AreEqual(
            'Next@3MU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Next@3FU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Next@0FU: N[//] M[N|//|] C[|]',
            Cell('Next', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Next', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Next', 0, 'F', 'U', false),
            'Next_Untouched');
    end;

    [Test]
    procedure Next_Typed()
    begin
        Assert.AreEqual(
            'Next@3MN: N[//] S[|/x/|] M[Y|F/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Next@3FK: N[//] S[|C//|] M[Y|D/n/|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'Next@0FN: N[//] S[|/x/|] M[Y|//|+/(x,)] C[|+/(x,)]',
            Cell('Next', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Next', 3, 'F', 'K', false) +
            ' ;; ' + Cell('Next', 0, 'F', 'N', false),
            'Next_Typed');
    end;

    [Test]
    procedure Previous_Untouched()
    begin
        Assert.AreEqual(
            'Prev@3MU: N[//] M[Y|D/n/|] C[|]' +
            ' ;; ' + 'Prev@3FU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'Prev@0FU: N[//] M[Y|//|] C[|]',
            Cell('Prev', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Prev', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Prev', 0, 'F', 'U', false),
            'Previous_Untouched');
    end;

    [Test]
    procedure Previous_Typed()
    begin
        Assert.AreEqual(
            'Prev@3MN: N[//] S[|/x/|] M[Y|D/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Prev@3FK: N[//] S[|C//|] M[Y|B/n/|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'Prev@0FN: N[//] S[|/x/|] M[Y|//|+/(x,)] C[|+/(x,)]',
            Cell('Prev', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Prev', 3, 'F', 'K', false) +
            ' ;; ' + Cell('Prev', 0, 'F', 'N', false),
            'Previous_Typed');
    end;

    [Test]
    procedure First_Untouched()
    begin
        Assert.AreEqual(
            'First@3MU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'First@3FU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'First@0FU: N[//] M[N|//|] C[|]',
            Cell('First', 3, 'M', 'U', false) +
            ' ;; ' + Cell('First', 3, 'F', 'U', false) +
            ' ;; ' + Cell('First', 0, 'F', 'U', false),
            'First_Untouched');
    end;

    [Test]
    procedure First_Typed()
    begin
        Assert.AreEqual(
            'First@3MN: N[//] S[|/x/|] M[Y|B/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'First@3FK: N[//] S[|C//|] M[Y|B/n/|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'First@0FN: N[//] S[|/x/|] M[N|//|+/(x,)] C[|+/(x,)]',
            Cell('First', 3, 'M', 'N', false) +
            ' ;; ' + Cell('First', 3, 'F', 'K', false) +
            ' ;; ' + Cell('First', 0, 'F', 'N', false),
            'First_Typed');
    end;

    [Test]
    procedure Last_Untouched()
    begin
        Assert.AreEqual(
            'Last@3MU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'Last@3FU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'Last@0FU: N[//] M[N|//|] C[|]',
            Cell('Last', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Last', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Last', 0, 'F', 'U', false),
            'Last_Untouched');
    end;

    [Test]
    procedure Last_Typed()
    begin
        Assert.AreEqual(
            'Last@3MN: N[//] S[|/x/|] M[Y|F/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Last@3FK: N[//] S[|C//|] M[Y|F/n/|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'Last@0FN: N[//] S[|/x/|] M[Y|/x/|+/(x,)] C[|+/(x,)]',
            Cell('Last', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Last', 3, 'F', 'K', false) +
            ' ;; ' + Cell('Last', 0, 'F', 'N', false),
            'Last_Typed');
    end;

    [Test]
    procedure GoToKey_Untouched()
    begin
        Assert.AreEqual(
            'Key@3MU: N[//] M[Y|D/n/|] C[|]' +
            ' ;; ' + 'Key@3FU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Key@0FU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'KeyMiss@3MU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'KeyMiss@3FU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'KeyMiss@0FU: N[//] M[N|//|] C[|]',
            Cell('Key', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Key', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Key', 0, 'F', 'U', false) +
            ' ;; ' + Cell('KeyMiss', 3, 'M', 'U', false) +
            ' ;; ' + Cell('KeyMiss', 3, 'F', 'U', false) +
            ' ;; ' + Cell('KeyMiss', 0, 'F', 'U', false),
            'GoToKey_Untouched');
    end;

    [Test]
    procedure GoToKey_Typed()
    begin
        Assert.AreEqual(
            'Key@3MN: N[//] S[|/x/|] M[Y|D/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Key@3FK: N[//] S[|C//|] M[Y|D/n/|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'Key@0FN: N[//] S[|/x/|] M[N|//|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'KeyMiss@3MN: N[//] S[|/x/|] M[N|/x/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'KeyMiss@3FK: N[//] S[|C//|] M[N|C//|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'KeyMiss@0FN: N[//] S[|/x/|] M[N|//|+/(x,)] C[|+/(x,)]',
            Cell('Key', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Key', 3, 'F', 'K', false) +
            ' ;; ' + Cell('Key', 0, 'F', 'N', false) +
            ' ;; ' + Cell('KeyMiss', 3, 'M', 'N', false) +
            ' ;; ' + Cell('KeyMiss', 3, 'F', 'K', false) +
            ' ;; ' + Cell('KeyMiss', 0, 'F', 'N', false),
            'GoToKey_Typed');
    end;

    [Test]
    procedure GoToRecord_Untouched()
    begin
        Assert.AreEqual(
            'Rec@3MU: N[//] M[Y|D/n/|] C[|]' +
            ' ;; ' + 'Rec@3FU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Rec@0FU: N[//] M[N|//|] C[|]',
            Cell('Rec', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Rec', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Rec', 0, 'F', 'U', false),
            'GoToRecord_Untouched');
    end;

    [Test]
    procedure GoToRecord_Typed()
    begin
        Assert.AreEqual(
            'Rec@3MN: N[//] S[|/x/|] M[Y|D/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Rec@3FK: N[//] S[|C//|] M[Y|D/n/|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'Rec@0FN: N[//] S[|/x/|] M[N|//|+/(x,)] C[|+/(x,)]',
            Cell('Rec', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Rec', 3, 'F', 'K', false) +
            ' ;; ' + Cell('Rec', 0, 'F', 'N', false),
            'GoToRecord_Typed');
    end;

    [Test]
    procedure NewAgain_Untouched()
    begin
        Assert.AreEqual(
            'New@3MU: N[//] M[|//|] C[|]' +
            ' ;; ' + 'New@3FU: N[//] M[|//|] C[|]' +
            ' ;; ' + 'New@0FU: N[//] M[|//|] C[|]',
            Cell('New', 3, 'M', 'U', false) +
            ' ;; ' + Cell('New', 3, 'F', 'U', false) +
            ' ;; ' + Cell('New', 0, 'F', 'U', false),
            'NewAgain_Untouched');
    end;

    [Test]
    procedure NewAgain_Typed()
    begin
        Assert.AreEqual(
            'New@3MN: N[//] S[|/x/|] M[|//|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'New@3FK: N[//] S[|C//|] M[|//|+/C(,)] C[|+/C(,)]' +
            ' ;; ' + 'New@0FN: N[//] S[|/x/|] M[|//|+/(x,)] C[|+/(x,)]',
            Cell('New', 3, 'M', 'N', false) +
            ' ;; ' + Cell('New', 3, 'F', 'K', false) +
            ' ;; ' + Cell('New', 0, 'F', 'N', false),
            'NewAgain_Typed');
    end;

    [Test]
    procedure CloseAndOK_Untouched()
    begin
        Assert.AreEqual(
            'Close@3MU: N[//] M[|]' +
            ' ;; ' + 'Close@3FU: N[//] M[|]' +
            ' ;; ' + 'Close@0FU: N[//] M[|]' +
            ' ;; ' + 'OK@3MU: N[//] M[|]' +
            ' ;; ' + 'OK@3FU: N[//] M[|]' +
            ' ;; ' + 'OK@0FU: N[//] M[|]',
            Cell('Close', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Close', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Close', 0, 'F', 'U', false) +
            ' ;; ' + Cell('OK', 3, 'M', 'U', false) +
            ' ;; ' + Cell('OK', 3, 'F', 'U', false) +
            ' ;; ' + Cell('OK', 0, 'F', 'U', false),
            'CloseAndOK_Untouched');
    end;

    [Test]
    procedure CloseAndOK_Typed()
    begin
        Assert.AreEqual(
            'Close@3MN: N[//] S[|/x/|] M[|+/(x,)]' +
            ' ;; ' + 'Close@3FK: N[//] S[|C//|] M[|+/C(,)]' +
            ' ;; ' + 'Close@0FN: N[//] S[|/x/|] M[|+/(x,)]' +
            ' ;; ' + 'OK@3MN: N[//] S[|/x/|] M[|+/(x,)]' +
            ' ;; ' + 'OK@3FK: N[//] S[|C//|] M[|+/C(,)]' +
            ' ;; ' + 'OK@0FN: N[//] S[|/x/|] M[|+/(x,)]',
            Cell('Close', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Close', 3, 'F', 'K', false) +
            ' ;; ' + Cell('Close', 0, 'F', 'N', false) +
            ' ;; ' + Cell('OK', 3, 'M', 'N', false) +
            ' ;; ' + Cell('OK', 3, 'F', 'K', false) +
            ' ;; ' + Cell('OK', 0, 'F', 'N', false),
            'CloseAndOK_Typed');
    end;

    [Test]
    procedure Triggers_Untouched()
    begin
        Assert.AreEqual(
            'Next@3MU: N[NRt C:] M[] C[]' +
            ' ;; ' + 'Prev@3MU: N[NRt C:] M[R:D R:D C:D] C[]' +
            ' ;; ' + 'First@3MU: N[NRt C:] M[R:B R:B C:B] C[]' +
            ' ;; ' + 'Last@3MU: N[NRt C:] M[NRt C: R:F R:F C:F] C[]' +
            ' ;; ' + 'Key@3MU: N[NRt C:] M[R:B R:B C:B R:D R:D C:D] C[]' +
            ' ;; ' + 'Close@3MU: N[NRt C:] M[]',
            Cell('Next', 3, 'M', 'U', true) +
            ' ;; ' + Cell('Prev', 3, 'M', 'U', true) +
            ' ;; ' + Cell('First', 3, 'M', 'U', true) +
            ' ;; ' + Cell('Last', 3, 'M', 'U', true) +
            ' ;; ' + Cell('Key', 3, 'M', 'U', true) +
            ' ;; ' + Cell('Close', 3, 'M', 'U', true),
            'Triggers_Untouched');
    end;

    [Test]
    procedure Triggers_Typed()
    begin
        Assert.AreEqual(
            'Next@3MN: N[NRt C:] S[V:x] M[IR: INS: R:F R:F C:F] C[]' +
            ' ;; ' + 'Prev@3MN: N[NRt C:] S[V:x] M[IR: INS: R:D R:D C:D] C[]' +
            ' ;; ' + 'First@3MN: N[NRt C:] S[V:x] M[IR: INS: R:B R:B C:B] C[]' +
            ' ;; ' + 'Last@3MN: N[NRt C:] S[V:x] M[IR: INS: NRt C: R:F R:F C:F] C[]' +
            ' ;; ' + 'Key@3MN: N[NRt C:] S[V:x] M[IR: INS: R:B R:B C:B R:D R:D C:D] C[]' +
            ' ;; ' + 'Close@3MN: N[NRt C:] S[V:x] M[IR: INS:]',
            Cell('Next', 3, 'M', 'N', true) +
            ' ;; ' + Cell('Prev', 3, 'M', 'N', true) +
            ' ;; ' + Cell('First', 3, 'M', 'N', true) +
            ' ;; ' + Cell('Last', 3, 'M', 'N', true) +
            ' ;; ' + Cell('Key', 3, 'M', 'N', true) +
            ' ;; ' + Cell('Close', 3, 'M', 'N', true),
            'Triggers_Typed');
    end;

    [Test]
    procedure LastBeforeNew_Last_Values()
    begin
        Assert.AreEqual(
            'Last@3LU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'Last@1LU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'Last@2LU: N[//] M[Y|D/n/|] C[|]',
            Cell('Last', 3, 'L', 'U', false) +
            ' ;; ' + Cell('Last', 1, 'L', 'U', false) +
            ' ;; ' + Cell('Last', 2, 'L', 'U', false),
            'LastBeforeNew_Last_Values');
    end;

    [Test]
    procedure LastBeforeNew_Last_Triggers()
    begin
        Assert.AreEqual(
            'Last@3LU: N[NRt C:] M[NRt C: NRt C: NRt C: R:F R:F C:F] C[]' +
            ' ;; ' + 'Last@1LU: N[NRt C:] M[NRt C: NRt C: NRt C: R:B R:B C:B] C[]' +
            ' ;; ' + 'Last@2LU: N[NRt C:] M[NRt C: NRt C: NRt C: R:D R:D C:D] C[]',
            Cell('Last', 3, 'L', 'U', true) +
            ' ;; ' + Cell('Last', 1, 'L', 'U', true) +
            ' ;; ' + Cell('Last', 2, 'L', 'U', true),
            'LastBeforeNew_Last_Triggers');
    end;

    [Test]
    procedure Filtered_Untouched()
    begin
        Assert.AreEqual(
            'Next@3GU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Prev@3GU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'First@3GU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'Last@3GU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'Key@3GU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Close@3GU: N[//] M[|]' +
            ' ;; ' + 'Next@3HU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Prev@3HU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'First@3HU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'Last@3HU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'Key@3HU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Close@3HU: N[//] M[|]',
            Cell('Next', 3, 'G', 'U', false) +
            ' ;; ' + Cell('Prev', 3, 'G', 'U', false) +
            ' ;; ' + Cell('First', 3, 'G', 'U', false) +
            ' ;; ' + Cell('Last', 3, 'G', 'U', false) +
            ' ;; ' + Cell('Key', 3, 'G', 'U', false) +
            ' ;; ' + Cell('Close', 3, 'G', 'U', false) +
            ' ;; ' + Cell('Next', 3, 'H', 'U', false) +
            ' ;; ' + Cell('Prev', 3, 'H', 'U', false) +
            ' ;; ' + Cell('First', 3, 'H', 'U', false) +
            ' ;; ' + Cell('Last', 3, 'H', 'U', false) +
            ' ;; ' + Cell('Key', 3, 'H', 'U', false) +
            ' ;; ' + Cell('Close', 3, 'H', 'U', false),
            'Filtered_Untouched');
    end;

    [Test]
    procedure Filtered_Typed()
    begin
        Assert.AreEqual(
            'Next@3GN: N[//] S[|/x/|] M[Y|F/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Prev@3GN: N[//] S[|/x/|] M[Y|B/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'First@3GN: N[//] S[|/x/|] M[Y|B/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Last@3GN: N[//] S[|/x/|] M[Y|F/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Key@3GN: N[//] S[|/x/|] M[N|/x/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Close@3GN: N[//] S[|/x/|] M[|+/(x,)]' +
            ' ;; ' + 'Next@3HN: N[//] S[|/x/|] M[Y|//|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Prev@3HN: N[//] S[|/x/|] M[Y|F/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'First@3HN: N[//] S[|/x/|] M[Y|B/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Last@3HN: N[//] S[|/x/|] M[Y|/x/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Key@3HN: N[//] S[|/x/|] M[N|/x/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Close@3HN: N[//] S[|/x/|] M[|+/(x,)]',
            Cell('Next', 3, 'G', 'N', false) +
            ' ;; ' + Cell('Prev', 3, 'G', 'N', false) +
            ' ;; ' + Cell('First', 3, 'G', 'N', false) +
            ' ;; ' + Cell('Last', 3, 'G', 'N', false) +
            ' ;; ' + Cell('Key', 3, 'G', 'N', false) +
            ' ;; ' + Cell('Close', 3, 'G', 'N', false) +
            ' ;; ' + Cell('Next', 3, 'H', 'N', false) +
            ' ;; ' + Cell('Prev', 3, 'H', 'N', false) +
            ' ;; ' + Cell('First', 3, 'H', 'N', false) +
            ' ;; ' + Cell('Last', 3, 'H', 'N', false) +
            ' ;; ' + Cell('Key', 3, 'H', 'N', false) +
            ' ;; ' + Cell('Close', 3, 'H', 'N', false),
            'Filtered_Typed');
    end;

    local procedure Cell(Step: Text; Cnt: Integer; Pos: Text; State: Text; Triggers: Boolean) Result: Text
    var
        P: TestPage "NLM LI List";
        Vals: Text;
        Logs: Text;
        Res: Text;
        R: Record "NLM LI Row";
    begin
        Setup(Cnt);
        P.OpenEdit();
        case Pos of
            'M':
                P.Next();
            'L':
                P.Last();
            'G':
                P.Filter.SetFilter("No.", '<>D');
            'H':
                begin
                    P.Filter.SetFilter("No.", '<>D');
                    P.Next();
                end;
        end;
        Log.Take();
        P.New();
        Logs := 'N[' + Log.Take() + ']';
        Vals := 'N[' + P."No.".Value + '/' + P.Note.Value + '/' + P.Oth.Value + ']';
        if State <> 'U' then begin
            if State = 'K' then
                P."No.".SetValue('C');
            if State = 'N' then
                P.Note.SetValue('x');
            Logs += ' S[' + Log.Take() + ']';
            Vals += ' S[|' + P."No.".Value + '/' + P.Note.Value + '/' + P.Oth.Value + '|' + Diff(Cnt) + ']';
        end;
        case Step of
            'Next':
                Res := YN(P.Next());
            'Prev':
                Res := YN(P.Previous());
            'First':
                Res := YN(P.First());
            'Last':
                Res := YN(P.Last());
            'Key':
                Res := YN(P.GoToKey('D'));
            'KeyMiss':
                Res := YN(P.GoToKey('Q'));
            'Rec':
                begin
                    if R.Get('D') then;
                    R.Doc := 'H1'; R."No." := 'D';
                    Res := YN(P.GoToRecord(R));
                end;
            'New':
                P.New();
            'Close':
                P.Close();
            'OK':
                P.OK().Invoke();
        end;
        Logs += ' M[' + Log.Take() + ']';
        if Step in ['Close', 'OK'] then
            Vals += ' M[' + Res + '|' + Diff(Cnt) + ']'
        else begin
            Vals += ' M[' + Res + '|' + P."No.".Value + '/' + P.Note.Value + '/' + P.Oth.Value + '|' + Diff(Cnt) + ']';
            Log.Take();
            P.Close();
            Logs += ' C[' + Log.Take() + ']';
            Vals += ' C[|' + Diff(Cnt) + ']';
        end;
        if Triggers then
            Result := Step + '@' + Format(Cnt) + Pos + State + ': ' + Logs
        else
            Result := Step + '@' + Format(Cnt) + Pos + State + ': ' + Vals;
    end;

    local procedure Setup(Cnt: Integer)
    var
        R: Record "NLM LI Row";
    begin
        R.DeleteAll(false);
        if Cnt >= 1 then Row('B');
        if Cnt >= 2 then Row('D');
        if Cnt >= 3 then Row('F');
    end;

    local procedure Row(No: Code[10])
    var
        R: Record "NLM LI Row";
    begin
        R.Doc := 'H1';
        R."No." := No;
        R.Note := 'n';
        R.Insert(false);
    end;

    local procedure Diff(Cnt: Integer) D: Text
    var
        R: Record "NLM LI Row";
        N: Integer;
    begin
        if R.FindSet() then
            repeat
                if (R.Doc = 'H1') and (R."No." in ['B', 'D', 'F']) then begin
                    N += 1;
                    if (R.Note <> 'n') or (R.Oth <> '') then
                        D += '~' + R.K() + '(' + R.Note + ',' + R.Oth + ')';
                end else
                    D += '+' + R.Doc + '/' + R.K() + '(' + R.Note + ',' + R.Oth + ')';
            until R.Next() = 0;
        if N <> Cnt then
            D += ' cnt' + Format(N);
    end;

    local procedure YN(V: Boolean): Text
    begin
        if V then
            exit('Y');
        exit('N');
    end;
}
