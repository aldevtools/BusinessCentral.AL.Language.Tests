codeunit 99952 "Repro Explode Last Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LastAfterTheExplodeIsTheLastRow()
    var
        ExplodeCard: TestPage "Repro Explode Card";
    begin
        ExplodeCard.OpenEdit();
        ExplodeCard.Explode.SetValue(true);
        Assert.IsTrue(ExplodeCard.PlanLines.Last(), 'Last after the explode');
        ExplodeCard.PlanLines."Component No.".AssertEquals('WHEEL');
    end;

    [Test]
    procedure LastAfterAReadAndTheExplodeIsTheLastRow()
    var
        ExplodeCard: TestPage "Repro Explode Card";
    begin
        ExplodeCard.OpenEdit();
        Assert.IsTrue(ExplodeCard.PlanLines.First(), 'First before the explode');
        ExplodeCard.Explode.SetValue(true);
        Assert.IsTrue(ExplodeCard.PlanLines.Last(), 'Last after the explode');
        ExplodeCard.PlanLines."Component No.".AssertEquals('WHEEL');
    end;

    [Test]
    procedure TheWalkAfterTheExplodeReachesTheLastRow()
    var
        ExplodeCard: TestPage "Repro Explode Card";
    begin
        ExplodeCard.OpenEdit();
        ExplodeCard.Explode.SetValue(true);
        Assert.IsTrue(ExplodeCard.PlanLines.First(), 'First after the explode');
        ExplodeCard.PlanLines."Component No.".AssertEquals('BIKE');
        Assert.IsTrue(ExplodeCard.PlanLines.Next(), 'Next after the explode');
        ExplodeCard.PlanLines."Component No.".AssertEquals('WHEEL');
    end;
}
