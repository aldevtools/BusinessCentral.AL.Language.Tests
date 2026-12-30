codeunit 99959 "Repro Fig Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure FactboxShowsTheRowOfTheSecondRecordAfterGoToRecord()
    var
        Order: Record "Repro Fig Order";
        Card: TestPage "Repro Fig Card";
    begin
        Order."No." := 'A';
        Order.Figure := 2;
        Order.Insert();
        Order."No." := 'B';
        Order.Figure := 6;
        Order.Insert();

        Card.OpenView();
        Order.Get('A');
        Card.GoToRecord(Order);
        Card.Lines.First();
        Assert.AreEqual('2', Card.Figures.Shown.Value(), 'First order');
        Order.Get('B');
        Card.GoToRecord(Order);
        Card.Lines.First();
        Assert.AreEqual('6', Card.Figures.Shown.Value(), 'Second order');
        Card.Close();
    end;

    [Test]
    procedure FactboxShowsTheRowAfterGoToRecord()
    var
        Order: Record "Repro Fig Order";
        Card: TestPage "Repro Fig Card";
    begin
        Order."No." := 'A';
        Order.Figure := 2;
        Order.Insert();
        Order."No." := 'B';
        Order.Figure := 6;
        Order.Insert();

        Card.OpenView();
        Order.Get('B');
        Card.GoToRecord(Order);
        Card.Lines.First();
        Assert.AreEqual('6', Card.Figures.Shown.Value(), 'Second order');
        Card.Close();
    end;
}
