// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (codeunit 69160); table 57200 (OpenNewRowTables.al), pages 57220 to 57239, log codeunit 57209,; SH Trace (codeunit 53001)
//   test codeunit 57291
// Probe: written as a standalone extension and run on a local BC on Linux (27.5, 28.5, 29.0, the CI setup of each leg); every
//   literal asserted below is what those tiers produced, the same on all three. The corpus CI matrix checks them again.
// Area: TestPage.OpenNew() on a NavigatePage over a TEMPORARY table with an Integer key whose OnOpenPage inserts several rows
//   (al-runner issue 7811, review of al-runner PR 10327: no cap at the row count, and Rec's row apart from the last row). Cells:
//   1, 2, 3 and 5 rows inserted in ascending key order; 2, 1 (Rec on the first row of the view); 1, 3, 2 (Rec in the middle);
//   1, 2, 3 then Rec.FindFirst(); 1, 2, 3 then Rec.Get(2); each page without and with the logging triggers OnNewRecord,
//   OnAfterGetCurrRecord, OnInsertRecord, OnModifyRecord and OnClosePage; SourceTableView order(descending) with 1, 2 and with
//   2, 1; a StandardDialog and a Document of the same shape (rows 1, 2, logging triggers).
// Observed: Editable(), the key and Label shown after the open and after SetValue, whether SetValue and Close raise, and the
//   trigger log (N new record, C current record, I insert, M modify, X close with Rec.Count and Rec's row).
// Result: the NavigatePage shows the row Rec stands on when OnOpenPage ends, for every row count and whatever the sort order:
//   the last inserted row, the row FindFirst or Get moved to, never simply the last row of the view. The open runs only C
//   (no N); SetValue edits that row and runs no trigger; Close modifies it (M:<key>:Draft) and inserts nothing. The
//   StandardDialog behaves the same (C:2, M:2:Draft, X:2). The Document starts a new row (N, key 0), inserts it at SetValue
//   (I:0) and modifies it at Close (X shows 3 rows).
// Not measured: more than 5 rows (no count effect between 1 and 5); a database source with more than three rows; Rec moved by
//   Next or SetRange in OnOpenPage; filters or marks on Rec.
// local object: the row counts, insert orders and positions of Rec are what the tests check
// BC versions: 27, 28, 29

page 57220 "PGOR Nav Temp One"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
    end;
}

page 57221 "PGOR Nav Temp One Logged"
{
    PageType = NavigatePage;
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

page 57222 "PGOR Nav Temp Two"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
    end;
}

page 57223 "PGOR Nav Temp Two Logged"
{
    PageType = NavigatePage;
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

page 57224 "PGOR Nav Temp Three"
{
    PageType = NavigatePage;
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

page 57225 "PGOR Nav Temp Three Logged"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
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

page 57226 "PGOR Nav Temp Five"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
        Rec.Init();
        Rec.No := 4;
        Rec.Insert();
        Rec.Init();
        Rec.No := 5;
        Rec.Insert();
    end;
}

page 57227 "PGOR Nav Temp Five Logged"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
        Rec.Init();
        Rec.No := 4;
        Rec.Insert();
        Rec.Init();
        Rec.No := 5;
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

page 57228 "PGOR Nav Temp Desc"
{
    PageType = NavigatePage;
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
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 1;
        Rec.Insert();
    end;
}

page 57229 "PGOR Nav Temp Desc Logged"
{
    PageType = NavigatePage;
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
        Rec.No := 2;
        Rec.Insert();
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

page 57230 "PGOR Nav Temp Mid"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
    end;
}

page 57231 "PGOR Nav Temp Mid Logged"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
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

page 57232 "PGOR Nav Temp First"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
        Rec.FindFirst();
    end;
}

page 57233 "PGOR Nav Temp First Logged"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
        Rec.FindFirst();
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

page 57234 "PGOR Nav Temp Get"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
        Rec.Get(2);
    end;
}

page 57235 "PGOR Nav Temp Get Logged"
{
    PageType = NavigatePage;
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
        Rec.No := 1;
        Rec.Insert();
        Rec.Init();
        Rec.No := 2;
        Rec.Insert();
        Rec.Init();
        Rec.No := 3;
        Rec.Insert();
        Rec.Get(2);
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

page 57236 "PGOR Nav Temp SortDesc"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";
    SourceTableTemporary = true;
    SourceTableView = sorting(No) order(descending);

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

page 57237 "PGOR Nav Temp SortDesc Rev"
{
    PageType = NavigatePage;
    SourceTable = "PGOR Numbered";
    SourceTableTemporary = true;
    SourceTableView = sorting(No) order(descending);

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

page 57238 "PGOR StdDialog Temp Logged"
{
    PageType = StandardDialog;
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

page 57239 "PGOR Document Temp Logged"
{
    PageType = Document;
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

codeunit 57291 "PGOR Row Count Test"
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
    local procedure TrySetP57220(var P: TestPage "PGOR Nav Temp One")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57220(var P: TestPage "PGOR Nav Temp One")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempOne_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp One";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57220(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57220(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57221(var P: TestPage "PGOR Nav Temp One Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57221(var P: TestPage "PGOR Nav Temp One Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempOneLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp One Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57221(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57221(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:1: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:1:Draft X:1:1:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57222(var P: TestPage "PGOR Nav Temp Two")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57222(var P: TestPage "PGOR Nav Temp Two")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempTwo_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Two";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57222(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57222(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57223(var P: TestPage "PGOR Nav Temp Two Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57223(var P: TestPage "PGOR Nav Temp Two Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempTwoLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Two Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57223(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57223(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:2: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:2:Draft X:2:2:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57224(var P: TestPage "PGOR Nav Temp Three")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57224(var P: TestPage "PGOR Nav Temp Three")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempThree_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Three";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57224(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57224(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '3');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '3');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57225(var P: TestPage "PGOR Nav Temp Three Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57225(var P: TestPage "PGOR Nav Temp Three Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempThreeLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Three Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57225(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57225(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:3: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '3');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '3');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:3:Draft X:3:3:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57226(var P: TestPage "PGOR Nav Temp Five")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57226(var P: TestPage "PGOR Nav Temp Five")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempFive_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Five";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57226(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57226(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '5');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '5');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57227(var P: TestPage "PGOR Nav Temp Five Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57227(var P: TestPage "PGOR Nav Temp Five Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempFiveLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Five Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57227(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57227(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:5: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '5');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '5');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:5:Draft X:5:5:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57228(var P: TestPage "PGOR Nav Temp Desc")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57228(var P: TestPage "PGOR Nav Temp Desc")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempDesc_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Desc";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57228(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57228(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57229(var P: TestPage "PGOR Nav Temp Desc Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57229(var P: TestPage "PGOR Nav Temp Desc Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempDescLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Desc Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57229(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57229(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:1: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:1:Draft X:2:1:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57230(var P: TestPage "PGOR Nav Temp Mid")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57230(var P: TestPage "PGOR Nav Temp Mid")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempMid_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Mid";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57230(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57230(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57231(var P: TestPage "PGOR Nav Temp Mid Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57231(var P: TestPage "PGOR Nav Temp Mid Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempMidLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Mid Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57231(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57231(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:2: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:2:Draft X:3:2:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57232(var P: TestPage "PGOR Nav Temp First")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57232(var P: TestPage "PGOR Nav Temp First")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempFirst_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp First";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57232(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57232(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57233(var P: TestPage "PGOR Nav Temp First Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57233(var P: TestPage "PGOR Nav Temp First Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempFirstLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp First Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57233(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57233(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:1: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:1:Draft X:3:1:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57234(var P: TestPage "PGOR Nav Temp Get")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57234(var P: TestPage "PGOR Nav Temp Get")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempGet_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Get";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57234(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57234(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57235(var P: TestPage "PGOR Nav Temp Get Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57235(var P: TestPage "PGOR Nav Temp Get Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempGetLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp Get Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57235(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57235(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:2: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:2:Draft X:3:2:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57236(var P: TestPage "PGOR Nav Temp SortDesc")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57236(var P: TestPage "PGOR Nav Temp SortDesc")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempSortDesc_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp SortDesc";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57236(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57236(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57237(var P: TestPage "PGOR Nav Temp SortDesc Rev")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57237(var P: TestPage "PGOR Nav Temp SortDesc Rev")
    begin
        P.Close();
    end;

    [Test]
    procedure NavTempSortDescRev_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Nav Temp SortDesc Rev";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57237(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57237(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '1');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('shown key after SetValue', '1');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57238(var P: TestPage "PGOR StdDialog Temp Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57238(var P: TestPage "PGOR StdDialog Temp Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure StdDialogTempLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR StdDialog Temp Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57238(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57238(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'C:2: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '2');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', '');
        Observer.Expect('shown key after SetValue', '2');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:2:Draft X:2:2:Draft ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetP57239(var P: TestPage "PGOR Document Temp Logged")
    begin
        P.LabelCtl.SetValue('Draft');
    end;

    [TryFunction]
    local procedure TryCloseP57239(var P: TestPage "PGOR Document Temp Logged")
    begin
        P.Close();
    end;

    [Test]
    procedure DocumentTempLogged_OpenNew_SetValue_Close()
    var
        P: TestPage "PGOR Document Temp Logged";
    begin
        Log.Reset();
        Log.SetSeparator(' ', false);
        Initialize();
        P.OpenNew();
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('editable', Format(P.Editable()));
        Observer.Observe('shown key after open', P.KeyCtl.Value());
        Observer.Observe('shown label after open', P.LabelCtl.Value());
        if TrySetP57239(P) then
            Observer.Observe('SetValue', 'ok')
        else
            Observer.ObserveError('SetValue error');
        Observer.Observe('log of SetValue', Log.Take());
        Observer.Observe('shown key after SetValue', P.KeyCtl.Value());
        Observer.Observe('shown label after SetValue', P.LabelCtl.Value());
        if TryCloseP57239(P) then
            Observer.Observe('Close', 'ok')
        else
            Observer.ObserveError('Close error');
        Observer.Observe('log of Close', Log.Take());
        Observer.Expect('log of the open', 'N C:0: ');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('shown key after open', '0');
        Observer.Expect('shown label after open', '');
        Observer.Expect('SetValue', 'ok');
        Observer.Expect('log of SetValue', 'I:0: ');
        Observer.Expect('shown key after SetValue', '0');
        Observer.Expect('shown label after SetValue', 'Draft');
        Observer.Expect('Close', 'ok');
        Observer.Expect('log of Close', 'M:0:Draft X:3:0:Draft ');
        Observer.Verify();
    end;

}
