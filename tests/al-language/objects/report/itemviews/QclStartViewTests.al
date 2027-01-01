// Which view a data item starts with after a procedure of the report changed it before or after the caller's SetTableView,
// or OnInitReport changed it: by how the report is started (without a request page, RunModal, Execute, RunRequestPage with OK
// or a refused close, SaveAs). The request page of the report has one field. BC 28.5 measured.
// Not measured: a request page handler that sets a filter on a data item (the probe did not find the part of the data item).
codeunit 99777 "QCL Start View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL SV State";
        Want: Text;

    local procedure Rows()
    var
        Row: Record "QCL SV Row";
        Child: Record "QCL SV Child";
        I: Integer;
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        for I := 1 to 4 do begin
            Row."Entry No." := I;
            Row.Grp := 1 + (I mod 2);
            Row.Insert();
            Child."Entry No." := I;
            Child.Grp := 1 + (I mod 2);
            Child.Insert();
        end;
        Commit();
    end;

    local procedure View(var Row: Record "QCL SV Row")
    begin
        Row.SetCurrentKey(Grp);
        Row.SetRange(Grp, 1);
    end;

    // Form: how the report starts. Init: what OnInitReport sets. Before, After: what a procedure sets before and after SetTableView.
    local procedure StartReport(Form: Text; Init: Text; Before: Text; Views: Boolean; After: Text)
    var
        Row: Record "QCL SV Row";
        Rep: Report "QCL SV Items";
        Parameters: Text;
    begin
        Rows();
        State.Start(Init, '', Form = 'leave', false);
        if Before <> '' then
            Rep.Change(Before);
        View(Row);
        if Views then
            Rep.SetTableView(Row);
        if After <> '' then
            Rep.Change(After);
        case Form of
            'plain':
                begin
                    Rep.UseRequestPage(false);
                    Rep.RunModal();
                end;
            'modal':
                Rep.RunModal();
            'execute':
                Rep.Execute('');
            'ok', 'leave':
                Parameters := Rep.RunRequestPage();
        end;
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.Shown(), Parameters), 'What BC did');
    end;

    local procedure Save(Init: Text; Before: Text; Views: Boolean; After: Text)
    var
        Row: Record "QCL SV Row";
        Rep: Report "QCL SV Save";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Rows();
        State.Start(Init, '', false, false);
        if Before <> '' then
            Rep.Change(Before);
        View(Row);
        if Views then
            Rep.SetTableView(Row);
        if After <> '' then
            Rep.Change(After);
        Blob.CreateOutStream(Out);
        Rep.SaveAs('', ReportFormat::Xml, Out);
        Assert.AreEqual(Want, StrSubstNo('%1|', State.Shown()), 'What BC did');
    end;

    local procedure OnPage(Place: Text; Leave: Boolean)
    var
        Rep: Report "QCL SV Items";
        Parameters: Text;
    begin
        Rows();
        State.Start('', Place, Leave, true);
        if Leave then
            Parameters := Rep.RunRequestPage()
        else
            Rep.RunModal();
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.Shown(), Parameters), 'What BC did');
    end;

    [RequestPageHandler]
    procedure OkHandler(var Request: TestRequestPage "QCL SV Items")
    begin
        State.Log('page');
        if State.FiltersPage() then begin
            Request.A.SetFilter(Grp, '1');
            Request.C.SetFilter(Grp, '1');
        end;
        Request.OK().Invoke();
    end;

    [Test]
    procedure ViewRange_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('plain', '', '', true, 'range');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewRange_Modal()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('modal', '', '', true, 'range');
    end;

    [Test]
    procedure ViewRange_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('execute', '', '', true, 'range');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewRange_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('ok', '', '', true, 'range');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewRange_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', '', '', true, 'range');
    end;

    [Test]
    procedure ViewRange_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        Save('', '', true, 'range');
    end;

    [Test]
    procedure ViewSame_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('plain', '', '', true, 'same');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewSame_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', '', '', true, 'same');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewSame_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('ok', '', '', true, 'same');
    end;

    [Test]
    procedure ViewReset_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('plain', '', '', true, 'reset');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewReset_Modal()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('modal', '', '', true, 'reset');
    end;

    [Test]
    procedure ViewReset_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('execute', '', '', true, 'reset');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewReset_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('ok', '', '', true, 'reset');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewReset_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', '', '', true, 'reset');
    end;

    [Test]
    procedure ViewReset_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        Save('', '', true, 'reset');
    end;

    [Test]
    procedure ViewDown_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('plain', '', '', true, 'down');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewDown_Modal()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('modal', '', '', true, 'down');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure ViewDown_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', '', '', true, 'down');
    end;

    [Test]
    procedure RangeView_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('plain', '', 'range', true, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure RangeView_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', '', 'range', true, '');
    end;

    [Test]
    procedure InitRange_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('plain', 'range', '', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitRange_Modal()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('modal', 'range', '', false, '');
    end;

    [Test]
    procedure InitRange_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('execute', 'range', '', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitRange_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('ok', 'range', '', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitRange_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'range', '', false, '');
    end;

    [Test]
    procedure InitRange_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;post A VERSION(1) SORTING(Field1);|';
        Save('range', '', false, '');
    end;

    [Test]
    procedure InitKey_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('plain', 'key', '', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitKey_Modal()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('modal', 'key', '', false, '');
    end;

    [Test]
    procedure InitKey_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('execute', 'key', '', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitKey_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('ok', 'key', '', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitKey_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'key', '', false, '');
    end;

    [Test]
    procedure InitKey_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;post A VERSION(1) SORTING(Field1);|';
        Save('key', '', false, '');
    end;

    [Test]
    procedure InitRangeReset_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('plain', 'range', 'reset', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitRangeReset_Modal()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('modal', 'range', 'reset', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitRangeReset_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'range', 'reset', false, '');
    end;

    [Test]
    procedure InitRangeReset_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;post A VERSION(1) SORTING(Field1);|';
        Save('range', 'reset', false, '');
    end;

    [Test]
    procedure InitRangeView_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|';
        StartReport('plain', 'range', '', true, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure InitRangeView_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));2;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field2) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(1))</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'range', '', true, '');
    end;

    [Test]
    procedure CallerDown_Plain()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('plain', '', 'down', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure CallerDown_Modal()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;C VERSION(1) SORTING(Field1);c1;c2;c3;c4;post A VERSION(1) SORTING(Field1);|';
        StartReport('modal', '', 'down', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure CallerDown_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SV Items" id="99763"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('ok', '', 'down', false, '');
    end;
}
