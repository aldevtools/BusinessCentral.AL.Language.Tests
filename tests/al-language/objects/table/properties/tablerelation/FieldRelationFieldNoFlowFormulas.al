// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures of the Field.RelationFieldNo probe of FlowField formulas and modify() where() shapes (al-runner 10396). Tables 50320..50323
// are the related tables of this app (XApp A holds the same four as 50306..50309), 50324 is the table the CalcFormulas read, and 50325
// holds one FlowField per formula, Editable value and related app. No code reads or writes records of these tables; the tests read
// only their Field rows.

table 50320 "R296 IntKey"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 50321 "R296 Code20Key"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Tag; Code[20]) { }
        field(3; Tag2; Code[20]) { }
        field(4; Tag3; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 50322 "R296 DecKey"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Amount; Decimal) { }
        field(2; Tag; Code[20]) { }
    }
    keys { key(PK; Amount) { Clustered = true; } }
}

table 50323 "R296 BoolKey"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Flag; Boolean) { }
        field(2; Tag; Code[20]) { }
    }
    keys { key(PK; Flag) { Clustered = true; } }
}

table 50324 "R296 Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; IntVal; Integer) { }
        field(3; DecVal; Decimal) { }
        field(4; CodeVal; Code[20]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// Field number = formula * 10 + variant: 0 this app/Editable true, 1 this app/false, 2 base app/true, 3 base app/false.
table 50325 "R296 Flow Source"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }

        field(10; Cnt_OT; Integer) { FieldClass = FlowField; CalcFormula = count("R296 Line"); Editable = true; TableRelation = "R296 IntKey"; }
        field(11; Cnt_OF; Integer) { FieldClass = FlowField; CalcFormula = count("R296 Line"); Editable = false; TableRelation = "R296 IntKey"; }
        field(12; Cnt_XT; Integer) { FieldClass = FlowField; CalcFormula = count("R296 Line"); Editable = true; TableRelation = "R296 XA IntKey"; }
        field(13; Cnt_XF; Integer) { FieldClass = FlowField; CalcFormula = count("R296 Line"); Editable = false; TableRelation = "R296 XA IntKey"; }

        field(20; NegCnt_OT; Integer) { FieldClass = FlowField; CalcFormula = - count("R296 Line"); Editable = true; TableRelation = "R296 IntKey"; }
        field(21; NegCnt_OF; Integer) { FieldClass = FlowField; CalcFormula = - count("R296 Line"); Editable = false; TableRelation = "R296 IntKey"; }
        field(22; NegCnt_XT; Integer) { FieldClass = FlowField; CalcFormula = - count("R296 Line"); Editable = true; TableRelation = "R296 XA IntKey"; }
        field(23; NegCnt_XF; Integer) { FieldClass = FlowField; CalcFormula = - count("R296 Line"); Editable = false; TableRelation = "R296 XA IntKey"; }

        field(30; SumI_OT; Integer) { FieldClass = FlowField; CalcFormula = sum("R296 Line".IntVal); Editable = true; TableRelation = "R296 IntKey"; }
        field(31; SumI_OF; Integer) { FieldClass = FlowField; CalcFormula = sum("R296 Line".IntVal); Editable = false; TableRelation = "R296 IntKey"; }
        field(32; SumI_XT; Integer) { FieldClass = FlowField; CalcFormula = sum("R296 Line".IntVal); Editable = true; TableRelation = "R296 XA IntKey"; }
        field(33; SumI_XF; Integer) { FieldClass = FlowField; CalcFormula = sum("R296 Line".IntVal); Editable = false; TableRelation = "R296 XA IntKey"; }

        field(40; NegSumI_OT; Integer) { FieldClass = FlowField; CalcFormula = - sum("R296 Line".IntVal); Editable = true; TableRelation = "R296 IntKey"; }
        field(41; NegSumI_OF; Integer) { FieldClass = FlowField; CalcFormula = - sum("R296 Line".IntVal); Editable = false; TableRelation = "R296 IntKey"; }
        field(42; NegSumI_XT; Integer) { FieldClass = FlowField; CalcFormula = - sum("R296 Line".IntVal); Editable = true; TableRelation = "R296 XA IntKey"; }
        field(43; NegSumI_XF; Integer) { FieldClass = FlowField; CalcFormula = - sum("R296 Line".IntVal); Editable = false; TableRelation = "R296 XA IntKey"; }

        field(50; SumD_OT; Decimal) { FieldClass = FlowField; CalcFormula = sum("R296 Line".DecVal); Editable = true; TableRelation = "R296 DecKey"; }
        field(51; SumD_OF; Decimal) { FieldClass = FlowField; CalcFormula = sum("R296 Line".DecVal); Editable = false; TableRelation = "R296 DecKey"; }
        field(52; SumD_XT; Decimal) { FieldClass = FlowField; CalcFormula = sum("R296 Line".DecVal); Editable = true; TableRelation = "R296 XA DecKey"; }
        field(53; SumD_XF; Decimal) { FieldClass = FlowField; CalcFormula = sum("R296 Line".DecVal); Editable = false; TableRelation = "R296 XA DecKey"; }

        field(60; Exist_OT; Boolean) { FieldClass = FlowField; CalcFormula = exist("R296 Line"); Editable = true; TableRelation = "R296 BoolKey"; }
        field(61; Exist_OF; Boolean) { FieldClass = FlowField; CalcFormula = exist("R296 Line"); Editable = false; TableRelation = "R296 BoolKey"; }
        field(62; Exist_XT; Boolean) { FieldClass = FlowField; CalcFormula = exist("R296 Line"); Editable = true; TableRelation = "R296 XA BoolKey"; }
        field(63; Exist_XF; Boolean) { FieldClass = FlowField; CalcFormula = exist("R296 Line"); Editable = false; TableRelation = "R296 XA BoolKey"; }

        field(70; NegExist_OT; Boolean) { FieldClass = FlowField; CalcFormula = - exist("R296 Line"); Editable = true; TableRelation = "R296 BoolKey"; }
        field(71; NegExist_OF; Boolean) { FieldClass = FlowField; CalcFormula = - exist("R296 Line"); Editable = false; TableRelation = "R296 BoolKey"; }
        field(72; NegExist_XT; Boolean) { FieldClass = FlowField; CalcFormula = - exist("R296 Line"); Editable = true; TableRelation = "R296 XA BoolKey"; }
        field(73; NegExist_XF; Boolean) { FieldClass = FlowField; CalcFormula = - exist("R296 Line"); Editable = false; TableRelation = "R296 XA BoolKey"; }

        field(80; AvgD_OT; Decimal) { FieldClass = FlowField; CalcFormula = average("R296 Line".DecVal); Editable = true; TableRelation = "R296 DecKey"; }
        field(81; AvgD_OF; Decimal) { FieldClass = FlowField; CalcFormula = average("R296 Line".DecVal); Editable = false; TableRelation = "R296 DecKey"; }
        field(82; AvgD_XT; Decimal) { FieldClass = FlowField; CalcFormula = average("R296 Line".DecVal); Editable = true; TableRelation = "R296 XA DecKey"; }
        field(83; AvgD_XF; Decimal) { FieldClass = FlowField; CalcFormula = average("R296 Line".DecVal); Editable = false; TableRelation = "R296 XA DecKey"; }

        field(90; MinI_OT; Integer) { FieldClass = FlowField; CalcFormula = min("R296 Line".IntVal); Editable = true; TableRelation = "R296 IntKey"; }
        field(91; MinI_OF; Integer) { FieldClass = FlowField; CalcFormula = min("R296 Line".IntVal); Editable = false; TableRelation = "R296 IntKey"; }
        field(92; MinI_XT; Integer) { FieldClass = FlowField; CalcFormula = min("R296 Line".IntVal); Editable = true; TableRelation = "R296 XA IntKey"; }
        field(93; MinI_XF; Integer) { FieldClass = FlowField; CalcFormula = min("R296 Line".IntVal); Editable = false; TableRelation = "R296 XA IntKey"; }

        field(100; MaxI_OT; Integer) { FieldClass = FlowField; CalcFormula = max("R296 Line".IntVal); Editable = true; TableRelation = "R296 IntKey"; }
        field(101; MaxI_OF; Integer) { FieldClass = FlowField; CalcFormula = max("R296 Line".IntVal); Editable = false; TableRelation = "R296 IntKey"; }
        field(102; MaxI_XT; Integer) { FieldClass = FlowField; CalcFormula = max("R296 Line".IntVal); Editable = true; TableRelation = "R296 XA IntKey"; }
        field(103; MaxI_XF; Integer) { FieldClass = FlowField; CalcFormula = max("R296 Line".IntVal); Editable = false; TableRelation = "R296 XA IntKey"; }

        field(110; MinC_OT; Code[20]) { FieldClass = FlowField; CalcFormula = min("R296 Line".CodeVal); Editable = true; TableRelation = "R296 Code20Key"; }
        field(111; MinC_OF; Code[20]) { FieldClass = FlowField; CalcFormula = min("R296 Line".CodeVal); Editable = false; TableRelation = "R296 Code20Key"; }
        field(112; MinC_XT; Code[20]) { FieldClass = FlowField; CalcFormula = min("R296 Line".CodeVal); Editable = true; TableRelation = "R296 XA Code20Key"; }
        field(113; MinC_XF; Code[20]) { FieldClass = FlowField; CalcFormula = min("R296 Line".CodeVal); Editable = false; TableRelation = "R296 XA Code20Key"; }

        field(120; MaxC_OT; Code[20]) { FieldClass = FlowField; CalcFormula = max("R296 Line".CodeVal); Editable = true; TableRelation = "R296 Code20Key"; }
        field(121; MaxC_OF; Code[20]) { FieldClass = FlowField; CalcFormula = max("R296 Line".CodeVal); Editable = false; TableRelation = "R296 Code20Key"; }
        field(122; MaxC_XT; Code[20]) { FieldClass = FlowField; CalcFormula = max("R296 Line".CodeVal); Editable = true; TableRelation = "R296 XA Code20Key"; }
        field(123; MaxC_XF; Code[20]) { FieldClass = FlowField; CalcFormula = max("R296 Line".CodeVal); Editable = false; TableRelation = "R296 XA Code20Key"; }

        field(130; LkpI_OT; Integer) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".IntVal); Editable = true; TableRelation = "R296 IntKey"; }
        field(131; LkpI_OF; Integer) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".IntVal); Editable = false; TableRelation = "R296 IntKey"; }
        field(132; LkpI_XT; Integer) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".IntVal); Editable = true; TableRelation = "R296 XA IntKey"; }
        field(133; LkpI_XF; Integer) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".IntVal); Editable = false; TableRelation = "R296 XA IntKey"; }

        field(140; LkpC_OT; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".CodeVal); Editable = true; TableRelation = "R296 Code20Key"; }
        field(141; LkpC_OF; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".CodeVal); Editable = false; TableRelation = "R296 Code20Key"; }
        field(142; LkpC_XT; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".CodeVal); Editable = true; TableRelation = "R296 XA Code20Key"; }
        field(143; LkpC_XF; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("R296 Line".CodeVal); Editable = false; TableRelation = "R296 XA Code20Key"; }

        // FlowField without a CalcFormula.
        field(150; NoneI_OT; Integer) { FieldClass = FlowField; Editable = true; TableRelation = "R296 IntKey"; }
        field(151; NoneI_OF; Integer) { FieldClass = FlowField; Editable = false; TableRelation = "R296 IntKey"; }
        field(152; NoneI_XT; Integer) { FieldClass = FlowField; Editable = true; TableRelation = "R296 XA IntKey"; }
        field(153; NoneI_XF; Integer) { FieldClass = FlowField; Editable = false; TableRelation = "R296 XA IntKey"; }

        field(160; NoneC_OT; Code[20]) { FieldClass = FlowField; Editable = true; TableRelation = "R296 Code20Key"; }
        field(161; NoneC_OF; Code[20]) { FieldClass = FlowField; Editable = false; TableRelation = "R296 Code20Key"; }
        field(162; NoneC_XT; Code[20]) { FieldClass = FlowField; Editable = true; TableRelation = "R296 XA Code20Key"; }
        field(163; NoneC_XF; Code[20]) { FieldClass = FlowField; Editable = false; TableRelation = "R296 XA Code20Key"; }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}
