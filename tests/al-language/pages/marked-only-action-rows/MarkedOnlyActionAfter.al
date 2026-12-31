// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021), the objects of this file
// BC versions: 27.5+
// local object: the page triggers and the action are what the tests check.
//
// A list of 6 rows whose page action turns MarkedOnly on, then one call of the test (AL Runner issue 10550).
// Names are page_row_steps_call.
// Page: G = OnAfterGetRecord alone, C = with OnAfterGetCurrRecord.
// Row the list stands on: 1u = first row, not marked; 1m = first row, marked; 2m = second row, marked; 3u = third row, not marked.
// Steps, in this order: M = Rec.Get(4) before the save, S = CurrPage.SaveRecord, D = the row of Rec is deleted,
//   then no Update (N), Update(false) (F) or Update(true) (T); n = the step is left out. The name holds them as update, S, D, M.
// The log holds R<n> OnAfterGetRecord, C<n> OnAfterGetCurrRecord, X<n><text> OnClosePage, `end<n>` the end of the action and
//   `at<n>` the row the test reads. A TestPage variable left open runs OnClosePage where its procedure ends.
// The last tests change the view while the list is read again, from row 2 of the list. Names are page_shape_marked rows_Close.
// Shape: Unmark = OnAfterGetRecord unmarks row 2, Filter = it filters row 2 out (6 rows, 1 or 3 of them marked, row 2 first);
//   Range = the list opens on rows 1 to 5 of 30, the action takes that filter off (rows 2 to 20, 21 or 22 are marked).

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
page 76555 "REC MarkAfter Refresh"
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
                    Armed := true;
                    Cell.ShowMarked(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Cell.OpenRefresh(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cell.Log('R' + Format(Rec."No."));
        if Armed then
            Cell.DropRow(Rec);
    end;

    trigger OnClosePage()
    begin
        Cell.Log('X' + Format(Rec."No.") + Rec.Descr);
    end;

    var
        Cell: Codeunit "REC MarkAfter Cell";
        Armed: Boolean;
}
page 76556 "REC MarkAfter Refresh Curr"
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
                    Armed := true;
                    Cell.ShowMarked(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Cell.OpenRefresh(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cell.Log('R' + Format(Rec."No."));
        if Armed then
            Cell.DropRow(Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cell.Log('C' + Format(Rec."No."));
    end;

    trigger OnClosePage()
    begin
        Cell.Log('X' + Format(Rec."No.") + Rec.Descr);
    end;

    var
        Cell: Codeunit "REC MarkAfter Cell";
        Armed: Boolean;
}
codeunit 76621 "REC MarkAfter Cell"
{
    SingleInstance = true;

    procedure Start(NewPos: Text; NewUpd: Text; NewSave: Boolean; NewDelete: Boolean; NewMove: Boolean)
    begin
        Pos := NewPos;
        UpdText := NewUpd;
        SaveFlag := NewSave;
        DeleteFlag := NewDelete;
        MoveFlag := NewMove;
        InsertRows(6);
    end;

    procedure StartRefresh(NewShape: Text; RowCount: Integer; NewMarks: Integer)
    begin
        Shape := NewShape;
        Marks := NewMarks;
        InsertRows(RowCount);
    end;

    local procedure InsertRows(RowCount: Integer)
    var
        Row: Record "REC MarkAfter Row";
        i: Integer;
    begin
        LogText := '';
        Row.DeleteAll();
        for i := 1 to RowCount do begin
            Row."No." := i;
            Row.Descr := 'r' + Format(i);
            Row.Insert();
        end;
    end;

    procedure OpenRefresh(var Rec: Record "REC MarkAfter Row")
    var
        i: Integer;
    begin
        for i := 1 to Marks do begin
            if Shape = 'Range' then
                Rec.Get(i + 1)
            else
                Rec.Get(2 * i);
            Rec.Mark(true);
        end;
        if Shape = 'Range' then
            Rec.SetRange("No.", 1, 5);
        Rec.FindFirst();
    end;

    procedure ShowMarked(var Rec: Record "REC MarkAfter Row")
    begin
        LogText := '';
        if Shape = 'Range' then
            Rec.SetRange("No.");
        Rec.MarkedOnly(true);
    end;

    procedure DropRow(var Rec: Record "REC MarkAfter Row")
    begin
        if Rec."No." = 2 then
            case Shape of
                'Unmark':
                    Rec.Mark(false);
                'Filter':
                    Rec.SetFilter("No.", '<>2');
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
        Shape: Text;
        Marks: Integer;
        Pos: Text;
        UpdText: Text;
        LogText: Text;
        SaveFlag: Boolean;
        DeleteFlag: Boolean;
        MoveFlag: Boolean;
}
codeunit 76622 "REC MarkAfter Tests"
{
    Subtype = Test;

    [Test]
    procedure G_1u_NnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, not marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('1u', 'N', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1u_NSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('1u', 'N', true, true, false, 'Close');
        Cell.Check('end1;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1u_TnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, not marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        Go('1u', 'T', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1u_TSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        Go('1u', 'T', true, true, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_1m_Nnnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with no Update, Close gives this trace.
    begin
        Go('1m', 'N', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_NnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('1m', 'N', false, true, false, 'Close');
        Cell.Check('end1;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_1m_NSnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with CurrPage.SaveRecord, no Update, Close gives this trace.
    begin
        Go('1m', 'N', true, false, false, 'Close');
        Cell.Check('end1;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_NSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('1m', 'N', true, true, false, 'Close');
        Cell.Check('end1;R4;call;R2;X2r2;');
    end;

    [Test]
    procedure G_1m_Fnnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with Update(false), Close gives this trace.
    begin
        Go('1m', 'F', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_Tnnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with Update(true), Close gives this trace.
    begin
        Go('1m', 'T', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_TnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        Go('1m', 'T', false, true, false, 'Close');
        Cell.Check('end1;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_1m_TSnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        Go('1m', 'T', true, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;call;X1r1;');
    end;

    [Test]
    procedure G_1m_TSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the first row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        Go('1m', 'T', true, true, false, 'Close');
        Cell.Check('end1;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_2m_Nnnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with no Update, Close gives this trace.
    begin
        Go('2m', 'N', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_NnnM_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), no Update, Close gives this trace.
    begin
        Go('2m', 'N', false, false, true, 'Close');
        Cell.Check('end4;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_NnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('2m', 'N', false, true, false, 'Close');
        Cell.Check('end2;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_2m_NSnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with CurrPage.SaveRecord, no Update, Close gives this trace.
    begin
        Go('2m', 'N', true, false, false, 'Close');
        Cell.Check('end2;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_NSnM_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, no Update, Close gives this trace.
    begin
        Go('2m', 'N', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_NSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('2m', 'N', true, true, false, 'Close');
        Cell.Check('end2;R4;call;R1;X1r1;');
    end;

    [Test]
    procedure G_2m_FSnM_First()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), First gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'First');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at2;X2r2;');
    end;

    [Test]
    procedure G_2m_FSnM_Next()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Next gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'Next');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at4;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_Previous()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Previous gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'Previous');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;No;at2;X2r2;');
    end;

    [Test]
    procedure G_2m_FSnM_Last()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Last gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'Last');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at6;R6;X6r6;');
    end;

    [Test]
    procedure G_2m_FSnM_Filter()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Filter gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'Filter');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;R4;at4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_GoToRecord()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), GoToRecord gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'GoToRecord');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at4;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_GoToKey()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), GoToKey gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'GoToKey');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;Yes;at4;R4;X4r4;');
    end;

    [Test]
    procedure G_2m_FSnM_Value()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Value gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'Value');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;at2;X2r2;');
    end;

    [Test]
    procedure G_2m_FSnM_New()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), New gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'New');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;at0;X0;');
    end;

    [Test]
    procedure G_2m_FSnM_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Close gives this trace.
    begin
        Go('2m', 'F', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_Tnnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Update(true), Close gives this trace.
    begin
        Go('2m', 'T', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_TnnM_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), Update(true), Close gives this trace.
    begin
        Go('2m', 'T', false, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_TnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        Go('2m', 'T', false, true, false, 'Close');
        Cell.Check('end2;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_2m_TSnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        Go('2m', 'T', true, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r2;');
    end;

    [Test]
    procedure G_2m_TSnM_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        Go('2m', 'T', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;call;X2r4;');
    end;

    [Test]
    procedure G_2m_TSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the second row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        Go('2m', 'T', true, true, false, 'Close');
        Cell.Check('end2;R4;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_3u_Nnnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the third row, not marked, after an action with no Update, Close gives this trace.
    begin
        Go('3u', 'N', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_NnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the third row, not marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('3u', 'N', false, true, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_NSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the third row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        Go('3u', 'N', true, true, false, 'Close');
        Cell.Check('end3;R4;call;R2;X2r2;');
    end;

    [Test]
    procedure G_3u_Tnnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the third row, not marked, after an action with Update(true), Close gives this trace.
    begin
        Go('3u', 'T', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_TnDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the third row, not marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        Go('3u', 'T', false, true, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_TSnn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the third row, not marked, after an action with CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        Go('3u', 'T', true, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;call;R4;X4r4;');
    end;

    [Test]
    procedure G_3u_TSDn_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, standing on the third row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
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

    [Test]
    procedure C_1u_Nnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, not marked, after an action with no Update, Close gives this trace.
    begin
        GoCurr('1u', 'N', false, false, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_NnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, not marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('1u', 'N', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_NSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('1u', 'N', true, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_Tnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, not marked, after an action with Update(true), Close gives this trace.
    begin
        GoCurr('1u', 'T', false, false, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_TnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, not marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('1u', 'T', false, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_TSnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, not marked, after an action with CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        GoCurr('1u', 'T', true, false, false, 'Close');
        Cell.Check('end1;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1u_TSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('1u', 'T', true, true, false, 'Close');
        Cell.Check('end1;R2;R2;C2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_1m_Nnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, marked, after an action with no Update, Close gives this trace.
    begin
        GoCurr('1m', 'N', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;R1;C1;call;X1r1;');
    end;

    [Test]
    procedure C_1m_NnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('1m', 'N', false, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end1;R4;R2;R4;R6;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_1m_NSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('1m', 'N', true, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end1;R4;R2;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_1m_Tnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, marked, after an action with Update(true), Close gives this trace.
    begin
        GoCurr('1m', 'T', false, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;R1;C1;call;X1r1;');
    end;

    [Test]
    procedure C_1m_TnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('1m', 'T', false, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end1;R4;R2;R4;R6;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_1m_TSnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, marked, after an action with CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        GoCurr('1m', 'T', true, false, false, 'Close');
        Cell.Check('end1;R1;R1;R4;R6;R1;R1;C1;call;X1r1;');
    end;

    [Test]
    procedure C_1m_TSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the first row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('1m', 'T', true, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end1;R4;R2;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end1;R4;R2;R4;R6;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_2m_Nnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with no Update, Close gives this trace.
    begin
        GoCurr('2m', 'N', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_NnnM_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), no Update, Close gives this trace.
    begin
        GoCurr('2m', 'N', false, false, true, 'Close');
        Cell.Check('end4;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_2m_NnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('2m', 'N', false, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end2;R4;R1;R4;R6;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_2m_NSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('2m', 'N', true, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end2;R4;R1;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_2m_FSnM_First()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), First gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'First');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;Yes;at2;X2r2;');
    end;

    [Test]
    procedure C_2m_FSnM_Next()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Next gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'Next');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;Yes;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_Previous()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Previous gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'Previous');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;No;at2;X2r2;');
    end;

    [Test]
    procedure C_2m_FSnM_Last()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Last gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'Last');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;C0;R6;R6;C6;Yes;at6;X6r6;');
    end;

    [Test]
    procedure C_2m_FSnM_Filter()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Filter gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'Filter');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_GoToRecord()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), GoToRecord gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'GoToRecord');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;Yes;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_GoToKey()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), GoToKey gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'GoToKey');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;R4;R4;C4;Yes;at4;X4r4;');
    end;

    [Test]
    procedure C_2m_FSnM_Value()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Value gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'Value');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;at2;X2r2;');
    end;

    [Test]
    procedure C_2m_FSnM_New()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), New gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'New');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;C0;at0;X0;');
    end;

    [Test]
    procedure C_2m_FSnM_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(false), Close gives this trace.
    begin
        GoCurr('2m', 'F', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_Tnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Update(true), Close gives this trace.
    begin
        GoCurr('2m', 'T', false, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_TnnM_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), Update(true), Close gives this trace.
    begin
        GoCurr('2m', 'T', false, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_TnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('2m', 'T', false, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end2;R4;R1;R4;R6;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_2m_TSnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        GoCurr('2m', 'T', true, false, false, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_2m_TSnM_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with Rec.Get(4), CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        GoCurr('2m', 'T', true, false, true, 'Close');
        Cell.Check('end2;R2;R2;R4;R6;R2;R2;C2;call;X2r4;');
    end;

    [Test]
    procedure C_2m_TSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the second row, marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('2m', 'T', true, true, false, 'Close');
#if BC28PLUS and not BC29PLUS
        // Version difference (corpus CI): 28.5 reads one row on (R3) after the delete; 27.5 and 29.0 load the marked rows (R4, R6).
        Cell.Check('end2;R4;R1;R3;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#else
        Cell.Check('end2;R4;R1;R4;R6;R4;R4;C4;R4;R6;R4;R4;C4;call;X4r4;');
#endif
    end;

    [Test]
    procedure C_3u_Nnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the third row, not marked, after an action with no Update, Close gives this trace.
    begin
        GoCurr('3u', 'N', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_NnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the third row, not marked, after an action with a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('3u', 'N', false, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_NSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the third row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, no Update, Close gives this trace.
    begin
        GoCurr('3u', 'N', true, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_3u_Tnnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the third row, not marked, after an action with Update(true), Close gives this trace.
    begin
        GoCurr('3u', 'T', false, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_TnDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the third row, not marked, after an action with a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('3u', 'T', false, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_TSnn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the third row, not marked, after an action with CurrPage.SaveRecord, Update(true), Close gives this trace.
    begin
        GoCurr('3u', 'T', true, false, false, 'Close');
        Cell.Check('end3;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_3u_TSDn_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, standing on the third row, not marked, after an action with CurrPage.SaveRecord, a delete of the row of Rec, Update(true), Close gives this trace.
    begin
        GoCurr('3u', 'T', true, true, false, 'Close');
        Cell.Check('end3;R4;R2;R2;C2;R4;R4;R6;R4;R2;R4;R4;C4;call;X4r4;');
    end;

    local procedure GoCurr(Pos: Text; Upd: Text; Save: Boolean; Delete: Boolean; Move: Boolean; Call: Text)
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

    [Test]
    procedure G_Unmark_1_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, with 1 of 6 rows marked, OnAfterGetRecord unmarks row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefresh('Unmark', 6, 1);
        Cell.Check('R2;call;X0;');
    end;

    [Test]
    procedure G_Unmark_3_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, with 3 of 6 rows marked, OnAfterGetRecord unmarks row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefresh('Unmark', 6, 3);
        Cell.Check('R2;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_Filter_1_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, with 1 of 6 rows marked, OnAfterGetRecord filters out row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefresh('Filter', 6, 1);
        Cell.Check('R2;call;X0;');
    end;

    [Test]
    procedure G_Filter_3_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, with 3 of 6 rows marked, OnAfterGetRecord filters out row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefresh('Filter', 6, 3);
        Cell.Check('R2;R4;R6;R4;call;X4r4;');
    end;

    [Test]
    procedure G_Range_19_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, an action takes a filter off so that 19 marked rows follow; Close then gives this trace.
    begin
        GoRefresh('Range', 30, 19);
        Cell.Check('R2;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R2;call;X2r2;');
    end;

    [Test]
    procedure G_Range_20_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, an action takes a filter off so that 20 marked rows follow; Close then gives this trace.
    begin
        GoRefresh('Range', 30, 20);
        Cell.Check('R2;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R2;call;X2r2;');
    end;

    [Test]
    procedure G_Range_21_Close()
    // CLAIM: on a page with OnAfterGetRecord alone, an action takes a filter off so that 21 marked rows follow; Close then gives this trace.
    begin
        GoRefresh('Range', 30, 21);
        Cell.Check('R2;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R2;R21;R22;call;R2;X2r2;');
    end;

    local procedure GoRefresh(Shape: Text; RowCount: Integer; Marks: Integer)
    var
        P: TestPage "REC MarkAfter Refresh";
    begin
        Cell.StartRefresh(Shape, RowCount, Marks);
        P.OpenEdit();
        P.First();
        P.Next();
        P.ShowMarked.Invoke();
        Cell.Log('call');
        P.Close();
    end;

    [Test]
    procedure C_Unmark_1_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, with 1 of 6 rows marked, OnAfterGetRecord unmarks row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefreshCurr('Unmark', 6, 1);
        Cell.Check('R2;C0;C0;call;X0;');
    end;

    [Test]
    procedure C_Unmark_3_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, with 3 of 6 rows marked, OnAfterGetRecord unmarks row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefreshCurr('Unmark', 6, 3);
        Cell.Check('R2;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_Filter_1_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, with 1 of 6 rows marked, OnAfterGetRecord filters out row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefreshCurr('Filter', 6, 1);
        Cell.Check('R2;C0;C0;call;X0;');
    end;

    [Test]
    procedure C_Filter_3_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, with 3 of 6 rows marked, OnAfterGetRecord filters out row 2 while the list is read again; Close then gives this trace.
    begin
        GoRefreshCurr('Filter', 6, 3);
        Cell.Check('R2;R4;R6;R4;R4;C4;call;X4r4;');
    end;

    [Test]
    procedure C_Range_19_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, an action takes a filter off so that 19 marked rows follow; Close then gives this trace.
    begin
        GoRefreshCurr('Range', 30, 19);
        Cell.Check('R2;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_Range_20_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, an action takes a filter off so that 20 marked rows follow; Close then gives this trace.
    begin
        GoRefreshCurr('Range', 30, 20);
        Cell.Check('R2;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R2;R2;C2;call;X2r2;');
    end;

    [Test]
    procedure C_Range_21_Close()
    // CLAIM: on a page with OnAfterGetCurrRecord too, an action takes a filter off so that 21 marked rows follow; Close then gives this trace.
    begin
        GoRefreshCurr('Range', 30, 21);
        Cell.Check('R2;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R2;R21;R22;R2;R2;C2;call;X2r2;');
    end;

    local procedure GoRefreshCurr(Shape: Text; RowCount: Integer; Marks: Integer)
    var
        P: TestPage "REC MarkAfter Refresh Curr";
    begin
        Cell.StartRefresh(Shape, RowCount, Marks);
        P.OpenEdit();
        P.First();
        P.Next();
        P.ShowMarked.Invoke();
        Cell.Log('call');
        P.Close();
    end;

    var
        Cell: Codeunit "REC MarkAfter Cell";
}
