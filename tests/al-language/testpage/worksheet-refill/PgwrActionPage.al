// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160), PGWR Row (94480) and PGWR Log (94486); own objects 94496 - 94498
// local object: the page's triggers and actions are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: observed on the corpus CI matrix; every literal asserted is what the BC service tier produced.
// Facts: a Worksheet over a temporary table with only OnAfterGetRecord (Insert/Modify/DeleteAllowed false) holds 0 to 100 rows and the
//   test client stands on one of them. An action does nothing, does nothing but CurrPage.Update, moves Rec to the first row,
//   rewrites the same rows, replaces them with two or with 4 to 31 new rows, or fills an empty page from a header field.
//   H<h> = rows held, S<s> = the client's row, N<n> = new rows.
// Result (BC 27.5, 28.5, 29.0 alike): on a row reached by Next the row is read twice before the trigger, whatever the action does;
//   the first row, with no Next, once. After the trigger, with Rec on the first row, the client reads it, each row and it again.
//   With Rec left on a later row it reads that row, the rows from it on, that row again when rows follow it, then the rows before, nearest first.
//   A read by AssertEquals, Caption or Visible before the Fill action reads the same way (AssertEquals also from the third row).
// A load is 20 rows: with Rec on the first row the client reads at most 20 rows after the trigger, then the first again; with Rec
//   on a later row, at most 20 from that row on and at most 20 before it. An empty page a header field fills
//   reads the rows and then the first once. From 21 held rows or more, a Fill to two rows is read twice over.
//   Rewriting the same rows or moving to the first reads the same with and without CurrPage.Update (measured at S2: the move to the first row at 2 and 3 rows, the rewrite at 3).
//   In the Nothing and Keep 100-row tests the walk stops after 61 rows.
// ZoneFill, ZoneFillMid, ZoneFillLast: the header field leaves Rec on the first, the middle or the last new row; a Cur suffix is
//   the same page with OnAfterGetCurrRecord.
//   A field-filled page reads from Rec's row to the end, that row again when rows lie on both sides of it, the rows before it nearest first,
//   and with OnAfterGetCurrRecord the row twice and that trigger (rows 4, 19 and 20; Rec on the first, middle or last).
// Names: W_<action>_<open mode>_H<rows held>_S<row the client stands on>_<read before the action>[_N<new rows>].
// Not measured: other row triggers, other page shapes, more than 100 rows.

page 94496 "PGWR Actions"
{
    PageType = Worksheet;
    SourceTable = "PGWR Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                Caption = 'Zone';

                trigger OnValidate()
                begin
                    Log.Add('T');
                    Refill();
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            field(ZoneMid; ZoneMid)
            {
                Caption = 'ZoneMid';

                trigger OnValidate()
                begin
                    Log.Add('T');
                    Refill();
                    if Rec.Get(100 + Rec.Count() div 2) then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            field(ZoneLast; ZoneLast)
            {
                Caption = 'ZoneLast';

                trigger OnValidate()
                begin
                    Log.Add('T');
                    Refill();
                    if Rec.FindLast() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field(RowKey; Rec."Key") { Caption = 'Key'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    Log.Add('E');
                end;
            }
            action(NothingUpd)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(MoveFirst)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    if Rec.FindFirst() then;
                    Log.Add('E');
                end;
            }
            action(Keep)
            {
                trigger OnAction()
                var
                    I: Integer;
                begin
                    Log.Add('T');
                    Rec.DeleteAll();
                    for I := 1 to Log.RowsAtOpen() do begin
                        Rec."Key" := I * 10;
                        Rec.Insert();
                    end;
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(FillMany)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    Refill();
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(MoveFirstUpd)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(KeepNoUpd)
            {
                trigger OnAction()
                var
                    I: Integer;
                begin
                    Log.Add('T');
                    Rec.DeleteAll();
                    for I := 1 to Log.RowsAtOpen() do begin
                        Rec."Key" := I * 10;
                        Rec.Insert();
                    end;
                    if Rec.FindFirst() then;
                    Log.Add('E');
                end;
            }
            action(Fill)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    Rec.DeleteAll();
                    Rec."Key" := 101;
                    Rec.Insert();
                    Rec."Key" := 102;
                    Rec.Insert();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        I: Integer;
    begin
        Log.Add('O');
        for I := 1 to Log.RowsAtOpen() do begin
            Rec."Key" := I * 10;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Key"));
    end;

    var
        Log: Codeunit "PGWR Log";
        Zone: Code[10];
        ZoneMid: Code[10];
        ZoneLast: Code[10];

    local procedure Refill()
    var
        NewKey: Integer;
    begin
        Rec.DeleteAll();
        foreach NewKey in Log.Keys() do begin
            Rec."Key" := NewKey;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;
}

page 94498 "PGWR Actions Cur"
{
    PageType = Worksheet;
    SourceTable = "PGWR Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                Caption = 'Zone';

                trigger OnValidate()
                begin
                    Log.Add('T');
                    Refill();
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            field(ZoneMid; ZoneMid)
            {
                Caption = 'ZoneMid';

                trigger OnValidate()
                begin
                    Log.Add('T');
                    Refill();
                    if Rec.Get(100 + Rec.Count() div 2) then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            field(ZoneLast; ZoneLast)
            {
                Caption = 'ZoneLast';

                trigger OnValidate()
                begin
                    Log.Add('T');
                    Refill();
                    if Rec.FindLast() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            repeater(Lines)
            {
                Editable = false;
                field(RowKey; Rec."Key") { Caption = 'Key'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    Log.Add('E');
                end;
            }
            action(NothingUpd)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(MoveFirst)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    if Rec.FindFirst() then;
                    Log.Add('E');
                end;
            }
            action(Keep)
            {
                trigger OnAction()
                var
                    I: Integer;
                begin
                    Log.Add('T');
                    Rec.DeleteAll();
                    for I := 1 to Log.RowsAtOpen() do begin
                        Rec."Key" := I * 10;
                        Rec.Insert();
                    end;
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(FillMany)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    Refill();
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(MoveFirstUpd)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
            action(KeepNoUpd)
            {
                trigger OnAction()
                var
                    I: Integer;
                begin
                    Log.Add('T');
                    Rec.DeleteAll();
                    for I := 1 to Log.RowsAtOpen() do begin
                        Rec."Key" := I * 10;
                        Rec.Insert();
                    end;
                    if Rec.FindFirst() then;
                    Log.Add('E');
                end;
            }
            action(Fill)
            {
                trigger OnAction()
                begin
                    Log.Add('T');
                    Rec.DeleteAll();
                    Rec."Key" := 101;
                    Rec.Insert();
                    Rec."Key" := 102;
                    Rec.Insert();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        I: Integer;
    begin
        Log.Add('O');
        for I := 1 to Log.RowsAtOpen() do begin
            Rec."Key" := I * 10;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Key"));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Key"));
    end;

    var
        Log: Codeunit "PGWR Log";
        Zone: Code[10];
        ZoneMid: Code[10];
        ZoneLast: Code[10];

    local procedure Refill()
    var
        NewKey: Integer;
    begin
        Rec.DeleteAll();
        foreach NewKey in Log.Keys() do begin
            Rec."Key" := NewKey;
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;
}
