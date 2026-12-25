// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables, pages and tests (LT CNT).
// Probe (al-runner issue 11290, reported by FBakkensen; review of its fix): the line typed on a const-linked part of a host
//   that stands on no record, when it cannot be saved, and the page properties of such a part. Every value comes from BC 28.5.
//   A value lists each step, its answer, the line the part shows (Head/No./Qty) and, in brackets, the triggers that ran.
//   Page M: OnInsertRecord and OnModifyRecord. Page E: OnOpenPage, OnQueryClosePage, OnClosePage, OnNewRecord,
//   OnAfterGetRecord, OnAfterGetCurrRecord, OnInsertRecord and OnModifyRecord (no OnFindRecord, OnNextRecord or
//   OnDeleteRecord), and the host has close triggers. Page X: does not show
//   Head, a field of the key. In M and E the modify trigger raises on a blank "No.", so a typed quantity cannot be saved.
//   Row1_ no save is tried. Row2_ one save that fails. Row3_ not saved again. Row4_ Close() raises. Row5_ the page variable
//   goes away. Row6_ the procedure ends with its own error. Row7_ Close() after a failed save. Row8_ both ends after it.
//   Key_ a key typed over the one of a stored line. Prop_ DeleteAllowed, DelayedInsert, AutoSplitKey, InsertAllowed.
// BC versions: 27, 28, 29

table 71412 "LT CNT Head" { DataClassification = CustomerContent; fields { field(1; "No."; Code[10]) { } } keys { key(PK; "No.") { } } }
table 71413 "LT CNT Line" { DataClassification = CustomerContent; fields { field(1; Head; Code[10]) { } field(2; "No."; Code[10]) { } field(3; Qty; Integer) { } field(4; Kind; Code[10]) { } } keys { key(PK; Head, "No.") { } } }
table 71414 "LT CNT Num" { DataClassification = CustomerContent; fields { field(1; Head; Code[10]) { } field(2; "No."; Integer) { } field(3; Qty; Integer) { } field(4; Kind; Code[10]) { } } keys { key(PK; Head, "No.") { } } }

codeunit 71412 "LT CNT Log"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Add(S: Text)
    begin
        T += S + ';';
    end;

    procedure Take() R: Text
    begin
        R := T;
        T := '';
    end;
}

codeunit 71413 "LT CNT Data"
{
    procedure Init()
    var
        Head: Record "LT CNT Head";
        Line: Record "LT CNT Line";
        Num: Record "LT CNT Num";
        Log: Codeunit "LT CNT Log";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Num.DeleteAll();
        Line.Head := 'H1';
        Line."No." := 'L1';
        Line.Qty := 8;
        Line.Kind := 'K';
        Line.Insert();
        Num.Head := 'H1';
        Num."No." := 10000;
        Num.Qty := 8;
        Num.Kind := 'K';
        Num.Insert();
        Commit();
        Log.Take();
    end;

    procedure Rows() R: Text
    var
        Line: Record "LT CNT Line";
    begin
        if Line.FindSet() then
            repeat
                R += StrSubstNo('%1/%2/%3,', Line.Head, Line."No.", Line.Qty);
            until Line.Next() = 0;
    end;

    procedure NumRows() R: Text
    var
        Num: Record "LT CNT Num";
    begin
        if Num.FindSet() then
            repeat
                R += StrSubstNo('%1/%2/%3,', Num.Head, Num."No.", Num.Qty);
            until Num.Next() = 0;
    end;
}

page 71412 "LT CNT M L"
{
    PageType = ListPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() begin  end; } action(Upd) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(false); end; } } }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin PLog.Add('Ins ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = 'K1' then Error('ins raised'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin PLog.Add('Mod ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = '' then Error('mod raised'); exit(true); end;

    var
        PLog: Codeunit "LT CNT Log";
}

page 71413 "LT CNT H M L"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT M L") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
    actions { area(Processing) { action(HAct) { ApplicationArea = All; trigger OnAction() begin  end; } } }
}

page 71414 "LT CNT E L"
{
    PageType = ListPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin PLog.Add('Open ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin PLog.Add('QClose ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); exit(true); end;
    trigger OnClosePage() begin PLog.Add('Close ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnNewRecord(BelowxRec: Boolean) begin PLog.Add('New ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnAfterGetRecord() begin PLog.Add('Get ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnAfterGetCurrRecord() begin PLog.Add('Curr ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin PLog.Add('Ins ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = 'K1' then Error('ins raised'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin PLog.Add('Mod ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = '' then Error('mod raised'); exit(true); end;

    var
        PLog: Codeunit "LT CNT Log";
}

page 71415 "LT CNT H E L"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT E L") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin HLog.Add('hQClose'); exit(true); end;
    trigger OnClosePage() begin HLog.Add('hClose'); end;

    var
        HLog: Codeunit "LT CNT Log";
}

page 71416 "LT CNT X L"
{
    PageType = ListPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rep) { field(Kind; Rec.Kind) { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } } } }
}

page 71417 "LT CNT H X L"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT X L") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

page 71418 "LT CNT M C"
{
    PageType = CardPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    layout { area(Content) { group(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(Act) { ApplicationArea = All; trigger OnAction() begin  end; } action(Upd) { ApplicationArea = All; trigger OnAction() begin CurrPage.Update(false); end; } } }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin PLog.Add('Ins ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = 'K1' then Error('ins raised'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin PLog.Add('Mod ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = '' then Error('mod raised'); exit(true); end;

    var
        PLog: Codeunit "LT CNT Log";
}

page 71419 "LT CNT H M C"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT M C") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
    actions { area(Processing) { action(HAct) { ApplicationArea = All; trigger OnAction() begin  end; } } }
}

page 71420 "LT CNT E C"
{
    PageType = CardPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    layout { area(Content) { group(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin PLog.Add('Open ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin PLog.Add('QClose ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); exit(true); end;
    trigger OnClosePage() begin PLog.Add('Close ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnNewRecord(BelowxRec: Boolean) begin PLog.Add('New ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnAfterGetRecord() begin PLog.Add('Get ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnAfterGetCurrRecord() begin PLog.Add('Curr ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty));  end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin PLog.Add('Ins ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = 'K1' then Error('ins raised'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin PLog.Add('Mod ' + Rec.Head + '/' + Format(Rec."No.") + '/' + Format(Rec.Qty)); if Rec."No." = '' then Error('mod raised'); exit(true); end;

    var
        PLog: Codeunit "LT CNT Log";
}

page 71421 "LT CNT H E C"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT E C") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin HLog.Add('hQClose'); exit(true); end;
    trigger OnClosePage() begin HLog.Add('hClose'); end;

    var
        HLog: Codeunit "LT CNT Log";
}

page 71422 "LT CNT X C"
{
    PageType = CardPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    layout { area(Content) { group(Rep) { field(Kind; Rec.Kind) { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } } } }
}

page 71423 "LT CNT H X C"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT X C") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

page 71424 "LT CNT DEF L"
{
    PageType = ListPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    DeleteAllowed = false;
    layout { area(Content) { repeater(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
}

page 71425 "LT CNT H DEF L"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT DEF L") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

page 71426 "LT CNT DEF C"
{
    PageType = CardPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    DeleteAllowed = false;
    layout { area(Content) { group(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
}

page 71427 "LT CNT H DEF C"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT DEF C") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

page 71428 "LT CNT DLI L"
{
    PageType = ListPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    DelayedInsert = true;
    layout { area(Content) { repeater(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
}

page 71429 "LT CNT H DLI L"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT DLI L") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

page 71222 "LT CNT DLI C"
{
    PageType = CardPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    DelayedInsert = true;
    layout { area(Content) { group(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
}

page 71223 "LT CNT H DLI C"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT DLI C") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

page 71224 "LT CNT ASK L"
{
    PageType = ListPart;
    SourceTable = "LT CNT Num";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;
    layout { area(Content) { repeater(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
}

page 71225 "LT CNT H ASK L"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT ASK L") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

page 71226 "LT CNT INF C"
{
    PageType = CardPart;
    SourceTable = "LT CNT Line";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { group(Rep) { field(Head; Rec.Head) { ApplicationArea = All; } field("No."; Rec."No.") { ApplicationArea = All; } field(Qty; Rec.Qty) { ApplicationArea = All; } field(Kind; Rec.Kind) { ApplicationArea = All; } } } }
}

page 71227 "LT CNT H INF C"
{
    PageType = Card;
    SourceTable = "LT CNT Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(P; "LT CNT INF C") { ApplicationArea = All; SubPageLink = Head = const('H1'); } } }
}

codeunit 71414 "LT CNT Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Row1_ListPart_FirstPrevNoSave()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row1_ListPart_FirstPrevNoSave();
        Check(R, ' First=Yes //5 [Ins //0;] Previous=No //5 [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row1_ListPart_FirstPrevNoSave() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Previous=' + Format(H.P.Previous());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row1_CardPart_LastNoSave()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row1_CardPart_LastNoSave();
        Check(R, ' Last=No //5 [Ins //0;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row1_CardPart_LastNoSave() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' Last=' + Format(H.P.Last());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_ListPart_NextFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_ListPart_NextFails();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_ListPart_NextFails() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_ListPart_LastFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_ListPart_LastFails();
        Check(R, ' Last=Yes //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_ListPart_LastFails() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' Last=' + Format(H.P.Last());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_ListPart_GoToKeyFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_ListPart_GoToKeyFails();
        Check(R, ' GoToKey=No //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_ListPart_GoToKeyFails() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' GoToKey=' + Format(H.P.GoToKey('H1', 'L1'));
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_ListPart_NewFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_ListPart_NewFails();
        Check(R, ' New //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_ListPart_NewFails() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        H.P.New();
        R += ' New ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_CardPart_FirstFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_CardPart_FirstFails();
        Check(R, ' First=Yes //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_CardPart_FirstFails() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_CardPart_NextFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_CardPart_NextFails();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_CardPart_NextFails() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_ListPart_UpdateFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_ListPart_UpdateFails();
        Check(R, ' Upd //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_ListPart_UpdateFails() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        H.P.Upd.Invoke();
        R += ' Upd ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_CardPart_UpdateFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_CardPart_UpdateFails();
        Check(R, ' Upd //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_CardPart_UpdateFails() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        H.P.Upd.Invoke();
        R += ' Upd ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_ListPart_PartActionFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_ListPart_PartActionFails();
        Check(R, ' Act //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_ListPart_PartActionFails() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        H.P.Act.Invoke();
        R += ' Act ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_CardPart_PartActionFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_CardPart_PartActionFails();
        Check(R, ' Act //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_CardPart_PartActionFails() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        H.P.Act.Invoke();
        R += ' Act ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_ListPart_HostActionFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_ListPart_HostActionFails();
        Check(R, ' HAct //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_ListPart_HostActionFails() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        H.HAct.Invoke();
        R += ' HAct ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row2_CardPart_HostActionFails()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row2_CardPart_HostActionFails();
        Check(R, ' HAct //5 [Ins //0;Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row2_CardPart_HostActionFails() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        H.HAct.Invoke();
        R += ' HAct ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row3_ListPart_NotSavedAgain()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row3_ListPart_NotSavedAgain();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] Next=No //6 [] First=Yes //6 [] Previous=No //6 [] Last=Yes //6 [] GoToKey=No //6 [] New //6 [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row3_ListPart_NotSavedAgain() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.Qty.SetValue(6);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Previous=' + Format(H.P.Previous());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Last=' + Format(H.P.Last());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' GoToKey=' + Format(H.P.GoToKey('H1', 'L1'));
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.New();
        R += ' New ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row3_CardPart_NotSavedAgain()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row3_CardPart_NotSavedAgain();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] First=Yes //6 [] Next=No //6 [] Previous=No //6 [] Last=No //6 [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row3_CardPart_NotSavedAgain() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.Qty.SetValue(6);
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Previous=' + Format(H.P.Previous());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Last=' + Format(H.P.Last());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row4_ListPart_CloseRaises()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row4_ListPart_CloseRaises();
        Check(R, ' Close:mod raised [Ins //0;Mod //5;]');
    end;

    local procedure Run_Row4_ListPart_CloseRaises() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        asserterror H.Close();
        R += ' Close:' + GetLastErrorText() + ' [' + Log.Take() + ']';
    end;

    [Test]
    procedure Row4_CardPart_CloseRaises()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row4_CardPart_CloseRaises();
        Check(R, ' Close:mod raised [Ins //0;Mod //5;]');
    end;

    local procedure Run_Row4_CardPart_CloseRaises() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        asserterror H.Close();
        R += ' Close:' + GetLastErrorText() + ' [' + Log.Take() + ']';
    end;

    [Test]
    procedure Row5_ListPart_VarGone()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        Run_Row5_ListPart_VarGone(R);
        R += ' gone [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, ' see //5 [Ins //0;] gone [Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row5_ListPart_VarGone(var R: Text)
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
    end;

    [Test]
    procedure Row5_CardPart_VarGone()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        Run_Row5_CardPart_VarGone(R);
        R += ' gone [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, ' see //5 [Ins //0;] gone [Mod //5;] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row5_CardPart_VarGone(var R: Text)
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
    end;

    [Test]
    procedure Row6_ListPart_EndsWithError()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        asserterror Run_Row6_ListPart_EndsWithError();
        R := 'error=' + GetLastErrorText() + ' [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, 'error=mod raised [Mod //5;] rows=H1/L1/8,');
    end;

    local procedure Run_Row6_ListPart_EndsWithError()
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        Error('own error');
    end;

    [Test]
    procedure Row6_CardPart_EndsWithError()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        asserterror Run_Row6_CardPart_EndsWithError();
        R := 'error=' + GetLastErrorText() + ' [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, 'error=mod raised [Mod //5;] rows=H1/L1/8,');
    end;

    local procedure Run_Row6_CardPart_EndsWithError()
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        Error('own error');
    end;

    [Test]
    procedure Row7_ListPart_RefusedClose()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row7_ListPart_RefusedClose();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] Close [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row7_ListPart_RefusedClose() R: Text
    var
        H: TestPage "LT CNT H E L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.Close();
        R += ' Close [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row7_CardPart_RefusedClose()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Row7_CardPart_RefusedClose();
        Check(R, ' Next=No //5 [New //0;Curr //0;Ins //0;Mod //5;] Close [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row7_CardPart_RefusedClose() R: Text
    var
        H: TestPage "LT CNT H E C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.Close();
        R += ' Close [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Row8_ListPart_RefusedVarGone()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        Run_Row8_ListPart_RefusedVarGone(R);
        R += ' gone [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] gone [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row8_ListPart_RefusedVarGone(var R: Text)
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
    end;

    [Test]
    procedure Row8_CardPart_RefusedVarGone()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        Run_Row8_CardPart_RefusedVarGone(R);
        R += ' gone [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] gone [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Row8_CardPart_RefusedVarGone(var R: Text)
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
    end;

    [Test]
    procedure Row8_ListPart_RefusedError()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        asserterror Run_Row8_ListPart_RefusedError();
        R := 'error=' + GetLastErrorText() + ' [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, 'error=own error [] rows=H1/L1/8,');
    end;

    local procedure Run_Row8_ListPart_RefusedError()
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        Error('own error');
    end;

    [Test]
    procedure Row8_CardPart_RefusedError()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        asserterror Run_Row8_CardPart_RefusedError();
        R := 'error=' + GetLastErrorText() + ' [' + Log.Take() + '] rows=' + Data.Rows();
        Check(R, 'error=own error [] rows=H1/L1/8,');
    end;

    local procedure Run_Row8_CardPart_RefusedError()
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        Error('own error');
    end;

    [Test]
    procedure Key_ListPart_WholeKey()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Key_ListPart_WholeKey();
        Check(R, ' see /K1/5 [Ins //0;] Next=Yes //0 [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Key_ListPart_WholeKey() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        H.P."No.".SetValue('K1');
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Key_ListPart_WholeKeyRefused()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Key_ListPart_WholeKeyRefused();
        Check(R, ' Next=No //5 [Ins //0;Mod //5;] see /K1/5 [] First=Yes /K1/5 [] GoToKey=No //0 [] Previous=No //0 [] Next=Yes //0 [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Key_ListPart_WholeKeyRefused() R: Text
    var
        H: TestPage "LT CNT H M L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P."No.".SetValue('K1');
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' GoToKey=' + Format(H.P.GoToKey('H1', 'L1'));
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Previous=' + Format(H.P.Previous());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Key_CardPart_WholeKey()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Key_CardPart_WholeKey();
        Check(R, ' see /K1/5 [Ins //0;] Next=Yes H1/L1/8 [] rows=//0,H1/L1/8,');
    end;

    local procedure Run_Key_CardPart_WholeKey() R: Text
    var
        H: TestPage "LT CNT H M C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        H.P."No.".SetValue('K1');
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Key_ListPart_PartKey()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Key_ListPart_PartKey();
        Check(R, ' see /5 [] Next=Yes /0 [] rows=//5,H1/L1/8,');
    end;

    local procedure Run_Key_ListPart_PartKey() R: Text
    var
        H: TestPage "LT CNT H X L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        H.P."No.".SetValue('K1');
        R += ' see ' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Key_ListPart_PartKeyOnRow()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Key_ListPart_PartKeyOnRow();
        Check(R, ' see /5 [] Next=Yes /0 [] rows=//5,H1/L1/8,');
    end;

    local procedure Run_Key_ListPart_PartKeyOnRow() R: Text
    var
        H: TestPage "LT CNT H X L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.Qty.SetValue(5);
        H.P.Last();
        H.P."No.".SetValue('K2');
        R += ' see ' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Key_CardPart_PartKey()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Key_CardPart_PartKey();
        Check(R, ' see /5 [] Next=Yes L1/8 [] rows=//5,H1/L1/8,');
    end;

    local procedure Run_Key_CardPart_PartKey() R: Text
    var
        H: TestPage "LT CNT H X C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        H.P.Qty.SetValue(5);
        H.P."No.".SetValue('K1');
        R += ' see ' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Prop_DEF_L_Typed()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Prop_DEF_L_Typed();
        Check(R, ' see //0 [] see //5 [] rows=//0,H1/L1/8, First=Yes //5 [] Next=Yes //0 [] rows=//5,H1/L1/8,');
    end;

    local procedure Run_Prop_DEF_L_Typed() R: Text
    var
        H: TestPage "LT CNT H DEF L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Prop_DEF_C_Typed()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Prop_DEF_C_Typed();
        Check(R, ' see //0 [] see //5 [] rows=//0,H1/L1/8, First=No // [] Next=Yes H1/L1/8 [] rows=//5,H1/L1/8,');
    end;

    local procedure Run_Prop_DEF_C_Typed() R: Text
    var
        H: TestPage "LT CNT H DEF C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Prop_DLI_L_Typed()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Prop_DLI_L_Typed();
        Check(R, ' see //0 [] see //5 [] rows=H1/L1/8, First=No //5 [] Next=Yes //0 [] rows=//5,H1/L1/8,');
    end;

    local procedure Run_Prop_DLI_L_Typed() R: Text
    var
        H: TestPage "LT CNT H DLI L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Prop_DLI_C_Typed()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Prop_DLI_C_Typed();
        Check(R, ' see //0 [] see //5 [] rows=H1/L1/8, First=No // [] Next=Yes H1/L1/8 [] rows=//5,H1/L1/8,');
    end;

    local procedure Run_Prop_DLI_C_Typed() R: Text
    var
        H: TestPage "LT CNT H DLI C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        H.P.New();
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    [Test]
    procedure Prop_ASK_L_Typed()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Prop_ASK_L_Typed();
        Check(R, ' see /0/0 [] see /0/5 [] rows=H1/10000/8, First=No /0/5 [] Next=Yes /0/0 [] rows=/10000/5,H1/10000/8,');
    end;

    local procedure Run_Prop_ASK_L_Typed() R: Text
    var
        H: TestPage "LT CNT H ASK L";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        H.P.Qty.SetValue(5);
        R += ' see ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.NumRows();
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' Next=' + Format(H.P.Next());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.NumRows();
    end;

    [Test]
    procedure Prop_INF_C_Typed()
    var
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
        R: Text;
    begin
        Data.Init();
        R := Run_Prop_INF_C_Typed();
        Check(R, ' First=No // [] Set:The row does not exist on the TestPage. [] New:New method failed because Insert is not allowed. Page = LT CNT INF C, Id = 71226. [] GoToKey=Yes H1/L1/8 [] rows=H1/L1/8,');
    end;

    local procedure Run_Prop_INF_C_Typed() R: Text
    var
        H: TestPage "LT CNT H INF C";
        Data: Codeunit "LT CNT Data";
        Log: Codeunit "LT CNT Log";
    begin
        H.OpenEdit();
        Log.Take();
        R += ' First=' + Format(H.P.First());
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        asserterror H.P.Qty.SetValue(5);
        R += ' Set:' + GetLastErrorText() + ' [' + Log.Take() + ']';
        asserterror H.P.New();
        R += ' New:' + GetLastErrorText() + ' [' + Log.Take() + ']';
        R += ' GoToKey=' + Format(H.P.GoToKey('H1', 'L1'));
        R += ' ' + H.P.Head.Value() + '/' + H.P."No.".Value() + '/' + H.P.Qty.Value() + ' [' + Log.Take() + ']';
        R += ' rows=' + Data.Rows();
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Observer.Observe('r', Actual);
        Observer.Expect('r', Expected);
        Observer.Verify();
    end;
}
