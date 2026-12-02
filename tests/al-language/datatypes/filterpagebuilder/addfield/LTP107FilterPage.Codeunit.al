// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-addfield-method
// Scope: in-scope
// Fixtures used: tables 72694-72695, codeunit 72696 (P107Objects.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: FilterPageBuilder.AddField(Name, FieldRef, Filter) with a FieldRef
// BC versions: 29 (27 and 28 by CI)

codeunit 72702 "LT P107 FilterPage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P107_AddFieldFieldRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        RecRef: RecordRef;
        FldRef: FieldRef;
        Added: Boolean;
        Flt: Text;
    begin
        RecRef.Open(72694);
        FPB.AddRecordRef('Ref', RecRef);
        FldRef := RecRef.Field(3);
        Added := FPB.AddField('Ref', FldRef);
        Observer.Observe('added', Format(Added));
        Observer.Observe('count', Format(FPB.Count()));
        Flt := '>5';
        Added := FPB.AddField('Ref', FldRef, Flt);
        Observer.Observe('added_filter', Format(Added));
        Observer.Observe('count_after', Format(FPB.Count()));
        Observer.Observe('filter_after', FPB.GetView('Ref'));
        FldRef := RecRef.Field(2);
        Added := FPB.AddField('Ref', FldRef, '');
        Observer.Observe('added_empty_filter', Format(Added));
        asserterror FPB.AddField('Missing', FldRef);
        Observer.ObserveError('missing_name');
        asserterror FPB.AddField('Ref', FldRef, '<<<');
        Observer.ObserveError('bad_filter');
        RecRef.Close();
        Observer.Expect('added', 'Yes');
        Observer.Expect('count', '1');
        Observer.Expect('added_filter', 'Yes');
        Observer.Expect('count_after', '1');
        Observer.Expect('filter_after', 'VERSION(1) SORTING(Code Cap) WHERE(Qty=FILTER(>5))');
        Observer.Expect('added_empty_filter', 'Yes');
        Observer.Expect('missing_name|text', 'Filter control Missing is not defined in the FilterPageBuilder variable.');
        Observer.Expect('missing_name|code', 'Argument');
        Observer.Expect('bad_filter|text', 'The filter "<<<" is not valid for the Name Cap field on the LT P107 Rec table. A value is expected after the ''<''.');
        Observer.Expect('bad_filter|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure AddField_Variants()
    var
        Fpb: FilterPageBuilder;
        Row: Record "LT PlT Row";
    begin
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Fpb.AddField('Rows', Row."No.");
        Observer.Observe('add_field', 'no error');
        Fpb.AddField('Rows', Row.Name, 'abc');
        Observer.Observe('add_field_filter', 'no error');
        Observer.Observe('view_after', Fpb.GetView('Rows'));
        Fpb.AddField('Rows', Row.Amount, '>5');
        Observer.Observe('view_after_amount', Fpb.GetView('Rows'));
        Observer.Observe('count', Format(Fpb.Count()));
        Observer.Expect('add_field', 'no error');
        Observer.Expect('add_field_filter', 'no error');
        Observer.Expect('view_after', 'VERSION(1) SORTING(No.) WHERE(Name=FILTER(abc))');
        Observer.Expect('view_after_amount', 'VERSION(1) SORTING(No.) WHERE(Name=FILTER(abc),Amount=FILTER(>5))');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryAddFieldUnknown(var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
    begin
        FPB.AddField('nope', Row.Id);
    end;

    [Test]
    procedure UnusedResult_AddFieldOnUnknownControl()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Ok: Boolean;
    begin
        FPB.AddTable('Rows', Database::"W3 Row");
        Ok := TryAddFieldUnknown(FPB);
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Expect('ok', 'No');
        Observer.Expect('error|text', 'Filter control nope is not defined in the FilterPageBuilder variable.');
        Observer.Expect('error|code', 'Argument');
        Observer.Verify();
    end;
}
