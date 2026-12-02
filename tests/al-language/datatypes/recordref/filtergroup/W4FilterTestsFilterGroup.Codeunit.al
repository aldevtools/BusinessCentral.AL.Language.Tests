// Probe (observe only): blank-only filter values in GetFilters / GetView, SetFilter %1 with > " and wildcard-with-operator texts, a text filter on a DateFormula field,
// CopyFilter between a Code and a Text field and inside FilterGroup(2), RecordRef.FilterGroup, TestField of a Blob.
// Settles docs/probes-needed.md rows 371, 402, 932, 961, 979, 981 (batch 4). Object ids 68057 - 68063.

codeunit 56611 "W4 Filter Tests FilterGroup"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // ---- md:961 ----
    [Test]
    procedure RecordRef_FilterGroup()
    var
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        RR.Open(Database::"W4 Flt Row");
        Observer.Observe('group_initial', Format(RR.FilterGroup()));
        Observer.Observe('set_group_2_returns', Format(RR.FilterGroup(2)));
        RR.Field(2).SetRange('X');
        Observer.Observe('group2_filters', '[' + RR.GetFilters() + ']');
        Observer.Observe('set_group_0_returns', Format(RR.FilterGroup(0)));
        Observer.Observe('group0_filters', '[' + RR.GetFilters() + ']');
        Observer.Observe('group_current', Format(RR.FilterGroup()));
        RR.Field(3).SetRange('Y');
        Observer.Observe('group0_filters_after_second', '[' + RR.GetFilters() + ']');
        Observer.Observe('set_group_2_again', Format(RR.FilterGroup(2)));
        Observer.Observe('group2_filters_again', '[' + RR.GetFilters() + ']');
        RR.Reset();
        Observer.Observe('group_after_reset', Format(RR.FilterGroup()));
        Observer.Observe('group2_filters_after_reset', '[' + RR.GetFilters() + ']');
        Observer.Expect('group_initial', '0');
        Observer.Expect('set_group_2_returns', '2');
        Observer.Expect('group2_filters', '[Cd: X]');
        Observer.Expect('set_group_0_returns', '0');
        Observer.Expect('group0_filters', '[]');
        Observer.Expect('group_current', '0');
        Observer.Expect('group0_filters_after_second', '[Txt: Y]');
        Observer.Expect('set_group_2_again', '2');
        Observer.Expect('group2_filters_again', '[Cd: X]');
        Observer.Expect('group_after_reset', '0');
        Observer.Expect('group2_filters_after_reset', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_FilterGroup_GetTableAndSetTable()
    var
        R: Record "W4 Flt Row";
        Back: Record "W4 Flt Row";
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        R.FilterGroup(2);
        R.SetRange(Cd, 'X');
        R.FilterGroup(0);
        RR.GetTable(R);
        Observer.Observe('getTable_group', Format(RR.FilterGroup()));
        Observer.Observe('getTable_group0_filters', '[' + RR.GetFilters() + ']');
        RR.FilterGroup(2);
        Observer.Observe('getTable_group2_filters', '[' + RR.GetFilters() + ']');
        RR.FilterGroup(0);
        RR.Field(3).SetRange('Z');
        RR.SetTable(Back);
        Observer.Observe('settable_group', Format(Back.FilterGroup()));
        Observer.Observe('settable_group0_filters', '[' + Back.GetFilters() + ']');
        Back.FilterGroup(2);
        Observer.Observe('settable_group2_filters', '[' + Back.GetFilters() + ']');
        Observer.Expect('getTable_group', '0');
        Observer.Expect('getTable_group0_filters', '[]');
        Observer.Expect('getTable_group2_filters', '[Cd: X]');
        Observer.Expect('settable_group', '0');
        Observer.Expect('settable_group0_filters', '[Txt: Z]');
        Observer.Expect('settable_group2_filters', '[Cd: X]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNegativeGroup(var RR: RecordRef; var Result: Text)
    begin
        Result := Format(RR.FilterGroup(-1));
    end;

    [Test]
    procedure RecordRef_FilterGroup_Negative()
    var
        RR: RecordRef;
        Result: Text;
        Observer: Codeunit "Probe Observer";
    begin
        RR.Open(Database::"W4 Flt Row");
        if TryNegativeGroup(RR, Result) then
            Observer.Observe('negative_group', 'ok:[' + Result + ']')
        else begin
            Observer.Observe('negative_group', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        Observer.Expect('negative_group', 'ok:[-1]');
        Observer.Verify();
    end;
}
