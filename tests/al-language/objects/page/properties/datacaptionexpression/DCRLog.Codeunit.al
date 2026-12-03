// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-datacaptionexpression-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 87310-87319 (DCR Entry P, DCR Entry Q, DCR Setup, DCR Line, DCR Log,
//   DCR Mgt, DCR Ws Pure, DCR Ws Plain, DCR Opener, DCR Tests)
// Probe: runner issue 9508, next to DataCaptionKeptOpen.al and DataCaptionKeptOpenWide.al. Shape C, as a twin: Pure (with the
//   expression) and Plain (the same page without it). Measured on BC 27.5, 28.5 and 29.0.
//   A Worksheet page over a non-temporary source table (SourceTableTemporary not set) that is the table's LookupPageId;
//   InsertAllowed = false, Editable = true; DataCaptionExpression = Rec."Ext No." (a Code[20] field read). OnOpenPage logs, sets a
//   filter on Blocked, reads a setup table that is empty (if Get) and calls a codeunit that counts the rows of another table.
//   OnAfterGetRecord reads another table with a filter (FindFirst), calculates a FlowField, assigns a Text global and calls a
//   codeunit. Repeater controls with OnValidate and OnDrillDown (never invoked).
//   Opened by a procedure of a codeunit: a local TEMPORARY record of the source table filled with N rows (some Blocked), then
//   Page.Run(0, TempRec) (Id 0: the LookupPageId), Page.Run(Page::X, TempRec), Page.RunModal(0, TempRec) or
//   Page.RunModal(Page::X, TempRec); a PageHandler or ModalPageHandler (the PageHandler closes the page; the ModalPageHandler
//   returns without closing it): no read, a Caption read, a walk over the repeater rows, or (CaptionMove) Caption twice, then
//   Caption after Next, after Last and after First. The caller's record is on its last inserted row, or on its first row (FindFirst) before the open.
//   The same opens with a NON-temporary record (rows in the database), and with a temporary record while the database holds other rows.
// Facts: for each cell, the log of the page triggers, the handler's reads and the caller's record after the run, and the row count of
//   the database table, on Pure and on Plain; the Caption read shows what the expression gives.
//   Round 2 cells: Page.Run(Page::X) and RunModal(0) with 0, 1 and 5 rows (2 filtered), RunModal(Page::X) with 0, 1, 5 and 5 rows
//   (2 filtered), the caller on the first row for Run(Page::X) and RunModal(Page::X), and CaptionMove for Run(0), Run(Page::X),
//   RunModal(0) and RunModal(Page::X).
//   What BC did: every open form gives the same log and caption for the same rows. The handler starts after OnAfterGetRecord
//   of the opening row, so no Caption read happens before the first row is fetched. The caption is the current row's: reading
//   it twice gives the same text; Next on the last row returns false and keeps it; Last and First move it.
// Not asserted: P.Close() inside a ModalPageHandler (RunModal(0, TempRec), 5 rows) raises "The RunModal procedure could not
//   close the page <page id> as it has already been closed." (measured with the page id of a standalone copy; error code
//   TestCodeUnit); it is not a caption fact.
// Results: see the Expect lines of each test.
// BC versions: 27.5, 28.5, 29.0

table 87310 "DCR Entry P"
{
    DataClassification = CustomerContent;
    LookupPageId = "DCR Ws Pure";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Ext No."; Code[20]) { }
        field(3; Blocked; Boolean) { }
        field(4; "Line Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("DCR Line" where("Entry No." = field("No.")));
            Editable = false;
        }
        field(5; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87311 "DCR Entry Q"
{
    DataClassification = CustomerContent;
    LookupPageId = "DCR Ws Plain";

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Ext No."; Code[20]) { }
        field(3; Blocked; Boolean) { }
        field(4; "Line Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("DCR Line" where("Entry No." = field("No.")));
            Editable = false;
        }
        field(5; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87312 "DCR Setup"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(2; Flag; Boolean) { }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}

table 87313 "DCR Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.", "Line No.") { Clustered = true; }
    }
}

page 87316 "DCR Ws Pure"
{
    PageType = Worksheet;
    SourceTable = "DCR Entry P";
    InsertAllowed = false;
    Editable = true;
    Caption = 'DCR Ws';
    DataCaptionExpression = Rec."Ext No.";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(NoCtl; Rec."No.")
                {
                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate');
                    end;
                }
                field(ExtCtl; Rec."Ext No.") { }
                field(NameCtl; Rec.Name)
                {
                    trigger OnDrillDown()
                    begin
                        Log.Add('OnDrillDown');
                    end;
                }
                field(InfoCtl; Info) { Editable = false; }
                field(AmountCtl; FirstAmount) { Editable = false; }
            }
        }
    }

    var
        Log: Codeunit "DCR Log";
        Mgt: Codeunit "DCR Mgt";
        Info: Text;
        FirstAmount: Decimal;
        SetupFlag: Boolean;
        LineTotal: Integer;

    trigger OnOpenPage()
    var
        Setup: Record "DCR Setup";
    begin
        Log.Add('OnOpenPage rows=' + Format(Rec.Count()) + ' temp=' + Format(Rec.IsTemporary()));
        Rec.SetFilter(Blocked, '=%1', false);
        if Setup.Get() then
            SetupFlag := Setup.Flag;
        LineTotal := Mgt.CountAllLines();
    end;

    trigger OnAfterGetRecord()
    var
        Line: Record "DCR Line";
    begin
        FirstAmount := 0;
        Line.SetRange("Entry No.", Rec."No.");
        if Line.FindFirst() then
            FirstAmount := Line.Amount;
        Rec.CalcFields("Line Count");
        Info := StrSubstNo('%1/%2', Rec."No.", Rec."Line Count");
        Mgt.Touch(Rec."No.");
        Log.Add('AGR ' + Info);
    end;

    trigger OnClosePage()
    begin
        Log.Add('OnClosePage');
    end;
}

page 87317 "DCR Ws Plain"
{
    PageType = Worksheet;
    SourceTable = "DCR Entry Q";
    InsertAllowed = false;
    Editable = true;
    Caption = 'DCR Ws';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(NoCtl; Rec."No.")
                {
                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate');
                    end;
                }
                field(ExtCtl; Rec."Ext No.") { }
                field(NameCtl; Rec.Name)
                {
                    trigger OnDrillDown()
                    begin
                        Log.Add('OnDrillDown');
                    end;
                }
                field(InfoCtl; Info) { Editable = false; }
                field(AmountCtl; FirstAmount) { Editable = false; }
            }
        }
    }

    var
        Log: Codeunit "DCR Log";
        Mgt: Codeunit "DCR Mgt";
        Info: Text;
        FirstAmount: Decimal;
        SetupFlag: Boolean;
        LineTotal: Integer;

    trigger OnOpenPage()
    var
        Setup: Record "DCR Setup";
    begin
        Log.Add('OnOpenPage rows=' + Format(Rec.Count()) + ' temp=' + Format(Rec.IsTemporary()));
        Rec.SetFilter(Blocked, '=%1', false);
        if Setup.Get() then
            SetupFlag := Setup.Flag;
        LineTotal := Mgt.CountAllLines();
    end;

    trigger OnAfterGetRecord()
    var
        Line: Record "DCR Line";
    begin
        FirstAmount := 0;
        Line.SetRange("Entry No.", Rec."No.");
        if Line.FindFirst() then
            FirstAmount := Line.Amount;
        Rec.CalcFields("Line Count");
        Info := StrSubstNo('%1/%2', Rec."No.", Rec."Line Count");
        Mgt.Touch(Rec."No.");
        Log.Add('AGR ' + Info);
    end;

    trigger OnClosePage()
    begin
        Log.Add('OnClosePage');
    end;
}

codeunit 87314 "DCR Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Wipe()
    begin
        Clear(Lines);
    end;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Joined(): Text
    var
        Line: Text;
        Result: Text;
    begin
        foreach Line in Lines do begin
            if Result <> '' then
                Result += ' | ';
            Result += Line;
        end;
        exit(Result);
    end;
}

codeunit 87315 "DCR Mgt"
{
    procedure CountAllLines(): Integer
    var
        Line: Record "DCR Line";
    begin
        exit(Line.Count());
    end;

    procedure Touch(No: Code[20])
    var
        Line: Record "DCR Line";
    begin
        Line.SetRange("Entry No.", No);
        if Line.IsEmpty() then;
    end;
}

// How: 0 = Page.Run(0, R), 1 = Page.Run(Page::X, R), 2 = Page.RunModal(0, R), 3 = Page.RunModal(Page::X, R).
// RunP and RunQ, FillP and FillQ, OpenP and OpenQ are copies for the twin tables: keep them identical.
codeunit 87318 "DCR Opener"
{
    procedure RunP(Rows: Integer; BlockedRows: Integer; Temp: Boolean; How: Integer; DbOtherRows: Integer; FirstPos: Boolean)
    var
        TempEntry: Record "DCR Entry P" temporary;
        Entry: Record "DCR Entry P";
        Other: Record "DCR Entry P";
        I: Integer;
    begin
        for I := 1 to DbOtherRows do begin
            Other.Init();
            Other."No." := 'D' + Format(I);
            Other."Ext No." := 'Y' + Format(I);
            Other.Insert();
        end;
        if Temp then begin
            FillP(TempEntry, Rows, BlockedRows);
            if FirstPos then
                TempEntry.FindFirst();
            OpenP(TempEntry, How);
        end else begin
            FillP(Entry, Rows, BlockedRows);
            if FirstPos then
                Entry.FindFirst();
            OpenP(Entry, How);
        end;
    end;

    local procedure FillP(var R: Record "DCR Entry P"; Rows: Integer; BlockedRows: Integer)
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            R.Init();
            R."No." := 'E' + Format(I);
            R."Ext No." := 'X' + Format(I);
            R.Blocked := I <= BlockedRows;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
    end;

    local procedure OpenP(var R: Record "DCR Entry P"; How: Integer)
    var
        Log: Codeunit "DCR Log";
    begin
        case How of
            0:
                Page.Run(0, R);
            1:
                Page.Run(Page::"DCR Ws Pure", R);
            2:
                Page.RunModal(0, R);
            3:
                Page.RunModal(Page::"DCR Ws Pure", R);
        end;
        Log.Add('after run: count=' + Format(R.Count()) + ' filters=' + R.GetFilters() + ' no=' + R."No.");
    end;

    procedure RunQ(Rows: Integer; BlockedRows: Integer; Temp: Boolean; How: Integer; DbOtherRows: Integer; FirstPos: Boolean)
    var
        TempEntry: Record "DCR Entry Q" temporary;
        Entry: Record "DCR Entry Q";
        Other: Record "DCR Entry Q";
        I: Integer;
    begin
        for I := 1 to DbOtherRows do begin
            Other.Init();
            Other."No." := 'D' + Format(I);
            Other."Ext No." := 'Y' + Format(I);
            Other.Insert();
        end;
        if Temp then begin
            FillQ(TempEntry, Rows, BlockedRows);
            if FirstPos then
                TempEntry.FindFirst();
            OpenQ(TempEntry, How);
        end else begin
            FillQ(Entry, Rows, BlockedRows);
            if FirstPos then
                Entry.FindFirst();
            OpenQ(Entry, How);
        end;
    end;

    local procedure FillQ(var R: Record "DCR Entry Q"; Rows: Integer; BlockedRows: Integer)
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            R.Init();
            R."No." := 'E' + Format(I);
            R."Ext No." := 'X' + Format(I);
            R.Blocked := I <= BlockedRows;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
    end;

    local procedure OpenQ(var R: Record "DCR Entry Q"; How: Integer)
    var
        Log: Codeunit "DCR Log";
    begin
        case How of
            0:
                Page.Run(0, R);
            1:
                Page.Run(Page::"DCR Ws Plain", R);
            2:
                Page.RunModal(0, R);
            3:
                Page.RunModal(Page::"DCR Ws Plain", R);
        end;
        Log.Add('after run: count=' + Format(R.Count()) + ' filters=' + R.GetFilters() + ' no=' + R."No.");
    end;

}

codeunit 87319 "DCR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "DCR Log";

    [PageHandler]
    procedure PageClosePure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
        P.Close();
    end;

    [PageHandler]
    procedure PageCaptionPure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
        P.Close();
    end;

    [PageHandler]
    procedure PageWalkPure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
        if P.First() then
            repeat
                Log.Add('row ' + P.NoCtl.Value() + ' ' + P.InfoCtl.Value() + ' ' + P.AmountCtl.Value());
            until not P.Next();
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalReturnPure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
    end;

    [ModalPageHandler]
    procedure ModalCaptionPure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
    end;

    [ModalPageHandler]
    procedure ModalWalkPure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
        if P.First() then
            repeat
                Log.Add('row ' + P.NoCtl.Value() + ' ' + P.InfoCtl.Value() + ' ' + P.AmountCtl.Value());
            until not P.Next();
    end;

    [PageHandler]
    procedure PageClosePlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
        P.Close();
    end;

    [PageHandler]
    procedure PageCaptionPlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
        P.Close();
    end;

    [PageHandler]
    procedure PageWalkPlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
        if P.First() then
            repeat
                Log.Add('row ' + P.NoCtl.Value() + ' ' + P.InfoCtl.Value() + ' ' + P.AmountCtl.Value());
            until not P.Next();
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalReturnPlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
    end;

    [ModalPageHandler]
    procedure ModalCaptionPlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
    end;

    [ModalPageHandler]
    procedure ModalWalkPlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
        if P.First() then
            repeat
                Log.Add('row ' + P.NoCtl.Value() + ' ' + P.InfoCtl.Value() + ' ' + P.AmountCtl.Value());
            until not P.Next();
    end;

    // Caption twice, then after Next, after Last and after First.
    [PageHandler]
    procedure PageCaptionMovePure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
        Log.Add('caption again=' + P.Caption());
        Log.Add('next=' + Format(P.Next()));
        Log.Add('caption after Next=' + P.Caption());
        Log.Add('last=' + Format(P.Last()));
        Log.Add('caption after Last=' + P.Caption());
        Log.Add('first=' + Format(P.First()));
        Log.Add('caption after First=' + P.Caption());
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalCaptionMovePure(var P: TestPage "DCR Ws Pure")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
        Log.Add('caption again=' + P.Caption());
        Log.Add('next=' + Format(P.Next()));
        Log.Add('caption after Next=' + P.Caption());
        Log.Add('last=' + Format(P.Last()));
        Log.Add('caption after Last=' + P.Caption());
        Log.Add('first=' + Format(P.First()));
        Log.Add('caption after First=' + P.Caption());
    end;

    // Caption twice, then after Next, after Last and after First.
    [PageHandler]
    procedure PageCaptionMovePlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
        Log.Add('caption again=' + P.Caption());
        Log.Add('next=' + Format(P.Next()));
        Log.Add('caption after Next=' + P.Caption());
        Log.Add('last=' + Format(P.Last()));
        Log.Add('caption after Last=' + P.Caption());
        Log.Add('first=' + Format(P.First()));
        Log.Add('caption after First=' + P.Caption());
        P.Close();
    end;

    [ModalPageHandler]
    procedure ModalCaptionMovePlain(var P: TestPage "DCR Ws Plain")
    begin
        Log.Add('handler');
        Log.Add('caption=' + P.Caption());
        Log.Add('caption again=' + P.Caption());
        Log.Add('next=' + Format(P.Next()));
        Log.Add('caption after Next=' + P.Caption());
        Log.Add('last=' + Format(P.Last()));
        Log.Add('caption after Last=' + P.Caption());
        Log.Add('first=' + Format(P.First()));
        Log.Add('caption after First=' + P.Caption());
    end;

    local procedure Reset()
    var
        P: Record "DCR Entry P";
        Q: Record "DCR Entry Q";
        Setup: Record "DCR Setup";
        Line: Record "DCR Line";
    begin
        P.DeleteAll();
        Q.DeleteAll();
        Setup.DeleteAll();
        Line.DeleteAll();
        AddLine('E1', 1, 10);
        AddLine('E3', 1, 30);
        AddLine('E3', 2, 31);
        AddLine('E5', 1, 50);
        Log.Wipe();
    end;

    local procedure AddLine(No: Code[20]; LineNo: Integer; Amount: Decimal)
    var
        Line: Record "DCR Line";
    begin
        Line."Entry No." := No;
        Line."Line No." := LineNo;
        Line.Amount := Amount;
        Line.Insert();
    end;

    local procedure DbRowsP(): Text
    var
        P: Record "DCR Entry P";
    begin
        exit(Format(P.Count()));
    end;

    local procedure DbRowsQ(): Text
    var
        Q: Record "DCR Entry Q";
    begin
        exit(Format(Q.Count()));
    end;

    [Test]
    [HandlerFunctions('PageClosePure')]
    procedure Run0_Pure_Rows0_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(0, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePlain')]
    procedure Run0_Plain_Rows0_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(0, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0_Pure_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(0, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0_Plain_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(0, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePure')]
    procedure Run0_Pure_Rows1_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(1, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePlain')]
    procedure Run0_Plain_Rows1_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(1, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0_Pure_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(1, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws - X1 | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0_Plain_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(1, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePure')]
    procedure Run0_Pure_Rows5_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePlain')]
    procedure Run0_Plain_Rows5_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0_Pure_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0_Plain_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePure')]
    procedure Run0_Pure_Rows5Blocked2_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePlain')]
    procedure Run0_Plain_Rows5Blocked2_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPure')]
    procedure Run0_Pure_Rows0_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(0, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPlain')]
    procedure Run0_Plain_Rows0_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(0, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPure')]
    procedure Run0_Pure_Rows5_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | row E1 E1/1 10.00 | row E2 E2/0 0.00 | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPlain')]
    procedure Run0_Plain_Rows5_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | row E1 E1/1 10.00 | row E2 E2/0 0.00 | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPure')]
    procedure Run0_Pure_Rows5Blocked2_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPlain')]
    procedure Run0_Plain_Rows5Blocked2_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePure')]
    procedure RunId_Pure_Rows5_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePlain')]
    procedure RunId_Plain_Rows5_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure RunId_Pure_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure RunId_Plain_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalReturnPure')]
    procedure Modal0_Pure_Rows5_Return()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalReturnPlain')]
    procedure Modal0_Plain_Rows5_Return()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure Modal0_Pure_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure Modal0_Plain_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalWalkPure')]
    procedure Modal0_Pure_Rows5_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | row E1 E1/1 10.00 | row E2 E2/0 0.00 | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalWalkPlain')]
    procedure Modal0_Plain_Rows5_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | row E1 E1/1 10.00 | row E2 E2/0 0.00 | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePure')]
    procedure Run0Db_Pure_Rows5_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePlain')]
    procedure Run0Db_Plain_Rows5_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0Db_Pure_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0Db_Plain_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0Db_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0Db_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPure')]
    procedure Run0Db_Pure_Rows5Blocked2_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPlain')]
    procedure Run0Db_Plain_Rows5Blocked2_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, false, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0OtherDb_Pure_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 0, 2, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0OtherDb_Plain_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 0, 2, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPure')]
    procedure Run0OtherDb_Pure_Rows5_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 0, 2, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | row E1 E1/1 10.00 | row E2 E2/0 0.00 | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPlain')]
    procedure Run0OtherDb_Plain_Rows5_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 0, 2, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | row E1 E1/1 10.00 | row E2 E2/0 0.00 | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0First_Pure_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E1/1 | AGR E2/0 | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E1/1 | handler | caption=DCR Ws - X1 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0First_Plain_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E1/1 | AGR E2/0 | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E1/1 | handler | caption=DCR Ws | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0First_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0First_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPure')]
    procedure Run0First_Pure_Rows5Blocked2_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageWalkPlain')]
    procedure Run0First_Plain_Rows5Blocked2_Walk()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | row E3 E3/2 30.00 | row E4 E4/0 0.00 | row E5 E5/1 50.00 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePure')]
    procedure Run0First_Pure_Rows5Blocked2_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageClosePlain')]
    procedure Run0First_Plain_Rows5Blocked2_Close()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure Modal0First_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 2, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure Modal0First_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 2, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure Run0DbFirst_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, false, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure Run0DbFirst_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, false, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=No | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure RunId_Pure_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(0, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure RunId_Plain_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(0, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure RunId_Pure_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(1, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws - X1 | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure RunId_Plain_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(1, 0, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure RunId_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure RunId_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPure')]
    procedure RunIdFirst_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 1, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionPlain')]
    procedure RunIdFirst_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 1, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure Modal0_Pure_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(0, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure Modal0_Plain_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(0, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure Modal0_Pure_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(1, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws - X1 | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure Modal0_Plain_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(1, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure Modal0_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure Modal0_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure ModalId_Pure_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(0, 0, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure ModalId_Plain_Rows0_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(0, 0, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=0 temp=Yes | handler | caption=DCR Ws | OnClosePage | after run: count=0 filters= no=');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure ModalId_Pure_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(1, 0, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws - X1 | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure ModalId_Plain_Rows1_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(1, 0, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure ModalId_Pure_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure ModalId_Plain_Rows5_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure ModalId_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws - X5 | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure ModalId_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws | AGR E5/1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPure')]
    procedure ModalIdFirst_Pure_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 3, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionPlain')]
    procedure ModalIdFirst_Plain_Rows5Blocked2_Caption()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 3, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePure')]
    procedure Run0_Pure_Rows5_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | caption again=DCR Ws - X5 | next=No | caption after Next=DCR Ws - X5 | last=Yes | caption after Last=DCR Ws - X5 | first=Yes | caption after First=DCR Ws - X1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePlain')]
    procedure Run0_Plain_Rows5_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | caption again=DCR Ws | next=No | caption after Next=DCR Ws | last=Yes | caption after Last=DCR Ws | first=Yes | caption after First=DCR Ws | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePure')]
    procedure Run0First_Pure_Rows5Blocked2_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws - X3 | caption again=DCR Ws - X3 | next=Yes | caption after Next=DCR Ws - X4 | last=Yes | caption after Last=DCR Ws - X5 | first=Yes | caption after First=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePlain')]
    procedure Run0First_Plain_Rows5Blocked2_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 0, 0, true);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E3/2 | AGR E4/0 | AGR E5/1 | AGR E3/2 | handler | caption=DCR Ws | caption again=DCR Ws | next=Yes | caption after Next=DCR Ws | last=Yes | caption after Last=DCR Ws | first=Yes | caption after First=DCR Ws | OnClosePage | after run: count=5 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePure')]
    procedure RunId_Pure_Rows5Blocked2_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws - X5 | caption again=DCR Ws - X5 | next=No | caption after Next=DCR Ws - X5 | last=Yes | caption after Last=DCR Ws - X5 | first=Yes | caption after First=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePlain')]
    procedure RunId_Plain_Rows5Blocked2_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 1, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws | caption again=DCR Ws | next=No | caption after Next=DCR Ws | last=Yes | caption after Last=DCR Ws | first=Yes | caption after First=DCR Ws | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionMovePure')]
    procedure Modal0_Pure_Rows5_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws - X5 | caption again=DCR Ws - X5 | next=No | caption after Next=DCR Ws - X5 | last=Yes | caption after Last=DCR Ws - X5 | first=Yes | caption after First=DCR Ws - X1 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionMovePlain')]
    procedure Modal0_Plain_Rows5_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 0, true, 2, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | AGR E2/0 | AGR E1/1 | handler | caption=DCR Ws | caption again=DCR Ws | next=No | caption after Next=DCR Ws | last=Yes | caption after Last=DCR Ws | first=Yes | caption after First=DCR Ws | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionMovePure')]
    procedure ModalId_Pure_Rows5Blocked2_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(5, 2, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws - X5 | caption again=DCR Ws - X5 | next=No | caption after Next=DCR Ws - X5 | last=Yes | caption after Last=DCR Ws - X5 | first=Yes | caption after First=DCR Ws - X3 | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCaptionMovePlain')]
    procedure ModalId_Plain_Rows5Blocked2_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(5, 2, true, 3, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=5 temp=Yes | AGR E5/1 | AGR E4/0 | AGR E3/2 | handler | caption=DCR Ws | caption again=DCR Ws | next=No | caption after Next=DCR Ws | last=Yes | caption after Last=DCR Ws | first=Yes | caption after First=DCR Ws | OnClosePage | after run: count=5 filters= no=E5');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePure')]
    procedure Run0_Pure_Rows1_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunP(1, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsP());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws - X1 | caption again=DCR Ws - X1 | next=No | caption after Next=DCR Ws - X1 | last=Yes | caption after Last=DCR Ws - X1 | first=Yes | caption after First=DCR Ws - X1 | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageCaptionMovePlain')]
    procedure Run0_Plain_Rows1_CaptionMove()
    var
        Observer: Codeunit "Probe Observer";
        Opener: Codeunit "DCR Opener";
    begin
        Reset();
        Opener.RunQ(1, 0, true, 0, 0, false);
        Observer.Observe('log', Log.Joined());
        Observer.Observe('db rows', DbRowsQ());
        Observer.Expect('log', 'OnOpenPage rows=1 temp=Yes | AGR E1/1 | handler | caption=DCR Ws | caption again=DCR Ws | next=No | caption after Next=DCR Ws | last=Yes | caption after Last=DCR Ws | first=Yes | caption after First=DCR Ws | OnClosePage | after run: count=1 filters= no=E1');
        Observer.Expect('db rows', '0');
        Observer.Verify();
    end;
}
