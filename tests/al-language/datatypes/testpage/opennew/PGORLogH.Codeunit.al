// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); tables 57200 and 57201 (OpenNewRowTables.al), pages 57210 to 57219, log; SH Trace (codeunit 53001)
//   codeunit 57208, test codeunit 57290
// Probe: written as a standalone extension and run on a local BC on Linux (27.5, 28.5, 29.0, the CI setup of each leg); every
//   literal asserted below is what those tiers produced, the same on all three. The corpus CI matrix checks them again.
// Area: TestPage.OpenNew() on a page whose OnOpenPage inserted rows into Rec (al-runner issue 7811, review of al-runner PR 10327),
//   the cells next to OpenNewTempOnOpenPageRow.al: a NavigatePage over a DATABASE table with an Integer key whose OnOpenPage
//   inserts row 1 while a row stored before the open sorts before it (0) or after it (5), inserts two rows (1, 2), three rows,
//   or two rows in descending order (2, 1); the same pages with the logging triggers OnNewRecord, OnAfterGetCurrRecord,
//   OnInsertRecord, OnModifyRecord and OnClosePage; a Card over a temporary table with a Code key whose OnOpenPage inserts
//   key 'A', where the test types key 'A', key 'B' or no key, then a Label, then Close; a Card over a temporary table whose
//   OnOpenPage inserts the blank row (Init, Insert) with a Code key and with an Integer key.
// Observed: Editable(), the key and Label shown after the open and after SetValue, the stored rows after the open and at the
//   end (key:Label), whether SetValue of the key and of Label raise (text and code), whether Close raises, and the trigger log
//   (N new record, C current record, I insert, M modify, X close with Rec.Count and Rec's row).
// Result: the database NavigatePage shows the row Rec stands on after OnOpenPage (1; 2 after 1, 2; 3 after 1, 2, 3; 1 after
//   2, 1), whatever rows are stored before or after it. The open runs only C (no N); SetValue edits that row and runs no
//   trigger; Close modifies it (M, then X) and inserts nothing; the stored rows keep their values. The temporary Card with key
//   'A' starts a new row (N): typing 'A' succeeds, the next SetValue (Label) inserts the row and fails with code
//   TestValidation, "Validation error for Field: ,  Message = 'The record in table PGOR Coded already exists. ...'" (I:A ran),
//   and Close then succeeds with no trigger. Typing 'B', or no key, inserts at the Label SetValue (I) and Close modifies (M).
//   The temporary Card over a blank inserted row fails the same way at the Label SetValue with a Code key ('') and with an
//   Integer key (0), and Close succeeds; over a Guid key (OpenNewTempOnOpenPageRow.al CardTemp_OpenNew_SetValue_Close)
//   SetValue succeeds and Close fails with TestWrapped.
// Not measured: a database Card; a database source whose OnOpenPage moves Rec (FindFirst, Get; measured over a temporary
//   source in OpenNewRowCount.al); filters or marks on Rec; OpenEdit and OpenView of these pages; a Card with DelayedInsert.
// local object: the page types, the source, the stored rows and the insert order are what the tests check
// BC versions: 27, 28, 29

page 57210 "PGOR Nav Db Num"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.No) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.No := 1;
        Rec.Insert();
    end;
}

page 57211 "PGOR Nav Db Num Logged"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.No) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.No := 1;
        Rec.Insert();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Format(Rec.No) + ':' + Rec.Label);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Format(Rec.No) + ':' + Rec.Label);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Format(Rec.No) + ':' + Rec.Label);
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X:' + Format(Rec.Count()) + ':' + Format(Rec.No) + ':' + Rec.Label);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 57212 "PGOR Nav Db Two"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.No) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
    end;
}

page 57213 "PGOR Nav Db Two Logged"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.No) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Format(Rec.No) + ':' + Rec.Label);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Format(Rec.No) + ':' + Rec.Label);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Format(Rec.No) + ':' + Rec.Label);
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X:' + Format(Rec.Count()) + ':' + Format(Rec.No) + ':' + Rec.Label);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 57214 "PGOR Card Temp Code"
{
    PageType = Card;
    SourceTable = "PGOR Coded";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.Code) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Code := 'A';
        Rec.Insert();
    end;
}

page 57215 "PGOR Card Temp Code Logged"
{
    PageType = Card;
    SourceTable = "PGOR Coded";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.Code) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Code := 'A';
        Rec.Insert();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Format(Rec.Code) + ':' + Rec.Label);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I:' + Format(Rec.Code) + ':' + Rec.Label);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M:' + Format(Rec.Code) + ':' + Rec.Label);
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('X:' + Format(Rec.Count()) + ':' + Format(Rec.Code) + ':' + Rec.Label);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 57216 "PGOR Nav Db Three"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.No) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
    end;
}

page 57217 "PGOR Nav Db Desc"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.No) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 1;
        Rec.Insert();
    end;
}

page 57218 "PGOR Card Temp Blank Code"
{
    PageType = Card;
    SourceTable = "PGOR Coded";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.Code) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

page 57219 "PGOR Card Temp Blank No"
{
    PageType = Card;
    SourceTable = "PGOR Numbered";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(KeyCtl; Rec.No) { ApplicationArea = All; }
            field(LabelCtl; Rec.Label) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;
}

codeunit 57290 "PGOR Db Source Test"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Numbered: Record "PGOR Numbered";
        Coded: Record "PGOR Coded";
    begin
        Numbered.DeleteAll();
        Coded.DeleteAll();
        Log.Take();
    end;

    local procedure NumberedRows() Rows: Text
    var
        Numbered: Record "PGOR Numbered";
    begin
        if Numbered.FindSet() then
            repeat
                Rows += Format(Numbered.No) + ':' + Numbered.Label + ' ';
            until Numbered.Next() = 0;
    end;

    local procedure CodedRows() Rows: Text
    var
        Coded: Record "PGOR Coded";
    begin
        if Coded.FindSet() then
            repeat
                Rows += Coded.Code + ':' + Coded.Label + ' ';
            until Coded.Next() = 0;
    end;

    [TryFunction]
    local procedure TrySetP57210(var P: TestPage "PGOR Nav Db Num")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57210(var P: TestPage "PGOR Nav Db Num")
    begin
        P.Close();
    end;

    [Test]
    procedure NavDbNum_NoStoredRow()
    var
        P: TestPage "PGOR Nav Db Num";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57210(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57210(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('stored rows at end', '1:Draft ');
        Observer.Verify();
    end;

    [Test]
    procedure NavDbNum_StoredRowBefore()
    var
        P: TestPage "PGOR Nav Db Num";
        Stored: Record "PGOR Numbered";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        Stored.Init();
        Stored.No := 0;
        Stored.Label := 'Stored';
        Stored.Insert();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57210(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57210(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '0:Stored 1: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('stored rows at end', '0:Stored 1:Draft ');
        Observer.Verify();
    end;

    [Test]
    procedure NavDbNum_StoredRowAfter()
    var
        P: TestPage "PGOR Nav Db Num";
        Stored: Record "PGOR Numbered";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        Stored.Init();
        Stored.No := 5;
        Stored.Label := 'Stored';
        Stored.Insert();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57210(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57210(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: 5:Stored ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('stored rows at end', '1:Draft 5:Stored ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57211(var P: TestPage "PGOR Nav Db Num Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57211(var P: TestPage "PGOR Nav Db Num Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavDbNumLogged_NoStoredRow()
    var
        P: TestPage "PGOR Nav Db Num Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57211(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57211(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('log of the open', 'C:1: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:1:Draft X:1:1:Draft ');
        Observer.Expect('stored rows at end', '1:Draft ');
        Observer.Verify();
    end;

    [Test]
    procedure NavDbNumLogged_StoredRowBefore()
    var
        P: TestPage "PGOR Nav Db Num Logged";
        Stored: Record "PGOR Numbered";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        Stored.Init();
        Stored.No := 0;
        Stored.Label := 'Stored';
        Stored.Insert();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57211(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57211(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('log of the open', 'C:1: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '0:Stored 1: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:1:Draft X:2:1:Draft ');
        Observer.Expect('stored rows at end', '0:Stored 1:Draft ');
        Observer.Verify();
    end;

    [Test]
    procedure NavDbNumLogged_StoredRowAfter()
    var
        P: TestPage "PGOR Nav Db Num Logged";
        Stored: Record "PGOR Numbered";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        Stored.Init();
        Stored.No := 5;
        Stored.Label := 'Stored';
        Stored.Insert();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57211(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57211(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('log of the open', 'C:1: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: 5:Stored ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:1:Draft X:2:1:Draft ');
        Observer.Expect('stored rows at end', '1:Draft 5:Stored ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57212(var P: TestPage "PGOR Nav Db Two")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57212(var P: TestPage "PGOR Nav Db Two")
    begin
        P.Close();
    end;

    [Test]
    procedure NavDbTwo_NoStoredRow()
    var
        P: TestPage "PGOR Nav Db Two";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57212(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57212(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: 2: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('stored rows at end', '1: 2:Draft ');
        Observer.Verify();
    end;

    [Test]
    procedure NavDbTwo_StoredRowBefore()
    var
        P: TestPage "PGOR Nav Db Two";
        Stored: Record "PGOR Numbered";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        Stored.Init();
        Stored.No := 0;
        Stored.Label := 'Stored';
        Stored.Insert();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57212(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57212(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '0:Stored 1: 2: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('stored rows at end', '0:Stored 1: 2:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57213(var P: TestPage "PGOR Nav Db Two Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57213(var P: TestPage "PGOR Nav Db Two Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavDbTwoLogged_NoStoredRow()
    var
        P: TestPage "PGOR Nav Db Two Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57213(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57213(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('log of the open', 'C:2: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: 2: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:2:Draft X:2:2:Draft ');
        Observer.Expect('stored rows at end', '1: 2:Draft ');
        Observer.Verify();
    end;

    [Test]
    procedure NavDbTwoLogged_StoredRowBefore()
    var
        P: TestPage "PGOR Nav Db Two Logged";
        Stored: Record "PGOR Numbered";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        Stored.Init();
        Stored.No := 0;
        Stored.Label := 'Stored';
        Stored.Insert();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57213(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57213(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('log of the open', 'C:2: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '0:Stored 1: 2: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:2:Draft X:3:2:Draft ');
        Observer.Expect('stored rows at end', '0:Stored 1: 2:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57214(var P: TestPage "PGOR Card Temp Code")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57214(var P: TestPage "PGOR Card Temp Code")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryKeyP57214(var P: TestPage "PGOR Card Temp Code"; NewKey: Text)
    begin
        P.KeyCtl.SetValue(NewKey);
    end;

    [Test]
    procedure CardTempCode_TypeInsertedKey()
    var
        P: TestPage "PGOR Card Temp Code";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TryKeyP57214(P, 'A') then
            Observer.Observe('SetValue key', 'ok')
        else
            Observer.ObserveError('SetValue key error');
        if TrySetP57214(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57214(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue key', 'ok');
        Observer.Expect('SetValue error|text', 'Validation error for Field: ,  Message = ''The record in table PGOR Coded already exists. Identification fields and values: Code=''A''''');
        Observer.Expect('SetValue error|code', 'TestValidation');
        Observer.Expect('shown key after SetValue', 'A');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure CardTempCode_TypeOtherKey()
    var
        P: TestPage "PGOR Card Temp Code";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TryKeyP57214(P, 'B') then
            Observer.Observe('SetValue key', 'ok')
        else
            Observer.ObserveError('SetValue key error');
        if TrySetP57214(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57214(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue key', 'ok');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', 'B');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure CardTempCode_LabelOnly()
    var
        P: TestPage "PGOR Card Temp Code";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57214(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57214(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57215(var P: TestPage "PGOR Card Temp Code Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57215(var P: TestPage "PGOR Card Temp Code Logged")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryKeyP57215(var P: TestPage "PGOR Card Temp Code Logged"; NewKey: Text)
    begin
        P.KeyCtl.SetValue(NewKey);
    end;

    [Test]
    procedure CardTempCodeLogged_TypeInsertedKey()
    var
        P: TestPage "PGOR Card Temp Code Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TryKeyP57215(P, 'A') then
            Observer.Observe('SetValue key', 'ok')
        else
            Observer.ObserveError('SetValue key error');
        Observer.Observe('log of SetValue key', Log.Take());
        if TrySetP57215(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57215(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'N C:: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue key', 'ok');
        Observer.Expect('log of SetValue key', '');
        Observer.Expect('SetValue error|text', 'Validation error for Field: ,  Message = ''The record in table PGOR Coded already exists. Identification fields and values: Code=''A''''');
        Observer.Expect('SetValue error|code', 'TestValidation');
        Observer.Expect('log of SetValue', 'I:A: ');
        Observer.Expect('shown key after SetValue', 'A');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure CardTempCodeLogged_TypeOtherKey()
    var
        P: TestPage "PGOR Card Temp Code Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TryKeyP57215(P, 'B') then
            Observer.Observe('SetValue key', 'ok')
        else
            Observer.ObserveError('SetValue key error');
        Observer.Observe('log of SetValue key', Log.Take());
        if TrySetP57215(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57215(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'N C:: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue key', 'ok');
        Observer.Expect('log of SetValue key', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'I:B: ');
        Observer.Expect('shown key after SetValue', 'B');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:B:Draft X:2:B:Draft ');
        Observer.Verify();
    end;

    [Test]
    procedure CardTempCodeLogged_LabelOnly()
    var
        P: TestPage "PGOR Card Temp Code Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57215(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57215(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'N C:: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'I:: ');
        Observer.Expect('shown key after SetValue', '');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M::Draft X:2::Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57216(var P: TestPage "PGOR Nav Db Three")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57216(var P: TestPage "PGOR Nav Db Three")
    begin
        P.Close();
    end;

    [Test]
    procedure NavDbThree_NoStoredRow()
    var
        P: TestPage "PGOR Nav Db Three";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57216(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57216(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '3');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: 2: 3: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '3');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('stored rows at end', '1: 2: 3:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57217(var P: TestPage "PGOR Nav Db Desc")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57217(var P: TestPage "PGOR Nav Db Desc")
    begin
        P.Close();
    end;

    [Test]
    procedure NavDbDesc_NoStoredRow()
    var
        P: TestPage "PGOR Nav Db Desc";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        Observer.Observe('stored rows after open', NumberedRows());
        if TrySetP57217(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57217(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('stored rows at end', NumberedRows());
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('stored rows after open', '1: 2: ');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('stored rows at end', '1:Draft 2: ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57218(var P: TestPage "PGOR Card Temp Blank Code")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57218(var P: TestPage "PGOR Card Temp Blank Code")
    begin
        P.Close();
    end;

    [Test]
    procedure CardTempBlankCode_LabelOnly()
    var
        P: TestPage "PGOR Card Temp Blank Code";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57218(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57218(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue error|text', 'Validation error for Field: ,  Message = ''The record in table PGOR Coded already exists. Identification fields and values: Code=''''''');
        Observer.Expect('SetValue error|code', 'TestValidation');
        Observer.Expect('shown key after SetValue', '');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57219(var P: TestPage "PGOR Card Temp Blank No")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57219(var P: TestPage "PGOR Card Temp Blank No")
    begin
        P.Close();
    end;

    [Test]
    procedure CardTempBlankNo_LabelOnly()
    var
        P: TestPage "PGOR Card Temp Blank No";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57219(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57219(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '0');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue error|text', 'Validation error for Field: ,  Message = ''The record in table PGOR Numbered already exists. Identification fields and values: No=''0''''');
        Observer.Expect('SetValue error|code', 'TestValidation');
        Observer.Expect('shown key after SetValue', '0');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

}
