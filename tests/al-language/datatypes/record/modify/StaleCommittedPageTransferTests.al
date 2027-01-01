// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: the objects of StaleCommittedPageObjects.al
// local object: codeunit 59453 is the only user of the log codeunit "SWP Transfer State".
// Probe: al-runner issue 12735. A committed row A is read into a variable B, B reaches a page's Rec by one of four transfers
// (:=, Copy, TransferFields, RecordRef.SetTable) on a list page or a card page, and another variable then writes row A
// without a Commit. "_Al": AL code writes through Rec. "_Save": the test page writes a field and closes. Each expected value is
// the error code and text (or NONE) and the log BC produced on BC 29.0.
// BC versions: 27+

codeunit 59453 "SWP Transfer Tests"
{
    Subtype = Test;

    var
        State: Codeunit "SWP Transfer State";

    local procedure Start(Transfer: Integer; AlWrite: Boolean)
    begin
        State.Seed();
        State.Mode(Transfer, AlWrite);
    end;

    local procedure LogRow()
    var
        Row: Record "SWP Row";
    begin
        Row.Get('A');
        State.Add('N=' + Format(Row.N));
    end;

    local procedure ListRun(Transfer: Integer; AlWrite: Boolean)
    var
        P: TestPage "SWP List";
    begin
        Start(Transfer, AlWrite);
        asserterror
        begin
            P.OpenEdit();
            P.Go.Invoke();
            if not AlWrite then begin
                P.N.SetValue(99);
                P.Close();
            end;
            LogRow();
            Error('NONE');
        end;
        Verify(AlWrite);
    end;

    local procedure ActRun(Transfer: Integer; AlWrite: Boolean)
    var
        P: TestPage "SWP Card Action";
    begin
        Start(Transfer, AlWrite);
        asserterror
        begin
            P.OpenEdit();
            P.Go.Invoke();
            if not AlWrite then begin
                P.N.SetValue(99);
                P.Close();
            end;
            LogRow();
            Error('NONE');
        end;
        Verify(AlWrite);
    end;

    local procedure CodeRun(Transfer: Integer; AlWrite: Boolean)
    var
        P: TestPage "SWP Card Code";
    begin
        Start(Transfer, AlWrite);
        asserterror
        begin
            P.OpenEdit();
            P.Go.Invoke();
            if not AlWrite then begin
                P.N.SetValue(99);
                P.Close();
            end;
            LogRow();
            Error('NONE');
        end;
        Verify(AlWrite);
    end;

    local procedure Verify(AlWrite: Boolean)
    begin
        if AlWrite then
            State.Verify('TestWrapped:CSide ' + State.Changed() + '|transferred;')
        else
            State.Verify('NONE|transferred;N=99;');
    end;

    [Test]
    procedure List_Assign_Al()
    begin
        ListRun(1, true);
    end;

    [Test]
    procedure List_Copy_Al()
    begin
        ListRun(2, true);
    end;

    [Test]
    procedure List_TransferFields_Al()
    begin
        ListRun(3, true);
    end;

    [Test]
    procedure List_SetTable_Al()
    begin
        ListRun(4, true);
    end;

    [Test]
    procedure List_Assign_Save()
    begin
        ListRun(1, false);
    end;

    [Test]
    procedure List_Copy_Save()
    begin
        ListRun(2, false);
    end;

    [Test]
    procedure List_TransferFields_Save()
    begin
        ListRun(3, false);
    end;

    [Test]
    procedure List_SetTable_Save()
    begin
        ListRun(4, false);
    end;

    [Test]
    procedure CardAct_Assign_Al()
    begin
        ActRun(1, true);
    end;

    [Test]
    procedure CardAct_Copy_Al()
    begin
        ActRun(2, true);
    end;

    [Test]
    procedure CardAct_TransferFields_Al()
    begin
        ActRun(3, true);
    end;

    [Test]
    procedure CardAct_SetTable_Al()
    begin
        ActRun(4, true);
    end;

    [Test]
    procedure CardAct_Assign_Save()
    begin
        ActRun(1, false);
    end;

    [Test]
    procedure CardAct_Copy_Save()
    begin
        ActRun(2, false);
    end;

    [Test]
    procedure CardAct_TransferFields_Save()
    begin
        ActRun(3, false);
    end;

    [Test]
    procedure CardAct_SetTable_Save()
    begin
        ActRun(4, false);
    end;

    [Test]
    procedure CardCode_Assign_Al()
    begin
        CodeRun(1, true);
    end;

    [Test]
    procedure CardCode_Copy_Al()
    begin
        CodeRun(2, true);
    end;

    [Test]
    procedure CardCode_TransferFields_Al()
    begin
        CodeRun(3, true);
    end;

    [Test]
    procedure CardCode_SetTable_Al()
    begin
        CodeRun(4, true);
    end;

    [Test]
    procedure CardCode_Assign_Save()
    begin
        CodeRun(1, false);
    end;

    [Test]
    procedure CardCode_Copy_Save()
    begin
        CodeRun(2, false);
    end;

    [Test]
    procedure CardCode_TransferFields_Save()
    begin
        CodeRun(3, false);
    end;

    [Test]
    procedure CardCode_SetTable_Save()
    begin
        CodeRun(4, false);
    end;

    // No action and no code: the buffer reaches the page's Rec as the record the page is run with.
    [Test]
    procedure Plain_PageRunRecord_Save()
    var
        B: Record "SWP Row";
        P: TestPage "SWP Plain";
    begin
        Start(0, false);
        asserterror
        begin
            B.Get('A');
            P.Trap();
            Page.Run(Page::"SWP Plain", B);
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            LogRow();
            Error('NONE');
        end;
        State.Verify('TestWrapped ' + State.Changed() + '|');
    end;

    [Test]
    procedure Plain_SetRecord_Save()
    var
        B: Record "SWP Row";
        Pg: Page "SWP Plain";
        P: TestPage "SWP Plain";
    begin
        Start(0, false);
        asserterror
        begin
            B.Get('A');
            Pg.SetRecord(B);
            P.Trap();
            Pg.Run();
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            LogRow();
            Error('NONE');
        end;
        State.Verify('TestWrapped ' + State.Changed() + '|');
    end;
}
