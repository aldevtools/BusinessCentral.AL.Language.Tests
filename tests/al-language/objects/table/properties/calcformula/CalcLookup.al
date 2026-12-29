// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 62536, 62537, 62569 to 62571, codeunit 62568
// Probe: written against BC 29 (runner issue 9911); every literal asserted later is what a local BC tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: CalcFormula lookup of the Code of the first row (primary key order) a filter('<op>w') / filter('<op>t') matches, both letter cases. Same on BC 27.5, 28.5 and 29.0.
// Method: six rows A..F dated one day before, on and one day after today (A..C) and the same around the work date (D..F); the work date is moved 30 days after today unless the test says it is left alone. Amounts 1,2,4,8,16,32 so a Sum names the rows a filter matched.
// BC versions: 27, 28 and 29 (local observation on 27.5, 28.5 and 29.0 gave the same values)

codeunit 62541 "LT 9911 CF Lookup"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Lookup_Plain_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_eq_wl);
        Observer.Observe('value', Format(Main.Lookup_eq_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'E');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Plain_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_eq_wu);
        Observer.Observe('value', Format(Main.Lookup_eq_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'E');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Plain_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_eq_tl);
        Observer.Observe('value', Format(Main.Lookup_eq_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Plain_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_eq_tu);
        Observer.Observe('value', Format(Main.Lookup_eq_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_LessOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_le_wl);
        Observer.Observe('value', Format(Main.Lookup_le_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_LessOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_le_wu);
        Observer.Observe('value', Format(Main.Lookup_le_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_LessOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_le_tl);
        Observer.Observe('value', Format(Main.Lookup_le_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_LessOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_le_tu);
        Observer.Observe('value', Format(Main.Lookup_le_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_GreaterOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ge_wl);
        Observer.Observe('value', Format(Main.Lookup_ge_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'E');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_GreaterOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ge_wu);
        Observer.Observe('value', Format(Main.Lookup_ge_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'E');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_GreaterOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ge_tl);
        Observer.Observe('value', Format(Main.Lookup_ge_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_GreaterOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ge_tu);
        Observer.Observe('value', Format(Main.Lookup_ge_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Less_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_lt_wl);
        Observer.Observe('value', Format(Main.Lookup_lt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Less_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_lt_wu);
        Observer.Observe('value', Format(Main.Lookup_lt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Less_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_lt_tl);
        Observer.Observe('value', Format(Main.Lookup_lt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Less_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_lt_tu);
        Observer.Observe('value', Format(Main.Lookup_lt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Greater_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_gt_wl);
        Observer.Observe('value', Format(Main.Lookup_gt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'F');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Greater_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_gt_wu);
        Observer.Observe('value', Format(Main.Lookup_gt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'F');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Greater_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_gt_tl);
        Observer.Observe('value', Format(Main.Lookup_gt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'C');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_Greater_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_gt_tu);
        Observer.Observe('value', Format(Main.Lookup_gt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'C');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_NotEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ne_wl);
        Observer.Observe('value', Format(Main.Lookup_ne_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_NotEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ne_wu);
        Observer.Observe('value', Format(Main.Lookup_ne_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_NotEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ne_tl);
        Observer.Observe('value', Format(Main.Lookup_ne_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_NotEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Lookup_ne_tu);
        Observer.Observe('value', Format(Main.Lookup_ne_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'A');
        Observer.Verify();
    end;
}
