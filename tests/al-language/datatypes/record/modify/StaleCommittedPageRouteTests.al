// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: the objects of StaleCommittedPageObjects.al
// local object: codeunit 59454 is the only user of the log codeunit "SWP Route State".
// Probe: al-runner issue 12735. A test page holds a committed row while another variable writes a row without a Commit, and the
// page then writes. The cells flip the order of open, write and move, the move, and one page property at a time. Each expected
// value is the error code and text (or NONE) and the log BC produced on BC 29.0.
// BC versions: 27+

codeunit 59454 "SWP Route Tests"
{
    Subtype = Test;

    var
        State: Codeunit "SWP Route State";

    local procedure Start()
    begin
        State.Seed();
        State.Reset();
    end;

    local procedure Finish()
    var
        Row: Record "SWP Row";
    begin
        Row.Get('A');
        State.Add('A=' + Format(Row.N));
        Row.Get('B');
        State.Add('B=' + Format(Row.N));
        Error('NONE');
    end;

    local procedure VerifyChanged(KeyValue: Code[10]; Log: Text)
    begin
        State.Verify('TestWrapped ' + State.Changed(KeyValue) + '|' + Log);
    end;

    [Test]
    procedure OpenEdit_Close()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('A', '');
    end;

    [Test]
    procedure OpenView_Edit_Write()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenView();
            P.Edit().Invoke();
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('A', '');
    end;

    [Test]
    procedure OpenView_Write_Edit()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenView();
            State.AWrite('A');
            P.Edit().Invoke();
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        State.Verify('NONE|A=99;B=1;');
    end;

    [Test]
    procedure Write_Before_Open()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            State.AWrite('A');
            P.OpenEdit();
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        State.Verify('NONE|A=99;B=1;');
    end;

    [Test]
    procedure GoToKey_Write_B()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            P.GoToKey('B');
            State.AWrite('B');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('B', '');
    end;

    [Test]
    procedure GoToRecord_Write_B()
    var
        P: TestPage "SWP Plain";
        Row: Record "SWP Row";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            Row.Get('B');
            P.GoToRecord(Row);
            State.AWrite('B');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('B', '');
    end;

    [Test]
    procedure Next_Write_B()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            P.Next();
            State.AWrite('B');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('B', '');
    end;

    [Test]
    procedure Write_B_GoToKey()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('B');
            P.GoToKey('B');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        State.Verify('NONE|A=1;B=99;');
    end;

    [Test]
    procedure Write_B_Next()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('B');
            P.Next();
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        State.Verify('NONE|A=1;B=99;');
    end;

    [Test]
    procedure Save_By_Next()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('A');
            P.N.SetValue(99);
            State.Add('set');
            P.Next();
            State.Add('moved');
            Finish();
        end;
        State.Verify('NONE|set;moved;A=2;B=1;');
    end;

    [Test]
    procedure Save_By_GoToKey()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('A');
            P.N.SetValue(99);
            State.Add('set');
            P.GoToKey('B');
            State.Add('moved');
            Finish();
        end;
        State.Verify('TestRowNotFound The row does not exist on the TestPage.|set;');
    end;

    [Test]
    procedure Set_Write_Close()
    var
        P: TestPage "SWP Plain";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            P.N.SetValue(99);
            State.Add('set');
            State.AWrite('A');
            P.Close();
            Finish();
        end;
        VerifyChanged('A', 'set;');
    end;

    [Test]
    procedure Property_SourceTableView()
    var
        P: TestPage "SWP Plain View";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('A', '');
    end;

    [Test]
    procedure Property_DelayedInsert()
    var
        P: TestPage "SWP Plain Delayed";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('A', '');
    end;

    [Test]
    procedure Property_PageEditable()
    var
        P: TestPage "SWP Plain Editable";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('A', '');
    end;

    [Test]
    procedure Property_ControlEditable()
    var
        P: TestPage "SWP Plain Control";
    begin
        Start();
        asserterror
        begin
            P.OpenEdit();
            State.AWrite('A');
            P.N.SetValue(99);
            P.Close();
            Finish();
        end;
        VerifyChanged('A', '');
    end;
}
