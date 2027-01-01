// A key that a trigger of the report set on a data item, by how the report is started: RunRequestPage with a refused
// close, RunModal, a run that shows the request page, and Execute. BC 28.5 measured.
codeunit 99505 "QCL Kinds Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL VK State";
        Want: Text;

    [Test]
    [HandlerFunctions('Leave')]
    procedure Kinds_Veto_Key()
    begin
        Want := 'Child k=Id Yes g=0 m=No f=;c1;c2;Added k=Id Yes g=0 m=No f=;a1;a2;Post k=Id Yes g=0 m=No f=;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VK Kinds" id="99508"><DataItems><DataItem name="Parent">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Child">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Added">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Veto('key');
    end;

    [Test]
    procedure Kinds_Plain_Key()
    begin
        Want := 'Child k=Id Yes g=0 m=No f=;c1;c2;Added k=Id Yes g=0 m=No f=;a1;a2;Post k=Id Yes g=0 m=No f=;|';
        Plain('key');
    end;

    [Test]
    [HandlerFunctions('Ok')]
    procedure Kinds_Shown_Key()
    begin
        Want := 'Child k=Id Yes g=0 m=No f=;c1;c2;Added k=Id Yes g=0 m=No f=;a1;a2;Post k=Id Yes g=0 m=No f=;|';
        Start('key', true);
        Report.RunModal(Report::"QCL VK Kinds");
        Done('');
    end;

    [Test]
    procedure Kinds_Execute_Key()
    begin
        Want := 'Child k=Id Yes g=0 m=No f=;c1;c2;Added k=Id Yes g=0 m=No f=;a1;a2;Post k=Id Yes g=0 m=No f=;|';
        Start('key', true);
        Report.Execute(Report::"QCL VK Kinds", '');
        Done('');
    end;

    local procedure Veto(Form: Text)
    begin
        Start(Form, false);
        Done(Report.RunRequestPage(Report::"QCL VK Kinds"));
    end;

    local procedure Plain(Form: Text)
    begin
        Start(Form, true);
        Report.RunModal(Report::"QCL VK Kinds", false);
        Done('');
    end;

    local procedure Start(Form: Text; Closes: Boolean)
    var
        Row: Record "QCL VK Row";
    begin
        State.Start(Form, Closes);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'B';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'A';
        Row.Insert();
        Commit();
    end;

    local procedure Done(Result: Text)
    begin
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.GetTrace(), Result), 'What BC did');
    end;

    [RequestPageHandler]
    procedure Leave(var R: TestRequestPage "QCL VK Kinds")
    begin
    end;

    [RequestPageHandler]
    procedure Ok(var R: TestRequestPage "QCL VK Kinds")
    begin
        R.OK().Invoke();
    end;
}
