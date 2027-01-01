// A request page that changes the format region, closed by a static RunRequestPage with OK, Cancel, and an error in the
// close trigger. The log holds the region the triggers saw. BC 28.5 measured.
codeunit 99507 "QCL Region Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL VR State";
        Want: Text;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Region_Static_Ok()
    begin
        Want := 'Init 1,234.5;Open 1.234,5 de-DE;Validate 1.234,5;Handler 1.234,5;Query 1.234,5 de-DE;Close 1.234,5 de-DE;after 1,234.5;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VR Region" id="99509"><Options><Field name="Choice">x</Field></Options><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Region('', true, 'static');
    end;

    [Test]
    [HandlerFunctions('CancelHandler')]
    procedure Region_Static_Cancel()
    begin
        Want := 'Init 1,234.5;Open 1.234,5 de-DE;Validate 1.234,5;Handler 1.234,5;Query 1.234,5 de-DE;Close 1.234,5 de-DE;after 1,234.5;|';
        Region('', true, 'static');
    end;

    [Test]
    [HandlerFunctions('ErrorHandler')]
    procedure Region_Static_Error()
    begin
        Want := 'Init 1,234.5;Open 1.234,5 de-DE;Query 1.234,5 de-DE;error handler;after 1,234.5;|';
        Region('', false, 'static');
    end;

    local procedure Region(Form: Text; Close: Boolean; Start: Text)
    var
        Rep: Report "QCL VR Region";
        Parameters: Text;
    begin
        Fill();
        State.Start(Form, Close);
        case Start of
            'static':
                if not TryParameters(Report::"QCL VR Region", Parameters) then
                    State.Log('error ' + GetLastErrorText());
            'variable':
                Parameters := Rep.RunRequestPage();
            'modal':
                Report.RunModal(Report::"QCL VR Region");
            'run':
                Report.Run(Report::"QCL VR Region");
        end;
        State.Log('after ' + Format(1234.5));
        Done(Parameters);
    end;

    local procedure Items(Form: Text; Close: Boolean)
    begin
        Fill();
        State.Start(Form, Close);
        Done(Report.RunRequestPage(Report::"QCL VR Items"));
    end;

    [TryFunction]
    local procedure TryParameters(Id: Integer; var Parameters: Text)
    begin
        Parameters := Report.RunRequestPage(Id);
    end;

    local procedure Fill()
    var
        Row: Record "QCL VR Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'B';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'A';
        Row.Insert();
        Commit();
    end;

    local procedure Done(Parameters: Text)
    begin
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.GetTrace(), Parameters), 'What BC did');
    end;

    [RequestPageHandler]
    procedure LeaveHandler(var Page: TestRequestPage "QCL VR Region")
    begin
        Page.ChoiceCtl.SetValue('x');
        State.Log('Handler ' + Format(1234.5));
    end;

    [RequestPageHandler]
    procedure OkHandler(var Page: TestRequestPage "QCL VR Region")
    begin
        Page.ChoiceCtl.SetValue('x');
        State.Log('Handler ' + Format(1234.5));
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CancelHandler(var Page: TestRequestPage "QCL VR Region")
    begin
        Page.ChoiceCtl.SetValue('x');
        State.Log('Handler ' + Format(1234.5));
        Page.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure ErrorHandler(var Page: TestRequestPage "QCL VR Region")
    begin
        Error('handler');
    end;

    [RequestPageHandler]
    procedure LeaveItemsHandler(var Page: TestRequestPage "QCL VR Items")
    begin
    end;

    [RequestPageHandler]
    procedure OkItemsHandler(var Page: TestRequestPage "QCL VR Items")
    begin
        Page.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure FilterItemsHandler(var Page: TestRequestPage "QCL VR Items")
    begin
        Page.OneTop.SetFilter(Name, 'A');
        Page.OK().Invoke();
    end;
}
