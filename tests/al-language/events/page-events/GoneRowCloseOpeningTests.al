// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types
// Scope: in-scope (Cloud)
// Fixtures used: codeunit Assert
// local object: the pages under test (their triggers and the actions that open them are what the cells measure) and the subscribers to their events.
// Probe (al-runner 6924): an action deletes the row of a page that has subscribers to OnQueryClosePageEvent and
//   OnClosePageEvent. The page is opened in 48 ways (TestPage, Page.Run, Page.RunModal, Page variables, handlers,
//   RunObject actions of a card and a list, lookup and drill-down). Each test logs the triggers, the events, the TestPage
//   after the delete and the next close. A test is named <way>_<rows>_<subscriber>: one or two rows; the subscriber
//   allows the close, answers AllowClose := false, or raises in one of the two events.
//   The values were read on 28.5. The FlowFieldDrillDown cells never open the page: the drill-down itself raises.
// BC versions: 27-29

codeunit 94302 "EVT GoneOpen Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        T: Codeunit "EVT GoneOpen Trace";
        Assert: Codeunit Assert;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenEdit();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenEdit();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Target.OpenEdit();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Target.OpenEdit();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetRecordRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetRecordRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure HostActionRunObject_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure HostActionRunObject_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.Run();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.Run();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        Pg.Run();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        Pg.Run();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Page.RunModal(0, Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Page.RunModal(0, Row); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Page.RunModal(0, Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Page.RunModal(0, Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.RunModal(Page::"EVT GoneOpen Card");
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.RunModal(Page::"EVT GoneOpen Card");
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen Card");
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen Card");
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.RunModal(Page::"EVT GoneOpen Card", Row);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.RunModal(Page::"EVT GoneOpen Card", Row);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen Card", Row);
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen Card", Row);
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetRecord(Row); Pg.RunModal();
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetRecord(Row); Pg.RunModal();
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.OpenEdit();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.OpenEdit();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Target.OpenEdit();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Target.OpenEdit();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card");
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", Row, 1);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunZeroWithRecord_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Target.Trap(); Page.Run(0, Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'C');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'C');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'C');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'C');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 1, 'C');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen Host";
    begin
        Start(Row, 2, 'C');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'E');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'E');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'C');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunInPageHandler_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'C');
        Page.Run(Page::"EVT GoneOpen Card");
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'E');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'E');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'C');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageRunWithRecordInPageHandler_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'C');
        Page.Run(Page::"EVT GoneOpen Card", Row);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.Run();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.Run();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Pg.Run();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure PageVarRunInPageHandler_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Pg.Run();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'E');
        A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'E');
        A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'C');
        A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModal_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'C');
        A := Page.RunModal(Page::"EVT GoneOpen Card"); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'E');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'E');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'C');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecord_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'C');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'E');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'E');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'C');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithRecordAndField_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'C');
        A := Page.RunModal(Page::"EVT GoneOpen Card", Row, 1); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'E');
        A := Page.RunModal(0, Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'E');
        A := Page.RunModal(0, Row); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'C');
        A := Page.RunModal(0, Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalZeroWithRecord_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'C');
        A := Page.RunModal(0, Row); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'E');
        Page.RunModal(Page::"EVT GoneOpen Card");
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'E');
        Page.RunModal(Page::"EVT GoneOpen Card");
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'C');
        Page.RunModal(Page::"EVT GoneOpen Card");
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatement_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'C');
        Page.RunModal(Page::"EVT GoneOpen Card");
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'E');
        Page.RunModal(Page::"EVT GoneOpen Card", Row);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'E');
        Page.RunModal(Page::"EVT GoneOpen Card", Row);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'C');
        Page.RunModal(Page::"EVT GoneOpen Card", Row);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalStatementWithRecord_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'C');
        Page.RunModal(Page::"EVT GoneOpen Card", Row);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'E');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'E');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'C');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModal_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'C');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'E');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'E');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'C');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetRecordRunModal_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'C');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'E');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'E');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'C');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewRunModal_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'C');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'E');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'E');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'C');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarSetTableViewSetRecordRunModal_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'C');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'E');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'E');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'C');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModalWithRecord_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'C');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_OnlyRow_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'C');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalStatement_FirstOfTwo_CloseEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'C');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;raised;err=TestWrapped|One or more errors occurred while closing the page.\\boom c;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenEdit();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenEdit();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Target.OpenEdit();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Target.OpenEdit();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageRun_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard");
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard");
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRun_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard");
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRun_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard");
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecord_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row);
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row);
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecord_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row);
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecord_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row);
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row, 1);
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row, 1);
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row, 1);
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithRecordAndField_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Page.Run(Page::"EVT GoneOpen PCard", Row, 1);
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarRun_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarRun_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarRun_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetRecordRun_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetRecordRun_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetRecordRun_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewRun_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarSetTableViewSetRecordRun_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Pg.SetTableView(Row); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure HostActionRunObject_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionRunObject_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure HostActionRunObject_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Obj.Invoke();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRunWithRecord_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Target.Trap(); Host.Code.Invoke();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRun_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure HostActionPageRun_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        ActPart(Target);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure HostActionPageRun_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen PCard";
        Host: TestPage "EVT GoneOpen PHost";
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Target.Trap(); Host.CodeNo.Invoke();
        ActPart(Target);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunInPageHandler_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.Run(Page::"EVT GoneOpen PCard");
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunInPageHandler_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.Run(Page::"EVT GoneOpen PCard");
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunInPageHandler_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        Page.Run(Page::"EVT GoneOpen PCard");
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunInPageHandler_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        Page.Run(Page::"EVT GoneOpen PCard");
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunWithRecordInPageHandler_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.Run(Page::"EVT GoneOpen PCard", Row);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunWithRecordInPageHandler_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.Run(Page::"EVT GoneOpen PCard", Row);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunWithRecordInPageHandler_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        Page.Run(Page::"EVT GoneOpen PCard", Row);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageRunWithRecordInPageHandler_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        Page.Run(Page::"EVT GoneOpen PCard", Row);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageVarRunInPageHandler_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.Run();
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageVarRunInPageHandler_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.Run();
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageVarRunInPageHandler_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        Pg.Run();
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('PHPart')]
    procedure PageVarRunInPageHandler_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        Pg.Run();
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModal_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen PCard"); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query LookupCancel 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModal_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen PCard"); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query LookupCancel 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModal_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen PCard"); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModal_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen PCard"); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecord_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen PCard", Row); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query LookupCancel 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecord_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen PCard", Row); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query LookupCancel 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecord_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen PCard", Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecord_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen PCard", Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecordAndField_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen PCard", Row, 1); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query LookupCancel 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecordAndField_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Page.RunModal(Page::"EVT GoneOpen PCard", Row, 1); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query LookupCancel 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecordAndField_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen PCard", Row, 1); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalWithRecordAndField_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Page.RunModal(Page::"EVT GoneOpen PCard", Row, 1); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatement_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.RunModal(Page::"EVT GoneOpen PCard");
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatement_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.RunModal(Page::"EVT GoneOpen PCard");
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatement_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen PCard");
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatement_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen PCard");
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatementWithRecord_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Page.RunModal(Page::"EVT GoneOpen PCard", Row);
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatementWithRecord_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Page.RunModal(Page::"EVT GoneOpen PCard", Row);
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatementWithRecord_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen PCard", Row);
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure RunModalStatementWithRecord_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Page.RunModal(Page::"EVT GoneOpen PCard", Row);
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModal_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModal_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModal_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModal_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetRecordRunModal_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetRecordRunModal_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetRecordRunModal_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetRecordRunModal_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewRunModal_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewRunModal_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewRunModal_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewRunModal_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewSetRecordRunModal_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewSetRecordRunModal_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewSetRecordRunModal_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarSetTableViewSetRecordRunModal_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetTableView(Row); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarLookupModeRunModalWithRecord_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;P.query None;T.query LookupCancel 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarLookupModeRunModalWithRecord_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;P.query None;T.query LookupCancel 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarLookupModeRunModalWithRecord_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarLookupModeRunModalWithRecord_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.LookupMode(true); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModalStatement_OnlyRow_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=0 agr 1;P.query None;T.query OK 0 false c0;E.query 0 false c0;P.close;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModalStatement_FirstOfTwo_Allow_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.SetRecord(Row); Pg.RunModal();
        Check('rows=1 agr 1;agr 2;P.query None;T.query OK 2 true c1;E.query 2 true c1;P.close;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModalStatement_OnlyRow_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.SetRecord(Row); Pg.RunModal();
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MHPart')]
    procedure PageVarRunModalStatement_FirstOfTwo_Veto_CardWithPart()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen PCard";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.SetRecord(Row); Pg.RunModal();
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen PCard"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure TestPageOpenNewGoToRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenNew(); Target.GoToRecord(Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenNewGoToRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenNew(); Target.GoToRecord(Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenNewGoToRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Target.OpenNew(); Target.GoToRecord(Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenNewGoToRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Target.OpenNew(); Target.GoToRecord(Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenViewThenEdit_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenView(); Target.Edit().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenViewThenEdit_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenView(); Target.Edit().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenViewThenEdit_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Target.OpenView(); Target.Edit().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenViewThenEdit_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Target.OpenView(); Target.Edit().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenEditThenView_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenEdit(); Target.View().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditThenView_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenEdit(); Target.View().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditThenView_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Target.OpenEdit(); Target.View().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenEditThenView_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Target.OpenEdit(); Target.View().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageOnRec_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.OnRec.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageOnRec_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.OnRec.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageOnRec_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.OnRec.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageOnRec_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.OnRec.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageLink_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Link.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageLink_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Link.Invoke();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageLink_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Link.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1 false c0;E.query 1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageLink_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Link.Invoke();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1 false c0;E.query 1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageModeView_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MView.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeView_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MView.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeView_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MView.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageModeView_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MView.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageModeEdit_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MEdit.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeEdit_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MEdit.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeEdit_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MEdit.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageModeEdit_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MEdit.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageView_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.PView.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageView_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.PView.Invoke();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageView_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.PView.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1 false c0;E.query 1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListActionRunPageView_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.PView.Invoke();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1 false c0;E.query 1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1 false c0;E.query 1 false c0;T.close 1 false c0;E.close 1 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListViewAction_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.View().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListViewAction_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.View().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListViewAction_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.View().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListViewAction_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.View().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure ListEditAction_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Edit().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListEditAction_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Edit().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListEditAction_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Edit().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure ListEditAction_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Edit().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure TableRelationLookup_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'A');
        RelRow(); RH.OpenEdit(); RH.Ref.Lookup();
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure TableRelationLookup_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'A');
        RelRow(); RH.OpenEdit(); RH.Ref.Lookup();
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure TableRelationLookup_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'V');
        RelRow(); RH.OpenEdit(); RH.Ref.Lookup();
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure TableRelationLookup_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'V');
        RelRow(); RH.OpenEdit(); RH.Ref.Lookup();
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure FlowFieldDrillDown_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'A');
        asserterror begin
            RelRow(); RH.OpenEdit(); Target.Trap(); RH.Cnt.Drilldown();
            Act(Target);
        end;
        Assert.AreEqual('The NavDrilldownAction method is not supported.', GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure FlowFieldDrillDown_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'A');
        asserterror begin
            RelRow(); RH.OpenEdit(); Target.Trap(); RH.Cnt.Drilldown();
            Act(Target);
        end;
        Assert.AreEqual('The NavDrilldownAction method is not supported.', GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure FlowFieldDrillDown_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            RelRow(); RH.OpenEdit(); Target.Trap(); RH.Cnt.Drilldown();
            Act(Target);
        end;
        Assert.AreEqual('The NavDrilldownAction method is not supported.', GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure FlowFieldDrillDown_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            RelRow(); RH.OpenEdit(); Target.Trap(); RH.Cnt.Drilldown();
            Act(Target);
        end;
        Assert.AreEqual('The NavDrilldownAction method is not supported.', GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure OnLookupRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'A');
        RelRow(); RH.OpenEdit(); RH.Look.Lookup();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure OnLookupRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'A');
        RelRow(); RH.OpenEdit(); RH.Look.Lookup();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure OnLookupRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'V');
        asserterror begin
            RelRow(); RH.OpenEdit(); RH.Look.Lookup();
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure OnLookupRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'V');
        asserterror begin
            RelRow(); RH.OpenEdit(); RH.Look.Lookup();
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure OnDrillDownPageRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'A');
        RelRow(); RH.OpenEdit(); Target.Trap(); RH.Dril.Drilldown();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure OnDrillDownPageRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'A');
        RelRow(); RH.OpenEdit(); Target.Trap(); RH.Dril.Drilldown();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure OnDrillDownPageRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'V');
        RelRow(); RH.OpenEdit(); Target.Trap(); RH.Dril.Drilldown();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure OnDrillDownPageRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'V');
        RelRow(); RH.OpenEdit(); Target.Trap(); RH.Dril.Drilldown();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarLookupModeRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.LookupMode(true); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarLookupModeRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.LookupMode(true); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarLookupModeRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Pg.LookupMode(true); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarLookupModeRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Pg.LookupMode(true); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarNotEditableRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.Editable(false); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarNotEditableRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.Editable(false); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarNotEditableRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Pg.Editable(false); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarNotEditableRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Pg.Editable(false); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    procedure PageVarProcedureCallRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.Hand(1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarProcedureCallRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.Hand(1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarProcedureCallRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Pg.Hand(1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageVarProcedureCallRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Pg.Hand(1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarProcedureCallRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.Hand(1); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarProcedureCallRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.Hand(1); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarProcedureCallRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.Hand(1); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarProcedureCallRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.Hand(1); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure PageRunWithVariant_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'A');
        V := Row; Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", V);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithVariant_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'A');
        V := Row; Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", V);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithVariant_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        V := Row; Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", V);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunWithVariant_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        V := Row; Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", V);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithVariant_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'A');
        V := Row; A := Page.RunModal(Page::"EVT GoneOpen Card", V); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithVariant_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'A');
        V := Row; A := Page.RunModal(Page::"EVT GoneOpen Card", V); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithVariant_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            V := Row; A := Page.RunModal(Page::"EVT GoneOpen Card", V); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithVariant_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            V := Row; A := Page.RunModal(Page::"EVT GoneOpen Card", V); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Pg.LookupMode(true); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;T.close 0 false c0;E.close 0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Pg.LookupMode(true); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;T.close 2 true c1;E.close 2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Pg.LookupMode(true); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Pg.LookupMode(true); A := Pg.RunModal(); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneOpen Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure TestPageOpenNewGoToRecord_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.OpenNew(); Target.GoToRecord(Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenNewGoToRecord_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.OpenNew(); Target.GoToRecord(Row);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenViewThenEdit_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.OpenView(); Target.Edit().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenViewThenEdit_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.OpenView(); Target.Edit().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditThenView_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Target.OpenEdit(); Target.View().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditThenView_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Target.OpenEdit(); Target.View().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageOnRec_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.OnRec.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageOnRec_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.OnRec.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageLink_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Link.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1 false c0;E.query 1 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageLink_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Link.Invoke();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1 false c0;E.query 1 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeView_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MView.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeView_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MView.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeEdit_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MEdit.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageModeEdit_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.MEdit.Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageView_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.PView.Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1 false c0;E.query 1 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListActionRunPageView_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.PView.Invoke();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1 false c0;E.query 1 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListViewAction_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.View().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListViewAction_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.View().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListEditAction_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 1, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Edit().Invoke();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure ListEditAction_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Host: TestPage "EVT GoneOpen List";
    begin
        Start(Row, 2, 'E');
        Host.OpenEdit(); Host.First(); Target.Trap(); Host.Edit().Invoke();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure TableRelationLookup_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'E');
        RelRow(); RH.OpenEdit(); RH.Ref.Lookup();
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure TableRelationLookup_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'E');
        RelRow(); RH.OpenEdit(); RH.Ref.Lookup();
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure FlowFieldDrillDown_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'E');
        asserterror begin
            RelRow(); RH.OpenEdit(); Target.Trap(); RH.Cnt.Drilldown();
            Act(Target);
        end;
        Assert.AreEqual('The NavDrilldownAction method is not supported.', GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure FlowFieldDrillDown_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'E');
        asserterror begin
            RelRow(); RH.OpenEdit(); Target.Trap(); RH.Cnt.Drilldown();
            Act(Target);
        end;
        Assert.AreEqual('The NavDrilldownAction method is not supported.', GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure OnLookupRunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'E');
        RelRow(); RH.OpenEdit(); RH.Look.Lookup();
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure OnLookupRunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'E');
        RelRow(); RH.OpenEdit(); RH.Look.Lookup();
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure OnDrillDownPageRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 1, 'E');
        RelRow(); RH.OpenEdit(); Target.Trap(); RH.Dril.Drilldown();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure OnDrillDownPageRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        RH: TestPage "EVT GoneOpen RelCard";
    begin
        Start(Row, 2, 'E');
        RelRow(); RH.OpenEdit(); Target.Trap(); RH.Dril.Drilldown();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarLookupModeRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.LookupMode(true); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarLookupModeRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.LookupMode(true); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarNotEditableRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.Editable(false); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarNotEditableRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.Editable(false); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarProcedureCallRun_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 1, 'E');
        Pg.Hand(1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageVarProcedureCallRun_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        Pg: Page "EVT GoneOpen Card";
    begin
        Start(Row, 2, 'E');
        Pg.Hand(1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarProcedureCallRunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'E');
        Pg.Hand(1); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarProcedureCallRunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'E');
        Pg.Hand(1); Pg.SetRecord(Row); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;');
    end;

    [Test]
    procedure PageRunWithVariant_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 1, 'E');
        V := Row; Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", V);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunWithVariant_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Target: TestPage "EVT GoneOpen Card";
        V: Variant;
    begin
        Start(Row, 2, 'E');
        V := Row; Target.Trap(); Page.Run(Page::"EVT GoneOpen Card", V);
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithVariant_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'E');
        V := Row; A := Page.RunModal(Page::"EVT GoneOpen Card", V); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalWithVariant_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'E');
        V := Row; A := Page.RunModal(Page::"EVT GoneOpen Card", V); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModal_OnlyRow_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 1, 'E');
        Pg.LookupMode(true); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0 false c0;E.query 0 false c0;raised;err=TestWrapped:MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarLookupModeRunModal_FirstOfTwo_QueryEventRaises()
    var
        Row: Record "EVT GoneOpen Row";
        Pg: Page "EVT GoneOpen Card";
        A: Action;
    begin
        Start(Row, 2, 'E');
        Pg.LookupMode(true); A := Pg.RunModal(); T.Add(Format(A));
        Check('rows=1 agr 1;agr 2;T.query LookupCancel 2 true c1;E.query 2 true c1;raised;err=MissingUIHandler|Unhandled UI: Message boom q;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    local procedure Start(var Row: Record "EVT GoneOpen Row"; Rows: Integer; M: Text)
    var J: Integer; P: Record "EVT GoneOpen PRow";
    begin
        Row.DeleteAll(); P.DeleteAll();
        P.Id := 1; P.Insert();
        for J := 1 to Rows do begin Row.Id := J; Row.Num := J; Row.Insert(); end;
        Row.Get(1);
        ClearLastError();
        T.Start(M);
    end;
    local procedure Say(Ok: Boolean) begin if Ok then T.Add('ok') else T.Add('raised'); T.Add('err=' + GetLastErrorCode() + '|' + GetLastErrorText()); ClearLastError(); end;
    [TryFunction] local procedure TryDel(var Target: TestPage "EVT GoneOpen Card") begin Target.Del.Invoke(); end;
    [TryFunction] local procedure TryRead(var Target: TestPage "EVT GoneOpen Card") begin T.Add('shown ' + Target.IdCtl.Value()); end;
    [TryFunction] local procedure TryClose(var Target: TestPage "EVT GoneOpen Card") begin Target.Close(); end;
    local procedure Act(var Target: TestPage "EVT GoneOpen Card")
    begin
        T.Clean();
        Say(TryDel(Target));
        Say(TryRead(Target));
        T.SetMode('A');
        Say(TryClose(Target));
    end;
    local procedure RelRow() var X: Record "EVT GoneOpen Rel"; begin X.DeleteAll(); X.Id := 1; X.Insert(); end;
    local procedure Check(Expected: Text)
    var
        R: Record "EVT GoneOpen Row";
        L: Text;
    begin
        L := T.Take();
        Assert.AreEqual(Expected, 'rows=' + Format(R.Count()) + ' ' + L, 'rows left, then the triggers and events in order');
    end;
    [ModalPageHandler] procedure MH(var Target: TestPage "EVT GoneOpen Card") begin Act(Target); end;
    [PageHandler] procedure PH(var Target: TestPage "EVT GoneOpen Card") begin Act(Target); end;
    [TryFunction] local procedure TryDelPart(var Target: TestPage "EVT GoneOpen PCard") begin Target.Del.Invoke(); end;
    [TryFunction] local procedure TryReadPart(var Target: TestPage "EVT GoneOpen PCard") begin T.Add('shown ' + Target.IdCtl.Value()); end;
    [TryFunction] local procedure TryClosePart(var Target: TestPage "EVT GoneOpen PCard") begin Target.Close(); end;
    local procedure ActPart(var Target: TestPage "EVT GoneOpen PCard")
    begin
        T.Clean();
        Say(TryDelPart(Target));
        Say(TryReadPart(Target));
        T.SetMode('A');
        Say(TryClosePart(Target));
    end;
    [ModalPageHandler] procedure MHPart(var Target: TestPage "EVT GoneOpen PCard") begin ActPart(Target); end;
    [PageHandler] procedure PHPart(var Target: TestPage "EVT GoneOpen PCard") begin ActPart(Target); end;
}
