// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021), the objects of this file
// BC versions: 27.5+
//
// A list of 6 rows whose page action turns MarkedOnly on, then one call of the test (AL Runner issue 10550).
// Names are page_row_steps_call.
// Page: G = OnAfterGetRecord alone, C = with OnAfterGetCurrRecord.
// Row the list stands on: 1u = first row, not marked; 1m = first row, marked; 2m = second row, marked; 3u = third row, not marked.
// Steps, in this order: M = Rec.Get(4) before the save, S = CurrPage.SaveRecord, D = the row of Rec is deleted,
//   then no Update (N), Update(false) (F) or Update(true) (T); n = the step is left out. The name holds them as update, S, D, M.
// The log holds R<n> OnAfterGetRecord, C<n> OnAfterGetCurrRecord, X<n><text> OnClosePage, `end<n>` the end of the action and
//   `at<n>` the row the test reads. A TestPage variable left open runs OnClosePage where its procedure ends.

table 76426 "REC MarkAfter Row"
{
    fields
    {
        field(1; "No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Descr; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { }
    }
}
page 76553 "REC MarkAfter Get"
{
    PageType = List;
    SourceTable = "REC MarkAfter Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Descr; Rec.Descr) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMarked)
            {
                trigger OnAction()
                begin
                    Cell.Run(Rec);
                    if Cell.Saves() then
                        CurrPage.SaveRecord();
                    Cell.Delete(Rec);
                    case Cell.Upd() of
                        'F':
                            CurrPage.Update(false);
                        'T':
                            CurrPage.Update(true);
                    end;
                    Cell.Log('end' + Format(Rec."No."));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Cell.MarkRows(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cell.Log('R' + Format(Rec."No."));
    end;

    trigger OnClosePage()
    begin
        Cell.Log('X' + Format(Rec."No.") + Rec.Descr);
    end;

    var
        Cell: Codeunit "REC MarkAfter Cell";
}
page 76554 "REC MarkAfter Get Curr"
{
    PageType = List;
    SourceTable = "REC MarkAfter Row";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Descr; Rec.Descr) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMarked)
            {
                trigger OnAction()
                begin
                    Cell.Run(Rec);
                    if Cell.Saves() then
                        CurrPage.SaveRecord();
                    Cell.Delete(Rec);
                    case Cell.Upd() of
                        'F':
                            CurrPage.Update(false);
                        'T':
                            CurrPage.Update(true);
                    end;
                    Cell.Log('end' + Format(Rec."No."));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Cell.MarkRows(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cell.Log('R' + Format(Rec."No."));
    end;

    trigger OnClosePage()
    begin
        Cell.Log('X' + Format(Rec."No.") + Rec.Descr);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cell.Log('C' + Format(Rec."No."));
    end;

    var
        Cell: Codeunit "REC MarkAfter Cell";
}
codeunit 76621 "REC MarkAfter Cell"
{
    SingleInstance = true;

    procedure Start(NewPos: Text; NewUpd: Text; NewSave: Boolean; NewDelete: Boolean; NewMove: Boolean)
    var
        Row: Record "REC MarkAfter Row";
        i: Integer;
    begin
        Pos := NewPos;
        UpdText := NewUpd;
        SaveFlag := NewSave;
        DeleteFlag := NewDelete;
        MoveFlag := NewMove;
        LogText := '';
        Row.DeleteAll();
        for i := 1 to 6 do begin
            Row."No." := i;
            Row.Descr := 'r' + Format(i);
            Row.Insert();
        end;
    end;

    procedure MarkRows(var Rec: Record "REC MarkAfter Row")
    var
        i: Integer;
    begin
        for i := 1 to 6 do
            if (i in [4, 6]) or (i = 2) and (Pos <> '1m') or (i = 1) and (Pos = '1m') then begin
                Rec.Get(i);
                Rec.Mark(true);
            end;
        Rec.FindFirst();
    end;

    procedure Run(var Rec: Record "REC MarkAfter Row")
    begin
        LogText := '';
        Rec.MarkedOnly(true);
        if MoveFlag then
            Rec.Get(4);
    end;

    procedure Delete(var Rec: Record "REC MarkAfter Row")
    var
        Other: Record "REC MarkAfter Row";
    begin
        if DeleteFlag and Other.Get(Rec."No.") then
            Other.Delete();
    end;

    procedure Saves(): Boolean
    begin
        exit(SaveFlag);
    end;

    procedure Upd(): Text
    begin
        exit(UpdText);
    end;

    procedure Log(Entry: Text)
    begin
        LogText += Entry + ';';
    end;

    procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, LogText, 'The calls in order');
    end;

    var
        Assert: Codeunit "Assert";
        Pos: Text;
        UpdText: Text;
        LogText: Text;
        SaveFlag: Boolean;
        DeleteFlag: Boolean;
        MoveFlag: Boolean;
}
codeunit 76622 "REC MarkAfter Get Tests"
{
    Subtype = Test;

    [Test]
    procedure G_1u_NnDn_Close()
    begin
        Go('1u', 'N', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1u_NSDn_Close()
    begin
        Go('1u', 'N', true, true, false, 'Close');
        Cell.Check('end1;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1u_TnDn_Close()
    begin
        Go('1u', 'T', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1u_TSDn_Close()
    begin
        Go('1u', 'T', true, true, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1m_Nnnn_Close()
    begin
        Go('1m', 'N', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_NnDn_Close()
    begin
        Go('1m', 'N', false, true, false, 'Close');
        Cell.Check('end1;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_1m_NSnn_Close()
    begin
        Go('1m', 'N', true, false, false, 'Close');
        Cell.Check('end1;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_NSDn_Close()
    begin
        Go('1m', 'N', true, true, false, 'Close');
        Cell.Check('end1;R4;call;R2;X2r2;');
    end;

    [Test]
    procedure G_1m_Fnnn_Close()
    begin
        Go('1m', 'F', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_Tnnn_Close()
    begin
        Go('1m', 'T', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_TnDn_Close()
    begin
        Go('1m', 'T', false, true, false, 'Close');
        Cell.Check('end1;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_1m_TSnn_Close()
    begin
        Go('1m', 'T', true, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_TSDn_Close()
    begin
        Go('1m', 'T', true, true, false, 'Close');
        Cell.Check('end1;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_2m_Nnnn_Close()
    begin
        Go('2m', 'N', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_NnnM_Close()
    begin
        Go('2m', 'N', false, false, true, 'Close');
        Cell.Check('end4;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_NnDn_Close()
    begin
        Go('2m', 'N', false, true, false, 'Close');
        Cell.Check('end2;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_2m_NSnn_Close()
    begin
        Go('2m', 'N', true, false, false, 'Close');
        Cell.Check('end2;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_NSnM_Close()
    begin
        Go('2m', 'N', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_NSDn_Close()
    begin
        Go('2m', 'N', true, true, false, 'Close');
        Cell.Check('end2;R4;call;R1;X1r1;');
    end;

    [Test]
    procedure G_2m_FSnM_First()
    begin
        Go('2m', 'F', true, false, true, 'First');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at2;X2r2;');
    end;

    [Test]
    procedure G_2m_FSnM_Next()
    begin
        Go('2m', 'F', true, false, true, 'Next');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at4;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_Previous()
    begin
        Go('2m', 'F', true, false, true, 'Previous');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;No;at2;X2r2;');
    end;

    [Test]
    procedure G_2m_FSnM_Last()
    begin
        Go('2m', 'F', true, false, true, 'Last');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at6;R6;X6r6;');
    end;

    [Test]
    procedure G_2m_FSnM_Filter()
    begin
        Go('2m', 'F', true, false, true, 'Filter');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;R4;at4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_GoToRecord()
    begin
        Go('2m', 'F', true, false, true, 'GoToRecord');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at4;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_GoToKey()
    begin
        Go('2m', 'F', true, false, true, 'GoToKey');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at4;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_Value()
    begin
        Go('2m', 'F', true, false, true, 'Value');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;at2;X2r2;');
    end;

    [Test]
    procedure G_2m_FSnM_New()
    begin
        Go('2m', 'F', true, false, true, 'New');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;at0;X0;');
    end;

    [Test]
    procedure G_2m_FSnM_Close()
    begin
        Go('2m', 'F', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_Tnnn_Close()
    begin
        Go('2m', 'T', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_TnnM_Close()
    begin
        Go('2m', 'T', false, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_TnDn_Close()
    begin
        Go('2m', 'T', false, true, false, 'Close');
        Cell.Check('end2;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_2m_TSnn_Close()
    begin
        Go('2m', 'T', true, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_TSnM_Close()
    begin
        Go('2m', 'T', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r4;');
    end;

    [Test]
    procedure G_2m_TSDn_Close()
    begin
        Go('2m', 'T', true, true, false, 'Close');
        Cell.Check('end2;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_3u_Nnnn_Close()
    begin
        Go('3u', 'N', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_NnDn_Close()
    begin
        Go('3u', 'N', false, true, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_NSDn_Close()
    begin
        Go('3u', 'N', true, true, false, 'Close');
        Cell.Check('end3;R4;call;R2;X2r2;');
    end;

    [Test]
    procedure G_3u_Tnnn_Close()
    begin
        Go('3u', 'T', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_TnDn_Close()
    begin
        Go('3u', 'T', false, true, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_TSnn_Close()
    begin
        Go('3u', 'T', true, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_TSDn_Close()
    begin
        Go('3u', 'T', true, true, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    local procedure Go(Pos: Text; Upd: Text; Save: Boolean; Delete: Boolean; Move: Boolean; Call: Text)
    var
        Row: Record "REC MarkAfter Row";
        P: TestPage "REC MarkAfter Get";
        i: Integer;
    begin
        Cell.Start(Pos, Upd, Save, Delete, Move);
        P.OpenEdit();
        P.First();
        for i := 2 to RowOf(Pos) do
            P.Next();
        P.ShowMarked.Invoke();
        Cell.Log('call');
        case Call of
            'First':
                Cell.Log(Format(P.First()));
            'Next':
                Cell.Log(Format(P.Next()));
            'Previous':
                Cell.Log(Format(P.Previous()));
            'Last':
                Cell.Log(Format(P.Last()));
            'Filter':
                P.Filter.SetFilter("No.", '4');
            'GoToRecord':
                begin
                    Row.Get(4);
                    Cell.Log(Format(P.GoToRecord(Row)));
                end;
            'GoToKey':
                Cell.Log(Format(P.GoToKey(4)));
            'New':
                P.New();
            'Close':
                begin
                    P.Close();
                    exit;
                end;
        end;
        Cell.Log('at' + P."No.".Value());
    end;

    local procedure RowOf(Pos: Text) RowNo: Integer
    begin
        Evaluate(RowNo, CopyStr(Pos, 1, 1));
    end;

    var
        Cell: Codeunit "REC MarkAfter Cell";
}

codeunit 76625 "REC MarkAfter Get Curr Tests"
{
    Subtype = Test;

    [Test]
    procedure C_1u_Nnnn_Close()
    begin
        Go('1u', 'N', false, false, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_NnDn_Close()
    begin
        Go('1u', 'N', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_NSDn_Close()
    begin
        Go('1u', 'N', true, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_Tnnn_Close()
    begin
        Go('1u', 'T', false, false, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_TnDn_Close()
    begin
        Go('1u', 'T', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_TSnn_Close()
    begin
        Go('1u', 'T', true, false, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_TSDn_Close()
    begin
        Go('1u', 'T', true, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1m_Nnnn_Close()
    begin
        Go('1m', 'N', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;R1;C1;call;X1r1;');
    end;

    [Test]
    procedure C_1m_NnDn_Close()
    begin
        Go('1m', 'N', false, true, false, 'Close');
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_1m_NSDn_Close()
    begin
        Go('1m', 'N', true, true, false, 'Close');
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_1m_Tnnn_Close()
    begin
        Go('1m', 'T', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;R1;C1;call;X1r1;');
    end;

    [Test]
    procedure C_1m_TnDn_Close()
    begin
        Go('1m', 'T', false, true, false, 'Close');
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_1m_TSnn_Close()
    begin
        Go('1m', 'T', true, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;R1;C1;call;X1r1;');
    end;

    [Test]
    procedure C_1m_TSDn_Close()
    begin
        Go('1m', 'T', true, true, false, 'Close');
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_2m_Nnnn_Close()
    begin
        Go('2m', 'N', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_NnnM_Close()
    begin
        Go('2m', 'N', false, false, true, 'Close');
        Cell.Check('end4;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_2m_NnDn_Close()
    begin
        Go('2m', 'N', false, true, false, 'Close');
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_2m_NSDn_Close()
    begin
        Go('2m', 'N', true, true, false, 'Close');
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_First()
    begin
        Go('2m', 'F', true, false, true, 'First');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;Yes;at2;X2r2;');
    end;

    [Test]
    procedure C_2m_FSnM_Next()
    begin
        Go('2m', 'F', true, false, true, 'Next');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;Yes;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_Previous()
    begin
        Go('2m', 'F', true, false, true, 'Previous');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;No;at2;X2r2;');
    end;

    [Test]
    procedure C_2m_FSnM_Last()
    begin
        Go('2m', 'F', true, false, true, 'Last');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;C0;R6;R6;C6;Yes;at6;X6r6;');
    end;

    [Test]
    procedure C_2m_FSnM_Filter()
    begin
        Go('2m', 'F', true, false, true, 'Filter');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_GoToRecord()
    begin
        Go('2m', 'F', true, false, true, 'GoToRecord');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;Yes;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_GoToKey()
    begin
        Go('2m', 'F', true, false, true, 'GoToKey');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;Yes;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_Value()
    begin
        Go('2m', 'F', true, false, true, 'Value');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;at2;X2r2;');
    end;

    [Test]
    procedure C_2m_FSnM_New()
    begin
        Go('2m', 'F', true, false, true, 'New');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;C0;at0;X0;');
    end;

    [Test]
    procedure C_2m_FSnM_Close()
    begin
        Go('2m', 'F', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_Tnnn_Close()
    begin
        Go('2m', 'T', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_TnnM_Close()
    begin
        Go('2m', 'T', false, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_TnDn_Close()
    begin
        Go('2m', 'T', false, true, false, 'Close');
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_2m_TSnn_Close()
    begin
        Go('2m', 'T', true, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_TSnM_Close()
    begin
        Go('2m', 'T', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r4;');
    end;

    [Test]
    procedure C_2m_TSDn_Close()
    begin
        Go('2m', 'T', true, true, false, 'Close');
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_Nnnn_Close()
    begin
        Go('3u', 'N', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_NnDn_Close()
    begin
        Go('3u', 'N', false, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_NSDn_Close()
    begin
        Go('3u', 'N', true, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_3u_Tnnn_Close()
    begin
        Go('3u', 'T', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_TnDn_Close()
    begin
        Go('3u', 'T', false, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_TSnn_Close()
    begin
        Go('3u', 'T', true, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_TSDn_Close()
    begin
        Go('3u', 'T', true, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    local procedure Go(Pos: Text; Upd: Text; Save: Boolean; Delete: Boolean; Move: Boolean; Call: Text)
    var
        Row: Record "REC MarkAfter Row";
        P: TestPage "REC MarkAfter Get Curr";
        i: Integer;
    begin
        Cell.Start(Pos, Upd, Save, Delete, Move);
        P.OpenEdit();
        P.First();
        for i := 2 to RowOf(Pos) do
            P.Next();
        P.ShowMarked.Invoke();
        Cell.Log('call');
        case Call of
            'First':
                Cell.Log(Format(P.First()));
            'Next':
                Cell.Log(Format(P.Next()));
            'Previous':
                Cell.Log(Format(P.Previous()));
            'Last':
                Cell.Log(Format(P.Last()));
            'Filter':
                P.Filter.SetFilter("No.", '4');
            'GoToRecord':
                begin
                    Row.Get(4);
                    Cell.Log(Format(P.GoToRecord(Row)));
                end;
            'GoToKey':
                Cell.Log(Format(P.GoToKey(4)));
            'New':
                P.New();
            'Close':
                begin
                    P.Close();
                    exit;
                end;
        end;
        Cell.Log('at' + P."No.".Value());
    end;

    local procedure RowOf(Pos: Text) RowNo: Integer
    begin
        Evaluate(RowNo, CopyStr(Pos, 1, 1));
    end;

    var
        Cell: Codeunit "REC MarkAfter Cell";
}
