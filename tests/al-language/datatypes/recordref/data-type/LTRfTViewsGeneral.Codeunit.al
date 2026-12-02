// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-setview-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// SetView/GetView, SetRecFilter, Mark/MarkedOnly/ClearMarks, Copy, SetTable/GetTable, Reset, filter group, CopyFilters, HasFilter, GetFilters.
// BC versions: 29 (27 and 28 by CI)

codeunit 56674 "LT RfT Views General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure View_Roundtrip()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        View: Text;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        Observer.Observe('empty_view', RecRef.GetView());
        Observer.Observe('empty_view_noctl', RecRef.GetView(false));
        RecRef.Field(3).SetRange(20, 40);
        View := RecRef.GetView();
        Observer.Observe('view_range', View);
        Observer.Observe('view_range_false', RecRef.GetView(false));
        RecRef.Reset();
        Observer.Observe('after_reset', RecRef.GetView());
        RecRef.SetView(View);
        Observer.Observe('count_after_setview', Format(RecRef.Count()));
        Observer.Observe('view_again', RecRef.GetView());
        RecRef.SetView('');
        Observer.Observe('count_empty_view', Format(RecRef.Count()));
        Observer.Expect('empty_view', 'VERSION(1) SORTING(Code Caption)');
        Observer.Expect('empty_view_noctl', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view_range', 'VERSION(1) SORTING(Code Caption) WHERE(Int=FILTER(20..40))');
        Observer.Expect('view_range_false', 'VERSION(1) SORTING(Field1) WHERE(Field3=1(20..40))');
        Observer.Expect('after_reset', 'VERSION(1) SORTING(Code Caption)');
        Observer.Expect('count_after_setview', '3');
        Observer.Expect('view_again', 'VERSION(1) SORTING(Code Caption) WHERE(Int=FILTER(20..40))');
        Observer.Expect('count_empty_view', '5');
        Observer.Verify();
    end;

    [Test]
    procedure View_WithKeyAndOrder()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.SetView('SORTING(Int,Txt) ORDER(Descending) WHERE(Int=FILTER(>=20))');
        Observer.Observe('view', RecRef.GetView());
        Observer.Observe('count', Format(RecRef.Count()));
        Observer.Observe('keyindex', Format(RecRef.CurrentKeyIndex()));
        Observer.Observe('ascending', Format(RecRef.Ascending()));
        RecRef.FindFirst();
        Observer.Observe('first', Format(RecRef.Field(1).Value));
        RecRef.SetView('SORTING(Dec)');
        Observer.Observe('keyindex_dec', Format(RecRef.CurrentKeyIndex()));
        Observer.Observe('view_dec', RecRef.GetView());
        Observer.Expect('view', 'VERSION(1) SORTING(Int,Txt Caption) ORDER(Descending) WHERE(Int=FILTER(>=20))');
        Observer.Expect('count', '4');
        Observer.Expect('keyindex', '2');
        Observer.Expect('ascending', 'No');
        Observer.Expect('first', 'D5');
        Observer.Expect('keyindex_dec', '3');
        Observer.Expect('view_dec', 'VERSION(1) SORTING(Dec) ORDER(Descending)');
        Observer.Verify();
    end;

    [Test]
    procedure Marks()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Seq: Text;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.FindFirst();
        Observer.Observe('mark_initial', Format(RecRef.Mark()));
        RecRef.Mark(true);
        Observer.Observe('mark_set', Format(RecRef.Mark()));
        RecRef.Next(2);
        Observer.Observe('mark_other', Format(RecRef.Mark()));
        RecRef.Mark(true);
        Observer.Observe('markedonly_default', Format(RecRef.MarkedOnly()));
        RecRef.MarkedOnly(true);
        Observer.Observe('markedonly_true', Format(RecRef.MarkedOnly()));
        Observer.Observe('count_marked', Format(RecRef.Count()));
        if RecRef.FindSet() then
            repeat
                Seq += Format(RecRef.Field(1).Value) + ';';
            until RecRef.Next() = 0;
        Observer.Observe('marked_rows', Seq);
        RecRef.MarkedOnly(false);
        Observer.Observe('count_all', Format(RecRef.Count()));
        RecRef.FindFirst();
        RecRef.Mark(false);
        RecRef.MarkedOnly(true);
        Observer.Observe('count_after_unmark', Format(RecRef.Count()));
        RecRef.ClearMarks();
        Observer.Observe('count_after_clear', Format(RecRef.Count()));
        Observer.Observe('markedonly_after_clear', Format(RecRef.MarkedOnly()));
        Observer.Expect('mark_initial', 'No');
        Observer.Expect('mark_set', 'Yes');
        Observer.Expect('mark_other', 'No');
        Observer.Expect('markedonly_default', 'No');
        Observer.Expect('markedonly_true', 'Yes');
        Observer.Expect('count_marked', '2');
        Observer.Expect('marked_rows', 'D1;D3;');
        Observer.Expect('count_all', '5');
        Observer.Expect('count_after_unmark', '1');
        Observer.Expect('count_after_clear', '0');
        Observer.Expect('markedonly_after_clear', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Info()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Other: RecordRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        Observer.Observe('hasfilter_none', Format(RecRef.HasFilter()));
        Observer.Observe('getfilters_none', RecRef.GetFilters());
        RecRef.Field(3).SetRange(10, 30);
        RecRef.Field(2).SetFilter('Text 1|Text 3');
        Observer.Observe('hasfilter', Format(RecRef.HasFilter()));
        Observer.Observe('getfilters', RecRef.GetFilters());
        Other.Open(73001);
        Other.SetView(RecRef.GetView());
        Observer.Observe('setview_view', Other.GetView());
        Observer.Observe('setview_count', Format(Other.Count()));
        Other.Reset();
        Observer.Observe('hasfilter_after_reset', Format(Other.HasFilter()));
        Observer.Observe('orig_hasfilter', Format(RecRef.HasFilter()));
        RecRef.Field(3).SetRange();
        Observer.Observe('getfilters_cleared_one', RecRef.GetFilters());
        Observer.Expect('hasfilter_none', 'No');
        Observer.Expect('getfilters_none', '');
        Observer.Expect('hasfilter', 'Yes');
        Observer.Expect('getfilters', 'Txt Caption: Text 1|Text 3, Int: 10..30');
        Observer.Expect('setview_view', 'VERSION(1) SORTING(Code Caption) WHERE(Txt Caption=FILTER(Text 1|Text 3),Int=FILTER(10..30))');
        Observer.Expect('setview_count', '2');
        Observer.Expect('hasfilter_after_reset', 'No');
        Observer.Expect('orig_hasfilter', 'Yes');
        Observer.Expect('getfilters_cleared_one', 'Txt Caption: Text 1|Text 3');
        Observer.Verify();
    end;
}
