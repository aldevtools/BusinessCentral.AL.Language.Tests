// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-dataitem-properties
// Scope: in-scope
// Fixtures used: tables and helper of RptFixtures.al; SingleInstance log 73830 is used only by test codeunit 73838; reports 84654-84655 (writer CJ, corpus issue 667 item 154)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Data item filters: DataItemTableView (where, sorting), SetTableView, RequestFilterFields on the request page, DataItemLink,
// ReqFilterFields observed through GetFilter and the parameters text, PrintOnlyIfDetail seen in the dataset of SaveAs Xml.
// Writer QP (al-runtime-rs ask, Microsoft's Customer "Currency Filter" shape): report 87147 links its child to a FlowFilter field of the
//   parent, DataItemLink = "Currency Code" = field("Currency Filter") (tables 87145, 87146). The parent has no filter on the FlowFilter,
//   a single value, a range and an or-filter (set through SetTableView); the log shows the child's filter in OnPreDataItem and the child rows
//   read in OnAfterGetRecord. QP_ tests in codeunit 73838.
// BC versions: 29 (27 and 28 by CI)

codeunit 56716 "LT RpT Fil RequestFilterFields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT RpT Filter Log";
        Helper: Codeunit "LT RpT Helper";

    local procedure Seed()
    var
        Row: Record "LT RpT Row";
        Child: Record "LT RpT Child";
        I: Integer;
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        L.Take();
        for I := 1 to 4 do begin
            Row.Id := I;
            Row.Grp := (I + 1) div 2;
            Row.Name := 'Row' + Format(I);
            Row.Insert();
        end;
        Child.Id := 10;
        Child.ParentId := 1;
        Child.Insert();
        Child.Id := 11;
        Child.ParentId := 1;
        Child.Insert();
        Child.Id := 12;
        Child.ParentId := 3;
        Child.Insert();
        Commit();
    end;

    [Test]
    [HandlerFunctions('ReqFiltersOk')]
    procedure RequestFilterFields_Handler_SetsFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Report.Run(Report::"LT RpT ReqFilters");
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'handler grp=[] id=[];handler after grp=[2] id=[>=3];pre filters=[Id: >=3, Grp: 2] grp=[2] id=[>=3];get 3;get 4;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ReqFiltersOk(var RP: TestRequestPage "LT RpT ReqFilters")
    begin
        L.Add('handler grp=[' + RP.Row.GetFilter(Grp) + '] id=[' + RP.Row.GetFilter(Id) + ']');
        RP.Row.SetFilter(Grp, '2');
        RP.Row.SetFilter(Id, '>=3');
        L.Add('handler after grp=[' + RP.Row.GetFilter(Grp) + '] id=[' + RP.Row.GetFilter(Id) + ']');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ReqFiltersNone')]
    procedure RequestFilterFields_Handler_NoFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Report.Run(Report::"LT RpT ReqFilters");
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre filters=[] grp=[] id=[];get 1;get 2;get 3;get 4;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ReqFiltersNone(var RP: TestRequestPage "LT RpT ReqFilters")
    begin
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ReqFiltersRunRequestPage')]
    procedure RequestFilterFields_ParametersText()
    var
        Observer: Codeunit "Probe Observer";
        Params: Text;
    begin
        Seed();
        Params := Report.RunRequestPage(Report::"LT RpT ReqFilters");
        Observer.Observe('dataitems', Helper.Between(Params, '<DataItems>', '</DataItems>'));
        Observer.Observe('options', Helper.Between(Params, '<Options>', '</Options>'));
        Observer.Observe('log', L.Take());
        Observer.Expect('dataitems', '<DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field2=1(1..2))</DataItem>');
        Observer.Expect('options', '<Field name="NoteVal">abc</Field>');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ReqFiltersRunRequestPage(var RP: TestRequestPage "LT RpT ReqFilters")
    begin
        RP.Row.SetFilter(Grp, '1..2');
        RP.NoteCtl.SetValue('abc');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ReqFiltersRunRequestPage')]
    procedure RequestFilterFields_ParametersText_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Params: Text;
    begin
        Seed();
        Params := Report.RunRequestPage(Report::"LT RpT ReqFilters");
        L.Take();
        Report.Execute(Report::"LT RpT ReqFilters", Params);
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre filters=[Grp: 1..2] grp=[1..2] id=[];get 1;get 2;get 3;get 4;');
        Observer.Verify();
    end;
}
