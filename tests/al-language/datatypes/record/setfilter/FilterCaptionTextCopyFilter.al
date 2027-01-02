// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-copyfilter-method
// Scope: in-scope
// Fixtures used: Assert (60021); FilterCaptionTextFixtures.al
// Probe: measured on BC 28.5; every literal is what it produced. Other versions by the corpus CI matrix.
// Facts: CopyFilter from an Enum or Option field to a Text field always raises the type error, with no source
// filter too, in any filter group and into the same record. The destination filter stays.
// BC versions: 27, 28, 29

codeunit 96604 "PKL CopyFilter To Text"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // cases: 1 no source filter, 2 destination already filtered, 3 source filter in group 2, call in group 0,
    // 4 source filter in group 0, call in group 2, 5 both in group 2, 6 both in group 0, 7 destination is the source
    local procedure Check(C: Integer; IsOption: Boolean; ExpectedD0: Text)
    var
        Src: Record "PKL Row";
        Dst: Record "PKL Row";
        SourceName: Text;
    begin
        if C = 2 then
            Dst.SetFilter(Txt, 'keep');
        if C in [3, 5] then
            Src.FilterGroup(2);
        if C in [3, 4, 5, 6] then
            if IsOption then
                Src.SetRange(OptC, Src.OptC::M1)
            else
                Src.SetRange(Kind, Src.Kind::Paren);
        if C = 3 then
            Src.FilterGroup(0);
        if C = 4 then
            Src.FilterGroup(2);
        SourceName := 'Kind';
        if IsOption then begin
            SourceName := 'OptC';
            if C = 7 then
                asserterror Src.CopyFilter(OptC, Src.Txt)
            else
                asserterror Src.CopyFilter(OptC, Dst.Txt);
        end else
            if C = 7 then
                asserterror Src.CopyFilter(Kind, Src.Txt)
            else
                asserterror Src.CopyFilter(Kind, Dst.Txt);
        Assert.AreEqual(
          'The type of the constant must be compatible with that of the Txt field, and the length of the constant must not exceed the length of the field.\\Type: Text <-- Option\Field: Txt <-- ' +
          SourceName + '\Table: PKL Row', GetLastErrorText(), 'CopyFilter error');
        if C = 7 then
            Dst.CopyFilters(Src);
        Dst.FilterGroup(0);
        Assert.AreEqual(ExpectedD0, Dst.GetFilter(Txt), 'destination filter, group 0');
        Dst.FilterGroup(2);
        Assert.AreEqual('', Dst.GetFilter(Txt), 'destination filter, group 2');
    end;

    // [SCENARIO] the Enum source
    [Test] procedure EnumWithoutSourceFilterRaises()
    begin Check(1, false, ''); end;

    [Test] procedure EnumDestinationFilterStays()
    begin Check(2, false, 'keep'); end;

    [Test] procedure EnumSourceFilterInOtherGroupRaises()
    begin Check(3, false, ''); end;

    [Test] procedure EnumCallInOtherGroupRaises()
    begin Check(4, false, ''); end;

    [Test] procedure EnumSourceFilterInCurrentGroupRaises()
    begin Check(5, false, ''); end;

    [Test] procedure EnumIntoSameRecordRaises()
    begin Check(7, false, ''); end;

    // [SCENARIO] the Option source
    [Test] procedure OptionWithoutSourceFilterRaises()
    begin Check(1, true, ''); end;

    [Test] procedure OptionDestinationFilterStays()
    begin Check(2, true, 'keep'); end;

    [Test] procedure OptionSourceFilterRaises()
    begin Check(6, true, ''); end;
}
