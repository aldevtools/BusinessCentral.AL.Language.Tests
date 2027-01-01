// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecNestedInsertObjects.al (89151-89155)
// Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of a table extension (OnBeforeInsert, OnInsert,
//   OnAfterInsert, OnBeforeDelete, OnDelete, OnAfterDelete) and in the table's own OnInsert and OnDelete when one of these triggers
//   runs another statement on a second variable of the SAME table: Insert(true) after Init, after := Rec, after Get of another row,
//   Insert(false) as contrast, Delete(true) after Get and after Init with a key. The act runs once, either in the procedure the trigger
//   calls or one procedure deeper. The outer statement is Insert(true) after Init, Insert(true) after Get and a key change, Delete(true)
//   after Get, Delete(true) after Init with a key. Every trigger logs Rec and xRec before and after the nested act; the log line
//   starts with d0 outside and d1 inside the nested act (the nested run of the triggers).
// Facts: in all 192 cells xRec equals Rec in every trigger line, outside and inside the nested act. Inside the nested act (lines d1) the
//   triggers run for the second variable and xRec is that variable's buffer as it was at its Insert(true) or Delete(true) call (IN/inner,
//   or OLD2/stored2 after Get or Init and a key). After the nested act returns, Rec and xRec of the outer trigger and of every later outer
//   trigger still hold the outer buffer at the outer call (NEW/buf, OLD/buf): the nested statement does not change them. The same in the
//   table's own OnInsert and OnDelete as host of the act, for the act one procedure deeper, and for the nested Delete(true). A nested
//   Insert(false) runs no triggers (8 lines instead of 16). Row OLD/stored and OLD2/stored2 exist before every test.
//   In the 32 cells with a nested Insert(false) the row IN is stored with V = inner after the outer statement (observed as 'stored IN'): the
//   nested act ran although it leaves no trace in the log.
//   Measured in a standalone app and the same on BC 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29

codeunit 89156 "LT XRN Nested Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRN Log";
        Setup: Codeunit "LT XRN Setup";

    local procedure Start()
    var
        Row: Record "LT XRN Row";
    begin
        Row.DeleteAll();
        Row.K := 'OLD';
        Row.V := 'stored';
        Row.Insert(false);
        Row.K := 'OLD2';
        Row.V := 'stored2';
        Row.Insert(false);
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

    // The nested Insert(false) leaves no trace in the log: the stored row IN shows that the act ran.
    local procedure ObserveStoredIn(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT XRN Row";
    begin
        if Row.Get('IN') then
            Observer.Observe('stored IN', Row.V)
        else
            Observer.Observe('stored IN', 'none');
    end;

    local procedure Outer(Which: Integer)
    var
        T: Record "LT XRN Row";
    begin
        case Which of
            11: begin T.Init(); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
            12: begin T.Get('OLD'); T.K := 'NEW'; T.V := 'buf'; T.Insert(true); end;
            21: begin T.Init(); T.K := 'OLD'; T.V := 'buf'; T.Delete(true); end;
            22: begin T.Get('OLD'); T.V := 'buf'; T.Delete(true); end;
        end;
    end;

    [Test]
    procedure TO_In_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 1);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 1);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 2);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 2);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 3);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 3);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 4);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 4);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 5);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 5);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 6);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_In_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 6);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 11);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 11);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 12);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 12);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 13);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 13);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 14);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 14);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 15);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 15);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 16);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TO_CU_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TO', 16);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 1);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 2);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 2);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 3);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 3);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 4);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 4);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 5);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 5);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 6);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_In_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 6);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 11);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 11);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 12);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 12);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 13);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 13);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 14);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 14);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 15);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 15);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 16);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBI_CU_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBI', 16);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l11', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l12', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l13', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 1);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 2);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 2);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 3);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 3);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 4);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 4);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 5);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 5);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 6);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_In_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 6);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 11);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 11);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 12);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 12);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 13);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 13);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 14);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 14);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 15);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 15);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 16);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EI_CU_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EI', 16);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l15', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 1);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 2);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 2);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 3);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 3);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 4);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 4);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 5);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 5);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 6);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_In_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 6);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_Init_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 11);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_Init_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 11);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_CopyRec_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 12);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_CopyRec_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 12);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_GetIns_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 13);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_GetIns_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 13);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_InsFalse_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 14);
        Outer(11);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_InsFalse_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 14);
        Outer(12);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_GetDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 15);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_GetDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 15);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_InitDel_O11()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 16);
        Outer(11);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAI_CU_InitDel_O12()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAI', 16);
        Outer(12);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l3', 'd0 T.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l4', 'd0 T.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l5', 'd0 E.OnInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l6', 'd0 E.OnInsert after R=NEW/buf X=NEW/buf');
        Observer.Expect('l7', 'd0 E.OnAfterInsert R=NEW/buf X=NEW/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterInsert after R=NEW/buf X=NEW/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 1);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 1);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 2);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 2);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 3);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 4);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 4);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 5);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 5);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 6);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_In_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 6);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 11);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 11);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 12);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 12);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 13);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 13);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 14);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 14);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 15);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 15);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 16);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure TD_CU_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('TD', 16);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 1);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 1);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 2);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 2);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 3);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 4);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 4);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 5);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 5);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 6);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_In_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 6);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 11);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 11);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 12);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 12);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 13);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 13);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l3', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l4', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l5', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l6', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 14);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 14);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 15);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 15);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 16);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EBD_CU_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EBD', 16);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l3', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l4', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l5', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l6', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l11', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l12', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l13', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 1);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 1);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 2);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 2);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 3);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 4);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 4);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 5);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 5);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 6);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_In_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 6);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 11);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 11);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 12);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 12);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 13);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 13);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l7', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l8', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 14);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 14);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 15);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 15);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 16);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure ED_CU_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('ED', 16);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l7', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l8', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l15', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 1);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 1);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 2);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 2);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 3);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 4);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 4);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 5);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 5);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 6);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_In_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 6);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_Init_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 11);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_Init_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 11);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_CopyRec_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 12);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_CopyRec_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 12);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_GetIns_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 13);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_GetIns_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 13);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeInsert R=IN/inner X=IN/inner');
        Observer.Expect('l9', 'd1 E.OnBeforeInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l10', 'd1 T.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l11', 'd1 T.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l12', 'd1 E.OnInsert R=IN/inner X=IN/inner');
        Observer.Expect('l13', 'd1 E.OnInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l14', 'd1 E.OnAfterInsert R=IN/inner X=IN/inner');
        Observer.Expect('l15', 'd1 E.OnAfterInsert after R=IN/inner X=IN/inner');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_InsFalse_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 14);
        Outer(21);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_InsFalse_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 14);
        Outer(22);
        ObserveLog(Observer);
        ObserveStoredIn(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('stored IN', 'inner');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_GetDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 15);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_GetDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 15);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/stored2 X=OLD2/stored2');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_InitDel_O21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 16);
        Outer(21);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;

    [Test]
    procedure EAD_CU_InitDel_O22()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Setup.Arm('EAD', 16);
        Outer(22);
        ObserveLog(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'd0 E.OnBeforeDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l2', 'd0 E.OnBeforeDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l3', 'd0 T.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l4', 'd0 T.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l5', 'd0 E.OnDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l6', 'd0 E.OnDelete after R=OLD/buf X=OLD/buf');
        Observer.Expect('l7', 'd0 E.OnAfterDelete R=OLD/buf X=OLD/buf');
        Observer.Expect('l8', 'd1 E.OnBeforeDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l9', 'd1 E.OnBeforeDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l10', 'd1 T.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l11', 'd1 T.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l12', 'd1 E.OnDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l13', 'd1 E.OnDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l14', 'd1 E.OnAfterDelete R=OLD2/ X=OLD2/');
        Observer.Expect('l15', 'd1 E.OnAfterDelete after R=OLD2/ X=OLD2/');
        Observer.Expect('l16', 'd0 E.OnAfterDelete after R=OLD/buf X=OLD/buf');
        Observer.Verify();
    end;
}
