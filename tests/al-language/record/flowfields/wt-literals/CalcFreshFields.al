// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 62536, 62537, 62569 to 62571, codeunit 62568
// Probe: written against BC 29 (runner issue 9911); every literal asserted later is what a local BC tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: (1) the same sum literals while the test leaves WorkDate alone: the session default work date is before today in the test runner, w follows it and t is today. (2) a FlowField takes the work date at its FIRST CalcFields and keeps it: after WorkDate changed, a second CalcFields on the same record variable, after Get and on another record variable, in a later test of the same codeunit, all give the first result; a second FlowField with the same literal (and one with the upper case literal or another method) resolves the new work date. (3) the report of runner issue 9911: filter('<=w') on a Date field is a filter, row dated before the work date is true, row after it false. Same on BC 27.5, 28.5 and 29.0.
// Method: six rows A..F dated one day before, on and one day after today (A..C) and the same around the work date (D..F); the work date is moved 30 days after today unless the test says it is left alone. Amounts 1,2,4,8,16,32 so a Sum names the rows a filter matched.
// BC versions: 27, 28 and 29 (local observation on 27.5, 28.5 and 29.0 gave the same values)

codeunit 62572 "LT 9911 CF Fresh"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WorkDate_Default_ComparedToToday()
    var
        Observer: Codeunit "Probe Observer";
        Relation: Text;
    begin
        if WorkDate() < Today() then
            Relation := 'before'
        else
            if WorkDate() > Today() then
                Relation := 'after'
            else
                Relation := 'same';
        Observer.Observe('workdate_relation_to_today', Relation);
        Observer.Expect('workdate_relation_to_today', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Plain_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_eq_wl);
        Observer.Observe('value', Format(Main.Def_eq_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '16');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Plain_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_eq_wu);
        Observer.Observe('value', Format(Main.Def_eq_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '16');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Plain_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_eq_tl);
        Observer.Observe('value', Format(Main.Def_eq_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Plain_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_eq_tu);
        Observer.Observe('value', Format(Main.Def_eq_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_le_wl);
        Observer.Observe('value', Format(Main.Def_le_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '24');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_le_wu);
        Observer.Observe('value', Format(Main.Def_le_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '24');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_le_tl);
        Observer.Observe('value', Format(Main.Def_le_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '59');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_le_tu);
        Observer.Observe('value', Format(Main.Def_le_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '59');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ge_wl);
        Observer.Observe('value', Format(Main.Def_ge_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '55');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ge_wu);
        Observer.Observe('value', Format(Main.Def_ge_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '55');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ge_tl);
        Observer.Observe('value', Format(Main.Def_ge_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '6');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_GreaterOrEqual_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ge_tu);
        Observer.Observe('value', Format(Main.Def_ge_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '6');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_lt_wl);
        Observer.Observe('value', Format(Main.Def_lt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '8');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_lt_wu);
        Observer.Observe('value', Format(Main.Def_lt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '8');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_lt_tl);
        Observer.Observe('value', Format(Main.Def_lt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '57');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Less_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_lt_tu);
        Observer.Observe('value', Format(Main.Def_lt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '57');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_gt_wl);
        Observer.Observe('value', Format(Main.Def_gt_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '39');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_gt_wu);
        Observer.Observe('value', Format(Main.Def_gt_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '39');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_gt_tl);
        Observer.Observe('value', Format(Main.Def_gt_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_Greater_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_gt_tu);
        Observer.Observe('value', Format(Main.Def_gt_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_WorkDateLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ne_wl);
        Observer.Observe('value', Format(Main.Def_ne_wl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '47');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_WorkDateUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ne_wu);
        Observer.Observe('value', Format(Main.Def_ne_wu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '47');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_TodayLower_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ne_tl);
        Observer.Observe('value', Format(Main.Def_ne_tl));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '61');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_NotEqual_TodayUpper_DefaultWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(false);
        Main.Get('X');
        Main.CalcFields(Def_ne_tu);
        Observer.Observe('value', Format(Main.Def_ne_tu));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '61');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateLower_WorkDateChangedBetweenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        Other: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(true);
        Main.Get('X');
        Main.CalcFields(ChgSame);
        Observer.Observe('before', Format(Main.ChgSame));
        WorkDate(Today() + 60);
        Main.CalcFields(ChgSame);
        Observer.Observe('after_same_record', Format(Main.ChgSame));
        Main.Get('X');
        Main.CalcFields(ChgSame);
        Observer.Observe('after_get', Format(Main.ChgSame));
        Other.Get('X');
        Other.CalcFields(ChgSame);
        Observer.Observe('after_other_record', Format(Other.ChgSame));
        WorkDate(SavedWorkDate);
        Observer.Expect('before', '31');
        Observer.Expect('after_same_record', '31');
        Observer.Expect('after_get', '31');
        Observer.Expect('after_other_record', '31');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateLower_WorkDateChangedBetweenTests_First()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(true);
        Main.Get('X');
        Main.CalcFields(ChgCross);
        Observer.Observe('value', Format(Main.ChgCross));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '31');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateLower_WorkDateChangedBetweenTests_Second()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(true);
        WorkDate(Today() + 60);
        Main.Get('X');
        Main.CalcFields(ChgCross);
        Observer.Observe('value', Format(Main.ChgCross));
        WorkDate(SavedWorkDate);
        Observer.Expect('value', '31');
        Observer.Verify();
    end;

    [Test]
    procedure Sum_LessOrEqual_WorkDateLower_SiblingFieldsAfterWorkDateChange()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(true);
        Main.Get('X');
        Main.CalcFields(SibA);
        Observer.Observe('first_field_before', Format(Main.SibA));
        WorkDate(Today() + 60);
        Main.CalcFields(SibB);
        Observer.Observe('same_literal_second_field', Format(Main.SibB));
        Main.CalcFields(SibCount);
        Observer.Observe('same_literal_count_field', Format(Main.SibCount));
        Main.CalcFields(SibUpper);
        Observer.Observe('upper_literal_field', Format(Main.SibUpper));
        WorkDate(SavedWorkDate);
        Observer.Expect('first_field_before', '31');
        Observer.Expect('same_literal_second_field', '63');
        Observer.Expect('same_literal_count_field', '6');
        Observer.Expect('upper_literal_field', '63');
        Observer.Verify();
    end;

    [Test]
    procedure Exist_LessOrEqual_WorkDateLower_WorkDateChangedBetweenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(true);
        Main.Get('X');
        Main.CalcFields(ChgExist);
        Observer.Observe('before', Format(Main.ChgExist));
        WorkDate(Today() + 60);
        Main.CalcFields(ChgExist);
        Observer.Observe('after', Format(Main.ChgExist));
        WorkDate(SavedWorkDate);
        Observer.Expect('before', 'Yes');
        Observer.Expect('after', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Count_LessOrEqual_WorkDateLower_WorkDateChangedBetweenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(true);
        Main.Get('X');
        Main.CalcFields(ChgCount);
        Observer.Observe('before', Format(Main.ChgCount));
        WorkDate(Today() + 60);
        Main.CalcFields(ChgCount);
        Observer.Observe('after', Format(Main.ChgCount));
        WorkDate(SavedWorkDate);
        Observer.Expect('before', '5');
        Observer.Expect('after', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Lookup_NotEqual_WorkDateLower_WorkDateChangedBetweenCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT 9911 Helper";
        Main: Record "LT 9911 Main2";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Helper.Seed2(true);
        Main.Get('X');
        Main.CalcFields(ChgLookup);
        Observer.Observe('before', Format(Main.ChgLookup));
        WorkDate(Today() + 60);
        Main.CalcFields(ChgLookup);
        Observer.Observe('after', Format(Main.ChgLookup));
        WorkDate(SavedWorkDate);
        Observer.Expect('before', 'A');
        Observer.Expect('after', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Reporter_Repro_StartedFlowField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT 9911 Repro";
        SavedWorkDate: Date;
    begin
        SavedWorkDate := WorkDate();
        Row.DeleteAll();
        WorkDate(20260115D);
        Row.No := 1;
        Row."Start Date" := 20260110D;
        Row.Insert();
        Row.No := 2;
        Row."Start Date" := 20260120D;
        Row.Insert();
        Row.Get(1);
        Row.CalcFields(Started);
        Observer.Observe('row1_before_workdate', Format(Row.Started));
        Row.Get(2);
        Row.CalcFields(Started);
        Observer.Observe('row2_after_workdate', Format(Row.Started));
        WorkDate(SavedWorkDate);
        Observer.Expect('row1_before_workdate', 'Yes');
        Observer.Expect('row2_after_workdate', 'No');
        Observer.Verify();
    end;
}
