// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 11887): SetValue, after TestPage.New(), on a control above the repeater of a List or Worksheet page
// with DelayedInsert, opened with OpenEdit. The control shows a page variable (Var) or a field of a global record variable (Rec).
// What BC does:
// - The SetValue runs the control's OnValidate once and sets the value, whether the new value equals the value the control
//   had before New(), equals its current value, or neither.
// - When a key was typed on the new row, the SetValue first inserts it (OnInsertRecord, then OnValidate). Without a typed key
//   nothing is inserted.
// - A control read after New() shows the current value of the variable or field, with OnNewRecord's change.
// - A control with Editable = false takes the SetValue too: no error, OnValidate runs, the field gets the new value.
// Cell names: page type, table with two rows or empty, key typed after New() or not (Plain), control, then the value that is set:
// Same = 10, the value set by OnOpenPage; Other = 25; MovedToOld = 10 while OnNewRecord has added 1 per new row;
// MovedToEleven = 11 with the same OnNewRecord (the current value with rows, not on the empty table); MovedToLive = 13, the
// current value on the empty table (three OnNewRecord calls: two on open, one for New()).
// Observations: 'new' = the triggers of New(); 'set' = the triggers of the SetValue; 'shows' = the Var control, the Rec control
// and the key column after it; 'stored' = the keys in the table after Close().
// Triggers: O OnOpenPage, W OnNewRecord, R OnAfterGetRecord, C OnAfterGetCurrRecord, I OnInsertRecord, VV/VR/VO OnValidate of
// the Var, Rec and not editable control.
// Already pinned elsewhere, other shapes: SetValue after New() on a page variable in the repeater (LTY45SaveBeforeAction,
// "LT Y55 List") and on a ListPart (ListPartPageOwnCaptionNeighbours).
// Measured on BC 28.5.

codeunit 71040 "TP HdrSet Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP HdrSet Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Boolean; Moves: Boolean)
    var
        Row: Record "TP HdrSet Row";
    begin
        Row.DeleteAll();
        if Rows then begin
            Row."No." := 'A1';
            Row.Insert();
            Row."No." := 'A2';
            Row.Insert();
        end;
        Log.Start(Moves);
    end;

    local procedure Stored() Result: Text
    var
        Row: Record "TP HdrSet Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + ',';
            until Row.Next() = 0;
    end;

    local procedure CellList(Typed: Boolean; Ctl: Text; NewValue: Decimal)
    var
        P: TestPage "TP HdrSet List";
    begin
        P.OpenEdit();
        Log.Take();
        P.New();
        Observer.Observe('new', Log.Take());
        if Typed then begin
            P.NoCtl.SetValue('N1');
            Log.Take();
        end;
        case Ctl of
            'Var':
                P.VarCtl.SetValue(NewValue);
            'Rec':
                P.RecCtl.SetValue(NewValue);
            'Ro':
                P.RoCtl.SetValue(NewValue);
        end;
        Observer.Observe('set', Log.Take());
        Observer.Observe('shows', P.VarCtl.Value() + '/' + P.RecCtl.Value() + '/' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    local procedure ReadList(Typed: Boolean)
    var
        P: TestPage "TP HdrSet List";
    begin
        P.OpenEdit();
        P.New();
        if Typed then
            P.NoCtl.SetValue('N1');
        Observer.Observe('shows', P.VarCtl.Value() + '/' + P.RecCtl.Value() + ':' + Log.Take());
        P.Close();
    end;

    local procedure CellWorksheet(Typed: Boolean; Ctl: Text; NewValue: Decimal)
    var
        P: TestPage "TP HdrSet Worksheet";
    begin
        P.OpenEdit();
        Log.Take();
        P.New();
        Observer.Observe('new', Log.Take());
        if Typed then begin
            P.NoCtl.SetValue('N1');
            Log.Take();
        end;
        case Ctl of
            'Var':
                P.VarCtl.SetValue(NewValue);
            'Rec':
                P.RecCtl.SetValue(NewValue);
            'Ro':
                P.RoCtl.SetValue(NewValue);
        end;
        Observer.Observe('set', Log.Take());
        Observer.Observe('shows', P.VarCtl.Value() + '/' + P.RecCtl.Value() + '/' + P.NoCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('stored', Stored() + ':' + Log.Take());
    end;

    local procedure ReadWorksheet(Typed: Boolean)
    var
        P: TestPage "TP HdrSet Worksheet";
    begin
        P.OpenEdit();
        P.New();
        if Typed then
            P.NoCtl.SetValue('N1');
        Observer.Observe('shows', P.VarCtl.Value() + '/' + P.RecCtl.Value() + ':' + Log.Take());
        P.Close();
    end;

    [Test]
    procedure List_Rows_Typed_Var_Same()
    begin
        Initialize(true, false);
        CellList(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Var_Other()
    begin
        Initialize(true, false);
        CellList(true, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:25;');
        Observer.Expect('shows', '25.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Var_MovedToOld()
    begin
        Initialize(true, true);
        CellList(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/11.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Var_MovedToEleven()
    begin
        Initialize(true, true);
        CellList(true, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:11;');
        Observer.Expect('shows', '11.00/11.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Rec_Same()
    begin
        Initialize(true, false);
        CellList(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Rec_Other()
    begin
        Initialize(true, false);
        CellList(true, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:25;');
        Observer.Expect('shows', '10.00/25.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Rec_MovedToOld()
    begin
        Initialize(true, true);
        CellList(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '11.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Rec_MovedToEleven()
    begin
        Initialize(true, true);
        CellList(true, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:11;');
        Observer.Expect('shows', '11.00/11.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Var_Same()
    begin
        Initialize(true, false);
        CellList(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Var_Other()
    begin
        Initialize(true, false);
        CellList(false, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:25;');
        Observer.Expect('shows', '25.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Var_MovedToOld()
    begin
        Initialize(true, true);
        CellList(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/11.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Var_MovedToEleven()
    begin
        Initialize(true, true);
        CellList(false, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:11;');
        Observer.Expect('shows', '11.00/11.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Rec_Same()
    begin
        Initialize(true, false);
        CellList(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Rec_Other()
    begin
        Initialize(true, false);
        CellList(false, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:25;');
        Observer.Expect('shows', '10.00/25.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Rec_MovedToOld()
    begin
        Initialize(true, true);
        CellList(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '11.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Rec_MovedToEleven()
    begin
        Initialize(true, true);
        CellList(false, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:11;');
        Observer.Expect('shows', '11.00/11.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Var_Same()
    begin
        Initialize(false, false);
        CellList(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Var_Other()
    begin
        Initialize(false, false);
        CellList(true, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:25;');
        Observer.Expect('shows', '25.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Var_MovedToOld()
    begin
        Initialize(false, true);
        CellList(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Var_MovedToEleven()
    begin
        Initialize(false, true);
        CellList(true, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:11;');
        Observer.Expect('shows', '11.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Var_MovedToLive()
    begin
        Initialize(false, true);
        CellList(true, 'Var', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:13;');
        Observer.Expect('shows', '13.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Rec_Same()
    begin
        Initialize(false, false);
        CellList(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Rec_Other()
    begin
        Initialize(false, false);
        CellList(true, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:25;');
        Observer.Expect('shows', '10.00/25.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Rec_MovedToOld()
    begin
        Initialize(false, true);
        CellList(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '13.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Rec_MovedToEleven()
    begin
        Initialize(false, true);
        CellList(true, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:11;');
        Observer.Expect('shows', '13.00/11.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Typed_Rec_MovedToLive()
    begin
        Initialize(false, true);
        CellList(true, 'Rec', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:13;');
        Observer.Expect('shows', '13.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Var_Same()
    begin
        Initialize(false, false);
        CellList(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Var_Other()
    begin
        Initialize(false, false);
        CellList(false, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:25;');
        Observer.Expect('shows', '25.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Var_MovedToOld()
    begin
        Initialize(false, true);
        CellList(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Var_MovedToEleven()
    begin
        Initialize(false, true);
        CellList(false, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:11;');
        Observer.Expect('shows', '11.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Var_MovedToLive()
    begin
        Initialize(false, true);
        CellList(false, 'Var', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:13;');
        Observer.Expect('shows', '13.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Rec_Same()
    begin
        Initialize(false, false);
        CellList(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Rec_Other()
    begin
        Initialize(false, false);
        CellList(false, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:25;');
        Observer.Expect('shows', '10.00/25.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Rec_MovedToOld()
    begin
        Initialize(false, true);
        CellList(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '13.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Rec_MovedToEleven()
    begin
        Initialize(false, true);
        CellList(false, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:11;');
        Observer.Expect('shows', '13.00/11.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Empty_Plain_Rec_MovedToLive()
    begin
        Initialize(false, true);
        CellList(false, 'Rec', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:13;');
        Observer.Expect('shows', '13.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_Read_Moved()
    begin
        Initialize(true, true);
        ReadList(true);
        Observer.Expect('shows', '11.00/11.00:O;R:A1;R:A2;R:A1;R:A1;C:A1;W;C:;');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Plain_Read_Moved()
    begin
        Initialize(true, true);
        ReadList(false);
        Observer.Expect('shows', '11.00/11.00:O;R:A1;R:A2;R:A1;R:A1;C:A1;W;C:;');
        Observer.Verify();
    end;

    [Test]
    procedure List_Rows_Typed_NotEditable_Other()
    begin
        Initialize(true, false);
        CellList(true, 'Ro', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VO:25;');
        Observer.Expect('shows', '10.00/25.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Var_Same()
    begin
        Initialize(true, false);
        CellWorksheet(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Var_Other()
    begin
        Initialize(true, false);
        CellWorksheet(true, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:25;');
        Observer.Expect('shows', '25.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Var_MovedToOld()
    begin
        Initialize(true, true);
        CellWorksheet(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/11.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Var_MovedToEleven()
    begin
        Initialize(true, true);
        CellWorksheet(true, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:11;');
        Observer.Expect('shows', '11.00/11.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Rec_Same()
    begin
        Initialize(true, false);
        CellWorksheet(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Rec_Other()
    begin
        Initialize(true, false);
        CellWorksheet(true, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:25;');
        Observer.Expect('shows', '10.00/25.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Rec_MovedToOld()
    begin
        Initialize(true, true);
        CellWorksheet(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '11.00/10.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Rec_MovedToEleven()
    begin
        Initialize(true, true);
        CellWorksheet(true, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:11;');
        Observer.Expect('shows', '11.00/11.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Var_Same()
    begin
        Initialize(true, false);
        CellWorksheet(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Var_Other()
    begin
        Initialize(true, false);
        CellWorksheet(false, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:25;');
        Observer.Expect('shows', '25.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Var_MovedToOld()
    begin
        Initialize(true, true);
        CellWorksheet(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/11.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Var_MovedToEleven()
    begin
        Initialize(true, true);
        CellWorksheet(false, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:11;');
        Observer.Expect('shows', '11.00/11.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Rec_Same()
    begin
        Initialize(true, false);
        CellWorksheet(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Rec_Other()
    begin
        Initialize(true, false);
        CellWorksheet(false, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:25;');
        Observer.Expect('shows', '10.00/25.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Rec_MovedToOld()
    begin
        Initialize(true, true);
        CellWorksheet(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '11.00/10.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Rec_MovedToEleven()
    begin
        Initialize(true, true);
        CellWorksheet(false, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:11;');
        Observer.Expect('shows', '11.00/11.00/:');
        Observer.Expect('stored', 'A1,A2,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Var_Same()
    begin
        Initialize(false, false);
        CellWorksheet(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Var_Other()
    begin
        Initialize(false, false);
        CellWorksheet(true, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:25;');
        Observer.Expect('shows', '25.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Var_MovedToOld()
    begin
        Initialize(false, true);
        CellWorksheet(true, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:10;');
        Observer.Expect('shows', '10.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Var_MovedToEleven()
    begin
        Initialize(false, true);
        CellWorksheet(true, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:11;');
        Observer.Expect('shows', '11.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Var_MovedToLive()
    begin
        Initialize(false, true);
        CellWorksheet(true, 'Var', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VV:13;');
        Observer.Expect('shows', '13.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Rec_Same()
    begin
        Initialize(false, false);
        CellWorksheet(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '10.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Rec_Other()
    begin
        Initialize(false, false);
        CellWorksheet(true, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:25;');
        Observer.Expect('shows', '10.00/25.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Rec_MovedToOld()
    begin
        Initialize(false, true);
        CellWorksheet(true, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:10;');
        Observer.Expect('shows', '13.00/10.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Rec_MovedToEleven()
    begin
        Initialize(false, true);
        CellWorksheet(true, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:11;');
        Observer.Expect('shows', '13.00/11.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Typed_Rec_MovedToLive()
    begin
        Initialize(false, true);
        CellWorksheet(true, 'Rec', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VR:13;');
        Observer.Expect('shows', '13.00/13.00/N1:');
        Observer.Expect('stored', 'N1,:');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Var_Same()
    begin
        Initialize(false, false);
        CellWorksheet(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Var_Other()
    begin
        Initialize(false, false);
        CellWorksheet(false, 'Var', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:25;');
        Observer.Expect('shows', '25.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Var_MovedToOld()
    begin
        Initialize(false, true);
        CellWorksheet(false, 'Var', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:10;');
        Observer.Expect('shows', '10.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Var_MovedToEleven()
    begin
        Initialize(false, true);
        CellWorksheet(false, 'Var', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:11;');
        Observer.Expect('shows', '11.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Var_MovedToLive()
    begin
        Initialize(false, true);
        CellWorksheet(false, 'Var', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VV:13;');
        Observer.Expect('shows', '13.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Rec_Same()
    begin
        Initialize(false, false);
        CellWorksheet(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '10.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Rec_Other()
    begin
        Initialize(false, false);
        CellWorksheet(false, 'Rec', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:25;');
        Observer.Expect('shows', '10.00/25.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Rec_MovedToOld()
    begin
        Initialize(false, true);
        CellWorksheet(false, 'Rec', 10);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:10;');
        Observer.Expect('shows', '13.00/10.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Rec_MovedToEleven()
    begin
        Initialize(false, true);
        CellWorksheet(false, 'Rec', 11);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:11;');
        Observer.Expect('shows', '13.00/11.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Empty_Plain_Rec_MovedToLive()
    begin
        Initialize(false, true);
        CellWorksheet(false, 'Rec', 13);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'VR:13;');
        Observer.Expect('shows', '13.00/13.00/:');
        Observer.Expect('stored', ':');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_Read_Moved()
    begin
        Initialize(true, true);
        ReadWorksheet(true);
        Observer.Expect('shows', '11.00/11.00:O;R:A1;R:A2;R:A1;R:A1;C:A1;W;C:;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Plain_Read_Moved()
    begin
        Initialize(true, true);
        ReadWorksheet(false);
        Observer.Expect('shows', '11.00/11.00:O;R:A1;R:A2;R:A1;R:A1;C:A1;W;C:;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Rows_Typed_NotEditable_Other()
    begin
        Initialize(true, false);
        CellWorksheet(true, 'Ro', 25);
        Observer.Expect('new', 'W;C:;');
        Observer.Expect('set', 'I:N1;VO:25;');
        Observer.Expect('shows', '10.00/25.00/N1:');
        Observer.Expect('stored', 'A1,A2,N1,:');
        Observer.Verify();
    end;
}
