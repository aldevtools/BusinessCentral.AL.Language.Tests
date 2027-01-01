// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-event-types
// Scope: in-scope (Cloud)
// Fixtures used: codeunit Assert
// local object: the pages under test (their triggers and the actions that open them are what the cells measure) and the subscribers to their events.
// Probe (al-runner 6924): an action deletes the only row a view shows on a page with subscribers to
//   OnQueryClosePageEvent and OnClosePageEvent. The cells set the view in twelve ways (filter, filter group 2,
//   SetTableView, SetRecord, SourceTableView) and log Rec.Id and Rec.Num in every trigger and event: with no row left,
//   Rec holds the value of a field the view filters to one value. The values were read on 28.5.
// BC versions: 27-29

codeunit 94305 "EVT GoneFilter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        T: Codeunit "EVT GoneFilter Trace";
        Assert: Codeunit Assert;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenEdit();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenEdit();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2:2 true c1;E.query 2:2 true c1;T.close 2:2 true c1;E.close 2:2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Target.OpenEdit();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Target.OpenEdit();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2:2 true c1;E.query 2:2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2:2 true c1;E.query 2:2 true c1;T.close 2:2 true c1;E.close 2:2 true c1;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenEditFiltered_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenEdit(); Target.Filter.SetFilter(Id, '1');
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditFiltered_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenEdit(); Target.Filter.SetFilter(Id, '1');
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditFiltered_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Target.OpenEdit(); Target.Filter.SetFilter(Id, '1');
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure TestPageOpenEditFiltered_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Target.OpenEdit(); Target.Filter.SetFilter(Id, '1');
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunFilteredById_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Id, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredById_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Id, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredById_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Row.SetRange(Id, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunFilteredById_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Row.SetRange(Id, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunFilteredByNum_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredByNum_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredByNum_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Row.SetRange(Num, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunFilteredByNum_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Row.SetRange(Num, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunOrFilter_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetFilter(Id, '1|5'); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunOrFilter_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetFilter(Id, '1|5'); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunOrFilter_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Row.SetFilter(Id, '1|5'); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunOrFilter_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Row.SetFilter(Id, '1|5'); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunFilterGroupTwo_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.FilterGroup(2); Row.SetRange(Num, 1); Row.FilterGroup(0); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilterGroupTwo_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.FilterGroup(2); Row.SetRange(Num, 1); Row.FilterGroup(0); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilterGroupTwo_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Row.FilterGroup(2); Row.SetRange(Num, 1); Row.FilterGroup(0); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=|;');
    end;

    [Test]
    procedure PageRunFilterGroupTwo_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Row.FilterGroup(2); Row.SetRange(Num, 1); Row.FilterGroup(0); Target.Trap(); Page.Run(Page::"EVT GoneFilter Card", Row);
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=|;');
    end;

    [Test]
    procedure SetTableViewByIdRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Id, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByIdRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Id, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByIdRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Row.SetRange(Id, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure SetTableViewByIdRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Row.SetRange(Id, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 1:0 false c0;E.query 1:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 1:0 false c0;E.query 1:0 false c0;T.close 1:0 false c0;E.close 1:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure SetTableViewByNumRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByNumRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByNumRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=|;');
    end;

    [Test]
    procedure SetTableViewByNumRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=|;');
    end;

    [Test]
    procedure SetRecordFilteredByNumRun_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetRecordFilteredByNumRun_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2:2 true c1;E.query 2:2 true c1;T.close 2:2 true c1;E.close 2:2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetRecordFilteredByNumRun_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 1, 'V');
        Row.SetRange(Num, 1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;ok;err=PageCloseRequest|;shown ;ok;err=|;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=|;');
    end;

    [Test]
    procedure SetRecordFilteredByNumRun_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter Card";
        Pg: Page "EVT GoneFilter Card";
        V: Variant;
    begin
        Start(Row, 2, 'V');
        Row.SetRange(Num, 1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        Act(Target);
        Check('rows=1 agr 1;agr 2;T.query OK 2:2 true c1;E.query 2:2 true c1;agr 2;agcr 2;ok;err=PageCloseRequest|;shown 2;ok;err=|;T.query OK 2:2 true c1;E.query 2:2 true c1;T.close 2:2 true c1;E.close 2:2 true c1;ok;err=|;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalFilteredByNum_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); A := Page.RunModal(Page::"EVT GoneFilter Card", Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalFilteredByNum_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); A := Page.RunModal(Page::"EVT GoneFilter Card", Row); T.Add(Format(A));
        Check('rows=1 agr 1;T.query LookupCancel 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalFilteredByNum_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Row.SetRange(Num, 1); A := Page.RunModal(Page::"EVT GoneFilter Card", Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneFilter Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure RunModalFilteredByNum_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Row.SetRange(Num, 1); A := Page.RunModal(Page::"EVT GoneFilter Card", Row); T.Add(Format(A));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneFilter Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure SetTableViewByNumRunModal_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;0;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure SetTableViewByNumRunModal_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;0;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure SetTableViewByNumRunModal_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            Row.SetRange(Num, 1); Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneFilter Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure SetTableViewByNumRunModal_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            Row.SetRange(Num, 1); Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneFilter Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalThenGetRecord_OnlyRow_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;0;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalThenGetRecord_FirstOfTwo_Allow()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=1 agr 1;agr 2;T.query OK 2:2 true c1;E.query 2:2 true c1;T.close 2:2 true c1;E.close 2:2 true c1;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;2;');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalThenGetRecord_OnlyRow_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 1, 'V');
        asserterror begin
            A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneFilter Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    [HandlerFunctions('MH')]
    procedure PageVarRunModalThenGetRecord_FirstOfTwo_Veto()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter Card";
        A: Action;
        V: Variant;
    begin
        Start(Row, 2, 'V');
        asserterror begin
            A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        end;
        Assert.AreEqual(StrSubstNo('The RunModal procedure could not close the page %1 as it has already been closed.', Page::"EVT GoneFilter Card"), GetLastErrorText(), 'the error that ends the open');
    end;

    [Test]
    procedure TestPageOpenEdit_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenEdit();
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEdit_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenEdit();
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditFiltered_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Target.OpenEdit(); Target.Filter.SetFilter(Id, '1');
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 1:1 false c0;E.query 1:1 false c0;T.close 1:1 false c0;E.close 1:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure TestPageOpenEditFiltered_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Target.OpenEdit(); Target.Filter.SetFilter(Id, '1');
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 1:1 false c0;E.query 1:1 false c0;T.close 1:1 false c0;E.close 1:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredById_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Id, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 1:1 false c0;E.query 1:1 false c0;T.close 1:1 false c0;E.close 1:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredById_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Id, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 1:1 false c0;E.query 1:1 false c0;T.close 1:1 false c0;E.close 1:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredByNum_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilteredByNum_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunOrFilter_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetFilter(Id, '1|5'); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunOrFilter_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetFilter(Id, '1|5'); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilterGroupTwo_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.FilterGroup(2); Row.SetRange(Num, 1); Row.FilterGroup(0); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure PageRunFilterGroupTwo_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.FilterGroup(2); Row.SetRange(Num, 1); Row.FilterGroup(0); Target.Trap(); Page.Run(Page::"EVT GoneFilter SCard", Row);
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByIdRun_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Id, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 1:1 false c0;E.query 1:1 false c0;T.close 1:1 false c0;E.close 1:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByIdRun_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Id, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 1:1 false c0;E.query 1:1 false c0;T.close 1:1 false c0;E.close 1:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByNumRun_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetTableViewByNumRun_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); Target.Trap(); Pg.Run();
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetRecordFilteredByNumRun_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActSourceView(Target);
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    procedure SetRecordFilteredByNumRun_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Target: TestPage "EVT GoneFilter SCard";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Pg.SetRecord(Row); Target.Trap(); Pg.Run();
        ActSourceView(Target);
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;');
    end;

    [Test]
    [HandlerFunctions('MHSourceView')]
    procedure RunModalFilteredByNum_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); A := Page.RunModal(Page::"EVT GoneFilter SCard", Row); T.Add(Format(A));
        Check('rows=0 agr 1;T.query LookupCancel 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHSourceView')]
    procedure RunModalFilteredByNum_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); A := Page.RunModal(Page::"EVT GoneFilter SCard", Row); T.Add(Format(A));
        Check('rows=1 agr 1;T.query LookupCancel 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;LookupCancel;');
    end;

    [Test]
    [HandlerFunctions('MHSourceView')]
    procedure SetTableViewByNumRunModal_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=0 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;0;');
    end;

    [Test]
    [HandlerFunctions('MHSourceView')]
    procedure SetTableViewByNumRunModal_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        Row.SetRange(Num, 1); Pg.SetTableView(Row); A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=1 agr 1;T.query OK 0:0 false c0;E.query 0:0 false c0;T.close 0:0 false c0;E.close 0:0 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;0;');
    end;

    [Test]
    [HandlerFunctions('MHSourceView')]
    procedure PageVarRunModalThenGetRecord_OnlyRow_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 1, 'A');
        A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=0 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;0;');
    end;

    [Test]
    [HandlerFunctions('MHSourceView')]
    procedure PageVarRunModalThenGetRecord_FirstOfTwo_Allow_SourceTableViewCard()
    var
        Row: Record "EVT GoneFilter Row";
        Pg: Page "EVT GoneFilter SCard";
        A: Action;
    begin
        Start(Row, 2, 'A');
        A := Pg.RunModal(); T.Add(Format(A)); Pg.GetRecord(Row); T.Add(Format(Row.Id));
        Check('rows=1 agr 1;T.query OK 0:1 false c0;E.query 0:1 false c0;T.close 0:1 false c0;E.close 0:1 false c0;ok;err=PageCloseRequest|;raised;err=TestPageNotOpened|The TestPage is not open.;raised;err=TestPageNotOpened|The TestPage is not open.;OK;0;');
    end;

    local procedure Start(var Row: Record "EVT GoneFilter Row"; Rows: Integer; M: Text)
    var J: Integer; P: Record "EVT GoneFilter PRow";
    begin
        Row.DeleteAll(); P.DeleteAll();
        P.Id := 1; P.Insert();
        for J := 1 to Rows do begin Row.Id := J; Row.Num := J; Row.Insert(); end;
        Row.Get(1);
        ClearLastError();
        T.Start(M);
    end;
    local procedure Say(Ok: Boolean) begin if Ok then T.Add('ok') else T.Add('raised'); T.Add('err=' + GetLastErrorCode() + '|' + GetLastErrorText()); ClearLastError(); end;
    [TryFunction] local procedure TryDel(var Target: TestPage "EVT GoneFilter Card") begin Target.Del.Invoke(); end;
    [TryFunction] local procedure TryRead(var Target: TestPage "EVT GoneFilter Card") begin T.Add('shown ' + Target.IdCtl.Value()); end;
    [TryFunction] local procedure TryClose(var Target: TestPage "EVT GoneFilter Card") begin Target.Close(); end;
    local procedure Act(var Target: TestPage "EVT GoneFilter Card")
    begin
        T.Clean();
        Say(TryDel(Target));
        Say(TryRead(Target));
        T.SetMode('A');
        Say(TryClose(Target));
    end;
    local procedure Check(Expected: Text)
    var
        R: Record "EVT GoneFilter Row";
        L: Text;
    begin
        L := T.Take();
        Assert.AreEqual(Expected, 'rows=' + Format(R.Count()) + ' ' + L, 'rows left, then the triggers and events in order');
    end;
    [ModalPageHandler] procedure MH(var Target: TestPage "EVT GoneFilter Card") begin Act(Target); end;
    [TryFunction] local procedure TryDelSourceView(var Target: TestPage "EVT GoneFilter SCard") begin Target.Del.Invoke(); end;
    [TryFunction] local procedure TryReadSourceView(var Target: TestPage "EVT GoneFilter SCard") begin T.Add('shown ' + Target.IdCtl.Value()); end;
    [TryFunction] local procedure TryCloseSourceView(var Target: TestPage "EVT GoneFilter SCard") begin Target.Close(); end;
    local procedure ActSourceView(var Target: TestPage "EVT GoneFilter SCard")
    begin
        T.Clean();
        Say(TryDelSourceView(Target));
        Say(TryReadSourceView(Target));
        T.SetMode('A');
        Say(TryCloseSourceView(Target));
    end;
    [ModalPageHandler] procedure MHSourceView(var Target: TestPage "EVT GoneFilter SCard") begin ActSourceView(Target); end;
}
