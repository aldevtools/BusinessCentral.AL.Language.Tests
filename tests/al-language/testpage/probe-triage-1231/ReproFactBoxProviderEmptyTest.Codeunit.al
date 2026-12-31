// What a FactBox shows after the list part that provides its link no longer shows any row.
codeunit 99956 "Repro Box Provider Empty Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure TheFactBoxShowsItsGroupForTheRowOfItsProvider()
    var
        Card: TestPage "Repro Box Card";
    begin
        OpenCard(Card);
        Assert.IsTrue(Card.Lines.First(), 'The list part has a row');
        Assert.IsTrue(Card.Details.Shown.Visible(), 'The FactBox field of a row');
    end;

    [Test]
    procedure TheFactBoxHidesItsGroupWhenItsProviderShowsNoRow()
    var
        Card: TestPage "Repro Box Card";
    begin
        OpenCard(Card);
        Card.HideLines.SetValue(true);
        Assert.IsFalse(Card.Lines.First(), 'The list part has no row');
        Assert.IsFalse(Card.Details.Shown.Visible(), 'The FactBox field without a row');
    end;

    local procedure OpenCard(var Card: TestPage "Repro Box Card")
    var
        ReproBoxHost: Record "Repro Box Host";
    begin
        ReproBoxHost.DeleteAll();
        ReproBoxHost."No." := 'H1';
        ReproBoxHost.Insert();
        Card.OpenEdit();
    end;
}
