// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
// Which row a trapped Worksheet page shows after Run(), by the state the page code left Rec in.
// Test name: Open_<source and SourceTableView>_<rows>_<state of Rec before Run>.
//   T = temporary source table, S = stored. None/Asc/Desc/Grp = no view, sorting(Id) ascending, descending, sorting(Grp).
// Expected value: the row the page shows, then "/" and the row First() goes to.

codeunit 87877 "XA R4O Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        State: Codeunit "XA R4O State";

    local procedure Seed(N: Integer)
    var
        Row: Record "XA R4O Row";
    begin
        State.Fill(Row, N);
    end;

    local procedure TNone(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O T None";
        H: Page "XA R4O T None";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    local procedure TAsc(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O T Asc";
        H: Page "XA R4O T Asc";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    local procedure TDesc(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O T Desc";
        H: Page "XA R4O T Desc";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    local procedure TGrp(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O T Grp";
        H: Page "XA R4O T Grp";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    local procedure SNone(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O S None";
        H: Page "XA R4O S None";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    local procedure SAsc(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O S Asc";
        H: Page "XA R4O S Asc";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    local procedure SDesc(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O S Desc";
        H: Page "XA R4O S Desc";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    local procedure SGrp(Pre: Text; N: Integer) R: Text
    var
        P: TestPage "XA R4O S Grp";
        H: Page "XA R4O S Grp";
    begin
        Seed(N);
        P.Trap();
        H.Prep(Pre, N);
        H.Run();
        R := P.IdCtl.Value();
        if P.First() then
            R += '/' + P.IdCtl.Value();
        P.Close();
    end;

    // A temporary source: a blank Rec is a position too.
    [Test]
    procedure Open_TDesc_3_blank()
    begin
        Assert.AreEqual('10/30', TDesc('blank', 3), 'descending view, blank Rec');
    end;

    [Test]
    procedure Open_TDesc_25_blank()
    begin
        Assert.AreEqual('10/250', TDesc('blank', 25), 'descending view, blank Rec, 25 rows');
    end;

    [Test]
    procedure Open_TAsc_3_blank()
    begin
        Assert.AreEqual('10/10', TAsc('blank', 3), 'ascending view, blank Rec');
    end;

    [Test]
    procedure Open_TNone_25_blank()
    begin
        Assert.AreEqual('10/10', TNone('blank', 25), 'no view, blank Rec, 25 rows');
    end;

    [Test]
    procedure Open_TGrp_3_blank()
    begin
        Assert.AreEqual('30/30', TGrp('blank', 3), 'second field sorting, blank Rec');
    end;

    // A stored source with a blank Rec opens on the first row of the view.
    [Test]
    procedure Open_SDesc_3_pagevar()
    begin
        Assert.AreEqual('30/30', SDesc('pagevar', 3), 'only a page variable set');
    end;

    [Test]
    procedure Open_SDesc_3_blank()
    begin
        Assert.AreEqual('30/30', SDesc('blank', 3), 'descending view, blank Rec');
    end;

    [Test]
    procedure Open_SDesc_25_pagevar()
    begin
        Assert.AreEqual('250/250', SDesc('pagevar', 25), 'only a page variable set, 25 rows');
    end;

    [Test]
    procedure Open_SDesc_25_blank()
    begin
        Assert.AreEqual('250/250', SDesc('blank', 25), 'descending view, blank Rec, 25 rows');
    end;

    [Test]
    procedure Open_SAsc_3_blank()
    begin
        Assert.AreEqual('10/10', SAsc('blank', 3), 'ascending view, blank Rec');
    end;

    [Test]
    procedure Open_SGrp_3_blank()
    begin
        Assert.AreEqual('30/30', SGrp('blank', 3), 'second field sorting, blank Rec');
    end;

    [Test]
    procedure Open_SDesc_3_setkey()
    begin
        Assert.AreEqual('30/30', SDesc('setkey', 3), 'SetCurrentKey under a descending view');
    end;

    [Test]
    procedure Open_SDesc_3_ascfalse()
    begin
        Assert.AreEqual('30/30', SDesc('ascfalse', 3), 'Ascending(false) under a descending view');
    end;

    [Test]
    procedure Open_SDesc_3_filter()
    begin
        Assert.AreEqual('30/30', SDesc('filter', 3), 'filter under a descending view, blank Rec');
    end;

    // The key and direction the code set count when the page has no SourceTableView.
    [Test]
    procedure Open_SNone_3_setkey()
    begin
        Assert.AreEqual('30/30', SNone('setkey', 3), 'SetCurrentKey, no view, stored');
    end;

    [Test]
    procedure Open_TNone_3_setkey()
    begin
        Assert.AreEqual('30/30', TNone('setkey', 3), 'SetCurrentKey, no view, temporary');
    end;

    [Test]
    procedure Open_SNone_3_ascfalse()
    begin
        Assert.AreEqual('30/30', SNone('ascfalse', 3), 'Ascending(false), no view, stored');
    end;

    [Test]
    procedure Open_TNone_3_ascfalse()
    begin
        Assert.AreEqual('30/30', TNone('ascfalse', 3), 'Ascending(false), no view, temporary');
    end;

    [Test]
    procedure Open_SGrp_3_ascfalse()
    begin
        Assert.AreEqual('20/20', SGrp('ascfalse', 3), 'Ascending(false), second field sorting, stored');
    end;

    // An assigned primary key without a read is a position.
    [Test]
    procedure Open_TNone_3_keyonly()
    begin
        Assert.AreEqual('20/10', TNone('keyonly', 3), 'assigned key, no view, temporary');
    end;

    [Test]
    procedure Open_SNone_3_keyonly()
    begin
        Assert.AreEqual('20/10', SNone('keyonly', 3), 'assigned key, no view, stored');
    end;

    [Test]
    procedure Open_TGrp_3_keyonly()
    begin
        Assert.AreEqual('20/30', TGrp('keyonly', 3), 'assigned key with Grp 0, second field sorting, temporary');
    end;

    [Test]
    procedure Open_SGrp_3_keyonly()
    begin
        Assert.AreEqual('20/30', SGrp('keyonly', 3), 'assigned key with Grp 0, second field sorting, stored');
    end;

    [Test]
    procedure Open_SNone_25_keyonly()
    begin
        Assert.AreEqual('130/10', SNone('keyonly', 25), 'assigned key, 25 rows, stored');
    end;

    [Test]
    procedure Open_TDesc_25_keyonly()
    begin
        Assert.AreEqual('130/250', TDesc('keyonly', 25), 'assigned key, 25 rows, temporary, descending');
    end;

    // Rec stands on a row that was deleted.
    [Test]
    procedure Open_TNone_3_gone()
    begin
        Assert.AreEqual('30/10', TNone('gone', 3), 'deleted row, no view, temporary');
    end;

    [Test]
    procedure Open_TDesc_3_gone()
    begin
        Assert.AreEqual('10/30', TDesc('gone', 3), 'deleted row, descending view, temporary');
    end;

    [Test]
    procedure Open_SNone_3_gone()
    begin
        Assert.AreEqual('30/10', SNone('gone', 3), 'deleted row, no view, stored');
    end;

    [Test]
    procedure Open_SGrp_3_gone()
    begin
        Assert.AreEqual('10/30', SGrp('gone', 3), 'deleted row, second field sorting, stored');
    end;

    // The same rule holds when the page has OnOpenPage and both record-read triggers.
    [Test]
    procedure Open_TTrig_3_blank()
    var
        P: TestPage "XA R4O T Trig";
        H: Page "XA R4O T Trig";
    begin
        Seed(3);
        P.Trap();
        H.Prep('blank', 3);
        H.Run();
        Assert.AreEqual('10', P.IdCtl.Value(), 'blank Rec on a page with triggers');
        P.Close();
    end;
}
