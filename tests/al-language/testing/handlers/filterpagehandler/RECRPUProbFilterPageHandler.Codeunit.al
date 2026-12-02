// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application "Base64 Convert" and "Temp Blob"; own tables 76620 to 76622, 76625 and 76626,
//   codeunit 76623 (a manual subscriber), test codeunit 76624
// local object: the OnDelete trigger that logs the order of the deletes, the Media and MediaSet fields whose Tenant Media rows are counted,
//   and a subscriber bound only inside one test are what is under test.
// Probe (al-runner issue 7632): record paths that no corpus test pinned. Area:
//   DeleteAll(true) on a record sorted descending (by Ascending(false), by a descending secondary key) with a stored filter: the order of the
//   OnDelete calls; DeleteAll() and DeleteAll(true) on rows that hold Media and MediaSet values: the Tenant Media rows of those values after it,
//   next to a row-by-row Delete; Count of the Company table; the SystemId a record holds after a failed Insert whose result is used (a
//   temporary record and a normal one with Insert(false, true)); AreFieldsLoaded after a Modify of a record nothing was fetched into, after
//   SetLoadFields without a fetch then Modify, and after Get, Clear and the assignment of one field; SystemRowVersion of a temporary record
//   after Insert and Modify; FilterPageBuilder.GetView with a Boolean filter, localized and not;
//   whether "Filter Helper Triggers".MakeDateFilter is raised for a Date filter text with a piece it cannot read when the filter has
//   placeholders, and in a session whose language is not English;
//   Blob.Length
//   and HasValue of a stored Blob before and after CalcFields; a [FilterPageHandler] that points its RecordRef at another record or table.
// Every test records what BC produced with Observer.Expect and ends in Verify().
// BC versions: 27, 28, 29

codeunit 56590 "REC RPU Prob FilterPageHandler"
{
    Subtype = Test;
    TestPermissions = Disabled;





    var
        Observer: Codeunit "Probe Observer";
        FilterPageMode: Integer;

    [FilterPageHandler]
    procedure PointElsewhereHandler(var RecRef: RecordRef): Boolean
    var
        OtherRow: Record "REC RPU Row";
    begin
        case FilterPageMode of
            1:
                RecRef.Field(6).SetFilter('1..3');
            2:
                begin
                    OtherRow.SetRange(Grp, 7);
                    RecRef.GetTable(OtherRow);
                end;
            3:
                begin
                    RecRef.Close();
                    RecRef.Open(Database::"REC RPU Log");
                    RecRef.Field(2).SetFilter('x*');
                end;
            4:
                begin
                    RecRef.Close();
                    RecRef.Open(Database::"REC RPU Row");
                    RecRef.Field(2).SetFilter('n1');
                end;
        end;
        exit(true);
    end;

    local procedure FilterPageCell(var Observer: Codeunit "Probe Observer"; Name: Text; Mode: Integer)
    var
        Row: Record "REC RPU Row";
        Builder: FilterPageBuilder;
        Ok: Boolean;
    begin
        FilterPageMode := Mode;
        Row.SetRange(Flag, true);
        Builder.AddRecord('Rows', Row);
        Builder.AddField('Rows', Row.Grp);
        ClearLastError();
        asserterror
        begin
            Ok := Builder.RunModal();
            Error('REC_RPU_FPB %1|%2|%3|%4', Format(Ok), Builder.Count(), Builder.Name(1), Builder.GetView('Rows', false));
        end;
        if GetLastErrorText().StartsWith('REC_RPU_FPB ') then
            Observer.Observe(Name, CopyStr(GetLastErrorText(), StrLen('REC_RPU_FPB ') + 1))
        else begin
            Observer.Observe(Name, 'error');
            Observer.Observe(Name + '|text', GetLastErrorText());
            Observer.Observe(Name + '|code', GetLastErrorCode());
        end;
        ClearLastError();
    end;

    // A [FilterPageHandler] that sets a filter (control), points its RecordRef at another record of the table (GetTable), at another
    // table (Close, Open), or at the same table opened again: what RunModal returns and what the builder keeps.
    [Test]
    [HandlerFunctions('PointElsewhereHandler')]
    procedure FilterPageHandler_PointsRecordRefElsewhere()
    begin
        Clear(Observer);
        FilterPageCell(Observer, 'set filter', 1);
        FilterPageCell(Observer, 'gettable other record', 2);
        FilterPageCell(Observer, 'open other table', 3);
        FilterPageCell(Observer, 'open same table again', 4);
        Observer.Expect('set filter', 'Yes|1|Rows|VERSION(1) SORTING(Field1) WHERE(Field4=1(1),Field6=1(1..3))');
        Observer.Expect('gettable other record', 'Yes|1|Rows|VERSION(1) SORTING(Field1) WHERE(Field6=1(7))');
        Observer.Expect('open other table', 'Yes|1|Rows|VERSION(1) SORTING(Field1) WHERE(Field2=1(x*))');
        Observer.Expect('open same table again', 'Yes|1|Rows|VERSION(1) SORTING(Field1) WHERE(Field2=1(n1))');
        Observer.Verify();
    end;
}
