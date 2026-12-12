// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A "XA XSM Log" (54104); the Location extensions of XApp B, XApp C, XApp D and the main app
//   ("LT XSM Location Ext", XRecMsTablesObjects.al); own pages in XRecPageCallerObjects.al (54230-54235)
// Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of a table extension when a page is the caller. Table: Location, extended by
//   XApp B (all six triggers), XApp D (OnBeforeInsert), XApp C (OnAfterInsert, OnAfterDelete) and the main app (all six), so both the
//   cross-app and the own-app extension are measured. Callers: Rec.Insert(true) and Rec.Delete(true) in a test (ties the cells to
//   XRecMsTablesTests.al), TestPage OpenNew with SetValue of the key, of the key and a field, of the field before the key and with Close,
//   a card whose OnNewRecord sets a field, Microsoft's own "Location Card", a list with New() after First(), after Last() and after
//   GoToKey on a filtered view, a card whose OnInsertRecord changes Rec and one that calls Rec.Insert(true) itself, an action of a card
//   that inserts another row with Rec.Insert(true), and the page action DeleteTrue (Rec.Delete(true)) of a card and of a list, with and
//   without a field edited before the action. Line format: see XRecMsTablesTests.al (r= Rec, x= xRec in a local procedure, f= Format(xRec) = Format(Rec),
//   rp= xRec in a table extension procedure); PAGE.NR (Rec) and PAGE.IR (Rec, xRec) lines are the page triggers.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values; every trigger line of the extensions of XApp B, C, D and the main app shows the same r and x, so
//   the cross-app and the own-app extension behave alike):
//   - Rec.Insert(true) and Rec.Delete(true) in a test: xRec equals Rec as the caller passed it (f=Yes), as in XRecMsTablesTests.al.
//   - Insert through a card (TestPage.OpenNew): the page inserts the row when the next field is edited, or at Close() when nothing follows (see the n_ cells below). xRec in every insert trigger is the blank new
//     record (no Code, no Name; f=No), not Rec and not the row the page showed before. A Name typed after the key is saved by a later modify
//     (stored PAGE), so the insert triggers see Rec without a Name. A Name typed before the key is in Rec (r shows PAGE) and xRec stays blank.
//     The same on Microsoft's "Location Card".
//   - A card whose OnNewRecord sets Name to DEF: xRec in the extension triggers has Name DEF and no Code (the new record after OnNewRecord, before the key).
//   - A card whose OnInsertRecord sets Name to TRIG and lets the page insert: xRec in the extension triggers is blank (no Name), Rec has TRIG; the
//     page trigger itself sees xRec blank.
//   - A card whose OnInsertRecord calls Rec.Insert(true) and exits false: the extension triggers see xRec equal to Rec (f=Yes), as for a direct call.
//   - Insert through a list (New(), then SetValue of Code and Name): xRec is the row the cursor was on when New() was called (XPC1 after GoToKey,
//     XPC1 after First() and XPC3 after Last() on a view filtered to XPC*), with its Name; Rec is the new row with Code only (f=No).
//   - An action of a card opened with OpenEdit that calls Rec.Init, sets another key and calls Rec.Insert(true): xRec equals Rec (f=Yes).
//   - Delete through the action DeleteTrue of a card or a list (Rec.Delete(true)): xRec equals Rec in OnBeforeDelete, OnDelete and OnAfterDelete
//     (f=Yes), including a Name that was edited on the page before the action (EDITED in both Rec and xRec). The row is gone afterwards.
//   - Order and set of triggers as in XRecMsTablesTests.al: insert B, D, M OnBefore; B, M OnInsert; B, C, M OnAfter; delete B, M OnBefore; B, M OnDelete; B, C, M OnAfter.
//   - When the page inserts (n_ lines count the log lines after each step; TestPage sets no insert at SetValue of the key itself, the insert comes
//     at the next step): a card without DelayedInsert inserts at the next field edit or at New(); a card with DelayedInsert = true ("LT XPC Card
//     Delayed") inserts at Close(), at an action (Noop, which does nothing to Rec) and at New(), 8 trigger lines each time. xRec is the blank new
//     record (f=No) in every one of these, as for the immediate insert. With DelayedInsert a Name typed after the key is already in Rec when the
//     insert runs (r shows PAGE) and stored is XPC1|PAGE.
//   - Key set by the page (OnNewRecord sets Code to XPC1, "LT XPC Card OnNew Key"), no DelayedInsert: OpenNew, Close and an action insert nothing
//     (0 lines, no row); a Name typed inserts at that edit, Rec has the key and no Name yet, xRec equals Rec (XPC1, f=Yes), Name is stored later (PAGE).
//     With DelayedInsert = true ("LT XPC Card Del OnNew Key"): OpenNew, Close and an action insert nothing; Name typed then Close inserts at Close
//     with Rec = XPC1|PAGE and xRec = XPC1| (the new record after OnNewRecord, f=No).
//   - Microsoft's "Location Card" (no DelayedInsert): key typed, then New(): inserts at New(), xRec blank.
// Not measured: a TestPage cannot call the built-in delete of a page (no OnDeleteRecord run); Modify and Rename (other probes); RecordRef
//   and reports as caller; a list opened on an empty table (data of the test database); an action that sets the key and inserts on a card
//   opened with OpenNew (the action ran nothing and stored no row on BC 28.5, not explained).
// BC versions: 27, 28, 29

codeunit 54236 "LT XPC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XSM Log";

    local procedure Start()
    var
        Loc: Record Location;
    begin
        Loc.SetFilter(Code, 'XPC*|XPB');
        Loc.DeleteAll(false);
        Log.Reset();
    end;

    local procedure SeedRow(CodeValue: Code[10]; NameValue: Text[100])
    var
        Loc: Record Location;
    begin
        Loc.Init();
        Loc.Code := CodeValue;
        Loc.Name := NameValue;
        Loc.Insert(false);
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

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer"; CodeValue: Code[10])
    var
        Loc: Record Location;
    begin
        if Loc.Get(CodeValue) then
            Observer.Observe('stored', Loc.Code + '|' + Loc.Name)
        else
            Observer.Observe('stored', 'none');
    end;

    [Test]
    procedure Direct_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Location;
    begin
        Start();
        R.Init();
        R.Code := 'XPC1';
        R.Validate(R.Name, 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'XPC1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Location;
    begin
        Start();
        SeedRow('XPC1', 'CALLER');
        R.Get('XPC1');
        R.Delete(true);
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_CodeAndName()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_CodeOnly()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_NameThenCode()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        Start();
        Card.OpenNew();
        Card.Name.SetValue('PAGE');
        Card.Code.SetValue('XPC1');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardDef_OpenNew_OnNewRecord()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Def";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'PAGE.NR r=|');
        Observer.Expect('l2', 'B.LO.BI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l3', 'D.LO.BI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l4', 'M.LO.BI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l5', 'B.LO.I r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l6', 'M.LO.I r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l7', 'B.LO.AI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l8', 'C.LO.AI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l9', 'M.LO.AI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('stored', 'XPC1|DEF');
        Observer.Verify();
    end;

    [Test]
    procedure StdLocationCard_OpenNew_CodeAndName()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "Location Card";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardTrig_OpenNew_OnInsertRecord_Modifies()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Trig";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'PAGE.IR r=XPC1| x=|');
        Observer.Expect('l2', 'B.LO.BI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'D.LO.BI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'M.LO.BI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'B.LO.I r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.I r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.AI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'C.LO.AI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'M.LO.AI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardSelf_OpenNew_OnInsertRecord_InsertsItself()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Self";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'PAGE.IR r=XPC1| x=|');
        Observer.Expect('l2', 'B.LO.BI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l3', 'D.LO.BI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l4', 'M.LO.BI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l5', 'B.LO.I r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l6', 'M.LO.I r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l7', 'B.LO.AI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l8', 'C.LO.AI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l9', 'M.LO.AI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure List_New_AfterGoToKey()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        Start();
        SeedRow('XPC1', 'ONE');
        List.OpenEdit();
        List.GoToKey('XPC1');
        List.New();
        List.Code.SetValue('XPC2');
        List.Name.SetValue('PAGE');
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC2');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('stored', 'XPC2|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure List_New_AfterFirst_Filtered()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        Start();
        SeedRow('XPC1', 'ONE');
        SeedRow('XPC3', 'THREE');
        List.OpenEdit();
        List.Filter.SetFilter(Code, 'XPC*');
        Observer.Observe('first', Format(List.First()) + ' ' + List.Code.Value());
        List.New();
        List.Code.SetValue('XPC2');
        List.Name.SetValue('PAGE');
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC2');
        Observer.Expect('first', 'Yes XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('stored', 'XPC2|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure List_New_AfterLast_Filtered()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        Start();
        SeedRow('XPC1', 'ONE');
        SeedRow('XPC3', 'THREE');
        List.OpenEdit();
        List.Filter.SetFilter(Code, 'XPC*');
        Observer.Observe('last', Format(List.Last()) + ' ' + List.Code.Value());
        List.New();
        List.Code.SetValue('XPC2');
        List.Name.SetValue('PAGE');
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC2');
        Observer.Expect('last', 'Yes XPC3');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('stored', 'XPC2|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenEdit_InsertOtherRowAction()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Act";
    begin
        Start();
        SeedRow('XPC1', 'SEEDED');
        Card.OpenEdit();
        Card.GoToKey('XPC1');
        Card.InsertWithCode.Invoke();
        Observer.Observe('after_action', Card.Code.Value() + '|' + Card.Name.Value());
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPB');
        Observer.Expect('after_action', 'XPB|ACT');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('stored', 'XPB|ACT');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Delete_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        Start();
        SeedRow('XPC1', 'CALLER');
        Card.OpenEdit();
        Card.GoToKey('XPC1');
        Card.DeleteTrue.Invoke();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Delete_Action_AfterEdit()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        Start();
        SeedRow('XPC1', 'CALLER');
        Card.OpenEdit();
        Card.GoToKey('XPC1');
        Card.Name.SetValue('EDITED');
        Log.Reset();
        Card.DeleteTrue.Invoke();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure List_Delete_Action()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        Start();
        SeedRow('XPC1', 'CALLER');
        List.OpenEdit();
        List.GoToKey('XPC1');
        List.DeleteTrue.Invoke();
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure List_Delete_Action_AfterEdit()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        Start();
        SeedRow('XPC1', 'CALLER');
        List.OpenEdit();
        List.GoToKey('XPC1');
        List.Name.SetValue('EDITED');
        Log.Reset();
        List.DeleteTrue.Invoke();
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_Key_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_KeyName_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Observer.Observe('n_after_name', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_name', '0');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_Key_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.Noop.Invoke();
        Observer.Observe('n_after_action', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_action', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_Key_New()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.New();
        Observer.Observe('n_after_new', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_new', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_Key_New()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.New();
        Observer.Observe('n_after_new', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_new', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure CardOnNewKey_OpenNew_Name()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card OnNew Key";
    begin
        Start();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Name.SetValue('PAGE');
        Observer.Observe('n_after_name', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_name', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardOnNewKey_OpenNew_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card OnNew Key";
    begin
        Start();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardOnNewKey_OpenNew_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card OnNew Key";
    begin
        Start();
        Card.OpenNew();
        Card.Noop.Invoke();
        Observer.Observe('n_after_action', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_action', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardDelOnNewKey_OpenNew_Name_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Del OnNew Key";
    begin
        Start();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Name.SetValue('PAGE');
        Observer.Observe('n_after_name', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_name', '0');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardDelOnNewKey_OpenNew_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Del OnNew Key";
    begin
        Start();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardDelOnNewKey_OpenNew_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Del OnNew Key";
    begin
        Start();
        Card.OpenNew();
        Card.Noop.Invoke();
        Observer.Observe('n_after_action', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_action', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure StdLocationCard_OpenNew_Key_New()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "Location Card";
    begin
        Start();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.New();
        Observer.Observe('n_after_new', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_new', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;
}
