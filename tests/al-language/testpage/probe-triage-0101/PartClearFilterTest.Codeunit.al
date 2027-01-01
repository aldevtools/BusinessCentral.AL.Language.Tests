codeunit 99954 "Repro Part Clear Filter Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure FirstAfterAClearedFilterIsTheFirstRow()
    var
        ClearCard: TestPage "Repro Clear Card";
    begin
        ClearCard.OpenEdit();
        ClearCard.PlanLines.Filter.SetFilter("Component No.", 'WASHER');
        Assert.IsTrue(ClearCard.PlanLines.First(), 'First under the filter');
        ClearCard.PlanLines.Filter.SetFilter("Component No.", '');
        Assert.IsTrue(ClearCard.PlanLines.First(), 'First after the filter is cleared');
        ClearCard.PlanLines."Component No.".AssertEquals('BIKE');
    end;

    [Test]
    procedure FirstAfterASetValueAndAClearedFilterIsTheFirstRow()
    var
        ClearCard: TestPage "Repro Clear Card";
    begin
        ClearCard.OpenEdit();
        ClearCard.PlanLines.Filter.SetFilter("Component No.", 'WASHER');
        Assert.IsTrue(ClearCard.PlanLines.First(), 'First under the filter');
        ClearCard.PlanLines.Selected.SetValue(true);
        ClearCard.PlanLines.Filter.SetFilter("Component No.", '');
        Assert.IsTrue(ClearCard.PlanLines.First(), 'First after the filter is cleared');
        ClearCard.PlanLines."Component No.".AssertEquals('BIKE');
    end;
}
