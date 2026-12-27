// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecInsDelFramesObjects.al (76780-76792)
// Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of a table extension (OnBeforeInsert, OnInsert,
//   OnAfterInsert, OnBeforeDelete, OnDelete, OnAfterDelete) and in the table's own OnInsert and OnDelete, when the Insert(true),
//   Delete(true) or DeleteAll(true) call is not made by the test method but inside another frame:
//   TM  the test method itself (contrast, the shape XRecInsDelTests.al pins);
//   OV  a field OnValidate trigger of another table; OVC a plain codeunit procedure that this OnValidate calls;
//   HI  OnInsert of another table (Insert(true)); HM OnModify of another table (Modify(true));
//   ECU a subscriber of a codeunit integration event; ETB a subscriber of an integration event published by a table;
//   EDB a subscriber of OnAfterInsertEvent of another table; EMB a manually bound subscriber (EventSubscriberInstance = Manual);
//   HC  a ConfirmHandler; HMS a MessageHandler; HMP a ModalPageHandler (Page.RunModal);
//   POP OnOpenPage of a card page opened through a TestPage; PAC an action OnAction invoked through a TestPage.
//   The act runs on local variables of the frame. Record origins before the call (stored row OLD/stored, source rows NEW/src and
//   OLD/src): Init and assigns; Get of a row, then assigns; FindFirst, then assigns; := from a record that came from Get, then
//   assigns; TransferFields from a source table row. DeleteAll(true) with a key filter on a fresh variable and after Get and an assign.
//   Each trigger logs Rec and xRec as K/V (key and a non-key field).
// Facts: the frame makes no difference. In all 14 frames, in every extension trigger and in the table's own OnInsert/OnDelete, xRec
//   equals Rec and holds the record as it was at the Insert(true) or Delete(true) call: the caller's buffer (NEW/buf after Init, Get,
//   FindFirst or := with assigns; NEW/src or OLD/src after TransferFields; OLD/buf on Delete after Init, Get, FindFirst or :=), not
//   the stored row. DeleteAll(true) gives Rec = xRec = the row as stored (OLD/stored), also when the variable was loaded by Get and
//   its field assigned before. Order: extension OnBefore, table trigger, extension trigger, extension OnAfter.
//   Measured in a standalone app and the same on BC 27.5, 28.5 and 29.0.
// Not measured: a frame that hands the record to the act by var parameter (the act always uses the frame's own variables); a table
//   extension in another app; Codeunit.Run, TryFunction and report frames; Modify and Rename triggers in these frames.
// BC versions: 27, 28, 29

codeunit 76792 "LT XRF Frames Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRF Log";
        Setup: Codeunit "LT XRF Setup";

    // Every test: one stored row OLD/stored in the target table, source rows NEW/src and OLD/src, an empty log.
    local procedure Start()
    var
        Row: Record "LT XRF Row";
        Src: Record "LT XRF Src";
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
    begin
        Row.DeleteAll();
        Src.DeleteAll();
        Host.DeleteAll();
        Host2.DeleteAll();
        Row.K := 'OLD';
        Row.V := 'stored';
        Row.Insert(false);
        Src.K := 'NEW';
        Src.V := 'src';
        Src.Insert(false);
        Src.K := 'OLD';
        Src.V := 'src';
        Src.Insert(false);
        Log.Reset();
        Setup.Arm('', 0);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Insert(true) after Init and assigns.
    [Test]
    procedure TM_InsInit_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 11);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure TM_InsGet_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 12);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure TM_InsFindFirst_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 13);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure TM_InsAssign_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 14);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure TM_InsTransfer_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 15);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure TM_DelInit_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 21);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Delete(true) after Get, field assigned.
    [Test]
    procedure TM_DelGet_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 22);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure TM_DelFindFirst_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 23);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure TM_DelAssign_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 24);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure TM_DelTransfer_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 25);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure TM_DelAllInit_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 31);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: the test method itself (contrast, already pinned in XRecInsDelTests.al). Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure TM_DelAllGet_Xrec()
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TM', 32);
        if Setup.Take('TM') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Observer.Observe('taken', Format(not Setup.Take('TM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Insert(true) after Init and assigns.
    [Test]
    procedure OV_InsInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 11);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure OV_InsGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 12);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure OV_InsFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 13);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure OV_InsAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 14);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure OV_InsTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 15);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure OV_DelInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 21);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Delete(true) after Get, field assigned.
    [Test]
    procedure OV_DelGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 22);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure OV_DelFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 23);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure OV_DelAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 24);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure OV_DelTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 25);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure OV_DelAllInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 31);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a field OnValidate trigger of another table. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure OV_DelAllGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OV', 32);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OV')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Insert(true) after Init and assigns.
    [Test]
    procedure OVC_InsInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 11);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure OVC_InsGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 12);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure OVC_InsFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 13);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure OVC_InsAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 14);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure OVC_InsTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 15);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure OVC_DelInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 21);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Delete(true) after Get, field assigned.
    [Test]
    procedure OVC_DelGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 22);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure OVC_DelFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 23);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure OVC_DelAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 24);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure OVC_DelTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 25);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure OVC_DelAllInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 31);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a codeunit procedure called from a field OnValidate trigger of another table. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure OVC_DelAllGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('OVC', 32);
        Host.K := 'H'; Host.Validate(Go, 1);
        Observer.Observe('taken', Format(not Setup.Take('OVC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Insert(true) after Init and assigns.
    [Test]
    procedure HI_InsInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 11);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure HI_InsGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 12);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure HI_InsFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 13);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure HI_InsAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 14);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure HI_InsTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 15);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure HI_DelInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 21);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Delete(true) after Get, field assigned.
    [Test]
    procedure HI_DelGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 22);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure HI_DelFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 23);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure HI_DelAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 24);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure HI_DelTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 25);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure HI_DelAllInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 31);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: OnInsert of another table (Insert(true)). Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure HI_DelAllGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HI', 32);
        Host.Init(); Host.K := 'H'; Host.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('HI')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Insert(true) after Init and assigns.
    [Test]
    procedure HM_InsInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 11);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure HM_InsGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 12);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure HM_InsFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 13);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure HM_InsAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 14);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure HM_InsTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 15);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure HM_DelInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 21);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Delete(true) after Get, field assigned.
    [Test]
    procedure HM_DelGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 22);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure HM_DelFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 23);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure HM_DelAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 24);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure HM_DelTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 25);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure HM_DelAllInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 31);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: OnModify of another table (Modify(true)). Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure HM_DelAllGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HM', 32);
        Host.K := 'H'; Host.Insert(false); Host.Get('H'); Host.Modify(true);
        Observer.Observe('taken', Format(not Setup.Take('HM')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Insert(true) after Init and assigns.
    [Test]
    procedure ECU_InsInit_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 11);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure ECU_InsGet_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 12);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure ECU_InsFindFirst_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 13);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure ECU_InsAssign_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 14);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure ECU_InsTransfer_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 15);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure ECU_DelInit_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 21);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Delete(true) after Get, field assigned.
    [Test]
    procedure ECU_DelGet_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 22);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure ECU_DelFindFirst_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 23);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure ECU_DelAssign_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 24);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure ECU_DelTransfer_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 25);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure ECU_DelAllInit_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 31);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a subscriber of a codeunit integration event. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure ECU_DelAllGet_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ECU', 32);
        Pub.RaisePub();
        Observer.Observe('taken', Format(not Setup.Take('ECU')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Insert(true) after Init and assigns.
    [Test]
    procedure ETB_InsInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 11);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure ETB_InsGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 12);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure ETB_InsFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 13);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure ETB_InsAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 14);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure ETB_InsTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 15);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure ETB_DelInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 21);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Delete(true) after Get, field assigned.
    [Test]
    procedure ETB_DelGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 22);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure ETB_DelFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 23);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure ETB_DelAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 24);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure ETB_DelTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 25);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure ETB_DelAllInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 31);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a subscriber of a table integration event. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure ETB_DelAllGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ETB', 32);
        Host.RaiseHostEvent();
        Observer.Observe('taken', Format(not Setup.Take('ETB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Insert(true) after Init and assigns.
    [Test]
    procedure EDB_InsInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 11);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure EDB_InsGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 12);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure EDB_InsFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 13);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure EDB_InsAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 14);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure EDB_InsTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 15);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure EDB_DelInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 21);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Delete(true) after Get, field assigned.
    [Test]
    procedure EDB_DelGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 22);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure EDB_DelFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 23);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure EDB_DelAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 24);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure EDB_DelTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 25);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure EDB_DelAllInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 31);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a subscriber of OnAfterInsertEvent of another table. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure EDB_DelAllGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Host2: Record "LT XRF Host2";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EDB', 32);
        Host2.K := 'H'; Host2.Insert(true);
        Observer.Observe('taken', Format(not Setup.Take('EDB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Insert(true) after Init and assigns.
    [Test]
    procedure EMB_InsInit_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 11);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure EMB_InsGet_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 12);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure EMB_InsFindFirst_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 13);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure EMB_InsAssign_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 14);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure EMB_InsTransfer_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 15);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure EMB_DelInit_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 21);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Delete(true) after Get, field assigned.
    [Test]
    procedure EMB_DelGet_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 22);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure EMB_DelFindFirst_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 23);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure EMB_DelAssign_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 24);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure EMB_DelTransfer_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 25);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure EMB_DelAllInit_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 31);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a manually bound subscriber (EventSubscriberInstance = Manual). Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure EMB_DelAllGet_Xrec()
    var
        Pub: Codeunit "LT XRF Pub";
        Manual: Codeunit "LT XRF Manual Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EMB', 32);
        BindSubscription(Manual); Pub.RaiseManual(); UnbindSubscription(Manual);
        Observer.Observe('taken', Format(not Setup.Take('EMB')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Insert(true) after Init and assigns.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_InsInit_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 11);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_InsGet_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 12);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_InsFindFirst_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 13);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_InsAssign_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 14);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_InsTransfer_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 15);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_DelInit_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 21);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Delete(true) after Get, field assigned.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_DelGet_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 22);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_DelFindFirst_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 23);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_DelAssign_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 24);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_DelTransfer_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 25);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_DelAllInit_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 31);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a ConfirmHandler. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    [HandlerFunctions('ConfirmAct')]
    procedure HC_DelAllGet_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HC', 32);
        if Confirm('Go?') then;
        Observer.Observe('taken', Format(not Setup.Take('HC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Insert(true) after Init and assigns.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_InsInit_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 11);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_InsGet_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 12);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_InsFindFirst_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 13);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_InsAssign_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 14);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_InsTransfer_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 15);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_DelInit_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 21);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Delete(true) after Get, field assigned.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_DelGet_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 22);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_DelFindFirst_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 23);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_DelAssign_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 24);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_DelTransfer_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 25);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_DelAllInit_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 31);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a MessageHandler. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    [HandlerFunctions('MessageAct')]
    procedure HMS_DelAllGet_Xrec()
    var

        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMS', 32);
        Message('Go');
        Observer.Observe('taken', Format(not Setup.Take('HMS')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Insert(true) after Init and assigns.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_InsInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 11);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_InsGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 12);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_InsFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 13);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_InsAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 14);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_InsTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 15);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_DelInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 21);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Delete(true) after Get, field assigned.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_DelGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 22);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_DelFindFirst_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 23);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_DelAssign_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 24);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_DelTransfer_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 25);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_DelAllInit_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 31);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: a ModalPageHandler. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    [HandlerFunctions('ModalAct')]
    procedure HMP_DelAllGet_Xrec()
    var
        Host: Record "LT XRF Host";
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('HMP', 32);
        Page.RunModal(Page::"LT XRF Host Card", Host);
        Observer.Observe('taken', Format(not Setup.Take('HMP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Insert(true) after Init and assigns.
    [Test]
    procedure POP_InsInit_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 11);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure POP_InsGet_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 12);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure POP_InsFindFirst_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 13);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure POP_InsAssign_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 14);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure POP_InsTransfer_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 15);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure POP_DelInit_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 21);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Delete(true) after Get, field assigned.
    [Test]
    procedure POP_DelGet_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 22);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure POP_DelFindFirst_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 23);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure POP_DelAssign_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 24);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure POP_DelTransfer_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 25);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure POP_DelAllInit_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 31);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: OnOpenPage of a page opened through a TestPage. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure POP_DelAllGet_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('POP', 32);
        Card.OpenView(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('POP')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Insert(true) after Init and assigns.
    [Test]
    procedure PAC_InsInit_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 11);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Insert(true) after Get of another row, key and field assigned.
    [Test]
    procedure PAC_InsGet_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 12);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Insert(true) after FindFirst of another row, key and field assigned.
    [Test]
    procedure PAC_InsFindFirst_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 13);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Insert(true) after := from a record that came from Get, key and field assigned.
    [Test]
    procedure PAC_InsAssign_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 14);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Insert(true) after TransferFields from a source table row.
    [Test]
    procedure PAC_InsTransfer_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 15);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeInsert R=NEW/src X=NEW/src');
        Observer.Expect('l2', 'T.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l3', 'E.OnInsert R=NEW/src X=NEW/src');
        Observer.Expect('l4', 'E.OnAfterInsert R=NEW/src X=NEW/src');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Delete(true) after Init and assigns (key of a stored row, other field value).
    [Test]
    procedure PAC_DelInit_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 21);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Delete(true) after Get, field assigned.
    [Test]
    procedure PAC_DelGet_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 22);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Delete(true) after FindFirst, field assigned.
    [Test]
    procedure PAC_DelFindFirst_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 23);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Delete(true) after := from a record that came from Get, field assigned.
    [Test]
    procedure PAC_DelAssign_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 24);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: Delete(true) after TransferFields from a source table row with the stored key.
    [Test]
    procedure PAC_DelTransfer_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 25);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/src X=OLD/src');
        Observer.Expect('l2', 'T.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l3', 'E.OnDelete R=OLD/src X=OLD/src');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/src X=OLD/src');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: DeleteAll(true) with a key filter on a fresh variable.
    [Test]
    procedure PAC_DelAllInit_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 31);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    // Frame: an action OnAction of a page, invoked through a TestPage. Act: DeleteAll(true) with a key filter after Get and a field assign.
    [Test]
    procedure PAC_DelAllGet_Xrec()
    var
        Card: TestPage "LT XRF Host Card";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('PAC', 32);
        Card.OpenView(); Card.DoAct.Invoke(); Card.Close();
        Observer.Observe('taken', Format(not Setup.Take('PAC')));
        ObserveLog(Observer);
        Observer.Expect('taken', 'Yes');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E.OnBeforeDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l2', 'T.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l3', 'E.OnDelete R=OLD/stored X=OLD/stored');
        Observer.Expect('l4', 'E.OnAfterDelete R=OLD/stored X=OLD/stored');
        Observer.Verify();
    end;

    [ConfirmHandler]
    procedure ConfirmAct(Question: Text[1024]; var Reply: Boolean)
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
    begin
        if Setup.Take('HC') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
        Reply := true;
    end;

    [MessageHandler]
    procedure MessageAct(Msg: Text[1024])
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
    begin
        if Setup.Take('HMS') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;

    [ModalPageHandler]
    procedure ModalAct(var Card: TestPage "LT XRF Host Card")
    var
        T: Record "LT XRF Row";
        T2: Record "LT XRF Row";
        S: Record "LT XRF Src";
    begin
        if Setup.Take('HMP') then begin
            case Setup.Act() of
                11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                13: begin T.FindFirst(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                14: begin T2.Get('OLD'); T := T2; T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
                15: begin S.Get('NEW'); T.TransferFields(S); T.Insert(true); end;
                21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
                22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
                23: begin T.FindFirst(); T.V := 'buf'; T.Delete(true); end;
                24: begin T2.Get('OLD'); T := T2; T.V := 'buf'; T.Delete(true); end;
                25: begin S.Get('OLD'); T.TransferFields(S); T.Delete(true); end;
                31: begin T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
                32: begin T.Get('OLD'); T.V := 'buf'; T.SetRange(K, 'OLD'); T.DeleteAll(true); end;
            end;
        end;
    end;
}
