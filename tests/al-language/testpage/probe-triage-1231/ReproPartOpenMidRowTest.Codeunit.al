// What a test reads in a part that its host filled before the part's first read, leaving the part's Rec on the last row.
codeunit 99950 "Repro Part Open Mid Row Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure FirstOfAPartFilledBeforeItsFirstReadIsTheFirstRow()
    var
        Card: TestPage "Repro Mid Card";
    begin
        OpenCard(Card);
        Assert.IsTrue(Card.Lines.First(), 'First() on the part');
        Assert.AreEqual(1, Card.Lines."Line No.".AsInteger(), 'The first row of the part');
    end;

    [Test]
    procedure NextOfAPartFilledBeforeItsFirstReadWalksAllRows()
    var
        Card: TestPage "Repro Mid Card";
        Rows: Text;
    begin
        OpenCard(Card);
        Card.Lines.First();
        repeat
            Rows += Card.Lines."Line No.".Value() + ';';
        until not Card.Lines.Next();
        Assert.AreEqual('1;2;3;', Rows, 'The rows of the part');
    end;

    local procedure OpenCard(var Card: TestPage "Repro Mid Card")
    var
        ReproMidHost: Record "Repro Mid Host";
    begin
        ReproMidHost.DeleteAll();
        ReproMidHost."No." := 'H1';
        ReproMidHost.Insert();
        Card.OpenView();
    end;
}
