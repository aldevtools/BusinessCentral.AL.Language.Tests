// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables of PartNoRowTables.al; other objects declared in this file
// local object: the host pages and the part page are what the cells measure; the SingleInstance log is owned by
//   the one test codeunit of this file.
// Probe (al-runner issues 11746, 11777): where Next() goes on a part, past its last row and from the line New() started.
// Measured on BC 28.5:
// - Part in a FactBoxes area: Next() past the last row and on an untouched new line answers No and runs nothing. A typed
//   line is never stored: with a row below the one New() was started under, Next() moves there, else the line stays.
// - Part in the content area: Next() past the last row lands on the new line. After a typed line is saved, Next() goes to
//   the row below the one New() was started under, else to the new line, wherever the saved row sorts.
// Log entries are <trigger>=<"Item No.">/<Line>/<Cat> of Rec.
// BC versions: 27-29

codeunit 71030 "PG NR2 N Log"
{
    SingleInstance = true;
    var
        Buf: Text;
    procedure Add(Tag: Text; var Row: Record "PG NR2 Row")
    begin
        Buf += Tag + '=' + StrSubstNo('%1/%2/%3', Row."Item No.", Row.Line, Row.Cat) + ';';
    end;
    procedure Take() Result: Text
    begin
        Result := Buf;
        Buf := '';
    end;
}
page 71009 "PG NR2 N Part"
{
    ApplicationArea = All;
    UsageCategory = None;
    PageType = ListPart;
    SourceTable = "PG NR2 Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Cat; Rec.Cat) { ApplicationArea = All; }
            }
        }
    }
    trigger OnOpenPage() begin L.Add('open', Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin L.Add('new', Rec); end;
    trigger OnAfterGetRecord() begin L.Add('get', Rec); end;
    trigger OnAfterGetCurrRecord() begin L.Add('curr', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin L.Add('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin L.Add('mod', Rec); exit(true); end;
    var
        L: Codeunit "PG NR2 N Log";
}
page 71011 "PG NR2 N CardFB"
{
    ApplicationArea = All;
    UsageCategory = None;
    PageType = Card;
    SourceTable = "PG NR2 Head";
    layout
    {
        area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes) { part(P; "PG NR2 N Part") { ApplicationArea = All; SubPageLink = "Item No." = field("No."); } }
    }
}
page 71017 "PG NR2 N ListFB"
{
    ApplicationArea = All;
    UsageCategory = None;
    PageType = List;
    SourceTable = "PG NR2 Head";
    layout
    {
        area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } }
        area(FactBoxes) { part(P; "PG NR2 N Part") { ApplicationArea = All; SubPageLink = "Item No." = field("No."); } }
    }
}
page 71023 "PG NR2 N CardCt"
{
    ApplicationArea = All;
    UsageCategory = None;
    PageType = Card;
    SourceTable = "PG NR2 Head";
    layout
    {
        area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(P; "PG NR2 N Part") { ApplicationArea = All; SubPageLink = "Item No." = field("No."); } }
    }
}
page 71025 "PG NR2 N DocCt"
{
    ApplicationArea = All;
    UsageCategory = None;
    PageType = Document;
    SourceTable = "PG NR2 Head";
    layout
    {
        area(Content) { group(G) { field(No; Rec."No.") { ApplicationArea = All; } } part(P; "PG NR2 N Part") { ApplicationArea = All; SubPageLink = "Item No." = field("No."); } }
    }
}
codeunit 71038 "PG NR2 N Tests"
{
    Subtype = Test;
    var
        L: Codeunit "PG NR2 N Log";

    local procedure Setup(N: Integer)
    var
        Head: Record "PG NR2 Head";
        Row: Record "PG NR2 Row";
        i: Integer;
    begin
        Head.DeleteAll();
        Row.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        for i := 1 to N do begin
            Row."Item No." := 'H1';
            Row.Line := i;
            Row.Cat := 'R';
            Row.Insert();
        end;
        L.Take();
    end;

    local procedure Rows() R: Text
    var
        Row: Record "PG NR2 Row";
    begin
        if Row.FindSet() then
            repeat
                R += StrSubstNo('%1/%2;', Row.Line, Row.Cat);
            until Row.Next() = 0;
    end;

    [Test]
    procedure CardFB_1_PageNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'No');
        O.Expect('a0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_1_FirstNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '1/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_1_LastNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '1/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_1_NewSetNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'No');
        O.Expect('a2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_1_NewSet5Next()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Line.SetValue(5);
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '5/');
        O.Expect('a2.ans', 'No');
        O.Expect('a2.log', '');
        O.Expect('2.val', '5/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_1_NewNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_1_LastNewSetNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'No');
        O.Expect('a3.log', '');
        O.Expect('3.val', '0/X');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_2_PageNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'Yes');
        O.Expect('a0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_2_FirstNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('1.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_2_LastNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_2_NewSetNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('2.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_2_NewNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardFB_2_LastNewSetNext()
    var
        H: TestPage "PG NR2 N CardFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'No');
        O.Expect('a3.log', '');
        O.Expect('3.val', '0/X');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_1_PageNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'No');
        O.Expect('a0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_1_FirstNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '1/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_1_LastNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '1/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_1_NewSetNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'No');
        O.Expect('a2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_1_NewSet5Next()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Line.SetValue(5);
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '5/');
        O.Expect('a2.ans', 'No');
        O.Expect('a2.log', '');
        O.Expect('2.val', '5/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_1_NewNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_1_LastNewSetNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'No');
        O.Expect('a3.log', '');
        O.Expect('3.val', '0/X');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_2_PageNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'Yes');
        O.Expect('a0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_2_FirstNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('1.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_2_LastNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_2_NewSetNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('2.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_2_NewNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure ListFB_2_LastNewSetNext()
    var
        H: TestPage "PG NR2 N ListFB";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'No');
        O.Expect('a3.log', '');
        O.Expect('3.val', '0/X');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_1_PageNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'Yes');
        O.Expect('a0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_1_FirstNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_1_LastNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_1_NewSetNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/0/X;new=H1/0/;curr=H1/0/;');
        O.Expect('2.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_1_NewSet5Next()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Line.SetValue(5);
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '5/');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/5/;new=H1/0/;curr=H1/0/;');
        O.Expect('2.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;5/;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_1_NewNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_1_LastNewSetNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('0.val', '1/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'Yes');
        O.Expect('a3.log', 'ins=H1/0/X;new=H1/0/;curr=H1/0/;');
        O.Expect('3.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_2_PageNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'Yes');
        O.Expect('a0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_2_FirstNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('1.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_2_LastNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_2_NewSetNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/0/X;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('2.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_2_NewSet5Next()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Line.SetValue(5);
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '5/');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/5/;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('2.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;5/;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_2_NewNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure CardCt_2_LastNewSetNext()
    var
        H: TestPage "PG NR2 N CardCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'Yes');
        O.Expect('a3.log', 'ins=H1/0/X;new=H1/0/;curr=H1/0/;');
        O.Expect('3.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_1_PageNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'Yes');
        O.Expect('a0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_1_FirstNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_1_LastNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_1_NewSetNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/0/X;new=H1/0/;curr=H1/0/;');
        O.Expect('2.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_1_NewSet5Next()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Line.SetValue(5);
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '5/');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/5/;new=H1/0/;curr=H1/0/;');
        O.Expect('2.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;5/;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_1_NewNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_1_LastNewSetNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(1);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('0.val', '1/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'Yes');
        O.Expect('a3.log', 'ins=H1/0/X;new=H1/0/;curr=H1/0/;');
        O.Expect('3.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_2_PageNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('a0.ans', Format(H.P.Next()));
        O.Observe('a0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('a0.ans', 'Yes');
        O.Expect('a0.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_2_FirstNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.First()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', '');
        O.Expect('0.val', '1/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('1.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_2_LastNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('a1.ans', 'Yes');
        O.Expect('a1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_2_NewSetNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '0/X');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/0/X;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('2.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_2_NewSet5Next()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Line.SetValue(5);
        O.Observe('s1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a2.ans', Format(H.P.Next()));
        O.Observe('a2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('s1.log', '');
        O.Expect('1.val', '5/');
        O.Expect('a2.ans', 'Yes');
        O.Expect('a2.log', 'ins=H1/5/;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('2.val', '2/R');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;5/;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_2_NewNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        H.P.New();
        O.Observe('n0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a1.ans', Format(H.P.Next()));
        O.Observe('a1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('n0.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('0.val', '0/');
        O.Expect('a1.ans', 'No');
        O.Expect('a1.log', '');
        O.Expect('1.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '1/R;2/R;');
        O.Verify();
    end;

    [Test]
    procedure DocCt_2_LastNewSetNext()
    var
        H: TestPage "PG NR2 N DocCt";
        Row: Record "PG NR2 Row";
        O: Codeunit "Probe Observer";
    begin
        Setup(2);
        H.OpenEdit();
        O.Observe('open', L.Take());
        O.Observe('f0.ans', Format(H.P.Last()));
        O.Observe('f0.log', L.Take());
        O.Observe('0.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.New();
        O.Observe('n1.log', L.Take());
        O.Observe('1.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        H.P.Cat.SetValue('X');
        O.Observe('s2.log', L.Take());
        O.Observe('2.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('a3.ans', Format(H.P.Next()));
        O.Observe('a3.log', L.Take());
        O.Observe('3.val', Format(H.P.Line.AsInteger()) + '/' + H.P.Cat.Value());
        O.Observe('vlog', L.Take());
        H.Close();
        O.Observe('close', L.Take());
        O.Observe('rows', Rows());
        O.Expect('open', 'open=/0/;get=H1/1/R;get=H1/2/R;get=H1/1/R;get=H1/1/R;curr=H1/1/R;');
        O.Expect('f0.ans', 'Yes');
        O.Expect('f0.log', 'new=H1/0/;curr=H1/0/;get=H1/2/R;get=H1/2/R;curr=H1/2/R;');
        O.Expect('0.val', '2/R');
        O.Expect('n1.log', 'new=H1/0/;curr=H1/0/;');
        O.Expect('1.val', '0/');
        O.Expect('s2.log', '');
        O.Expect('2.val', '0/X');
        O.Expect('a3.ans', 'Yes');
        O.Expect('a3.log', 'ins=H1/0/X;new=H1/0/;curr=H1/0/;');
        O.Expect('3.val', '0/');
        O.Expect('vlog', '');
        O.Expect('close', '');
        O.Expect('rows', '0/X;1/R;2/R;');
        O.Verify();
    end;
}
