// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Assert; own objects in G1CellsObjects.al and G1CellsCalls.al
// The set is on a stored Decimal, Text or Duration field. Writers and parts as in G1CellsFlowWriters.al.
// BC versions: measured on 28.5

codeunit 84010 "REC G1C Stored Writers"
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
    procedure SetView_DecimalSet()
    begin
        Check('W_V_Dec', '|pre 6|B n 3:1,3,5, g1 [Dec: 1.5|3.5|5.5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_DecimalSet()
    begin
        Check('W_C_Dec', '|pre 6|B n 3:1,3,5, g1 [Dec: 1.5|3.5|5.5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_DecimalSet()
    begin
        Check('W_R_Dec', '|pre 6|B n 3:3,4,5, g1 [Dec: 3.5..5.5]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_DecimalSet()
    begin
        Check('W_F_Dec', '|pre 6|B n 3:1,3,5, g1 [Dec: 1.5|3.5|5.5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_TextSet()
    begin
        Check('W_V_Txt', '|pre 6|B n 3:1,3,5, g1 [Txt: T1|T3|T5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_TextSet()
    begin
        Check('W_C_Txt', '|pre 6|B n 3:1,3,5, g1 [Txt: T1|T3|T5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_TextSet()
    begin
        Check('W_R_Txt', '|pre 6|B n 3:3,4,5, g1 [Txt: T3..T5]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_TextSet()
    begin
        Check('W_F_Txt', '|pre 6|B n 3:1,3,5, g1 [Txt: T1|T3|T5]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetView_DurationSet()
    begin
        Check('W_V_Dur', '|pre 6|B n 3:1,3,5, g1 [Dur: 1 second|3 seconds|5 seconds]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure CopyFilter_DurationSet()
    begin
        Check('W_C_Dur', '|pre 6|B n 3:1,3,5, g1 [Dur: 1 second|3 seconds|5 seconds]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetRange_DurationSet()
    begin
        Check('W_R_Dur', '|pre 6|B n 3:3,4,5, g1 [Dur: 3 seconds..5 seconds]|tmp 3:3,4,5,|val 3:3,4,5, other 3|A 3|B2 3');
    end;

    [Test]
    procedure SetFilter_DurationSet()
    begin
        Check('W_F_Dur', '|pre 6|B n 3:1,3,5, g1 [Dur: 1 second|3 seconds|5 seconds]|tmp 3:1,3,5,|val 3:1,3,5, other 3|A 3|B2 3');
    end;
}
