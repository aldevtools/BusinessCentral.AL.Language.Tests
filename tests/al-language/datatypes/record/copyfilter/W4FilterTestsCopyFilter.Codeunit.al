// Probe (observe only): blank-only filter values in GetFilters / GetView, SetFilter %1 with > " and wildcard-with-operator texts, a text filter on a DateFormula field,
// CopyFilter between a Code and a Text field and inside FilterGroup(2), RecordRef.FilterGroup, TestField of a Blob.
// Settles docs/probes-needed.md rows 371, 402, 932, 961, 979, 981 (batch 4). Object ids 68057 - 68063.

codeunit 56610 "W4 Filter Tests CopyFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // ---- md:402 ----
    [TryFunction]
    local procedure TryCopyFilterCodeToText(var Source: Record "W4 Flt Row"; var Target: Record "W4 Flt Row")
    begin
        Source.CopyFilter(Cd, Target.Txt);
    end;

    [TryFunction]
    local procedure TryCopyFilterCodeToInteger(var Source: Record "W4 Flt Row"; var Target: Record "W4 Flt Row")
    begin
        Source.CopyFilter(Cd, Target.Num);
    end;

    [TryFunction]
    local procedure TryCopyFilterDateToCode(var Source: Record "W4 Flt Row"; var Target: Record "W4 Flt Row")
    begin
        Source.CopyFilter(Dt, Target.Cd);
    end;

    [Test]
    procedure CopyFilter_CodeToText()
    var
        Source: Record "W4 Flt Row";
        Target: Record "W4 Flt Row";
        Observer: Codeunit "Probe Observer";
    begin
        Source.SetFilter(Cd, 'ab*|C');
        Target.SetRange(Txt, 'old');
        Observer.Observe('source_filters', '[' + Source.GetFilters() + ']');
        if TryCopyFilterCodeToText(Source, Target) then
            Observer.Observe('copy_code_to_text', 'ok target=[' + Target.GetFilters() + ']')
        else begin
            Observer.Observe('copy_code_to_text', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        // An unfiltered source clears the target field.
        Source.Reset();
        Target.SetRange(Txt, 'old2');
        if TryCopyFilterCodeToText(Source, Target) then
            Observer.Observe('copy_unfiltered_source', 'ok target=[' + Target.GetFilters() + ']')
        else begin
            Observer.Observe('copy_unfiltered_source', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        Observer.Expect('source_filters', '[Cd: AB*|C]');
        Observer.Expect('copy_code_to_text', 'error:The type of the constant must be compatible with that of the Txt field, and the length of the constant must not exceed the length of the field.\\Type: Text <-- Code\Field: Txt <-- Cd\Table: W4 Flt Row|NCLCSRTS:TableEqualValue');
        Observer.Expect('copy_unfiltered_source', 'error:The type of the constant must be compatible with that of the Txt field, and the length of the constant must not exceed the length of the field.\\Type: Text <-- Code\Field: Txt <-- Cd\Table: W4 Flt Row|NCLCSRTS:TableEqualValue');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_DifferentTypes()
    var
        Source: Record "W4 Flt Row";
        Target: Record "W4 Flt Row";
        Observer: Codeunit "Probe Observer";
    begin
        Source.SetFilter(Cd, '1|2');
        if TryCopyFilterCodeToInteger(Source, Target) then
            Observer.Observe('copy_code_to_integer', 'ok target=[' + Target.GetFilters() + ']')
        else begin
            Observer.Observe('copy_code_to_integer', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        Source.Reset();
        Source.SetRange(Dt, 20250101D, 20250131D);
        if TryCopyFilterDateToCode(Source, Target) then
            Observer.Observe('copy_date_to_code', 'ok target=[' + Target.GetFilters() + ']')
        else begin
            Observer.Observe('copy_date_to_code', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
        Observer.Expect('copy_code_to_integer', 'error:The type of the constant must be compatible with that of the Num field, and the length of the constant must not exceed the length of the field.\\Type: Integer <-- Code\Field: Num <-- Cd\Table: W4 Flt Row|NCLCSRTS:TableEqualValue');
        Observer.Expect('copy_date_to_code', 'error:The type of the constant must be compatible with that of the Cd field, and the length of the constant must not exceed the length of the field.\\Type: Code <-- Date\Field: Cd <-- Dt\Table: W4 Flt Row|NCLCSRTS:TableEqualValue');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_FilterGroups()
    var
        Source: Record "W4 Flt Row";
        Target: Record "W4 Flt Row";
        Observer: Codeunit "Probe Observer";
    begin
        // The filter lives in group 2 of the source; the source is back in group 0.
        Source.FilterGroup(2);
        Source.SetRange(Cd, 'X');
        Source.FilterGroup(0);
        Source.CopyFilter(Cd, Target.Cd);
        Observer.Observe('group0_source_target_group0', '[' + Target.GetFilters() + ']');
        Target.FilterGroup(2);
        Observer.Observe('group0_source_target_group2', '[' + Target.GetFilters() + ']');
        Target.Reset();
        // The source stands in group 2 while it copies.
        Source.FilterGroup(2);
        Source.CopyFilter(Cd, Target.Cd);
        Observer.Observe('group2_source_target_group2', '[' + Target.GetFilters() + ']');
        Target.FilterGroup(0);
        Observer.Observe('group2_source_target_group0', '[' + Target.GetFilters() + ']');
        // The target stands in group 2 while it receives a group 0 filter.
        Source.Reset();
        Target.Reset();
        Source.SetRange(Cd, 'Y');
        Target.FilterGroup(2);
        Source.CopyFilter(Cd, Target.Cd);
        Observer.Observe('target_in_group2_group2', '[' + Target.GetFilters() + ']');
        Target.FilterGroup(0);
        Observer.Observe('target_in_group2_group0', '[' + Target.GetFilters() + ']');
        Observer.Expect('group0_source_target_group0', '[]');
        Observer.Expect('group0_source_target_group2', '[]');
        Observer.Expect('group2_source_target_group2', '[Cd: X]');
        Observer.Expect('group2_source_target_group0', '[Cd: X]');
        Observer.Expect('target_in_group2_group2', '[Cd: Y]');
        Observer.Expect('target_in_group2_group0', '[]');
        Observer.Verify();
    end;
}
