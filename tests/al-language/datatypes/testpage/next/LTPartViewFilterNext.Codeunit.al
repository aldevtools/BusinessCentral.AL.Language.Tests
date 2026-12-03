// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sublink-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects below
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: SubPageView = where("Line No." = filter(>10)) on an own table: rows read at open, with and without SubPageLink, other comparison filters
// BC versions: 29 (27 and 28 by CI)

codeunit 56454 "LT PartView Filter Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Head: Record "ALT Shape 08";
        Line: Record "LT PartView Line";
        Log: Codeunit "LT PartView Log";
        i: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Log.Reset();
        Head."Code" := 'H1';
        Head.Insert();
        Head."Code" := 'H2';
        Head.Insert();
        for i := 1 to 5 do begin
            Line."Head Code" := 'H1';
            Line."Line No." := i * 5;
            Line.Insert();
        end;
        Line."Head Code" := 'H2';
        Line."Line No." := 10;
        Line.Insert();
        Line."Line No." := 30;
        Line.Insert();
    end;

    local procedure ObserveReads(var Observer: Codeunit "Probe Observer"; Tag: Text)
    var
        Log: Codeunit "LT PartView Log";
    begin
        Observer.Observe(Tag + '-GtOnly', Log.Dump('GtOnly'));
        Observer.Observe(Tag + '-GtLinked', Log.Dump('GtLinked'));
        Observer.Observe(Tag + '-LeAndGt', Log.Dump('LeAndGt'));
        Observer.Observe(Tag + '-ConstTen', Log.Dump('ConstTen'));
    end;

    [Test]
    procedure Next_GreaterThanTenView_ReadsAfterHostMove()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PartView Log";
        Doc: TestPage "LT PartView Host";
    begin
        Seed();
        Doc.OpenView();
        Log.Reset();
        Observer.Observe('next', Format(Doc.Next()));
        ObserveReads(Observer, 'next');
        Log.Reset();
        Observer.Observe('previous', Format(Doc.Previous()));
        ObserveReads(Observer, 'previous');
        Doc.Close();
        Observer.Expect('next', 'Yes');
        Observer.Expect('next-GtOnly', '');
        Observer.Expect('next-GtLinked', 'AGR(H2/30)');
        Observer.Expect('next-LeAndGt', '');
        Observer.Expect('next-ConstTen', 'AGR(H2/10)');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous-GtOnly', '');
        Observer.Expect('previous-GtLinked', 'AGR(H1/25);AGR(H1/20);AGR(H1/15)');
        Observer.Expect('previous-LeAndGt', 'AGR(H1/20);AGR(H1/15)');
        Observer.Expect('previous-ConstTen', 'AGR(H1/10)');
        Observer.Verify();
    end;
}
