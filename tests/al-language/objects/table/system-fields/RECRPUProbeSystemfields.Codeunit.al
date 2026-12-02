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

codeunit 56588 "REC RPU Probe System-fields"
{
    Subtype = Test;
    TestPermissions = Disabled;





    var
        Observer: Codeunit "Probe Observer";
        FilterPageMode: Integer;

    local procedure SeedRows()
    var
        Row: Record "REC RPU Row";
        Log: Record "REC RPU Log";
        i: Integer;
    begin
        Row.DeleteAll();
        Log.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init();
            Row."No." := 'R' + Format(i);
            Row.Name := 'n' + Format(i);
            Row.Grp := 10 - i;
            Row.Flag := (i mod 2) = 0;
            Row."Posting Date" := DMY2Date(i, 1, 2020);
            Row.Insert();
        end;
    end;




    local procedure GuidKind(Value: Guid; Assigned: Guid; First: Guid): Text
    begin
        if IsNullGuid(Value) then
            exit('null');
        if Value = Assigned then
            exit('assigned');
        if Value = First then
            exit('first row');
        exit('other');
    end;

    // The SystemId a record holds after a failed Insert whose result is used.
    [Test]
    procedure FailedGuardedInsert_SystemIdAfter()
    var
        TempRow: Record "REC RPU Row" temporary;
        TempSecond: Record "REC RPU Row" temporary;
        Row: Record "REC RPU Row";
        Second: Record "REC RPU Row";
        First: Guid;
        Assigned: Guid;
        Ok: Boolean;
    begin
        Clear(Observer);
        TempRow.Init();
        TempRow."No." := 'T1';
        TempRow.Insert();
        First := TempRow.SystemId;
        TempSecond.Copy(TempRow, true);
        TempSecond.Init();
        TempSecond."No." := 'T1';
        Assigned := CreateGuid();
        TempSecond.SystemId := Assigned;
        Ok := TempSecond.Insert();
        Observer.Observe('temp insert', Format(Ok) + ' ' + GuidKind(TempSecond.SystemId, Assigned, First));
        TempSecond.Init();
        TempSecond."No." := 'T1';
        Ok := TempSecond.Insert();
        Observer.Observe('temp insert no assignment', Format(Ok) + ' ' + GuidKind(TempSecond.SystemId, Assigned, First));
        Assigned := CreateGuid();
        TempSecond.Init();
        TempSecond."No." := 'T1';
        TempSecond.SystemId := Assigned;
        Ok := TempSecond.Insert(false, true);
        Observer.Observe('temp insert with systemid', Format(Ok) + ' ' + GuidKind(TempSecond.SystemId, Assigned, First));

        SeedRows();
        Row.Get('R1');
        First := Row.SystemId;
        Second.Init();
        Second."No." := 'R1';
        Assigned := CreateGuid();
        Second.SystemId := Assigned;
        Ok := Second.Insert(false, true);
        Observer.Observe('insert with systemid', Format(Ok) + ' ' + GuidKind(Second.SystemId, Assigned, First));
        Second.Init();
        Second."No." := 'R1';
        Assigned := CreateGuid();
        Second.SystemId := Assigned;
        Ok := Second.Insert();
        Observer.Observe('insert', Format(Ok) + ' ' + GuidKind(Second.SystemId, Assigned, First));
        Observer.Expect('temp insert', 'No null');
        Observer.Expect('temp insert no assignment', 'No null');
        Observer.Expect('temp insert with systemid', 'No null');
        Observer.Expect('insert with systemid', 'No null');
        Observer.Expect('insert', 'No null');
        Observer.Verify();
    end;




    // SystemRowVersion of a temporary record after Insert and Modify.
    [Test]
    procedure Temporary_SystemRowVersion()
    var
        TempRow: Record "REC RPU Row" temporary;
    begin
        Clear(Observer);
        TempRow.Init();
        TempRow."No." := 'T1';
        Observer.Observe('before insert', Format(TempRow.SystemRowVersion));
        TempRow.Insert();
        Observer.Observe('after insert', Format(TempRow.SystemRowVersion));
        TempRow.Name := 'x';
        TempRow.Modify();
        Observer.Observe('after modify', Format(TempRow.SystemRowVersion));
        TempRow.Get('T1');
        Observer.Observe('after get', Format(TempRow.SystemRowVersion));
        Observer.Expect('before insert', '0');
        Observer.Expect('after insert', '0');
        Observer.Expect('after modify', '0');
        Observer.Expect('after get', '0');
        Observer.Verify();
    end;
}
