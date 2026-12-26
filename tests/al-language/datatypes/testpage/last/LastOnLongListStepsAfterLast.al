// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
// Scope: in-scope (Cloud). TestPage.
// local object: a repeater column whose source is a function and the row count of the view (21, 30, 39, 40, 41) decide the read log, the current row
//   and the column value of a second Last(), GoToKey(...) and GoToRecord(...) after Last(), and of one Previous() after each of them
// Fixtures used: Probe Observer (codeunit 69160); own objects 95232 to 95238
// Probe (al-runtime-rs issue 6924, runner PR 10951): list page opened with OpenView, then Last(), then one step, then Previous().
//   Steps: none, a second Last(), GoToKey and GoToRecord to the last row, row N div 2, row 21, row 1 and a missing row. Pages: a column whose source is a
//   function of the page (F<id> = the function call, R<id> = OnAfterGetRecord, C<id> = OnAfterGetCurrRecord) and a control page with row triggers only.
//   Per step: the result, the id and the column value the TestPage shows, and the log of the calls the step made.
// Result (measured, identical on 27.5, 28.5 and 29.0, and identical for 21, 30, 39, 40 and 41 rows): a second Last() answers Yes, stays on the last row,
//   shows the same column value and runs nothing (no log entry). GoToKey(k) and GoToRecord(row) after Last() walk from the first row: every row 1 to k
//   is read as R<j>;R<j>;C<j>, and with the function column as R<j>;R<j>;F<j>;C<j>;F<j>, so the column function runs for every row of the walk, also
//   for 21 to 39 rows; the TestPage then shows row k and the column value of row k. A missing key walks all rows and ends on the last row: GoToKey
//   answers No, GoToRecord raises "The row does not exist on the TestPage." (TestRowNotFound). Previous() after any of these steps logs only its
//   destination row (R<j>;R<j>;F<j>;C<j>;F<j>) and shows that row; Previous() onto row 0 answers No, stays on row 1 and logs nothing. The control page
//   without a function column logs the same with no F entries. Previous() after the GoToRecord of a missing row is not asserted (see the neighbor
//   file LastOnLongListGoToAfterLast.al of corpus pull request 2357: that state is not stable across runs).
// Route: these cells open a list page with OpenView or OpenEdit, and the open reads rows 1 to 20. GoToKeyReadUpMatrix.al (RunModal with a handler on a descending view) reads 21 rows; the routes differ and no cell compares them.
// BC versions: 27, 28, 29

table 95232 "LLS Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 95234 "LLS Plain"
{
    PageType = List;
    SourceTable = "LLS Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLS Plain Log";
}

page 95235 "LLS Fn"
{
    PageType = List;
    SourceTable = "LLS Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LLS Fn Log";
}

codeunit 95233 "LLS Fn Log"
{
    SingleInstance = true;
    var
        Text: Text;
        Entries: Integer;

    procedure Add(Entry: Text)
    begin
        if Text <> '' then
            Text += ';';
        Text += Entry;
        Entries += 1;
    end;

    procedure Take() Result: Text
    begin
        Result := Format(Entries) + ':' + Text;
        Text := '';
        Entries := 0;
    end;
}

codeunit 95238 "LLS Plain Log"
{
    SingleInstance = true;
    var
        Text: Text;
        Entries: Integer;

    procedure Add(Entry: Text)
    begin
        if Text <> '' then
            Text += ';';
        Text += Entry;
        Entries += 1;
    end;

    procedure Take() Result: Text
    begin
        Result := Format(Entries) + ':' + Text;
        Text := '';
        Entries := 0;
    end;
}

codeunit 95236 "LLS Fn Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LLS Fn Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LLS Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure Snap(var P: TestPage "LLS Fn"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_NoStep()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_Last_Again()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; Last Again: Yes, row 21 column v21, no log entry; Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToKey_Last()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToKey Last: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToKey Mid: Yes, row 10 column v10, 50 log entries (every row 1 to 10 read with its row triggers and the function); Previous() Yes, row 9 column v9, 5 log entries (row 9 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(10)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '10');
        Observer.Expect('stepCol', 'v10');
        Observer.Expect('stepLog', '50:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '9');
        Observer.Expect('prevCol', 'v9');
        Observer.Expect('prevLog', '5:R9;R9;F9;C9;F9');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToKey Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToKey_First()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToKey First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToKey Missing: No, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(121)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToRecord Last: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToRecord Mid: Yes, row 10 column v10, 50 log entries (every row 1 to 10 read with its row triggers and the function); Previous() Yes, row 9 column v9, 5 log entries (row 9 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(10);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '10');
        Observer.Expect('stepCol', 'v10');
        Observer.Expect('stepLog', '50:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '9');
        Observer.Expect('prevCol', 'v9');
        Observer.Expect('prevLog', '5:R9;R9;F9;C9;F9');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToRecord Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToRecord_First()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToRecord First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_21Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Fn page, 21 rows: Last() Yes, row 21; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 121;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'v21');
        Observer.Expect('lastLog', '7:R20;R21;F21;R21;F21;C21;F21');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_NoStep()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; Previous() Yes, row 29 column v29, 5 log entries (row 29 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'v29');
        Observer.Expect('prevLog', '5:R29;R29;F29;C29;F29');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_Last_Again()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; Last Again: Yes, row 30 column v30, no log entry; Previous() Yes, row 29 column v29, 5 log entries (row 29 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'v30');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'v29');
        Observer.Expect('prevLog', '5:R29;R29;F29;C29;F29');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToKey_Last()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToKey Last: Yes, row 30 column v30, 150 log entries (every row 1 to 30 read with its row triggers and the function); Previous() Yes, row 29 column v29, 5 log entries (row 29 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(30)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'v30');
        Observer.Expect('stepLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'v29');
        Observer.Expect('prevLog', '5:R29;R29;F29;C29;F29');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToKey Mid: Yes, row 15 column v15, 75 log entries (every row 1 to 15 read with its row triggers and the function); Previous() Yes, row 14 column v14, 5 log entries (row 14 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(15)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '15');
        Observer.Expect('stepCol', 'v15');
        Observer.Expect('stepLog', '75:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '14');
        Observer.Expect('prevCol', 'v14');
        Observer.Expect('prevLog', '5:R14;R14;F14;C14;F14');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToKey Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToKey_First()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToKey First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToKey Missing: No, row 30 column v30, 150 log entries (every row 1 to 30 read with its row triggers and the function); Previous() Yes, row 29 column v29, 5 log entries (row 29 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(130)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'v30');
        Observer.Expect('stepLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'v29');
        Observer.Expect('prevLog', '5:R29;R29;F29;C29;F29');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToRecord Last: Yes, row 30 column v30, 150 log entries (every row 1 to 30 read with its row triggers and the function); Previous() Yes, row 29 column v29, 5 log entries (row 29 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(30);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'v30');
        Observer.Expect('stepLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'v29');
        Observer.Expect('prevLog', '5:R29;R29;F29;C29;F29');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToRecord Mid: Yes, row 15 column v15, 75 log entries (every row 1 to 15 read with its row triggers and the function); Previous() Yes, row 14 column v14, 5 log entries (row 14 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(15);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '15');
        Observer.Expect('stepCol', 'v15');
        Observer.Expect('stepLog', '75:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '14');
        Observer.Expect('prevCol', 'v14');
        Observer.Expect('prevLog', '5:R14;R14;F14;C14;F14');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToRecord Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToRecord_First()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToRecord First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_30Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Fn page, 30 rows: Last() Yes, row 30; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 30 column v30, 150 log entries (every row 1 to 30 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 130;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'v30');
        Observer.Expect('lastLog', '25:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R30;F30;C30;F30');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'v30');
        Observer.Expect('stepLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_NoStep()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; Previous() Yes, row 38 column v38, 5 log entries (row 38 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'v38');
        Observer.Expect('prevLog', '5:R38;R38;F38;C38;F38');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_Last_Again()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; Last Again: Yes, row 39 column v39, no log entry; Previous() Yes, row 38 column v38, 5 log entries (row 38 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'v39');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'v38');
        Observer.Expect('prevLog', '5:R38;R38;F38;C38;F38');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToKey_Last()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToKey Last: Yes, row 39 column v39, 195 log entries (every row 1 to 39 read with its row triggers and the function); Previous() Yes, row 38 column v38, 5 log entries (row 38 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(39)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'v39');
        Observer.Expect('stepLog', '195:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'v38');
        Observer.Expect('prevLog', '5:R38;R38;F38;C38;F38');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToKey Mid: Yes, row 19 column v19, 95 log entries (every row 1 to 19 read with its row triggers and the function); Previous() Yes, row 18 column v18, 5 log entries (row 18 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(19)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '19');
        Observer.Expect('stepCol', 'v19');
        Observer.Expect('stepLog', '95:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '18');
        Observer.Expect('prevCol', 'v18');
        Observer.Expect('prevLog', '5:R18;R18;F18;C18;F18');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToKey Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToKey_First()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToKey First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToKey Missing: No, row 39 column v39, 195 log entries (every row 1 to 39 read with its row triggers and the function); Previous() Yes, row 38 column v38, 5 log entries (row 38 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(139)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'v39');
        Observer.Expect('stepLog', '195:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'v38');
        Observer.Expect('prevLog', '5:R38;R38;F38;C38;F38');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToRecord Last: Yes, row 39 column v39, 195 log entries (every row 1 to 39 read with its row triggers and the function); Previous() Yes, row 38 column v38, 5 log entries (row 38 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(39);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'v39');
        Observer.Expect('stepLog', '195:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'v38');
        Observer.Expect('prevLog', '5:R38;R38;F38;C38;F38');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToRecord Mid: Yes, row 19 column v19, 95 log entries (every row 1 to 19 read with its row triggers and the function); Previous() Yes, row 18 column v18, 5 log entries (row 18 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(19);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '19');
        Observer.Expect('stepCol', 'v19');
        Observer.Expect('stepLog', '95:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '18');
        Observer.Expect('prevCol', 'v18');
        Observer.Expect('prevLog', '5:R18;R18;F18;C18;F18');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToRecord Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToRecord_First()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToRecord First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_39Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Fn page, 39 rows: Last() Yes, row 39; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 39 column v39, 195 log entries (every row 1 to 39 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 139;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'v39');
        Observer.Expect('lastLog', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R39;F39;C39;F39');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'v39');
        Observer.Expect('stepLog', '195:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_NoStep()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; Previous() Yes, row 39 column v39, 5 log entries (row 39 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'v39');
        Observer.Expect('prevLog', '5:R39;R39;F39;C39;F39');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_Last_Again()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; Last Again: Yes, row 40 column v40, no log entry; Previous() Yes, row 39 column v39, 5 log entries (row 39 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'v40');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'v39');
        Observer.Expect('prevLog', '5:R39;R39;F39;C39;F39');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToKey_Last()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToKey Last: Yes, row 40 column v40, 200 log entries (every row 1 to 40 read with its row triggers and the function); Previous() Yes, row 39 column v39, 5 log entries (row 39 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(40)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'v40');
        Observer.Expect('stepLog', '200:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'v39');
        Observer.Expect('prevLog', '5:R39;R39;F39;C39;F39');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToKey Mid: Yes, row 20 column v20, 100 log entries (every row 1 to 20 read with its row triggers and the function); Previous() Yes, row 19 column v19, 5 log entries (row 19 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(20)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'v20');
        Observer.Expect('stepLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'v19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToKey Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToKey_First()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToKey First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToKey Missing: No, row 40 column v40, 200 log entries (every row 1 to 40 read with its row triggers and the function); Previous() Yes, row 39 column v39, 5 log entries (row 39 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(140)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'v40');
        Observer.Expect('stepLog', '200:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'v39');
        Observer.Expect('prevLog', '5:R39;R39;F39;C39;F39');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToRecord Last: Yes, row 40 column v40, 200 log entries (every row 1 to 40 read with its row triggers and the function); Previous() Yes, row 39 column v39, 5 log entries (row 39 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(40);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'v40');
        Observer.Expect('stepLog', '200:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'v39');
        Observer.Expect('prevLog', '5:R39;R39;F39;C39;F39');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToRecord Mid: Yes, row 20 column v20, 100 log entries (every row 1 to 20 read with its row triggers and the function); Previous() Yes, row 19 column v19, 5 log entries (row 19 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(20);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'v20');
        Observer.Expect('stepLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'v19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToRecord Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToRecord_First()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToRecord First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_40Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Fn page, 40 rows: Last() Yes, row 40; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 40 column v40, 200 log entries (every row 1 to 40 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 140;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'v40');
        Observer.Expect('lastLog', '45:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R40;F40;C40;F40');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'v40');
        Observer.Expect('stepLog', '200:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_NoStep()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; Previous() Yes, row 40 column v40, 5 log entries (row 40 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'v40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_Last_Again()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; Last Again: Yes, row 41 column v41, no log entry; Previous() Yes, row 40 column v40, 5 log entries (row 40 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'v41');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'v40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToKey_Last()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToKey Last: Yes, row 41 column v41, 205 log entries (every row 1 to 41 read with its row triggers and the function); Previous() Yes, row 40 column v40, 5 log entries (row 40 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(41)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'v41');
        Observer.Expect('stepLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'v40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToKey Mid: Yes, row 20 column v20, 100 log entries (every row 1 to 20 read with its row triggers and the function); Previous() Yes, row 19 column v19, 5 log entries (row 19 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(20)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'v20');
        Observer.Expect('stepLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'v19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToKey Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToKey_First()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToKey First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToKey Missing: No, row 41 column v41, 205 log entries (every row 1 to 41 read with its row triggers and the function); Previous() Yes, row 40 column v40, 5 log entries (row 40 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(141)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'v41');
        Observer.Expect('stepLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'v40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToRecord Last: Yes, row 41 column v41, 205 log entries (every row 1 to 41 read with its row triggers and the function); Previous() Yes, row 40 column v40, 5 log entries (row 40 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(41);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'v41');
        Observer.Expect('stepLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'v40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToRecord Mid: Yes, row 20 column v20, 100 log entries (every row 1 to 20 read with its row triggers and the function); Previous() Yes, row 19 column v19, 5 log entries (row 19 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(20);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'v20');
        Observer.Expect('stepLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'v19');
        Observer.Expect('prevLog', '5:R19;R19;F19;C19;F19');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToRecord Row21: Yes, row 21 column v21, 105 log entries (every row 1 to 21 read with its row triggers and the function); Previous() Yes, row 20 column v20, 5 log entries (row 20 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'v21');
        Observer.Expect('stepLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'v20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToRecord_First()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToRecord First: Yes, row 1 column v1, 5 log entries (row 1 read with its row triggers and the function); Previous() No, row 1 column v1, no log entry
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'v1');
        Observer.Expect('stepLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'v1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Fn_41Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Fn page, 41 rows: Last() Yes, row 41; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 41 column v41, 205 log entries (every row 1 to 41 read with its row triggers and the function)
    var
        P: TestPage "LLS Fn";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 141;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'v41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'v41');
        Observer.Expect('stepLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Verify();
    end;
}

codeunit 95237 "LLS Plain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LLS Plain Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LLS Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure Snap(var P: TestPage "LLS Plain"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Col', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_NoStep()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_Last_Again()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; Last Again: Yes, row 21, no log entry; Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToKey_Last()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToKey Last: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToKey Mid: Yes, row 10, 30 log entries (every row 1 to 10 read with its row triggers); Previous() Yes, row 9, 3 log entries (row 9 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(10)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '10');
        Observer.Expect('stepCol', 'N10');
        Observer.Expect('stepLog', '30:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '9');
        Observer.Expect('prevCol', 'N9');
        Observer.Expect('prevLog', '3:R9;R9;C9');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToKey Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToKey_First()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToKey First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToKey Missing: No, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(121)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToRecord Last: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToRecord Mid: Yes, row 10, 30 log entries (every row 1 to 10 read with its row triggers); Previous() Yes, row 9, 3 log entries (row 9 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(10);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '10');
        Observer.Expect('stepCol', 'N10');
        Observer.Expect('stepLog', '30:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '9');
        Observer.Expect('prevCol', 'N9');
        Observer.Expect('prevLog', '3:R9;R9;C9');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToRecord Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToRecord_First()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToRecord First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_21Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Plain page, 21 rows: Last() Yes, row 21; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 21, 63 log entries (every row 1 to 21 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(21);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 121;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '21');
        Observer.Expect('lastCol', 'N21');
        Observer.Expect('lastLog', '4:R20;R21;R21;C21');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_NoStep()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; Previous() Yes, row 29, 3 log entries (row 29 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'N29');
        Observer.Expect('prevLog', '3:R29;R29;C29');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_Last_Again()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; Last Again: Yes, row 30, no log entry; Previous() Yes, row 29, 3 log entries (row 29 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'N30');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'N29');
        Observer.Expect('prevLog', '3:R29;R29;C29');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToKey_Last()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToKey Last: Yes, row 30, 90 log entries (every row 1 to 30 read with its row triggers); Previous() Yes, row 29, 3 log entries (row 29 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(30)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'N30');
        Observer.Expect('stepLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'N29');
        Observer.Expect('prevLog', '3:R29;R29;C29');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToKey Mid: Yes, row 15, 45 log entries (every row 1 to 15 read with its row triggers); Previous() Yes, row 14, 3 log entries (row 14 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(15)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '15');
        Observer.Expect('stepCol', 'N15');
        Observer.Expect('stepLog', '45:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '14');
        Observer.Expect('prevCol', 'N14');
        Observer.Expect('prevLog', '3:R14;R14;C14');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToKey Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToKey_First()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToKey First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToKey Missing: No, row 30, 90 log entries (every row 1 to 30 read with its row triggers); Previous() Yes, row 29, 3 log entries (row 29 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(130)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'N30');
        Observer.Expect('stepLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'N29');
        Observer.Expect('prevLog', '3:R29;R29;C29');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToRecord Last: Yes, row 30, 90 log entries (every row 1 to 30 read with its row triggers); Previous() Yes, row 29, 3 log entries (row 29 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(30);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'N30');
        Observer.Expect('stepLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '29');
        Observer.Expect('prevCol', 'N29');
        Observer.Expect('prevLog', '3:R29;R29;C29');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToRecord Mid: Yes, row 15, 45 log entries (every row 1 to 15 read with its row triggers); Previous() Yes, row 14, 3 log entries (row 14 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(15);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '15');
        Observer.Expect('stepCol', 'N15');
        Observer.Expect('stepLog', '45:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '14');
        Observer.Expect('prevCol', 'N14');
        Observer.Expect('prevLog', '3:R14;R14;C14');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToRecord Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToRecord_First()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToRecord First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_30Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Plain page, 30 rows: Last() Yes, row 30; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 30, 90 log entries (every row 1 to 30 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(30);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 130;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '30');
        Observer.Expect('lastCol', 'N30');
        Observer.Expect('lastLog', '13:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R30;C30');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '30');
        Observer.Expect('stepCol', 'N30');
        Observer.Expect('stepLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_NoStep()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; Previous() Yes, row 38, 3 log entries (row 38 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'N38');
        Observer.Expect('prevLog', '3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_Last_Again()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; Last Again: Yes, row 39, no log entry; Previous() Yes, row 38, 3 log entries (row 38 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'N39');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'N38');
        Observer.Expect('prevLog', '3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToKey_Last()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToKey Last: Yes, row 39, 117 log entries (every row 1 to 39 read with its row triggers); Previous() Yes, row 38, 3 log entries (row 38 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(39)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'N39');
        Observer.Expect('stepLog', '117:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'N38');
        Observer.Expect('prevLog', '3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToKey Mid: Yes, row 19, 57 log entries (every row 1 to 19 read with its row triggers); Previous() Yes, row 18, 3 log entries (row 18 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(19)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '19');
        Observer.Expect('stepCol', 'N19');
        Observer.Expect('stepLog', '57:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '18');
        Observer.Expect('prevCol', 'N18');
        Observer.Expect('prevLog', '3:R18;R18;C18');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToKey Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToKey_First()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToKey First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToKey Missing: No, row 39, 117 log entries (every row 1 to 39 read with its row triggers); Previous() Yes, row 38, 3 log entries (row 38 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(139)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'N39');
        Observer.Expect('stepLog', '117:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'N38');
        Observer.Expect('prevLog', '3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToRecord Last: Yes, row 39, 117 log entries (every row 1 to 39 read with its row triggers); Previous() Yes, row 38, 3 log entries (row 38 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(39);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'N39');
        Observer.Expect('stepLog', '117:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '38');
        Observer.Expect('prevCol', 'N38');
        Observer.Expect('prevLog', '3:R38;R38;C38');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToRecord Mid: Yes, row 19, 57 log entries (every row 1 to 19 read with its row triggers); Previous() Yes, row 18, 3 log entries (row 18 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(19);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '19');
        Observer.Expect('stepCol', 'N19');
        Observer.Expect('stepLog', '57:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '18');
        Observer.Expect('prevCol', 'N18');
        Observer.Expect('prevLog', '3:R18;R18;C18');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToRecord Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToRecord_First()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToRecord First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_39Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Plain page, 39 rows: Last() Yes, row 39; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 39, 117 log entries (every row 1 to 39 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(39);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 139;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '39');
        Observer.Expect('lastCol', 'N39');
        Observer.Expect('lastLog', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R39;C39');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '39');
        Observer.Expect('stepCol', 'N39');
        Observer.Expect('stepLog', '117:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_NoStep()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; Previous() Yes, row 39, 3 log entries (row 39 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'N39');
        Observer.Expect('prevLog', '3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_Last_Again()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; Last Again: Yes, row 40, no log entry; Previous() Yes, row 39, 3 log entries (row 39 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'N40');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'N39');
        Observer.Expect('prevLog', '3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToKey_Last()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToKey Last: Yes, row 40, 120 log entries (every row 1 to 40 read with its row triggers); Previous() Yes, row 39, 3 log entries (row 39 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(40)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'N40');
        Observer.Expect('stepLog', '120:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'N39');
        Observer.Expect('prevLog', '3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToKey Mid: Yes, row 20, 60 log entries (every row 1 to 20 read with its row triggers); Previous() Yes, row 19, 3 log entries (row 19 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(20)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'N20');
        Observer.Expect('stepLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'N19');
        Observer.Expect('prevLog', '3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToKey Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToKey_First()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToKey First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToKey Missing: No, row 40, 120 log entries (every row 1 to 40 read with its row triggers); Previous() Yes, row 39, 3 log entries (row 39 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(140)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'N40');
        Observer.Expect('stepLog', '120:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'N39');
        Observer.Expect('prevLog', '3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToRecord Last: Yes, row 40, 120 log entries (every row 1 to 40 read with its row triggers); Previous() Yes, row 39, 3 log entries (row 39 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(40);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'N40');
        Observer.Expect('stepLog', '120:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '39');
        Observer.Expect('prevCol', 'N39');
        Observer.Expect('prevLog', '3:R39;R39;C39');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToRecord Mid: Yes, row 20, 60 log entries (every row 1 to 20 read with its row triggers); Previous() Yes, row 19, 3 log entries (row 19 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(20);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'N20');
        Observer.Expect('stepLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'N19');
        Observer.Expect('prevLog', '3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToRecord Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToRecord_First()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToRecord First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_40Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Plain page, 40 rows: Last() Yes, row 40; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 40, 120 log entries (every row 1 to 40 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(40);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 140;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '40');
        Observer.Expect('lastCol', 'N40');
        Observer.Expect('lastLog', '23:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R40;C40');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '40');
        Observer.Expect('stepCol', 'N40');
        Observer.Expect('stepLog', '120:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_NoStep()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; Previous() Yes, row 40, 3 log entries (row 40 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'N40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_Last_Again()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; Last Again: Yes, row 41, no log entry; Previous() Yes, row 40, 3 log entries (row 40 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.Last()));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'N41');
        Observer.Expect('stepLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'N40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToKey_Last()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToKey Last: Yes, row 41, 123 log entries (every row 1 to 41 read with its row triggers); Previous() Yes, row 40, 3 log entries (row 40 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(41)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'N41');
        Observer.Expect('stepLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'N40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToKey_Mid()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToKey Mid: Yes, row 20, 60 log entries (every row 1 to 20 read with its row triggers); Previous() Yes, row 19, 3 log entries (row 19 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(20)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'N20');
        Observer.Expect('stepLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'N19');
        Observer.Expect('prevLog', '3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToKey_Row21()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToKey Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(21)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToKey_First()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToKey First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(1)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToKey_Missing()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToKey Missing: No, row 41, 123 log entries (every row 1 to 41 read with its row triggers); Previous() Yes, row 40, 3 log entries (row 40 read with its row triggers)
    var
        P: TestPage "LLS Plain";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Snap(P, 'step', Format(P.GoToKey(141)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'No');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'N41');
        Observer.Expect('stepLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'N40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToRecord_Last()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToRecord Last: Yes, row 41, 123 log entries (every row 1 to 41 read with its row triggers); Previous() Yes, row 40, 3 log entries (row 40 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(41);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'N41');
        Observer.Expect('stepLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '40');
        Observer.Expect('prevCol', 'N40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToRecord_Mid()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToRecord Mid: Yes, row 20, 60 log entries (every row 1 to 20 read with its row triggers); Previous() Yes, row 19, 3 log entries (row 19 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(20);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '20');
        Observer.Expect('stepCol', 'N20');
        Observer.Expect('stepLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '19');
        Observer.Expect('prevCol', 'N19');
        Observer.Expect('prevLog', '3:R19;R19;C19');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToRecord_Row21()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToRecord Row21: Yes, row 21, 63 log entries (every row 1 to 21 read with its row triggers); Previous() Yes, row 20, 3 log entries (row 20 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(21);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '21');
        Observer.Expect('stepCol', 'N21');
        Observer.Expect('stepLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevRow', '20');
        Observer.Expect('prevCol', 'N20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToRecord_First()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToRecord First: Yes, row 1, 3 log entries (row 1 read with its row triggers); Previous() No, row 1, no log entry
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Get(1);
        Snap(P, 'step', Format(P.GoToRecord(Row)));
        Snap(P, 'prev', Format(P.Previous()));
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('step', 'Yes');
        Observer.Expect('stepRow', '1');
        Observer.Expect('stepCol', 'N1');
        Observer.Expect('stepLog', '3:R1;R1;C1');
        Observer.Expect('prev', 'No');
        Observer.Expect('prevRow', '1');
        Observer.Expect('prevCol', 'N1');
        Observer.Expect('prevLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_41Rows_AfterLast_GoToRecord_Missing()
    // CLAIM: Plain page, 41 rows: Last() Yes, row 41; GoToRecord(missing row) raises 'The row does not exist on the TestPage.', row 41, 123 log entries (every row 1 to 41 read with its row triggers)
    var
        P: TestPage "LLS Plain";
        Row: Record "LLS Row";
    begin
        Initialize(41);
        P.OpenView();
        Snap(P, 'open', '');
        Snap(P, 'last', Format(P.Last()));
        Row.Init();
        Row.Id := 141;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('err');
        Snap(P, 'step', '');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openCol', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastRow', '41');
        Observer.Expect('lastCol', 'N41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('err|text', 'The row does not exist on the TestPage.');
        Observer.Expect('err|code', 'TestRowNotFound');
        Observer.Expect('step', '');
        Observer.Expect('stepRow', '41');
        Observer.Expect('stepCol', 'N41');
        Observer.Expect('stepLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Verify();
    end;
}
