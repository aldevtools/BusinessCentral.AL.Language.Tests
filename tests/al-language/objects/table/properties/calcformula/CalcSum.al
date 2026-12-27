// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 62536, 62537, 62569 to 62571, codeunit 62568
// Probe: written against BC 29 (runner issue 9911); every literal asserted later is what a local BC tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: CalcFormula sum over a Date field with filter('<op>w') / filter('<op>t') in both letter cases: the Sum is the bit mask of the rows matched (<=w: A..E = 31, >=w: E and F = 48, <>w: everything but E = 47). w/W and t/T behave the same. Same on BC 27.5, 28.5 and 29.0.
// Method: six rows A..F dated one day before, on and one day after today (A..C) and the same around the work date (D..F); the work date is moved 30 days after today unless the test says it is left alone. Amounts 1,2,4,8,16,32 so a Sum names the rows a filter matched.
// BC versions: 27, 28 and 29 (local observation on 27.5, 28.5 and 29.0 gave the same values)

codeunit 62540 "LT 9911 CF Sum"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Sum_Plain_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_eq_wl);
        Observer.Observe('value', Format(Main.Sum_eq_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '16');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Plain_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_eq_wu);
        Observer.Observe('value', Format(Main.Sum_eq_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '16');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Plain_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_eq_tl);
        Observer.Observe('value', Format(Main.Sum_eq_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Plain_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_eq_tu);
        Observer.Observe('value', Format(Main.Sum_eq_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_le_wl);
        Observer.Observe('value', Format(Main.Sum_le_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '31');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_le_wu);
        Observer.Observe('value', Format(Main.Sum_le_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '31');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_le_tl);
        Observer.Observe('value', Format(Main.Sum_le_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_le_tu);
        Observer.Observe('value', Format(Main.Sum_le_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ge_wl);
        Observer.Observe('value', Format(Main.Sum_ge_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '48');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ge_wu);
        Observer.Observe('value', Format(Main.Sum_ge_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '48');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ge_tl);
        Observer.Observe('value', Format(Main.Sum_ge_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '62');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ge_tu);
        Observer.Observe('value', Format(Main.Sum_ge_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '62');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_lt_wl);
        Observer.Observe('value', Format(Main.Sum_lt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '15');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_lt_wu);
        Observer.Observe('value', Format(Main.Sum_lt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '15');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_lt_tl);
        Observer.Observe('value', Format(Main.Sum_lt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_lt_tu);
        Observer.Observe('value', Format(Main.Sum_lt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_gt_wl);
        Observer.Observe('value', Format(Main.Sum_gt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '32');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_gt_wu);
        Observer.Observe('value', Format(Main.Sum_gt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '32');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_gt_tl);
        Observer.Observe('value', Format(Main.Sum_gt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '60');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_gt_tu);
        Observer.Observe('value', Format(Main.Sum_gt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '60');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_WorkDateLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ne_wl);
        Observer.Observe('value', Format(Main.Sum_ne_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '47');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_WorkDateUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ne_wu);
        Observer.Observe('value', Format(Main.Sum_ne_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '47');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_TodayLower()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ne_tl);
        Observer.Observe('value', Format(Main.Sum_ne_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '61');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_TodayUpper()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed(true);
        Main.Get('X');
        Main.CalcFields(Sum_ne_tu);
        Observer.Observe('value', Format(Main.Sum_ne_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '61');
        Observer.Verify();
    end;
}
