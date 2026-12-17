// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the objects of XRecTvExtCountObjects.al (62861-62885 and codeunit 62853).
// local object: see XRecTvExtCountObjects.al (the tables' own OnDelete and the number of their field-only extensions are under test).
// Probe (al-runner issue 10441): on DeleteAll(true) under the caller's SetRange 1..2 (caller's Note CALL), the own OnDelete sets Note
//   to TRIG and changes Rec's view by Mode before the Validate of Aux: SetRange("Entry No.", 1) (RANGE), SetFilter 1..9 (FILTER), or
//   a Validate, then SetRange("Entry No.", 1), then a Validate (TWICE); the tables have 2, 3, 4, 5 and 6 table extensions of this app
//   that add one field only (TV2-TV6). A log line from Aux's OnValidate: r= (Rec's Note/Aux), x= (xRec's Note/Aux), xf= (xRec's
//   GetFilters), rf= (Rec's GetFilters). After the call: cf (the caller's GetFilters), left (rows left).
// Probe: measured on BC 27.5, 28.5 and 29.0 (BC on Linux, the corpus CI leg setup).
// Facts:
//   - With 2 to 6 field-only extensions the result is the same for each count: xRec in the OnValidate is the row as read (ROW1/2,
//     ROW2/4), its filters are Rec's at the Validate (1 after SetRange, 1..9 after SetFilter, 1..2 before the SetRange of TWICE).
//   - SetRange("Entry No.", 1) in row 1's OnDelete ends the DeleteAll: row 2 is not run and is left (RANGE, TWICE: one row left);
//     SetFilter 1..9 keeps row 2 in the view and both rows are deleted. The caller's record keeps its filter 1..2.
// The extension count does not change the result (2 to 6 measured, the same values for each). Not measured: extensions of another
//   app, extensions with delete triggers (DeleteAllRowViewTests.al has one with OnBeforeDelete and OnAfterDelete).
// BC versions: 27, 28, 29

codeunit 62854 "LT DRV TV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT DRV TV Log";

    local procedure Initialize()
    var
        T2: Record "LT DRV TV2";
        T3: Record "LT DRV TV3";
        T4: Record "LT DRV TV4";
        T5: Record "LT DRV TV5";
        T6: Record "LT DRV TV6";
    begin
        T2.DeleteAll(false);
        T3.DeleteAll(false);
        T4.DeleteAll(false);
        T5.DeleteAll(false);
        T6.DeleteAll(false);
        Log.Reset();
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT DRV TV2" with Mode, DeleteAll(true) under SetRange 1..2 with Note CALL.
    local procedure TV2DeleteAllRange(Mode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT DRV TV2";
    begin
        R.DeleteAll(false);
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT DRV TV3" with Mode, DeleteAll(true) under SetRange 1..2 with Note CALL.
    local procedure TV3DeleteAllRange(Mode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT DRV TV3";
    begin
        R.DeleteAll(false);
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT DRV TV4" with Mode, DeleteAll(true) under SetRange 1..2 with Note CALL.
    local procedure TV4DeleteAllRange(Mode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT DRV TV4";
    begin
        R.DeleteAll(false);
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT DRV TV5" with Mode, DeleteAll(true) under SetRange 1..2 with Note CALL.
    local procedure TV5DeleteAllRange(Mode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT DRV TV5";
    begin
        R.DeleteAll(false);
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT DRV TV6" with Mode, DeleteAll(true) under SetRange 1..2 with Note CALL.
    local procedure TV6DeleteAllRange(Mode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT DRV TV6";
    begin
        R.DeleteAll(false);
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // TV2 (2 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetRange("Entry No.", 1) on Rec before its Validate.
    [Test]
    procedure TV2_DeleteAll_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV2DeleteAllRange('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV2 (2 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetFilter("Entry No.", '1..9') on Rec before its Validate.
    [Test]
    procedure TV2_DeleteAll_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV2DeleteAllRange('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // TV2 (2 field-only table extensions) under SetRange 1..2: the own OnDelete runs a Validate, then SetRange("Entry No.", 1), then a Validate.
    [Test]
    procedure TV2_DeleteAll_ValidateSetRangeValidate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV2DeleteAllRange('TWICE', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/8 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV3 (3 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetRange("Entry No.", 1) on Rec before its Validate.
    [Test]
    procedure TV3_DeleteAll_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV3DeleteAllRange('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV3 (3 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetFilter("Entry No.", '1..9') on Rec before its Validate.
    [Test]
    procedure TV3_DeleteAll_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV3DeleteAllRange('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // TV3 (3 field-only table extensions) under SetRange 1..2: the own OnDelete runs a Validate, then SetRange("Entry No.", 1), then a Validate.
    [Test]
    procedure TV3_DeleteAll_ValidateSetRangeValidate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV3DeleteAllRange('TWICE', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/8 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV4 (4 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetRange("Entry No.", 1) on Rec before its Validate.
    [Test]
    procedure TV4_DeleteAll_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV4DeleteAllRange('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV4 (4 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetFilter("Entry No.", '1..9') on Rec before its Validate.
    [Test]
    procedure TV4_DeleteAll_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV4DeleteAllRange('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // TV4 (4 field-only table extensions) under SetRange 1..2: the own OnDelete runs a Validate, then SetRange("Entry No.", 1), then a Validate.
    [Test]
    procedure TV4_DeleteAll_ValidateSetRangeValidate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV4DeleteAllRange('TWICE', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/8 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV5 (5 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetRange("Entry No.", 1) on Rec before its Validate.
    [Test]
    procedure TV5_DeleteAll_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV5DeleteAllRange('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV5 (5 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetFilter("Entry No.", '1..9') on Rec before its Validate.
    [Test]
    procedure TV5_DeleteAll_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV5DeleteAllRange('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // TV5 (5 field-only table extensions) under SetRange 1..2: the own OnDelete runs a Validate, then SetRange("Entry No.", 1), then a Validate.
    [Test]
    procedure TV5_DeleteAll_ValidateSetRangeValidate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV5DeleteAllRange('TWICE', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/8 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV6 (6 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetRange("Entry No.", 1) on Rec before its Validate.
    [Test]
    procedure TV6_DeleteAll_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV6DeleteAllRange('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV6 (6 field-only table extensions) under SetRange 1..2: the own OnDelete runs SetFilter("Entry No.", '1..9') on Rec before its Validate.
    [Test]
    procedure TV6_DeleteAll_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV6DeleteAllRange('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // TV6 (6 field-only table extensions) under SetRange 1..2: the own OnDelete runs a Validate, then SetRange("Entry No.", 1), then a Validate.
    [Test]
    procedure TV6_DeleteAll_ValidateSetRangeValidate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV6DeleteAllRange('TWICE', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/8 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;
}
