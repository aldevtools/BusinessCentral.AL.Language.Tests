// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// local object: the page "NLM SL HostedLines" and its table are what is under test
// Fixtures used: own objects below (table 85147, log codeunit 85148, page 85149, test codeunit 85152); Assert
// Probe (al-runner issues 11431 and 11425): what a move off the line TestPage.New() started does on a ListPart page hosted as the lines part of a Document (SubPageLink on a key field, AutoSplitKey, DelayedInsert).
// Reading of one cell: N = after New(): the row the TestPage shows (No./Note/Oth). S = after the typing on the line: result, shown row,
//   rows changed. M = after the move: its result, shown row, rows changed. C = after Close(): result, rows changed. "rows changed" is the
//   difference to the rows before New(): +Doc/No(Note,Oth) added, ~No changed, cntN = N of the old rows left. In the trigger tests each
//   letter holds the page and table triggers of that step (NRt/NRf = OnNewRecord with BelowxRec, R = OnAfterGetRecord,
//   C = OnAfterGetCurrRecord, IR/MR = OnInsertRecord/OnModifyRecord, INS/MOD/V = table OnInsert/OnModify/OnValidate).
// Label of a cell: move@<rows><cursor><line>. rows = 0..3 rows before New() (10000, 20000, 30000, Note = n). cursor: F = the row
//   OpenEdit() shows first, M = after one Next(), L = after Last(). line: U = nothing
//   typed, N = Note typed, K = the key typed.
// Test name: <move>_Untouched or <move>_Typed; Triggers_* and *_Triggers hold the trigger order, apart from the values.
// Facts, page with a repeater: the line New() starts stands below the row the cursor was on. Off an untouched line, Next() answers
//   false and Previous() goes to that row. A typed line is saved by the move.
// Result: measured on a local BC 28.5 (the pull request CI run is the evidence for every version).
table 85147 "NLM SL Row"
{
    fields
    {
        field(1; Doc; Code[10]) { }
        field(2; "No."; Integer) { }
        field(3; Note; Text[20]) { trigger OnValidate() var Log: Codeunit "NLM SL Log"; begin Log.Add('V:' + Note); end; }
        field(4; Oth; Text[20]) { }
        field(5; Chk; Text[20]) { }
    }
    keys { key(PK; Doc, "No.") { Clustered = true; } }
    trigger OnInsert() var Log: Codeunit "NLM SL Log"; begin Log.Add('INS:' + K()); end;
    trigger OnModify() var Log: Codeunit "NLM SL Log"; begin Log.Add('MOD:' + K()); end;
    procedure K(): Text begin exit(Format("No.")); end;
}

codeunit 85148 "NLM SL Log"
{
    SingleInstance = true;
    var
        Entries: Text;

    procedure Add(E: Text) begin Entries += E + ' '; end;
    procedure Take() R: Text begin R := DelChr(Entries, '>', ' '); Entries := ''; end;
}

page 85149 "NLM SL HostedLines"
{
    PageType = ListPart;
    SourceTable = "NLM SL Row";
    ApplicationArea = All;
    UsageCategory = None;
    AutoSplitKey = true;
    DelayedInsert = true;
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
    trigger OnNewRecord(BelowxRec: Boolean) var Log: Codeunit "NLM SL Log"; begin Log.Add('NR' + Format(BelowxRec, 0, 9).Substring(1, 1)); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean var Log: Codeunit "NLM SL Log"; begin Log.Add('IR:' + Rec.K()); exit(true); end;
    trigger OnModifyRecord(): Boolean var Log: Codeunit "NLM SL Log"; begin Log.Add('MR:' + Rec.K()); exit(true); end;
    trigger OnAfterGetRecord() var Log: Codeunit "NLM SL Log"; begin Log.Add('R:' + Rec.K()); end;
    trigger OnAfterGetCurrRecord() var Log: Codeunit "NLM SL Log"; begin Log.Add('C:' + Rec.K()); end;
}

table 85150 "NLM SL Head"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 85151 "NLM SL Host"
{
    PageType = Document;
    SourceTable = "NLM SL Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            group(H) { field("No."; Rec."No.") { ApplicationArea = All; } }
            part(Lines; "NLM SL HostedLines") { ApplicationArea = All; SubPageLink = Doc = field("No."); }
        }
    }
}

codeunit 85152 "NLM SL Moves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "NLM SL Log";

    [Test]
    procedure Previous_Untouched()
    begin
        Assert.AreEqual(
            'Prev@3MU: N[0//] M[Y|20000/n/|] C[|]' +
            ' ;; ' + 'Prev@3FU: N[0//] M[Y|10000/n/|] C[|]' +
            ' ;; ' + 'Prev@0FU: N[0//] M[Y|0//|] C[|]',
            Cell('Prev', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Prev', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Prev', 0, 'F', 'U', false),
            'Previous_Untouched');
    end;

    [Test]
    procedure Last_Untouched()
    begin
        Assert.AreEqual(
            'Last@3MU: N[0//] M[Y|30000/n/|] C[|]' +
            ' ;; ' + 'Last@3FU: N[0//] M[Y|30000/n/|] C[|]' +
            ' ;; ' + 'Last@0FU: N[0//] M[N|0//|] C[|]',
            Cell('Last', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Last', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Last', 0, 'F', 'U', false),
            'Last_Untouched');
    end;

    [Test]
    procedure GoToKey_Untouched()
    begin
        Assert.AreEqual(
            'Key@3MU: N[0//] M[Y|20000/n/|] C[|]' +
            ' ;; ' + 'Key@3FU: N[0//] M[N|0//|] C[|]' +
            ' ;; ' + 'Key@0FU: N[0//] M[N|0//|] C[|]' +
            ' ;; ' + 'KeyMiss@3MU: N[0//] M[N|0//|] C[|]' +
            ' ;; ' + 'KeyMiss@3FU: N[0//] M[N|0//|] C[|]' +
            ' ;; ' + 'KeyMiss@0FU: N[0//] M[N|0//|] C[|]',
            Cell('Key', 3, 'M', 'U', false) +
            ' ;; ' + Cell('Key', 3, 'F', 'U', false) +
            ' ;; ' + Cell('Key', 0, 'F', 'U', false) +
            ' ;; ' + Cell('KeyMiss', 3, 'M', 'U', false) +
            ' ;; ' + Cell('KeyMiss', 3, 'F', 'U', false) +
            ' ;; ' + Cell('KeyMiss', 0, 'F', 'U', false),
            'GoToKey_Untouched');
    end;

    [Test]
    procedure Next_Typed()
    begin
        Assert.AreEqual(
            'Next@3MN: N[0//] S[|0/x/|] M[Y|30000/n/|+H1/25000(x,)] C[|+H1/25000(x,)]' +
            ' ;; ' + 'Next@3FK: N[0//] S[|15000//|] M[Y|20000/n/|+H1/15000(,)] C[|+H1/15000(,)]' +
            ' ;; ' + 'Next@0FN: N[0//] S[|0/x/|] M[Y|0//|~20000(x,) cnt1] C[|~20000(x,) cnt1]',
            Cell('Next', 3, 'M', 'N', false) +
            ' ;; ' + Cell('Next', 3, 'F', 'K', false) +
            ' ;; ' + Cell('Next', 0, 'F', 'N', false),
            'Next_Typed');
    end;

    [Test]
    procedure LastBeforeNew_Last_Values()
    begin
        Assert.AreEqual(
            'Last@3LU: N[0//] M[Y|30000/n/|] C[|]',
            Cell('Last', 3, 'L', 'U', false),
            'LastBeforeNew_Last_Values');
    end;

    [Test]
    procedure LastBeforeNew_Last_Triggers()
    begin
        Assert.AreEqual(
            'Last@3LU: N[NRt C:0] M[NRt C:0 NRt C:0 NRt C:0 R:30000 R:30000 C:30000] C[]',
            Cell('Last', 3, 'L', 'U', true),
            'LastBeforeNew_Last_Triggers');
    end;

    local procedure Cell(Step: Text; Cnt: Integer; Pos: Text; State: Text; Triggers: Boolean) Result: Text
    var
        P: TestPage "NLM SL Host";
        Vals: Text;
        Logs: Text;
        Res: Text;
        R: Record "NLM SL Row";
    begin
        Setup(Cnt);
        P.OpenEdit();
        case Pos of
            'M':
                P.Lines.Next();
            'L':
                P.Lines.Last();
            'G':
                P.Lines.Filter.SetFilter("No.", '<>D');
            'H':
                begin
                    P.Lines.Filter.SetFilter("No.", '<>D');
                    P.Lines.Next();
                end;
        end;
        Log.Take();
        P.Lines.New();
        Logs := 'N[' + Log.Take() + ']';
        Vals := 'N[' + P.Lines."No.".Value + '/' + P.Lines.Note.Value + '/' + P.Lines.Oth.Value + ']';
        if State <> 'U' then begin
            if State = 'K' then
                P.Lines."No.".SetValue(15000);
            if State = 'N' then
                P.Lines.Note.SetValue('x');
            Logs += ' S[' + Log.Take() + ']';
            Vals += ' S[|' + P.Lines."No.".Value + '/' + P.Lines.Note.Value + '/' + P.Lines.Oth.Value + '|' + Diff(Cnt) + ']';
        end;
        case Step of
            'Next':
                Res := YN(P.Lines.Next());
            'Prev':
                Res := YN(P.Lines.Previous());
            'First':
                Res := YN(P.Lines.First());
            'Last':
                Res := YN(P.Lines.Last());
            'Key':
                Res := YN(P.Lines.GoToKey('H1', 20000));
            'KeyMiss':
                Res := YN(P.Lines.GoToKey('H1', 99000));
            'Rec':
                begin
                    if R.Get('H1', 20000) then;
                    R.Doc := 'H1'; R."No." := 20000;
                    Res := YN(P.Lines.GoToRecord(R));
                end;
            'New':
                P.Lines.New();
            'Close':
                P.Close();
            'OK':
                P.OK().Invoke();
        end;
        Logs += ' M[' + Log.Take() + ']';
        if Step in ['Close', 'OK'] then
            Vals += ' M[' + Res + '|' + Diff(Cnt) + ']'
        else begin
            Vals += ' M[' + Res + '|' + P.Lines."No.".Value + '/' + P.Lines.Note.Value + '/' + P.Lines.Oth.Value + '|' + Diff(Cnt) + ']';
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
        H: Record "NLM SL Head";
        R: Record "NLM SL Row";
    begin
        R.DeleteAll(false);
        H.DeleteAll(false);
        H."No." := 'H1';
        H.Insert(false);
        if Cnt >= 1 then Row(10000);
        if Cnt >= 2 then Row(20000);
        if Cnt >= 3 then Row(30000);
    end;

    local procedure Row(No: Integer)
    var
        R: Record "NLM SL Row";
    begin
        R.Doc := 'H1';
        R."No." := No;
        R.Note := 'n';
        R.Insert(false);
    end;

    local procedure Diff(Cnt: Integer) D: Text
    var
        R: Record "NLM SL Row";
        N: Integer;
    begin
        if R.FindSet() then
            repeat
                if (R.Doc = 'H1') and (R."No." in [10000, 20000, 30000]) then begin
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
