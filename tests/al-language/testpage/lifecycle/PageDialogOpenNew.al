// TestPage OpenNew on a StandardDialog does not enter create mode. It opens the first row of the table, as OpenEdit
// does: OnNewRecord does not run, a changed value is written through OnModifyRecord, and no row is inserted.
// InsertAllowed = false changes nothing. On an empty table the page shows a blank row, OnNewRecord runs, and the first
// SetValue fails.
//
// A result is: the values read after the open call, the calls that failed (call!error), the same read after
// Name := 'b', then {what ran} (N OnNewRecord, I OnInsertRecord, M OnModifyRecord) and the stored rows.
//
// Measured with a standalone app on a local BC before this file was written.
// Fixtures used: Assert (60021), and the objects declared below.
// The same OpenNew on a page with a page extension is in PageTriggerAnswerShapes.al, StandardDialogOpenNewDoesNotInsert.

codeunit 95550 "PTV Open State"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Init()
    begin
        T := '';
    end;

    procedure Log(What: Text)
    begin
        T += What + ' ';
    end;

    procedure Trace(): Text
    begin
        exit(T.TrimEnd());
    end;
}

table 95549 "PTV Open Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 95560 "PTV Open Dialog"
{
    PageType = StandardDialog;
    SourceTable = "PTV Open Row";

    layout
    {
        area(content)
        {
            field(Id; Rec.Id) { }
            field(Name; Rec.Name) { }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        S.Log('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(true);
    end;

    var
        S: Codeunit "PTV Open State";
}

page 95561 "PTV Open Dialog No Insert"
{
    PageType = StandardDialog;
    SourceTable = "PTV Open Row";
    InsertAllowed = false;

    layout
    {
        area(content)
        {
            field(Id; Rec.Id) { }
            field(Name; Rec.Name) { }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        S.Log('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(true);
    end;

    var
        S: Codeunit "PTV Open State";
}

codeunit 95548 "PTV Open Step"
{
    var
        Dlg: TestPage "PTV Open Dialog";
        NoInsertDlg: TestPage "PTV Open Dialog No Insert";
        NoInsert: Boolean;
        Op: Text;
        Out: Text;

    procedure SetUp(NewNoInsert: Boolean; NewOp: Text)
    begin
        NoInsert := NewNoInsert;
        Op := NewOp;
        Out := '';
    end;

    procedure Result(): Text
    begin
        exit(Out);
    end;

    trigger OnRun()
    begin
        if NoInsert then
            case Op of
                'new':
                    NoInsertDlg.OpenNew();
                'edit':
                    NoInsertDlg.OpenEdit();
                'show':
                    Out := NoInsertDlg.Id.Value + '/' + NoInsertDlg.Name.Value + ' editable=' + Format(NoInsertDlg.Editable(), 0, 9);
                'name':
                    NoInsertDlg.Name.SetValue('b');
                'close':
                    NoInsertDlg.Close();
            end
        else
            case Op of
                'new':
                    Dlg.OpenNew();
                'edit':
                    Dlg.OpenEdit();
                'show':
                    Out := Dlg.Id.Value + '/' + Dlg.Name.Value + ' editable=' + Format(Dlg.Editable(), 0, 9);
                'name':
                    Dlg.Name.SetValue('b');
                'close':
                    Dlg.Close();
            end;
    end;
}

codeunit 95549 "PTV OpenNew Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        State: Codeunit "PTV Open State";

    [Test]
    procedure OpenNewModifiesTheFirstRow()
    begin
        Check(false, 'new', 2, 'show=10/r1 editable=true show=10/b editable=true {M} rows=10/b,20/r2,');
    end;

    [Test]
    procedure OpenNewWithoutInsertAllowedModifiesTheFirstRow()
    begin
        Check(true, 'new', 2, 'show=10/r1 editable=true show=10/b editable=true {M} rows=10/b,20/r2,');
    end;

    [Test]
    procedure OpenNewOnAnEmptyTable()
    begin
        Check(false, 'new', 0, 'show=/ editable=true name!TestRowNotFound:The row does not exist on the TestPage. show=/ editable=true {N} rows=');
    end;

    [Test]
    procedure OpenNewWithoutInsertAllowedOnAnEmptyTable()
    begin
        Check(true, 'new', 0, 'show=/ editable=true name!TestRowNotFound:The row does not exist on the TestPage. show=/ editable=true {N} rows=');
    end;

    [Test]
    procedure OpenEditModifiesTheFirstRow()
    begin
        Check(false, 'edit', 2, 'show=10/r1 editable=true show=10/b editable=true {M} rows=10/b,20/r2,');
        Check(true, 'edit', 2, 'show=10/r1 editable=true show=10/b editable=true {M} rows=10/b,20/r2,');
    end;

    [Test]
    procedure OpenEditOnAnEmptyTable()
    begin
        Check(false, 'edit', 0, 'show=/ editable=true name!TestRowNotFound:The row does not exist on the TestPage. show=/ editable=true {N} rows=');
    end;

    local procedure Check(NoInsert: Boolean; Mode: Text; Rows: Integer; Expected: Text)
    var
        Row: Record "PTV Open Row";
        Step: Codeunit "PTV Open Step";
        Call: Text;
        Result: Text;
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row.Id := I * 10;
            Row.Name := 'r' + Format(I);
            Row.Insert();
        end;
        State.Init();
        foreach Call in (Mode + ',show,name,show,close').Split(',') do begin
            Commit();
            Step.SetUp(NoInsert, Call);
            if Step.Run() then begin
                if Call = 'show' then
                    Result += 'show=' + Step.Result() + ' ';
            end else
                Result += Call + '!' + GetLastErrorCode() + ':' + GetLastErrorText() + ' ';
            ClearLastError();
        end;
        Result += '{' + State.Trace() + '} rows=';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + '/' + Row.Name + ',';
            until Row.Next() = 0;
        Assert.AreEqual(Expected, Result, Mode + ' on ' + Format(Rows) + ' rows');
    end;
}
