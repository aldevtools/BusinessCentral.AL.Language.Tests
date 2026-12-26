// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-calcformula-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 62536, 62537, 62569 to 62571, codeunit 62568
// local object: a second source and FlowField table for the fresh-field cells; a CalcFormula is part of the declaration.
// Probe: written against BC 29 (runner issue 9911); every literal asserted later is what a local BC tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: second source and FlowField table for the fresh-field cells
// BC versions: 27, 28 and 29

table 62570 "LT 9911 Src2"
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

table 62571 "LT 9911 Main2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(101; Def_eq_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('w')));
        }
        field(102; Def_eq_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('W')));
        }
        field(103; Def_eq_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('t')));
        }
        field(104; Def_eq_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('T')));
        }
        field(105; Def_le_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=w')));
        }
        field(106; Def_le_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=W')));
        }
        field(107; Def_le_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=t')));
        }
        field(108; Def_le_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=T')));
        }
        field(109; Def_ge_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>=w')));
        }
        field(110; Def_ge_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>=W')));
        }
        field(111; Def_ge_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>=t')));
        }
        field(112; Def_ge_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>=T')));
        }
        field(113; Def_lt_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<w')));
        }
        field(114; Def_lt_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<W')));
        }
        field(115; Def_lt_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<t')));
        }
        field(116; Def_lt_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<T')));
        }
        field(117; Def_gt_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>w')));
        }
        field(118; Def_gt_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>W')));
        }
        field(119; Def_gt_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>t')));
        }
        field(120; Def_gt_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('>T')));
        }
        field(121; Def_ne_wl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<>w')));
        }
        field(122; Def_ne_wu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<>W')));
        }
        field(123; Def_ne_tl; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<>t')));
        }
        field(124; Def_ne_tu; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<>T')));
        }
        field(200; ChgSame; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=w')));
        }
        field(210; ChgCross; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=w')));
        }
        field(230; SibA; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=w')));
        }
        field(231; SibB; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=w')));
        }
        field(232; SibCount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src2" where(D = filter('<=w')));
        }
        field(233; SibUpper; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT 9911 Src2".Amt where(D = filter('<=W')));
        }
        field(240; ChgExist; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT 9911 Src2" where(D = filter('>w')));
        }
        field(241; ChgCount; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT 9911 Src2" where(D = filter('<=w')));
        }
        field(242; ChgLookup; Code[10])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT 9911 Src2".Code where(D = filter('<>w')));
        }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}
