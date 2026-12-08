// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
// Scope: in-scope
// local object: whether the test's GoToRecord on a Card host, on the record it already shows, runs the host's OnAfterGetRecord
//   again and so refills the host's temporary ListPart, is what is under test
// Fixtures used: shared Assert (60021); table 79070 "LT PFU Host", table 79072 "LT PFU Round Line" and page 79076
//   "LT PFU Round Card" with its part of PartRefillCardAction.al; own test codeunit 79094
// Probe (al-runner issue 10407, follow-up of PartRefillCardAction.al and of the GoToRecord cells of PartRefillHostStep.al,
//   whose "LT PFU Card" shows no round): on "LT PFU Round Card" the host's OnAfterGetRecord counts its calls and refills the
//   part with that count as each row's Round. The test filters the part on SADDLE and calls First(), calls GoToRecord on the
//   host record the Card already shows in place of the host's action, sets the same filter again, calls First() and reads
//   the row. Results are `name=Found:Component No.:Round`.
//   OBSERVE: results to be filled in from the local BC run.
// BC versions: 27-29
codeunit 79094 "LT PFG Round GoTo Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Host: Record "LT PFU Host";
        RoundLine: Record "LT PFU Round Line";
    begin
        Host.DeleteAll();
        RoundLine.DeleteAll();
        Host."No." := 'KIT';
        Host.Insert();
    end;

    local procedure Fact(Name: Text; Found: Boolean; var Card: TestPage "LT PFU Round Card"): Text
    var
        Shown: Text;
    begin
        Shown := Card.Lines."Component No.".Value() + ':' + Card.Lines.Round.Value();
        if Found then
            exit(Name + '=T:' + Shown + ';');
        exit(Name + '=F:' + Shown + ';');
    end;

    [Test]
    procedure OpenEdit_RoundCardGoToRecordInPlaceOfAction_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card);
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card);
        Card.Close();
        Assert.AreEqual('observe', Seen, 'the filtered row after a host GoToRecord in place of the action');
    end;

    [Test]
    procedure OpenView_RoundCardGoToRecordInPlaceOfAction_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenView();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card);
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card);
        Card.Close();
        Assert.AreEqual('observe', Seen, 'the filtered row after a host GoToRecord in place of the action');
    end;

    [Test]
    procedure OpenEdit_RoundCardGoToRecordReadAtEachStep_RowRefreshed()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('before', Found, Card);
        Card.GoToRecord(Host);
        Seen += Fact('step', Found, Card);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Seen += Fact('filter', Found, Card);
        Found := Card.Lines.First();
        Seen += Fact('after', Found, Card);
        Card.Close();
        Assert.AreEqual('observe', Seen, 'the row read after each step');
    end;

    [Test]
    procedure OpenEdit_RoundCardGoToRecordNoFilterBefore_FirstFindsRefilledRow()
    var
        Host: Record "LT PFU Host";
        Card: TestPage "LT PFU Round Card";
        Found: Boolean;
        Seen: Text;
    begin
        Initialize();
        Host.Get('KIT');
        Card.OpenEdit();
        Card.GoToRecord(Host);
        Card.GoToRecord(Host);
        Card.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Found := Card.Lines.First();
        Seen := Fact('after', Found, Card);
        Card.Close();
        Assert.AreEqual('observe', Seen, 'the filtered row after a second GoToRecord without a filter before it');
    end;
}
