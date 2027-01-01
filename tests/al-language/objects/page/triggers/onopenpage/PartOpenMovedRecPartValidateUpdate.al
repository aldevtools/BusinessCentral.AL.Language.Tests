// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 57930 and 57931, codeunits 57930 (walker) and 57931 (tests), pages 57920 and 57921
// local object: what a moved-Rec ListPart reads and logs when a value typed into its own field runs an OnValidate that calls CurrPage.Update
// Probe (al-runner issue 10534, review of runner PR 10543, round 8e): probe PR 2239 measured a validated write on the part's
//   field whose OnValidate only logs, and a HOST field whose OnValidate calls CurrPage.Update(true). It did not measure the
//   PART's own field whose OnValidate calls CurrPage.Update. This file measures it, with a ListPart over a temporary source
//   without a link (rows 1 to N, Seq = No., an editable Note) on a ListPlus host opened by OpenEdit (host rows A, B, C) whose
//   part's OnOpenPage gets row R (or, in the controls, FindFirst). The part's Note OnValidate logs V<n> (n = Rec's No.) and calls
//   CurrPage.Update(x). Cells, each one test: (N, R) = (10, 2) with Update(true), Update(false), Update(); (30, 2) with
//   Update(true), Update(false); (60, 25) with Update(true); controls with the part on row 1, N = 10: Update(true), Update(false).
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, V<n> for its OnValidate. Each test
//   opens the host once and closes it (a warm open), then observes the part's row and the log of the second open
//   ("<part row>|<log>"), the part's row and the log of SetValue on the part's Note (an error is recorded and the test goes on),
//   and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): with the part on its moved Rec (row R), a SetValue on the part's Note reads P<R>,
//   runs the OnValidate (V<R>), then reads the part's window again as the open did (from R on to R + 19 or the last row, then R
//   and back to R - 20 or row 1), for CurrPage.Update(true), CurrPage.Update(false) and CurrPage.Update() alike, at (N, R) =
//   (10, 2), (30, 2) and (60, 25); the part stays on row R and the close reads P<R>. With the part on row 1 the SetValue runs
//   the OnValidate (V1) without reading the row first, then reads the window again; the close reads nothing.
// Not measured by the cells of this file: a CardPart, a part with a link, a sort order other than the primary key ascending,
//   other host types, OpenView, other (N, R) than those above and below, Update called after other statements in OnValidate,
//   the part's moves, a page or table extension, a host with two parts.
// Round 11 (review of runner PR 10543): the same OnValidate with Update(true), Update(false) and Update() with Rec on the last
//   row of 10, 30 and 60 (cells OpenEdit_N<rows>R<rows>_PartValidateUpdate*).
// Result of round 11 (the same on 27.5, 28.5 and 29.0): on the last row R the SetValue reads P<R>, runs the OnValidate (V<R>)
//   and reads P<R> back to P<R - 20> (or row 1); the close reads P<R>. All nine are alike.
// Open log (round 11 cells): the part's OnOpenPage is sometimes logged twice at the second open, so these cells strip one
//   repeated leading O<n>; (OpenLog).
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.) and a Note.
table 57930 "LT PVU Seq Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Seq; Integer) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(BySeq; Seq) { }
    }
}

// The host's rows.
table 57931 "LT PVU Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// The log (Add, Take) and the setup a test sets for its parts: Rows (N), Target (R), the Update mode of OnValidate and whether
// OnOpenPage stays on row 1.
codeunit 57930 "LT PVU Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;
        UpdateMode: Integer;
        StayFirst: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer; NewMode: Integer; NewStay: Boolean)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
        UpdateMode := NewMode;
        StayFirst := NewStay;
    end;

    // Fills rows 1 to Rows and gets row Target (or finds the first row); logs Prefix and the row.
    procedure Fill(var Row: Record "LT PVU Seq Row"; Prefix: Text)
    var
        No: Integer;
    begin
        for No := 1 to RowCount do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
        end;
        if StayFirst then
            Row.FindFirst()
        else
            Row.Get(TargetNo);
        Add(Prefix + Format(Row."No."));
    end;

    procedure Mode(): Integer
    begin
        exit(UpdateMode);
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target; an editable Note whose OnValidate logs V<n> and calls
// CurrPage.Update.
page 57920 "LT PVU Moving Part"
{
    PageType = ListPart;
    SourceTable = "LT PVU Seq Row";
    SourceTableTemporary = true;
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(Note; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Walker.Add('V' + Format(Rec."No."));
                        case Walker.Mode() of
                            0:
                                CurrPage.Update(true);
                            1:
                                CurrPage.Update(false);
                            2:
                                CurrPage.Update();
                        end;
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Fill(Rec, 'O');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PVU Walker";
}

// A ListPlus host of the moving part.
page 57921 "LT PVU Host"
{
    PageType = ListPlus;
    SourceTable = "LT PVU Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PVU Moving Part") { ApplicationArea = All; }
        }
    }
}

codeunit 57931 "LT PVU Part Validate Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PVU Walker";

    // Host rows A, B and C; rows 1 to Rows, the part's OnOpenPage gets row Target (or stays on row 1); an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer; Mode: Integer; Stay: Integer)
    var
        HostRow: Record "LT PVU Host Row";
    begin
        Cleanup();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.Code := 'C';
        HostRow.Insert();
        Walker.Setup(Rows, Target, Mode, Stay = 1);
        Walker.Take();
    end;

    // No host row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PVU Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // Types X into the part's Note; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TrySetValue(var Host: TestPage "LT PVU Host"; var Result: Text)
    begin
        Host.Lines.Note.SetValue('X');
        Result := Host.Lines."No.".Value();
    end;

    local procedure ObserveSetValue(var Host: TestPage "LT PVU Host"; Name: Text)
    var
        Result: Text;
    begin
        if TrySetValue(Host, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell (1): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(true), rows 1 to 10, Rec on row 2; then Close.
    // CLAIM: the part's OnValidate that logs and calls CurrPage.Update(true) on the row its OnOpenPage left Rec on (row 2 of 1 to 10) reads that row, logs, then the window again; the close reads the row.
    [Test]
    procedure Part_ValidateLogsUpdateTrue_MovedRecRow2Of10_ReadsRowThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('call', '2|P2;V2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell (2): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(false), rows 1 to 10, Rec on row 2; then Close.
    // CLAIM: the part's OnValidate that logs and calls CurrPage.Update(false) on the row its OnOpenPage left Rec on (row 2 of 1 to 10) reads that row, logs, then the window again; the close reads the row.
    [Test]
    procedure Part_ValidateLogsUpdateFalse_MovedRecRow2Of10_ReadsRowThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('call', '2|P2;V2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell (3): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(), rows 1 to 10, Rec on row 2; then Close.
    // CLAIM: the part's OnValidate that logs and calls CurrPage.Update() on the row its OnOpenPage left Rec on (row 2 of 1 to 10) reads that row, logs, then the window again; the close reads the row.
    [Test]
    procedure Part_ValidateLogsUpdateDefault_MovedRecRow2Of10_ReadsRowThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 2, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('call', '2|P2;V2;' + Reads('P', 2, 10) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell (4): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(true), rows 1 to 30, Rec on row 2; then Close.
    // CLAIM: the part's OnValidate that logs and calls CurrPage.Update(true) on the row its OnOpenPage left Rec on (row 2 of 1 to 30) reads that row, logs, then the window again; the close reads the row.
    [Test]
    procedure Part_ValidateLogsUpdateTrue_MovedRecRow2Of30_ReadsRowThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(30, 2, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('call', '2|P2;V2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell (5): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(false), rows 1 to 30, Rec on row 2; then Close.
    // CLAIM: the part's OnValidate that logs and calls CurrPage.Update(false) on the row its OnOpenPage left Rec on (row 2 of 1 to 30) reads that row, logs, then the window again; the close reads the row.
    [Test]
    procedure Part_ValidateLogsUpdateFalse_MovedRecRow2Of30_ReadsRowThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(30, 2, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('call', '2|P2;V2;' + Reads('P', 2, 21) + 'P2;P1;');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // Cell (6): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(true), rows 1 to 60, Rec on row 25; then Close.
    // CLAIM: the part's OnValidate that logs and calls CurrPage.Update(true) on the row its OnOpenPage left Rec on (row 25 of 1 to 60) reads that row, logs, then the window again; the close reads the row.
    [Test]
    procedure Part_ValidateLogsUpdateTrue_MovedRecRow25Of60_ReadsRowThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(60, 25, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '25|O25;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('call', '25|P25;V25;' + Reads('P', 25, 44) + Reads('P', 25, 5));
        Observer.Expect('close', 'P25;');
        Observer.Verify();
    end;

    // Cell (7): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(true), rows 1 to 10, FindFirst (Rec on row 1); then Close.
    // CLAIM: the same OnValidate with CurrPage.Update(true) on a part that stays on row 1 of 1 to 10 logs, then reads the window again; the close reads nothing.
    [Test]
    procedure Part_ValidateLogsUpdateTrue_RecOnRow1_LogsThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 0, 0, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('call', '1|V1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell (8): a value typed into the part's Note, whose OnValidate logs V<n> and calls CurrPage.Update(false), rows 1 to 10, FindFirst (Rec on row 1); then Close.
    // CLAIM: the same OnValidate with CurrPage.Update(false) on a part that stays on row 1 of 1 to 10 logs, then reads the window again; the close reads nothing.
    [Test]
    procedure Part_ValidateLogsUpdateFalse_RecOnRow1_LogsThenWindowAgain()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 0, 1, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|O1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('call', '1|V1;' + Reads('P', 1, 10) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (True), rows 1 to 10, Rec on the last row.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- call gives 10 and reads or logs P10;V10;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_PartValidateUpdateTrue()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 10, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('call', '10|P10;V10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (False), rows 1 to 10, Rec on the last row.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- call gives 10 and reads or logs P10;V10;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_PartValidateUpdateFalse()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 10, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('call', '10|P10;V10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (Default), rows 1 to 10, Rec on the last row.
    // CLAIM: BC opens on row 10 with O10;P10;..P1; -- call gives 10 and reads or logs P10;V10;P10;..P1; -- Close reads P10;
    [Test]
    procedure OpenEdit_N10R10_PartValidateUpdateDefault()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(10, 10, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '10|O10;' + Reads('P', 10, 1));
        Observer.Expect('call', '10|P10;V10;' + Reads('P', 10, 1));
        Observer.Expect('close', 'P10;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (True), rows 1 to 30, Rec on the last row.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- call gives 30 and reads or logs P30;V30;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_PartValidateUpdateTrue()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(30, 30, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('call', '30|P30;V30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (False), rows 1 to 30, Rec on the last row.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- call gives 30 and reads or logs P30;V30;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_PartValidateUpdateFalse()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(30, 30, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('call', '30|P30;V30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (Default), rows 1 to 30, Rec on the last row.
    // CLAIM: BC opens on row 30 with O30;P30;..P10; -- call gives 30 and reads or logs P30;V30;P30;..P10; -- Close reads P30;
    [Test]
    procedure OpenEdit_N30R30_PartValidateUpdateDefault()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(30, 30, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O30;' + Reads('P', 30, 10));
        Observer.Expect('call', '30|P30;V30;' + Reads('P', 30, 10));
        Observer.Expect('close', 'P30;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (True), rows 1 to 60, Rec on the last row.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- call gives 60 and reads or logs P60;V60;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_PartValidateUpdateTrue()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(60, 60, 0, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('call', '60|P60;V60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (False), rows 1 to 60, Rec on the last row.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- call gives 60 and reads or logs P60;V60;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_PartValidateUpdateFalse()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(60, 60, 1, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('call', '60|P60;V60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // Cell: the part's OnValidate that logs and calls CurrPage.Update (Default), rows 1 to 60, Rec on the last row.
    // CLAIM: BC opens on row 60 with O60;P60;..P40; -- call gives 60 and reads or logs P60;V60;P60;..P40; -- Close reads P60;
    [Test]
    procedure OpenEdit_N60R60_PartValidateUpdateDefault()
    var
        Host: TestPage "LT PVU Host";
    begin
        Initialize(60, 60, 2, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveSetValue(Host, 'call');
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '60|O60;' + Reads('P', 60, 40));
        Observer.Expect('call', '60|P60;V60;' + Reads('P', 60, 40));
        Observer.Expect('close', 'P60;');
        Observer.Verify();
    end;

    // The log of the second open without a repeated leading O<n>;. BC 29.0.54011.55816 sometimes logs the part's OnOpenPage
    // twice at the second open of a warm open, so the count of O<n>; there is not measured.
    local procedure OpenLog(Log: Text): Text
    var
        Pos: Integer;
    begin
        if not Log.StartsWith('O') then
            exit(Log);
        Pos := Log.IndexOf(';');
        if (Pos = 0) or (Pos >= StrLen(Log)) then
            exit(Log);
        if Log.Substring(Pos + 1).StartsWith(Log.Substring(1, Pos)) then
            exit(Log.Substring(Pos + 1));
        exit(Log);
    end;

    // The log of reads of the rows FromNo to ToNo, in that order (P<n>; for each).
    local procedure Reads(Prefix: Text; FromNo: Integer; ToNo: Integer) Log: Text
    var
        No: Integer;
    begin
        if FromNo <= ToNo then
            for No := FromNo to ToNo do
                Log += Prefix + Format(No) + ';'
        else
            for No := FromNo downto ToNo do
                Log += Prefix + Format(No) + ';';
    end;
}
