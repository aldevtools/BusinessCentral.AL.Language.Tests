// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 62536, 62537, 62569 to 62571, codeunit 62568
// Probe: written against BC 29 (runner issue 9911); every literal asserted later is what a local BC tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: CalcFormula exist(... where(D = filter('<op>w'))) reads the quoted literal as a date filter: w and W name the work date, t and T today, with no operator and with <=, >=, <, > and <>. Every literal finds at least one row here; the Sum, Count and Lookup files show which rows. Same on BC 27.5, 28.5 and 29.0.
// Method: six rows A..F dated one day before, on and one day after today (A..C) and the same around the work date (D..F); the work date is moved 30 days after today unless the test says it is left alone. Amounts 1,2,4,8,16,32 so a Sum names the rows a filter matched.
// BC versions: 27, 28 and 29 (local observation on 27.5, 28.5 and 29.0 gave the same values)

codeunit 62538 "LT 9911 CF Exist"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Exist_Plain_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_eq_wl);
        Observer.Observe('value', Format(Main.Exist_eq_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Plain_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_eq_wu);
        Observer.Observe('value', Format(Main.Exist_eq_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Plain_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_eq_tl);
        Observer.Observe('value', Format(Main.Exist_eq_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Plain_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_eq_tu);
        Observer.Observe('value', Format(Main.Exist_eq_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_LessOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_le_wl);
        Observer.Observe('value', Format(Main.Exist_le_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_LessOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_le_wu);
        Observer.Observe('value', Format(Main.Exist_le_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_LessOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_le_tl);
        Observer.Observe('value', Format(Main.Exist_le_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_LessOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_le_tu);
        Observer.Observe('value', Format(Main.Exist_le_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_GreaterOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ge_wl);
        Observer.Observe('value', Format(Main.Exist_ge_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_GreaterOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ge_wu);
        Observer.Observe('value', Format(Main.Exist_ge_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_GreaterOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ge_tl);
        Observer.Observe('value', Format(Main.Exist_ge_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_GreaterOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ge_tu);
        Observer.Observe('value', Format(Main.Exist_ge_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Less_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_lt_wl);
        Observer.Observe('value', Format(Main.Exist_lt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Less_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_lt_wu);
        Observer.Observe('value', Format(Main.Exist_lt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Less_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_lt_tl);
        Observer.Observe('value', Format(Main.Exist_lt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Less_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_lt_tu);
        Observer.Observe('value', Format(Main.Exist_lt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Greater_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_gt_wl);
        Observer.Observe('value', Format(Main.Exist_gt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Greater_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_gt_wu);
        Observer.Observe('value', Format(Main.Exist_gt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Greater_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_gt_tl);
        Observer.Observe('value', Format(Main.Exist_gt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_Greater_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_gt_tu);
        Observer.Observe('value', Format(Main.Exist_gt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_NotEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ne_wl);
        Observer.Observe('value', Format(Main.Exist_ne_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_NotEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ne_wu);
        Observer.Observe('value', Format(Main.Exist_ne_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_NotEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ne_tl);
        Observer.Observe('value', Format(Main.Exist_ne_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_NotEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Exist_ne_tu);
        Observer.Observe('value', Format(Main.Exist_ne_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', 'Yes');
        Observer.Verify();
    end;
}
