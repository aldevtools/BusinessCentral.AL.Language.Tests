// What a report variable and the next run start with after a run that ended in an error, SaveValues reports.
// "RSG Tests" uses one global variable across its three tests, in this order.
report 95558 "RSG Saved"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
                field(Note; Note) { ApplicationArea = All; }
            }
        }
    }

    var
        Qty: Integer;
        Note: Text[30];
        Fail: Boolean;

    trigger OnPreReport()
    begin
        if Fail then
            Error('stop');
    end;

    procedure SetFail(NewFail: Boolean)
    begin
        Fail := NewFail;
    end;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;

    procedure SetNote(NewNote: Text[30])
    begin
        Note := NewNote;
    end;
}

codeunit 95558 "RSG Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Option Store,Read;
        Kept: Report "RSG Saved";

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Global_FailedRunWithoutPage()
    begin
        Store();
        Kept.UseRequestPage(false);
        Kept.SetFail(true);
        asserterror Kept.RunModal();
        Same(Kept, 7);
    end;

    [Test]
    procedure Global_LaterGetter()
    begin
        Same(Kept, 7);
    end;

    [Test]
    procedure Global_LaterRunAfterDeleteAll()
    begin
        DeleteRows();
        Kept.SetFail(false);
        asserterror Kept.RunModal();
        if StrPos(GetLastErrorText(), 'Unhandled UI: RequestPage') <> 1 then
            Error('[[%1]]', GetLastErrorText());
        Same(Kept, 0);
    end;

    local procedure Store()
    var
        Saved: Report "RSG Saved";
    begin
        Mode := Mode::Store;
        Saved.RunModal();
        Commit();
        Mode := Mode::Read;
    end;

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RSG Saved");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure Same(var Saved: Report "RSG Saved"; Expected: Integer)
    begin
        if Saved.GetQty() <> Expected then
            Error('%1, expected %2', Saved.GetQty(), Expected);
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "RSG Saved")
    begin
        if Mode = Mode::Store then begin
            RequestPage.Qty.SetValue(7);
            RequestPage.OK().Invoke();
        end else
            RequestPage.Cancel().Invoke();
    end;
}

table 95559 "RSH Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; "No.") { } }
}

codeunit 95560 "RSH Log"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Add(Entry: Text)
    begin
        Seen += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Seen;
        Seen := '';
    end;
}

report 95559 "RSH Saved"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RSH Row") { DataItemTableView = sorting("No.") order(descending); }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(BaseNo; BaseNo) { ApplicationArea = All; }
            }
        }
    }

    var
        BaseNo: Integer;
}

reportextension 95559 "RSH Saved Ext" extends "RSH Saved"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(Added)
                {
                    field(Flag; Flag) { ApplicationArea = All; }
                    field(Note; Note) { ApplicationArea = All; }
                    field(Quantity; Quantity) { ApplicationArea = All; }
                }
            }
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "RSH Log";
    begin
        Log.Add(StrSubstNo('%1/%2/%3', Format(Flag, 0, 9), Note, Quantity));
        if Note = 'raise' then
            Error('from the report');
    end;

    procedure SetNote(NewNote: Text[30])
    begin
        Note := NewNote;
    end;

    var
        Flag: Boolean;
        Note: Text[30];
        Quantity: Decimal;
}

codeunit 95561 "RSH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RSH Log";
        Mode: Option Read,SetMeasured,ErrorOnly;

    local procedure RunWith(NewMode: Option)
    begin
        Commit();
        Mode := NewMode;
        Report.RunModal(Report::"RSH Saved");
    end;

    local procedure Same(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Log.Take();
        if Actual <> Expected then
            Error('%1, expected %2', Actual, Expected);
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure RunAfterAHandlerError_RunsAgain()
    var
        Saved: Report "RSH Saved";
    begin
        RunWith(Mode::SetMeasured);
        Commit();
        Mode := Mode::ErrorOnly;
        asserterror Saved.RunModal();
        Commit();
        Log.Take();
        Mode := Mode::Read;
        Saved.Run();
        Same('true/x/0;');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure RunModalAfterAnErrorInTheRun_KeepsTheCallersNote()
    var
        Saved: Report "RSH Saved";
    begin
        RunWith(Mode::SetMeasured);
        Saved.SetNote('raise');
        Commit();
        Log.Take();
        Mode := Mode::Read;
        asserterror Saved.RunModal();
        Commit();
        Log.Take();
        Mode := Mode::Read;
        asserterror Saved.RunModal();
        if GetLastErrorText() <> 'from the report' then
            Error('[[%1]]', GetLastErrorText());
        Same('true/raise/0;');
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "RSH Saved")
    begin
        if Mode = Mode::SetMeasured then begin
            RequestPage.Flag.SetValue(true);
            RequestPage.Note.SetValue('x');
        end;
        if Mode = Mode::ErrorOnly then
            Error('from the handler');
        RequestPage.OK().Invoke();
    end;
}
