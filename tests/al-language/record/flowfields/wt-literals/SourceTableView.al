// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 62536, 62537, 62569 to 62571, codeunit 62568
// local object: SourceTableView is a page property, so each operator and date shorthand needs its own page.
// Probe: written against BC 29 (runner issue 9911); every literal asserted later is what a local BC tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: A list page opened with TestPage.OpenView and SourceTableView = where(D = filter('<op>w' or '<op>t')) shows the rows the date filter matches, for every operator and both letter cases, with the work date moved and left alone. Unlike a FlowField, the page resolves the work date again at each open (WorkDate changed between two opens). Same on BC 27.5, 28.5 and 29.0.
// Method: six rows A..F dated one day before, on and one day after today (A..C) and the same around the work date (D..F); the work date is moved 30 days after today unless the test says it is left alone. Amounts 1,2,4,8,16,32 so a Sum names the rows a filter matched.
// BC versions: 27, 28 and 29 (local observation on 27.5, 28.5 and 29.0 gave the same values)

page 62544 "LT 9911 P eq wl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('w'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62545 "LT 9911 P eq wu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('W'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62546 "LT 9911 P eq tl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('t'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62547 "LT 9911 P eq tu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('T'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62548 "LT 9911 P le wl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<=w'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62549 "LT 9911 P le wu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<=W'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62550 "LT 9911 P le tl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<=t'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62551 "LT 9911 P le tu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<=T'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62552 "LT 9911 P ge wl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>=w'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62553 "LT 9911 P ge wu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>=W'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62554 "LT 9911 P ge tl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>=t'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62555 "LT 9911 P ge tu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>=T'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62556 "LT 9911 P lt wl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<w'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62557 "LT 9911 P lt wu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<W'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62558 "LT 9911 P lt tl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<t'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62559 "LT 9911 P lt tu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<T'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62560 "LT 9911 P gt wl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>w'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62561 "LT 9911 P gt wu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>W'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62562 "LT 9911 P gt tl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>t'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62563 "LT 9911 P gt tu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('>T'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62564 "LT 9911 P ne wl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<>w'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62565 "LT 9911 P ne wu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<>W'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62566 "LT 9911 P ne tl"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<>t'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 62567 "LT 9911 P ne tu"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "LT 9911 Src";
    SourceTableView = where(D = filter('<>T'));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 62543 "LT 9911 STV Pages"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SourceTableView_Plain_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq wl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Plain_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq wu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Plain_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq tl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'B,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Plain_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq tu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'B,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le wl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,C,D,E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le wu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,C,D,E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le tl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le tu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge wl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge wu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge tl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'B,C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge tu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'B,C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt wl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,C,D,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt wu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,C,D,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt tl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt tu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt wl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt wu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt tl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt tu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne wl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,C,D,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne wu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,B,C,D,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne tl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne tu";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows', 'A,C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Plain_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq wl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Plain_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq wu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Plain_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq tl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'B,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Plain_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P eq tu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'B,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le wl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'D,E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le wu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'D,E,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le tl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le tu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge wl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,C,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge wu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,C,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge tl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'B,C,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_GreaterOrEqual_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ge tu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'B,C,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt wl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'D,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt wu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'D,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt tl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Less_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P lt tu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt wl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,C,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt wu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,C,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt tl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'C,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_Greater_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P gt tu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'C,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne wl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,C,D,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne wu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,B,C,D,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne tl";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_NotEqual_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P ne tu";
        Rows: Text;
    begin
        Helper.Seed(false);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'A,C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure SourceTableView_LessOrEqual_WorkDateLower_WorkDateChangedBetweenOpens()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        P: TestPage "LT 9911 P le wl";
        Rows: Text;
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows_before', Rows);
        Rows := '';
        WorkDate(Today() + 60);
        P.OpenView();
        if P.First() then
            repeat
                Rows += P.Code.Value() + ',';
            until not P.Next();
        P.Close();
        Observer.Observe('rows_after', Rows);
        WorkDate(SavedWorkDate);
        Observer.Expect('rows_before', 'A,B,C,D,E,');
        Observer.Expect('rows_after', 'A,B,C,D,E,F,');
        Observer.Verify();
    end;
}
