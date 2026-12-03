// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope
// Fixtures used: table 74209 "LT PlT Row" (PlTRow.Table.al), self-contained codeunit 74212 (the handlers observe through the codeunit-level observer)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: FilterPageBuilder.AddTable, AddRecord, AddField, AddFieldNo, PageCaption, Count, Name, GetView, SetView, RunModal with a [FilterPageHandler].
// BC versions: 29 (27 and 28 by CI)

codeunit 56379 "LT PlT FilterPageBuil AddTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure ScrubCaller(Value: Text): Text
    var
        StartPos: Integer;
        EndPos: Integer;
    begin
        StartPos := StrPos(Value, ' from the object ');
        EndPos := StrPos(Value, '. An object with that ID');
        if (StartPos = 0) or (EndPos < StartPos) then
            exit(Value);
        exit(CopyStr(Value, 1, StartPos - 1) + ' from the object <caller>' + CopyStr(Value, EndPos));
    end;

    [Test]
    procedure AddTable_CountAndNames()
    var
        Fpb: FilterPageBuilder;
    begin
        Observer.Observe('empty_count', Format(Fpb.Count()));
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Observer.Observe('count_1', Format(Fpb.Count()));
        Observer.Observe('name_1', Fpb.Name(1));
        Fpb.AddTable('Second', Database::"LT PlT Row");
        Observer.Observe('count_2', Format(Fpb.Count()));
        Observer.Observe('name_2', Fpb.Name(2));
        Observer.Expect('empty_count', '0');
        Observer.Expect('count_1', '1');
        Observer.Expect('name_1', 'Rows');
        Observer.Expect('count_2', '2');
        Observer.Expect('name_2', 'Second');
        Observer.Verify();
    end;

    [Test]
    procedure AddTable_ReturnValueAndDefaults()
    var
        Fpb: FilterPageBuilder;
        Added: Text;
    begin
        Added := Fpb.AddTable('Rows', Database::"LT PlT Row");
        Observer.Observe('returned', Added);
        Observer.Observe('default_view', Fpb.GetView('Rows'));
        Observer.Observe('default_view_no_names', Fpb.GetView('Rows', false));
        Observer.Observe('caption_default', Fpb.PageCaption);
        Observer.Expect('returned', 'Rows');
        Observer.Expect('default_view', 'VERSION(1) SORTING(No.)');
        Observer.Expect('default_view_no_names', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('caption_default', 'Filter Page');
        Observer.Verify();
    end;

    [Test]
    procedure AddTable_Errors()
    var
        Fpb: FilterPageBuilder;
    begin
        asserterror Fpb.AddTable('Rows', 99999999);
        Observer.Observe('unknown_table|text', ScrubCaller(GetLastErrorText()));
        Observer.Observe('unknown_table|code', GetLastErrorCode());
        ClearLastError();
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Observer.Observe('duplicate_name', 'no error');
        Observer.Observe('count_after', Format(Fpb.Count()));
        Observer.Expect('unknown_table|text', 'You tried to invoke the Table object with the ID 99999999 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('unknown_table|code', 'AL:MetadataNotFound');
        Observer.Expect('duplicate_name', 'no error');
        Observer.Expect('count_after', '1');
        Observer.Verify();
    end;
}
