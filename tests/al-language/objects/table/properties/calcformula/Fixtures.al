// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 62536, 62537, 62569 to 62571, codeunit 62568
// local object: the CalcFormula filter literals are part of the field declarations, so each needs its own FlowField and source tables.
// Probe: written against BC 29 (runner issue 9911); every literal asserted later is what a local BC tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: CalcFormula filter(...) with the work date (w, W) and today (t, T) shorthand in one quoted literal, with and without a filter operator, on a Date source field; rows matched per literal (Sum is a bit mask of the row amounts)
// BC versions: 27, 28 and 29

table 62536 "LT 9911 Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; D; Date) { }
        field(3; Amt; Decimal) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 62537 "LT 9911 Main"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(101; Exist_eq_wl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('w')));
        }
        field(102; Exist_eq_wu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('W')));
        }
        field(103; Exist_eq_tl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('t')));
        }
        field(104; Exist_eq_tu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('T')));
        }
        field(105; Exist_le_wl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<=w')));
        }
        field(106; Exist_le_wu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<=W')));
        }
        field(107; Exist_le_tl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<=t')));
        }
        field(108; Exist_le_tu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<=T')));
        }
        field(109; Exist_ge_wl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>=w')));
        }
        field(110; Exist_ge_wu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>=W')));
        }
        field(111; Exist_ge_tl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>=t')));
        }
        field(112; Exist_ge_tu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>=T')));
        }
        field(113; Exist_lt_wl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<w')));
        }
        field(114; Exist_lt_wu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<W')));
        }
        field(115; Exist_lt_tl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<t')));
        }
        field(116; Exist_lt_tu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<T')));
        }
        field(117; Exist_gt_wl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>w')));
        }
        field(118; Exist_gt_wu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>W')));
        }
        field(119; Exist_gt_tl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>t')));
        }
        field(120; Exist_gt_tu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('>T')));
        }
        field(121; Exist_ne_wl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<>w')));
        }
        field(122; Exist_ne_wu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<>W')));
        }
        field(123; Exist_ne_tl; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<>t')));
        }
        field(124; Exist_ne_tu; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src" where(D = filter('<>T')));
        }
        field(201; Count_eq_wl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('w')));
        }
        field(202; Count_eq_wu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('W')));
        }
        field(203; Count_eq_tl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('t')));
        }
        field(204; Count_eq_tu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('T')));
        }
        field(205; Count_le_wl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<=w')));
        }
        field(206; Count_le_wu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<=W')));
        }
        field(207; Count_le_tl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<=t')));
        }
        field(208; Count_le_tu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<=T')));
        }
        field(209; Count_ge_wl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>=w')));
        }
        field(210; Count_ge_wu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>=W')));
        }
        field(211; Count_ge_tl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>=t')));
        }
        field(212; Count_ge_tu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>=T')));
        }
        field(213; Count_lt_wl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<w')));
        }
        field(214; Count_lt_wu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<W')));
        }
        field(215; Count_lt_tl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<t')));
        }
        field(216; Count_lt_tu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<T')));
        }
        field(217; Count_gt_wl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>w')));
        }
        field(218; Count_gt_wu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>W')));
        }
        field(219; Count_gt_tl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>t')));
        }
        field(220; Count_gt_tu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('>T')));
        }
        field(221; Count_ne_wl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<>w')));
        }
        field(222; Count_ne_wu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<>W')));
        }
        field(223; Count_ne_tl; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<>t')));
        }
        field(224; Count_ne_tu; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src" where(D = filter('<>T')));
        }
        field(301; Sum_eq_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('w')));
        }
        field(302; Sum_eq_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('W')));
        }
        field(303; Sum_eq_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('t')));
        }
        field(304; Sum_eq_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('T')));
        }
        field(305; Sum_le_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<=w')));
        }
        field(306; Sum_le_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<=W')));
        }
        field(307; Sum_le_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<=t')));
        }
        field(308; Sum_le_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<=T')));
        }
        field(309; Sum_ge_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>=w')));
        }
        field(310; Sum_ge_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>=W')));
        }
        field(311; Sum_ge_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>=t')));
        }
        field(312; Sum_ge_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>=T')));
        }
        field(313; Sum_lt_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<w')));
        }
        field(314; Sum_lt_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<W')));
        }
        field(315; Sum_lt_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<t')));
        }
        field(316; Sum_lt_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<T')));
        }
        field(317; Sum_gt_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>w')));
        }
        field(318; Sum_gt_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>W')));
        }
        field(319; Sum_gt_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>t')));
        }
        field(320; Sum_gt_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('>T')));
        }
        field(321; Sum_ne_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<>w')));
        }
        field(322; Sum_ne_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<>W')));
        }
        field(323; Sum_ne_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<>t')));
        }
        field(324; Sum_ne_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src".Amt where(D = filter('<>T')));
        }
        field(401; Lookup_eq_wl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('w')));
        }
        field(402; Lookup_eq_wu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('W')));
        }
        field(403; Lookup_eq_tl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('t')));
        }
        field(404; Lookup_eq_tu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('T')));
        }
        field(405; Lookup_le_wl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<=w')));
        }
        field(406; Lookup_le_wu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<=W')));
        }
        field(407; Lookup_le_tl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<=t')));
        }
        field(408; Lookup_le_tu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<=T')));
        }
        field(409; Lookup_ge_wl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>=w')));
        }
        field(410; Lookup_ge_wu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>=W')));
        }
        field(411; Lookup_ge_tl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>=t')));
        }
        field(412; Lookup_ge_tu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>=T')));
        }
        field(413; Lookup_lt_wl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<w')));
        }
        field(414; Lookup_lt_wu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<W')));
        }
        field(415; Lookup_lt_tl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<t')));
        }
        field(416; Lookup_lt_tu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<T')));
        }
        field(417; Lookup_gt_wl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>w')));
        }
        field(418; Lookup_gt_wu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>W')));
        }
        field(419; Lookup_gt_tl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>t')));
        }
        field(420; Lookup_gt_tu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('>T')));
        }
        field(421; Lookup_ne_wl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<>w')));
        }
        field(422; Lookup_ne_wu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<>W')));
        }
        field(423; Lookup_ne_tl; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<>t')));
        }
        field(424; Lookup_ne_tu; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src".Code where(D = filter('<>T')));
        }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 62569 "LT 9911 Repro"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { }
        field(2; "Start Date"; Date) { }
        field(3; Started; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Repro" where(No = field(No), "Start Date" = filter('<=w')));
        }
    }

    keys { key(PK; No) { Clustered = true; } }
}

codeunit 62568 "LT 9911 Helper"
{
    // Rows A..C are one day before, on and one day after today; D..F the same around the work date. Amounts are 1, 2, 4, 8, 16, 32 so a Sum names the rows it matched.
    procedure Seed(MoveWorkDate: Boolean)
    var
        Src: Record "LT 9911 Src";
        Main: Record "LT 9911 Main";
    begin
        Src.DeleteAll();
        Main.DeleteAll();
        if MoveWorkDate then
            WorkDate(Today() + 30);
        AddRow('A', Today() - 1, 1);
        AddRow('B', Today(), 2);
        AddRow('C', Today() + 1, 4);
        AddRow('D', WorkDate() - 1, 8);
        AddRow('E', WorkDate(), 16);
        AddRow('F', WorkDate() + 1, 32);
        Main.Code := 'X';
        Main.Insert();
    end;

    procedure Seed2(MoveWorkDate: Boolean)
    var
        Src: Record "LT 9911 Src2";
        Main: Record "LT 9911 Main2";
    begin
        Src.DeleteAll();
        Main.DeleteAll();
        if MoveWorkDate then
            WorkDate(Today() + 30);
        AddRow2('A', Today() - 1, 1);
        AddRow2('B', Today(), 2);
        AddRow2('C', Today() + 1, 4);
        AddRow2('D', WorkDate() - 1, 8);
        AddRow2('E', WorkDate(), 16);
        AddRow2('F', WorkDate() + 1, 32);
        Main.Code := 'X';
        Main.Insert();
    end;

    local procedure AddRow2(NewCode: Code[10]; NewDate: Date; NewAmt: Decimal)
    var
        Src: Record "LT 9911 Src2";
    begin
        Src.Code := NewCode;
        Src.D := NewDate;
        Src.Amt := NewAmt;
        Src.Insert();
    end;

    local procedure AddRow(NewCode: Code[10]; NewDate: Date; NewAmt: Decimal)
    var
        Src: Record "LT 9911 Src";
    begin
        Src.Code := NewCode;
        Src.D := NewDate;
        Src.Amt := NewAmt;
        Src.Insert();
    end;
}
