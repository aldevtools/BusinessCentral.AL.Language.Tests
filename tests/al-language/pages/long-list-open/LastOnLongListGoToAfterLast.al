// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
// Scope: in-scope (Cloud). TestPage.
// local object: a repeater column whose source is a function (declared by the page or by a page extension) and the long list view (41 and 60 rows)
//   decide the read log of GoToKey and GoToRecord after Last()
// Fixtures used: Probe Observer (codeunit 69160); own objects 95225 to 95231
// Probe (al-runtime-rs issue 6924, runner PR 10951, review round 3): on a list page opened with OpenView, Last() and then GoToKey(k) or GoToRecord(Row)
//   for the first row, the second row, row 20, row 21, row 30, the last row and a missing key; then Next, Previous and Previous. Pages: without a column
//   function, with Calc() (F<id>) and with ExtFn() added by a page extension (X<id>). R<id> = OnAfterGetRecord, C<id> = OnAfterGetCurrRecord.
// Result (measured, identical on 27.5, 28.5 and 29.0): after Last() every row has been read, so GoToKey(k) and GoToRecord(Row) run First and then Next up to
//   the key and read every row on the way as R<j>;R<j>;C<j> (with a column function R<j>;R<j>;F<j>;C<j>;F<j>, F of the page, X of a page extension), with no read
//   of rows above the first window. A missing key walks all rows and ends on the row the call started on (one more read of that row unless it is the last
//   row), result No; GoToRecord of a missing record raises "The row does not exist on the TestPage." Next, Previous and First after the move read only
//   their destination. Without Last() the rows not held yet (21 to 40) are read once before the walk.
// The six GoToRecord(missing record) cells at 41 and 60 rows end at the error and its walk log: the moves after the failed call are not asserted. Measured
//   alone on BC 29.0 (with and without the observation helper between the steps) Previous after the error returned Yes and showed an empty row, but the same
//   test inside the full codeunit showed row 40 (59). That state is not stable across runs, so it is not pinned.
// BC versions: 27, 28, 29

table 95225 "LLG Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 95226 "LLG Log"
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

page 95227 "LLG Plain"
{
    PageType = List;
    SourceTable = "LLG Row";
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
        Log: Codeunit "LLG Log";
}

page 95228 "LLG Fn"
{
    PageType = List;
    SourceTable = "LLG Row";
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
        Log: Codeunit "LLG Log";
}

page 95229 "LLG Ext Base"
{
    PageType = List;
    SourceTable = "LLG Row";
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
        Log: Codeunit "LLG Log";
}

pageextension 95230 "LLG Ext Base Ext" extends "LLG Ext Base"
{
    layout
    {
        addlast(Rows)
        {
            field(ExtCalc; ExtFn()) { ApplicationArea = All; }
        }
    }

    local procedure ExtFn(): Text
    begin
        ExtLog.Add('X' + Format(Rec.Id));
        exit('x' + Format(Rec.Id));
    end;

    var
        ExtLog: Codeunit "LLG Log";
}

codeunit 95231 "LLG GoTo Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LLG Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LLG Row";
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

    [Test]
    procedure GoToKey_Plain_41Rows_First()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(1) Yes, row 1, 3 row trigger entries; Next() Yes, row 2, 3 row trigger entries; Previous() Yes, row 1, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(1)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '3:R1;R1;C1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '3:R2;R2;C2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '3:R1;R1;C1');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_41Rows_Second()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(2) Yes, row 2, 6 row trigger entries; Next() Yes, row 3, 3 row trigger entries; Previous() Yes, row 2, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(2)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '6:R1;R1;C1;R2;R2;C2');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '3:R3;R3;C3');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '3:R2;R2;C2');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_41Rows_Row20()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(20) Yes, row 20, 60 row trigger entries; Next() Yes, row 21, 3 row trigger entries; Previous() Yes, row 20, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(20)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '3:R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '3:R19;R19;C19');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_41Rows_Row21()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(21) Yes, row 21, 63 row trigger entries; Next() Yes, row 22, 3 row trigger entries; Previous() Yes, row 21, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(21)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '3:R22;R22;C22');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '3:R21;R21;C21');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '3:R20;R20;C20');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_41Rows_Row30()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(30) Yes, row 30, 90 row trigger entries; Next() Yes, row 31, 3 row trigger entries; Previous() Yes, row 30, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(30)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '3:R31;R31;C31');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '3:R30;R30;C30');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '3:R29;R29;C29');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_41Rows_Last()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(41) Yes, row 41, 123 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(41)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '3:R39;R39;C39');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_41Rows_Missing()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(999) No, row 41, 123 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(999)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto', 'No');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '3:R39;R39;C39');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_41Rows_First()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToRecord(row 1), row 1, 3 row trigger entries; Next() Yes, row 2, 3 row trigger entries; Previous() Yes, row 1, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(1);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '3:R1;R1;C1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '3:R2;R2;C2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '3:R1;R1;C1');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_41Rows_Second()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToRecord(row 2), row 2, 6 row trigger entries; Next() Yes, row 3, 3 row trigger entries; Previous() Yes, row 2, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(2);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '6:R1;R1;C1;R2;R2;C2');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '3:R3;R3;C3');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '3:R2;R2;C2');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_41Rows_Row20()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToRecord(row 20), row 20, 60 row trigger entries; Next() Yes, row 21, 3 row trigger entries; Previous() Yes, row 20, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(20);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '3:R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '3:R19;R19;C19');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_41Rows_Row21()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToRecord(row 21), row 21, 63 row trigger entries; Next() Yes, row 22, 3 row trigger entries; Previous() Yes, row 21, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(21);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '3:R22;R22;C22');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '3:R21;R21;C21');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '3:R20;R20;C20');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_41Rows_Row30()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToRecord(row 30), row 30, 90 row trigger entries; Next() Yes, row 31, 3 row trigger entries; Previous() Yes, row 30, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(30);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '3:R31;R31;C31');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '3:R30;R30;C30');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '3:R29;R29;C29');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_41Rows_Last()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToRecord(row 41), row 41, 123 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(41);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '3:R40;R40;C40');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '3:R39;R39;C39');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_41Rows_Missing()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToRecord(row 999), error TestRowNotFound, row 41, 123 row trigger entries
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Init();
        Row.Id := 999;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('goto');
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('goto|text', 'The row does not exist on the TestPage.');
        Observer.Expect('goto|code', 'TestRowNotFound');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_60Rows_First()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToKey(1) Yes, row 1, 3 row trigger entries; Next() Yes, row 2, 3 row trigger entries; Previous() Yes, row 1, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(1)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '3:R1;R1;C1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '3:R2;R2;C2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '3:R1;R1;C1');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_60Rows_Second()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToKey(2) Yes, row 2, 6 row trigger entries; Next() Yes, row 3, 3 row trigger entries; Previous() Yes, row 2, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(2)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '6:R1;R1;C1;R2;R2;C2');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '3:R3;R3;C3');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '3:R2;R2;C2');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_60Rows_Row20()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToKey(20) Yes, row 20, 60 row trigger entries; Next() Yes, row 21, 3 row trigger entries; Previous() Yes, row 20, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(20)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '3:R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '3:R19;R19;C19');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_60Rows_Row21()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToKey(21) Yes, row 21, 63 row trigger entries; Next() Yes, row 22, 3 row trigger entries; Previous() Yes, row 21, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(21)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '3:R22;R22;C22');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '3:R21;R21;C21');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '3:R20;R20;C20');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_60Rows_Row30()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToKey(30) Yes, row 30, 90 row trigger entries; Next() Yes, row 31, 3 row trigger entries; Previous() Yes, row 30, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(30)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '3:R31;R31;C31');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '3:R30;R30;C30');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '3:R29;R29;C29');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_60Rows_Last()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToKey(60) Yes, row 60, 180 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(60)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '180:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R60;C60');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '3:R59;R59;C59');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '3:R58;R58;C58');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Plain_60Rows_Missing()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToKey(999) No, row 60, 180 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(999)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto', 'No');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '180:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R60;C60');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '3:R59;R59;C59');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '3:R58;R58;C58');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_60Rows_First()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToRecord(row 1), row 1, 3 row trigger entries; Next() Yes, row 2, 3 row trigger entries; Previous() Yes, row 1, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(1);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '3:R1;R1;C1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '3:R2;R2;C2');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '3:R1;R1;C1');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_60Rows_Second()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToRecord(row 2), row 2, 6 row trigger entries; Next() Yes, row 3, 3 row trigger entries; Previous() Yes, row 2, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(2);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '6:R1;R1;C1;R2;R2;C2');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '3:R3;R3;C3');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '3:R2;R2;C2');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '3:R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_60Rows_Row20()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToRecord(row 20), row 20, 60 row trigger entries; Next() Yes, row 21, 3 row trigger entries; Previous() Yes, row 20, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(20);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '60:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '3:R21;R21;C21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '3:R20;R20;C20');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '3:R19;R19;C19');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_60Rows_Row21()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToRecord(row 21), row 21, 63 row trigger entries; Next() Yes, row 22, 3 row trigger entries; Previous() Yes, row 21, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(21);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '63:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '3:R22;R22;C22');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '3:R21;R21;C21');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '3:R20;R20;C20');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_60Rows_Row30()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToRecord(row 30), row 30, 90 row trigger entries; Next() Yes, row 31, 3 row trigger entries; Previous() Yes, row 30, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(30);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '3:R31;R31;C31');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '3:R30;R30;C30');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '3:R29;R29;C29');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_60Rows_Last()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToRecord(row 60), row 60, 180 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 3 row trigger entries; ...
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(60);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '180:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R60;C60');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '3:R59;R59;C59');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '3:R58;R58;C58');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Plain_60Rows_Missing()
    // CLAIM: 60 rows: OpenView() reads 23 entries; Last() Yes, row 60, 43 row trigger entries; GoToRecord(row 999), error TestRowNotFound, row 60, 180 row trigger entries
    var
        P: TestPage "LLG Plain";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Init();
        Row.Id := 999;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('goto');
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '43:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R46;R47;R48;R49;R50;R51;R52;R53;R54;R55;R56;R57;R58;R59;R60;R60;C60');
        Observer.Expect('goto|text', 'The row does not exist on the TestPage.');
        Observer.Expect('goto|code', 'TestRowNotFound');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '180:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R60;C60');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_41Rows_First()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(1) Yes, row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(1)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('gotoValCalcCol', 'v1');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('nextValCalcCol', 'v2');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prevValCalcCol', 'v1');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_41Rows_Second()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(2) Yes, row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(2)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2');
        Observer.Expect('gotoValCalcCol', 'v2');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;F3;C3;F3');
        Observer.Expect('nextValCalcCol', 'v3');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('prevValCalcCol', 'v2');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_41Rows_Row20()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(20) Yes, row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(20)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('gotoValCalcCol', 'v20');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('nextValCalcCol', 'v21');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prevValCalcCol', 'v20');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;F19;C19;F19');
        Observer.Expect('prev2ValCalcCol', 'v19');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_41Rows_Row21()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(21) Yes, row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(21)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('gotoValCalcCol', 'v21');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;F22;C22;F22');
        Observer.Expect('nextValCalcCol', 'v22');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('prevValCalcCol', 'v21');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prev2ValCalcCol', 'v20');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_41Rows_Row30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(30)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('gotoValCalcCol', 'v30');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;F31;C31;F31');
        Observer.Expect('nextValCalcCol', 'v31');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;F30;C30;F30');
        Observer.Expect('prevValCalcCol', 'v30');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;F29;C29;F29');
        Observer.Expect('prev2ValCalcCol', 'v29');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_41Rows_Last()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(41) Yes, row 41, 205 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(41)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('gotoValCalcCol', 'v41');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '5:R39;R39;F39;C39;F39');
        Observer.Expect('prev2ValCalcCol', 'v39');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_41Rows_Missing()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(999) No, row 41, 205 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(999)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto', 'No');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('gotoValCalcCol', 'v41');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '5:R39;R39;F39;C39;F39');
        Observer.Expect('prev2ValCalcCol', 'v39');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_41Rows_First()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 1), row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(1);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('gotoValCalcCol', 'v1');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('nextValCalcCol', 'v2');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prevValCalcCol', 'v1');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_41Rows_Second()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 2), row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(2);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2');
        Observer.Expect('gotoValCalcCol', 'v2');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;F3;C3;F3');
        Observer.Expect('nextValCalcCol', 'v3');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('prevValCalcCol', 'v2');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_41Rows_Row20()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 20), row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(20);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('gotoValCalcCol', 'v20');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('nextValCalcCol', 'v21');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prevValCalcCol', 'v20');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;F19;C19;F19');
        Observer.Expect('prev2ValCalcCol', 'v19');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_41Rows_Row21()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 21), row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(21);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('gotoValCalcCol', 'v21');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;F22;C22;F22');
        Observer.Expect('nextValCalcCol', 'v22');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('prevValCalcCol', 'v21');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prev2ValCalcCol', 'v20');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_41Rows_Row30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 30), row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(30);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('gotoValCalcCol', 'v30');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;F31;C31;F31');
        Observer.Expect('nextValCalcCol', 'v31');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;F30;C30;F30');
        Observer.Expect('prevValCalcCol', 'v30');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;F29;C29;F29');
        Observer.Expect('prev2ValCalcCol', 'v29');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_41Rows_Last()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 41), row 41, 205 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(41);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('gotoValCalcCol', 'v41');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v41');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;F40;C40;F40');
        Observer.Expect('prevValCalcCol', 'v40');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '5:R39;R39;F39;C39;F39');
        Observer.Expect('prev2ValCalcCol', 'v39');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_41Rows_Missing()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 999), error TestRowNotFound, row 41, 205 row trigger entries
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Init();
        Row.Id := 999;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('goto');
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('goto|text', 'The row does not exist on the TestPage.');
        Observer.Expect('goto|code', 'TestRowNotFound');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_60Rows_First()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(1) Yes, row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(1)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('gotoValCalcCol', 'v1');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('nextValCalcCol', 'v2');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prevValCalcCol', 'v1');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_60Rows_Second()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(2) Yes, row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(2)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2');
        Observer.Expect('gotoValCalcCol', 'v2');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;F3;C3;F3');
        Observer.Expect('nextValCalcCol', 'v3');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('prevValCalcCol', 'v2');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_60Rows_Row20()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(20) Yes, row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(20)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('gotoValCalcCol', 'v20');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('nextValCalcCol', 'v21');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prevValCalcCol', 'v20');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;F19;C19;F19');
        Observer.Expect('prev2ValCalcCol', 'v19');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_60Rows_Row21()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(21) Yes, row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(21)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('gotoValCalcCol', 'v21');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;F22;C22;F22');
        Observer.Expect('nextValCalcCol', 'v22');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('prevValCalcCol', 'v21');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prev2ValCalcCol', 'v20');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_60Rows_Row30()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(30)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('gotoValCalcCol', 'v30');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;F31;C31;F31');
        Observer.Expect('nextValCalcCol', 'v31');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;F30;C30;F30');
        Observer.Expect('prevValCalcCol', 'v30');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;F29;C29;F29');
        Observer.Expect('prev2ValCalcCol', 'v29');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_60Rows_Last()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(60) Yes, row 60, 300 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(60)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41;R42;R42;F42;C42;F42;R43;R43;F43;C43;F43;R44;R44;F44;C44;F44;R45;R45;F45;C45;F45;R46;R46;F46;C46;F46;R47;R47;F47;C47;F47;R48;R48;F48;C48;F48;R49;R49;F49;C49;F49;R50;R50;F50;C50;F50;R51;R51;F51;C51;F51;R52;R52;F52;C52;F52;R53;R53;F53;C53;F53;R54;R54;F54;C54;F54;R55;R55;F55;C55;F55;R56;R56;F56;C56;F56;R57;R57;F57;C57;F57;R58;R58;F58;C58;F58;R59;R59;F59;C59;F59;R60;R60;F60;C60;F60');
        Observer.Expect('gotoValCalcCol', 'v60');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v60');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;F59;C59;F59');
        Observer.Expect('prevValCalcCol', 'v59');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '5:R58;R58;F58;C58;F58');
        Observer.Expect('prev2ValCalcCol', 'v58');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Fn_60Rows_Missing()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(999) No, row 60, 300 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(999)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto', 'No');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41;R42;R42;F42;C42;F42;R43;R43;F43;C43;F43;R44;R44;F44;C44;F44;R45;R45;F45;C45;F45;R46;R46;F46;C46;F46;R47;R47;F47;C47;F47;R48;R48;F48;C48;F48;R49;R49;F49;C49;F49;R50;R50;F50;C50;F50;R51;R51;F51;C51;F51;R52;R52;F52;C52;F52;R53;R53;F53;C53;F53;R54;R54;F54;C54;F54;R55;R55;F55;C55;F55;R56;R56;F56;C56;F56;R57;R57;F57;C57;F57;R58;R58;F58;C58;F58;R59;R59;F59;C59;F59;R60;R60;F60;C60;F60');
        Observer.Expect('gotoValCalcCol', 'v60');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v60');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;F59;C59;F59');
        Observer.Expect('prevValCalcCol', 'v59');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '5:R58;R58;F58;C58;F58');
        Observer.Expect('prev2ValCalcCol', 'v58');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_60Rows_First()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 1), row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(1);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('gotoValCalcCol', 'v1');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('nextValCalcCol', 'v2');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prevValCalcCol', 'v1');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_60Rows_Second()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 2), row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(2);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2');
        Observer.Expect('gotoValCalcCol', 'v2');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;F3;C3;F3');
        Observer.Expect('nextValCalcCol', 'v3');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;F2;C2;F2');
        Observer.Expect('prevValCalcCol', 'v2');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('prev2ValCalcCol', 'v1');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_60Rows_Row20()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 20), row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(20);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20');
        Observer.Expect('gotoValCalcCol', 'v20');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('nextValCalcCol', 'v21');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prevValCalcCol', 'v20');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;F19;C19;F19');
        Observer.Expect('prev2ValCalcCol', 'v19');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_60Rows_Row21()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 21), row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(21);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21');
        Observer.Expect('gotoValCalcCol', 'v21');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;F22;C22;F22');
        Observer.Expect('nextValCalcCol', 'v22');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;F21;C21;F21');
        Observer.Expect('prevValCalcCol', 'v21');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;F20;C20;F20');
        Observer.Expect('prev2ValCalcCol', 'v20');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_60Rows_Row30()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 30), row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(30);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('gotoValCalcCol', 'v30');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;F31;C31;F31');
        Observer.Expect('nextValCalcCol', 'v31');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;F30;C30;F30');
        Observer.Expect('prevValCalcCol', 'v30');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;F29;C29;F29');
        Observer.Expect('prev2ValCalcCol', 'v29');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_60Rows_Last()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 60), row 60, 300 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; ...
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(60);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValCalcCol', P.CalcCol.Value());
        Observer.Observe('gotoValLogCalcCol', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValCalcCol', P.CalcCol.Value());
        Observer.Observe('nextValLogCalcCol', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValCalcCol', P.CalcCol.Value());
        Observer.Observe('prevValLogCalcCol', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('prev2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41;R42;R42;F42;C42;F42;R43;R43;F43;C43;F43;R44;R44;F44;C44;F44;R45;R45;F45;C45;F45;R46;R46;F46;C46;F46;R47;R47;F47;C47;F47;R48;R48;F48;C48;F48;R49;R49;F49;C49;F49;R50;R50;F50;C50;F50;R51;R51;F51;C51;F51;R52;R52;F52;C52;F52;R53;R53;F53;C53;F53;R54;R54;F54;C54;F54;R55;R55;F55;C55;F55;R56;R56;F56;C56;F56;R57;R57;F57;C57;F57;R58;R58;F58;C58;F58;R59;R59;F59;C59;F59;R60;R60;F60;C60;F60');
        Observer.Expect('gotoValCalcCol', 'v60');
        Observer.Expect('gotoValLogCalcCol', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValCalcCol', 'v60');
        Observer.Expect('nextValLogCalcCol', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;F59;C59;F59');
        Observer.Expect('prevValCalcCol', 'v59');
        Observer.Expect('prevValLogCalcCol', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '5:R58;R58;F58;C58;F58');
        Observer.Expect('prev2ValCalcCol', 'v58');
        Observer.Expect('prev2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Fn_60Rows_Missing()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 999), error TestRowNotFound, row 60, 300 row trigger entries
    var
        P: TestPage "LLG Fn";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Init();
        Row.Id := 999;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('goto');
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R42;F42;R43;F43;R44;F44;R45;F45;R46;F46;R47;F47;R48;F48;R49;F49;R50;F50;R51;F51;R52;F52;R53;F53;R54;F54;R55;F55;R56;F56;R57;F57;R58;F58;R59;F59;R60;F60;R60;F60;C60;F60');
        Observer.Expect('goto|text', 'The row does not exist on the TestPage.');
        Observer.Expect('goto|code', 'TestRowNotFound');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41;R42;R42;F42;C42;F42;R43;R43;F43;C43;F43;R44;R44;F44;C44;F44;R45;R45;F45;C45;F45;R46;R46;F46;C46;F46;R47;R47;F47;C47;F47;R48;R48;F48;C48;F48;R49;R49;F49;C49;F49;R50;R50;F50;C50;F50;R51;R51;F51;C51;F51;R52;R52;F52;C52;F52;R53;R53;F53;C53;F53;R54;R54;F54;C54;F54;R55;R55;F55;C55;F55;R56;R56;F56;C56;F56;R57;R57;F57;C57;F57;R58;R58;F58;C58;F58;R59;R59;F59;C59;F59;R60;R60;F60;C60;F60');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_41Rows_First()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(1) Yes, row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(1)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('gotoValExtCalc', 'x1');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('nextValExtCalc', 'x2');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prevValExtCalc', 'x1');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_41Rows_Second()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(2) Yes, row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(2)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2');
        Observer.Expect('gotoValExtCalc', 'x2');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;X3;C3;X3');
        Observer.Expect('nextValExtCalc', 'x3');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('prevValExtCalc', 'x2');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_41Rows_Row20()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(20) Yes, row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(20)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20');
        Observer.Expect('gotoValExtCalc', 'x20');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('nextValExtCalc', 'x21');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prevValExtCalc', 'x20');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;X19;C19;X19');
        Observer.Expect('prev2ValExtCalc', 'x19');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_41Rows_Row21()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(21) Yes, row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(21)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21');
        Observer.Expect('gotoValExtCalc', 'x21');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;X22;C22;X22');
        Observer.Expect('nextValExtCalc', 'x22');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('prevValExtCalc', 'x21');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prev2ValExtCalc', 'x20');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_41Rows_Row30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(30)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('gotoValExtCalc', 'x30');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;X31;C31;X31');
        Observer.Expect('nextValExtCalc', 'x31');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;X30;C30;X30');
        Observer.Expect('prevValExtCalc', 'x30');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;X29;C29;X29');
        Observer.Expect('prev2ValExtCalc', 'x29');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_41Rows_Last()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(41) Yes, row 41, 205 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(41)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41');
        Observer.Expect('gotoValExtCalc', 'x41');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValExtCalc', 'x41');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('prevValExtCalc', 'x40');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '5:R39;R39;X39;C39;X39');
        Observer.Expect('prev2ValExtCalc', 'x39');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_41Rows_Missing()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(999) No, row 41, 205 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(999)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto', 'No');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41');
        Observer.Expect('gotoValExtCalc', 'x41');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValExtCalc', 'x41');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('prevValExtCalc', 'x40');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '5:R39;R39;X39;C39;X39');
        Observer.Expect('prev2ValExtCalc', 'x39');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_41Rows_First()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 1), row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(1);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('gotoValExtCalc', 'x1');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('nextValExtCalc', 'x2');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prevValExtCalc', 'x1');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_41Rows_Second()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 2), row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(2);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2');
        Observer.Expect('gotoValExtCalc', 'x2');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;X3;C3;X3');
        Observer.Expect('nextValExtCalc', 'x3');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('prevValExtCalc', 'x2');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_41Rows_Row20()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 20), row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(20);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20');
        Observer.Expect('gotoValExtCalc', 'x20');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('nextValExtCalc', 'x21');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prevValExtCalc', 'x20');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;X19;C19;X19');
        Observer.Expect('prev2ValExtCalc', 'x19');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_41Rows_Row21()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 21), row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(21);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21');
        Observer.Expect('gotoValExtCalc', 'x21');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;X22;C22;X22');
        Observer.Expect('nextValExtCalc', 'x22');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('prevValExtCalc', 'x21');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prev2ValExtCalc', 'x20');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_41Rows_Row30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 30), row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(30);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('gotoValExtCalc', 'x30');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;X31;C31;X31');
        Observer.Expect('nextValExtCalc', 'x31');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;X30;C30;X30');
        Observer.Expect('prevValExtCalc', 'x30');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;X29;C29;X29');
        Observer.Expect('prev2ValExtCalc', 'x29');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_41Rows_Last()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 41), row 41, 205 row trigger entries; Next() No, row 41, 0 row trigger entries; Previous() Yes, row 40, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(41);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41');
        Observer.Expect('gotoValExtCalc', 'x41');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '41');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValExtCalc', 'x41');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '5:R40;R40;X40;C40;X40');
        Observer.Expect('prevValExtCalc', 'x40');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '39');
        Observer.Expect('prev2Log', '5:R39;R39;X39;C39;X39');
        Observer.Expect('prev2ValExtCalc', 'x39');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_41Rows_Missing()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToRecord(row 999), error TestRowNotFound, row 41, 205 row trigger entries
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Init();
        Row.Id := 999;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('goto');
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('goto|text', 'The row does not exist on the TestPage.');
        Observer.Expect('goto|code', 'TestRowNotFound');
        Observer.Expect('gotoShown', '41');
        Observer.Expect('gotoLog', '205:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_60Rows_First()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(1) Yes, row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(1)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('gotoValExtCalc', 'x1');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('nextValExtCalc', 'x2');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prevValExtCalc', 'x1');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_60Rows_Second()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(2) Yes, row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(2)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2');
        Observer.Expect('gotoValExtCalc', 'x2');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;X3;C3;X3');
        Observer.Expect('nextValExtCalc', 'x3');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('prevValExtCalc', 'x2');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_60Rows_Row20()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(20) Yes, row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(20)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20');
        Observer.Expect('gotoValExtCalc', 'x20');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('nextValExtCalc', 'x21');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prevValExtCalc', 'x20');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;X19;C19;X19');
        Observer.Expect('prev2ValExtCalc', 'x19');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_60Rows_Row21()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(21) Yes, row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(21)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21');
        Observer.Expect('gotoValExtCalc', 'x21');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;X22;C22;X22');
        Observer.Expect('nextValExtCalc', 'x22');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('prevValExtCalc', 'x21');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prev2ValExtCalc', 'x20');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_60Rows_Row30()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(30)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('gotoValExtCalc', 'x30');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;X31;C31;X31');
        Observer.Expect('nextValExtCalc', 'x31');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;X30;C30;X30');
        Observer.Expect('prevValExtCalc', 'x30');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;X29;C29;X29');
        Observer.Expect('prev2ValExtCalc', 'x29');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_60Rows_Last()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(60) Yes, row 60, 300 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(60)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41;R42;R42;X42;C42;X42;R43;R43;X43;C43;X43;R44;R44;X44;C44;X44;R45;R45;X45;C45;X45;R46;R46;X46;C46;X46;R47;R47;X47;C47;X47;R48;R48;X48;C48;X48;R49;R49;X49;C49;X49;R50;R50;X50;C50;X50;R51;R51;X51;C51;X51;R52;R52;X52;C52;X52;R53;R53;X53;C53;X53;R54;R54;X54;C54;X54;R55;R55;X55;C55;X55;R56;R56;X56;C56;X56;R57;R57;X57;C57;X57;R58;R58;X58;C58;X58;R59;R59;X59;C59;X59;R60;R60;X60;C60;X60');
        Observer.Expect('gotoValExtCalc', 'x60');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValExtCalc', 'x60');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;X59;C59;X59');
        Observer.Expect('prevValExtCalc', 'x59');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '5:R58;R58;X58;C58;X58');
        Observer.Expect('prev2ValExtCalc', 'x58');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKey_Ext_60Rows_Missing()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToKey(999) No, row 60, 300 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('goto', Format(P.GoToKey(999)));
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto', 'No');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41;R42;R42;X42;C42;X42;R43;R43;X43;C43;X43;R44;R44;X44;C44;X44;R45;R45;X45;C45;X45;R46;R46;X46;C46;X46;R47;R47;X47;C47;X47;R48;R48;X48;C48;X48;R49;R49;X49;C49;X49;R50;R50;X50;C50;X50;R51;R51;X51;C51;X51;R52;R52;X52;C52;X52;R53;R53;X53;C53;X53;R54;R54;X54;C54;X54;R55;R55;X55;C55;X55;R56;R56;X56;C56;X56;R57;R57;X57;C57;X57;R58;R58;X58;C58;X58;R59;R59;X59;C59;X59;R60;R60;X60;C60;X60');
        Observer.Expect('gotoValExtCalc', 'x60');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValExtCalc', 'x60');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;X59;C59;X59');
        Observer.Expect('prevValExtCalc', 'x59');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '5:R58;R58;X58;C58;X58');
        Observer.Expect('prev2ValExtCalc', 'x58');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_60Rows_First()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 1), row 1, 5 row trigger entries; Next() Yes, row 2, 5 row trigger entries; Previous() Yes, row 1, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(1);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('gotoShown', '1');
        Observer.Expect('gotoLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('gotoValExtCalc', 'x1');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '2');
        Observer.Expect('nextLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('nextValExtCalc', 'x2');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '1');
        Observer.Expect('prevLog', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prevValExtCalc', 'x1');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'No');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '0:');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_60Rows_Second()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 2), row 2, 10 row trigger entries; Next() Yes, row 3, 5 row trigger entries; Previous() Yes, row 2, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(2);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('gotoShown', '2');
        Observer.Expect('gotoLog', '10:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2');
        Observer.Expect('gotoValExtCalc', 'x2');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '3');
        Observer.Expect('nextLog', '5:R3;R3;X3;C3;X3');
        Observer.Expect('nextValExtCalc', 'x3');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '2');
        Observer.Expect('prevLog', '5:R2;R2;X2;C2;X2');
        Observer.Expect('prevValExtCalc', 'x2');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '1');
        Observer.Expect('prev2Log', '5:R1;R1;X1;C1;X1');
        Observer.Expect('prev2ValExtCalc', 'x1');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_60Rows_Row20()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 20), row 20, 100 row trigger entries; Next() Yes, row 21, 5 row trigger entries; Previous() Yes, row 20, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(20);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('gotoShown', '20');
        Observer.Expect('gotoLog', '100:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20');
        Observer.Expect('gotoValExtCalc', 'x20');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '21');
        Observer.Expect('nextLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('nextValExtCalc', 'x21');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prevValExtCalc', 'x20');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '19');
        Observer.Expect('prev2Log', '5:R19;R19;X19;C19;X19');
        Observer.Expect('prev2ValExtCalc', 'x19');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_60Rows_Row21()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 21), row 21, 105 row trigger entries; Next() Yes, row 22, 5 row trigger entries; Previous() Yes, row 21, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(21);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('gotoShown', '21');
        Observer.Expect('gotoLog', '105:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21');
        Observer.Expect('gotoValExtCalc', 'x21');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '22');
        Observer.Expect('nextLog', '5:R22;R22;X22;C22;X22');
        Observer.Expect('nextValExtCalc', 'x22');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '21');
        Observer.Expect('prevLog', '5:R21;R21;X21;C21;X21');
        Observer.Expect('prevValExtCalc', 'x21');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '20');
        Observer.Expect('prev2Log', '5:R20;R20;X20;C20;X20');
        Observer.Expect('prev2ValExtCalc', 'x20');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_60Rows_Row30()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 30), row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; Previous() Yes, row 30, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(30);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('gotoShown', '30');
        Observer.Expect('gotoLog', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('gotoValExtCalc', 'x30');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'Yes');
        Observer.Expect('nextShown', '31');
        Observer.Expect('nextLog', '5:R31;R31;X31;C31;X31');
        Observer.Expect('nextValExtCalc', 'x31');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '30');
        Observer.Expect('prevLog', '5:R30;R30;X30;C30;X30');
        Observer.Expect('prevValExtCalc', 'x30');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '29');
        Observer.Expect('prev2Log', '5:R29;R29;X29;C29;X29');
        Observer.Expect('prev2ValExtCalc', 'x29');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_60Rows_Last()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 60), row 60, 300 row trigger entries; Next() No, row 60, 0 row trigger entries; Previous() Yes, row 59, 5 row trigger entries; ...
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Get(60);
        P.GoToRecord(Row);
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        Observer.Observe('gotoValExtCalc', P.ExtCalc.Value());
        Observer.Observe('gotoValLogExtCalc', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('nextShown', P.Id.Value());
        Observer.Observe('nextLog', Log.Take());
        Observer.Observe('nextValExtCalc', P.ExtCalc.Value());
        Observer.Observe('nextValLogExtCalc', Log.Take());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        Observer.Observe('prevValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prevValLogExtCalc', Log.Take());
        Observer.Observe('prev2', Format(P.Previous()));
        Observer.Observe('prev2Shown', P.Id.Value());
        Observer.Observe('prev2Log', Log.Take());
        Observer.Observe('prev2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('prev2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41;R42;R42;X42;C42;X42;R43;R43;X43;C43;X43;R44;R44;X44;C44;X44;R45;R45;X45;C45;X45;R46;R46;X46;C46;X46;R47;R47;X47;C47;X47;R48;R48;X48;C48;X48;R49;R49;X49;C49;X49;R50;R50;X50;C50;X50;R51;R51;X51;C51;X51;R52;R52;X52;C52;X52;R53;R53;X53;C53;X53;R54;R54;X54;C54;X54;R55;R55;X55;C55;X55;R56;R56;X56;C56;X56;R57;R57;X57;C57;X57;R58;R58;X58;C58;X58;R59;R59;X59;C59;X59;R60;R60;X60;C60;X60');
        Observer.Expect('gotoValExtCalc', 'x60');
        Observer.Expect('gotoValLogExtCalc', '0:');
        Observer.Expect('next', 'No');
        Observer.Expect('nextShown', '60');
        Observer.Expect('nextLog', '0:');
        Observer.Expect('nextValExtCalc', 'x60');
        Observer.Expect('nextValLogExtCalc', '0:');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '59');
        Observer.Expect('prevLog', '5:R59;R59;X59;C59;X59');
        Observer.Expect('prevValExtCalc', 'x59');
        Observer.Expect('prevValLogExtCalc', '0:');
        Observer.Expect('prev2', 'Yes');
        Observer.Expect('prev2Shown', '58');
        Observer.Expect('prev2Log', '5:R58;R58;X58;C58;X58');
        Observer.Expect('prev2ValExtCalc', 'x58');
        Observer.Expect('prev2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToRec_Ext_60Rows_Missing()
    // CLAIM: 60 rows: OpenView() reads 45 entries; Last() Yes, row 60, 85 row trigger entries; GoToRecord(row 999), error TestRowNotFound, row 60, 300 row trigger entries
    var
        P: TestPage "LLG Ext Base";
        Row: Record "LLG Row";
    begin
        Initialize(60);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Row.Init();
        Row.Id := 999;
        asserterror P.GoToRecord(Row);
        Observer.ObserveError('goto');
        Observer.Observe('gotoShown', P.Id.Value());
        Observer.Observe('gotoLog', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '60');
        Observer.Expect('lastLog', '85:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R42;X42;R43;X43;R44;X44;R45;X45;R46;X46;R47;X47;R48;X48;R49;X49;R50;X50;R51;X51;R52;X52;R53;X53;R54;X54;R55;X55;R56;X56;R57;X57;R58;X58;R59;X59;R60;X60;R60;X60;C60;X60');
        Observer.Expect('goto|text', 'The row does not exist on the TestPage.');
        Observer.Expect('goto|code', 'TestRowNotFound');
        Observer.Expect('gotoShown', '60');
        Observer.Expect('gotoLog', '300:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41;R42;R42;X42;C42;X42;R43;R43;X43;C43;X43;R44;R44;X44;C44;X44;R45;R45;X45;C45;X45;R46;R46;X46;C46;X46;R47;R47;X47;C47;X47;R48;R48;X48;C48;X48;R49;R49;X49;C49;X49;R50;R50;X50;C50;X50;R51;R51;X51;C51;X51;R52;R52;X52;C52;X52;R53;R53;X53;C53;X53;R54;R54;X54;C54;X54;R55;R55;X55;C55;X55;R56;R56;X56;C56;X56;R57;R57;X57;C57;X57;R58;R58;X58;C58;X58;R59;R59;X59;C59;X59;R60;R60;X60;C60;X60');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Last_G30_G10()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(30) Yes, row 30, 90 row trigger entries; GoToKey(10) Yes, row 10, 30 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(10)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '10');
        Observer.Expect('m2Log', '30:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Last_G10_G30()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(10) Yes, row 10, 30 row trigger entries; GoToKey(30) Yes, row 30, 90 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(10)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(30)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '10');
        Observer.Expect('m1Log', '30:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Last_G30_G999()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(30) Yes, row 30, 90 row trigger entries; GoToKey(999) No, row 30, 126 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(999)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('m2', 'No');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '126:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41;R30;R30;C30');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Last_G5_First_G3()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(5) Yes, row 5, 15 row trigger entries; First() Yes, row 1, 3 row trigger entries; GoToKey(3) Yes, row 3, 6 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(5)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m2', Format(P.First()));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m3', Format(P.GoToKey(3)));
        Observer.Observe('m3Shown', P.Id.Value());
        Observer.Observe('m3Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '5');
        Observer.Expect('m1Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '1');
        Observer.Expect('m2Log', '3:R1;R1;C1');
        Observer.Expect('m3', 'Yes');
        Observer.Expect('m3Shown', '3');
        Observer.Expect('m3Log', '6:R2;R2;C2;R3;R3;C3');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Last_G30_Next_G32()
    // CLAIM: 41 rows: OpenView() reads 23 entries; Last() Yes, row 41, 24 row trigger entries; GoToKey(30) Yes, row 30, 90 row trigger entries; Next() Yes, row 31, 3 row trigger entries; GoToKey(32) Yes, row 32, 96 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m2', Format(P.Next()));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m3', Format(P.GoToKey(32)));
        Observer.Observe('m3Shown', P.Id.Value());
        Observer.Observe('m3Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '90:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '31');
        Observer.Expect('m2Log', '3:R31;R31;C31');
        Observer.Expect('m3', 'Yes');
        Observer.Expect('m3Shown', '32');
        Observer.Expect('m3Log', '96:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Open_G30()
    // CLAIM: 41 rows: OpenView() reads 23 entries; GoToKey(30) Yes, row 30, 108 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '108:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Open_G41()
    // CLAIM: 41 rows: OpenView() reads 23 entries; GoToKey(41) Yes, row 41, 143 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(41)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '41');
        Observer.Expect('m1Log', '143:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R41;R40;R40;C40;R41;R41;C41');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Open_G999()
    // CLAIM: 41 rows: OpenView() reads 23 entries; GoToKey(999) No, row 1, 146 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(999)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('m1', 'No');
        Observer.Expect('m1Shown', '1');
        Observer.Expect('m1Log', '146:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R41;R40;R40;C40;R41;R41;C41;R1;R1;C1');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Plain_41Rows_Open_G5_G30()
    // CLAIM: 41 rows: OpenView() reads 23 entries; GoToKey(5) Yes, row 5, 12 row trigger entries; GoToKey(30) Yes, row 30, 111 row trigger entries
    var
        P: TestPage "LLG Plain";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(5)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(30)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        P.Close();
        Observer.Expect('open', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '5');
        Observer.Expect('m1Log', '12:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '111:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Last_G30_G10()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; GoToKey(10) Yes, row 10, 50 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(10)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('m1ValCalcCol', 'v30');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '10');
        Observer.Expect('m2Log', '50:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10');
        Observer.Expect('m2ValCalcCol', 'v10');
        Observer.Expect('m2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Last_G10_G30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(10) Yes, row 10, 50 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(10)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(30)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '10');
        Observer.Expect('m1Log', '50:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10');
        Observer.Expect('m1ValCalcCol', 'v10');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('m2ValCalcCol', 'v30');
        Observer.Expect('m2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Last_G30_G999()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; GoToKey(999) No, row 30, 210 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(999)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('m1ValCalcCol', 'v30');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Expect('m2', 'No');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '210:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41;R30;R30;F30;C30;F30');
        Observer.Expect('m2ValCalcCol', 'v30');
        Observer.Expect('m2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Last_G5_First_G3()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(5) Yes, row 5, 25 row trigger entries; First() Yes, row 1, 5 row trigger entries; GoToKey(3) Yes, row 3, 10 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(5)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        Observer.Observe('m2', Format(P.First()));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m2ValLogCalcCol', Log.Take());
        Observer.Observe('m3', Format(P.GoToKey(3)));
        Observer.Observe('m3Shown', P.Id.Value());
        Observer.Observe('m3Log', Log.Take());
        Observer.Observe('m3ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m3ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '5');
        Observer.Expect('m1Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('m1ValCalcCol', 'v5');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '1');
        Observer.Expect('m2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('m2ValCalcCol', 'v1');
        Observer.Expect('m2ValLogCalcCol', '0:');
        Observer.Expect('m3', 'Yes');
        Observer.Expect('m3Shown', '3');
        Observer.Expect('m3Log', '10:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3');
        Observer.Expect('m3ValCalcCol', 'v3');
        Observer.Expect('m3ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Last_G30_Next_G32()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; GoToKey(32) Yes, row 32, 160 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        Observer.Observe('m2', Format(P.Next()));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m2ValLogCalcCol', Log.Take());
        Observer.Observe('m3', Format(P.GoToKey(32)));
        Observer.Observe('m3Shown', P.Id.Value());
        Observer.Observe('m3Log', Log.Take());
        Observer.Observe('m3ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m3ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '150:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('m1ValCalcCol', 'v30');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '31');
        Observer.Expect('m2Log', '5:R31;R31;F31;C31;F31');
        Observer.Expect('m2ValCalcCol', 'v31');
        Observer.Expect('m2ValLogCalcCol', '0:');
        Observer.Expect('m3', 'Yes');
        Observer.Expect('m3Shown', '32');
        Observer.Expect('m3Log', '160:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32');
        Observer.Expect('m3ValCalcCol', 'v32');
        Observer.Expect('m3ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Open_G30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(30) Yes, row 30, 186 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '186:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('m1ValCalcCol', 'v30');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Open_G41()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(41) Yes, row 41, 244 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(41)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '41');
        Observer.Expect('m1Log', '244:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R41;F41;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('m1ValCalcCol', 'v41');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Open_G999()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(999) No, row 1, 249 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(999)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('m1', 'No');
        Observer.Expect('m1Shown', '1');
        Observer.Expect('m1Log', '249:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R41;F41;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41;R1;R1;F1;C1;F1');
        Observer.Expect('m1ValCalcCol', 'v1');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Fn_41Rows_Open_G5_G30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(5) Yes, row 5, 20 row trigger entries; GoToKey(30) Yes, row 30, 191 row trigger entries
    var
        P: TestPage "LLG Fn";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(5)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m1ValLogCalcCol', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(30)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValCalcCol', P.CalcCol.Value());
        Observer.Observe('m2ValLogCalcCol', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '5');
        Observer.Expect('m1Log', '20:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('m1ValCalcCol', 'v5');
        Observer.Expect('m1ValLogCalcCol', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '191:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30');
        Observer.Expect('m2ValCalcCol', 'v30');
        Observer.Expect('m2ValLogCalcCol', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Last_G30_G10()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; GoToKey(10) Yes, row 10, 50 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(10)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('m1ValExtCalc', 'x30');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '10');
        Observer.Expect('m2Log', '50:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10');
        Observer.Expect('m2ValExtCalc', 'x10');
        Observer.Expect('m2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Last_G10_G30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(10) Yes, row 10, 50 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(10)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(30)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '10');
        Observer.Expect('m1Log', '50:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10');
        Observer.Expect('m1ValExtCalc', 'x10');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('m2ValExtCalc', 'x30');
        Observer.Expect('m2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Last_G30_G999()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; GoToKey(999) No, row 30, 210 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(999)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('m1ValExtCalc', 'x30');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Expect('m2', 'No');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '210:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41;R30;R30;X30;C30;X30');
        Observer.Expect('m2ValExtCalc', 'x30');
        Observer.Expect('m2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Last_G5_First_G3()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(5) Yes, row 5, 25 row trigger entries; First() Yes, row 1, 5 row trigger entries; GoToKey(3) Yes, row 3, 10 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(5)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        Observer.Observe('m2', Format(P.First()));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m2ValLogExtCalc', Log.Take());
        Observer.Observe('m3', Format(P.GoToKey(3)));
        Observer.Observe('m3Shown', P.Id.Value());
        Observer.Observe('m3Log', Log.Take());
        Observer.Observe('m3ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m3ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '5');
        Observer.Expect('m1Log', '25:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5');
        Observer.Expect('m1ValExtCalc', 'x5');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '1');
        Observer.Expect('m2Log', '5:R1;R1;X1;C1;X1');
        Observer.Expect('m2ValExtCalc', 'x1');
        Observer.Expect('m2ValLogExtCalc', '0:');
        Observer.Expect('m3', 'Yes');
        Observer.Expect('m3Shown', '3');
        Observer.Expect('m3Log', '10:R2;R2;X2;C2;X2;R3;R3;X3;C3;X3');
        Observer.Expect('m3ValExtCalc', 'x3');
        Observer.Expect('m3ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Last_G30_Next_G32()
    // CLAIM: 41 rows: OpenView() reads 45 entries; Last() Yes, row 41, 47 row trigger entries; GoToKey(30) Yes, row 30, 150 row trigger entries; Next() Yes, row 31, 5 row trigger entries; GoToKey(32) Yes, row 32, 160 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        Observer.Observe('m2', Format(P.Next()));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m2ValLogExtCalc', Log.Take());
        Observer.Observe('m3', Format(P.GoToKey(32)));
        Observer.Observe('m3Shown', P.Id.Value());
        Observer.Observe('m3Log', Log.Take());
        Observer.Observe('m3ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m3ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '47:R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R41;X41;R41;X41;C41;X41');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '150:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('m1ValExtCalc', 'x30');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '31');
        Observer.Expect('m2Log', '5:R31;R31;X31;C31;X31');
        Observer.Expect('m2ValExtCalc', 'x31');
        Observer.Expect('m2ValLogExtCalc', '0:');
        Observer.Expect('m3', 'Yes');
        Observer.Expect('m3Shown', '32');
        Observer.Expect('m3Log', '160:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32');
        Observer.Expect('m3ValExtCalc', 'x32');
        Observer.Expect('m3ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Open_G30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(30) Yes, row 30, 186 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(30)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '30');
        Observer.Expect('m1Log', '186:R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('m1ValExtCalc', 'x30');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Open_G41()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(41) Yes, row 41, 244 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(41)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '41');
        Observer.Expect('m1Log', '244:R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R41;X41;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41');
        Observer.Expect('m1ValExtCalc', 'x41');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Open_G999()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(999) No, row 1, 249 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(999)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('m1', 'No');
        Observer.Expect('m1Shown', '1');
        Observer.Expect('m1Log', '249:R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30;R31;R31;X31;C31;X31;R32;R32;X32;C32;X32;R33;R33;X33;C33;X33;R34;R34;X34;C34;X34;R35;R35;X35;C35;X35;R36;R36;X36;C36;X36;R37;R37;X37;C37;X37;R38;R38;X38;C38;X38;R39;R39;X39;C39;X39;R40;R41;X41;R40;R40;X40;C40;X40;R41;R41;X41;C41;X41;R1;R1;X1;C1;X1');
        Observer.Expect('m1ValExtCalc', 'x1');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Verify();
    end;



    [Test]
    procedure GoToKeySeq_Ext_41Rows_Open_G5_G30()
    // CLAIM: 41 rows: OpenView() reads 45 entries; GoToKey(5) Yes, row 5, 20 row trigger entries; GoToKey(30) Yes, row 30, 191 row trigger entries
    var
        P: TestPage "LLG Ext Base";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('m1', Format(P.GoToKey(5)));
        Observer.Observe('m1Shown', P.Id.Value());
        Observer.Observe('m1Log', Log.Take());
        Observer.Observe('m1ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m1ValLogExtCalc', Log.Take());
        Observer.Observe('m2', Format(P.GoToKey(30)));
        Observer.Observe('m2Shown', P.Id.Value());
        Observer.Observe('m2Log', Log.Take());
        Observer.Observe('m2ValExtCalc', P.ExtCalc.Value());
        Observer.Observe('m2ValLogExtCalc', Log.Take());
        P.Close();
        Observer.Expect('open', '45:R1;X1;R2;X2;R3;X3;R4;X4;R5;X5;R6;X6;R7;X7;R8;X8;R9;X9;R10;X10;R11;X11;R12;X12;R13;X13;R14;X14;R15;X15;R16;X16;R17;X17;R18;X18;R19;X19;R20;X20;R1;R1;X1;C1;X1');
        Observer.Expect('m1', 'Yes');
        Observer.Expect('m1Shown', '5');
        Observer.Expect('m1Log', '20:R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5');
        Observer.Expect('m1ValExtCalc', 'x5');
        Observer.Expect('m1ValLogExtCalc', '0:');
        Observer.Expect('m2', 'Yes');
        Observer.Expect('m2Shown', '30');
        Observer.Expect('m2Log', '191:R1;R1;X1;C1;X1;R2;R2;X2;C2;X2;R3;R3;X3;C3;X3;R4;R4;X4;C4;X4;R5;R5;X5;C5;X5;R6;R6;X6;C6;X6;R7;R7;X7;C7;X7;R8;R8;X8;C8;X8;R9;R9;X9;C9;X9;R10;R10;X10;C10;X10;R11;R11;X11;C11;X11;R12;R12;X12;C12;X12;R13;R13;X13;C13;X13;R14;R14;X14;C14;X14;R15;R15;X15;C15;X15;R16;R16;X16;C16;X16;R17;R17;X17;C17;X17;R18;R18;X18;C18;X18;R19;R19;X19;C19;X19;R20;R21;X21;R22;X22;R23;X23;R24;X24;R25;X25;R26;X26;R27;X27;R28;X28;R29;X29;R30;X30;R31;X31;R32;X32;R33;X33;R34;X34;R35;X35;R36;X36;R37;X37;R38;X38;R39;X39;R40;X40;R20;R20;X20;C20;X20;R21;R21;X21;C21;X21;R22;R22;X22;C22;X22;R23;R23;X23;C23;X23;R24;R24;X24;C24;X24;R25;R25;X25;C25;X25;R26;R26;X26;C26;X26;R27;R27;X27;C27;X27;R28;R28;X28;C28;X28;R29;R29;X29;C29;X29;R30;R30;X30;C30;X30');
        Observer.Expect('m2ValExtCalc', 'x30');
        Observer.Expect('m2ValLogExtCalc', '0:');
        Observer.Verify();
    end;



}
