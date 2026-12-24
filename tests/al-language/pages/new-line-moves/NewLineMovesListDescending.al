// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// local object: the page "NLM LD ListDescending" and its table are what is under test
// Fixtures used: own objects below (table 63333, log codeunit 63342, page 63344, test codeunit 63344); Assert
// Probe (al-runner issues 11431 and 11425): what a move off the line TestPage.New() started does on a List page whose SourceTableView sorts descending.
// Reading of one cell: N = after New(): the row the TestPage shows (No./Note/Oth). S = after the typing on the line: result, shown row,
//   rows changed. M = after the move: its result, shown row, rows changed. C = after Close(): result, rows changed. "rows changed" is the
//   difference to the rows before New(): +Doc/No(Note,Oth) added, ~No changed, cntN = N of the old rows left. In the trigger tests each
//   letter holds the page and table triggers of that step (NRt/NRf = OnNewRecord with BelowxRec, R = OnAfterGetRecord,
//   C = OnAfterGetCurrRecord, IR/MR = OnInsertRecord/OnModifyRecord, INS/MOD/V = table OnInsert/OnModify/OnValidate).
// Label of a cell: move@<rows><cursor><line>. rows = 0..3 rows before New() (B, D, F, Note = n). cursor: F = the row
//   OpenEdit() shows first, M = after one Next(), L = after Last(). line: U = nothing
//   typed, N = Note typed, K = the key typed.
// Test name: <move>_Untouched or <move>_Typed; Triggers_* and *_Triggers hold the trigger order, apart from the values.
// Facts, page with a repeater: the line New() starts stands below the row the cursor was on. Off an untouched line, Next() answers
//   false and Previous() goes to that row. A typed line is saved by the move.
// Result: measured on a local BC 28.5 (the pull request CI run is the evidence for every version).
table 63333 "NLM LD Row"
{
    fields
    {
        field(1; Doc; Code[10]) { }
        field(2; "No."; Code[10]) { }
        field(3; Note; Text[20]) { trigger OnValidate() var Log: Codeunit "NLM LD Log"; begin Log.Add('V:' + Note); end; }
        field(4; Oth; Text[20]) { }
        field(5; Chk; Text[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
    trigger OnInsert() var Log: Codeunit "NLM LD Log"; begin Log.Add('INS:' + K()); end;
    trigger OnModify() var Log: Codeunit "NLM LD Log"; begin Log.Add('MOD:' + K()); end;
    procedure K(): Text begin exit(Format("No.")); end;
}

codeunit 63342 "NLM LD Log"
{
    SingleInstance = true;
    var
        Entries: Text;

    procedure Add(E: Text) begin Entries += E + ' '; end;
    procedure Take() R: Text begin R := DelChr(Entries, '>', ' '); Entries := ''; end;
}

page 63344 "NLM LD ListDescending"
{
    PageType = List;
    SourceTable = "NLM LD Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("No.") order(descending);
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
    trigger OnNewRecord(BelowxRec: Boolean) var Log: Codeunit "NLM LD Log"; begin Log.Add('NR' + Format(BelowxRec, 0, 9).Substring(1, 1)); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean var Log: Codeunit "NLM LD Log"; begin Log.Add('IR:' + Rec.K()); exit(true); end;
    trigger OnModifyRecord(): Boolean var Log: Codeunit "NLM LD Log"; begin Log.Add('MR:' + Rec.K()); exit(true); end;
    trigger OnAfterGetRecord() var Log: Codeunit "NLM LD Log"; begin Log.Add('R:' + Rec.K()); end;
    trigger OnAfterGetCurrRecord() var Log: Codeunit "NLM LD Log"; begin Log.Add('C:' + Rec.K()); end;
}

codeunit 63344 "NLM LD Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "NLM LD Log";

    [Test]
    procedure Descending_Untouched()
    begin
        Assert.AreEqual(
            'Next@3MU: N[//] M[N|//|] C[|]' +
            ' ;; ' + 'Prev@3MU: N[//] M[Y|D/n/|] C[|]' +
            ' ;; ' + 'First@3MU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'Last@3MU: N[//] M[Y|B/n/|] C[|]' +
            ' ;; ' + 'Key@3MU: N[//] M[Y|F/n/|] C[|]' +
            ' ;; ' + 'Close@3MU: N[//] M[|]',
            Cell('Next', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Prev', 3, 'M', 'U', false) +
            ' ;; ' + Cell('First', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Last', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Key', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Close', 3, 'M', 'U', false),
            'Descending_Untouched');
    end;

    [Test]
    procedure Descending_Typed()
    begin
        Assert.AreEqual(
            'Next@3MN: N[//] S[|/x/|] M[Y|B/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Prev@3MN: N[//] S[|/x/|] M[Y|D/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'First@3MN: N[//] S[|/x/|] M[Y|F/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Last@3MN: N[//] S[|/x/|] M[Y|B/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Key@3MN: N[//] S[|/x/|] M[Y|F/n/|+/(x,)] C[|+/(x,)]' +
            ' ;; ' + 'Close@3MN: N[//] S[|/x/|] M[|+/(x,)]',
            Cell('Next', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Prev', 3, 'M', 'N', false) +
            ' ;; ' + Cell('First', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Last', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Key', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Close', 3, 'M', 'N', false),
            'Descending_Typed');
    end;

    local procedure Cell(Step: Text; Cnt: Integer; Pos: Text; State: Text; Triggers: Boolean) Result: Text
    var
        P: TestPage "NLM LD ListDescending";
        Vals: Text;
        Logs: Text;
        Res: Text;
        R: Record "NLM LD Row";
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
                Res := YN(P.GoToKey('F'));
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
        R: Record "NLM LD Row";
    begin
        R.DeleteAll(false);
        if Cnt >= 1 then Row('B');
        if Cnt >= 2 then Row('D');
        if Cnt >= 3 then Row('F');
    end;

    local procedure Row(No: Code[10])
    var
        R: Record "NLM LD Row";
    begin
        R.Doc := 'H1';
        R."No." := No;
        R.Note := 'n';
        R.Insert(false);
    end;

    local procedure Diff(Cnt: Integer) D: Text
    var
        R: Record "NLM LD Row";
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
