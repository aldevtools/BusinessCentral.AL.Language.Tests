// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1CellsObjects.al and G1CellsCalls.al
// The set (the filter in group 1) is on a Sum, Count or Lookup FlowField. Writer: W_V SetView, W_C CopyFilter, W_R SetRange,
//   W_F SetFilter, always on one variable. Rows 1 to 6.
// Parts: pre = Count before; B = Count and rows of a fresh variable and the group 1 filters; tmp = a temporary record;
//   val = the writing variable passed by value, with another variable's Count; A and B2 = Count of the writer and of another.
// Not measured: Get and writes by key under these sets.
// BC versions: measured on 28.5

codeunit 84002 "REC G1C Flow Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "G1CCell";
        Assert: Codeunit Assert;

    local procedure Check(Cell: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cells.Go(Cell), Cell);
    end;

    [Test]
    procedure SetView_SumFlowFieldSet()
    begin
        Check('W_V_FSum', '|pre 6|B n 3:1,3,5, g1 [FSum: 10|30|50]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_SumFlowFieldSet()
    begin
        Check('W_C_FSum', '|pre 6|B n 3:1,3,5, g1 [FSum: 10|30|50]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_SumFlowFieldSet()
    begin
        Check('W_R_FSum', '|pre 6|B n 3:3,4,5, g1 [FSum: 30..50]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_SumFlowFieldSet()
    begin
        Check('W_F_FSum', '|pre 6|B n 3:1,3,5, g1 [FSum: 10|30|50]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_CountFlowFieldSet()
    begin
        Check('W_V_FCount', '|pre 6|B n 3:1,3,5, g1 [FCount: 1|3|5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_CountFlowFieldSet()
    begin
        Check('W_C_FCount', '|pre 6|B n 3:1,3,5, g1 [FCount: 1|3|5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_CountFlowFieldSet()
    begin
        Check('W_R_FCount', '|pre 6|B n 3:3,4,5, g1 [FCount: 3..5]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_CountFlowFieldSet()
    begin
        Check('W_F_FCount', '|pre 6|B n 3:1,3,5, g1 [FCount: 1|3|5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_LookupCodeSet()
    begin
        Check('W_V_LkCode', '|pre 6|B n 3:1,3,5, g1 [LkCode: C1|C3|C5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_LookupCodeSet()
    begin
        Check('W_C_LkCode', '|pre 6|B n 3:1,3,5, g1 [LkCode: C1|C3|C5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_LookupCodeSet()
    begin
        Check('W_R_LkCode', '|pre 6|B n 3:3,4,5, g1 [LkCode: C3..C5]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_LookupCodeSet()
    begin
        Check('W_F_LkCode', '|pre 6|B n 3:1,3,5, g1 [LkCode: C1|C3|C5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_LookupTextSet()
    begin
        Check('W_V_LkText', '|pre 6|B n 3:1,3,5, g1 [LkText: T1|T3|T5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_LookupTextSet()
    begin
        Check('W_C_LkText', '|pre 6|B n 3:1,3,5, g1 [LkText: T1|T3|T5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_LookupTextSet()
    begin
        Check('W_R_LkText', '|pre 6|B n 3:3,4,5, g1 [LkText: T3..T5]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_LookupTextSet()
    begin
        Check('W_F_LkText', '|pre 6|B n 3:1,3,5, g1 [LkText: T1|T3|T5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_LookupDecimalSet()
    begin
        Check('W_V_LkDec', '|pre 6|B n 3:1,3,5, g1 [LkDec: 1.5|3.5|5.5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_LookupDecimalSet()
    begin
        Check('W_C_LkDec', '|pre 6|B n 3:1,3,5, g1 [LkDec: 1.5|3.5|5.5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_LookupDecimalSet()
    begin
        Check('W_R_LkDec', '|pre 6|B n 3:3,4,5, g1 [LkDec: 3.5..5.5]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_LookupDecimalSet()
    begin
        Check('W_F_LkDec', '|pre 6|B n 3:1,3,5, g1 [LkDec: 1.5|3.5|5.5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_LookupDateSet()
    begin
        Check('W_V_LkDate', '|pre 6|B n 3:1,3,5, g1 [LkDate: 01/01/26|01/03/26|01/05/26]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_LookupDateSet()
    begin
        Check('W_C_LkDate', '|pre 6|B n 3:1,3,5, g1 [LkDate: 01/01/26|01/03/26|01/05/26]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_LookupDateSet()
    begin
        Check('W_R_LkDate', '|pre 6|B n 3:3,4,5, g1 [LkDate: 01/03/26..01/05/26]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_LookupDateSet()
    begin
        Check('W_F_LkDate', '|pre 6|B n 3:1,3,5, g1 [LkDate: 01/01/26|01/03/26|01/05/26]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_LookupBooleanSet()
    begin
        Check('W_V_LkBool', '|pre 6|B n 3:1,3,5, g1 [LkBool: Yes]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_LookupBooleanSet()
    begin
        Check('W_C_LkBool', '|pre 6|B n 3:1,3,5, g1 [LkBool: Yes]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_LookupBooleanSet()
    begin
        Check('W_R_LkBool', '|pre 6|B n 3:1,3,5, g1 [LkBool: Yes]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_LookupBooleanSet()
    begin
        Check('W_F_LkBool', '|pre 6|B n 3:1,3,5, g1 [LkBool: Yes]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_LookupOptionSet()
    begin
        Check('W_V_LkOpt', '|pre 6|B n 4:1,3,4,6, g1 [LkOpt: A|C]|tmp 4:1,3,4,6,|val 4:1,3,4,6, other 4|A 4|B2 4');
    end;

    [Test]
    procedure CopyFilter_LookupOptionSet()
    begin
        Check('W_C_LkOpt', '|pre 6|B n 4:1,3,4,6, g1 [LkOpt: A|C]|tmp 4:1,3,4,6,|val 4:1,3,4,6, other 4|A 4|B2 4');
    end;

    [Test]
    procedure SetRange_LookupOptionSet()
    begin
        Check('W_R_LkOpt', '|pre 6|B n 2:3,6, g1 [LkOpt: C]|tmp 2:3,6,|val 2:3,6, other 2|A 2|B2 2');
    end;

    [Test]
    procedure SetFilter_LookupOptionSet()
    begin
        Check('W_F_LkOpt', '|pre 6|B n 4:1,3,4,6, g1 [LkOpt: A|C]|tmp 4:1,3,4,6,|val 4:1,3,4,6, other 4|A 4|B2 4');
    end;
}
