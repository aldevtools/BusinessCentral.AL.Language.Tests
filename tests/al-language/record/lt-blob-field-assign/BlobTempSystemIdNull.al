// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getbysystemid-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73780 ("LT BIU Row") and helper codeunit 73780 ("LT BIU Probe", its Write) of
//   BlobInsertUnloaded.al; own test codeunit 73785
// Probe (follow-up of corpus pull request 1670, BlobInsertUnloadedTemp.al T1_GetBySystemIdNull; AL Runner issue 9563): which row
//   GetBySystemId of the null Guid reads on a temporary record whose rows were inserted with a plain Insert() (so each keeps a
//   null SystemId, record/PnASystemFields.al:50, record/TestSystemFieldStampsContracts.al:115). Rows are written with a stream as
//   in BlobInsertUnloadedTemp.al; only the lookup is recorded (found, the row read, or the error text and code), not the Blobs.
//   - one row (T1); three rows inserted as T1, T2, T0 (key order T0 < T1 < T2, so key order and insertion order differ); each
//     with Clear, then T.GetBySystemId(null Guid) as a statement (inside a TryFunction, to record an error);
//   - the Boolean form (if T.GetBySystemId(null Guid) then) on two rows inserted as T1, T0, and on no row;
//   - the statement form on no row.
//   BC 28 and later: the readings of a local BC 29.0.54011.57673 (Linux, W1, en-US session). BC 27.5: an observe round, not measured
//   yet.
// BC versions: 27, 28, 29 by CI
codeunit 73785 "LT BIU Temp Null Id Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Inserts the rows Nos (in this order) with plain Insert(), each with a Body written with a stream.
    local procedure SeedTemp(var T: Record "LT BIU Row" temporary; Nos: List of [Code[20]])
    var
        Probe: Codeunit "LT BIU Probe";
        No: Code[20];
    begin
        T.Reset();
        T.DeleteAll();
        foreach No in Nos do begin
            T.Init();
            T."No." := No;
            Probe.Write(T, 'mem-' + No, '', '');
            T.Insert();
        end;
    end;

    // The statement form: the error text and code, or the row read.
    local procedure StatementRead(var Observer: Codeunit "Probe Observer"; var T: Record "LT BIU Row" temporary)
    var
        NullGuid: Guid;
    begin
        Clear(T);
        ClearLastError();
        if TryGetBySystemId(T, NullGuid) then
            Observer.Observe('read', 'found: ' + T."No.")
        else
            Observer.Observe('read', 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryGetBySystemId(var T: Record "LT BIU Row" temporary; Id: Guid)
    begin
        T.GetBySystemId(Id);
    end;

    // The Boolean form.
    local procedure BooleanRead(var Observer: Codeunit "Probe Observer"; var T: Record "LT BIU Row" temporary)
    var
        NullGuid: Guid;
    begin
        Clear(T);
        if T.GetBySystemId(NullGuid) then
            Observer.Observe('read', 'Yes: ' + T."No.")
        else
            Observer.Observe('read', 'not found');
    end;

    [Test]
    procedure Statement_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Nos: List of [Code[20]];
    begin
        Nos.Add('T1');
        SeedTemp(T, Nos);
        StatementRead(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'found: T1');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure Statement_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Nos: List of [Code[20]];
    begin
        Nos.Add('T1');
        Nos.Add('T2');
        Nos.Add('T0');
        SeedTemp(T, Nos);
        StatementRead(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'found: T0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure Statement_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Nos: List of [Code[20]];
    begin
        SeedTemp(T, Nos);
        StatementRead(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'E: The LT BIU Row does not exist. Identification fields and values: {x} | DB:RecordNotFound');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure Boolean_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Nos: List of [Code[20]];
    begin
        Nos.Add('T1');
        Nos.Add('T0');
        SeedTemp(T, Nos);
        BooleanRead(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'Yes: T0');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure Boolean_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT BIU Row" temporary;
        Nos: List of [Code[20]];
    begin
        SeedTemp(T, Nos);
        BooleanRead(Observer, T);
#if BC28PLUS
        Observer.Expect('read', 'not found');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
